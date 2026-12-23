#!/bin/bash
# Prints only what our own program prints.
sw_vers -productVersion; uname -m
cat > d.m <<'X'
#import <AppKit/AppKit.h>
static void show(const char *what, NSString *s, NSUInteger enc, NSError *e) {
  printf("%-26s enc 0x%lx len %lu:", what, (unsigned long)enc, (unsigned long)[s length]);
  for (NSUInteger i = 0; i < [s length] && i < 6; i++) printf(" %04x", [s characterAtIndex:i]);
  printf("%s%s %ld\n", s ? "" : " nil", e ? " error" : "", (long)[e code]);
}
static void file(const char *what, const void *b, NSUInteger n) {
  NSString *p = [NSTemporaryDirectory() stringByAppendingPathComponent:@"probe-det"];
  [[NSData dataWithBytes:b length:n] writeToFile:p atomically:NO];
  NSStringEncoding enc = 0xdead; NSError *e = nil;
  NSString *s = [NSString stringWithContentsOfFile:p usedEncoding:&enc error:&e];
  show(what, s, enc, e);
  e = nil; enc = 0xdead; s = [NSString stringWithContentsOfURL:[NSURL fileURLWithPath:p] usedEncoding:&enc error:&e];
  show("  url", s, enc, e);
  show("  no encoding asked", [NSString stringWithContentsOfFile:p usedEncoding:NULL error:NULL], 0, nil);
}
static void json(const char *what, const void *b, NSUInteger n) {
  NSError *e = nil; id o = [NSJSONSerialization JSONObjectWithData:[NSData dataWithBytes:b length:n] options:0 error:&e];
  printf("json %-20s %s %ld\n", what, [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@""] UTF8String], (long)[e code]);
}
#define F(w, s) file(w, s, sizeof(s) - 1)
#define J(w, s) json(w, s, sizeof(s) - 1)
int main(void) { @autoreleasepool {
  F("utf8 bom", "\xef\xbb\xbf" "ab\xc3\xa9"); F("utf8 bom only", "\xef\xbb\xbf");
  F("utf16le bom", "\xff\xfe" "a\0b\0\xe9\0"); F("utf16be bom", "\xfe\xff" "\0a\0b\0\xe9");
  F("utf16le bom, 1 char", "\xff\xfe" "a\0"); F("utf16le bom only", "\xff\xfe"); F("utf16be bom only", "\xfe\xff");
  F("utf32le bom", "\xff\xfe\0\0" "a\0\0\0b\0\0\0"); F("utf32be bom", "\0\0\xfe\xff" "\0\0\0a\0\0\0b"); F("utf32le bom only", "\xff\xfe\0\0");
  F("utf16le no bom", "T\0h\0i\0s\0 \0i\0s\0 \0t\0e\0x\0t\0.\0"); F("utf16be no bom", "\0T\0h\0i\0s\0 \0i\0s\0 \0t\0e\0x\0t\0.");
  F("ascii", "plain"); F("utf8", "caf\xc3\xa9"); F("empty", "");
  J("utf8 bom", "\xef\xbb\xbf" "[1,2]"); J("utf16le bom", "\xff\xfe" "[\0" "1\0]\0"); J("utf16be bom", "\xfe\xff" "\0[\0" "1\0]");
  J("utf32le bom", "\xff\xfe\0\0" "[\0\0\0" "1\0\0\0]\0\0\0"); J("utf32be bom", "\0\0\xfe\xff" "\0\0\0[\0\0\0" "1\0\0\0]");
  J("utf16le", "[\0" "1\0]\0"); J("utf16be", "\0[\0" "1\0]");
  NSPasteboard *pb = [NSPasteboard pasteboardWithUniqueName];
  for (NSString *t in @[NSPasteboardTypeHTML, NSPasteboardTypeString, @"public.utf16-plain-text", @"org.example.text"]) {
    [pb clearContents]; [pb declareTypes:@[t] owner:nil];
    BOOL ok = [pb setString:@"a\u00e9" forType:t];
    NSPasteboardItem *item = [[pb pasteboardItems] firstObject];
    printf("pb %s ok %d data %s\n", [t UTF8String], ok, [[[pb dataForType:t] description] UTF8String]);
    show("  pasteboard", [pb stringForType:t], 0, nil); show("  item", [item stringForType:t], 0, nil);
  }
  [pb releaseGlobally];
} return 0; }
X
clang -w -framework AppKit d.m -o d 2>/dev/null && ./d; echo "rc $?"
