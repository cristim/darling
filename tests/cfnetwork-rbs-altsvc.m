// Copyright (C) 2026 Darling Developers
//
// CFNetwork takes a RunningBoardServices assertion the first time an HTTP request reads the alternative-services
// storage (-[_NSHTTPAlternativeServicesStorageSqlite _createDBSchemaForPath:]). When RunningBoardServices comes
// from the dyld shared cache and a class in it is not backed by a compatible RBSAttribute, that path raises
// NSInvalidArgumentException ("-[RBSAcquisitionCompletionAttribute _init]: unrecognized selector") on a dispatch
// queue and the process aborts. This test issues the request and passes if the process survives.
//
// Triggers, in order: (1) default-configuration NSURLSession GET to a loopback HTTP listener, (2) https to a closed
// loopback port, (3) direct call of the storage's HTTPServiceEntriesWithFilter:. All run, an abort ends the process
// before the final PASS line.
//
// Probe mode (argument "probe" or RBS_PROBE=1): first adds a logging -_init to NSObject (probe only, never landed)
// that prints object_getClass(self), the superclass chain with the dladdr image of each class, class_getInstanceSize
// and the ivars with offsets, then returns self so the run continues. It also reports which trigger reached it.
//   guest-cc.sh -a arm64 -o cfnetwork-rbs-altsvc tests/cfnetwork-rbs-altsvc.m -framework Foundation
// Exits 0 if everything passed, 1 on failure.
#import <Foundation/Foundation.h>
#include <arpa/inet.h>
#include <dlfcn.h>
#include <netinet/in.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

static int failures;
static volatile int probeHits;

#define CHECK(cond, name) do { \
	if (cond) printf("PASS %s\n", name); \
	else { printf("FAIL %s\n", name); failures++; } \
	fflush(stdout); \
} while (0)

static const char *imageOf(const void *p)
{
	Dl_info info;
	return (p && dladdr(p, &info) && info.dli_fname) ? info.dli_fname : "(none)";
}

static id probeInit(id self, SEL _cmd)
{
	static const int maxLogged = 64;
	static Class seen[64];
	static int nseen;
	Class cls = object_getClass(self);
	probeHits++;
	for (int i = 0; i < nseen; i++)
		if (seen[i] == cls)
			return self;
	if (nseen < maxLogged)
		seen[nseen++] = cls;
	fprintf(stderr, "PROBE _init sent to %s (%p), instance size %zu\n", class_getName(cls), (void *)cls,
		class_getInstanceSize(cls));
	for (Class c = cls; c; c = class_getSuperclass(c)) {
		fprintf(stderr, "PROBE   class %s image %s\n", class_getName(c), imageOf((void *)c));
		unsigned int n = 0;
		Ivar *ivars = class_copyIvarList(c, &n);
		for (unsigned int i = 0; i < n; i++)
			fprintf(stderr, "PROBE     ivar %s offset %td\n", ivar_getName(ivars[i]), ivar_getOffset(ivars[i]));
		free(ivars);
	}
	fflush(stderr);
	return self;
}

static int listenLoopback(unsigned short *port)
{
	int fd = socket(AF_INET, SOCK_STREAM, 0);
	struct sockaddr_in a = { .sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK) };
	socklen_t len = sizeof(a);
	if (fd < 0 || bind(fd, (struct sockaddr *)&a, sizeof(a)) || listen(fd, 8) ||
	    getsockname(fd, (struct sockaddr *)&a, &len)) {
		perror("loopback listener");
		exit(1);
	}
	*port = ntohs(a.sin_port);
	return fd;
}

static void *serve(void *arg)
{
	int lfd = (int)(intptr_t)arg;
	static const char reply[] = "HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok";
	for (;;) {
		int c = accept(lfd, NULL, NULL);
		if (c < 0)
			continue;
		char buf[4096];
		(void)read(c, buf, sizeof(buf));
		(void)write(c, reply, sizeof(reply) - 1);
		close(c);
	}
	return NULL;
}

static void uncaught(NSException *e)
{
	printf("FAIL uncaught exception %s: %s\n", [[e name] UTF8String], [[e reason] UTF8String]);
	fflush(stdout);
}

// Returns YES if the completion handler fired within 10 s.
static BOOL fetch(NSString *urlString, BOOL *gotResponse)
{
	dispatch_semaphore_t done = dispatch_semaphore_create(0);
	__block BOOL response = NO;
	NSURLSession *session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
	NSURLSessionDataTask *task = [session dataTaskWithURL:[NSURL URLWithString:urlString]
		completionHandler:^(NSData *data, NSURLResponse *resp, NSError *error) {
			response = resp != nil;
			if (error)
				printf("note %s: %s\n", [urlString UTF8String], [[error description] UTF8String]);
			dispatch_semaphore_signal(done);
		}];
	[task resume];
	BOOL fired = dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) == 0;
	*gotResponse = response;
	[session invalidateAndCancel];
	return fired;
}

int main(int argc, char **argv)
{
	@autoreleasepool {
		NSSetUncaughtExceptionHandler(uncaught);
		BOOL probe = (argc > 1 && !strcmp(argv[1], "probe")) || getenv("RBS_PROBE");
		if (probe) {
			BOOL added = class_addMethod([NSObject class], sel_registerName("_init"), (IMP)probeInit, "@@:");
			CHECK(added, "probe -_init installed on NSObject");
		}

		unsigned short port;
		int lfd = listenLoopback(&port);
		pthread_t t;
		pthread_create(&t, NULL, serve, (void *)(intptr_t)lfd);
		pthread_detach(t);

		BOOL resp = NO;
		int before = probeHits;
		BOOL fired = fetch([NSString stringWithFormat:@"http://127.0.0.1:%hu/", port], &resp);
		CHECK(fired, "trigger 1: loopback HTTP completion fired");
		CHECK(resp, "trigger 1: loopback HTTP got a response");
		if (probe)
			printf("PROBE trigger 1 reached _init: %s\n", probeHits > before ? "yes" : "no");

		unsigned short closedPort;
		int cfd = listenLoopback(&closedPort);
		close(cfd);
		before = probeHits;
		fired = fetch([NSString stringWithFormat:@"https://127.0.0.1:%hu/", closedPort], &resp);
		CHECK(fired, "trigger 2: https to closed loopback port completion fired");
		if (probe)
			printf("PROBE trigger 2 reached _init: %s\n", probeHits > before ? "yes" : "no");

		before = probeHits;
		Class storage = NSClassFromString(@"_NSHTTPAlternativeServicesStorageSqlite");
		SEL entries = NSSelectorFromString(@"HTTPServiceEntriesWithFilter:");
		if (storage && class_getInstanceMethod(storage, entries)) {
			BOOL threw = NO;
			@try {
				id obj = [[storage alloc] init];
				((id (*)(id, SEL, id))objc_msgSend)(obj, entries, nil);
				[obj release];
			} @catch (NSException *e) {
				threw = YES;
				printf("note trigger 3: %s: %s\n", [[e name] UTF8String], [[e reason] UTF8String]);
			}
			CHECK(!threw, "trigger 3: direct HTTPServiceEntriesWithFilter: did not raise");
		} else {
			printf("SKIP trigger 3: storage class or selector not present\n");
		}
		if (probe)
			printf("PROBE trigger 3 reached _init: %s\n", probeHits > before ? "yes" : "no");
	}
	printf(failures ? "FAIL cfnetwork-rbs-altsvc (%d)\n" : "PASS cfnetwork-rbs-altsvc\n", failures);
	return failures ? 1 : 0;
}
