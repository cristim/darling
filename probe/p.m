#import <Foundation/Foundation.h>
#define PATH_SEP 0x2f
#define PATH_DOT 0x2e
// Where the extension of a path is: after the last dot of its last component. There is none if it is empty or has a space,
// or if only dots are before that dot. *end is the length of the path without slashes at the end.
static NSRange _pathExtensionRange(const unichar *characters, NSUInteger length, NSUInteger *end)
{
    const NSRange none = NSMakeRange(NSNotFound, 0);
    while (length > 1 && characters[length - 1] == PATH_SEP)
    {
        length--;
    }
    *end = length;

    NSUInteger start = length;
    while (start > 0 && characters[start - 1] != PATH_DOT)
    {
        start--;
        if (characters[start] == PATH_SEP || characters[start] == ' ')
        {
            return none;
        }
    }
    if (start == 0 || start == length)
    {
        return none;
    }

    for (NSUInteger idx = start - 1; idx > 0 && characters[idx - 1] != PATH_SEP; idx--)
    {
        if (characters[idx - 1] != PATH_DOT)
        {
            return NSMakeRange(start, length - start);
        }
    }
    return none;
}
static int bad, total;
static void check(NSString *s) {
	unichar c[64]; NSUInteger n = s.length, end; [s getCharacters:c range:NSMakeRange(0, n)];
	NSRange r = _pathExtensionRange(c, n, &end); BOOL has = r.location != NSNotFound;
	NSString *e = has ? [s substringWithRange:r] : @"", *d = [s substringToIndex:has ? r.location - 1 : end];
	total++;
	if (![e isEqualToString:s.pathExtension] || ![d isEqualToString:s.stringByDeletingPathExtension]) if (bad++ < 40) printf("DIFF [%s] apple [%s] [%s] mine [%s] [%s]\n", s.UTF8String, s.pathExtension.UTF8String, s.stringByDeletingPathExtension.UTF8String, e.UTF8String, d.UTF8String);
}
int main(void) { setvbuf(stdout, NULL, _IOLBF, 0); static const char al[] = "a./ ";
	for (int n = 0; n <= 7; n++) for (int k = 0; k < 1 << (2 * n); k++) @autoreleasepool { char b[8] = {0}; for (int i = 0; i < n; i++) b[i] = al[k >> (2 * i) & 3]; check([NSString stringWithUTF8String:b]); }
	printf("paths %d different %d\n", total, bad); total = bad = 0;
	for (int i = 1; i < 0x10000; i++) if ((i < 0xd800 || i > 0xdfff) && i != '/') @autoreleasepool { unichar u = i; NSString *x = [NSString stringWithCharacters:&u length:1]; check([@"a." stringByAppendingString:x]); check([NSString stringWithFormat:@"a.b%@c", x]); check([x stringByAppendingString:@".b"]); }
	printf("characters %d different %d\n", total, bad); return 0; }
