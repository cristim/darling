// NSItemProvider: which registration answers a requested type, the names of temporary files, and that a program gets the
// registered file itself only if it may be opened in place.
//
// Documented: https://developer.apple.com/documentation/foundation/nsitemprovider
// The rest is black-box observation; the test passes unchanged on macOS 26.7.3.
//
// Build: clang -fobjc-arc -framework Foundation nsitemprovider-type-conformance.m
#import <Foundation/Foundation.h>

static int failures;
#define CHECK(c) do { if (!(c)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #c); } } while (0)

static NSString *source;
static NSArray *readable;

@interface Reader : NSObject <NSItemProviderReading>
@property (copy) NSString *text;
@end
@implementation Reader
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { return readable; }
+ (instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)type error:(NSError **)error
{
    Reader *reader = [Reader new];
    reader.text = [NSString stringWithFormat:@"%@ as %@", [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding], type];
    return reader;
}
@end

// Runs the main run loop, which macOS needs for loading items, until the block given to start is called.
static void await(void (^start)(void (^done)(void)))
{
    __block BOOL finished = NO;
    start(^{ dispatch_async(dispatch_get_main_queue(), ^{ finished = YES; }); });
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:10];
    while (!finished && end.timeIntervalSinceNow > 0)
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
    CHECK(finished);
}

// Each registration holds its own type as text.
static NSItemProvider *dataProvider(NSArray<NSString *> *types)
{
    NSItemProvider *provider = [NSItemProvider new];
    for (NSString *type in types)
        [provider registerDataRepresentationForTypeIdentifier:type visibility:NSItemProviderRepresentationVisibilityAll
                                                  loadHandler:^NSProgress *(void (^done)(NSData *, NSError *)) {
                                                      done([type dataUsingEncoding:NSUTF8StringEncoding], nil);
                                                      return nil;
                                                  }];
    return provider;
}

static NSItemProvider *fileProvider(NSString *type, NSString *name, NSItemProviderFileOptions options)
{
    NSItemProvider *provider = [NSItemProvider new];
    provider.suggestedName = name;
    [provider registerFileRepresentationForTypeIdentifier:type fileOptions:options visibility:NSItemProviderRepresentationVisibilityAll
                                              loadHandler:^NSProgress *(void (^done)(NSURL *, BOOL, NSError *)) {
                                                  done([NSURL fileURLWithPath:source], NO, nil);
                                                  return nil;
                                              }];
    return provider;
}

static NSString *loadText(NSItemProvider *provider, NSString *type)
{
    __block NSString *text = nil;
    await(^(void (^done)(void)) {
        [provider loadDataRepresentationForTypeIdentifier:type completionHandler:^(NSData *data, NSError *error) {
            text = data ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : [NSString stringWithFormat:@"%ld", (long)error.code];
            done();
        }];
    });
    return text;
}

static NSString *loadObject(NSItemProvider *provider, NSArray *types)
{
    __block NSString *text = nil;
    readable = types;
    await(^(void (^done)(void)) {
        [provider loadObjectOfClass:Reader.class completionHandler:^(id object, NSError *error) {
            text = object ? [object text] : [NSString stringWithFormat:@"%ld", (long)error.code];
            done();
        }];
    });
    return text;
}

static BOOL isSource(NSURL *url)
{
    return [url.path.stringByResolvingSymlinksInPath isEqual:source.stringByResolvingSymlinksInPath];
}

static NSString *loadName(NSItemProvider *provider, NSString *type)
{
    __block NSString *name = nil;
    __block NSURL *file = nil;
    await(^(void (^done)(void)) {
        [provider loadFileRepresentationForTypeIdentifier:type completionHandler:^(NSURL *url, NSError *error) {
            CHECK(!isSource(url) && [NSData dataWithContentsOfURL:url].length > 0);
            name = url.lastPathComponent;
            file = url;
            done();
        }];
    });
    [NSThread sleepForTimeInterval:0.5];
    CHECK(![NSFileManager.defaultManager fileExistsAtPath:file.path]);
    return name;
}

