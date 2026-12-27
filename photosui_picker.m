// SPDX-License-Identifier: GPL-3.0-only
// The photo picker of the macOS PhotosUI framework. The checks of main pass on macOS 26; testBrowser is about the list
// of files that Darling shows in place of a photo library.
#import <AppKit/AppKit.h>
#import <Photos/Photos.h>
#import <PhotosUI/PhotosUI.h>

static int failures;
#define CHECK(condition) do { \
    BOOL passed = (condition); \
    printf("%s: %s\n", passed ? "ok" : "FAIL", #condition); \
    failures += !passed; \
} while (0)

#ifdef DARLING
@interface Receiver : NSObject <PHPickerViewControllerDelegate>
@property NSArray<PHPickerResult *> *results;
@property int calls;
@end

@implementation Receiver
- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results
{
    self.results = results;
    self.calls++;
}
@end

static id findView(NSView *view, BOOL (^matches)(NSView *))
{
    if (matches(view))
        return view;
    for (NSView *subview in view.subviews) {
        id found = findView(subview, matches);
        if (found)
            return found;
    }
    return nil;
}

static NSButton *button(NSViewController *picker, NSString *title)
{
    return findView(picker.view, ^BOOL(NSView *view) {
        return [view isKindOfClass:NSButton.class] && [((NSButton *)view).title isEqual:title];
    });
}

static NSTableView *table(NSViewController *picker)
{
    return findView(picker.view, ^BOOL(NSView *view) { return [view isKindOfClass:NSTableView.class]; });
}

static BOOL waitFor(BOOL (^condition)(void))
{
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:10];
    while (!condition() && end.timeIntervalSinceNow > 0)
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
    return condition();
}

static PHPickerViewController *makePicker(PHPickerConfiguration *configuration, Receiver *receiver)
{
    PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:configuration];
    picker.delegate = receiver;
    (void)picker.view;
    return picker;
}

static void testBrowser(void)
{
    // The files are the newest ones of the Pictures folder, so they are its first rows.
    NSFileManager *files = NSFileManager.defaultManager;
    NSURL *pictures = [files URLsForDirectory:NSPicturesDirectory inDomains:NSUserDomainMask].firstObject;
    NSURL *folder = [pictures URLByAppendingPathComponent:NSUUID.UUID.UUIDString];
    CHECK([files createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:NULL]);
    NSArray *names = @[@"first.png", @"second.png", @"clip.mov", @"note.txt"];
    for (NSUInteger i = 0; i < names.count; i++) {
        NSURL *url = [folder URLByAppendingPathComponent:names[i]];
        [[names[i] dataUsingEncoding:NSUTF8StringEncoding] writeToURL:url atomically:YES];
        NSDate *date = [NSDate dateWithTimeIntervalSinceNow:3600 - 60.0 * i];
        [files setAttributes:@{NSFileModificationDate: date} ofItemAtPath:url.path error:NULL];
    }

    Receiver *receiver = [Receiver new];
    PHPickerConfiguration *configuration = [PHPickerConfiguration new];
    configuration.selectionLimit = 2;
    PHPickerViewController *picker = makePicker(configuration, receiver);
    NSTableView *list = table(picker);
    CHECK(list != nil && button(picker, @"Add") != nil && !button(picker, @"Add").enabled);
    CHECK(waitFor(^BOOL{ return list.numberOfRows >= 3; }));
    NSInteger all = list.numberOfRows;

    // The results are in the order of the selection.
    [list selectRowIndexes:[NSIndexSet indexSetWithIndex:1] byExtendingSelection:NO];
    [list selectRowIndexes:[NSIndexSet indexSetWithIndex:0] byExtendingSelection:YES];
    CHECK(button(picker, @"Add").enabled);
    [button(picker, @"Add") performClick:nil];
    CHECK(receiver.calls == 1 && receiver.results.count == 2);
    PHPickerResult *result = receiver.results.firstObject;
    CHECK(result.assetIdentifier == nil && [result.itemProvider.suggestedName isEqual:@"second"]);
    CHECK([result.itemProvider hasItemConformingToTypeIdentifier:@"public.image"]);
    CHECK([result.itemProvider.registeredTypeIdentifiers containsObject:@"public.png"]);
    __block NSString *text = nil;
    [result.itemProvider loadFileRepresentationForTypeIdentifier:@"public.png" completionHandler:^(NSURL *url, NSError *error) {
        NSString *read = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL] ?: @"";
        dispatch_async(dispatch_get_main_queue(), ^{ text = read; });
    }];
    CHECK(waitFor(^BOOL{ return text != nil; }) && [text isEqual:@"second.png"]);

    // The picker finishes once.
    [button(picker, @"Cancel") performClick:nil];
    CHECK(receiver.calls == 1);
    receiver = [Receiver new];
    picker = makePicker([PHPickerConfiguration new], receiver);
    [button(picker, @"Cancel") performClick:nil];
    CHECK(receiver.calls == 1 && receiver.results != nil && receiver.results.count == 0);

    // A filter leaves out the other files.
    configuration.filter = PHPickerFilter.videosFilter;
    picker = makePicker(configuration, receiver);
    CHECK(waitFor(^BOOL{ return table(picker).numberOfRows >= 1; }) && table(picker).numberOfRows <= all - 2);
    configuration.filter = [PHPickerFilter allFilterMatchingSubfilters:@[PHPickerFilter.imagesFilter,
        [PHPickerFilter notFilterOfSubfilter:PHPickerFilter.imagesFilter]]];
    picker = makePicker(configuration, receiver);
    waitFor(^BOOL{ return table(picker).numberOfRows > 0; });
    CHECK(table(picker).numberOfRows == 0);

    // Continuous selection reports each change and has no buttons to finish.
    receiver = [Receiver new];
    configuration = [PHPickerConfiguration new];
    configuration.selection = PHPickerConfigurationSelectionContinuous;
    picker = makePicker(configuration, receiver);
    CHECK(button(picker, @"Add") == nil && button(picker, @"Cancel") == nil);
    CHECK(waitFor(^BOOL{ return table(picker).numberOfRows == all; }) && receiver.calls == 0);
    [table(picker) selectRowIndexes:[NSIndexSet indexSetWithIndex:0] byExtendingSelection:NO];
    CHECK(receiver.calls == 1 && receiver.results.count == 1);
    [table(picker) deselectAll:nil];
    CHECK(receiver.calls == 2 && receiver.results.count == 0);

    CGFloat height = table(picker).rowHeight;
    [picker zoomIn];
    CHECK(table(picker).rowHeight > height);
    [picker zoomOut];
    CHECK(table(picker).rowHeight == height);
    [picker scrollToInitialPosition];
    [files removeItemAtURL:folder error:NULL];
}
#endif

