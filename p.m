// Public behaviour of CNContactViewController, CNContactPicker and CNContactProperty. No contact store is used.
#import <Cocoa/Cocoa.h>
#import <Contacts/Contacts.h>
#import <ContactsUI/ContactsUI.h>
#define S(x) ([[NSString stringWithFormat:@"%@", (x)] UTF8String])
@interface D : NSObject <CNContactPickerDelegate> @end
@implementation D
- (void)contactPicker:(CNContactPicker *)p didSelectContact:(CNContact *)c { puts("didSelectContact"); }
- (void)contactPickerWillClose:(CNContactPicker *)p { puts("willClose"); }
- (void)contactPickerDidClose:(CNContactPicker *)p { puts("didClose"); }
@end
static void spin(double t) { NSDate *end = [NSDate dateWithTimeIntervalSinceNow:t]; while (end.timeIntervalSinceNow > 0) { NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.05] inMode:NSDefaultRunLoopMode dequeue:YES]; if (e) [NSApp sendEvent:e]; } }
int main(void) { @autoreleasepool { setbuf(stdout, NULL); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory]; [NSApp finishLaunching];
	dispatch_async(dispatch_get_global_queue(0, 0), ^{ sleep(90); puts("TIMEOUT"); exit(0); });
	printf("super card=%s picker=%s property=%s\n", S([CNContactViewController superclass]), S([CNContactPicker superclass]), S([CNContactProperty superclass]));
	CNContactViewController *v = [[CNContactViewController alloc] init]; printf("contact=%s title=%s preferred=%s\n", S(v.contact), S(v.title), S(NSStringFromSize(v.preferredContentSize)));
	@try { NSView *w = v.view; printf("view frame=%s fitting=%s flipped=%d\n", S(NSStringFromRect(w.frame)), S(NSStringFromSize(w.fittingSize)), w.isFlipped); } @catch (NSException *x) { printf("view raised %s\n", S(x.name)); }
	CNMutableContact *c = [CNMutableContact new]; c.givenName = @"Ann"; c.familyName = @"Lee"; c.phoneNumbers = @[[CNLabeledValue labeledValueWithLabel:CNLabelHome value:[CNPhoneNumber phoneNumberWithStringValue:@"1"]]];
	@try { v.contact = c; printf("contact same=%d class=%s equal=%d\n", v.contact == c, S([v.contact class]), [v.contact isEqual:c]); spin(2); printf("view frame=%s fitting=%s preferred=%s\n", S(NSStringFromRect(v.view.frame)), S(NSStringFromSize(v.view.fittingSize)), S(NSStringFromSize(v.preferredContentSize))); } @catch (NSException *x) { printf("contact raised %s\n", S(x.name)); }
	@try { NSWindow *win = [NSWindow windowWithContentViewController:v]; [win orderFront:nil]; spin(2); printf("window content=%s responder accepts=%d\n", S(NSStringFromRect(win.contentView.frame)), v.acceptsFirstResponder); [win orderOut:nil]; } @catch (NSException *x) { printf("window raised %s\n", S(x.name)); }
	@try { v.contact = nil; printf("nil contact=%s\n", S(v.contact)); } @catch (NSException *x) { printf("nil raised %s\n", S(x.name)); }
	id<CNKeyDescriptor> k = [CNContactViewController descriptorForRequiredKeys]; printf("required conforms=%d full available=%d\n", [k conformsToProtocol:@protocol(CNKeyDescriptor)], [c areKeysAvailable:@[k]]);
	CNContactPicker *p = [CNContactPicker new]; D *d = [D new]; p.delegate = d; printf("picker displayed=%s enabling=%s selection=%s property=%s delegate=%d\n", S(p.displayedKeys), S(p.predicateForEnablingContact), S(p.predicateForSelectionOfContact), S(p.predicateForSelectionOfProperty), p.delegate == d);
	p.displayedKeys = @[CNContactPhoneNumbersKey]; NSWindow *win = [[NSWindow alloc] initWithContentRect:NSMakeRect(300, 300, 300, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [win orderFront:nil];
	NSUInteger before = NSApp.windows.count; @try { [p showRelativeToRect:win.contentView.bounds ofView:win.contentView preferredEdge:NSRectEdgeMaxX]; puts("shown"); spin(3); for (NSWindow *o in NSApp.windows) if (o != win && o.isVisible) printf("window %s content=%s\n", S(NSStringFromRect(o.frame)), S(NSStringFromRect(o.contentView.frame))); printf("new windows=%lu\n", (unsigned long)(NSApp.windows.count - before)); [p close]; puts("close returned"); spin(2); } @catch (NSException *x) { printf("show raised %s\n", S(x.name)); }
	@try { [p close]; puts("second close"); [p showRelativeToRect:NSZeroRect ofView:[NSView new] preferredEdge:NSRectEdgeMaxX]; puts("view without window"); } @catch (NSException *x) { printf("without window raised %s\n", S(x.name)); }
	puts("DONE"); } return 0; }
