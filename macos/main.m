#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#import <Carbon/Carbon.h>
#import <MediaPlayer/MediaPlayer.h>
#import <ServiceManagement/ServiceManagement.h>
#import <stdbool.h>
#import "mark.h"

// Rust owns the generator and smoothing, and renders with no allocation or locking.
typedef struct Noise Noise;
extern Noise *bn_new(double rate, bool monitor, bool white, uint32_t hz);
extern void bn_sound(const Noise *noise, bool white, uint32_t hz);
extern void bn_free(Noise *noise);
extern void bn_set(const Noise *noise, uint32_t percent, bool playing);
extern bool bn_render(const Noise *noise, float *output, uint32_t count);
extern uint32_t bn_frames(const Noise *noise);

@interface BrownVoice : NSObject {
@public
    Noise *noise;
}
@end
@implementation BrownVoice
- (void)dealloc { bn_free(noise); }
@end

@interface BrownAudio : NSObject
@property (nonatomic, readonly) BOOL active;
@property (nonatomic, readonly) BOOL running;
@property (nonatomic, readonly) uint32_t renderedFrames;
@property (nonatomic, readonly, copy) NSString *failure;
@property (nonatomic, copy) void (^stateChanged)(void);
- (instancetype)initWithMeter:(BOOL)meter;
- (BOOL)startAtLevel:(NSUInteger)level;
- (void)setLevel:(NSUInteger)level;
- (void)setWhite:(BOOL)white cutoff:(NSUInteger)cutoff;
- (void)stop;
- (void)shutdown;
@end

@implementation BrownAudio {
    AVAudioEngine *_engine;
    BrownVoice *_voice;
    BOOL _meter;
    NSUInteger _level;
    BOOL _white;
    NSUInteger _cutoff;
    NSUInteger _generation;
}

- (instancetype)initWithMeter:(BOOL)meter {
    if ((self = [super init])) _meter = meter;
    return self;
}

- (BOOL)running { return _engine.isRunning; }
- (uint32_t)renderedFrames { return _voice ? bn_frames(_voice->noise) : 0; }

- (void)releaseEngine {
    if (!_engine) return;
    [NSNotificationCenter.defaultCenter removeObserver:self name:AVAudioEngineConfigurationChangeNotification object:_engine];
    [_engine stop];
    _engine = nil;
    _voice = nil;
}

- (BOOL)makeEngine {
    AVAudioEngine *engine = [AVAudioEngine new];
    AVAudioFormat *hardware = [engine.outputNode outputFormatForBus:0];
    if (hardware.channelCount == 0 || hardware.sampleRate == 0) {
        _failure = @"No audio output available";
        return NO;
    }
    // Skip 48 → 44.1 kHz conversion on common outputs without moving synthesis
    // up to a high-resolution device's more expensive native clock.
    double sampleRate = hardware.sampleRate == 44100 ? 44100 : 48000;
    AVAudioFormat *format = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:sampleRate channels:1];
    BrownVoice *voice = [BrownVoice new];
    voice->noise = bn_new(format.sampleRate, _meter, _white, (uint32_t)_cutoff);
    if (!voice->noise) {
        _failure = @"Couldn’t create audio generator";
        return NO;
    }
    AVAudioSourceNode *source = [[AVAudioSourceNode alloc] initWithFormat:format renderBlock:^OSStatus(
        BOOL *isSilence, const AudioTimeStamp *time __unused, AVAudioFrameCount frames, AudioBufferList *buffers) {
        // Capturing the owner keeps the Rust allocation alive until the node/block is released.
        if (buffers->mNumberBuffers != 1 || !buffers->mBuffers[0].mData ||
            buffers->mBuffers[0].mDataByteSize < frames * sizeof(float)) {
            return kAudio_ParamError;
        }
        *isSilence = bn_render(voice->noise, buffers->mBuffers[0].mData, frames);
        return noErr;
    }];
    [engine attachNode:source];
    [engine connect:source to:engine.mainMixerNode format:format];
    if (_meter) engine.mainMixerNode.outputVolume = 0;
    NSError *error = nil;
    if (![engine startAndReturnError:&error]) {
        _failure = @"Couldn’t start audio output";
        NSLog(@"Nois: %@", error);
        return NO;
    }
    _engine = engine;
    _voice = voice;
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(outputChanged:)
                                               name:AVAudioEngineConfigurationChangeNotification object:engine];
    return YES;
}

- (void)outputChanged:(NSNotification *)notification {
    // AVAudioEngine posts this from an internal queue; do not tear it down there.
    dispatch_async(dispatch_get_main_queue(), ^{
        if (notification.object != self->_engine || !self.active || self.running) return;
        [self releaseEngine];
        [self startAtLevel:self->_level];
        if (self.stateChanged) self.stateChanged();
    });
}

- (BOOL)startAtLevel:(NSUInteger)level {
    ++_generation;
    _failure = nil;
    _level = level;
    if (!_engine.isRunning) {
        [self releaseEngine];
        if (![self makeEngine]) {
            _active = NO;
            return NO;
        }
    }
    _active = YES;
    bn_set(_voice->noise, (uint32_t)level, true);
    return YES;
}

- (void)setLevel:(NSUInteger)level {
    _level = level;
    if (_voice) bn_set(_voice->noise, (uint32_t)level, _active);
}

- (void)setWhite:(BOOL)white cutoff:(NSUInteger)cutoff {
    _white = white;
    _cutoff = cutoff;
    if (_voice) bn_sound(_voice->noise, white, (uint32_t)cutoff);
}

- (void)stop {
    _active = NO;
    if (!_voice) return;
    bn_set(_voice->noise, 0, false);
    NSUInteger generation = ++_generation;
    __weak BrownAudio *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 120 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        BrownAudio *audio = weakSelf;
        if (audio && audio->_generation == generation) [audio releaseEngine];
    });
}

- (void)shutdown {
    _active = NO;
    ++_generation;
    [self releaseEngine];
}
@end

typedef NS_ENUM(NSUInteger, Action) { Toggle, Quieter, Louder, ActionCount };
typedef NS_ENUM(NSUInteger, Transport) { MediaToggle, MediaPlay, MediaPause, MediaStop, MediaCount };
static NSString *const labels[ActionCount] = {@"Start / Stop", @"Quieter", @"Louder"};
static NSString *const actionSymbols[ActionCount] = {@"playpause.fill", @"speaker.wave.1", @"speaker.wave.3"};
static const OSType hotKeySignature = 'BrNo';
static const UInt32 mainMods = cmdKey | controlKey | optionKey;
static const UInt32 allMods = cmdKey | controlKey | optionKey | shiftKey;
static const NSUInteger cutoffPresets[] = {0, 250, 500, 1000, 2000, 4000, 8000};
static const NSUInteger presetCount = sizeof(cutoffPresets) / sizeof(*cutoffPresets);
static const NSInteger customCutoffTag = -1;

