// Which ways of making a text field turn sendsActionOnEndEditing on. Public API only.
#import <AppKit/AppKit.h>
static void show(const char *name, NSControl *control) {
    printf("made-by=%s sends-on-end=%d\n", name, ((NSTextFieldCell *) control.cell).sendsActionOnEndEditing);
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSRect frame = NSMakeRect(0, 0, 100, 22);
        show("textFieldWithString", [NSTextField textFieldWithString: @"abc"]);
        show("labelWithString", [NSTextField labelWithString: @"abc"]);
        show("text-initWithFrame", [[NSTextField alloc] initWithFrame: frame]);
        show("secure-initWithFrame", [[NSSecureTextField alloc] initWithFrame: frame]);
        show("search-initWithFrame", [[NSSearchField alloc] initWithFrame: frame]);
        show("combo-initWithFrame", [[NSComboBox alloc] initWithFrame: frame]);
        show("secure-textFieldWithString", [NSSecureTextField textFieldWithString: @"abc"]);
        printf("done\n");
    }
    return 0;
}
