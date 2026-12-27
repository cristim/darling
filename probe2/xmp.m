// The writer and reader of CGImageMetadataXMP.m over a plain dictionary.
#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
CGMutableImageMetadataRef CGImageMetadataCreateMutable(void) {
    return (CGMutableImageMetadataRef)[[NSMutableDictionary alloc] init];
}
bool CGImageMetadataSetValueWithPath(CGMutableImageMetadataRef metadata, CGImageMetadataTagRef parent, CFStringRef path,
    CFTypeRef value) {
    [(NSMutableDictionary *)metadata setObject:(id)value forKey:(NSString *)path];
    return true;
}
int main(void) {
    NSString *path = @"Iptc4xmpExt:ArtworkContentDescription";
    CGMutableImageMetadataRef metadata = CGImageMetadataCreateMutable();
    CGImageMetadataSetValueWithPath(metadata, NULL, (CFStringRef)path, CFSTR("a caption"));
    CFDataRef data = CGImageMetadataCreateXMPData(metadata, NULL);
    CGImageMetadataRef read = data != NULL ? CGImageMetadataCreateFromXMPData(data) : NULL;
    BOOL same = [[(NSDictionary *)read objectForKey:path] isEqual:@"a caption"];
    printf("xmp round trip: %d failures\n", !same);
    return !same;
}
