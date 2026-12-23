#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
static void cmp(const char *n, const AEDesc *a, const AEDesc *b) { Boolean r = 9; OSErr e = AECompareDesc(a, b, &r); printf("compare %s: err %d result %d\n", n, e, r); }
static void size(const char *n, const AEDesc *d) {
    Size s = AESizeOfFlattenedDesc(d), used = -1; char *b = calloc(1, 4096); OSStatus e = AEFlattenDesc(d, b, 4096, &used);
    printf("size %s: %ld, flatten err %d used %ld\n", n, (long)s, (int)e, (long)used);
    if (s > 0) { used = -1; e = AEFlattenDesc(d, b, s, &used); printf("  exact buffer: err %d used %ld\n", (int)e, (long)used); }
    free(b); }
int main(void) {
    setvbuf(stdout, NULL, _IOLBF, 0);
    AEDesc a, b, c, d, n, n2, odd, empty; int one = 1, two = 2;
    AECreateDesc(typeSInt32, &one, 4, &a); AECreateDesc(typeSInt32, &one, 4, &b); AECreateDesc(typeSInt32, &two, 4, &c); AECreateDesc(typeUInt32, &one, 4, &d);
    AECreateDesc(typeNull, NULL, 0, &n); AEInitializeDesc(&n2); AECreateDesc(typeUTF8Text, "abc", 3, &odd); AECreateDesc(typeUTF8Text, "", 0, &empty);
    AEDescList l, l2, l3; AERecord r, r2; AECreateList(NULL, 0, false, &l); AECreateList(NULL, 0, false, &l2); AECreateList(NULL, 0, false, &l3);
    AEPutDesc(&l, 0, &a); AEPutDesc(&l, 0, &odd); AEPutDesc(&l2, 0, &a); AEPutDesc(&l2, 0, &odd); AEPutDesc(&l3, 0, &odd); AEPutDesc(&l3, 0, &a);
    AECreateList(NULL, 0, true, &r); AECreateList(NULL, 0, true, &r2);
    AEPutKeyDesc(&r, 'aaaa', &a); AEPutKeyDesc(&r, 'bbbb', &odd); AEPutKeyDesc(&r2, 'bbbb', &odd); AEPutKeyDesc(&r2, 'aaaa', &a);
    cmp("equal values", &a, &b); cmp("same descriptor", &a, &a); cmp("other value", &a, &c); cmp("other type, same bytes", &a, &d); cmp("null and null", &n, &n2); cmp("null and value", &n, &a);
    cmp("empty and null", &empty, &n); cmp("text", &odd, &odd); cmp("lists", &l, &l2); cmp("lists in another order", &l, &l3); cmp("list and record", &l, &r); cmp("records in another key order", &r, &r2);
    size("int", &a); size("null", &n); size("3 bytes of text", &odd); size("empty text", &empty); size("list", &l); size("record", &r);
    AEDescList e; AECreateList(NULL, 0, false, &e); size("empty list", &e); AERecord er; AECreateList(NULL, 0, true, &er); size("empty record", &er); cmp("empty list and empty record", &e, &er);
    AppleEvent ev; ProcessSerialNumber psn = {0, kCurrentProcess}; AEAddressDesc to; AECreateDesc(typeProcessSerialNumber, &psn, sizeof psn, &to);
    AECreateAppleEvent('aevt', 'odoc', &to, kAutoGenerateReturnID, kAnyTransactionID, &ev); AEPutParamDesc(&ev, keyDirectObject, &l); size("event", &ev); cmp("event with itself", &ev, &ev);
    puts("NULL arguments:"); printf("size NULL: %ld\n", (long)AESizeOfFlattenedDesc(NULL)); puts("END"); return 0; }