int main(void)
{
    @autoreleasepool {
        PHPickerConfiguration *configuration = [[PHPickerConfiguration alloc] init];
        CHECK(configuration.selectionLimit == 1 && configuration.filter == nil);
        CHECK(configuration.selection == PHPickerConfigurationSelectionDefault && configuration.mode == PHPickerModeDefault);
        CHECK(configuration.preferredAssetRepresentationMode == PHPickerConfigurationAssetRepresentationModeAutomatic);
        CHECK(configuration.preselectedAssetIdentifiers.count == 0);
        CHECK(PHPickerCapabilitiesSelectionActions == 8 && PHPickerCapabilitiesSensitivityAnalysisIntervention == 16);

        configuration.filter = [PHPickerFilter anyFilterMatchingSubfilters:@[PHPickerFilter.imagesFilter]];
        PHPickerConfiguration *copy = [configuration copy];
        CHECK(copy != configuration && [copy isEqual:configuration] && [copy.filter isEqual:configuration.filter]);
        copy.selectionLimit = 3;
        CHECK(![copy isEqual:configuration] && configuration.selectionLimit == 1);
        CHECK(![PHPickerFilter.imagesFilter isEqual:PHPickerFilter.videosFilter]);

        PHPickerUpdateConfiguration *update = [PHPickerUpdateConfiguration new];
        CHECK(update.selectionLimit == 1 && update.edgesWithoutContentMargins == NSDirectionalRectEdgeAll);

        [NSApplication sharedApplication];
        PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:configuration];
        CHECK([picker isKindOfClass:NSViewController.class] && picker.delegate == nil);
        CHECK(picker.configuration != configuration && [picker.configuration isEqual:configuration]);
        CHECK(NSEqualSizes(picker.preferredContentSize, NSMakeSize(780, 620)));
        configuration.selectionLimit = 9;
        update.selectionLimit = 4;
        [picker updatePickerUsingConfiguration:update];
        CHECK(picker.configuration.selectionLimit == 1);
#ifdef DARLING
        testBrowser();
#endif
    }
    printf("%s\n", failures ? "FAIL" : "PASS");
    return failures != 0;
}