static NSString *NoiseName(BOOL white) { return white ? @"White Noise" : @"Brown Noise"; }
static NSString *CutoffName(NSUInteger hz) {
    return hz ? [NSString stringWithFormat:@"%lu Hz", (unsigned long)hz] : @"Full Range";
}
static BOOL ValidCutoff(NSInteger hz) { return hz == 0 || (hz >= 40 && hz <= 20000); }

static BOOL IsInstalledInApplications(void) {
    NSString *path = NSBundle.mainBundle.bundleURL.URLByResolvingSymlinksInPath.path;
    NSString *userApps = [NSHomeDirectory() stringByAppendingPathComponent:@"Applications/"];
    return [path hasPrefix:@"/Applications/"] || [path hasPrefix:userApps];
}

static void ActivateApp(void) {
    if (@available(macOS 14.0, *)) [NSApp activate];
    else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        [NSApp activateIgnoringOtherApps:YES];
#pragma clang diagnostic pop
    }
}

static NSImage *Symbol(NSString *name, NSString *description, CGFloat size) {
    NSImage *image = [NSImage imageWithSystemSymbolName:name accessibilityDescription:description];
    return [image imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPointSize:size weight:NSFontWeightMedium]];
}

static NSImage *StatusArtwork(BOOL playing) {
    NSImage *image = [NSImage imageWithSize:NSMakeSize(23, 18) flipped:NO drawingHandler:^BOOL(NSRect bounds __unused) {
        DrawNoisMark(NSMakeRect(0, -2, 21, 22), NSColor.blackColor);
        if (playing) {
            [NSColor.blackColor setFill];
            [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(17.5, 12.4, 4.3, 4.3)] fill];
        }
        return YES;
    }];
    image.template = YES;
    return image;
}

static NSDictionary *Shortcut(UInt32 code, UInt32 mods, NSString *key) {
    return @{@"code": @(code), @"mods": @(mods), @"key": key};
}

static NSString *Describe(NSDictionary *shortcut) {
    if (!shortcut) return @"None";
    UInt32 mods = [shortcut[@"mods"] unsignedIntValue];
    return [NSString stringWithFormat:@"%@%@%@%@%@", mods & controlKey ? @"⌃" : @"", mods & optionKey ? @"⌥" : @"",
            mods & shiftKey ? @"⇧" : @"", mods & cmdKey ? @"⌘" : @"", shortcut[@"key"]];
}

static NSString *KeyName(NSEvent *event) {
    switch (event.keyCode) {
        case kVK_LeftArrow: return @"←";
        case kVK_RightArrow: return @"→";
        case kVK_UpArrow: return @"↑";
        case kVK_DownArrow: return @"↓";
        case kVK_Return: return @"↩";
        case kVK_Tab: return @"⇥";
        case kVK_Space: return @"Space";
        case kVK_Delete: return @"⌫";
        case kVK_ForwardDelete: return @"⌦";
        case kVK_Home: return @"Home";
        case kVK_End: return @"End";
        case kVK_PageUp: return @"Page Up";
        case kVK_PageDown: return @"Page Down";
        case kVK_ANSI_KeypadEnter: return @"Enter";
    }
    NSString *chars = event.charactersIgnoringModifiers;
    if (chars.length == 1) {
        unichar key = [chars characterAtIndex:0];
        if (key >= NSF1FunctionKey && key <= NSF35FunctionKey) {
            return [NSString stringWithFormat:@"F%u", (unsigned)(key - NSF1FunctionKey + 1)];
        }
        if (key > 31 && key != 127 && !(key >= 0xE000 && key <= 0xF8FF)) return chars.uppercaseString;
    }
    return [NSString stringWithFormat:@"Key %hu", event.keyCode];
}

@interface ShortcutPanel : NSPanel
@property (nonatomic, copy) void (^captureKey)(NSEvent *);
@end
@implementation ShortcutPanel
- (BOOL)canBecomeKeyWindow { return YES; }
- (BOOL)performKeyEquivalent:(NSEvent *)event {
    if (event.type == NSEventTypeKeyDown && self.captureKey && (event.modifierFlags & NSEventModifierFlagCommand)) {
        self.captureKey(event);
        return YES;
    }
    return [super performKeyEquivalent:event];
}
- (void)sendEvent:(NSEvent *)event {
    if (event.type == NSEventTypeKeyDown && self.captureKey) self.captureKey(event);
    else [super sendEvent:event];
}
@end

@interface BrownApp : NSObject <NSApplicationDelegate, NSWindowDelegate>
- (instancetype)initWithTestMode:(BOOL)testing;
- (void)performAction:(Action)action;
@end

static OSStatus HotKeyPressed(EventHandlerCallRef next __unused, EventRef event, void *context) {
    EventHotKeyID key;
    OSStatus status = GetEventParameter(event, kEventParamDirectObject, typeEventHotKeyID,
                                        NULL, sizeof(key), NULL, &key);
    if (status != noErr || key.signature != hotKeySignature || key.id >= ActionCount) return eventNotHandledErr;
    BrownApp *app = (__bridge BrownApp *)context;
    [app performAction:(Action)key.id];
    return noErr;
}

@implementation BrownApp {
    BOOL _testing;
    NSString *_testSuite;
    NSUserDefaults *_prefs;
    NSUInteger _level;
    NSMutableArray *_bindings;
    EventHotKeyRef _hotkeys[ActionCount];
    EventHandlerRef _handler;
    BrownAudio *_audio;
    NSStatusItem *_status;
    NSMenuItem *_toggleItem;
    NSMenuItem *_levelItem;
    NSMenuItem *_quieterItem;
    NSMenuItem *_louderItem;
    NSMenuItem *_errorItem;
    NSMenuItem *_settingsItem;
    NSMenuItem *_soundItem;
    NSMenuItem *_brownItem;
    NSMenuItem *_whiteItem;
    NSMutableArray<NSMenuItem *> *_cutoffItems;
    BOOL _white;
    NSUInteger _cutoff;
    NSImage *_idleArtwork;
    NSImage *_playingArtwork;
    NSImage *_playSymbol;
    NSImage *_pauseSymbol;
    ShortcutPanel *_panel;
    NSButton *_shortcutButtons[ActionCount];
    NSButton *_clearButton;
    NSButton *_mediaButton;
    NSSwitch *_loginSwitch;
    NSTextField *_loginHint;
    SMAppServiceStatus _testLoginStatus;
    NSTextField *_prompt;
    Action _recording;
    NSArray<MPRemoteCommand *> *_commands;
    NSMutableArray *_commandTokens;
    NSArray *_commandHandlers;
    BOOL _didPlay;
    NSNumber *_reportedPlaying;
    MPNowPlayingInfoCenter *_nowPlaying;
    MPMediaItemArtwork *_artwork;
}

