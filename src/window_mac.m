// What Blood's ui package doesn't do for a Mac window. See src/window.blood.
#import <AppKit/AppKit.h>
#import <QuartzCore/CAMetalLayer.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <objc/runtime.h>
#import <compression.h>
#import <sys/sysctl.h>

static bool asked, doubled, drag_ready, dragging;
static unsigned clicks;
static NSPoint spot;
static CGFloat width;
static NSMenuItem *settings;
static NSString *dropped;

static void wake(void) {
    [NSApp postEvent:[NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0 timestamp:0
        windowNumber:0 context:nil subtype:0 data1:0 data2:0] atStart:NO];
}

@interface TransfuseMenu : NSObject
@end
@implementation TransfuseMenu
- (void)settings:(id)sender { asked = true; }
// The system went light or dark. An event of its own wakes the app, which then asks for it.
- (void)observeValueForKeyPath:(NSString *)path ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    wake();
}
@end

static NSWindow *window(void) {
    if (NSApp.mainWindow) return NSApp.mainWindow;
    for (NSWindow *w in NSApp.windows) if (w.isVisible && w.styleMask & NSWindowStyleMaskTitled) return w;
    return nil;
}

// Does what the user chose for a double-click in System Settings, Desktop & Dock.
void transfuse_window_zoom(void) {
    NSString *want = [NSUserDefaults.standardUserDefaults stringForKey:@"AppleActionOnDoubleClick"];
    if ([want isEqualToString:@"None"]) return;
    if ([want isEqualToString:@"Minimize"]) [window() performMiniaturize:nil];
    else [window() performZoom:nil];
}

void transfuse_window_hold(void) {}
void transfuse_window_inside(void) {}

// The zoom doesn't change the size of a Mac window.
void transfuse_window_fit(float *w, float *h, float zoom) {
    NSSize room = NSScreen.mainScreen.visibleFrame.size;
    if (room.width < 1 || room.height < 1) return;
    *w = fminf(*w, room.width), *h = fminf(*h, room.height);
}

bool transfuse_window_size(float *w, float *h) {
    NSWindow *now = window();
    if (!now || now.styleMask & NSWindowStyleMaskFullScreen) return false;
    NSSize size = [now contentRectForFrameRect:now.frame].size;
    *w = size.width, *h = size.height;
    return true;
}

// A double-click on the top of the window does this, and so does the green button with Option.
bool transfuse_window_maximised(void) { return window().isZoomed; }
void transfuse_window_maximise(void) { if (!window().isZoomed) [window() zoom:nil]; }

// The name of a request is a field in the title bar, where macOS moves the window before the app sees the drag. So the window
// can't be moved while the mouse is over the field. This counts from the top left, and a width of 0 means there is no field.
void transfuse_window_field(float x, float y, float w, float h) {
    NSWindow *now = window();
    // A drag that has begun goes on as it is.
    if (!now || NSEvent.pressedMouseButtons) return;
    NSPoint at = now.mouseLocationOutsideOfEventStream;
    at.y = now.contentView.frame.size.height - at.y;
    bool move = !NSPointInRect(at, NSMakeRect(x, y, w, h));
    if (now.movable != move) now.movable = move;
}

// The window keeps presses in its title bar to itself, so that it can be dragged. This only looks at them.
static void look(NSEvent *e) {
    NSWindow *w = e.window;
    clicks = (unsigned)e.clickCount;
    if (e.clickCount != 2 || !w || w.styleMask & NSWindowStyleMaskFullScreen) return;
    NSView *frame = w.contentView.superview;
    // Not the window's own three buttons.
    if (![[frame hitTest:[frame convertPoint:e.locationInWindow fromView:nil]] isDescendantOf:w.contentView]) return;
    spot = NSMakePoint(e.locationInWindow.x, w.contentView.frame.size.height - e.locationInWindow.y);
    width = w.contentView.frame.size.width;
    doubled = true;
}

bool transfuse_window_doubled(float *x, float *y, float *w) {
    if (!doubled) return false;
    doubled = false;
    *x = spot.x, *y = spot.y, *w = width;
    return true;
}

