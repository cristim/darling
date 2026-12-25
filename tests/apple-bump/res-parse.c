// CFLAGS: -O1 -lresolv
// libresolv parses a fixed DNS answer: one question, one A record with a compressed name.
#include <arpa/nameser.h>
#include <netinet/in.h>
#include <resolv.h>
#include <stdio.h>
#include <string.h>

int main(void)
{
	static const unsigned char packet[] = {
		0x12, 0x34, 0x81, 0x80, 0, 1, 0, 1, 0, 0, 0, 0,
		7, 'd', 'a', 'r', 'l', 'i', 'n', 'g', 4, 't', 'e', 's', 't', 0, 0, 1, 0, 1,
		0xc0, 0x0c, 0, 1, 0, 1, 0, 0, 0x0e, 0x10, 0, 4, 192, 0, 2, 7,
	};
	ns_msg msg;
	ns_rr rr;
	if (ns_initparse(packet, sizeof(packet), &msg) != 0 || ns_msg_id(msg) != 0x1234 || ns_msg_count(msg, ns_s_an) != 1 ||
		ns_parserr(&msg, ns_s_an, 0, &rr) != 0 || strcmp(ns_rr_name(rr), "darling.test") != 0 ||
		ns_rr_type(rr) != ns_t_a || ns_rr_ttl(rr) != 3600 || ns_rr_rdlen(rr) != 4 ||
		memcmp(ns_rr_rdata(rr), "\xc0\x00\x02\x07", 4) != 0) {
		printf("FAIL: fixed packet parsed wrongly\n");
		return 1;
	}
	printf("PASS\n");
	return 0;
}