- (instancetype)initWithTestMode:(BOOL)testing {
    if ((self = [super init])) {
        _testing = testing;
        _recording = ActionCount;
        if (testing) _testSuite = [@"local.bswiderski.nois.test." stringByAppendingString:NSUUID.UUID.UUIDString];
        _prefs = testing ? [[NSUserDefaults alloc] initWithSuiteName:_testSuite] : NSUserDefaults.standardUserDefaults;
        if (!testing && ![_prefs boolForKey:@"MigratedBrownNoise"]) {
            NSString *domain = NSBundle.mainBundle.bundleIdentifier;
            NSDictionary *current = [_prefs persistentDomainForName:domain];
            NSDictionary *previous = [_prefs persistentDomainForName:@"local.bswiderski.brownnoise"];
            for (NSString *key in @[@"Volume", @"UseMediaKey", @"Shortcuts"]) {
                if (!current[key] && previous[key]) [_prefs setObject:previous[key] forKey:key];
            }
            [_prefs setBool:YES forKey:@"MigratedBrownNoise"];
        }
        [_prefs registerDefaults:@{@"Volume": @35, @"UseMediaKey": @YES, @"WhiteNoise": @NO, @"CutoffHz": @0, @"Shortcuts": @[
            Shortcut(kVK_ANSI_B, mainMods, @"B"), Shortcut(kVK_DownArrow, mainMods, @"↓"),
            Shortcut(kVK_UpArrow, mainMods, @"↑")]}];
        _level = (NSUInteger)MAX(0, MIN(100, [_prefs integerForKey:@"Volume"]));
        NSArray *saved = [_prefs arrayForKey:@"Shortcuts"];
        _bindings = [NSMutableArray arrayWithCapacity:ActionCount];
        for (NSUInteger i = 0; i < ActionCount; ++i) {
            id raw = i < saved.count ? saved[i] : nil;
            NSDictionary *entry = [raw isKindOfClass:NSDictionary.class] ? raw : nil;
            if ([entry[@"code"] isKindOfClass:NSNumber.class] &&
                [entry[@"code"] unsignedIntValue] <= 127 && [entry[@"mods"] isKindOfClass:NSNumber.class] &&
                ([entry[@"mods"] unsignedIntValue] & mainMods) && !([entry[@"mods"] unsignedIntValue] & ~allMods) &&
                [entry[@"key"] isKindOfClass:NSString.class]) {
                [_bindings addObject:entry];
            } else {
                [_bindings addObject:@NO];
            }
        }
        _audio = [[BrownAudio alloc] initWithMeter:testing];
        _white = [_prefs boolForKey:@"WhiteNoise"];
        NSInteger cutoff = [_prefs integerForKey:@"CutoffHz"];
        _cutoff = ValidCutoff(cutoff) ? (NSUInteger)cutoff : 0;
        [_audio setWhite:_white cutoff:_cutoff];
        __weak BrownApp *weakSelf = self;
        _audio.stateChanged = ^{ [weakSelf updateMenu]; [weakSelf syncNowPlaying]; };
    }
    return self;
}

- (NSDictionary *)shortcutFor:(Action)action {
    id entry = _bindings[action];
    return [entry isKindOfClass:NSDictionary.class] ? entry : nil;
}

- (void)unregisterShortcuts {
    for (NSUInteger i = 0; i < ActionCount; ++i) {
        if (_hotkeys[i]) UnregisterEventHotKey(_hotkeys[i]);
        _hotkeys[i] = NULL;
    }
}

- (OSStatus)registerShortcut:(NSDictionary *)binding at:(Action)action {
    if (!_handler) return eventNotHandledErr;
    EventHotKeyRef ref = NULL;
    OSStatus status = RegisterEventHotKey([binding[@"code"] unsignedIntValue], [binding[@"mods"] unsignedIntValue],
                                         (EventHotKeyID){hotKeySignature, (UInt32)action},
                                         GetApplicationEventTarget(), kEventHotKeyExclusive, &ref);
    if (status == noErr) _hotkeys[action] = ref;
    return status;
}

- (void)registerShortcuts {
    for (NSUInteger i = 0; i < ActionCount; ++i) {
        NSDictionary *shortcut = [self shortcutFor:i];
        if (shortcut && !_hotkeys[i]) [self registerShortcut:shortcut at:i];
    }
}

- (NSMenuItem *)item:(NSString *)title action:(SEL)action menu:(NSMenu *)menu {
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:title action:action keyEquivalent:@""];
    item.target = self;
    [menu addItem:item];
    return item;
}

- (void)installMenu {
    _idleArtwork = StatusArtwork(NO);
    _playingArtwork = StatusArtwork(YES);
    _playSymbol = Symbol(@"play.fill", @"Play", 13);
    _pauseSymbol = Symbol(@"pause.fill", @"Pause", 13);
    _status = [NSStatusBar.systemStatusBar statusItemWithLength:29];
    NSMenu *menu = [NSMenu new];
    menu.autoenablesItems = NO;
    _toggleItem = [self item:@"Play Noise" action:@selector(toggle:) menu:menu];
    [menu addItem:NSMenuItem.separatorItem];
    _levelItem = [self item:@"" action:NULL menu:menu];
    _levelItem.enabled = NO;
    _quieterItem = [self item:@"Quieter" action:@selector(quieter:) menu:menu];
    _quieterItem.image = Symbol(actionSymbols[Quieter], @"Quieter", 13);
    _louderItem = [self item:@"Louder" action:@selector(louder:) menu:menu];
    _louderItem.image = Symbol(actionSymbols[Louder], @"Louder", 13);
    _errorItem = [self item:@"" action:NULL menu:menu];
    _errorItem.enabled = NO;
    _errorItem.image = Symbol(@"exclamationmark.triangle", @"Audio error", 13);
    [menu addItem:NSMenuItem.separatorItem];
    _soundItem = [self item:@"Sound" action:NULL menu:menu];
    _soundItem.image = Symbol(@"waveform", @"Sound", 13);
    NSMenu *sound = [[NSMenu alloc] initWithTitle:@"Sound"];
    sound.autoenablesItems = NO;
    _soundItem.submenu = sound;
    _brownItem = [self item:@"Brown Noise" action:@selector(selectNoise:) menu:sound];
    _whiteItem = [self item:@"White Noise" action:@selector(selectNoise:) menu:sound];
    [sound addItem:NSMenuItem.separatorItem];
    NSMenuItem *heading = [self item:@"Low-pass Cutoff" action:NULL menu:sound];
    heading.enabled = NO;
    heading.toolTip = @"Lower settings soften the sound by reducing higher frequencies.";
    _cutoffItems = [NSMutableArray arrayWithCapacity:presetCount + 1];
    for (NSUInteger i = 0; i < presetCount; ++i) {
        NSMenuItem *item = [self item:CutoffName(cutoffPresets[i]) action:@selector(selectCutoff:) menu:sound];
        item.tag = (NSInteger)cutoffPresets[i];
        [_cutoffItems addObject:item];
    }
    NSMenuItem *custom = [self item:@"Custom…" action:@selector(editCutoff:) menu:sound];
    custom.tag = customCutoffTag;
    [_cutoffItems addObject:custom];
    _settingsItem = [self item:@"Settings…" action:@selector(openSettings:) menu:menu];
    _settingsItem.image = Symbol(@"gearshape", @"Settings", 13);
    [self item:@"Quit Nois" action:@selector(quit:) menu:menu].image = Symbol(@"power", @"Quit", 13);
    _status.menu = menu;
    [self updateMenu];
}

