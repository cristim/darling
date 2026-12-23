// CFLAGS: -fobjc-arc -framework Foundation -framework AppKit -framework WebKit
// WKWebView loads real pages: an HTML string, a file, and a page of a local HTTP server with a redirect between two
// host names. Scripts, the DOM, layout, a message to the program and IndexedDB have to work in them.
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <WebKit/WebKit.h>
#include <arpa/inet.h>
#include <netinet/in.h>
#include <pthread.h>
#include <stdio.h>
#include <sys/socket.h>
#include <unistd.h>

static int failures;
static void expect(BOOL ok, NSString *what)
{
	printf("%s: %s\n", ok ? "PASS" : "FAIL", what.UTF8String);
	fflush(stdout);
	failures += !ok;
}

@interface Watcher : NSObject <WKNavigationDelegate, WKScriptMessageHandler>
@property int finished;
@property NSError *error;
@property id message;
@end
@implementation Watcher
- (void)webView:(WKWebView *)view didFinishNavigation:(WKNavigation *)navigation { self.finished++; }
- (void)webView:(WKWebView *)view didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error { self.error = error; }
- (void)webView:(WKWebView *)view didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error { self.error = error; }
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)view { printf("the web content process ended\n"); }
- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message { self.message = message.body; }
@end

static BOOL waitFor(double seconds, BOOL (^done)(void))
{
	NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
	while (!done() && end.timeIntervalSinceNow > 0)
		[NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
	return done();
}

static id evaluate(WKWebView *view, NSString *script)
{
	__block id result = nil;
	__block BOOL done = NO;
	[view evaluateJavaScript:script completionHandler:^(id value, NSError *error) {
		result = error != nil ? error.description : value;
		done = YES;
	}];
	waitFor(20, ^{ return done; });
	return result;
}

static BOOL finish(WKWebView *view, Watcher *watcher, NSString *what)
{
	int before = watcher.finished;
	watcher.error = nil;
	BOOL ok = waitFor(60, ^BOOL { return watcher.finished > before || watcher.error != nil; }) && watcher.error == nil;
	if (watcher.error != nil)
		printf("%s\n", watcher.error.description.UTF8String);
	expect(ok, what);
	return ok;
}

static int port;
static void *serve(void *arg)
{
	int listener = *(int *)arg;
	for (;;) {
		int client = accept(listener, NULL, NULL);
		if (client < 0)
			return NULL;
		char request[4096], reply[1024];
		ssize_t size = read(client, request, sizeof request - 1);
		request[size > 0 ? size : 0] = 0;
		const char *body = "<title>served</title><p id=p>over http";
		int length = strncmp(request, "GET /start", 10) == 0
			? snprintf(reply, sizeof reply, "HTTP/1.1 302 Found\r\nLocation: http://localhost:%d/page\r\nContent-Length: 0\r\nConnection: close\r\n\r\n", port)
			: snprintf(reply, sizeof reply, "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: %zu\r\nConnection: close\r\n\r\n%s", strlen(body), body);
		write(client, reply, length);
		close(client);
	}
}

int main(void)
{
	@autoreleasepool {
		[NSApplication sharedApplication];
		Watcher *watcher = [Watcher new];
		WKWebViewConfiguration *configuration = [WKWebViewConfiguration new];
		[configuration.userContentController addScriptMessageHandler:watcher name:@"test"];
		WKWebView *view = [[WKWebView alloc] initWithFrame:NSMakeRect(0, 0, 640, 480) configuration:configuration];
		view.navigationDelegate = watcher;

		[view loadHTMLString:@"<title>one</title><div id=d style='width:50%;height:30px'>text</div>"
			"<script>webkit.messageHandlers.test.postMessage({sum: 40 + 2})</script>" baseURL:nil];
		if (!finish(view, watcher, @"an HTML string loads"))
			return 1;
		expect([view.title isEqual:@"one"], @"the title arrives");
		expect([evaluate(view, @"document.getElementById('d').textContent") isEqual:@"text"], @"a script reads the DOM");
		expect([evaluate(view, @"document.getElementById('d').offsetHeight") isEqual:@30], @"the page has a layout");
		expect(waitFor(10, ^BOOL { return watcher.message != nil; }) && [watcher.message[@"sum"] isEqual:@42], @"a script message arrives");
		// more than one Mach message holds
		expect([evaluate(view, @"'x'.repeat(3000000)") length] == 3000000, @"a long result arrives");

		NSString *directory = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
		[NSFileManager.defaultManager createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:nil];
		NSURL *file = [NSURL fileURLWithPath:[directory stringByAppendingPathComponent:@"page.html"]];
		[@"<title>file</title><script src=s.js></script>" writeToURL:file atomically:YES encoding:NSUTF8StringEncoding error:nil];
		[@"window.fromFile = 7" writeToFile:[directory stringByAppendingPathComponent:@"s.js"] atomically:YES encoding:NSUTF8StringEncoding error:nil];
		[view loadFileURL:file allowingReadAccessToURL:[NSURL fileURLWithPath:directory]];
		if (finish(view, watcher, @"a file loads"))
			expect([evaluate(view, @"window.fromFile") isEqual:@7], @"the file's script loads");

		int listener = socket(AF_INET, SOCK_STREAM, 0);
		struct sockaddr_in address = { .sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK) };
		socklen_t size = sizeof address;
		pthread_t thread;
		if (bind(listener, (void *)&address, sizeof address) != 0 || listen(listener, 8) != 0
			|| getsockname(listener, (void *)&address, &size) != 0 || pthread_create(&thread, NULL, serve, &listener) != 0) {
			perror("local server");
			return 1;
		}
		port = ntohs(address.sin_port);
		[view loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"http://127.0.0.1:%d/start", port]]]];
		if (finish(view, watcher, @"a page loads over HTTP")) {
			expect([view.title isEqual:@"served"] && [view.URL.host isEqual:@"localhost"], @"the redirect to another host works");
			watcher.message = nil;
			evaluate(view, @"{ const r = indexedDB.open('db', 1);"
				"r.onupgradeneeded = () => r.result.createObjectStore('s');"
				"r.onerror = () => webkit.messageHandlers.test.postMessage('error ' + r.error);"
				"r.onsuccess = () => { const t = r.result.transaction('s', 'readwrite').objectStore('s'); t.put('value', 1);"
				"t.get(1).onsuccess = e => webkit.messageHandlers.test.postMessage(e.target.result); }; } 0");
			waitFor(20, ^BOOL { return watcher.message != nil; });
			expect([watcher.message isEqual:@"value"], [NSString stringWithFormat:@"IndexedDB keeps a value (%@)", watcher.message]);
		}
		[NSFileManager.defaultManager removeItemAtPath:directory error:nil];
	}
	printf("%d failures\n", failures);
	return failures != 0;
}
