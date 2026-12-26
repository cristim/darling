#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
#import <Photos/Photos.h>
#import <PhotosUI/PhotosUI.h>
#import <objc/message.h>
#define P(...) do { printf("%s\n", [NSString stringWithFormat:__VA_ARGS__].UTF8String); fflush(stdout); } while (0)
static id make(Class k) { return ((id (*)(id, SEL))objc_msgSend)([k alloc], sel_registerName("init")); }
static BOOL ok(id o) { NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:NULL]; return d && [NSKeyedUnarchiver unarchivedObjectOfClass:[o class] fromData:d error:NULL]; }
int main(void) { @autoreleasepool {
    P(@"map %lu %lu %lu %lu %lu %lu", (unsigned long)MKMapTypeStandard, (unsigned long)MKMapTypeSatellite, (unsigned long)MKMapTypeHybrid, (unsigned long)MKMapTypeSatelliteFlyover, (unsigned long)MKMapTypeHybridFlyover, (unsigned long)MKMapTypeMutedStandard);
    P(@"remote super=%@", class_getSuperclass(NSClassFromString(@"PHExtensionRemoteViewController")));
    for (NSString *s in @[@"", @"plain", @"A:B", @"A:B:C", @"A:B:C:D", @"::", @"A::C", @":B:C", @"A:B:"]) {
        PHCloudIdentifier *c = [[PHCloudIdentifier alloc] initWithStringValue:s]; P(@"cloud '%@' object=%d value=%@ decodes=%d", s, c != nil, c.stringValue, c && ok(c)); }
    PHCloudIdentifier *n = PHCloudIdentifier.notFoundIdentifier; P(@"notFound value='%@' same=%d decodes=%d", n.stringValue, n == PHCloudIdentifier.notFoundIdentifier, ok(n));
    PHProjectTextElement *t = make(PHProjectTextElement.class); [t setValue:@"w" forKey:@"text"];
    PHProjectAssetElement *a = make(PHProjectAssetElement.class); [a setValue:[[PHCloudIdentifier alloc] initWithStringValue:@"A:B:C"] forKey:@"cloudAssetIdentifier"];
    for (int m = 0; m < 8; m++) {
        PHProjectJournalEntryElement *e = make(PHProjectJournalEntryElement.class);
        if (m & 1) [e setValue:NSDate.date forKey:@"date"];
        if (m & 2) [e setValue:t forKey:@"textElement"];
        if (m & 4) [e setValue:a forKey:@"assetElement"];
        P(@"journal date=%d text=%d asset=%d decodes=%d", m & 1, (m & 2) / 2, (m & 4) / 4, ok(e)); }
    P(@"FACTS DONE");
} return 0; }