- (void)updateMenu {
    BOOL playing = _audio.active;
    _status.button.image = playing ? _playingArtwork : _idleArtwork;
    _status.button.toolTip = playing ? [@"Nois — " stringByAppendingString:NoiseName(_white)] : @"Nois — Stopped";
    [_status.button setAccessibilityLabel:_status.button.toolTip];
    _toggleItem.image = playing ? _pauseSymbol : _playSymbol;
    _toggleItem.title = playing ? @"Stop Noise" : @"Play Noise";
    [self updateVolumeMenu];
    _errorItem.title = _audio.failure ?: @"";
    _errorItem.hidden = !_audio.failure;
    _brownItem.state = _white ? NSControlStateValueOff : NSControlStateValueOn;
    _whiteItem.state = _white ? NSControlStateValueOn : NSControlStateValueOff;
    BOOL preset = NO;
    for (NSMenuItem *item in _cutoffItems) {
        if (item.tag == customCutoffTag) continue;
        BOOL selected = (NSUInteger)item.tag == _cutoff;
        item.state = selected ? NSControlStateValueOn : NSControlStateValueOff;
        preset |= selected;
    }
    NSMenuItem *custom = _cutoffItems.lastObject;
    custom.state = preset ? NSControlStateValueOff : NSControlStateValueOn;
    custom.title = preset ? @"Custom…" : [NSString stringWithFormat:@"Custom… (%@)", CutoffName(_cutoff)];
}

- (void)updateVolumeMenu {
    _levelItem.title = [NSString stringWithFormat:@"Volume: %lu%%", (unsigned long)_level];
    _quieterItem.enabled = _level > 0;
    _louderItem.enabled = _level < 100;
}

- (void)applySound {
    [_audio setWhite:_white cutoff:_cutoff];
    [self updateMenu];
}

- (void)selectNoise:(NSMenuItem *)sender {
    BOOL white = sender == _whiteItem;
    if (white == _white) return;
    _white = white;
    [_prefs setBool:white forKey:@"WhiteNoise"];
    [self applySound];
    if (_nowPlaying) [self publishNowPlaying:@(_audio.active)];
}

- (BOOL)applyCutoff:(NSInteger)cutoff {
    if (!ValidCutoff(cutoff)) return NO;
    if ((NSUInteger)cutoff == _cutoff) return YES;
    _cutoff = (NSUInteger)cutoff;
    [_prefs setInteger:cutoff forKey:@"CutoffHz"];
    [self applySound];
    return YES;
}

- (void)selectCutoff:(NSMenuItem *)sender { [self applyCutoff:sender.tag]; }

- (void)editCutoff:(id)sender __unused {
    ActivateApp();
    NSAlert *alert = [NSAlert new];
    alert.messageText = @"Low-pass Cutoff";
    alert.informativeText = @"Enter a frequency from 40 to 20,000 Hz. Lower values soften the sound.";
    NSTextField *field = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 180, 24)];
    field.stringValue = [NSString stringWithFormat:@"%lu", (unsigned long)(_cutoff ?: 1000)];
    [field setAccessibilityLabel:@"Cutoff in Hz"];
    alert.accessoryView = field;
    [alert addButtonWithTitle:@"Save"];
    [alert addButtonWithTitle:@"Cancel"];
    alert.window.initialFirstResponder = field;
    while ([alert runModal] == NSAlertFirstButtonReturn) {
        NSScanner *scanner = [NSScanner scannerWithString:field.stringValue];
        NSInteger value = 0;
        if ([scanner scanInteger:&value] && scanner.isAtEnd && value != 0 && [self applyCutoff:value]) return;
        alert.informativeText = @"Enter a whole number from 40 to 20,000 Hz.";
        NSBeep();
    }
}

- (BOOL)changePlayback:(Transport)transport {
    BOOL wasPlaying = _audio.active;
    BOOL play = transport == MediaToggle ? !wasPlaying : transport == MediaPlay;
    BOOL ok = YES;
    if (play && !wasPlaying) {
        ok = [_audio startAtLevel:_level];
        if (ok) _didPlay = YES;
        else if (!_testing) NSBeep();
    } else if (!play && wasPlaying) {
        [_audio stop];
    }
    [self updateMenu];
    [self syncNowPlaying];
    return ok;
}

- (void)performAction:(Action)action {
    if (action == Toggle) {
        [self changePlayback:MediaToggle];
        return;
    }
    NSUInteger level = action == Quieter ? (_level >= 5 ? _level - 5 : 0) : MIN(_level + 5, 100);
    if (level == _level) return;
    _level = level;
    [_prefs setInteger:(NSInteger)level forKey:@"Volume"];
    [_audio setLevel:level];
    [self updateVolumeMenu];
}

- (void)toggle:(id)sender __unused { [self performAction:Toggle]; }
- (void)quieter:(id)sender __unused { [self performAction:Quieter]; }
- (void)louder:(id)sender __unused { [self performAction:Louder]; }
- (void)quit:(id)sender __unused { [NSApp terminate:nil]; }

- (void)refreshShortcutEditor {
    for (NSUInteger i = 0; i < ActionCount; ++i) {
        NSDictionary *binding = [self shortcutFor:i];
        NSString *title = i == _recording ? @"Press keys…" : Describe(binding);
        if (i != _recording && binding && !_hotkeys[i] && _recording == ActionCount) {
            title = [title stringByAppendingString:@"  ⚠"];
        }
        _shortcutButtons[i].title = title;
        [_shortcutButtons[i] setAccessibilityLabel:[NSString stringWithFormat:@"%@ shortcut: %@", labels[i], title]];
    }
    _clearButton.enabled = _recording != ActionCount;
    _mediaButton.state = [_prefs boolForKey:@"UseMediaKey"] ? NSControlStateValueOn : NSControlStateValueOff;
}

