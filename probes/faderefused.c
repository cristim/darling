#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <math.h>
static void try(const char *what, float seconds, CGDisplayFadeReservationToken start) {
	CGDisplayFadeReservationToken t = start;
	CGError e = CGAcquireDisplayFadeReservation(seconds, &t);
	printf("%s: err %d, token %#x -> %s", what, e, start, t == start ? "unchanged\n" : "");
	if (t != start) printf("%#x\n", t);
}
int main(void) {
	try("interval 0", 0, 0xdeadbeef); try("interval -1", -1, 0xdeadbeef); try("-inf", -INFINITY, 0xdeadbeef);
	CGDisplayFadeReservationToken held = 0xdeadbeef;
	printf("acquire: %d token %#x\n", CGAcquireDisplayFadeReservation(5, &held), held);
	try("refused", 2, 0xdeadbeef); try("refused", 2, 7); try("refused, interval 0", 0, 0xdeadbeef);
	CGDisplayFadeReservationToken own = held;
	printf("refused with the held token's variable: %d", CGAcquireDisplayFadeReservation(2, &own)); printf(" same %d\n", own == held);
	printf("release: %d\n", CGReleaseDisplayFadeReservation(held));
	return 0;
}
