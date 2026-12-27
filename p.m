// Certificate view and panels: prints booleans, numbers, and "equal to our own string" only.
#import <Cocoa/Cocoa.h>
#import <SecurityInterface/SFCertificatePanel.h>
#import <SecurityInterface/SFCertificateTrustPanel.h>
#import <SecurityInterface/SFCertificateView.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static NSMutableArray *found;
static void walk(NSView *v, Class c) { if ([v isKindOfClass:c] && !v.isHiddenOrHasHiddenAncestor) [found addObject:v]; for (NSView *s in v.subviews) walk(s, c); }
static NSArray *all(NSWindow *w, Class c) { found = [NSMutableArray array]; walk(w.contentView, c); return found; }
static NSButton *titled(NSWindow *w, NSString *t) { for (NSButton *b in all(w, NSButton.class)) if ([b.title isEqualToString:t]) return b; return nil; }
static BOOL textIn(NSWindow *w, NSString *t) { for (NSTextField *f in all(w, NSTextField.class)) if ([f.stringValue isEqualToString:t]) return YES; return NO; }
static SecCertificateRef cert(const char *p) { return SecCertificateCreateWithData(NULL, (__bridge CFDataRef)[NSData dataWithContentsOfFile:@(p)]); }
static SecTrustRef trust(NSArray *certs) { SecPolicyRef p = SecPolicyCreateBasicX509(); SecTrustRef t = NULL; SecTrustCreateWithCertificates((__bridge CFArrayRef)certs, p, &t); return t; }
static void look(const char *what, NSWindow *w)
{
    int ret = 0, esc = 0, untitled = 0, plain = 0;
    NSArray *b = all(w, NSButton.class);
    for (NSButton *x in b) {
        if ([x.keyEquivalent isEqualToString:@"\r"]) ret++;
        if ([x.keyEquivalent isEqualToString:@"\e"]) esc++;
        if (x.bezelStyle == NSBezelStyleDisclosure) untitled++;
        if (x.bezelStyle == NSBezelStyleHelpButton) plain++;
    }
    int rows = -1; for (NSTableView *t in all(w, NSTableView.class)) { if (rows < 0) rows = 0; rows += (int)t.numberOfRows; }
    printf("  %s: buttons %d return %d escape %d disclosure %d help %d popups %d tables rows %d certviews %d size %.0fx%.0f mask %lx firstcell %d\n", what, (int)b.count, ret, esc, untitled, plain,
        (int)all(w, NSPopUpButton.class).count, rows, (int)all(w, SFCertificateView.class).count, w.frame.size.width, w.frame.size.height, (unsigned long)w.styleMask, w.defaultButtonCell != nil);
}
@interface D : NSObject <NSWindowDelegate> { @public int ended, helped; NSInteger code; void *ctx; BOOL visible, attached, same; BOOL answer; id panel; } @end
@implementation D
- (void)didEnd:(NSWindow *)w returnCode:(NSInteger)c contextInfo:(void *)x { ended++; code = c; ctx = x; visible = w.visible; attached = w.sheetParent != nil; same = w == panel; }
- (BOOL)certificatePanelShowHelp:(SFCertificatePanel *)s { helped++; same = s == panel; return answer; }
@end
static void later(double t, void (^b)(void)) { NSTimer *m = [NSTimer timerWithTimeInterval:t repeats:NO block:^(NSTimer *x) { @try { b(); } @catch (NSException *e) { printf("  exception, NSInternalInconsistency %d InvalidArgument %d\n", [e.name isEqualToString:NSInternalInconsistencyException], [e.name isEqualToString:NSInvalidArgumentException]); } }]; [NSRunLoop.mainRunLoop addTimer:m forMode:NSRunLoopCommonModes]; }
static void spin(double t) { NSDate *e = [NSDate dateWithTimeIntervalSinceNow:t]; while (e.timeIntervalSinceNow > 0) { NSEvent *v = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:.05] inMode:NSDefaultRunLoopMode dequeue:YES]; if (v) [NSApp sendEvent:v]; } }
static void state(const char *w, SFCertificateView *v) { printf("view %s: details %d open %d trust %d editable %d policiesopen %d policies %d cert %d frame %.0fx%.0f intrinsic %.0fx%.0f\n", w, v.detailsDisplayed, v.detailsDisclosed, v.isTrustDisplayed, v.isEditable, v.policiesDisclosed, (int)v.policies.count, v.certificate != NULL, v.frame.size.width, v.frame.size.height, v.intrinsicContentSize.width, v.intrinsicContentSize.height); }
static int session;
// Runs act once, when this session's modal window is on screen, and ends the session by abort if act did not end it.
static void drive(void (^act)(NSWindow *m))
{
    int mine = ++session; __block int step = 0; __block double since = 0;
    NSTimer *t = [NSTimer timerWithTimeInterval:.1 repeats:YES block:^(NSTimer *x) {
        if (mine != session) { [x invalidate]; return; }
        NSWindow *m = NSApp.modalWindow; double now = NSDate.timeIntervalSinceReferenceDate;
        if (step == 0) { if (m.visible) { step = 1; since = now; } return; }
        if (step == 1 && now - since > .5) { step = 2; since = now; @try { act(m); } @catch (NSException *e) { printf("  exception internal %d argument %d\n", [e.name isEqualToString:NSInternalInconsistencyException], [e.name isEqualToString:NSInvalidArgumentException]); } return; }
        if (step == 2 && now - since > .8) { step = 3; [x invalidate]; if (NSApp.modalWindow) { printf("  still open, aborting\n"); [NSApp abortModal]; } }
    }];
    [NSRunLoop.mainRunLoop addTimer:t forMode:NSRunLoopCommonModes];
}
static void key(NSWindow *m, NSString *c, unsigned short code) { NSEvent *e = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:m.windowNumber context:nil characters:c charactersIgnoringModifiers:c isARepeat:NO keyCode:code]; [NSApp postEvent:e atStart:NO]; }
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0);
        [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
        SecCertificateRef ca = cert("ca.der"), leaf = cert("leaf.der");
        NSArray *two = @[(__bridge id)leaf, (__bridge id)ca], *one = @[(__bridge id)leaf];
        NSInteger r;
        // how: 0 default button, 1 button with Escape, 2 cancelOperation, 3 performClose, 4 our default, 5 our alternate, 6 alternate back to nil, our default, 7 Return key, 8 Escape key
        for (int kind = 0; kind < 2; kind++) for (int how = 0; how < 9; how++) {
            SFCertificatePanel *w = kind ? [SFCertificateTrustPanel new] : [SFCertificatePanel new];
            if (how >= 4 && how < 7) { [w setDefaultButtonTitle:@"zdefault"]; [w setAlternateButtonTitle:@"zother"]; }
            if (how == 6) [w setAlternateButtonTitle:nil];
            if (kind && how == 5) [(SFCertificateTrustPanel *)w setInformativeText:@"our explanation"];
            printf("modal kind %d how %d\n", kind, how);
            drive(^(NSWindow *m) {
                if (how == 0 || how > 3) { look("shown", m); printf("  ours: default %d alternate %d (escape %d) message %d informative %d closable %d\n", titled(m, @"zdefault") != nil, titled(m, @"zother") != nil, [titled(m, @"zother").keyEquivalent isEqualToString:@"\e"], textIn(m, @"our message"), textIn(m, @"our explanation"), (m.styleMask & NSWindowStyleMaskClosable) != 0); }
                if (how == 0) [m.defaultButtonCell performClick:nil];
                if (how == 1) for (NSButton *b in all(m, NSButton.class)) if ([b.keyEquivalent isEqualToString:@"\e"]) { [b performClick:nil]; break; }
                if (how == 2) [m cancelOperation:nil];
                if (how == 3) [m performClose:nil];
                if (how == 4 || how == 6) [titled(m, @"zdefault") performClick:nil];
                if (how == 5) [titled(m, @"zother") performClick:nil];
                if (how == 7) key(m, @"\r", 36);
                if (how == 8) key(m, @"\e", 53); });
            r = kind ? [(SFCertificateTrustPanel *)w runModalForTrust:trust(two) message:@"our message"] : [w runModalForTrust:trust(two) showGroup:YES];
            printf("  returned %ld\n", (long)r); session++;
        }
        // The other button of the trust panel shows the certificates.
        { SFCertificateTrustPanel *w = [SFCertificateTrustPanel new]; [w setDefaultButtonTitle:@"zdefault"]; [w setAlternateButtonTitle:@"zother"];
          printf("trust panel, other button\n");
          drive(^(NSWindow *m) { int n = 0; for (NSButton *b in [all(m, NSButton.class) copy]) { if (b.bezelStyle == NSBezelStyleHelpButton || [b.title hasPrefix:@"z"] || [b.keyEquivalent isEqualToString:@"\e"]) continue; n++; [b performClick:nil]; look("after other", m); }
              printf("  others %d, certview in window %d trust %d editable %d\n", n, w.certificateView.window == m, w.certificateView.isTrustDisplayed, w.certificateView.isEditable); [titled(m, @"zdefault") performClick:nil]; });
          r = [w runModalForTrust:trust(two) message:@"our message"]; printf("  returned %ld\n", (long)r); session++; }
        for (int g = 0; g < 2; g++) for (int n = 1; n < 3; n++) { SFCertificatePanel *w = [SFCertificatePanel new]; printf("group %d given %d\n", g, n); drive(^(NSWindow *m) { look("shown", m); printf("  leaf shown %d\n", CFEqual(w.certificateView.certificate, leaf)); [m.defaultButtonCell performClick:nil]; }); r = [w runModalForCertificates:n == 1 ? one : two showGroup:g]; printf("  returned %ld\n", (long)r); session++; }
        { SFCertificateTrustPanel *w = [SFCertificateTrustPanel new]; [w setInformativeText:@"our explanation"]; printf("no message\n"); drive(^(NSWindow *m) { look("shown", m); printf("  informative %d\n", textIn(m, @"our explanation")); [m.defaultButtonCell performClick:nil]; }); r = [w runModalForTrust:trust(two) message:nil]; printf("  returned %ld\n", (long)r); session++; }
        // Help: 0 delegate answers yes, 1 no with anchor, 2 no without anchor, 3 hidden
        for (int k = 0; k < 4; k++) { D *d = [D new]; SFCertificatePanel *w = [SFCertificatePanel new]; d->panel = w; d->answer = k == 0; [w setShowsHelp:k < 3]; if (k == 1) [w setHelpAnchor:@"zanchor"]; w.delegate = (id)d; printf("help %d\n", k);
            drive(^(NSWindow *m) { NSButton *help = nil; for (NSButton *b in all(m, NSButton.class)) if (b.bezelStyle == NSBezelStyleHelpButton) help = b; printf("  button %d\n", help != nil); @try { [help performClick:nil]; } @finally { printf("  helped %d same %d\n", d->helped, d->same); [m.defaultButtonCell performClick:nil]; } });
            [w runModalForCertificates:one showGroup:NO]; session++; }
        printf("PASS end\n");
    }
    return 0;
}