- (void)openSettings:(id)sender __unused {
    if (_panel) {
        [self refreshLoginSetting];
        if (!_testing) { ActivateApp(); [_panel makeKeyAndOrderFront:nil]; }
        return;
    }
    _panel = [[ShortcutPanel alloc] initWithContentRect:NSMakeRect(0, 0, 396, 339)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO];
    _panel.title = @"Nois Settings";
    _panel.delegate = self;
    _panel.releasedWhenClosed = NO;
    _panel.floatingPanel = YES;
    for (NSUInteger i = 0; i < ActionCount; ++i) {
        CGFloat y = 295 - i * 35;
        NSImageView *glyph = [NSImageView imageViewWithImage:Symbol(actionSymbols[i], labels[i], 15)];
        glyph.contentTintColor = NSColor.secondaryLabelColor;
        glyph.frame = NSMakeRect(20, y + 1, 23, 24);
        [glyph setAccessibilityElement:NO];
        [_panel.contentView addSubview:glyph];
        NSTextField *label = [NSTextField labelWithString:labels[i]];
        label.frame = NSMakeRect(54, y + 4, 145, 20);
        [_panel.contentView addSubview:label];
        NSButton *record = [NSButton buttonWithTitle:@"" target:self action:@selector(beginRecording:)];
        record.tag = (NSInteger)i;
        record.frame = NSMakeRect(215, y, 161, 27);
        [_panel.contentView addSubview:record];
        _shortcutButtons[i] = record;
    }
    _prompt = [NSTextField wrappingLabelWithString:@"Click a shortcut, then press the new keys."];
    _prompt.font = [NSFont systemFontOfSize:12];
    _prompt.textColor = NSColor.secondaryLabelColor;
    _prompt.frame = NSMakeRect(20, 177, 356, 39);
    [_panel.contentView addSubview:_prompt];
    NSBox *line = [[NSBox alloc] initWithFrame:NSMakeRect(20, 170, 356, 1)];
    line.boxType = NSBoxSeparator;
    [_panel.contentView addSubview:line];
    _mediaButton = [NSButton checkboxWithTitle:@"Use the macOS Play/Pause key (⏯)" target:self action:@selector(changeMediaKey:)];
    _mediaButton.frame = NSMakeRect(20, 139, 356, 22);
    [_panel.contentView addSubview:_mediaButton];
    NSTextField *mediaHint = [NSTextField labelWithString:@"Works when macOS selects Nois in Now Playing."];
    mediaHint.font = [NSFont systemFontOfSize:11];
    mediaHint.textColor = NSColor.secondaryLabelColor;
    mediaHint.frame = NSMakeRect(37, 119, 339, 17);
    [_panel.contentView addSubview:mediaHint];
    NSTextField *loginLabel = [NSTextField labelWithString:@"Open at Login"];
    loginLabel.frame = NSMakeRect(20, 84, 290, 20);
    [_panel.contentView addSubview:loginLabel];
    _loginSwitch = [[NSSwitch alloc] initWithFrame:NSMakeRect(328, 79, 48, 27)];
    _loginSwitch.target = self;
    _loginSwitch.action = @selector(changeLoginSetting:);
    [_loginSwitch setAccessibilityLabel:@"Open at Login"];
    [_panel.contentView addSubview:_loginSwitch];
    _loginHint = [NSTextField wrappingLabelWithString:@""];
    _loginHint.font = [NSFont systemFontOfSize:11];
    _loginHint.textColor = NSColor.secondaryLabelColor;
    _loginHint.frame = NSMakeRect(20, 44, 356, 34);
    [_panel.contentView addSubview:_loginHint];
    _clearButton = [NSButton buttonWithTitle:@"Clear Selected" target:self action:@selector(clearShortcut:)];
    _clearButton.frame = NSMakeRect(17, 14, 126, 28);
    [_panel.contentView addSubview:_clearButton];
    NSButton *done = [NSButton buttonWithTitle:@"Done" target:self action:@selector(closeEditor:)];
    done.frame = NSMakeRect(294, 14, 84, 28);
    done.keyEquivalent = @"\r";
    [_panel.contentView addSubview:done];
    [self refreshShortcutEditor];
    [self refreshLoginSetting];
    [_panel center];
    if (_testing) return;
    ActivateApp();
    [_panel makeKeyAndOrderFront:nil];
}

- (void)beginRecording:(NSButton *)sender {
    if (_recording == ActionCount) [self unregisterShortcuts];
    _recording = (Action)sender.tag;
    __weak BrownApp *weakSelf = self;
    _panel.captureKey = ^(NSEvent *event) { [weakSelf recordKey:event]; };
    _prompt.stringValue = @"Press the new keys. Esc cancels. Changes save automatically.";
    [self refreshShortcutEditor];
}

- (void)finishRecording:(NSString *)message {
    _panel.captureKey = nil;
    _recording = ActionCount;
    [self registerShortcuts];
    [self refreshShortcutEditor];
    _prompt.stringValue = message;
}

- (NSString *)assignShortcut:(NSDictionary *)binding at:(Action)action {
    if (binding) {
        for (NSUInteger i = 0; i < ActionCount; ++i) {
            NSDictionary *other = [self shortcutFor:i];
            if (i != action && [other[@"code"] isEqual:binding[@"code"]] && [other[@"mods"] isEqual:binding[@"mods"]]) {
                return [NSString stringWithFormat:@"Already assigned to %@. Try another shortcut.", labels[i]];
            }
        }
        if ([self registerShortcut:binding at:action] != noErr) return @"That shortcut is unavailable. Try another combination.";
    }
    _bindings[action] = binding ?: @NO;
    [_prefs setObject:_bindings forKey:@"Shortcuts"];
    return nil;
}

- (void)recordKey:(NSEvent *)event {
    if (event.isARepeat || _recording == ActionCount) return;
    if (event.keyCode == kVK_Escape) { [self finishRecording:@"No changes made."]; return; }
    UInt32 mods = 0;
    if (event.modifierFlags & NSEventModifierFlagCommand) mods |= cmdKey;
    if (event.modifierFlags & NSEventModifierFlagControl) mods |= controlKey;
    if (event.modifierFlags & NSEventModifierFlagOption) mods |= optionKey;
    if (event.modifierFlags & NSEventModifierFlagShift) mods |= shiftKey;
    if (!(mods & mainMods) || event.keyCode > 127) {
        _prompt.stringValue = @"Use Control, Option, or Command with another key.";
        return;
    }
    NSString *error = [self assignShortcut:Shortcut(event.keyCode, mods, KeyName(event)) at:_recording];
    if (error) _prompt.stringValue = error;
    else [self finishRecording:@"Shortcut saved. Click another to change it."];
}

