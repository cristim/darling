/* Minimal stand-in for the dispatch data API, enough for the decoders. */
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/param.h>
#include <sys/types.h>

void *_NSConcreteStackBlock[32];
void _Block_object_assign(void *a, const void *b, const int c) { (void)a; (void)b; (void)c; }
void _Block_object_dispose(const void *a, const int c) { (void)a; (void)c; }

#define DISPATCH_UNUSED __attribute__((unused))
#define DISPATCH_DATA_DESTRUCTOR_FREE 1
#define DISPATCH_DATA_DESTRUCTOR_DEFAULT 0

struct data { size_t size, nreg, *len; uint8_t *bytes; int refs; };
typedef struct data *dispatch_data_t;
typedef bool (^applier_t)(dispatch_data_t, size_t, const void *, size_t);

static int failures;
static struct data empty_data = { .refs = 1 };
#define dispatch_data_empty (&empty_data)

static void *dup_bytes(const void *p, size_t n)
{
	void *r = malloc(n ? n : 1);
	if (n) memcpy(r, p, n);
	return r;
}
static dispatch_data_t data_new(const void *a, size_t an, const void *b, size_t bn,
		const size_t *al, size_t ac, const size_t *bl, size_t bc)
{
	dispatch_data_t d = calloc(1, sizeof(*d));
	d->refs = 1;
	d->size = an + bn;
	d->bytes = malloc(d->size ? d->size : 1);
	if (an) memcpy(d->bytes, a, an);
	if (bn) memcpy(d->bytes + an, b, bn);
	d->nreg = ac + bc;
	d->len = malloc((d->nreg + 1) * sizeof(size_t));
	if (ac) memcpy(d->len, al, ac * sizeof(size_t));
	if (bc) memcpy(d->len + ac, bl, bc * sizeof(size_t));
	return d;
}
static void dispatch_retain(dispatch_data_t d) { d->refs++; }
static void dispatch_release(dispatch_data_t d)
{
	if (d == dispatch_data_empty || --d->refs) return;
	free(d->bytes); free(d->len); free(d);
}
static dispatch_data_t dispatch_data_create(const void *buf, size_t size, void *q, int destructor)
{
	(void)q;
	if (size > (1u << 24)) { /* a wrapped size_t */
		failures++;
		if (failures < 5) printf("  wrapped size %zu\n", size);
		size = 0;
	}
	dispatch_data_t d = size ? data_new(buf, size, NULL, 0, &size, 1, NULL, 0) : dispatch_data_empty;
	if (destructor == DISPATCH_DATA_DESTRUCTOR_FREE) free((void *)buf);
	return d;
}
static dispatch_data_t dispatch_data_create_concat(dispatch_data_t a, dispatch_data_t b)
{
	return data_new(a->bytes, a->size, b->bytes, b->size, a->len, a->nreg, b->len, b->nreg);
}
static bool dispatch_data_apply(dispatch_data_t d, applier_t fn)
{
	size_t off = 0;
	for (size_t i = 0; i < d->nreg; i++) {
		void *copy = dup_bytes(d->bytes + off, d->len[i]); /* exact size, for ASan */
		bool ok = fn(d, off, copy, d->len[i]);
		free(copy);
		if (!ok) return false;
		off += d->len[i];
	}
	return true;
}
