// Non-shipping benchmark: reuse the release app and Rust library with isolated defaults,
// no shortcut claims, and muted output while real Core Audio callbacks run.
#define main BrownNoiseReleaseMain
#include "../macos/main.m"
#undef main

#import <mach/mach.h>
#import <mach/task_info.h>
#import <sys/resource.h>

static BOOL enableMedia = YES;
static BOOL quick = NO;

static double Seconds(struct timeval t) { return t.tv_sec + t.tv_usec / 1e6; }
static double CPUTime(void) {
    struct rusage usage;
    if (getrusage(RUSAGE_SELF, &usage)) { perror("getrusage"); exit(2); }
    return Seconds(usage.ru_utime) + Seconds(usage.ru_stime);
}

@interface UsageProbe : BrownApp
@end

@implementation UsageProbe {
    BrownAudio *_benchmarkAudio;
    NSUserDefaults *_benchmarkPrefs;
    double _begin;
    double _last;
    double _lastCPU;
    NSString *_phase;
    NSUInteger _samples;
    NSUInteger _cycle;
    NSUInteger _lastFrames;
}

- (void)registerShortcuts {} // The installed release keeps its exclusive shortcuts.

- (void)fail:(const char *)error {
    fprintf(stderr, "BENCH FAIL: %s\n", error);
    [self testFinished:2];
}

- (void)selfTest {
    _benchmarkPrefs = [self valueForKey:@"prefs"];
    _benchmarkAudio = [self valueForKey:@"audio"];
    if (!_benchmarkPrefs || !_benchmarkAudio) [self fail:"can't get isolated test state"];
    [_benchmarkPrefs setBool:enableMedia forKey:@"UseMediaKey"];
    fprintf(stderr, "BENCH pid=%d, native media=%s, app volume=%ld%%, output muted, quick=%s\n",
            getpid(), enableMedia ? "on" : "off", (long)[_benchmarkPrefs integerForKey:@"Volume"], quick ? "yes" : "no");
    puts("phase,wall_s,phase_sample,cpu_percent,footprint_bytes,rss_bytes,engine_running,frames");
    _begin = NSProcessInfo.processInfo.systemUptime;
    [self after:4 run:^{ [self phase:@"cold_idle"]; }];
}

- (void)after:(double)delay run:(void (^)(void))block {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), block);
}

- (void)phase:(NSString *)name {
    _phase = name;
    _samples = 0;
    _last = NSProcessInfo.processInfo.systemUptime;
    _lastCPU = CPUTime();
    [self after:1 run:^{ [self tick]; }];
}

- (void)tick {
    double now = NSProcessInfo.processInfo.systemUptime;
    double cpu = CPUTime();
    task_vm_info_data_t info = {0};
    mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
    if (task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&info, &count) != KERN_SUCCESS ||
        count < TASK_VM_INFO_REV1_COUNT) [self fail:"task_vm_info failed"];
    const BOOL running = _benchmarkAudio.running;
    const NSUInteger frames = _benchmarkAudio.renderedFrames;
    const BOOL playing = [_phase isEqualToString:@"playing"];
    if (running != playing || (playing && frames <= _lastFrames)) [self fail:"engine/render state isn't consistent" ];
    _lastFrames = frames;
    printf("%s,%.3f,%lu,%.5f,%llu,%llu,%d,%lu\n", _phase.UTF8String, now - _begin,
           (unsigned long)++_samples, 100.0 * (cpu - _lastCPU) / (now - _last),
           (unsigned long long)info.phys_footprint, (unsigned long long)info.resident_size, running, (unsigned long)frames);
    fflush(stdout);
    _last = now;
    _lastCPU = cpu;
    NSUInteger target = quick ? 3 : playing ? 65 : 15;
    if (_samples < target) { [self after:1 run:^{ [self tick]; }]; return; }
    if ([_phase isEqualToString:@"cold_idle"]) {
        [self performAction:Toggle];
        [self after:3 run:^{ [self phase:@"playing"]; }];
    } else if (playing) {
        [self performAction:Toggle];
        [self after:4 run:^{ [self phase:@"stopped"]; }];
    } else if ([_phase isEqualToString:@"stopped"]) {
        [self cycle];
    } else {
        fprintf(stderr, "BENCH PASS: all samples matched engine state, %lu start/stop cycles verified\n", (unsigned long)_cycle);
        [self testFinished:0];
    }
}

- (void)cycle {
    const NSUInteger total = quick ? 2 : 20;
    if (_cycle == total) { [self after:4 run:^{ [self phase:@"post_cycles"]; }]; return; }
    [self performAction:Toggle];
    [self after:0.6 run:^{
        if (!self->_benchmarkAudio.running || self->_benchmarkAudio.renderedFrames < 1024) [self fail:"cycle failed to play"];
        [self performAction:Toggle];
        [self after:0.45 run:^{
            if (self->_benchmarkAudio.running || self->_benchmarkAudio.renderedFrames) [self fail:"cycle failed to release playback"];
            task_vm_info_data_t info = {0};
            mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
            if (task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&info, &count) != KERN_SUCCESS ||
                count < TASK_VM_INFO_REV1_COUNT) [self fail:"cycle memory sample failed"];
            printf("cycle_stopped,%.3f,%lu,,%llu,%llu,0,0\n", NSProcessInfo.processInfo.systemUptime - self->_begin,
                   (unsigned long)++self->_cycle, (unsigned long long)info.phys_footprint, (unsigned long long)info.resident_size);
            fflush(stdout);
            [self cycle];
        }];
    }];
}
@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        for (int i = 1; i < argc; ++i) {
            if (strcmp(argv[i], "--no-media") == 0) enableMedia = NO;
            else if (strcmp(argv[i], "--quick") == 0) quick = YES;
            else return 2;
        }
        NSApplication *app = NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        UsageProbe *delegate = [[UsageProbe alloc] initWithTestMode:YES];
        app.delegate = delegate;
        [app run];
        return 2;
    }
}
