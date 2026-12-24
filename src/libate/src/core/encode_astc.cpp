// SPDX-License-Identifier: GPL-3.0-only
// ASTC LDR through ARM's astc-encoder (Apache-2.0), one block per call, with a process-wide pool of
// its contexts: making one builds large tables, and one serves only one thread at a time.
#include <pthread.h>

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

// per configuration; a thread beyond this many waits for a block of another to finish
constexpr int MAX_CONTEXTS = 8;

struct pool {
	astcenc_context *idle[MAX_CONTEXTS];
	int idle_count, made;
};

pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
pthread_cond_t released = PTHREAD_COND_INITIALIZER;
// [8x8][srgb][best][equal weights], never freed
pool pools[2][2][2][2];

// GUESS G35 and G36, see GUESS.tsv. Call with the lock held: astcenc_config_init writes a static.
astcenc_context *make_context(unsigned dim, bool srgb, bool best, bool equal_weights)
{
	astcenc_config config;
	astcenc_context *context = nullptr;
	// only compression is used, which lets the tables leave out what it never emits
	unsigned flags = ASTCENC_FLG_SELF_DECOMPRESS_ONLY;
	if (!equal_weights)
		flags |= ASTCENC_FLG_USE_PERCEPTUAL;
	if (astcenc_config_init(srgb ? ASTCENC_PRF_LDR_SRGB : ASTCENC_PRF_LDR, dim, dim, 1,
	        best ? ASTCENC_PRE_THOROUGH : ASTCENC_PRE_FAST, flags, &config) != ASTCENC_SUCCESS ||
	    astcenc_context_alloc(&config, 1, &context, nullptr) != ASTCENC_SUCCESS)
		return nullptr;
	return context;
}

} // namespace

bool ate_encode_astc_block(uint32_t dim, const uint8_t *rgba, bool srgb, bool best,
    bool equal_weights, uint8_t block[16]) ATE_NOEXCEPT
{
	pool &p = pools[dim == 8][srgb][best][equal_weights];
	astcenc_context *context = nullptr;

	pthread_mutex_lock(&lock);
	while (!p.idle_count && p.made == MAX_CONTEXTS)
		pthread_cond_wait(&released, &lock);
	if (p.idle_count)
		context = p.idle[--p.idle_count];
	else if ((context = make_context(dim, srgb, best, equal_weights)))
		p.made++;
	pthread_mutex_unlock(&lock);
	if (!context)
		return false;

	void *slice = const_cast<uint8_t *>(rgba);
	astcenc_image image = {dim, dim, 1, ASTCENC_TYPE_U8, &slice};
	const astcenc_swizzle swizzle = {ASTCENC_SWZ_R, ASTCENC_SWZ_G, ASTCENC_SWZ_B, ASTCENC_SWZ_A};
	bool ok = astcenc_compress_image(context, &image, &swizzle, block, 16, 0) == ASTCENC_SUCCESS;

	pthread_mutex_lock(&lock);
	p.idle[p.idle_count++] = context;
	pthread_cond_broadcast(&released);
	pthread_mutex_unlock(&lock);
	return ok;
}
