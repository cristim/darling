// CFLAGS: -O1
// mDNSResponder: asks the daemon for its version, then registers a service for this machine only and finds it by browsing.
#include <arpa/inet.h>
#include <dns_sd.h>
#include <poll.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static int bad, registered, found, resolved;
static char name[64];

static void expect(int ok, const char* what)
{
	printf("%s: %s\n", ok ? "ok" : "FAIL", what);
	bad |= !ok;
}

static void onRegister(DNSServiceRef ref, DNSServiceFlags flags, DNSServiceErrorType error, const char* service, const char* type, const char* domain, void* context)
{
	printf("registered %s %s%s, error %d\n", service, type, domain, (int)error);
	registered = !error;
}

static void onBrowse(DNSServiceRef ref, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char* service, const char* type, const char* domain, void* context)
{
	if (!error && (flags & kDNSServiceFlagsAdd) && !strcmp(service, name))
		found = 1;
}

static void onResolve(DNSServiceRef ref, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char* full, const char* host, uint16_t port, uint16_t length, const unsigned char* text, void* context)
{
	uint8_t valueLength = 0;
	const void* value = TXTRecordGetValuePtr(length, text, "color", &valueLength);

	printf("resolved %s to %s port %d, error %d\n", full, host, ntohs(port), (int)error);
	resolved = !error && ntohs(port) == 4242 && value && valueLength == 4 && !memcmp(value, "blue", 4);
}

static void waitFor(DNSServiceRef ref, int* done)
{
	time_t end = time(NULL) + 15;

	while (!*done && time(NULL) < end) {
		struct pollfd descriptor = { DNSServiceRefSockFD(ref), POLLIN, 0 };
		if (poll(&descriptor, 1, 1000) > 0 && DNSServiceProcessResult(ref))
			return;
	}
}

int main(void)
{
	DNSServiceRef registration = NULL, browser = NULL, resolver = NULL;
	const uint32_t here = kDNSServiceInterfaceIndexLocalOnly;
	uint32_t version = 0, size = sizeof(version);
	DNSServiceErrorType error = DNSServiceGetProperty(kDNSServiceProperty_DaemonVersion, &version, &size);
	TXTRecordRef text;

	printf("daemon version %u, error %d\n", version, (int)error);
	expect(!error && version, "the daemon answers");
	snprintf(name, sizeof(name), "applebump-%d", (int)getpid());
	TXTRecordCreate(&text, 0, NULL);
	expect(!TXTRecordSetValue(&text, "color", 4, "blue"), "TXT record");
	error = DNSServiceRegister(&registration, 0, here, name, "_applebump._tcp", NULL, NULL, htons(4242), TXTRecordGetLength(&text), TXTRecordGetBytesPtr(&text), onRegister, NULL);
	if (!error)
		waitFor(registration, &registered);
	expect(!error && registered, "DNSServiceRegister");
	error = DNSServiceBrowse(&browser, 0, here, "_applebump._tcp", NULL, onBrowse, NULL);
	if (!error)
		waitFor(browser, &found);
	expect(!error && found, "DNSServiceBrowse finds the service");
	error = DNSServiceResolve(&resolver, 0, here, name, "_applebump._tcp", "local.", onResolve, NULL);
	if (!error)
		waitFor(resolver, &resolved);
	expect(!error && resolved, "DNSServiceResolve returns the port and the TXT value");
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