- (void)clearShortcut:(id)sender __unused {
    if (_recording == ActionCount) return;
    [self assignShortcut:nil at:_recording];
    [self finishRecording:@"Shortcut cleared."];
}

- (void)closeEditor:(id)sender __unused { [_panel close]; }

- (void)windowDidBecomeKey:(NSNotification *)notification {
    if (notification.object == _panel) [self refreshLoginSetting];
}

- (void)windowDidResignKey:(NSNotification *)notification {
    if (notification.object == _panel && _recording != ActionCount) [self finishRecording:@"No changes made."];
}

- (void)windowWillClose:(NSNotification *)notification {
    if (notification.object != _panel) return;
    if (_recording != ActionCount) [self finishRecording:@""];
    _panel.captureKey = nil;
    _panel = nil;
    _prompt = nil;
    _clearButton = nil;
    _mediaButton = nil;
    _loginSwitch = nil;
    _loginHint = nil;
    for (NSUInteger i = 0; i < ActionCount; ++i) _shortcutButtons[i] = nil;
}

- (void)installMediaControls {
    if (_commands) return;
    MPRemoteCommandCenter *center = MPRemoteCommandCenter.sharedCommandCenter;
    _commands = @[center.togglePlayPauseCommand, center.playCommand, center.pauseCommand, center.stopCommand];
    _commandTokens = [NSMutableArray arrayWithCapacity:MediaCount];
    NSMutableArray *handlers = _testing ? [NSMutableArray arrayWithCapacity:MediaCount] : nil;
    __weak BrownApp *weakSelf = self;
    for (NSUInteger i = 0; i < MediaCount; ++i) {
        MPRemoteCommand *command = _commands[i];
        MPRemoteCommandHandlerStatus (^handler)(MPRemoteCommandEvent *) = ^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *event __unused) {
            void (^apply)(void) = ^{
                BrownApp *app = weakSelf;
                if (app && app->_commands) [app changePlayback:(Transport)i];
            };
            if (NSThread.isMainThread) apply();
            else dispatch_async(dispatch_get_main_queue(), apply);
            return MPRemoteCommandHandlerStatusSuccess;
        };
        if (_testing) [handlers addObject:[handler copy]];
        [_commandTokens addObject:[command addTargetWithHandler:handler]];
        command.enabled = YES;
    }
    _commandHandlers = handlers;
    _nowPlaying = MPNowPlayingInfoCenter.defaultCenter;
    NSURL *iconURL = [NSBundle.mainBundle URLForResource:@"Nois" withExtension:@"icns"];
    NSImage *icon = iconURL ? [[NSImage alloc] initWithContentsOfURL:iconURL] : nil;
    if (icon) {
        _artwork = [[MPMediaItemArtwork alloc] initWithBoundsSize:icon.size requestHandler:^NSImage *(CGSize size __unused) {
            return icon;
        }];
    }
}

- (void)removeMediaControls {
    if (!_commands) return;
    _nowPlaying.nowPlayingInfo = nil;
    _nowPlaying.playbackState = MPNowPlayingPlaybackStateStopped;
    for (NSUInteger i = 0; i < _commands.count; ++i) {
        [_commands[i] removeTarget:_commandTokens[i]];
        _commands[i].enabled = NO;
    }
    _commands = nil;
    _nowPlaying = nil;
    _artwork = nil;
    _commandTokens = nil;
    _commandHandlers = nil;
    _reportedPlaying = nil;
}

- (void)syncNowPlaying {
    if (![_prefs boolForKey:@"UseMediaKey"]) {
        [self removeMediaControls];
        return;
    }
    // Don't take over other media or start noise unexpectedly on a fresh launch.
    if (!_didPlay) return;
    [self installMediaControls];
    NSNumber *playing = @(_audio.active);
    if ([_reportedPlaying isEqual:playing]) return;
    [self publishNowPlaying:playing];
    // Some routes report 'stopped' to MediaPlayer after the engine finishes its fade.
    if (!playing.boolValue) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 240 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            if (self->_nowPlaying && !self->_audio.active && [self->_reportedPlaying isEqual:playing]) {
                [self publishNowPlaying:playing];
            }
        });
    }
}

- (void)publishNowPlaying:(NSNumber *)playing {
    _reportedPlaying = playing;
    NSMutableDictionary *info = [@{
        MPMediaItemPropertyTitle: NoiseName(_white), MPMediaItemPropertyArtist: @"Nois",
        MPNowPlayingInfoPropertyIsLiveStream: @YES,
        MPNowPlayingInfoPropertyMediaType: @(MPNowPlayingInfoMediaTypeAudio),
        MPNowPlayingInfoPropertyPlaybackRate: (playing.boolValue ? @1 : @0)
    } mutableCopy];
    if (_artwork) info[MPMediaItemPropertyArtwork] = _artwork;
    _nowPlaying.nowPlayingInfo = info;
    _nowPlaying.playbackState = playing.boolValue ? MPNowPlayingPlaybackStatePlaying : MPNowPlayingPlaybackStatePaused;
}

- (SMAppServiceStatus)loginStatus {
    return _testing ? _testLoginStatus : SMAppService.mainAppService.status;
}

- (void)refreshLoginSetting {
    if (!_loginSwitch) return;
    BOOL installed = _testing || IsInstalledInApplications();
    SMAppServiceStatus status = installed ? [self loginStatus] : SMAppServiceStatusNotFound;
    _loginSwitch.enabled = installed;
    _loginSwitch.state = status == SMAppServiceStatusEnabled || status == SMAppServiceStatusRequiresApproval
        ? NSControlStateValueOn : NSControlStateValueOff;
    if (!installed) _loginHint.stringValue = @"Move Nois to Applications to use this setting.";
    else if (status == SMAppServiceStatusRequiresApproval)
        _loginHint.stringValue = @"Waiting for approval in System Settings → General → Login Items & Extensions.";
    else _loginHint.stringValue = @"Nois opens in the menu bar without starting playback.";
}

- (void)changeLoginSetting:(NSSwitch *)sender {
    if (!_testing && !IsInstalledInApplications()) {
        [self refreshLoginSetting];
        return;
    }
    BOOL enable = sender.state == NSControlStateValueOn;
    SMAppServiceStatus before = [self loginStatus];
    BOOL registered = before == SMAppServiceStatusEnabled || before == SMAppServiceStatusRequiresApproval;
    NSError *error = nil;
    if (registered != enable) {
        if (_testing) _testLoginStatus = enable ? SMAppServiceStatusEnabled : SMAppServiceStatusNotRegistered;
        else if (enable) [SMAppService.mainAppService registerAndReturnError:&error];
        else [SMAppService.mainAppService unregisterAndReturnError:&error];
    }
    [self refreshLoginSetting];
    if (error) {
        NSLog(@"Nois login setting: %@", error);
        if ((sender.state == NSControlStateValueOn) != enable)
            _loginHint.stringValue = @"Couldn’t update Open at Login. Check Login Items in System Settings.";
    }
}

