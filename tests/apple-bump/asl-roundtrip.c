// CFLAGS: -O1 -Wno-deprecated-declarations
// syslog: message objects, a private log store, and a message that goes through syslogd and is found again.
#include <asl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int bad;

static void expect(int ok, const char* what)
{
	printf("%s: %s\n", ok ? "ok" : "FAIL", what);
	bad |= !ok;
}

static int found(aslclient client, const char* sender, const char* text)
{
	aslmsg query = asl_new(ASL_TYPE_QUERY), message;
	int count = 0;

	asl_set_query(query, ASL_KEY_SENDER, sender, ASL_QUERY_OP_EQUAL);
	asl_set_query(query, ASL_KEY_MSG, text, ASL_QUERY_OP_EQUAL);
	asl_object_t answer = asl_search(client, query);
	while ((message = asl_next(answer)))
		count++;
	asl_release(answer);
	asl_release(query);
	return count;
}

int main(void)
{
	char sender[32], text[48], path[64];
	int count = 0;

	snprintf(sender, sizeof(sender), "applebump%d", (int)getpid());
	snprintf(text, sizeof(text), "message from %d", (int)getpid());
	aslmsg message = asl_new(ASL_TYPE_MSG);
	expect(message && !asl_set(message, "Color", "blue") && !strcmp(asl_get(message, "Color"), "blue"), "asl_set and asl_get");
	asl_unset(message, "Color");
	expect(!asl_get(message, "Color"), "asl_unset");
	asl_set(message, ASL_KEY_SENDER, sender);
	asl_set(message, ASL_KEY_MSG, text);
	char* line = asl_format(message, "$(Sender): $(Message)", ASL_TIME_FMT_SEC, ASL_ENCODE_NONE);
	printf("formatted: %s\n", line ? line : "(null)");
	expect(line && strstr(line, sender) && strstr(line, text), "asl_format");

	snprintf(path, sizeof(path), "/tmp/%s.asl", sender);
	aslclient file = asl_open_path(path, ASL_OPT_OPEN_WRITE | ASL_OPT_CREATE_STORE);
	expect(file != NULL, "asl_open_path creates a store");
	if (file) {
		asl_set(message, ASL_KEY_LEVEL, "5");
		expect(!asl_send(file, message), "asl_send to the store");
		asl_close(file);
		file = asl_open_path(path, 0);
		expect(file && found(file, sender, text) == 1, "the store returns the message once");
		asl_close(file);
	}

	aslclient client = asl_open(sender, "user", ASL_OPT_NO_DELAY | ASL_OPT_NO_REMOTE);
	expect(client && !asl_log(client, NULL, ASL_LEVEL_ERR, "%s", text), "asl_log to syslogd");
	for (int i = 0; i < 20 && !count; i++) {
		usleep(500000);
		count = found(client, sender, text);
	}
	expect(count == 1, "syslogd returns the message once");
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
