// CFLAGS: -framework Foundation -framework AppKit
#import <AppKit/AppKit.h>
#include <stdio.h>
#define R(...) printf("R " __VA_ARGS__), printf("\n")
static void spinFor(double s){ NSDate *end=[NSDate dateWithTimeIntervalSinceNow:s]; while([end timeIntervalSinceNow]>0){ @autoreleasepool{ NSEvent *e=[NSApp nextEventMatchingMask:NSEventMaskAny untilDate:end inMode:NSDefaultRunLoopMode dequeue:YES]; if(e)[NSApp sendEvent:e]; } } }
static void spin(void){ spinFor(0.7); }
static long place(NSWindow *w){ NSUInteger i=[[NSWindow windowNumbersWithOptions:0] indexOfObject:@([w windowNumber])]; return i==NSNotFound?-1:(long)i; }
static int gone;
@interface W : NSWindow @end
@implementation W
- (void)dealloc { gone++; [super dealloc]; }
@end
static NSWindow *mk(NSString *i){ NSWindow *w=[[W alloc] initWithContentRect:NSMakeRect(100,100,300,200) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO]; [w setReleasedWhenClosed:NO]; [w setTabbingIdentifier:i]; return w; }
static void fr(const char *l, NSWindow *w){ NSRect f=[w frame]; R("%s x %g y %g w %g h %g content %g vis %d key %d place %ld", l, f.origin.x,f.origin.y,f.size.width,f.size.height,[[w contentView] frame].size.height,[w isVisible],[w isKeyWindow],place(w)); }
@interface TC : NSViewController { @public NSWindow *_owner; } @end
static BOOL asked; static BOOL groupNil;
@implementation TC
- (void)loadView { [self setView:[[[NSView alloc] initWithFrame:NSMakeRect(0,0,300,200)] autorelease]]; }
- (void)dealloc { groupNil=[_owner tabGroup]==nil; asked=YES; [super dealloc]; }
@end
static void waitGone(int n){ for(int i=0;i<60 && gone<n;i++) spinFor(0.1); }
int main(void){ setvbuf(stdout,NULL,_IONBF,0); @autoreleasepool {
 [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching]; [NSApp activateIgnoringOtherApps:YES]; spin();
 R("active %d", [NSApp isActive]);
 { // A frames
  NSWindow *p=mk(@"A"),*q=mk(@"A"); [q setFrame:NSMakeRect(160,140,320,240) display:NO]; [p orderFront:nil]; fr("A before p",p);
  [p addTabbedWindow:q ordered:NSWindowAbove]; fr("A added p",p); fr("A added q",q); spin(); fr("A later p",p); fr("A later q",q);
  [p setFrameOrigin:NSMakePoint(130,120)]; fr("A moved p",p); fr("A moved q",q); [[p tabGroup] setSelectedWindow:q]; fr("A selected q",q); fr("A selected p",p); spin(); fr("A selected later q",q); fr("A selected later p",p); [p close]; [q close]; spin(); }
 for(int front=0;front<2;front++){ // B selecting behind another window
  NSWindow *h=mk(@"B"),*i=mk(@"B"),*j=mk(@"B"),*over=mk(@"BO"); [h orderFront:nil]; [h addTabbedWindow:i ordered:NSWindowAbove]; [h addTabbedWindow:j ordered:NSWindowAbove]; spin(); if(front){ [i orderFront:nil]; spin(); }
  [over orderFront:nil]; spin(); R("B%d before over %ld h %ld i %ld j %ld",front,place(over),place(h),place(i),place(j));
  [[h tabGroup] setSelectedWindow:j]; spin(); R("B%d never shown over %ld h %ld i %ld j %ld",front,place(over),place(h),place(i),place(j));
  [over orderFront:nil]; spin(); [[h tabGroup] setSelectedWindow:h]; spin(); R("B%d shown before over %ld h %ld i %ld j %ld",front,place(over),place(h),place(i),place(j)); [over close]; [j close]; [i close]; [h close]; spin(); }
 { // C a key window becomes a tab
  NSWindow *j=mk(@"C"),*k=mk(@"C"),*x=mk(@"C"); [j orderFront:nil]; [j addTabbedWindow:x ordered:NSWindowAbove]; spin(); [k makeKeyAndOrderFront:nil]; spin(); R("C before j key %d main %d k key %d main %d",[j isKeyWindow],[j isMainWindow],[k isKeyWindow],[k isMainWindow]);
  [j addTabbedWindow:k ordered:NSWindowAbove]; R("C at once selected j %d k %d; key j %d k %d",[[j tabGroup] selectedWindow]==j,[[j tabGroup] selectedWindow]==k,[j isKeyWindow],[k isKeyWindow]); spin();
  R("C later selected j %d k %d; key j %d k %d main j %d k %d place j %ld k %ld vis k %d none %d",[[j tabGroup] selectedWindow]==j,[[j tabGroup] selectedWindow]==k,[j isKeyWindow],[k isKeyWindow],[j isMainWindow],[k isMainWindow],place(j),place(k),[k isVisible],[NSApp keyWindow]==nil); [k close]; [x close]; [j close]; spin(); }
 { // D emptied group
  NSWindow *e=mk(@"D"),*h=mk(@"D"),*i=mk(@"D"); [h orderFront:nil]; [h addTabbedWindow:i ordered:NSWindowAbove]; [i orderFront:nil]; spin(); NSWindowTabGroup *g=[[e tabGroup] retain]; R("D group %d count %lu",g!=nil,(unsigned long)[[g windows] count]);
  if([[g windows] count]) [g removeWindow:e]; R("D emptied count %lu same as e %d",(unsigned long)[[g windows] count],[e tabGroup]==g);
  [g addWindow:h]; R("D added count %lu h in g %d selected h %d vis %d",(unsigned long)[[g windows] count],[h tabGroup]==g,[g selectedWindow]==h,[h isVisible]); spin(); R("D later place h %ld i %ld vis h %d i %d",place(h),place(i),[h isVisible],[i isVisible]); [h close]; [i close]; spin(); }
 { // E a selected tab released, never closed
  NSWindow *stays=mk(@"E"); int n=gone; @autoreleasepool { NSWindow *d=mk(@"E"); [d orderFront:nil]; [d addTabbedWindow:stays ordered:NSWindowAbove]; spin(); [d release]; } waitGone(n+1); R("E deallocated %d tabbed %lu place %ld vis %d",gone-n,(unsigned long)[[stays tabbedWindows] count],place(stays),[stays isVisible]); [stays close]; spin(); }
 for(int c=0;c<2;c++){ // L tab group during dealloc
  int n=gone; asked=NO; @autoreleasepool { NSWindow *d=mk(@"L"); TC *t=[[TC alloc] init]; t->_owner=d; [d setContentViewController:t]; [t release]; [d tabGroup]; if(c){ [d orderFront:nil]; spin(); [d close]; } [d release]; } waitGone(n+1); R("L%d deallocated %d asked %d group nil %d",c,gone-n,asked,groupNil); }
 for(int c=0;c<2;c++){ // H tab outliving its window
  int n=gone; NSWindowTab *t; @autoreleasepool { NSWindow *d=mk(@"H"); [d setTitle:@"H title"]; t=[[d tab] retain]; if(c){ [d orderFront:nil]; spin(); [d close]; } [d release]; } waitGone(n+1); R("H%d deallocated %d title nil %d equal %d toolTip nil %d",c,gone-n,[t title]==nil,[[t title] isEqual:@"H title"],[t toolTip]==nil); }
 { // G accessory view
  NSWindow *w=mk(@"G"); NSView *v=[[[NSView alloc] initWithFrame:NSMakeRect(0,0,16,16)] autorelease]; [[w tab] setAccessoryView:v]; R("G alone same %d translates %d",[[w tab] accessoryView]==v,[v translatesAutoresizingMaskIntoConstraints]);
  NSWindow *z=mk(@"G"); [w orderFront:nil]; [w addTabbedWindow:z ordered:NSWindowAbove]; spin(); R("G with bar translates %d superview %d",[v translatesAutoresizingMaskIntoConstraints],[v superview]!=nil); [z close]; [w close]; spin(); }
 { // I removing an unselected tab that was shown before
  NSWindow *a=mk(@"I"),*b=mk(@"I"); [a orderFront:nil]; [a addTabbedWindow:b ordered:NSWindowAbove]; spin(); [[a tabGroup] setSelectedWindow:b]; spin(); BOOL cov=!([a occlusionState]&NSWindowOcclusionStateVisible); NSMutableArray *seen=[NSMutableArray array];
  id o=[[NSNotificationCenter defaultCenter] addObserverForName:NSWindowDidChangeOcclusionStateNotification object:nil queue:nil usingBlock:^(NSNotification *n){ [seen addObject:[n object]==a?@"a":[n object]==b?@"b":@"?"]; }];
  [[b tabGroup] removeWindow:a]; spinFor(1.5); R("I covered %d events %s a visible-state %d b %d place a %ld b %ld vis a %d",cov,[[seen componentsJoinedByString:@","] UTF8String],([a occlusionState]&NSWindowOcclusionStateVisible)!=0,([b occlusionState]&NSWindowOcclusionStateVisible)!=0,place(a),place(b),[a isVisible]);
  [seen removeAllObjects]; [a setFrameOrigin:NSMakePoint(600,500)]; spin(); R("I moved apart events %s a %d",[[seen componentsJoinedByString:@","] UTF8String],([a occlusionState]&NSWindowOcclusionStateVisible)!=0); [[NSNotificationCenter defaultCenter] removeObserver:o]; [a close]; [b close]; spin(); }
 for(int c=0;c<2;c++){ // F moving a tab to its own window
  NSWindow *a=mk(@"F"),*b=mk(@"F"); [a makeKeyAndOrderFront:nil]; [a addTabbedWindow:b ordered:NSWindowAbove]; spin(); R("F%d before key a %d b %d",c,[a isKeyWindow],[b isKeyWindow]); [c?a:b moveTabToNewWindow:nil]; spin(); NSRect s=[[NSScreen mainScreen] visibleFrame]; R("F%d screen x %g top %g",c,s.origin.x,NSMaxY(s)); fr("F a",a); fr("F b",b); [a close]; [b close]; spin(); }
 { // K application occlusion as the only shown tab closes
  for(int t=0;t<10 && ([NSApp occlusionState]&NSApplicationOcclusionStateVisible);t++){ for(NSWindow *w in [[[NSApp windows] copy] autorelease]) [w orderOut:nil]; spin(); }
  BOOL hid=!([NSApp occlusionState]&NSApplicationOcclusionStateVisible); NSWindow *a=mk(@"K"),*b=mk(@"K"); [a orderFront:nil]; [a addTabbedWindow:b ordered:NSWindowAbove]; spin(); BOOL vis=([NSApp occlusionState]&NSApplicationOcclusionStateVisible)!=0; __block int ch=0;
  [[NSNotificationCenter defaultCenter] addObserverForName:NSApplicationDidChangeOcclusionStateNotification object:nil queue:nil usingBlock:^(NSNotification *n){ ch++; }]; [a close]; spin(); R("K hidden first %d visible %d next visible %d changes %d app now %d",hid,vis,[b isVisible],ch,([NSApp occlusionState]&NSApplicationOcclusionStateVisible)!=0); [b close]; spin(); }
 { // J overview
  NSWindow *a=mk(@"J"),*b=mk(@"J"); [a makeKeyAndOrderFront:nil]; [a addTabbedWindow:b ordered:NSWindowAbove]; spin(); [a toggleTabOverview:nil]; R("J on %d",[[a tabGroup] isOverviewVisible]); spinFor(2); R("J on later %d",[[a tabGroup] isOverviewVisible]); [a toggleTabOverview:nil]; R("J off %d",[[a tabGroup] isOverviewVisible]); spinFor(2); R("J off later %d",[[a tabGroup] isOverviewVisible]); }
 { // M a window made its own grandchild, last: it may not return
  NSWindow *a=mk(@"M"),*b=mk(@"M"); [a addChildWindow:b ordered:NSWindowAbove]; R("M start"); @try { [b addChildWindow:a ordered:NSWindowAbove]; R("M returned a parent b %d b parent a %d",[a parentWindow]==b,[b parentWindow]==a); } @catch(NSException *e) { R("M raised"); } }
 R("end"); } return 0; }
