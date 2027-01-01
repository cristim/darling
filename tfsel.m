// What the field editor's selection is after a value setter on a text field that is being edited.
// Public API only. Prints case names, lengths, ranges and equal/not equal.
#import <AppKit/AppKit.h>

enum { kString, kAttributed, kObject };

static NSWindow *window;

static void set(NSTextField *field, int kind, NSString *value) {
    if (kind == kString) field.stringValue = value;
    else if (kind == kAttributed) field.attributedStringValue = [[NSAttributedString alloc] initWithString: value];
    else field.objectValue = value;
}

// typed: the initial text goes in through the editor, else it is set before editing starts.
static void run(NSString *name, NSString *initial, BOOL typed, NSRange before, NSArray<NSString *> *values, int kind) {
    NSTextField *field = [[NSTextField alloc] initWithFrame: NSMakeRect(20, 20, 200, 24)];
    [window.contentView addSubview: field];
    field.stringValue = typed ? @"" : initial;
    [window makeFirstResponder: field];
    NSTextView *editor = (NSTextView *) field.currentEditor;
    if (editor == nil) {
        printf("case=%s no-editor\n", name.UTF8String);
        exit(1);
    }
    if (typed && initial.length)
        [editor insertText: initial replacementRange: NSMakeRange(NSNotFound, 0)];
    editor.selectedRange = before;
    NSRange was = editor.selectedRange;
    NSString *last = initial;
    for (NSString *value in values) {
        set(field, kind, value);
        last = value;
    }
    NSText *after = field.currentEditor;
    if (after == nil) {
        printf("case=%s was={%lu,%lu} editor=none\n", name.UTF8String, was.location, was.length);
    } else {
        NSRange now = after.selectedRange;
        BOOL sameString = [after.string isEqualToString: last];
        NSUInteger length = after.string.length;
        [(NSTextView *) after insertText: @"i" replacementRange: NSMakeRange(NSNotFound, 0)];
        printf("case=%s was={%lu,%lu} editor=%s len=%lu sel={%lu,%lu} string=%s len-after-typing-one=%lu\n",
               name.UTF8String, was.location, was.length, after == editor ? "same" : "other", length,
               now.location, now.length, sameString ? "equal" : "not-equal", after.string.length);
    }
    [window makeFirstResponder: nil];
    [field removeFromSuperview];
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyAccessory];
        window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 100)
                                             styleMask: NSWindowStyleMaskTitled
                                               backing: NSBackingStoreBuffered
                                                 defer: NO];
        [window makeKeyAndOrderFront: nil];
        for (int typed = 0; typed < 2; typed++) {
            printf("# initial text %s\n", typed ? "typed into the editor" : "set before editing");
            run(@"empty-to-L", @"", typed, NSMakeRange(0, 0), @[ @"L" ], kString);
            NSArray *places = @[ @[ @"end", @3 ], @[ @"middle", @1 ], @[ @"start", @0 ] ];
            NSArray *targets = @[ @[ @"longer", @"abcd" ], @[ @"shorter", @"ab" ], @[ @"same", @"abc" ] ];
            for (NSArray *place in places)
                for (NSArray *target in targets)
                    run([NSString stringWithFormat: @"caret-%@-to-%@", place[0], target[0]], @"abc", typed,
                        NSMakeRange([place[1] unsignedIntegerValue], 0), @[ target[1] ], kString);
            run(@"all-selected-to-other", @"abc", typed, NSMakeRange(0, 3), @[ @"wxyz" ], kString);
            run(@"empty-to-empty-to-L", @"", typed, NSMakeRange(0, 0), @[ @"", @"L" ], kString);
            run(@"L-to-empty-to-L", @"L", typed, NSMakeRange(1, 0), @[ @"", @"L" ], kString);
            run(@"empty-to-L-attributed", @"", typed, NSMakeRange(0, 0), @[ @"L" ], kAttributed);
            run(@"empty-to-L-object", @"", typed, NSMakeRange(0, 0), @[ @"L" ], kObject);
            run(@"caret-end-to-longer-attributed", @"abc", typed, NSMakeRange(3, 0), @[ @"abcd" ], kAttributed);
            run(@"caret-end-to-longer-object", @"abc", typed, NSMakeRange(3, 0), @[ @"abcd" ], kObject);
        }
    }
    return 0;
}