unsigned transfuse_window_clicks(void) {
    unsigned n = clicks;
    clicks = 0;
    return n;
}

// Blood asks which letter a key has without Command. A Cyrillic or Greek keyboard then says с instead of c, and nothing is
// copied. With Command, such a keyboard has the letters from A to Z.
static NSString *(*letters)(NSEvent *, SEL, NSEventModifierFlags);
static NSString *latin(NSEvent *e, SEL me, NSEventModifierFlags with) {
    NSString *is = letters(e, me, with);
    if (with || !(e.modifierFlags & NSEventModifierFlagCommand) || !is.length || [is characterAtIndex:0] < 128) return is;
    return letters(e, me, NSEventModifierFlagCommand);
}

// Blood keeps every key from macOS. The shortcut for the next keyboard layout, such as Command-Space, then does nothing,
// because macOS looks for it while the app handles the keys. So Space with Command or Control goes to macOS too, and so
// does each press and release of Command and the like, without which macOS ignores the Space.
static NSEvent *(*next)(NSApplication *, SEL, NSEventMask, NSDate *, NSRunLoopMode, BOOL);
static NSEvent *shared(NSApplication *app, SEL me, NSEventMask mask, NSDate *until, NSRunLoopMode mode, BOOL take) {
    NSEvent *e = next(app, me, mask, until, mode, take);
    bool space = e.type == NSEventTypeKeyDown && e.keyCode == 49 && e.modifierFlags & (NSEventModifierFlagCommand | NSEventModifierFlagControl);
    if (take && (space || e.type == NSEventTypeFlagsChanged)) [app sendEvent:e];
    return e;
}

static NSString *dropped_path(id<NSDraggingInfo> info) {
    NSArray<NSURL *> *urls = [info.draggingPasteboard readObjectsForClasses:@[NSURL.class]
        options:@{ NSPasteboardURLReadingFileURLsOnlyKey: @YES }];
    for (NSURL *url in urls) {
        if (url.hasDirectoryPath) continue;
        NSString *ext = url.pathExtension.lowercaseString;
        if ([ext isEqualToString:@"json"] || [ext isEqualToString:@"yaml"] || [ext isEqualToString:@"yml"] || [ext isEqualToString:@"zip"])
            return url.path;
    }
    return nil;
}

static NSDragOperation drag_enter(id self, SEL _cmd, id<NSDraggingInfo> info) {
    bool ok = dropped_path(info) != nil;
    if (dragging != ok) {
        dragging = ok;
        wake();
    }
    return ok ? NSDragOperationCopy : NSDragOperationNone;
}

static void drag_exit(id self, SEL _cmd, id<NSDraggingInfo> info) {
    if (dragging) {
        dragging = false;
        wake();
    }
}

static BOOL drag_perform(id self, SEL _cmd, id<NSDraggingInfo> info) {
    dragging = false;
    NSString *path = dropped_path(info);
    if (!path.length) {
        wake();
        return NO;
    }
    dropped = path;
    [NSApp activate];
    wake();
    return YES;
}

static void enable_drop(void) {
    if (drag_ready) return;
    NSWindow *w = window();
    // The window passes a drag on to its delegate, which is Blood's own class. The views are left as they are.
    Class cls = [w.delegate class];
    if (!cls) return;
    class_addMethod(cls, @selector(draggingEntered:), (IMP)drag_enter, "Q@:@");
    class_addMethod(cls, @selector(draggingUpdated:), (IMP)drag_enter, "Q@:@");
    class_addMethod(cls, @selector(draggingExited:), (IMP)drag_exit, "v@:@");
    class_addMethod(cls, @selector(draggingEnded:), (IMP)drag_exit, "v@:@");
    class_addMethod(cls, @selector(performDragOperation:), (IMP)drag_perform, "B@:@");
    [w registerForDraggedTypes:@[NSPasteboardTypeFileURL]];
    drag_ready = true;
}

