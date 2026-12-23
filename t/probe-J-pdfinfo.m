// What macOS answers when an NSPDFInfo is archived and read back. Public API only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <unistd.h>

static void show(const char *name, NSPDFInfo *info)
{
    printf("J: %s: %s", name, info ? "set" : "nil");
    if (info)
        printf(", URL %d, hidden %d, tags %lu, orientation %ld, paper %gx%g, attributes %lu", info.URL != nil, info.fileExtensionHidden,
            (unsigned long)info.tagNames.count, (long)info.orientation, info.paperSize.width, info.paperSize.height, (unsigned long)info.attributes.count);
    printf("\n");
}

static void archive(const char *name, NSPDFInfo *info)
{
    char line[200];
    @try {
        NSError *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject: info requiringSecureCoding: NO error: &error];
        printf("J: %s: archive %s, error %ld\n", name, data ? "set" : "nil", (long)error.code);
        snprintf(line, sizeof(line), "%s, old reader", name);
        show(line, [NSKeyedUnarchiver unarchiveObjectWithData: data]);
        NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData: data error: &error];
        reader.requiresSecureCoding = NO;
        snprintf(line, sizeof(line), "%s, reader without secure coding", name);
        show(line, [reader decodeObjectForKey: NSKeyedArchiveRootObjectKey]);
        printf("J: %s: reader error %ld\n", name, (long)reader.error.code);
        error = nil;
        snprintf(line, sizeof(line), "%s, secure reader", name);
        show(line, [NSKeyedUnarchiver unarchivedObjectOfClass: [NSPDFInfo class] fromData: data error: &error]);
        printf("J: %s: secure reader error %ld\n", name, (long)error.code);
    } @catch (NSException *e) {
        printf("J: %s: exception %s\n", name, e.name.UTF8String);
    }
}

int main(void)
{
    alarm(50);
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        printf("J: conforms to NSCoding %d, NSSecureCoding %d, NSCopying %d\n", [NSPDFInfo conformsToProtocol: @protocol(NSCoding)],
            [NSPDFInfo conformsToProtocol: @protocol(NSSecureCoding)], [NSPDFInfo conformsToProtocol: @protocol(NSCopying)]);
        NSPDFInfo *info = [[NSPDFInfo alloc] init];
        archive("new", info);
        info.orientation = NSPaperOrientationLandscape; info.paperSize = NSMakeSize(595, 842); info.fileExtensionHidden = NO;
        archive("with paper", info);
        info.tagNames = @[ @"red" ];
        archive("with tags", info);
        [info.attributes setObject: @"v" forKey: @"k"];
        archive("with an attribute", info);
        info.URL = [NSURL fileURLWithPath: @"/tmp/a.pdf"];
        archive("with a URL", info);
        printf("J: end\n");
    }
    return 0;
}
