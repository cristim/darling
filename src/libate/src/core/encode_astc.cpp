// SPDX-License-Identifier: GPL-3.0-only
// ASTC LDR through ARM's astc-encoder (Apache-2.0), one block per call, with a process-wide pool of
// its contexts, as one serves only one thread at a time. Those of a configuration share the large
// tables of the first one made.
#include <pthread.h>
#include <stdlib.h>
#include <unistd.h>

#include "astcenc.h"

#include "encode.h"

// upstream's prepare_angular_tables, renamed by astcenc.cmake
void ate_astcenc_angular_tables();

// Upstream rewrites these global tables on every context allocation, while other contexts may be
// reading them.
void prepare_angular_tables()
{
	static pthread_once_t once = PTHREAD_ONCE_INIT;
	pthread_once(&once, ate_astcenc_angular_tables);
}

namespace {

struct context {
	astcenc_context *astc;
	context *next;
};

// never freed: idle holds up to one context per CPU, and root owns the tables of the others
struct pool {
	context *idle;
	astcenc_context *root;
	long made;
};

pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
pthread_cond_t released = PTHREAD_COND_INITIALIZER;
// [8x8][srgb][best][equal weights]
pool pools[2][2][2][2];

// GUESS G35 and G36, see GUESS.tsv. Call with the lock held: astcenc_config_init writes a static.
context *make_context(pool &p, unsigned dim, bool srgb, bool best, bool equal_weights)
{
	astcenc_config config;
	// only compression is used, which lets the tables leave out what it never emits
	unsigned flags = ASTCENC_FLG_SELF_DECOMPRESS_ONLY;
	if (!equal_weights)
		flags |= ASTCENC_FLG_USE_PERCEPTUAL;
	if (!p.root &&
	    astcenc_config_init(srgb ? ASTCENC_PRF_LDR_SRGB : ASTCENC_PRF_LDR, dim, dim, 1,
	        best ? ASTCENC_PRE_THOROUGH : ASTCENC_PRE_FAST, flags, &config) != ASTCENC_SUCCESS)
		return nullptr;
	context *c = static_cast<context *>(malloc(sizeof *c));
	if (!c || astcenc_context_alloc(p.root ? nullptr : &config, 1, &c->astc, p.root) != ASTCENC_SUCCESS) {
		free(c);
		return nullptr;
	}
	if (!p.root)
		p.root = c->astc;
	p.made++;
	return c;
}

// A context for this thread alone; waits for one when there are as many as CPUs or no other can be
// made, and returns nullptr when there is none to wait for.
context *take(pool &p, unsigned dim, bool srgb, bool best, bool equal_weights)
{
	context *c = nullptr;

	pthread_mutex_lock(&lock);
	for (;;) {
		if (p.idle) {
			c = p.idle;
			p.idle = c->next;
			break;
		}
		if ((!p.made || p.made < sysconf(_SC_NPROCESSORS_ONLN)) &&
		    (c = make_context(p, dim, srgb, best, equal_weights)))
			break;
		if (!p.made)
			break;
		pthread_cond_wait(&released, &lock);
	}
	pthread_mutex_unlock(&lock);
	return c;
}

void give_back(pool &p, context *c)
{
	pthread_mutex_lock(&lock);
	c->next = p.idle;
	p.idle = c;
	pthread_cond_broadcast(&released);
	pthread_mutex_unlock(&lock);
}

} // namespace

bool ate_encode_astc_block(uint32_t dim, const uint8_t *rgba, bool srgb, bool best,
    bool equal_weights, uint8_t block[16]) ATE_NOEXCEPT
{
	pool &p = pools[dim == 8][srgb][best][equal_weights];
	context *c = take(p, dim, srgb, best, equal_weights);
	if (!c)
		return false;

	void *slice = const_cast<uint8_t *>(rgba);
	astcenc_image image = {dim, dim, 1, ASTCENC_TYPE_U8, &slice};
	const astcenc_swizzle swizzle = {ASTCENC_SWZ_R, ASTCENC_SWZ_G, ASTCENC_SWZ_B, ASTCENC_SWZ_A};
	bool ok = astcenc_compress_image(c->astc, &image, &swizzle, block, 16, 0) == ASTCENC_SUCCESS;

	give_back(p, c);
	return ok;
}