// Each buffer has all the pixels of the window, and macOS keeps the third one once it was needed. Blood asks for three.
static void two_buffers(NSView *v) {
    if ([v.layer isKindOfClass:CAMetalLayer.class]) ((CAMetalLayer *)v.layer).maximumDrawableCount = 2;
    for (NSView *inner in v.subviews) two_buffers(inner);
}

// Puts Settings at the top of the app's menu, and looks for double-clicks and for a change to light or dark.
void transfuse_window_start(void) {
    static TransfuseMenu *target;
    enable_drop();
    two_buffers(window().contentView);
    NSMenu *menu = NSApp.mainMenu.itemArray.firstObject.submenu;
    if (target || !menu) return;
    target = [TransfuseMenu new];
    letters = (void *)method_setImplementation(class_getInstanceMethod(NSEvent.class, @selector(charactersByApplyingModifiers:)), (IMP)latin);
    next = (void *)method_setImplementation(class_getInstanceMethod(NSApplication.class, @selector(nextEventMatchingMask:untilDate:inMode:dequeue:)), (IMP)shared);
    [NSApp addObserver:target forKeyPath:@"effectiveAppearance" options:0 context:NULL];
    [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskLeftMouseDown handler:^(NSEvent *e) { look(e); return e; }];
    settings = [[NSMenuItem alloc] initWithTitle:@"Settings…" action:@selector(settings:) keyEquivalent:@","];
    settings.target = target;
    [menu insertItem:settings atIndex:0];
    [menu insertItem:NSMenuItem.separatorItem atIndex:1];
}

void transfuse_window_keys(unsigned ch, bool shift) {
    // A capital goes with Shift in a menu.
    NSString *key = ch ? [NSString stringWithFormat:@"%C", (unichar)ch] : @"";
    if (shift) key = key.uppercaseString;
    NSEventModifierFlags with = NSEventModifierFlagCommand | (shift ? NSEventModifierFlagShift : 0);
    if ([settings.keyEquivalent isEqualToString:key] && settings.keyEquivalentModifierMask == with) return;
    settings.keyEquivalent = key;
    settings.keyEquivalentModifierMask = with;
}

// Whether the system is light. The window has an appearance of its own, so this one is the system's.
bool transfuse_window_light(void) {
    NSAppearance *now = [NSApplication sharedApplication].effectiveAppearance;
    return [[now bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]] isEqualToString:NSAppearanceNameAqua];
}

// What was picked: nothing while the dialog is open, and empty if the user changed their mind.
static NSString *picked;

static NSString *text(const unsigned char *at, size_t n) { return [[NSString alloc] initWithBytes:at length:n encoding:NSUTF8StringEncoding] ?: @""; }

// Asks for a file to import (0), any file (1), a folder (2) or where to save one (3). The dialog belongs to the window, so it
// has the keyboard from the start. The app goes on in the meantime.
bool transfuse_window_pick(int kind, const unsigned char *title, size_t title_n, const unsigned char *name, size_t name_n) {
    NSWindow *w = window();
    if (!w || w.attachedSheet) return false;
    NSSavePanel *panel = kind == 3 ? [NSSavePanel savePanel] : [NSOpenPanel openPanel];
    panel.message = text(title, title_n);
    if (kind == 3) panel.nameFieldStringValue = text(name, name_n);
    if (kind == 2) {
        ((NSOpenPanel *)panel).canChooseFiles = NO;
        ((NSOpenPanel *)panel).canChooseDirectories = YES;
        panel.canCreateDirectories = YES;
    }
    if (kind == 0) {
        NSMutableArray *types = [NSMutableArray new];
        for (NSString *one in @[@"public.json", @"public.yaml", @"public.zip-archive"]) {
            UTType *type = [UTType typeWithIdentifier:one];
            if (type) [types addObject:type];
        }
        panel.allowedContentTypes = types;
    }
    picked = nil;
    // When a sheet of the dialog's own closes, such as Go to Folder, macOS leaves no window with the keyboard. The dialog takes it back.
    id back = [NSNotificationCenter.defaultCenter addObserverForName:NSWindowDidEndSheetNotification object:panel queue:nil usingBlock:^(NSNotification *n) {
        dispatch_async(dispatch_get_main_queue(), ^{ if (panel.visible) [panel makeKeyWindow]; });
    }];
    [panel beginSheetModalForWindow:w completionHandler:^(NSModalResponse how) {
        [NSNotificationCenter.defaultCenter removeObserver:back];
        picked = how == NSModalResponseOK ? panel.URL.path ?: @"" : @"";
        // The window doesn't always get the keyboard back by itself either.
        dispatch_async(dispatch_get_main_queue(), ^{ if (NSApp.active && !w.attachedSheet) [w makeKeyWindow]; });
    }];
    return true;
}

