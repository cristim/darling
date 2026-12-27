#import <Foundation/Foundation.h>
#define PATH_SEP 0x2f
#define PATH_DOT 0x2e
// Text with these in the place of an extension could be shown as another one: a space, and the signs that change the direction.
static BOOL _isBarredInPathExtension(unichar character)
{
    return character == ' ' || character == 0x061c || character == 0x200e || character == 0x200f
        || (character >= 0x202a && character <= 0x202e) || (character >= 0x2066 && character <= 0x2069);
}

// Where the extension of a path is: after the last dot of its last component. There is none if it is empty or has a barred
// character, or if the name before the dot is empty, "." or "..". *end is the length of the path without slashes at the end.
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
        if (characters[start] == PATH_SEP || _isBarredInPathExtension(characters[start]))
        {
            return none;
        }
    }
    if (start == 0 || start == length)
    {
        return none;
    }

    NSUInteger dot = start - 1, name = dot;
    while (name > 0 && characters[name - 1] != PATH_SEP)
    {
        name--;
    }
    NSUInteger dots = 0;
    while (name + dots < dot && characters[name + dots] == PATH_DOT)
    {
        dots++;
    }
    if (name + dots == dot && dots <= 2)
    {
        return none;
    }
    return NSMakeRange(start, length - start);
}
static int bad, total;
static void check(NSString *s) {
	unichar c[64]; NSUInteger n = s.length, end; [s getCharacters:c range:NSMakeRange(0, n)];
	NSRange r = _pathExtensionRange(c, n, &end); BOOL has = r.location != NSNotFound;
	NSString *e = has ? [s substringWithRange:r] : @"", *d = [s substringToIndex:has ? r.location - 1 : end];
	{ NSMutableString *m = [NSMutableString stringWithString:d]; while ([m replaceOccurrencesOfString:@"//" withString:@"/" options:0 range:NSMakeRange(0, m.length)]); d = m; }
	total++;
	if (![e isEqualToString:s.pathExtension] || ![d isEqualToString:s.stringByDeletingPathExtension]) if (bad++ < 40) printf("DIFF [%s] apple [%s] [%s] mine [%s] [%s]\n", s.UTF8String, s.pathExtension.UTF8String, s.stringByDeletingPathExtension.UTF8String, e.UTF8String, d.UTF8String);
}
int main(void) { setvbuf(stdout, NULL, _IOLBF, 0); static const char al[] = "a./ ";
	{ NSString *b = @"a."; printf("barred"); for (int i = 1; i < 0x10000; i++) if (i != 0x2f && i != 0x2e && (i < 0xd800 || i > 0xdfff)) @autoreleasepool { unichar u = i; if (![b stringByAppendingString:[NSString stringWithCharacters:&u length:1]].pathExtension.length) printf(" %x", i); } puts(""); }
	for (int n = 0; n <= 7; n++) for (int k = 0; k < 1 << (2 * n); k++) @autoreleasepool { char b[8] = {0}; for (int i = 0; i < n; i++) b[i] = al[k >> (2 * i) & 3]; check([NSString stringWithUTF8String:b]); }
	printf("paths %d different %d\n", total, bad); total = bad = 0;
	for (int i = 1; i < 0x10000; i++) if ((i < 0xd800 || i > 0xdfff) && i != '/') @autoreleasepool { unichar u = i; NSString *x = [NSString stringWithCharacters:&u length:1]; check([@"a." stringByAppendingString:x]); check([NSString stringWithFormat:@"a.b%@c", x]); check([x stringByAppendingString:@".b"]); }
	printf("characters %d different %d\n", total, bad); return 0; }
