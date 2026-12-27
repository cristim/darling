// The number under which a paragraph style (and a cell) saves its alignment, and what each saved number is read as.
#import <AppKit/AppKit.h>
int main(void) {
    @autoreleasepool {
        printf("center %ld right %ld\n", (long) NSTextAlignmentCenter, (long) NSTextAlignmentRight);
        for (NSInteger value = 0; value <= 4; value++) {
            NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
            [style setAlignment: (NSTextAlignment) value];
            NSKeyedArchiver *coder = [[NSKeyedArchiver alloc] initRequiringSecureCoding: NO];
            [style encodeWithCoder: coder];
            [coder finishEncoding];
            NSDictionary *plist = [NSPropertyListSerialization propertyListWithData: [coder encodedData] options: 0 format: NULL error: NULL];
            id saved = plist[@"$top"][@"NSAlignment"] ?: plist[@"$top"][@"Alignment"];
            NSData *data = [NSKeyedArchiver archivedDataWithRootObject: style requiringSecureCoding: NO error: NULL];
            NSParagraphStyle *back = [NSKeyedUnarchiver unarchivedObjectOfClass: [NSParagraphStyle class] fromData: data error: NULL];
            printf("alignment %ld saved as %s, read back as %ld\n", (long) value, saved ? [[saved description] UTF8String] : "(no key)", (long) [back alignment]);
        }
        for (int value = 0; value <= 5; value++) {
            for (int prefix = 0; prefix < 2; prefix++) {
                NSKeyedArchiver *coder = [[NSKeyedArchiver alloc] initRequiringSecureCoding: NO];
                [coder encodeInt: value forKey: prefix ? @"NSAlignment" : @"Alignment"];
                [coder finishEncoding];
                NSKeyedUnarchiver *decoder = [[NSKeyedUnarchiver alloc] initForReadingFromData: [coder encodedData] error: NULL];
                [decoder setRequiresSecureCoding: NO];
                NSParagraphStyle *style = [[NSParagraphStyle alloc] initWithCoder: decoder];
                printf("%s %d read as %ld\n", prefix ? "NSAlignment" : "Alignment", value, (long) [style alignment]);
            }
        }
    }
    return 0;
}
