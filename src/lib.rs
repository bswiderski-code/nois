//! Allocation-free brown and white noise synthesis for one audio render thread.
use std::sync::atomic::{AtomicU32, Ordering::Relaxed};

const WHITE: u32 = 1 << 31;

fn coefficient(hz: f32, rate: f32) -> f32 {
    1.0 - (-std::f32::consts::TAU * hz / rate).exp()
}

struct Voice {
    rng: u32,
    brown: f32,
    gain: f32,
    leak: f32,
    scale: f32,
    ramp: f32,
    smooth: f32,
    mix: f32,
    lowpass: f32,
    filter: f32,
}

impl Voice {
    fn new(rate: f32, white: bool, hz: u32) -> Self {
        // Leaky integration gives a ~1/f² power spectrum above 22 Hz, without DC drift.
        let leak = coefficient(22.0, rate);
        let scale = 0.12 / (leak / ((2.0 - leak) * 3.0)).sqrt();
        Self {
            rng: 0xc4eb_2f35,
            brown: 0.0,
            gain: 0.0,
            leak,
            scale,
            ramp: 1.0 - (-1.0 / (0.008 * rate)).exp(),
            smooth: 1.0 - (-1.0 / (0.015 * rate)).exp(),
            mix: f32::from(white),
            lowpass: Self::filter_at(hz, rate),
            filter: 0.0,
        }
    }

    fn filter_at(hz: u32, rate: f32) -> f32 {
        if hz == 0 {
            return 1.0; // Full range bypass.
        }
        // Matched -3 dB point for the one-pole digital filter.
        let w = std::f32::consts::TAU * (hz as f32).clamp(40.0, rate * 0.45) / rate;
        let x = 2.0 * (w * 0.5).sin().powi(2);
        (x * (x + 2.0)).sqrt() - x
    }

    fn render(&mut self, output: &mut [f32], target: f32, mix: f32, lowpass: f32) {
        for sample in output {
            self.rng ^= self.rng << 13;
            self.rng ^= self.rng >> 17;
            self.rng ^= self.rng << 5;
            let white = (self.rng >> 8) as f32 * (1.0 / 8_388_608.0) - 1.0;
            self.brown += self.leak * (white - self.brown);
            self.gain += self.ramp * (target - self.gain);
            self.mix += self.smooth * (mix - self.mix);
            self.lowpass += self.smooth * (lowpass - self.lowpass);
            let brown = (self.brown * self.scale).clamp(-0.85, 0.85);
            let blended = brown + self.mix * (white * 0.208 - brown);
            self.filter += self.lowpass * (blended - self.filter);
            *sample = self.filter * self.gain;
        }
        if self.gain < 1e-15 {
            self.gain = 0.0; // No denormals when fading to silence.
        }
    }
}

fn target_gain(percent: u32, playing: bool) -> f32 {
    if !playing {
        return 0.0;
    }
    let level = percent.min(100) as f32 / 100.0;
    level * level
}

pub struct Noise {
    voice: std::cell::UnsafeCell<Voice>,
    target: AtomicU32,
    sound: AtomicU32,
    rate: f32,
    // Test-only meter; does not perform an atomic update in normal playback.
    frames: AtomicU32,
    monitor: bool,
}

// `voice` is only touched by the one render thread, never by control calls.
unsafe impl Sync for Noise {}

#[no_mangle]
pub extern "C" fn bn_new(rate: f64, monitor: bool, white: bool, hz: u32) -> *mut Noise {
    if !rate.is_finite() || !(8000.0..=768000.0).contains(&rate) {
        return std::ptr::null_mut();
    }
    let rate = rate as f32;
    Box::into_raw(Box::new(Noise {
        voice: std::cell::UnsafeCell::new(Voice::new(rate, white, hz)),
        target: AtomicU32::new(0),
        sound: AtomicU32::new(sound_word(rate, white, hz)),
        rate,
        frames: AtomicU32::new(0),
        monitor,
    }))
}

/// # Safety
/// Stop all callbacks before freeing; call once for each non-null `bn_new` result.
#[no_mangle]
pub unsafe extern "C" fn bn_free(noise: *mut Noise) {
    if !noise.is_null() {
        drop(Box::from_raw(noise));
    }
}

/// # Safety
/// `noise` is a live `bn_new` result.
#[no_mangle]
pub unsafe extern "C" fn bn_set(noise: *const Noise, percent: u32, playing: bool) {
    if let Some(noise) = noise.as_ref() {
        noise
            .target
            .store(target_gain(percent, playing).to_bits(), Relaxed);
    }
}

