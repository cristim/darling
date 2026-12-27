// An app with document types but no NSDocumentClass that brings its own NSDocumentController subclass, which knows the class.
#import <Cocoa/Cocoa.h>
static void say(const char *s) { printf("%s\n", s); fflush(stdout); }
@interface Doc : NSDocument @end
@implementation Doc
- (BOOL)readFromURL:(NSURL *)u ofType:(NSString *)t error:(NSError **)e { say("document read asked"); return YES; }
- (void)makeWindowControllers { }
@end
@interface C : NSDocumentController @end
@implementation C
- (Class)documentClassForType:(NSString *)t { return [Doc class]; }
- (NSString *)defaultType { return @"Test map"; }
- (void)openDocumentWithContentsOfURL:(NSURL *)u display:(BOOL)d completionHandler:(void (^)(NSDocument *, BOOL, NSError *))h { say("controller asked to open"); [super openDocumentWithContentsOfURL:u display:d completionHandler:h]; }
- (id)openUntitledDocumentAndDisplay:(BOOL)d error:(NSError **)e { say("controller asked for an untitled document"); return [super openUntitledDocumentAndDisplay:d error:e]; }
- (BOOL)presentError:(NSError *)e { say("error presented"); return YES; }
@end
int main(void) { @autoreleasepool {
	[NSApplication sharedApplication]; if (getenv("SUB")) { C *c = [C new]; printf("own controller: %d\n", [NSDocumentController sharedDocumentController] == c); }
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ say("end"); _exit(0); });
	[NSApp run]; } }