int main(void)
{
    @autoreleasepool {
        source = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingString:@".png"]];
        CHECK([[@"content" dataUsingEncoding:NSUTF8StringEncoding] writeToFile:source atomically:YES]);

        NSItemProvider *png = dataProvider(@[@"public.png"]);
        CHECK([png hasItemConformingToTypeIdentifier:@"public.png"] && [png hasItemConformingToTypeIdentifier:@"public.image"]);
        CHECK([png hasItemConformingToTypeIdentifier:@"public.data"] && [png hasItemConformingToTypeIdentifier:@"public.content"]);
        CHECK(![png hasItemConformingToTypeIdentifier:@"public.jpeg"] && ![png hasItemConformingToTypeIdentifier:@"public.movie"]);
        CHECK(![dataProvider(@[@"public.image"]) hasItemConformingToTypeIdentifier:@"public.png"]);
        CHECK([loadText(png, @"public.image") isEqual:@"public.png"] && [loadText(png, @"public.jpeg") isEqual:@"-1000"]);

        // The type itself comes first, then the first registration that conforms.
        NSItemProvider *several = dataProvider(@[@"public.png", @"public.jpeg", @"public.image"]);
        CHECK([loadText(several, @"public.image") isEqual:@"public.image"] && [loadText(several, @"public.data") isEqual:@"public.png"]);

        NSItemProvider *two = dataProvider(@[@"public.png", @"public.jpeg"]);
        CHECK([loadObject(two, @[@"public.image"]) isEqual:@"public.png as public.image"]);
        CHECK([loadObject(two, @[@"public.jpeg", @"public.png"]) isEqual:@"public.jpeg as public.jpeg"]);
        CHECK([loadObject(dataProvider(@[@"public.image"]), @[@"public.png"]) isEqual:@"-1200"]);

        // Temporary files have the extension of their type.
        CHECK([loadName(fileProvider(@"public.png", @"name", 0), @"public.png") isEqual:@"name.png"]);
        CHECK([loadName(fileProvider(@"public.png", @"name", 0), @"public.image") isEqual:@"name.png"]);
        CHECK([loadName(fileProvider(@"public.png", @"name.png", 0), @"public.png") isEqual:@"name.png"]);
        CHECK([loadName(fileProvider(@"public.png", @"name.jpg", 0), @"public.png") isEqual:@"name.jpg.png"]);
        CHECK([loadName(fileProvider(@"public.data", @"name", 0), @"public.data") isEqual:@"name"]);
        CHECK([loadName(fileProvider(@"public.png", nil, 0), @"public.png") isEqual:source.lastPathComponent]);
        png.suggestedName = @"name";
        CHECK([loadName(png, @"public.png") isEqual:@"name.png"]);

        // The item is the file itself only if it may be opened in place; otherwise a copy, which can be deleted.
        for (int inPlace = 0; inPlace < 2; inPlace++) {
            NSItemProvider *provider = fileProvider(@"public.png", @"name", inPlace ? NSItemProviderFileOptionOpenInPlace : 0);
            __block BOOL original = NO;
            await(^(void (^done)(void)) {
                [provider loadItemForTypeIdentifier:@"public.image" options:nil completionHandler:^(id item, NSError *error) {
                    CHECK([item isKindOfClass:NSURL.class] && [[item lastPathComponent] isEqual:source.lastPathComponent]);
                    original = isSource(item);
                    if (!original)
                        [NSFileManager.defaultManager removeItemAtURL:item error:NULL];
                    done();
                }];
            });
            CHECK(original == (BOOL)inPlace && [NSFileManager.defaultManager fileExistsAtPath:source]);
        }
        [NSFileManager.defaultManager removeItemAtPath:source error:NULL];
    }
    printf("%s\n", failures ? "FAIL" : "PASS");
    return failures != 0;
}
