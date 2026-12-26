#import <Foundation/Foundation.h>
#define P(...) do { printf("P " __VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
int main(int argc, char **argv)
{
	NSURL *none = nil; NSString *text = nil; NSURL *web = [NSURL URLWithString:@"https://example.com/a"];
	NSString *want = @(argv[1]);
	@try {
	if ([want isEqual:@"write"]) for (int k = 0; k < 2; k++) { NSError *e = nil; __block int ran = 0; __block NSURL *got; [[NSFileCoordinator new] coordinateWritingItemAtURL:k ? web : none options:0 error:&e byAccessor:^(NSURL *u) { ran = 1; got = u; }]; P("write %s: ran %d url %s error %s", k ? "web" : "nil", ran, got.description.UTF8String ?: "nil", e.description.UTF8String ?: "nil"); }
	if ([want isEqual:@"read"]) for (int k = 0; k < 2; k++) { NSError *e = nil; __block int ran = 0; __block NSURL *got; [[NSFileCoordinator new] coordinateReadingItemAtURL:k ? web : none options:0 error:&e byAccessor:^(NSURL *u) { ran = 1; got = u; }]; P("read %s: ran %d url %s error %s", k ? "web" : "nil", ran, got.description.UTF8String ?: "nil", e.description.UTF8String ?: "nil"); }
	if ([want isEqual:@"web"]) { NSError *e = nil; __block int ran = 0; [[NSFileCoordinator new] coordinateWritingItemAtURL:web options:0 error:&e byAccessor:^(NSURL *u) { ran = 1; }]; P("web alone: ran %d error %s", ran, e.description.UTF8String ?: "nil"); }
	if ([want isEqual:@"intent"]) { NSFileAccessIntent *i = [NSFileAccessIntent writingIntentWithURL:none options:0]; P("intent %s url %s", i ? "object" : "nil", i.URL.description.UTF8String ?: "nil"); }
	if ([want isEqual:@"representation"]) { const char *c = [NSFileManager.defaultManager fileSystemRepresentationWithPath:text]; P("nil path gives %s", c ?: "NULL"); }
	if ([want isEqual:@"empty"]) { const char *c = [NSFileManager.defaultManager fileSystemRepresentationWithPath:@""]; P("empty path gives %s", c ?: "NULL"); }
	} @catch (NSException *e) { P("%s raised %s: %s", argv[1], e.name.UTF8String, e.reason.UTF8String); }
	P("%s end", argv[1]); return 0;
}