// The length of the path that was picked, 0 if there is none, or -1 while the dialog is open.
int transfuse_window_picked(unsigned char *out, size_t n) {
    if (!picked) return -1;
    size_t size = [picked lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    if (size > n) return 0;
    memcpy(out, picked.UTF8String, size);
    return (int)size;
}

// Whether an importable file is currently being dragged over the window.
bool transfuse_window_dragging(void) {
    enable_drop();
    return dragging;
}

// The length of the path of a file dropped on the window, or 0 if there is none.
int transfuse_window_dropped(unsigned char *out, size_t n) {
    enable_drop();
    if (!dropped) return 0;
    NSString *path = dropped;
    dropped = nil;
    size_t size = [path lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    if (!size || size > n) return 0;
    memcpy(out, path.UTF8String, size);
    return (int)size;
}

// Only Windows needs these.
void transfuse_window_console(void) {}
int transfuse_window_path(unsigned char *out, size_t n) {
    NSString *path = NSBundle.mainBundle.executablePath.stringByResolvingSymlinksInPath;
    size_t length = [path lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    if (!length || length > n) return 0;
    memcpy(out, path.UTF8String, length);
    return (int)length;
}
bool transfuse_window_intel(void) {
    int arm = 0;
    size_t size = sizeof arm;
    return sysctlbyname("hw.optional.arm64", &arm, &size, NULL, 0) || !arm;
}
int transfuse_keys_load(const unsigned char *path, size_t n, const unsigned char *pass, size_t pass_n, unsigned char *print, size_t print_n) { return 4; }
void transfuse_keys_clear(void) {}

// See src/keys.blood.
long long transfuse_keys_utf8(const unsigned char *name, size_t name_n, const unsigned char *text, size_t n, unsigned char *out, size_t out_n) {
    NSString *word = [[NSString alloc] initWithBytes:name length:name_n encoding:NSASCIIStringEncoding];
    CFStringEncoding from = word ? CFStringConvertIANACharSetNameToEncoding((__bridge CFStringRef)word) : kCFStringEncodingInvalidId;
    // Without a mark that says otherwise, the lower byte comes first, as browsers have it.
    if (from == kCFStringEncodingUTF16 && !(n > 1 && text[0] == 254 && text[1] == 255)) from = kCFStringEncodingUTF16LE;
    if (from == kCFStringEncodingInvalidId) return 0;
    NSData *got = [[[NSString alloc] initWithBytes:text length:n encoding:CFStringConvertEncodingToNSStringEncoding(from)] dataUsingEncoding:NSUTF8StringEncoding];
    const unsigned char *bytes = got.bytes;
    size_t size = got.length, skip = size > 2 && bytes[0] == 0xef && bytes[1] == 0xbb && bytes[2] == 0xbf ? 3 : 0;
    if (size > skip && size - skip == out_n) memcpy(out, bytes + skip, out_n);
    return (long long)(size - skip);
}

long long transfuse_keys_inflate(const unsigned char *from, size_t n, unsigned char *out, size_t out_n) {
    return (long long)compression_decode_buffer(out, out_n, from, n, NULL, COMPRESSION_ZLIB);
}

// Whether Settings was picked since the last time.
bool transfuse_window_settings(void) {
    bool was = asked;
    asked = false;
    return was;
}
