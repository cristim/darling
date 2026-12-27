#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <ImageIO/ImageIO.h>
#import <QuickLook/QuickLook.h>
#import <QuickLookThumbnailing/QuickLookThumbnailing.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
static NSString *dir;
static NSURL *U(NSString *n) { return [NSURL fileURLWithPath:[dir stringByAppendingPathComponent:n]]; }
static CGImageRef draw(size_t w, size_t h, BOOL alpha) {
	CGColorSpaceRef s = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
	CGContextRef c = CGBitmapContextCreate(NULL, w, h, 8, 0, s, kCGImageAlphaPremultipliedLast);
	if (!alpha) { CGContextSetRGBFillColor(c, 1, 0, 0, 1); CGContextFillRect(c, CGRectMake(0, 0, w, h)); }
	CGContextSetRGBFillColor(c, 0, 0, 1, 1); CGContextFillRect(c, CGRectMake(0, h / 2, w / 2, h - h / 2)); // blue: top left
	CGImageRef i = CGBitmapContextCreateImage(c); CGContextRelease(c); CGColorSpaceRelease(s); return i;
}
static void save(NSString *n, UTType *t, size_t w, size_t h, BOOL alpha, int orientation) {
	CGImageRef i = draw(w, h, alpha); CGImageDestinationRef d = CGImageDestinationCreateWithURL((__bridge CFURLRef)U(n), (__bridge CFStringRef)t.identifier, 1, NULL);
	CGImageDestinationAddImage(d, i, (__bridge CFDictionaryRef)(orientation ? @{(id)kCGImagePropertyOrientation: @(orientation)} : @{}));
	if (!CGImageDestinationFinalize(d)) printf("cannot write %s\n", n.UTF8String); CFRelease(d); CGImageRelease(i);
}
static void pdf(NSString *n, CGRect box, int rotate) {
	CGContextRef c = CGPDFContextCreateWithURL((__bridge CFURLRef)U(n), &box, NULL);
	for (int p = 0; p < 2; p++) { CGPDFContextBeginPage(c, NULL); CGContextSetRGBFillColor(c, p, 0, 1 - p, 1); CGContextFillRect(c, CGRectMake(box.origin.x, box.origin.y + box.size.height / 2, box.size.width / 2, box.size.height / 2)); CGPDFContextEndPage(c); }
	CGPDFContextClose(c); CGContextRelease(c);
}
static NSString *desc(CGImageRef i) {
	if (!i) return @"null";
	size_t w = CGImageGetWidth(i), h = CGImageGetHeight(i); uint8_t *b = calloc(w * h, 4); CGColorSpaceRef s = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
	CGContextRef c = CGBitmapContextCreate(b, w, h, 8, w * 4, s, kCGImageAlphaPremultipliedLast); CGContextDrawImage(c, CGRectMake(0, 0, w, h), i);
	NSMutableString *r = [NSMutableString stringWithFormat:@"%zux%zu", w, h];
	for (int y = 1; y < 4; y += 2) for (int x = 1; x < 4; x += 2) { uint8_t *p = b + ((h * y / 4) * w + w * x / 4) * 4; [r appendFormat:@" %02x%02x%02x%02x", p[0], p[1], p[2], p[3]]; }
	uint8_t *p = b; [r appendFormat:@" corner %02x%02x%02x%02x bpc%zu alpha%d", p[0], p[1], p[2], p[3], CGImageGetBitsPerComponent(i), CGImageGetAlphaInfo(i)];
	CGContextRelease(c); CGColorSpaceRelease(s); free(b); return r;
}
static void old(NSString *n, CGSize s, NSDictionary *o, const char *what) {
	CGImageRef i = QLThumbnailImageCreate(NULL, (__bridge CFURLRef)U(n), s, (__bridge CFDictionaryRef)o);
	printf("old %-12s %gx%g %-10s %s\n", n.UTF8String, s.width, s.height, what, desc(i).UTF8String); fflush(stdout); if (i) CGImageRelease(i);
}
static NSString *err(NSError *e) { NSError *u = e.userInfo[NSUnderlyingErrorKey]; return e ? [NSString stringWithFormat:@"%s %ld%s", [e.domain isEqual:QLThumbnailErrorDomain] ? "QL" : [e.domain isEqual:NSCocoaErrorDomain] ? "Cocoa" : "other", (long)e.code, u ? [NSString stringWithFormat:@" under %s %ld", [u.domain isEqual:NSCocoaErrorDomain] ? "Cocoa" : [u.domain isEqual:NSPOSIXErrorDomain] ? "POSIX" : "other", (long)u.code].UTF8String : ""] : @"no error"; }
static NSString *rep(QLThumbnailRepresentation *t) { return t ? [NSString stringWithFormat:@"type %ld rect %@ %@", (long)t.type, NSStringFromRect(t.contentRect), desc(t.CGImage)] : @"nil"; }
static void gen(NSString *n, CGSize s, CGFloat scale, NSUInteger types, BOOL icon, CGFloat min) {
	QLThumbnailGenerationRequest *q = [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:U(n) size:s scale:scale representationTypes:types];
	q.iconMode = icon; if (min) q.minimumDimension = min; dispatch_semaphore_t m = dispatch_semaphore_create(0);
	[QLThumbnailGenerator.sharedGenerator generateBestRepresentationForRequest:q completionHandler:^(QLThumbnailRepresentation *t, NSError *e) {
		printf("gen %-12s %gx%g@%g types %ld icon %d min %g: %s, %s main%d\n", n.UTF8String, s.width, s.height, scale, (long)types, icon, min, rep(t).UTF8String, err(e).UTF8String, NSThread.isMainThread); fflush(stdout); dispatch_semaphore_signal(m); }];
	if (dispatch_semaphore_wait(m, dispatch_time(0, 12e9))) printf("gen %s: no answer\n", n.UTF8String);
}
int main(void) { @autoreleasepool {
	dir = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString]; NSFileManager *f = NSFileManager.defaultManager; [f createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
	save(@"wide.png", UTTypePNG, 400, 200, NO, 0); save(@"tall.png", UTTypePNG, 90, 301, NO, 0); save(@"small.png", UTTypePNG, 20, 10, NO, 0); save(@"clear.png", UTTypePNG, 200, 200, YES, 0); save(@"turned.jpg", UTTypeJPEG, 400, 200, NO, 6);
	save(@"noext", UTTypePNG, 400, 200, NO, 0); save(@"wrong.txt", UTTypePNG, 400, 200, NO, 0);
	pdf(@"page.pdf", CGRectMake(0, 0, 300, 600), 0); pdf(@"moved.pdf", CGRectMake(50, 70, 60, 30), 0);
	[@"one line of my own\nand another one\n" writeToURL:U(@"note.txt") atomically:YES encoding:NSUTF8StringEncoding error:nil];
	[[NSMutableData dataWithLength:500] writeToURL:U(@"zero.bin") atomically:YES]; [[NSMutableData dataWithLength:500] writeToURL:U(@"broken.png") atomically:YES]; [NSData.data writeToURL:U(@"empty.png") atomically:YES]; [[NSMutableData dataWithLength:500] writeToURL:U(@"broken.pdf") atomically:YES];
	[f createDirectoryAtURL:U(@"folder") withIntermediateDirectories:YES attributes:nil error:nil];
	NSArray *all = @[@"wide.png", @"tall.png", @"small.png", @"clear.png", @"turned.jpg", @"noext", @"wrong.txt", @"page.pdf", @"moved.pdf", @"note.txt", @"zero.bin", @"broken.png", @"empty.png", @"broken.pdf", @"folder", @"missing.png"];
	for (NSString *n in all) old(n, CGSizeMake(100, 100), nil, "plain");
	NSString *S = (__bridge NSString *)kQLThumbnailOptionScaleFactorKey, *I = (__bridge NSString *)kQLThumbnailOptionIconModeKey;
	for (NSString *n in @[@"wide.png", @"page.pdf", @"moved.pdf", @"small.png"]) { old(n, CGSizeMake(100, 100), @{S: @2}, "scale 2"); old(n, CGSizeMake(100, 100), @{I: @YES}, "icon"); old(n, CGSizeMake(100, 100), @{I: @YES, S: @2}, "icon 2"); }
	old(@"wide.png", CGSizeMake(100, 30), nil, "plain"); old(@"wide.png", CGSizeMake(33, 100), nil, "plain"); old(@"wide.png", CGSizeMake(1000, 1000), nil, "plain"); old(@"page.pdf", CGSizeMake(1000, 1000), nil, "plain"); old(@"wide.png", CGSizeZero, nil, "plain"); old(@"wide.png", CGSizeMake(0, 50), nil, "plain"); old(@"wide.png", CGSizeMake(-5, 50), nil, "plain"); old(@"wide.png", CGSizeMake(50.5, 50.5), nil, "plain"); old(@"wide.png", CGSizeMake(100, 100), @{S: @0}, "scale 0"); old(@"wide.png", CGSizeMake(100, 100), @{S: @1.5}, "scale 1.5");
	{ CGImageRef i = QLThumbnailImageCreate(NULL, (__bridge CFURLRef)[NSURL URLWithString:@"http://localhost:1/a.png"], CGSizeMake(9, 9), NULL); printf("old http %s\n", desc(i).UTF8String); }
	for (NSString *n in all) gen(n, CGSizeMake(100, 100), 1, QLThumbnailGenerationRequestRepresentationTypeThumbnail, NO, 0);
	for (NSString *n in @[@"wide.png", @"note.txt", @"zero.bin", @"broken.png", @"folder", @"missing.png"]) { gen(n, CGSizeMake(100, 100), 1, QLThumbnailGenerationRequestRepresentationTypeAll, NO, 0); gen(n, CGSizeMake(100, 100), 1, QLThumbnailGenerationRequestRepresentationTypeIcon, NO, 0); gen(n, CGSizeMake(100, 100), 1, QLThumbnailGenerationRequestRepresentationTypeLowQualityThumbnail, NO, 0); }
	gen(@"wide.png", CGSizeMake(100, 100), 2, 4, NO, 0); gen(@"wide.png", CGSizeMake(100, 100), 2, 4, YES, 0); gen(@"page.pdf", CGSizeMake(100, 100), 2, 4, YES, 0); gen(@"page.pdf", CGSizeMake(100, 100), 2, 4, NO, 0); gen(@"wide.png", CGSizeMake(100, 100), 1, 0, NO, 0); gen(@"small.png", CGSizeMake(100, 100), 1, 4, NO, 50); gen(@"wide.png", CGSizeMake(100, 100), 1, 4, NO, 80); gen(@"wide.png", CGSizeZero, 1, 4, NO, 0); gen(@"wide.png", CGSizeMake(100, 100), 0, 4, NO, 0); gen(@"wide.png", CGSizeMake(100, 30), 1, 4, NO, 0);
	for (NSString *n in @[@"wide.png", @"page.pdf", @"zero.bin", @"missing.png"]) for (NSNumber *t in @[@7, @4, @5, @0]) {
		QLThumbnailGenerationRequest *q = [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:U(n) size:CGSizeMake(100, 100) scale:1 representationTypes:t.unsignedIntegerValue]; dispatch_semaphore_t m = dispatch_semaphore_create(0); __block int k = 0;
		[QLThumbnailGenerator.sharedGenerator generateRepresentationsForRequest:q updateHandler:^(QLThumbnailRepresentation *r, QLThumbnailRepresentationType y, NSError *e) { @synchronized (q) { printf("all %-11s types %d call %d type %ld: %s, %s\n", n.UTF8String, t.intValue, ++k, (long)y, rep(r).UTF8String, err(e).UTF8String); fflush(stdout); } dispatch_semaphore_signal(m); }];
		int c = 0; while (!dispatch_semaphore_wait(m, dispatch_time(0, c ? 700000000 : 3000000000))) c++; printf("all %s types %d: %d calls\n", n.UTF8String, t.intValue, c); }
	for (NSArray *a in @[@[@"wide.png", @"out.png", UTTypePNG], @[@"wide.png", @"out.jpg", UTTypeJPEG], @[@"zero.bin", @"no.png", UTTypePNG], @[@"missing.png", @"no2.png", UTTypePNG], @[@"wide.png", @"absent/x.png", UTTypePNG], @[@"wide.png", @"out.txt", UTTypePlainText]]) {
		QLThumbnailGenerationRequest *q = [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:U(a[0]) size:CGSizeMake(100, 100) scale:1 representationTypes:4]; dispatch_semaphore_t m = dispatch_semaphore_create(0);
		[QLThumbnailGenerator.sharedGenerator saveBestRepresentationForRequest:q toFileAtURL:U(a[1]) asContentType:a[2] completionHandler:^(NSError *e) { CGImageSourceRef s = CGImageSourceCreateWithURL((__bridge CFURLRef)U(a[1]), NULL); CGImageRef i = s ? CGImageSourceCreateImageAtIndex(s, 0, NULL) : NULL; printf("save %s to %s: %s; %s type as asked %d\n", [a[0] UTF8String], [a[1] UTF8String], err(e).UTF8String, desc(i).UTF8String, s && [(__bridge NSString *)CGImageSourceGetType(s) isEqual:[a[2] identifier]]); fflush(stdout); dispatch_semaphore_signal(m); }];
		if (dispatch_semaphore_wait(m, dispatch_time(0, 12e9))) printf("save: no answer\n"); }
	{ QLThumbnailGenerationRequest *q = [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:U(@"page.pdf") size:CGSizeMake(900, 900) scale:2 representationTypes:4]; dispatch_semaphore_t m = dispatch_semaphore_create(0);
	  [QLThumbnailGenerator.sharedGenerator generateBestRepresentationForRequest:q completionHandler:^(QLThumbnailRepresentation *t, NSError *e) { printf("cancelled: %s, %s\n", t ? "a thumbnail" : "nil", err(e).UTF8String); dispatch_semaphore_signal(m); }]; [QLThumbnailGenerator.sharedGenerator cancelRequest:q]; if (dispatch_semaphore_wait(m, dispatch_time(0, 5e9))) printf("cancelled: no answer\n"); }
	[f removeItemAtPath:dir error:nil]; } return 0; }
