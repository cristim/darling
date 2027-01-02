#!/bin/sh
# Host regression test for Carbon/IIgs/iigs_sound_output.c on LP64.
# Usage: sh tests/iigs/check_sound_output_lp64.sh [path/to/iigs_sound_output.c]
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
SRC="${1:-$ROOT/src/frameworks/Carbon/IIgs/iigs_sound_output.c}"
IIGS_DIR="$ROOT/src/frameworks/Carbon/IIgs"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/iigs-sound-lp64.XXXXXX")
trap 'rm -rf -- "$WORK"' EXIT

mkdir -p "$WORK/inc/Carbon"

cat > "$WORK/inc/Carbon/Carbon.h" <<'EOF'
#pragma once
#include <stdbool.h>
#include <stdint.h>
typedef unsigned char Boolean;
typedef uint16_t UInt16;
typedef int16_t OSErr;
typedef uint32_t OSType, UnsignedFixed;
typedef int32_t SInt32;
typedef int8_t SInt8;
typedef uint8_t* Ptr;
typedef struct { uint32_t hi, lo; } UnsignedWide;
typedef struct OpaqueSndChannel SndChannel;
typedef SndChannel* SndChannelPtr;
#pragma pack(push, 2)
typedef struct { unsigned short cmd; short param1; SInt32 param2; } SndCommand;
typedef void (*SndCallBackProcPtr)(SndChannelPtr, SndCommand*);
typedef SndCallBackProcPtr SndCallBackUPP;
typedef struct SndDoubleBuffer {
	SInt32 dbNumFrames;
	SInt32 dbFlags;
	SInt32 dbUserInfo[2];
	SInt8 dbSoundData[1];
} SndDoubleBuffer;
typedef SndDoubleBuffer* SndDoubleBufferPtr;
typedef void (*SndDoubleBackProcPtr)(SndChannelPtr, SndDoubleBufferPtr);
typedef SndDoubleBackProcPtr SndDoubleBackUPP;
typedef struct {
	short dbhNumChannels, dbhSampleSize, dbhCompressionID, dbhPacketSize;
	UnsignedFixed dbhSampleRate;
	SndDoubleBufferPtr dbhBufferPtr[2];
	SndDoubleBackUPP dbhDoubleBack;
} SndDoubleBufferHeader;
typedef SndDoubleBufferHeader* SndDoubleBufferHeaderPtr;
typedef struct {
	Ptr samplePtr;
	uint32_t numChannels, sampleRate;
	uint8_t encode, baseFrequency;
	uint32_t numFrames;
	UInt16 sampleSize;
} ExtSoundHeader;
struct OpaqueSndChannel {
	SndChannelPtr nextChan;
	Ptr firstMod;
	SndCallBackUPP callBack;
	long userInfo;
	long wait;
};
#pragma pack(pop)
#define pascal
enum {
	noErr = 0, paramErr = -50, sampledSynth = 5, extSH = 0xfe, kMiddleC = 60,
	bufferCmd = 81, callBackCmd = 13, dbBufferReady = 1, dbLastBuffer = 4,
};
void Microseconds(UnsignedWide* minTick);
OSErr SndNewChannel(SndChannelPtr* chan, short synth, long init, SndCallBackUPP cb);
OSErr SndDisposeChannel(SndChannelPtr chan, Boolean quietNow);
OSErr SndDoCommand(SndChannelPtr chan, const SndCommand* cmd, Boolean noWait);
OSErr SndPlayDoubleBuffer(SndChannelPtr chan, SndDoubleBufferHeaderPtr params);
static inline SndCallBackUPP NewSndCallBackUPP(SndCallBackProcPtr p) { return p; }
static inline void DisposeSndCallBackUPP(SndCallBackUPP p) { (void) p; }
SndDoubleBackUPP NewSndDoubleBackUPP(SndDoubleBackProcPtr p);
void DisposeSndDoubleBackUPP(SndDoubleBackUPP p);
EOF

cat > "$WORK/harness.c" <<'EOF'
#include <Carbon/Carbon.h>
#include "iigs_host_audio.h"
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static int g_failures;
#define CHECK(c) do { if (!(c)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #c); g_failures++; } } while (0)

static struct {
	bool used, sounds, upp_fail;
	int16_t pattern[4];
	uint64_t now_us;
	int new_calls, dispose_calls, docmd_calls, db_calls, upp_dispose_calls;
	OSErr new_err, db_err;
	SndChannel chan;
	SndDoubleBufferHeader last_hdr;
	int32_t init_flags[2];
	SInt32 init_frames[2];
	int aligned[2];
} g_st;

static void reset(void) {
	memset(&g_st, 0, sizeof(g_st));
	g_st.now_us = 1000000;
	g_st.pattern[0] = 0x1234; g_st.pattern[1] = -0x1234; g_st.pattern[2] = 0x7fff; g_st.pattern[3] = -0x8000;
}

