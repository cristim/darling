// What the public NSItemProviderReading/Writing protocols give for NSImage.
#import <AppKit/AppKit.h>
static void await(void (^start)(void (^done)(void))) {
    __block BOOL finished = NO;
    start(^{ dispatch_async(dispatch_get_main_queue(), ^{ finished = YES; }); });
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:10];
    while (!finished && end.timeIntervalSinceNow > 0)
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
    if (!finished) printf("  no answer\n");
}
static void list(const char *what, NSArray *types) { printf("%s: %s\n", what, [types componentsJoinedByString:@" "].UTF8String ?: "(nil)"); }
int main(void) { @autoreleasepool {
    printf("reading=%d writing=%d\n", [NSImage conformsToProtocol:@protocol(NSItemProviderReading)], [NSImage conformsToProtocol:@protocol(NSItemProviderWriting)]);
    if ([NSImage respondsToSelector:@selector(readableTypeIdentifiersForItemProvider)]) list("readable", [(id)NSImage.class readableTypeIdentifiersForItemProvider]);
    if ([NSImage respondsToSelector:@selector(writableTypeIdentifiersForItemProvider)]) list("writable", [(id)NSImage.class writableTypeIdentifiersForItemProvider]);
    list("imageTypes", NSImage.imageTypes);
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:4 pixelsHigh:3 bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    NSDictionary *datas = @{@"public.png": [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}],
        @"public.jpeg": [rep representationUsingType:NSBitmapImageFileTypeJPEG properties:@{}],
        @"public.tiff": rep.TIFFRepresentation, @"public.image": rep.TIFFRepresentation,
        @"com.example.unknown": rep.TIFFRepresentation, @"public.data": rep.TIFFRepresentation};
    for (NSString *type in [datas.allKeys sortedArrayUsingSelector:@selector(compare:)])
        for (int bad = 0; bad < 2; bad++) {
            NSItemProvider *p = [NSItemProvider new];
            NSData *data = bad ? [@"not an image" dataUsingEncoding:NSUTF8StringEncoding] : datas[type];
            [p registerDataRepresentationForTypeIdentifier:type visibility:NSItemProviderRepresentationVisibilityAll loadHandler:^NSProgress *(void (^done)(NSData *, NSError *)) { done(data, nil); return nil; }];
            printf("%s bad=%d can=%d\n", type.UTF8String, bad, [p canLoadObjectOfClass:(id)NSImage.class]);
            if (![p canLoadObjectOfClass:(id)NSImage.class]) continue;
            await(^(void (^done)(void)) { [p loadObjectOfClass:(id)NSImage.class completionHandler:^(id image, NSError *error) {
                printf("  class=%s size=%s reps=%lu err=%s %ld\n", [[image className] UTF8String] ?: "(nil)", image ? NSStringFromSize([image size]).UTF8String : "-", (unsigned long)[[image representations] count], error.domain.UTF8String ?: "-", (long)error.code); done(); }]; });
        }
    if ([NSImage conformsToProtocol:@protocol(NSItemProviderWriting)]) {
        NSImage *image = [[NSImage alloc] initWithSize:NSMakeSize(4, 3)]; [image addRepresentation:rep];
        NSItemProvider *p = [[NSItemProvider alloc] initWithObject:(id)image];
        list("registered", p.registeredTypeIdentifiers);
        for (NSString *type in p.registeredTypeIdentifiers) await(^(void (^done)(void)) { [p loadDataRepresentationForTypeIdentifier:type completionHandler:^(NSData *data, NSError *error) {
            printf("  %s length=%lu readable=%d err=%s\n", type.UTF8String, (unsigned long)data.length, [[NSImage alloc] initWithData:data] != nil, error.domain.UTF8String ?: "-"); done(); }]; });
    }
    puts("DONE");
} return 0; }
