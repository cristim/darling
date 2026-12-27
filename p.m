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
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0);
        [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
        SecCertificateRef ca = cert("ca.der"), leaf = cert("leaf.der");
        NSArray *two = @[(__bridge id)leaf, (__bridge id)ca], *one = @[(__bridge id)leaf];
        SFCertificateView *v = [[SFCertificateView alloc] initWithFrame:NSMakeRect(0, 0, 400, 300)];
        state("new", v); [v setCertificate:leaf]; state("cert", v); printf("same cert %d\n", v.certificate == leaf);
        [v setEditableTrust:YES]; state("editable", v); [v setDisplayTrust:NO]; state("editable, no trust", v); [v setEditableTrust:NO]; state("not editable", v);
        [v setDisplayTrust:YES]; state("trust", v); [v setEditableTrust:YES]; [v setEditableTrust:NO]; state("editable and back", v);
        [v setDetailsDisclosed:YES]; state("open", v); [v setPoliciesDisclosed:YES]; state("policies open", v); [v setCertificate:ca]; state("other cert", v);
        [v setDisplayDetails:NO]; state("no details", v); [v setDisplayDetails:YES]; state("details again", v);
        [v setPolicies:(__bridge id)SecPolicyCreateSSL(true, NULL)]; state("one policy", v); [v setPolicies:@[(__bridge id)SecPolicyCreateSSL(true, NULL), (__bridge id)SecPolicyCreateBasicX509()]]; state("two policies", v); [v setPolicies:nil]; state("nil policies", v);
        printf("notification name equals %d\n", [SFCertificateViewDisclosureStateDidChange isEqualToString:@"SFCertificateViewDisclosureStateDidChange"]);
        __block int notes = 0; [NSNotificationCenter.defaultCenter addObserverForName:SFCertificateViewDisclosureStateDidChange object:v queue:nil usingBlock:^(NSNotification *n) { notes++; }];
        [v setDetailsDisclosed:NO]; [v setDetailsDisclosed:NO]; [v setDetailsDisclosed:YES]; [v setPoliciesDisclosed:NO]; printf("notifications %d\n", notes);

        SFCertificatePanel *p = SFCertificatePanel.sharedCertificatePanel; SFCertificateTrustPanel *q = SFCertificateTrustPanel.sharedCertificateTrustPanel;
        printf("shared %d %d different %d view %d %d help %d anchor %d policies %d informative %d\n", p == SFCertificatePanel.sharedCertificatePanel, q == SFCertificateTrustPanel.sharedCertificateTrustPanel, (id)p != (id)q, p.certificateView != nil, q.certificateView != nil, p.showsHelp, p.helpAnchor != nil, (int)p.policies.count, q.informativeText != nil);
        printf("shared through subclass: panel class %d\n", [[SFCertificateTrustPanel sharedCertificatePanel] isKindOfClass:SFCertificateTrustPanel.class]);
        NSWindow *host = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 700, 500) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; host.releasedWhenClosed = NO; [host makeKeyAndOrderFront:nil];
        NSInteger r;
        for (int kind = 0; kind < 2; kind++) for (int how = 0; how < 7; how++) {
            SFCertificatePanel *w = kind ? [SFCertificateTrustPanel new] : [SFCertificatePanel new];
            if (how >= 4) { [w setDefaultButtonTitle:@"zdefault"]; [w setAlternateButtonTitle:@"zother"]; }
            if (how == 6) [w setAlternateButtonTitle:nil];
            if (kind && how == 5) [(SFCertificateTrustPanel *)w setInformativeText:@"our explanation"];
            printf("modal kind %d how %d\n", kind, how);
            later(1, ^{
                NSWindow *m = NSApp.modalWindow;
                printf("  modal %d is panel %d is NSPanel %d is SFCertificatePanel %d windows %d subviews %d\n", m != nil, m == w, [m isKindOfClass:NSPanel.class], [m isKindOfClass:SFCertificatePanel.class], (int)NSApp.windows.count, (int)m.contentView.subviews.count);
                if (!m) return;
                look("shown", m);
                printf("  ours: default %d alternate %d message %d informative %d sheet %d\n", titled(m, @"zdefault") != nil, titled(m, @"zother") != nil, textIn(m, @"our message"), textIn(m, @"our explanation"), m.attachedSheet != nil);
                SFCertificateView *cv = w.certificateView;
                if (cv) printf("  certview trust %d editable %d open %d %d in window %d\n", cv.isTrustDisplayed, cv.isEditable, cv.detailsDisclosed, cv.policiesDisclosed, cv.window == m);
                if (how == 0) [m.defaultButtonCell performClick:nil];
                if (how == 1) for (NSButton *b in all(m, NSButton.class)) if ([b.keyEquivalent isEqualToString:@"\e"]) { [b performClick:nil]; break; }
                if (how == 2) [m cancelOperation:nil];
                if (how == 3) [m performClose:nil];
                if (how == 4 || how == 6) [titled(m, @"zdefault") performClick:nil];
                if (how == 5) [titled(m, @"zother") performClick:nil]; });
            later(2, ^{ if (NSApp.modalWindow) { printf("  still open, aborting\n"); [NSApp abortModal]; } });
            r = kind ? [(SFCertificateTrustPanel *)w runModalForTrust:trust(two) message:@"our message"] : [w runModalForTrust:trust(two) showGroup:YES];
            printf("  returned %ld visible %d windows shown %d\n", (long)r, w.visible, (int)[[NSApp.windows filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"visible == YES"]] count]);
        }
        printf("PASS modal\n");
        for (int g = 0; g < 2; g++) for (int n = 1; n < 3; n++) { SFCertificatePanel *w = [SFCertificatePanel new]; later(.6, ^{ printf("group %d given %d\n", g, n); NSWindow *m = NSApp.modalWindow; look("shown", m); printf("  view cert is leaf %d open %d %d trust %d editable %d\n", CFEqual(w.certificateView.certificate, leaf), w.certificateView.detailsDisclosed, w.certificateView.policiesDisclosed, w.certificateView.isTrustDisplayed, w.certificateView.isEditable); [NSApp stopModalWithCode:7]; }); later(2, ^{ if (NSApp.modalWindow) [NSApp abortModal]; }); r = [w runModalForCertificates:n == 1 ? one : two showGroup:g]; printf("  returned %ld\n", (long)r); [w orderOut:nil]; }
        // Trust panel content, informative text.
        { SFCertificateTrustPanel *w = [SFCertificateTrustPanel new]; [w setInformativeText:@"our explanation"]; later(.6, ^{ NSWindow *m = NSApp.modalWindow; look("trust, informative", m); printf("  informative shown %d certview %d\n", textIn(m, @"our explanation"), w.certificateView != nil); if (w.certificateView) printf("  trust %d editable %d visible %d\n", w.certificateView.isTrustDisplayed, w.certificateView.isEditable, w.certificateView.window == m && !w.certificateView.isHiddenOrHasHiddenAncestor); [NSApp stopModalWithCode:7]; }); later(2, ^{ if (NSApp.modalWindow) [NSApp abortModal]; }); [w runModalForTrust:trust(two) message:nil]; [w orderOut:nil]; }
        // Sheets.
        for (int kind = 0; kind < 3; kind++) {
            D *d = [D new]; SFCertificatePanel *w = kind == 2 ? [SFCertificateTrustPanel new] : [SFCertificatePanel new]; d->panel = w; [w setDefaultButtonTitle:@"zdefault"];
            SEL s = @selector(didEnd:returnCode:contextInfo:);
            if (kind == 0) [w beginSheetForWindow:host modalDelegate:d didEndSelector:s contextInfo:&notes certificates:two showGroup:NO];
            if (kind == 1) [w beginSheetForWindow:host modalDelegate:d didEndSelector:s contextInfo:&notes trust:trust(two) showGroup:YES];
            if (kind == 2) [(SFCertificateTrustPanel *)w beginSheetForWindow:host modalDelegate:d didEndSelector:s contextInfo:&notes trust:trust(two) message:@"our message"];
            spin(.8); NSWindow *m = host.attachedSheet; printf("sheet %d attached %d is panel %d\n", kind, m != nil, m == w); if (m) look("shown", m); [titled(m, @"zdefault") performClick:nil]; spin(.8);
            printf("  ended %d code %ld ctx %d visible in callback %d attached %d same %d now visible %d attached %d\n", d->ended, (long)d->code, d->ctx == &notes, d->visible, d->attached, d->same, w.visible, host.attachedSheet != nil);
        }
        // Help.
        for (int k = 0; k < 3; k++) { D *d = [D new]; SFCertificatePanel *w = [SFCertificatePanel new]; d->panel = w; d->answer = k == 0; [w setShowsHelp:YES]; if (k == 1) [w setHelpAnchor:@"zanchor"]; w.delegate = (id)d; printf("help %d shows %d anchor %d\n", k, w.showsHelp, [w.helpAnchor isEqualToString:@"zanchor"]);
            later(.6, ^{ NSWindow *m = NSApp.modalWindow; look("shown", m); for (NSButton *b in all(m, NSButton.class)) if (b.bezelStyle == NSBezelStyleHelpButton) { @try { [b performClick:nil]; } @finally { printf("  helped %d same %d\n", d->helped, d->same); } } }); later(1.2, ^{ [NSApp stopModalWithCode:7]; }); [w runModalForCertificates:one showGroup:NO]; [w orderOut:nil]; }
        { SFCertificatePanel *w = [SFCertificatePanel new]; @try { r = -9; later(.8, ^{ [NSApp stopModalWithCode:7]; }); r = [w runModalForCertificates:@[] showGroup:NO]; printf("empty array %ld\n", (long)r); } @catch (NSException *e) { printf("empty array raises, InvalidArgument %d Range %d\n", [e.name isEqualToString:NSInvalidArgumentException], [e.name isEqualToString:NSRangeException]); } }
        printf("PASS end\n");
    }
    return 0;
}
