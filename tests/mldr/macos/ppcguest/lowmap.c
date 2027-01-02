/* lowmap.c: asks for memory exactly as LaunchCFMApp does (cfm_host_posix.c at b7024c6244, no window: window_size == 0):
 *   cfm_posix_reserve_low   mmap(0x10000, 0xFF0000, RW, PRIVATE|ANON) with the address as a hint, no MAP_FIXED; it counts only if the
 *                           result is the hint (else the range is unmapped again and nothing is reserved)
 *   posix_place_low         the maps go one after the other from 4 MiB
 *   map_locked              inside the reserved range: mmap(next, len, RW, PRIVATE|ANON|MAP_FIXED); without the reservation:
 *                           mmap(next, len, RW, PRIVATE|ANON) with the hint only, which counts only if the result is the hint
 *                           (map_hint() of launchcfmapp.c gives 4 MiB for a 68000/68010 and 0 for anything else; 0 is "no hint")
 *   posix_unmap             inside the reserved range: mmap(host, len, RW, PRIVATE|ANON|MAP_FIXED) over the pages, which must then be
 *                           zero-filled and writable; outside: munmap, and when the map was the last one the next address goes back
 * Usage: lowmap [nores]   (nores: as after a failed reservation, only the hint at 4 MiB is used)
 * Every check prints one line, PASS or FAIL, with the address asked and the address given (the address mmap really gave, and a note
 * when it failed or landed elsewhere); INFO lines say what a platform did where either answer is allowed, or that a row does not apply
 * to the mode or the page size (not counted). A row that could not run because an earlier step failed prints SKIP and is counted as
 * skipped. The last line is "lowmap: N checks, M failed, K rows skipped: PASSED|FAILED|INCOMPLETE". Exit 0 only with nothing failed
 * and nothing skipped, 1 with a failure, 2 with skips and no failure. checks + skipped is the same in every run of one mode.
 * Built for ppc as a guest of ppcg_host (freestanding, private libSystem), linked at 0x01000000 as LaunchCFMApp is (-image_base
 * 0x01000000), and natively on macOS as the reference: a 64-bit macOS process has 4 GiB of pagezero, so there every address is
 * moved up by BIAS (printed), and the page size is the host's. */
#ifdef __ppc__
#include "ppcguest/sys_ppc.h"
#define BIAS 0UL
#define PAGE 4096UL
#else
#include <stdlib.h>
#include <sys/mman.h>
#include <unistd.h>
#define BIAS 0x300000000UL
#define PAGE ((unsigned long)getpagesize())
#endif
#define NONE 0
#define READ 1
#define RW 3
#define PRIV_ANON 0x1002
#define FIXED 0x10
#define LOW_START (0x00010000UL + BIAS)
#define LOW_END (0x01000000UL + BIAS)
#define FOUR_MIB (0x00400000UL + BIAS)

static int failures, checks, skipped;
static const char *note;   /* said on the next FAIL line: why the given address is what it is */

static void out(const char *s) { unsigned long n = 0; while (s[n]) n++; write(1, s, n); }
static void hex(unsigned long v)
{
	char b[24]; int i = 22; b[23] = 0;
	do { b[i--] = "0123456789abcdef"[v & 15]; v >>= 4; } while (v);
	b[i] = 'x'; b[i - 1] = '0';
	out(b + i - 1);
}
static void dec(unsigned long v)
{
	char b[24]; int i = 23; b[23] = 0;
	do { b[--i] = (char)('0' + v % 10); v /= 10; } while (v);
	out(b + i);
}
static void line(int ok, const char *what, unsigned long asked, unsigned long given)
{
	checks++; failures += !ok;
	out(ok ? "PASS " : "FAIL "); out(what); out(": asked "); hex(asked); out(" got "); hex(given);
	if (!ok && note) { out(" ("); out(note); out(")"); }
	note = 0;
	out("\n");
}
/* a row that could not run because an earlier step failed */
static void skip(const char *what, const char *why) { skipped++; out("SKIP "); out(what); out(": "); out(why); out("\n"); }
static void info(const char *s) { out("INFO "); out(s); out("\n"); }
static int failed(void *p) { return (long)p == -1; }
static unsigned long up(unsigned long n) { return (n + PAGE - 1) / PAGE * PAGE; }
/* one byte per 4 KiB and the last byte: enough to see a page that is zero-filled or not */
#define STEP 4096UL
static void fill(unsigned long a, unsigned long len, unsigned char v) { volatile unsigned char *p = (unsigned char *)a; for (unsigned long i = 0; i < len; i += STEP) p[i] = v; p[len - 1] = v; }
static int all(unsigned long a, unsigned long len, unsigned char v)
{
	volatile unsigned char *p = (unsigned char *)a;
	for (unsigned long i = 0; i < len; i += STEP) if (p[i] != v) return 0;
	return p[len - 1] == v;
}

