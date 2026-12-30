// Types and clicks into this process's own window, through AppKit's normal paths, and takes pictures.
#import <AppKit/AppKit.h>

static NSWindow *window(void) {
    for (NSWindow *w in NSApp.windows) if (w.visible && w.contentView.bounds.size.width > 400) return w;
    return nil;
}
static void at(double s, void (^what)(void)) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(s * NSEC_PER_SEC)), dispatch_get_main_queue(), what);
}
static void key(CGKeyCode code, CGEventFlags mods) {
    for (int down = 1; down >= 0; down--) {
        CGEventRef e = CGEventCreateKeyboardEvent(NULL, code, down);
        CGEventSetFlags(e, mods);
        [NSApp postEvent:[NSEvent eventWithCGEvent:e] atStart:NO];
        CFRelease(e);
    }
}
static void type(const char *text) {
    for (const char *s = text; *s; s++) {
        NSString *one = [NSString stringWithFormat:@"%c", *s];
        for (NSNumber *t in @[ @(NSEventTypeKeyDown), @(NSEventTypeKeyUp) ])
            [NSApp postEvent:[NSEvent keyEventWithType:t.unsignedIntegerValue location:NSZeroPoint modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime
                                          windowNumber:window().windowNumber context:nil characters:one charactersIgnoringModifiers:one isARepeat:NO keyCode:0] atStart:NO];
    }
}
static void click(double x, double y) {
    NSWindow *w = window();
    NSPoint p = NSMakePoint(x, w.contentView.bounds.size.height - y);
    for (NSNumber *t in @[ @(NSEventTypeMouseMoved), @(NSEventTypeLeftMouseDown), @(NSEventTypeLeftMouseUp) ])
        [NSApp postEvent:[NSEvent mouseEventWithType:t.unsignedIntegerValue location:p modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime
                                        windowNumber:w.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1] atStart:NO];
}
static void picture(NSString *name) {
    #pragma clang diagnostic push
    #pragma clang diagnostic ignored "-Wdeprecated-declarations"
    CGImageRef img = CGWindowListCreateImage(CGRectNull, kCGWindowListOptionIncludingWindow, (CGWindowID)window().windowNumber, kCGWindowImageBoundsIgnoreFraming | kCGWindowImageNominalResolution);
    #pragma clang diagnostic pop
    if (!img) { NSLog(@"no picture"); return; }
    NSData *png = [[[NSBitmapImageRep alloc] initWithCGImage:img] representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    CGImageRelease(img);
    [png writeToFile:[NSString stringWithFormat:@"%s/%@.png", getenv("MEMEHELP_OUT"), name] atomically:YES];
}

void mh_drive_start(void) {
    at(2.0, ^{ picture(@"1-welcome"); click(560, 484); });
    at(2.5, ^{ type("nobody-zz-q9x7"); });
    at(3.0, ^{ key(36, 0); });
    at(5.5, ^{ picture(@"2-unknown-name"); click(560, 484); key(0, kCGEventFlagMaskCommand); });
    at(6.0, ^{ type(getenv("MEMEHELP_USER")); });
    at(6.5, ^{ key(36, 0); });
    // The rows are as high as their descriptions, so the first Pin button can move a little.
    at(16.0, ^{ picture(@"3-galaxy"); click(236, 130); });
    at(17.5, ^{ click(959, 325); });
    at(18.5, ^{ picture(@"4-repositories"); click(324, 130); });
    at(20.0, ^{ picture(@"5-sizes"); click(180, 400); });
    at(23.0, ^{ picture(@"6-one-repository"); click(394, 130); });
    at(24.5, ^{ picture(@"7-charts"); click(479, 130); });
    at(26.0, ^{ picture(@"8-how-it-fits"); click(138, 130); });
    at(32.0, ^{ picture(@"9-my-work"); if (getenv("MEMEHELP_OPEN")) click(862, 320); });
    at(33.5, ^{ [window() performClose:nil]; });
    at(36.0, ^{ printf("window did not close\n"); fflush(stdout); _exit(9); });
}
