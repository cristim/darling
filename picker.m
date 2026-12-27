// CNContactPicker: the popover to choose a contact or one of its values.
//
// Documented: https://developer.apple.com/documentation/contactsui/cncontactpicker
// The order of the delegate's messages is black-box observation. testShowing passes unchanged on macOS 26.7.3. The rest needs
// contacts, so it runs only in Darling, in a home folder of its own.
//
// Build: clang -fobjc-arc -framework AppKit -framework Contacts -framework ContactsUI contactsui_picker.m
#import <AppKit/AppKit.h>
#import <Contacts/Contacts.h>
#import <ContactsUI/ContactsUI.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #__VA_ARGS__); } } while (0)

static BOOL onDarling(void) { return access("/Volumes/SystemRoot", F_OK) == 0; }

@interface Delegate : NSObject <CNContactPickerDelegate>
@property NSMutableString *calls;
@property CNContact *contact;
@property CNContactProperty *property;
@end

@implementation Delegate
- (void)contactPicker:(CNContactPicker *)picker didSelectContact:(CNContact *)contact { [self.calls appendString:@"contact "]; self.contact = contact; }
- (void)contactPicker:(CNContactPicker *)picker didSelectContactProperty:(CNContactProperty *)property { [self.calls appendString:@"property "]; self.property = property; }
- (void)contactPickerWillClose:(CNContactPicker *)picker { [self.calls appendString:@"will "]; }
- (void)contactPickerDidClose:(CNContactPicker *)picker { [self.calls appendString:@"did "]; }
@end

static NSWindow *window;

static void testShowing(void)
{
	CNContactPicker *picker = [CNContactPicker new];
	Delegate *delegate = [Delegate new];
	delegate.calls = [NSMutableString string];
	picker.delegate = delegate;
	CHECK(picker.displayedKeys == nil && picker.delegate == delegate);
	[picker close];
	CHECK(delegate.calls.length == 0);
	BOOL raised = NO;
	@try { [picker showRelativeToRect:NSZeroRect ofView:[NSView new] preferredEdge:NSRectEdgeMinY]; }
	@catch (NSException *exception) { raised = [exception.name isEqual:NSInvalidArgumentException]; }
	CHECK(raised);
	[picker showRelativeToRect:NSZeroRect ofView:window.contentView preferredEdge:NSRectEdgeMinY];
	[picker close];
	CHECK([delegate.calls isEqual:@"will did "]);
	[picker close];
	CHECK([delegate.calls isEqual:@"will did "]);
}

static NSTableView *tableIn(NSView *view)
{
	if ([view isKindOfClass:[NSTableView class]])
		return (NSTableView *)view;
	for (NSView *child in view.subviews)
		if (tableIn(child))
			return tableIn(child);
	return nil;
}

static NSTableView *list(void)
{
	for (NSWindow *other in NSApp.windows)
		if (other != window && other.visible && tableIn(other.contentView))
			return tableIn(other.contentView);
	return nil;
}

static NSString *rows(void)
{
	NSTableView *table = list();
	NSMutableArray *rows = [NSMutableArray array];
	for (NSInteger row = 0; row < table.numberOfRows; row++)
		[rows addObject:[[table.dataSource tableView:table objectValueForTableColumn:table.tableColumns[0] row:row] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]];
	return [rows componentsJoinedByString:@"|"];
}

static void click(NSInteger row)
{
	NSTableView *table = list();
	NSRect rect = [table rectOfRow:row];
	NSPoint point = [table convertPoint:NSMakePoint(NSMinX(rect) + 20, NSMidY(rect)) toView:nil];
	NSEvent *event[2];
	for (int i = 0; i < 2; i++)
		event[i] = [NSEvent mouseEventWithType:i ? NSEventTypeLeftMouseUp : NSEventTypeLeftMouseDown location:point modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime
			windowNumber:table.window.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1];
	[NSApp postEvent:event[1] atStart:YES];
	[table mouseDown:event[0]];
}

static void testChoosing(void)
{
	CNSaveRequest *request = [CNSaveRequest new];
	for (NSString *name in @[@"Bea", @"Ann"])
	{
		CNMutableContact *contact = [CNMutableContact new];
		contact.givenName = name;
		contact.note = @"n";
		contact.emailAddresses = @[[CNLabeledValue labeledValueWithLabel:CNLabelHome value:@"a@example.com"], [CNLabeledValue labeledValueWithLabel:CNLabelWork value:@"b@example.com"]];
		[request addContact:contact toContainerWithIdentifier:nil];
	}
	CHECK([[CNContactStore new] executeSaveRequest:request error:NULL]);

	CNContactPicker *picker = [CNContactPicker new];
	Delegate *delegate = [Delegate new];
	delegate.calls = [NSMutableString string];
	picker.delegate = delegate;
	[picker showRelativeToRect:NSZeroRect ofView:window.contentView preferredEdge:NSRectEdgeMinY];
	CHECK([rows() isEqual:@"Ann|Bea"]);
	click(1);
	CHECK([delegate.contact.givenName isEqual:@"Bea"] && [delegate.contact.note isEqual:@"n"] && [delegate.calls isEqual:@"contact will did "] && list() == nil);

	// With keys, a click opens the contact and another one closes it.
	delegate.calls = [NSMutableString string];
	picker.displayedKeys = @[CNContactEmailAddressesKey];
	[picker showRelativeToRect:NSZeroRect ofView:window.contentView preferredEdge:NSRectEdgeMinY];
	click(0);
	CHECK(list().numberOfRows == 4 && [rows() hasSuffix:@"b@example.com|Bea"]);
	click(0);
	CHECK([rows() isEqual:@"Ann|Bea"]);
	click(0);
	click(2);
	CNContactProperty *property = delegate.property;
	CHECK([property.key isEqual:CNContactEmailAddressesKey] && [property.value isEqual:@"b@example.com"] && [property.label isEqual:CNLabelWork]);
	CHECK([property.contact.givenName isEqual:@"Ann"] && [property.identifier isEqual:property.contact.emailAddresses[1].identifier]);
	CHECK([delegate.calls isEqual:@"property will did "]);
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:property requiringSecureCoding:YES error:NULL];
	CHECK([[NSKeyedUnarchiver unarchivedObjectOfClass:[CNContactProperty class] fromData:data error:NULL] isEqual:property]);
}

int main(void)
{
	char home[] = "/tmp/contactsui-picker.XXXXXX";
	// Before the first Foundation call, which looks up the home folder once.
	if (onDarling() && (mkdtemp(home) == NULL || setenv("HOME", home, 1) != 0 || setenv("CFFIXED_USER_HOME", home, 1) != 0))
		return 2;
	@autoreleasepool
	{
		if (onDarling() && ![NSHomeDirectory().stringByResolvingSymlinksInPath isEqual:@(home).stringByResolvingSymlinksInPath])
		{
			puts("FAIL: the home folder is not the one of this test");
			return 2; // nothing may be written to the real contacts
		}
		[NSApplication sharedApplication];
		window = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 500, 300, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
		[window orderFront:nil];
		testShowing();
		if (onDarling())
			testChoosing();
		puts(failures ? "FAIL" : "PASS");
	}
	return failures != 0;
}