- (void)changeMediaKey:(NSButton *)sender {
    [_prefs setBool:sender.state == NSControlStateValueOn forKey:@"UseMediaKey"];
    [self syncNowPlaying];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification __unused {
    EventTypeSpec spec = {kEventClassKeyboard, kEventHotKeyPressed};
    OSStatus status = InstallEventHandler(GetApplicationEventTarget(), HotKeyPressed, 1, &spec,
                                          (__bridge void *)self, &_handler);
    if (status != noErr) NSLog(@"Nois: hotkey handler unavailable (%d)", (int)status);
    [self registerShortcuts];
    [self installMenu];
    if (_testing) dispatch_async(dispatch_get_main_queue(), ^{ [self selfTest]; });
    else dispatch_async(dispatch_get_main_queue(), ^{ [self offerLoginItem]; });
}

- (void)offerLoginItem {
    if (!IsInstalledInApplications() || [_prefs boolForKey:@"DidOfferLoginItem"]) return;
    [_prefs setBool:YES forKey:@"DidOfferLoginItem"];
    SMAppService *service = SMAppService.mainAppService;
    if (service.status == SMAppServiceStatusEnabled || service.status == SMAppServiceStatusRequiresApproval) return;
    ActivateApp();
    NSAlert *alert = [NSAlert new];
    alert.icon = NSApp.applicationIconImage;
    alert.messageText = @"Open Nois at login?";
    alert.informativeText = @"Keep Nois in the menu bar when you sign in. It won’t start playing until you ask.";
    [alert addButtonWithTitle:@"Open at Login"];
    [alert addButtonWithTitle:@"Not Now"];
    if ([alert runModal] != NSAlertFirstButtonReturn) return;
    NSError *error = nil;
    [service registerAndReturnError:&error];
    if (service.status == SMAppServiceStatusEnabled) return;
    NSAlert *notice = [NSAlert new];
    notice.messageText = @"Finish setup in System Settings";
    notice.informativeText = @"Go to General → Login Items & Extensions to enable Nois.";
    if (error) NSLog(@"Nois login registration: %@", error);
    [notice runModal];
}

- (void)shutdown {
    [self unregisterShortcuts];
    if (_handler) RemoveEventHandler(_handler);
    _handler = NULL;
    [self removeMediaControls];
    [_audio shutdown];
}

- (void)applicationWillTerminate:(NSNotification *)notification __unused { [self shutdown]; }

- (OSStatus)testHotKey:(Action)action {
    EventRef event = NULL;
    OSStatus status = CreateEvent(NULL, kEventClassKeyboard, kEventHotKeyPressed, GetCurrentEventTime(),
                                  kEventAttributeNone, &event);
    if (status != noErr) return status;
    EventHotKeyID key = {hotKeySignature, (UInt32)action};
    status = SetEventParameter(event, kEventParamDirectObject, typeEventHotKeyID, sizeof(key), &key);
    if (status == noErr) status = SendEventToEventTarget(event, GetApplicationEventTarget());
    ReleaseEvent(event);
    return status;
}

- (void)testFinished:(int)code {
    [self shutdown];
    [_prefs removePersistentDomainForName:_testSuite];
    exit(code);
}

- (void)selfTest {
#define VERIFY(condition, message) do { if (!(condition)) { fprintf(stderr, "FAIL: %s\n", message); [self testFinished:1]; return; } } while (0)
    VERIFY(NSApp.activationPolicy == NSApplicationActivationPolicyAccessory, "app is an accessory with no Dock icon");
    for (NSWindow *window in NSApp.windows) {
        VERIFY(!window.isVisible || window == _status.button.window || window.level == NSStatusWindowLevel,
               "no visible main window (AppKit status windows allowed)");
    }
    VERIFY(_status.button.image == _idleArtwork && _idleArtwork.isTemplate && _toggleItem.image && _settingsItem.image &&
           _quieterItem.image && _louderItem.image && [_toggleItem.title isEqualToString:@"Play Noise"],
           "custom status art and menu symbols load, starts stopped");
    VERIFY(!_commands && [_prefs boolForKey:@"UseMediaKey"], "native media is enabled but no idle takeover");
    VERIFY(_soundItem.submenu && _brownItem.state == NSControlStateValueOn &&
           _cutoffItems.firstObject.state == NSControlStateValueOn && !_white && _cutoff == 0,
           "Sound submenu defaults to Brown Noise, Full Range");
    VERIFY([NSApp sendAction:_whiteItem.action to:self from:_whiteItem] && _white &&
           _whiteItem.state == NSControlStateValueOn && _brownItem.state == NSControlStateValueOff,
           "Sound submenu selects white noise");
    NSMenuItem *preset = _cutoffItems[3];
    VERIFY([NSApp sendAction:preset.action to:self from:preset] && _cutoff == 1000 &&
           preset.state == NSControlStateValueOn, "cutoff preset is checked and applied");
    VERIFY(![self applyCutoff:39] && ![self applyCutoff:20001] && [self applyCutoff:1234] &&
           _cutoffItems.lastObject.state == NSControlStateValueOn, "custom cutoff validates and is checked");
    NSUserDefaults *soundPrefs = [[NSUserDefaults alloc] initWithSuiteName:_testSuite];
    NSDictionary *soundSaved = [soundPrefs persistentDomainForName:_testSuite];
    VERIFY([soundSaved[@"WhiteNoise"] boolValue] && [soundSaved[@"CutoffHz"] integerValue] == 1234,
           "noise color and cutoff saved in preferences");
    for (NSUInteger i = 0; i < ActionCount; ++i) VERIFY(_hotkeys[i], "register default global hotkeys");
    VERIFY([self testHotKey:Louder] == noErr && _level == 40 && [_prefs integerForKey:@"Volume"] == 40,
           "dispatch louder Carbon event and save volume");
    VERIFY([self testHotKey:Quieter] == noErr && _level == 35, "dispatch quieter Carbon event");
    VERIFY([NSApp sendAction:_quieterItem.action to:_quieterItem.target from:_quieterItem] &&
           _level == 30 && [_levelItem.title isEqualToString:@"Volume: 30%"], "menu action updates level");
    VERIFY([_settingsItem.title isEqualToString:@"Settings…"] &&
           [NSApp sendAction:_settingsItem.action to:self from:_settingsItem] &&
           [_panel.title isEqualToString:@"Nois Settings"] &&
           _shortcutButtons[Toggle] && _shortcutButtons[Quieter] && _shortcutButtons[Louder] && _mediaButton,
           "Settings retains all three shortcuts and media controls");
    VERIFY(_loginSwitch.enabled && _loginSwitch.state == NSControlStateValueOff &&
           [_loginHint.stringValue containsString:@"without starting playback"], "Open at Login starts off in test");
    _loginSwitch.state = NSControlStateValueOn;
    VERIFY([NSApp sendAction:_loginSwitch.action to:self from:_loginSwitch] &&
           _loginSwitch.state == NSControlStateValueOn && [self loginStatus] == SMAppServiceStatusEnabled,
           "Settings switch requests login registration and reflects its state");
    _loginSwitch.state = NSControlStateValueOff;
    VERIFY([NSApp sendAction:_loginSwitch.action to:self from:_loginSwitch] &&
           _loginSwitch.state == NSControlStateValueOff && [self loginStatus] == SMAppServiceStatusNotRegistered,
           "Settings switch requests login removal and reflects its state");
    _testLoginStatus = SMAppServiceStatusRequiresApproval;
    [self refreshLoginSetting];
    VERIFY(_loginSwitch.state == NSControlStateValueOn && [_loginHint.stringValue containsString:@"Waiting for approval"],
           "Settings shows pending system approval");
    [_shortcutButtons[Toggle] performClick:nil];
    VERIFY(_recording == Toggle && [_shortcutButtons[Toggle].title isEqualToString:@"Press keys…"], "click starts recording");
    VERIFY([self assignShortcut:[self shortcutFor:Louder] at:Toggle] != nil, "reject duplicate shortcut");
    [_clearButton performClick:nil];
    VERIFY(_panel && _recording == ActionCount && ![self shortcutFor:Toggle], "clear without closing the editor");
    [_shortcutButtons[Toggle] performClick:nil];
    NSEvent *key = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint
        modifierFlags:NSEventModifierFlagCommand | NSEventModifierFlagControl | NSEventModifierFlagOption
        timestamp:0 windowNumber:_panel.windowNumber context:nil characters:@"k"
        charactersIgnoringModifiers:@"k" isARepeat:NO keyCode:kVK_ANSI_K];
    ShortcutPanel *recorder = _panel;
    VERIFY([recorder performKeyEquivalent:key] && _panel && _recording == ActionCount &&
           [_shortcutButtons[Toggle].title isEqualToString:@"⌃⌥⌘K"], "record and display the new combination immediately");
    [self closeEditor:nil];
    VERIFY(!_panel, "close settings, return to menu-only mode");
    NSUserDefaults *readback = [[NSUserDefaults alloc] initWithSuiteName:_testSuite];
    NSArray<NSDictionary *> *saved = [readback persistentDomainForName:_testSuite][@"Shortcuts"];
    VERIFY(_hotkeys[Toggle] && saved.count == ActionCount && [saved[Toggle][@"key"] isEqual:@"K"], "persist shortcut");
    VERIFY([self testHotKey:Toggle] == noErr && _audio.active && _audio.running && _status.button.image == _playingArtwork &&
           [_toggleItem.title isEqualToString:@"Stop Noise"], "toggle starts real audio engine and changes icon");
    VERIFY(_commandTokens.count == MediaCount && _artwork &&
           [_nowPlaying.nowPlayingInfo[MPMediaItemPropertyTitle] isEqual:@"White Noise"] &&
           _nowPlaying.playbackState == MPNowPlayingPlaybackStatePlaying, "MediaPlayer registers transport and publishes artwork");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 650 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        VERIFY(self->_audio.renderedFrames > 1024, "Core Audio pulls generated samples");
        printf("Core Audio render callbacks generated %u white noise frames at muted output.\n", self->_audio.renderedFrames);
        [self selectNoise:self->_brownItem];
        VERIFY([self applyCutoff:0] && self->_audio.running &&
               [self->_nowPlaying.nowPlayingInfo[MPMediaItemPropertyTitle] isEqual:@"Brown Noise"],
               "switch live to brown/full range without restarting the engine");
        MPRemoteCommandHandlerStatus (^pause)(MPRemoteCommandEvent *) = self->_commandHandlers[MediaPause];
        VERIFY(pause(nil) == MPRemoteCommandHandlerStatusSuccess && !self->_audio.active &&
               self->_nowPlaying.playbackState == MPNowPlayingPlaybackStatePaused, "native pause callback stops and updates Now Playing");
        MPRemoteCommandHandlerStatus (^play)(MPRemoteCommandEvent *) = self->_commandHandlers[MediaPlay];
        VERIFY(play(nil) == MPRemoteCommandHandlerStatusSuccess && self->_audio.active, "native play callback resumes");
        MPRemoteCommandHandlerStatus (^toggle)(MPRemoteCommandEvent *) = self->_commandHandlers[MediaToggle];
        VERIFY(toggle(nil) == MPRemoteCommandHandlerStatusSuccess && !self->_audio.active, "native play/pause callback toggles");
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 330 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            VERIFY(!self->_audio.running && self->_audio.renderedFrames == 0 &&
                   [self->_toggleItem.title isEqualToString:@"Play Noise"], "stopped releases audio engine");
            [self openSettings:nil];
            [self->_mediaButton performClick:nil];
            VERIFY(![self->_prefs boolForKey:@"UseMediaKey"] && !self->_commands && !self->_nowPlaying,
                   "disable media key from editor and remove handlers");
            [self closeEditor:nil];
            puts("PASS: Sound submenu, saved noise/cutoff, live switch, shortcut persistence, MediaPlayer and idle teardown.");
            [self testFinished:0];
        });
    });
#undef VERIFY
}
@end

static void ReportLoginItem(BOOL enable) {
    SMAppService *service = SMAppService.mainAppService;
    if (enable && service.status != SMAppServiceStatusEnabled && service.status != SMAppServiceStatusRequiresApproval) {
        NSError *error = nil;
        if (![service registerAndReturnError:&error] && service.status != SMAppServiceStatusEnabled) {
            NSLog(@"Nois login registration: %@", error);
        }
    }
    switch (service.status) {
        case SMAppServiceStatusEnabled: puts("enabled"); break;
        case SMAppServiceStatusNotRegistered: puts("not registered"); break;
        case SMAppServiceStatusRequiresApproval: puts("requires approval in Login Items"); break;
        case SMAppServiceStatusNotFound: puts("not found"); break;
    }
    fflush(stdout);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc == 2 && strcmp(argv[1], "--enable-login") == 0) { ReportLoginItem(YES); return 0; }
        if (argc == 2 && strcmp(argv[1], "--login-status") == 0) { ReportLoginItem(NO); return 0; }
        BOOL testing = argc == 2 && strcmp(argv[1], "--self-test") == 0;
        NSApplication *app = NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        BrownApp *delegate = [[BrownApp alloc] initWithTestMode:testing];
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
