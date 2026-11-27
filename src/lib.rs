//! Allocation-free brown and white noise synthesis for one audio render thread.
#![cfg_attr(not(test), no_std)]

use core::cell::UnsafeCell;
use core::ffi::c_void;
use core::ptr;
use core::sync::atomic::{AtomicU32, Ordering::Relaxed};

extern "C" {
    fn malloc(size: usize) -> *mut c_void;
    fn free(p: *mut c_void);
    fn expf(x: f32) -> f32;
    fn sinf(x: f32) -> f32;
    fn sqrtf(x: f32) -> f32;
    #[cfg(not(test))]
    fn abort() -> !;
}

#[cfg(not(test))]
#[panic_handler]
fn panic(_: &core::panic::PanicInfo<'_>) -> ! {
    unsafe { abort() }
}

const WHITE: u32 = 1 << 31;

fn coefficient(hz: f32, rate: f32) -> f32 {
    1.0 - unsafe { expf(-core::f32::consts::TAU * hz / rate) }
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
        let scale = 0.12 / unsafe { sqrtf(leak / ((2.0 - leak) * 3.0)) };
        Self {
            rng: 0xc4eb_2f35,
            brown: 0.0,
            gain: 0.0,
            leak,
            scale,
            ramp: 1.0 - unsafe { expf(-1.0 / (0.008 * rate)) },
            smooth: 1.0 - unsafe { expf(-1.0 / (0.015 * rate)) },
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
        let w = core::f32::consts::TAU * (hz as f32).clamp(40.0, rate * 0.49) / rate;
        let s = unsafe { sinf(w * 0.5) };
        let x = 2.0 * s * s;
        unsafe { sqrtf(x * (x + 2.0)) - x }
    }

    #[inline]
    fn next_white(&mut self) -> f32 {
        let mut rng = self.rng;
        rng ^= rng << 13;
        rng ^= rng >> 17;
        rng ^= rng << 5;
        self.rng = rng;
        (rng >> 8) as f32 * (1.0 / 8_388_608.0) - 1.0
    }

    #[inline]
    fn step_brown(&mut self, white: f32) -> f32 {
        self.brown += self.leak * (white - self.brown);
        (self.brown * self.scale).clamp(-0.85, 0.85)
    }

    fn render(&mut self, output: &mut [f32], target: f32, mix: f32, lowpass: f32) -> bool {
        if self.gain == 0.0 && target == 0.0 {
            output.fill(0.0);
            self.mix = mix;
            self.lowpass = lowpass;
            self.filter = 0.0;
            return true;
        }
        if self.gain == target && self.mix == mix && self.lowpass == lowpass {
            // Decide once per buffer. The compiler removes the unused color and filter.
            match (mix != 0.0, lowpass < 1.0) {
                (false, false) => self.steady::<false, false>(output),
                (false, true) => self.steady::<false, true>(output),
                (true, false) => self.steady::<true, false>(output),
                (true, true) => self.steady::<true, true>(output),
            }
        } else {
            self.transition(output, target, mix, lowpass);
        }
        false
    }

    #[inline]
    fn steady<const IS_WHITE: bool, const FILTERED: bool>(&mut self, output: &mut [f32]) {
        let gain = self.gain;
        let mut last = self.filter;
        for sample in output {
            let white = self.next_white();
            let value = if IS_WHITE {
                white * 0.208
            } else {
                self.step_brown(white)
            };
            if FILTERED {
                last += self.lowpass * (value - last);
            } else {
                last = value;
            }
            *sample = last * gain;
        }
        self.filter = last;
        if IS_WHITE {
            // Brown starts from zero on the next crossfade, not a stale sample.
            self.brown = 0.0;
        }
    }

    fn transition(&mut self, output: &mut [f32], target: f32, mix: f32, lowpass: f32) {
        for sample in output {
            let white = self.next_white();
            let brown = self.step_brown(white);
            self.gain += self.ramp * (target - self.gain);
            self.mix += self.smooth * (mix - self.mix);
            self.lowpass += self.smooth * (lowpass - self.lowpass);
            let blended = brown + self.mix * (white * 0.208 - brown);
            self.filter += self.lowpass * (blended - self.filter);
            *sample = self.filter * self.gain;
        }
        // Finish transitions once the remaining change is below −90 dB,
        // or when the next float step would round back to the same value.
        for (value, goal, speed) in [
            (&mut self.gain, target, self.ramp),
            (&mut self.mix, mix, self.smooth),
            (&mut self.lowpass, lowpass, self.smooth),
        ] {
            let delta = goal - *value;
            if delta.abs() < 3e-5 || *value + speed * delta == *value {
                *value = goal;
            }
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
    voice: UnsafeCell<Voice>,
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
        return ptr::null_mut();
    }
    let rate = rate as f32;
    // The FFI owner allocates once on its control thread; render never allocates.
    let storage = unsafe { malloc(core::mem::size_of::<Noise>()) }.cast::<Noise>();
    if !storage.is_null() {
        let voice = Voice::new(rate, white, hz);
        let sound = pack_sound(voice.lowpass, white);
        unsafe {
            storage.write(Noise {
                voice: UnsafeCell::new(voice),
                target: AtomicU32::new(0),
                sound: AtomicU32::new(sound),
                rate,
                frames: AtomicU32::new(0),
                monitor,
            });
        }
    }
    storage
}

/// # Safety
/// Stop all callbacks before freeing; call once for each non-null `bn_new` result.
#[no_mangle]
pub unsafe extern "C" fn bn_free(noise: *mut Noise) {
    if !noise.is_null() {
        ptr::drop_in_place(noise);
        free(noise.cast());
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

fn pack_sound(lowpass: f32, white: bool) -> u32 {
    lowpass.to_bits() | if white { WHITE } else { 0 }
}

/// # Safety
/// `noise` is a live `bn_new` result.
#[no_mangle]
pub unsafe extern "C" fn bn_sound(noise: *const Noise, white: bool, hz: u32) {
    if let Some(noise) = noise.as_ref() {
        noise
            .sound
            .store(pack_sound(Voice::filter_at(hz, noise.rate), white), Relaxed);
    }
}

/// # Safety
/// Only one render thread may call this per live `noise`. `output` is a valid
/// writable buffer of `count` floats, exclusive to this callback.
#[no_mangle]
pub unsafe extern "C" fn bn_render(noise: *const Noise, output: *mut f32, count: u32) -> bool {
    if count == 0 {
        return true;
    }
    let noise = &*noise;
    let voice = &mut *noise.voice.get();
    let output = core::slice::from_raw_parts_mut(output, count as usize);
    let sound = noise.sound.load(Relaxed);
    let silent = voice.render(
        output,
        f32::from_bits(noise.target.load(Relaxed)),
        f32::from(sound & WHITE != 0),
        f32::from_bits(sound & !WHITE),
    );
    if noise.monitor {
        noise.frames.fetch_add(count, Relaxed);
    }
    silent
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
    fn every_steady_path_preserves_the_reference_signal() {
        for white in [false, true] {
            for hz in [0, 1000] {
                let mut fast = Voice::new(44_100.0, white, hz);
                let mut reference = Voice::new(44_100.0, white, hz);
                let cutoff = fast.lowpass;
                fast.gain = 0.25;
                reference.gain = fast.gain;
                let mut actual = [0.0; 1024];
                let mut expected = actual;
                assert!(!fast.render(&mut actual, 0.25, f32::from(white), cutoff));
                reference.transition(&mut expected, 0.25, f32::from(white), cutoff);
                assert!(actual
                    .iter()
                    .zip(expected)
                    .all(|(a, b)| (*a - b).abs() < 1e-7));
            }
        }
    }

    #[test]
    fn live_changes_settle_and_muting_reports_silence() {
        let rate = 44_100.0;
        let mut voice = Voice::new(rate, false, 0);
        let mut audio = [0.0; 512];
        for _ in 0..20 {
            assert!(!voice.render(&mut audio, 0.25, 0.0, 1.0));
        }
        let cutoff = Voice::filter_at(500, rate);
        voice.render(&mut audio, 0.25, 1.0, cutoff);
        assert!((0.0..1.0).contains(&voice.mix));
        assert!((cutoff..1.0).contains(&voice.lowpass));
        for _ in 0..30 {
            voice.render(&mut audio, 0.25, 1.0, cutoff);
        }
        assert_eq!((voice.gain, voice.mix, voice.lowpass), (0.25, 1.0, cutoff));
        for _ in 0..20 {
            voice.render(&mut audio, 0.0, 1.0, cutoff);
        }
        assert!(voice.render(&mut audio, 0.0, 1.0, cutoff));
        assert!(audio.iter().all(|&sample| sample == 0.0));
        assert!(Voice::filter_at(20_000, rate) > Voice::filter_at(19_850, rate));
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
