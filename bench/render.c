// Render-only benchmark: uses the release Rust library, no Core Audio or UI.
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <time.h>

typedef struct Noise Noise;
extern Noise *bn_new(double rate, bool monitor, bool white, uint32_t hz);
extern void bn_set(const Noise *noise, uint32_t percent, bool playing);
extern void bn_free(Noise *noise);
#ifdef LEGACY_RENDER
extern void bn_render(const Noise *noise, float *output, uint32_t count);
#else
extern bool bn_render(const Noise *noise, float *output, uint32_t count);
#endif

int main(void) {
    enum { samples = 512, rounds = 200000 };
    float buffer[samples];
    float check = 0;
    puts("mode,cutoff_hz,run,ns_per_sample");
    for (unsigned shape = 0; shape < 4; ++shape) {
        bool white = shape >= 2;
        uint32_t hz = shape % 2 ? 1000 : 0;
        Noise *noise = bn_new(48000, false, white, hz);
        if (!noise) return 2;
        bn_set(noise, 35, true);
        for (unsigned i = 0; i < 200; ++i) bn_render(noise, buffer, samples);
        for (unsigned run = 0; run < 5; ++run) {
            uint64_t start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
            for (unsigned i = 0; i < rounds; ++i) {
                bn_render(noise, buffer, samples);
                check += buffer[i % samples];
            }
            uint64_t elapsed = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start;
            printf("%s,%u,%u,%.5f\n", white ? "white" : "brown", hz, run + 1, (double)elapsed / (samples * rounds));
        }
        bn_free(noise);
    }
    fprintf(stderr, "render checksum: %.4f\n", check);
    return 0;
}