static unsigned long next, low_start, low_end, given;   /* given: what mmap really returned in do_map (-1 when it failed) */

/* map_locked, no window. Returns the map's address, or -1; given and note say what mmap did */
static void *do_map(unsigned long length)
{
	unsigned long at = next;
	int low = next >= low_start && next < low_end && length <= low_end - next;
	void *m = mmap((void *)at, length, RW, PRIV_ANON | (low ? FIXED : 0), -1, 0);
	given = (unsigned long)m;
	if (failed(m)) { note = "mmap failed"; return m; }
	if ((at != 0 && (unsigned long)m != at)) { munmap(m, length); note = "mmap gave another address, unmapped again"; return (void *)-1; }
	if (next != 0) next += up(length);
	return m;
}
/* posix_unmap, no window */
static void do_unmap(unsigned long host, unsigned long length)
{
	unsigned long span = up(length);
	int released;
	if (host >= low_start && host < low_end)
		released = !failed(mmap((void *)host, length, RW, PRIV_ANON | FIXED, -1, 0));
	else
		released = munmap((void *)host, length) == 0;
	if (released && next != 0 && host + span == next) next = host;
}

int main(int argc, char **argv)
{
	static const unsigned long len[] = { 0x1000, 0x23000, 0x10000, 0x5000, 0x40000 };
	unsigned long addr[5], at, r;
	void *m;
	int nores = argc > 1 && argv[1][0] == 'n';
	int res = !nores;   /* the rows about the reserved range apply only in this mode */

	out("lowmap: BIAS "); hex(BIAS); out(" page "); hex(PAGE); out(" image "); hex((unsigned long)&main);
	out(nores ? " mode: no reservation, only the hint at 4 MiB\n" : " mode: reservation of 0x10000 to 0x1000000\n");
	/* the launcher image lies outside 64 KiB to 16 MiB (linked at 0x01000000), and this program as well */
	line((unsigned long)&main < LOW_START || (unsigned long)&main >= LOW_END, "the image lies outside the range that is asked for", LOW_START, (unsigned long)&main);
	if (res) {
		m = mmap((void *)LOW_START, LOW_END - LOW_START, RW, PRIV_ANON, -1, 0);
		if (!failed(m) && (unsigned long)m != LOW_START) note = "the hint was not taken";
		if (failed(m)) note = "mmap failed";
		line((unsigned long)m == LOW_START, "reserve 0x10000 to 0x1000000 by hint (its end touches the image)", LOW_START, (unsigned long)m);
		if ((unsigned long)m == LOW_START) { low_start = LOW_START; low_end = LOW_END; }
		else if (!failed(m)) munmap(m, LOW_END - LOW_START);   /* as cfm_posix_reserve_low: not held, the maps use the hint only */
		if (low_start) {
			line(all(LOW_START, LOW_END - LOW_START, 0), "the reserved range is zero-filled", LOW_START, LOW_START);
			fill(LOW_START, PAGE, 7);
			line(all(LOW_START, PAGE, 7), "and writable", LOW_START, LOW_START);
			fill(LOW_START, PAGE, 0);
		} else {
			skip("the reserved range is zero-filled", "the reservation was refused");
			skip("the reserved range is writable", "the reservation was refused");
		}
	} else info("reservation rows do not apply: no reservation in this mode");
	next = FOUR_MIB;   /* posix_place_low */

	for (int i = 0; i < 5; i++) {
		at = next;
		m = do_map(len[i]);
		line((unsigned long)m == at, "map one after the other", at, given);
		if ((unsigned long)m == at) { addr[i] = at; fill(at, len[i], 0xA0 + i); }
		else addr[i] = 0;
	}
	for (int i = 0; i < 5; i++) {
		if (addr[i]) line(all(addr[i], len[i], 0xA0 + i), "the maps keep their contents", addr[i], addr[i]);
		else skip("the maps keep their contents", "that map failed");
	}

	/* a release in the middle: in the reserved range the pages are zero-filled and writable again, outside it they are gone (munmap) */
	if (addr[2]) {
		unsigned long was = next;
		do_unmap(addr[2], len[2]);
		line(next == was, "a release in the middle leaves the next address", was, next);
		if (low_start) {
			line(all(addr[2], len[2], 0), "the released pages in the middle are zero-filled", addr[2], addr[2]);
			fill(addr[2], len[2], 0x5A);
			line(all(addr[2], len[2], 0x5A), "and writable", addr[2], addr[2]);
		} else if (res) {
			skip("the released pages in the middle are zero-filled", "the reservation was refused");
			skip("the released pages in the middle are writable", "the reservation was refused");
		}
		line(all(addr[1], len[1], 0xA1) && all(addr[3], len[3], 0xA3), "its neighbours keep their contents", addr[2], addr[2]);
	} else {
		skip("a release in the middle leaves the next address", "the map to release failed");
		if (res) { skip("the released pages in the middle are zero-filled", "the map to release failed"); skip("the released pages in the middle are writable", "the map to release failed"); }
		skip("its neighbours keep their contents", "the map to release failed");
	}
	/* a release at the end */
	if (addr[4]) {
		do_unmap(addr[4], len[4]);
		line(next == addr[4], "a release at the end takes the next address back", addr[4], next);
		if (low_start) line(all(addr[4], len[4], 0), "the released pages at the end are zero-filled", addr[4], addr[4]);
		else if (res) skip("the released pages at the end are zero-filled", "the reservation was refused");
	} else {
		skip("a release at the end takes the next address back", "the map to release failed");
		if (res) skip("the released pages at the end are zero-filled", "the map to release failed");
	}
	/* a map after it */
	if (addr[4]) {
		at = next;
		m = do_map(len[3]);
		line((unsigned long)m == at, "a map after the release", at, given);
		if ((unsigned long)m == at) { line(all(at, len[3], 0), "is zero-filled", at, at); fill(at, len[3], 0xC3); }
		else skip("a map after the release is zero-filled", "that map failed");
	} else {
		skip("a map after the release", "the release at the end did not run");
		skip("a map after the release is zero-filled", "the release at the end did not run");
	}
	/* a length that is no multiple of the page: rounded up, the whole rounded range is the map's (map_locked passes the length as it is) */
	at = next;
	m = do_map(0x1234);
	line((unsigned long)m == at && next == at + up(0x1234), "an odd length is rounded up", at, given);
	if ((unsigned long)m == at) {
		line(all(at, up(0x1234), 0), "and its rounded range is zero-filled", at, at);
		fill(at, up(0x1234), 0xD4);
		line(all(at, up(0x1234), 0xD4), "and writable to the end of the page", at, at);
	} else {
		skip("an odd length: its rounded range is zero-filled", "that map failed");
		skip("an odd length: writable to the end of the page", "that map failed");
	}
	/* a fixed map over own pages whose protection was changed: READ and WRITE, zero-filled (posix_unmap inside the reservation) */
	if (!res) info("fixed-map rows over the reserved range do not apply: no reservation in this mode");
	else if (low_start && addr[0]) {
		line(mprotect((void *)addr[0], PAGE, READ) == 0, "mprotect to read only", addr[0], addr[0]);
		m = mmap((void *)addr[0], PAGE, RW, PRIV_ANON | FIXED, -1, 0);
		line((unsigned long)m == addr[0], "a fixed map over read-only pages", addr[0], (unsigned long)m);
		if ((unsigned long)m == addr[0]) { line(all(addr[0], PAGE, 0), "gives zero-filled pages", addr[0], addr[0]); fill(addr[0], PAGE, 1); line(all(addr[0], PAGE, 1), "that are writable", addr[0], addr[0]); }
		else { skip("the fixed map over read-only pages gives zero-filled pages", "that map failed"); skip("the fixed map over read-only pages is writable", "that map failed"); }
		mprotect((void *)addr[0], PAGE, NONE);
		m = mmap((void *)addr[0], PAGE, RW, PRIV_ANON | FIXED, -1, 0);
		line((unsigned long)m == addr[0], "a fixed map over pages with no access", addr[0], (unsigned long)m);
		if ((unsigned long)m == addr[0]) { line(all(addr[0], PAGE, 0), "gives zero-filled pages", addr[0], addr[0]); fill(addr[0], PAGE, 1); line(all(addr[0], PAGE, 1), "that are writable", addr[0], addr[0]); }
		else { skip("the fixed map over no-access pages gives zero-filled pages", "that map failed"); skip("the fixed map over no-access pages is writable", "that map failed"); }
	} else {
		const char *why = low_start ? "the first map failed" : "the reservation was refused";
		skip("mprotect to read only", why);
		skip("a fixed map over read-only pages", why);
		skip("the fixed map over read-only pages gives zero-filled pages", why);
		skip("the fixed map over read-only pages is writable", why);
		skip("a fixed map over pages with no access", why);
		skip("the fixed map over no-access pages gives zero-filled pages", why);
		skip("the fixed map over no-access pages is writable", why);
	}
	/* one 4 KiB page replaced, its neighbours kept (on a host with 16 KiB pages the guest's pages are smaller than the host's) */
	if (!res) info("the one-page row does not apply: no reservation in this mode");
	else if (PAGE != 4096UL) info("the one-page row does not apply: the page here is not 4 KiB");
	else if (low_start) {
		at = FOUR_MIB + 0x800000UL;   /* a range of the reservation that nothing above used */
		m = mmap((void *)at, 4 * 4096UL, RW, PRIV_ANON | FIXED, -1, 0);
		if ((unsigned long)m == at) {
			for (int i = 0; i < 4; i++) fill(at + i * 4096UL, 4096UL, 0xE0 + i);
			m = mmap((void *)(at + 4096UL), 4096UL, RW, PRIV_ANON | FIXED, -1, 0);
			line((unsigned long)m == at + 4096UL && all(at + 4096UL, 4096UL, 0), "a fixed map of one 4 KiB page is zero-filled", at + 4096UL, (unsigned long)m);
			line(all(at, 4096UL, 0xE0) && all(at + 8192UL, 4096UL, 0xE2) && all(at + 12288UL, 4096UL, 0xE3), "and the three neighbours keep their contents", at, at);
		} else {
			skip("a fixed map of one 4 KiB page is zero-filled", "the range for the row could not be mapped");
			skip("the three neighbours keep their contents", "the range for the row could not be mapped");
		}
	} else {
		skip("a fixed map of one 4 KiB page is zero-filled", "the reservation was refused");
		skip("the three neighbours keep their contents", "the reservation was refused");
	}
	/* munmap of one 4 KiB page of a map: the others stay (a map by hint, outside the reserved range) */
	if (PAGE != 4096UL) info("the munmap row does not apply: the page here is not 4 KiB");
	else {
		at = FOUR_MIB + 0x3000000UL;   /* above the image, so never inside the reservation */
		m = mmap((void *)at, 4 * 4096UL, RW, PRIV_ANON, -1, 0);
		if (!failed(m)) {
			at = (unsigned long)m;
			for (int i = 0; i < 4; i++) fill(at + i * 4096UL, 4096UL, 0xF0 + i);
			line(munmap((void *)(at + 4096UL), 4096UL) == 0, "munmap of one 4 KiB page", at + 4096UL, at + 4096UL);
			line(all(at, 4096UL, 0xF0) && all(at + 8192UL, 4096UL, 0xF2) && all(at + 12288UL, 4096UL, 0xF3), "keeps the three neighbours", at, at);
			munmap((void *)at, 4096UL); munmap((void *)(at + 8192UL), 2 * 4096UL);
		} else {
			skip("munmap of one 4 KiB page", "the map for the row could not be made");
			skip("munmap of one 4 KiB page keeps the three neighbours", "the map for the row could not be made");
		}
	}
	/* a range with a hole: the guest has unmapped one page in the middle of its own reservation; a fixed map over the whole range
	   is refused on ppcg_host (the pages around keep their content) and allowed on Darwin (all of it is zero-filled then) */
	if (!res) info("the hole row does not apply: no reservation in this mode");
	else if (PAGE != 4096UL) info("the hole row does not apply: the page here is not 4 KiB");
	else {
		at = FOUR_MIB + 0xA00000UL;
		m = low_start ? mmap((void *)at, 3 * 4096UL, RW, PRIV_ANON | FIXED, -1, 0) : (void *)-1;
		if ((unsigned long)m == at) {
			for (int i = 0; i < 3; i++) fill(at + i * 4096UL, 4096UL, 0x99); /* fill each page's last byte too */
			munmap((void *)(at + 4096UL), 4096UL);
			m = mmap((void *)at, 3 * 4096UL, RW, PRIV_ANON | FIXED, -1, 0);
			if (failed(m)) { info("a fixed map over a range with a hole was refused"); line(all(at, 4096UL, 0x99) && all(at + 8192UL, 4096UL, 0x99), "the pages around the hole keep their content", at, (unsigned long)m); }
			else { info("a fixed map over a range with a hole was allowed"); line((unsigned long)m == at && all(at, 3 * 4096UL, 0), "and it is zero-filled", at, (unsigned long)m); }
		} else skip("a fixed map over a range with a hole", low_start ? "the range for the row could not be mapped" : "the reservation was refused");
	}
	/* a hint on a range in use: another address, or the same as Darwin does, never an error, and what was there stays */
	if (addr[1]) {
		m = mmap((void *)addr[1], len[1], RW, PRIV_ANON, -1, 0);
		if (failed(m)) note = "mmap failed";
		line(!failed(m), "a hint on a range in use is not an error", addr[1], (unsigned long)m);
		if (!failed(m)) {
			info((unsigned long)m == addr[1] ? "the same address was given" : "another address was given");
			line((unsigned long)m == addr[1] || all(addr[1], len[1], 0xA1), "and the map that was there is not replaced", addr[1], (unsigned long)m);
			if ((unsigned long)m != addr[1]) munmap(m, len[1]);
		} else skip("a hint on a range in use: the map that was there is not replaced", "the map with the hint failed");
	} else {
		skip("a hint on a range in use is not an error", "the map to ask for failed");
		skip("a hint on a range in use: the map that was there is not replaced", "the map to ask for failed");
	}
	/* a hint that is not on a page */
	m = mmap((void *)(FOUR_MIB + 0x5000000UL + 0x100), PAGE, RW, PRIV_ANON, -1, 0);
	if (failed(m)) note = "mmap failed";
	line(!failed(m), "a hint that is not on a page is not an error", FOUR_MIB + 0x5000100UL, (unsigned long)m);
	if (!failed(m)) { info((unsigned long)m % PAGE == 0 ? "the given address is on a page" : "the given address is not on a page"); munmap(m, PAGE); }
	/* no hint, and address 0 is no hint either */
	for (r = 0; r < 2; r++) {
		m = mmap(0, PAGE, RW, PRIV_ANON, -1, 0);
		if (failed(m)) note = "mmap failed";
		line(!failed(m) && (unsigned long)m % PAGE == 0 && (unsigned long)m != 0, r ? "address 0 is no hint" : "no hint", 0, (unsigned long)m);
		if (!failed(m)) {
			line(!low_start || (unsigned long)m < low_start || (unsigned long)m >= low_end, "and stays out of the reserved range", 0, (unsigned long)m);
			munmap(m, PAGE);
		} else skip("no hint: stays out of the reserved range", "the map failed");
	}
	out("lowmap: "); dec((unsigned long)checks); out(" checks, "); dec((unsigned long)failures); out(" failed, "); dec((unsigned long)skipped);
	out(failures ? " rows skipped: FAILED\n" : skipped ? " rows skipped: INCOMPLETE\n" : " rows skipped: PASSED\n");
	exit(failures ? 1 : skipped ? 2 : 0);
	return 0;
}
