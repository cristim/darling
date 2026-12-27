#import <Cocoa/Cocoa.h>
static id get(id o, NSString *k) { @try { return [o valueForKey:k]; } @catch (id e) { return @"-"; } }
static int inkWidth(NSAttributedString *t, NSSize size, NSStringDrawingOptions o) {
    enum { W = 300, H = 400 };
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:W * 4 bitsPerPixel:32];
    [NSGraphicsContext saveGraphicsState]; NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    [t drawWithRect:(NSRect){{20, 100}, size} options:o]; [NSGraphicsContext.currentContext flushGraphics]; [NSGraphicsContext restoreGraphicsState];
    int right = -1; for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (rep.bitmapData[y * rep.bytesPerRow + x * 4 + 3] > 60 && x > right) right = x;
    return right - 20;
}
int main(void) { @autoreleasepool {
    NSArray *texts = @[@"HH", @"HH\n", @"HH\n\n", @"HH\nHH", @"HH\nHH\n", @"\n"];
    CGFloat sp[][2] = {{0, 0}, {5, 9}};
    for (NSString *s in texts) for (int k = 0; k < 2; k++) {
        NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineSpacing = sp[k][0]; p.paragraphSpacing = sp[k][1];
        NSAttributedString *t = [[NSAttributedString alloc] initWithString:s attributes:@{NSFontAttributeName:[NSFont fontWithName:@"Helvetica" size:20], NSParagraphStyleAttributeName:p}];
        printf("T %s spacing %g %g\n", [s stringByReplacingOccurrencesOfString:@"\n" withString:@"|"].UTF8String, sp[k][0], sp[k][1]);
        for (int m = 0; m < 3; m++) for (int tr = 0; tr < 2; tr++) for (int h = 0; h < 2; h++) {
            NSStringDrawingOptions o = NSStringDrawingUsesLineFragmentOrigin | (tr ? NSStringDrawingTruncatesLastVisibleLine : 0);
            NSStringDrawingContext *c = [NSStringDrawingContext new];
            @try { [c setValue:@(m) forKey:@"maximumNumberOfLines"]; [c setValue:@YES forKey:@"wantsBaselineOffset"]; } @catch (id e) { printf("  no key\n"); }
            NSSize size = NSMakeSize(200, h ? 40 : 300);
            NSRect b = [t boundingRectWithSize:size options:o context:c];
            printf("  max %d trunc %d h%g: height %g lines %s first %s last %s truncated %s", m, tr, size.height, b.size.height, [get(c, @"numberOfLineFragments") description].UTF8String,
                   [get(c, @"firstBaselineOffset") description].UTF8String, [get(c, @"baselineOffset") description].UTF8String, [get(c, @"hasTruncatedRanges") description].UTF8String);
            if (m == 0) printf(" ink right %d", inkWidth(t, size, o));
            printf("\n");
        }
    }
} return 0; }