void Microseconds(UnsignedWide* t) { t->hi = (uint32_t)(g_st.now_us >> 32); t->lo = (uint32_t)g_st.now_us; }
bool iigs_sound_used(struct iigs_sound* s) { (void) s; return g_st.used; }
bool iigs_sound_sounds(const struct iigs_sound* s) { (void) s; return g_st.sounds; }
void iigs_sound_render(struct iigs_sound* s, int16_t* out, size_t n) {
	(void) s;
	for (size_t i = 0; i < n; ++i)
		out[i] = g_st.pattern[i & 3];
}
SndDoubleBackUPP NewSndDoubleBackUPP(SndDoubleBackProcPtr p) { return g_st.upp_fail ? NULL : p; }
void DisposeSndDoubleBackUPP(SndDoubleBackUPP p) { (void) p; g_st.upp_dispose_calls++; }

OSErr SndNewChannel(SndChannelPtr* chan, short synth, long init, SndCallBackUPP cb) {
	(void) synth; (void) init;
	g_st.new_calls++;
	if (g_st.new_err != noErr) return g_st.new_err;
	memset(&g_st.chan, 0, sizeof(g_st.chan));
	g_st.chan.callBack = cb;
	*chan = &g_st.chan;
	return noErr;
}
OSErr SndDisposeChannel(SndChannelPtr chan, Boolean quietNow) {
	(void) chan; (void) quietNow;
	g_st.dispose_calls++;
	return noErr;
}
OSErr SndDoCommand(SndChannelPtr chan, const SndCommand* cmd, Boolean noWait) {
	(void) chan; (void) cmd; (void) noWait;
	g_st.docmd_calls++;
	return paramErr;
}
OSErr SndPlayDoubleBuffer(SndChannelPtr chan, SndDoubleBufferHeaderPtr p) {
	(void) chan;
	g_st.db_calls++;
	g_st.last_hdr = *p;
	for (int i = 0; i < 2; ++i) {
		g_st.aligned[i] = (((uintptr_t)&p->dbhBufferPtr[i]->dbFlags) & 3) == 0;
		g_st.init_flags[i] = p->dbhBufferPtr[i]->dbFlags;
		g_st.init_frames[i] = p->dbhBufferPtr[i]->dbNumFrames;
	}
	return g_st.db_err;
}

static uint16_t be16(const uint8_t* p) { return (uint16_t)((unsigned)p[0] << 8 | p[1]); }
static const uint8_t* pcm_of(SndDoubleBufferPtr b) { return (const uint8_t*)b + offsetof(SndDoubleBuffer, dbSoundData); }
static int all_zero(SndDoubleBufferPtr b, size_t nbytes) {
	const uint8_t* px = pcm_of(b);
	for (size_t i = 0; i < nbytes; ++i)
		if (px[i] != 0) return 0;
	return 1;
}
static int matches_pattern(SndDoubleBufferPtr b, size_t frames) {
	const uint8_t* px = pcm_of(b);
	for (size_t f = 0; f < frames; ++f)
		if (be16(px + 2 * f) != (uint16_t)g_st.pattern[f & 3]) return 0;
	return 1;
}
static int wait_for_pattern(struct iigs_output* out, size_t frames, int* used_mask) {
	for (int i = 0; i < 24; ++i) {
		SndDoubleBufferPtr b = g_st.last_hdr.dbhBufferPtr[i & 1];
		*used_mask |= 1 << (i & 1);
		b->dbFlags = 0;
		g_st.last_hdr.dbhDoubleBack(&g_st.chan, b);
		CHECK((b->dbFlags & dbBufferReady) != 0);
		if (matches_pattern(b, frames))
			return 1;
		iigs_output_poll(out);
	}
	return 0;
}