fn sound_word(rate: f32, white: bool, hz: u32) -> u32 {
    Voice::filter_at(hz, rate).to_bits() | if white { WHITE } else { 0 }
}

/// # Safety
/// `noise` is a live `bn_new` result.
#[no_mangle]
pub unsafe extern "C" fn bn_sound(noise: *const Noise, white: bool, hz: u32) {
    if let Some(noise) = noise.as_ref() {
        noise
            .sound
            .store(sound_word(noise.rate, white, hz), Relaxed);
    }
}

/// # Safety
/// Only one render thread may call this per live `noise`. `output` is a valid
/// writable buffer of `count` floats, exclusive to this callback.
#[no_mangle]
pub unsafe extern "C" fn bn_render(noise: *const Noise, output: *mut f32, count: u32) {
    if count == 0 {
        return;
    }
    let noise = &*noise;
    let voice = &mut *noise.voice.get();
    let output = std::slice::from_raw_parts_mut(output, count as usize);
    let sound = noise.sound.load(Relaxed);
    voice.render(
        output,
        f32::from_bits(noise.target.load(Relaxed)),
        f32::from(sound & WHITE != 0),
        f32::from_bits(sound & !WHITE),
    );
    if noise.monitor {
        noise.frames.fetch_add(count, Relaxed);
    }
}

/// # Safety
/// `noise` is null or a live `bn_new` result.
#[no_mangle]
pub unsafe extern "C" fn bn_frames(noise: *const Noise) -> u32 {
    noise.as_ref().map_or(0, |n| n.frames.load(Relaxed))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn rms(data: &[f32]) -> f32 {
        (data.iter().map(|x| x * x).sum::<f32>() / data.len() as f32).sqrt()
    }

    #[test]
    fn brown_signal_is_centered_bounded_and_low_frequency_weighted() {
        let mut samples = vec![0.0; 48_000 * 8];
        Voice::new(48_000.0, false, 0).render(&mut samples, 1.0, 0.0, 1.0);
        assert!(samples.iter().all(|&x| x.is_finite() && x.abs() <= 0.85));
        assert!((0.09..0.15).contains(&rms(&samples)));
        assert!((samples.iter().sum::<f32>() / samples.len() as f32).abs() < 0.01);
        let differences: Vec<_> = samples.windows(2).map(|w| w[1] - w[0]).collect();
        assert!(rms(&differences) < rms(&samples) * 0.10);
    }

    #[test]
    fn volume_and_stop_are_smoothed_and_silence_is_stable() {
        let mut samples = vec![1.0; 4800];
        let mut voice = Voice::new(48_000.0, false, 0);
        voice.render(&mut samples, 0.0, 0.0, 1.0);
        assert!(samples.iter().all(|&x| x == 0.0));
        voice.render(&mut samples, target_gain(50, true), 0.0, 1.0);
        assert!(samples[0].abs() < 0.001);
        assert!((voice.gain - 0.25).abs() < 0.00001);
        voice.render(&mut samples, target_gain(99, false), 0.0, 1.0);
        assert!(voice.gain < 0.00001);
        assert!(rms(&samples[4320..]) < 0.00001);
        assert_eq!(target_gain(200, true), 1.0);
    }

    #[test]
    fn white_is_broadband_and_cutoff_softens_it() {
        let mut full = vec![0.0; 48_000 * 2];
        let mut filtered = full.clone();
        let rate = 48_000.0;
        Voice::new(rate, true, 0).render(&mut full, 1.0, 1.0, 1.0);
        Voice::new(rate, true, 500).render(&mut filtered, 1.0, 1.0, Voice::filter_at(500, rate));
        let differences: Vec<_> = full.windows(2).map(|w| w[1] - w[0]).collect();
        assert!((0.11..0.13).contains(&rms(&full)));
        assert!(rms(&differences) > rms(&full) * 1.35);
        assert!(rms(&filtered) < rms(&full) * 0.22);
        let a = Voice::filter_at(2_000, rate);
        let w = std::f32::consts::TAU * 2_000.0 / rate;
        let power = a * a / (a * a + 2.0 * (1.0 - a) * (1.0 - w.cos()));
        assert!((power - 0.5).abs() < 1e-5);
    }

    #[test]
    fn ffi_renders_and_counts_frames() {
        unsafe {
            assert!(bn_new(f64::NAN, true, false, 0).is_null());
            let mut samples = [0.0; 512];
            let n = bn_new(44_100.0, true, false, 0);
            bn_set(n, 70, true);
            bn_render(n, samples.as_mut_ptr(), samples.len() as u32);
            assert_eq!(bn_frames(n), 512);
            assert!(rms(&samples) > 0.001);
            bn_free(n);
        }
    }
}
