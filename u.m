#import <Foundation/Foundation.h>
#include <arpa/inet.h>
#include <dlfcn.h>
#include <pthread.h>
#include <sys/socket.h>
static int port; static void *serve(void *x) { int s = (int)(long)x; for (;;) { int c = accept(s, 0, 0); char b[8192]; ssize_t n = read(c, b, sizeof b - 1); if (n > 0) { b[n] = 0; char *u = strcasestr(b, "user-agent:"), *e = u ? strstr(u, "\r\n") : NULL; if (e) *e = 0; char path[64] = ""; sscanf(b, "GET %60s", path); printf("UA wire %s [%s]\n", path, u ? u : "none"); } write(c, "HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok", 60); close(c); } }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IOLBF, 0); @autoreleasepool {
	CFStringRef (*u)(CFAllocatorRef) = dlsym(dlopen("/System/Library/Frameworks/CFNetwork.framework/CFNetwork", RTLD_NOW), "_CFNetworkCopyDefaultUserAgentString"); id a = (__bridge id)u(NULL), b = (__bridge id)u(NULL); printf("UA %s [%s] same %d process %s\n", argv[1], [a UTF8String], a == b, NSProcessInfo.processInfo.processName.UTF8String);
	if (argc > 2) { int s = socket(AF_INET, SOCK_STREAM, 0); struct sockaddr_in in = {.sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK)}; bind(s, (void *)&in, sizeof in); listen(s, 5); socklen_t l = sizeof in; getsockname(s, (void *)&in, &l); port = ntohs(in.sin_port); pthread_t t; pthread_create(&t, 0, serve, (void *)(long)s);
		NSURL *(^at)(NSString *) = ^(NSString *n) { return [NSURL URLWithString:[NSString stringWithFormat:@"http://127.0.0.1:%d/%@", port, n]]; };
		[[NSURLSession.sharedSession dataTaskWithURL:at(@"session")] resume]; sleep(2); [NSURLConnection sendSynchronousRequest:[NSURLRequest requestWithURL:at(@"connection")] returningResponse:NULL error:NULL]; [NSData dataWithContentsOfURL:at(@"data")];
		CFReadStreamRef r = CFReadStreamCreateForHTTPRequest(NULL, CFHTTPMessageCreateRequest(NULL, CFSTR("GET"), (__bridge CFURLRef)at(@"cfhttp"), kCFHTTPVersion1_1)); CFReadStreamOpen(r); UInt8 q[9]; CFReadStreamRead(r, q, 9); sleep(1); } } return 0; }