int main(void) {
	const int piece = IIGS_DOC_RATE / 100;
	struct iigs_sound snd;
	memset(&snd, 0, sizeof(snd));

	// 1. Unused sound does not open a channel.
	reset();
	struct iigs_output* out = iigs_output_create(&snd);
	CHECK(out != NULL);
	iigs_output_poll(out);
	CHECK(g_st.new_calls == 0 && g_st.db_calls == 0 && g_st.docmd_calls == 0);

	// 2. First use opens channel with SndPlayDoubleBuffer (never bufferCmd).
	g_st.used = true;
	iigs_output_poll(out);
	CHECK(g_st.new_calls == 1 && g_st.db_calls == 1 && g_st.docmd_calls == 0);
	CHECK(g_st.last_hdr.dbhNumChannels == 1 && g_st.last_hdr.dbhSampleSize == 16);
	CHECK(g_st.last_hdr.dbhCompressionID == 0 && g_st.last_hdr.dbhSampleRate == ((UnsignedFixed)IIGS_DOC_RATE << 16));
	CHECK(g_st.last_hdr.dbhBufferPtr[0] != NULL && g_st.last_hdr.dbhBufferPtr[1] != NULL);
	CHECK(g_st.last_hdr.dbhDoubleBack != NULL);
	CHECK(g_st.aligned[0] && g_st.aligned[1]);
	CHECK((g_st.init_flags[0] & dbBufferReady) && (g_st.init_flags[1] & dbBufferReady));
	CHECK(g_st.init_frames[0] == piece && g_st.init_frames[1] == piece);

	// 3. Initial double-back sees silence, NULL guards hold, then b0/b1 carry full BE16 pieces.
	if (g_st.last_hdr.dbhDoubleBack) {
		SndDoubleBufferPtr b0 = g_st.last_hdr.dbhBufferPtr[0];
		SndChannel null_ui = {0};
		b0->dbFlags = 0;
		g_st.last_hdr.dbhDoubleBack(NULL, b0);
		g_st.last_hdr.dbhDoubleBack(&g_st.chan, NULL);
		g_st.last_hdr.dbhDoubleBack(&null_ui, b0);
		CHECK(b0->dbFlags == 0);
		g_st.last_hdr.dbhDoubleBack(&g_st.chan, b0);
		CHECK((b0->dbFlags & dbBufferReady) != 0 && b0->dbNumFrames == piece);
		CHECK(all_zero(b0, (size_t)piece * 2));
		iigs_output_poll(out);
		int used_mask = 0;
		CHECK(wait_for_pattern(out, (size_t)piece, &used_mask) == 1 && used_mask == 3);
		// 4. Underrun refills zeros without crashing.
		for (int i = 0; i < 40; ++i) {
			SndDoubleBufferPtr b = g_st.last_hdr.dbhBufferPtr[i & 1];
			b->dbFlags = 0;
			g_st.last_hdr.dbhDoubleBack(&g_st.chan, b);
		}
		CHECK(all_zero(b0, (size_t)piece * 2) && (b0->dbFlags & dbBufferReady) != 0);
	}

	// 5. Idle past REST (30s) closes the channel; new sound reopens and resumes cleanly.
	g_st.used = false;
	g_st.now_us += 31000000ULL;
	iigs_output_poll(out);
	CHECK(g_st.dispose_calls == 1);
	g_st.used = true;
	g_st.now_us += 10000ULL;
	iigs_output_poll(out);
	CHECK(g_st.new_calls == 2 && g_st.db_calls == 2);
	CHECK((g_st.init_flags[0] & dbBufferReady) != 0 && (g_st.init_flags[1] & dbBufferReady) != 0);
	if (g_st.last_hdr.dbhDoubleBack) {
		int used_mask = 0;
		CHECK(wait_for_pattern(out, (size_t)piece, &used_mask) == 1 && used_mask == 3);
	}
	iigs_output_close(out);

	// 6. SndPlayDoubleBuffer error disposes channel and does not retry-storm.
	reset();
	g_st.used = true;
	g_st.db_err = paramErr;
	out = iigs_output_create(&snd);
	iigs_output_poll(out);
	CHECK(g_st.db_calls == 1 && g_st.dispose_calls == 1 && g_st.upp_dispose_calls == 1);
	iigs_output_poll(out);
	CHECK(g_st.db_calls == 1 && g_st.new_calls == 1);
	iigs_output_close(out);

	// 7. UPP allocation and SndNewChannel failures clean up without retry-storms.
	reset();
	g_st.used = true;
	g_st.upp_fail = true;
	out = iigs_output_create(&snd);
	iigs_output_poll(out);
	iigs_output_poll(out);
	CHECK(g_st.new_calls == 0 && g_st.db_calls == 0 && g_st.dispose_calls == 0);
	iigs_output_close(out);

	reset();
	g_st.used = true;
	g_st.new_err = paramErr;
	out = iigs_output_create(&snd);
	iigs_output_poll(out);
	iigs_output_poll(out);
	CHECK(g_st.new_calls == 1 && g_st.db_calls == 0 && g_st.dispose_calls == 0 && g_st.upp_dispose_calls == 1);
	iigs_output_close(out);

	if (g_failures) { fprintf(stderr, "FAIL (%d failures)\n", g_failures); return 1; }
	printf("PASS\n");
	return 0;
}
EOF

"${CC:-clang}" -std=c11 -Wall -Wextra -Wshadow -Wconversion -Werror=pointer-to-int-cast -Werror=int-to-pointer-cast \
	-I"$WORK/inc" -I"$IIGS_DIR" "$SRC" "$WORK/harness.c" -o "$WORK/check_sound_lp64"
"$WORK/check_sound_lp64"
