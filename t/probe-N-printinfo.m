// What -[NSPrintInfo takeSettingsFromPDFInfo:] takes over. Public API only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <unistd.h>

static void show(const char *name, NSPrintInfo *print)
{
    NSDictionary *d = [print dictionary];
    printf("N: %s: paper %gx%g, orientation %ld, disposition %s, saving URL %d, save path %d, extension hidden %s, k %s\n", name,
        print.paperSize.width, print.paperSize.height, (long)print.orientation, print.jobDisposition ? print.jobDisposition.UTF8String : "nil",
        [d objectForKey: NSPrintJobSavingURL] != nil, [d objectForKey: @"NSPrintSavePath"] != nil,
        [d objectForKey: NSPrintJobSavingFileNameExtensionHidden] ? [[[d objectForKey: NSPrintJobSavingFileNameExtensionHidden] description] UTF8String] : "nil",
        [d objectForKey: @"k"] ? [[[d objectForKey: @"k"] description] UTF8String] : "nil");
}

static void take(const char *name, NSSize size, NSPaperOrientation orientation, NSURL *url)
{
    NSPDFInfo *info = [[NSPDFInfo alloc] init];
    info.paperSize = size;
    info.orientation = orientation;
    info.URL = url;
    info.fileExtensionHidden = NO;
    [info.attributes setObject: @"v" forKey: @"k"];
    printf("N: %s: info paper %gx%g, orientation %ld\n", name, info.paperSize.width, info.paperSize.height, (long)info.orientation);
    NSPrintInfo *print = [[NSPrintInfo alloc] init];
    @try {
        [print takeSettingsFromPDFInfo: info];
        show(name, print);
    } @catch (NSException *e) {
        printf("N: %s: exception %s\n", name, e.name.UTF8String);
    }
}

int main(void)
{
    alarm(50);
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        NSURL *file = [NSURL fileURLWithPath: @"/tmp/a.pdf"], *web = [NSURL URLWithString: @"https://example.com/a.pdf"];
        show("new", [[NSPrintInfo alloc] init]);
        take("tall, portrait, file", NSMakeSize(595, 842), NSPaperOrientationPortrait, file);
        take("tall, landscape, file", NSMakeSize(595, 842), NSPaperOrientationLandscape, file);
        take("wide, landscape, file", NSMakeSize(842, 595), NSPaperOrientationLandscape, file);
        take("wide, portrait, file", NSMakeSize(842, 595), NSPaperOrientationPortrait, file);
        take("tall, portrait, no URL", NSMakeSize(595, 842), NSPaperOrientationPortrait, nil);
        take("tall, portrait, web URL", NSMakeSize(595, 842), NSPaperOrientationPortrait, web);
        take("odd size", NSMakeSize(300, 400), NSPaperOrientationPortrait, nil);
        NSPrintInfo *print = [[NSPrintInfo alloc] init];
        print.paperSize = NSMakeSize(595, 842);
        print.orientation = NSPaperOrientationLandscape;
        show("set by hand, tall then landscape", print);
        printf("N: end\n");
    }
    return 0;
}
