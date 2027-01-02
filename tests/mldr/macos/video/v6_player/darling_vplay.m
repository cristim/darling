/* SPDX-License-Identifier: GPL-3.0-only
 * Standalone H.264/MP4/MOV player binary over Darling AVFoundation
 * (AVPlaybackEngine.m + avpe_demux_mp4.c + qt_mov_probe.c), Darling VideoToolbox
 * (VTSessions.c + vt_backend_darlinghost.c), and libdarlinghost (dh_vdec_* + dh_window_*).
 * ZERO FFmpeg and ZERO Apple AVFoundation/VideoToolbox linkage.
 *
 * Usage:
 *   darling_vplay [--onscreen|--offscreen] [--rate R] [--max-frames N]
 *                 [--seek-sec S] [--verify-ref BGRA.ref] [--min-presents N]
 *                 [--title STR] <clip.mp4|clip.mov>
 */
#import <Foundation/Foundation.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include "AVPlaybackEngine.h"
#include "darlinghost.h"
#include "darlinghost_host.h"

#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <math.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define DIE(fmt, ...) do { fprintf(stderr, "darling_vplay: " fmt "\n", ##__VA_ARGS__); exit(1); } while (0)
#define CHECK(c, fmt, ...) do { if (!(c)) DIE(fmt, ##__VA_ARGS__); } while (0)

typedef struct {
    uint64_t hash;
    int w, h;
} RefRow;

static uint64_t fnv1a(uint64_t h, const uint8_t *p, size_t n)
{
    for (size_t i = 0; i < n; i++)
        h = (h ^ p[i]) * 0x100000001b3ULL;
    return h;
}

static RefRow *load_refs(const char *path, size_t *out_n)
{
    FILE *fp = fopen(path, "r");
    CHECK(fp != NULL, "cannot open ref %s", path);
    size_t cap = 64, n = 0;
    RefRow *rows = calloc(cap, sizeof(*rows));
    CHECK(rows != NULL, "calloc refs");
    char buf[256];
    while (fgets(buf, sizeof(buf), fp)) {
        if (!buf[0] || buf[0] == '\n') continue;
        if (n == cap) {
            cap *= 2;
            rows = realloc(rows, cap * sizeof(*rows));
            CHECK(rows != NULL, "realloc refs");
        }
        char key[32], fmt[16], cicp[32];
        unsigned long long h = 0;
        CHECK(sscanf(buf, "%31s %d %d %15s %31s %llx",
                     key, &rows[n].w, &rows[n].h, fmt, cicp, &h) == 6 &&
              rows[n].w > 0 && rows[n].h > 0,
              "bad ref line: %s", buf);
        rows[n].hash = (uint64_t)h;
        n++;
    }
    CHECK(!ferror(fp), "read error on ref %s", path);
    fclose(fp);
    *out_n = n;
    return rows;
}

static const uint8_t *lock_validate_bgra(CVPixelBufferRef pb, size_t *ow, size_t *oh, size_t *obpr)
{
    CHECK(pb != NULL && CVPixelBufferGetPixelFormatType(pb) == kCVPixelFormatType_32BGRA, "expected BGRA");
    size_t w = CVPixelBufferGetWidth(pb), h = CVPixelBufferGetHeight(pb);
    CHECK(w > 0 && h > 0 && w <= DH_WINDOW_MAX_DIM && h <= DH_WINDOW_MAX_DIM, "bad pb dims %zux%zu", w, h);
    CHECK(CVPixelBufferLockBaseAddress(pb, kCVPixelBufferLock_ReadOnly) == kCVReturnSuccess, "lock pb");
    const uint8_t *base = CVPixelBufferGetBaseAddress(pb);
    size_t bpr = CVPixelBufferGetBytesPerRow(pb);
    CHECK(base != NULL && bpr >= w * 4 && bpr % 4 == 0 && bpr <= UINT32_MAX / h, "bad pb layout bpr=%zu", bpr);
    *ow = w; *oh = h; *obpr = bpr;
    return base;
}

typedef struct {
    pthread_mutex_t mu;
    pthread_cond_t cv;
    uint32_t conn, win, presents, done_presents;
    const RefRow *refs;
    size_t n_refs, ref_hits, frames_seen, max_frames;
    bool *ref_seen;
    bool ended, seek_done, seek_ok, close_req, toggle_pause, pump_stop;
    uint64_t seek_token;
} PlayCtx;

static void *event_pump(void *arg)
{
    PlayCtx *pc = arg;
    for (;;) {
        pthread_mutex_lock(&pc->mu);
        bool stop = pc->pump_stop;
        pthread_mutex_unlock(&pc->mu);
        if (stop) break;

        dh_event ev;
        int32_t rc = dh_next_event(pc->conn, pc->win, &ev, 50000u);
        if (rc == DH_E_TIMEOUT) continue;
        if (rc != DH_OK) {
            pthread_mutex_lock(&pc->mu);
            if (!pc->pump_stop) pc->close_req = true;
            pthread_cond_broadcast(&pc->cv);
            pthread_mutex_unlock(&pc->mu);
            break;
        }
        pthread_mutex_lock(&pc->mu);
        if (ev.type == DH_EV_PRESENT_DONE) {
            if (ev.code > pc->done_presents) pc->done_presents = ev.code;
            pthread_cond_broadcast(&pc->cv);
        } else if (ev.type == DH_EV_CLOSE_REQUEST ||
                   (ev.type == DH_EV_KEY_DOWN && (ev.code == 53 || ev.code == 12))) {
            pc->close_req = true;
            pthread_cond_broadcast(&pc->cv);
        } else if (ev.type == DH_EV_KEY_DOWN && ev.code == 49) {
            pc->toggle_pause = true;
            pthread_cond_broadcast(&pc->cv);
        }
        pthread_mutex_unlock(&pc->mu);
    }
    return NULL;
}

static void on_frame(void *c, CVPixelBufferRef pb)
{
    PlayCtx *pc = c;
    pthread_mutex_lock(&pc->mu);
    bool skip = pc->close_req || (pc->max_frames > 0 && pc->frames_seen >= pc->max_frames);
    pthread_mutex_unlock(&pc->mu);
    if (skip) return;

    size_t w = 0, h = 0, bpr = 0;
    const uint8_t *base = lock_validate_bgra(pb, &w, &h, &bpr);
    if (pc->refs) {
        uint64_t hash = 0xcbf29ce484222325ULL;
        for (size_t y = 0; y < h; y++)
            hash = fnv1a(hash, base + y * bpr, w * 4);
        bool match = false;
        pthread_mutex_lock(&pc->mu);
        for (size_t i = 0; i < pc->n_refs; i++) {
            if (pc->refs[i].w == (int)w && pc->refs[i].h == (int)h && pc->refs[i].hash == hash) {
                match = true;
                if (!pc->ref_seen[i]) { pc->ref_seen[i] = true; pc->ref_hits++; }
                break;
            }
        }
        pthread_mutex_unlock(&pc->mu);
        if (!match) {
            CVPixelBufferUnlockBaseAddress(pb, kCVPixelBufferLock_ReadOnly);
            DIE("frame hash mismatch %016llx (%zux%zu)", (unsigned long long)hash, w, h);
        }
    }

    dh_present_desc pd = { (uint32_t)w, (uint32_t)h, (uint32_t)(bpr / 4), 100, DH_PRESENT_NOTIFY };
    int32_t pr = dh_present(pc->conn, pc->win, &pd, base, (uint32_t)(bpr * h), NULL, 0);
    CVPixelBufferUnlockBaseAddress(pb, kCVPixelBufferLock_ReadOnly);
    CHECK(pr == DH_OK, "dh_present failed (%d)", (int)pr);

    struct timespec dl;
    clock_gettime(CLOCK_REALTIME, &dl);
    dl.tv_sec += 5;
    pthread_mutex_lock(&pc->mu);
    uint32_t target = ++pc->presents;
    while (pc->done_presents < target && !pc->close_req) {
        if (pthread_cond_timedwait(&pc->cv, &pc->mu, &dl) != 0) break;
    }
    bool ok = (pc->done_presents >= target || pc->close_req);
    uint32_t got = pc->done_presents;
    if (pc->done_presents >= target) pc->frames_seen++;
    pthread_cond_broadcast(&pc->cv);
    pthread_mutex_unlock(&pc->mu);
    CHECK(ok, "wait DH_EV_PRESENT_DONE timed out (got=%u want=%u)", got, target);
}

static void on_ended(void *c)
{
    PlayCtx *pc = c;
    pthread_mutex_lock(&pc->mu);
    pc->ended = true;
    pthread_cond_broadcast(&pc->cv);
    pthread_mutex_unlock(&pc->mu);
}

static void on_seek_done(void *c, uint64_t tok, bool ok)
{
    PlayCtx *pc = c;
    pthread_mutex_lock(&pc->mu);
    if (tok == pc->seek_token) {
        pc->seek_done = true;
        pc->seek_ok = ok;
        pthread_cond_broadcast(&pc->cv);
    }
    pthread_mutex_unlock(&pc->mu);
}

static bool parse_double(const char *s, double *out)
{
    if (!s || !s[0] || isspace((unsigned char)s[0])) return false;
    char *end = NULL;
    errno = 0;
    double v = strtod(s, &end);
    if (errno != 0 || end == s || *end != '\0' || !isfinite(v)) return false;
    *out = v;
    return true;
}

static bool parse_size(const char *s, size_t *out)
{
    if (!s || !s[0] || isspace((unsigned char)s[0]) || s[0] == '-') return false;
    char *end = NULL;
    errno = 0;
    unsigned long long v = strtoull(s, &end, 10);
    if (errno != 0 || end == s || *end != '\0' || v > SIZE_MAX) return false;
    *out = (size_t)v;
    return true;
}

int main(int argc, char **argv)
{
    @autoreleasepool {
        bool show_win = false, has_seek = false;
        double rate = 1.0, seek_sec = 0.0;
        size_t max_frames = 0, min_presents = 1;
        const char *ref_path = NULL, *title = "Darling Video Player", *clip = NULL;

        for (int i = 1; i < argc; i++) {
            if (!strcmp(argv[i], "--onscreen")) show_win = true;
            else if (!strcmp(argv[i], "--offscreen")) show_win = false;
            else if (!strcmp(argv[i], "--rate") && i + 1 < argc)
                CHECK(parse_double(argv[++i], &rate) && isfinite((float)rate) && (float)rate > 0.0f, "bad --rate");
            else if (!strcmp(argv[i], "--max-frames") && i + 1 < argc)
                CHECK(parse_size(argv[++i], &max_frames), "bad --max-frames");
            else if (!strcmp(argv[i], "--min-presents") && i + 1 < argc)
                CHECK(parse_size(argv[++i], &min_presents), "bad --min-presents");
            else if (!strcmp(argv[i], "--seek-sec") && i + 1 < argc) {
                CHECK(parse_double(argv[++i], &seek_sec) && seek_sec >= 0.0, "bad --seek-sec");
                has_seek = true;
            } else if (!strcmp(argv[i], "--verify-ref") && i + 1 < argc) ref_path = argv[++i];
            else if (!strcmp(argv[i], "--title") && i + 1 < argc) {
                title = argv[++i];
                CHECK(strlen(title) <= 512, "--title exceeds 512 bytes");
            } else if (argv[i][0] == '-') DIE("unknown or incomplete option: %s", argv[i]);
            else if (!clip) clip = argv[i];
            else DIE("unexpected extra argument: %s", argv[i]);
        }
        CHECK(clip != NULL, "usage: darling_vplay [options] <clip.mp4|clip.mov>");
        CHECK(dh_host_resolve() == DH_OK, "dh_host_resolve failed");

        RefRow *refs = NULL;
        bool *ref_seen = NULL;
        size_t n_refs = 0;
        if (ref_path) {
            refs = load_refs(ref_path, &n_refs);
            CHECK(n_refs > 0, "empty ref file %s", ref_path);
            ref_seen = calloc(n_refs, sizeof(bool));
            CHECK(ref_seen != NULL, "calloc ref_seen");
        }

        AVPEMedia *m = AVPEMediaOpen(clip);
        CHECK(m != NULL, "AVPEMediaOpen failed for %s", clip);
        int64_t dur_us = AVPEMediaDurationUs(m);
        int vid_w = 0, vid_h = 0, aud_sr = 0, aud_ch = 0;
        float vid_fps = 0.0f;
        for (int i = 0; i < AVPEMediaTrackCount(m); i++) {
            const AVPETrackInfo *ti = AVPEMediaTrack(m, i);
            if (!ti) continue;
            if (ti->type == AVPETrackVideo && !vid_w && ti->width > 0 && ti->height > 0) {
                vid_w = ti->width; vid_h = ti->height; vid_fps = ti->frameRate;
            } else if (ti->type == AVPETrackAudio && !aud_sr) {
                aud_sr = ti->sampleRate; aud_ch = ti->channels;
            }
        }
        CHECK(vid_w > 0 && vid_h > 0 && (uint32_t)vid_w <= DH_WINDOW_MAX_DIM && (uint32_t)vid_h <= DH_WINDOW_MAX_DIM,
              "bad video dims %dx%d in %s", vid_w, vid_h, clip);

        uint32_t conn = 0, win = 0, ver = 0, mode = 0;
        CHECK(dh_connect(DH_API_VERSION, show_win ? 0 : DH_OFFSCREEN, &conn, &ver, &mode) == DH_OK, "dh_connect");
        dh_window_desc wd = {
            0, 0, (uint32_t)vid_w, (uint32_t)vid_h, (uint32_t)vid_w, (uint32_t)vid_h,
            DH_STYLE_TITLED | DH_STYLE_CLOSABLE, 100, DH_PIX_BGRA_LE, DH_ALPHA_PREMUL
        };
        CHECK(dh_window_create(conn, &wd, &win) == DH_OK, "dh_window_create %dx%d", vid_w, vid_h);
        if (show_win) {
            CHECK(dh_window_set(conn, win, DH_WSET_TITLE, NULL, title, (uint32_t)strlen(title)) == DH_OK, "title");
            CHECK(dh_window_set(conn, win, DH_WSET_SHOW, NULL, NULL, 0) == DH_OK, "show");
        }

        PlayCtx pc = {
            .mu = PTHREAD_MUTEX_INITIALIZER, .cv = PTHREAD_COND_INITIALIZER,
            .conn = conn, .win = win, .refs = refs, .n_refs = n_refs, .ref_seen = ref_seen,
            .max_frames = max_frames, .seek_token = 1001
        };
        pthread_t pump_thread;
        CHECK(pthread_create(&pump_thread, NULL, event_pump, &pc) == 0, "create event_pump");

        AVPECallbacks cbs = { .context = &pc, .frame = on_frame, .ended = on_ended, .seekDone = on_seek_done };
        AVPEEngine *eng = AVPEEngineCreate(m, cbs);
        CHECK(eng != NULL, "AVPEEngineCreate failed");

        struct timespec dl;
        clock_gettime(CLOCK_REALTIME, &dl);
        dl.tv_sec += 15;
        pthread_mutex_lock(&pc.mu);
        while (pc.frames_seen < 1 && !pc.close_req && pthread_cond_timedwait(&pc.cv, &pc.mu, &dl) == 0) {}
        bool preroll_ok = (pc.frames_seen >= 1 || pc.close_req);
        pthread_mutex_unlock(&pc.mu);
        CHECK(preroll_ok, "preroll frame timed out");

        bool paused = false;
        AVPEEngineSetRate(eng, (float)rate);
        double play_sec = (dur_us > 0 ? (double)dur_us / 1e6 : 0.0) / (double)(float)rate;
        if (!isfinite(play_sec) || play_sec > 3600.0) play_sec = 3600.0;
        clock_gettime(CLOCK_REALTIME, &dl);
        dl.tv_sec += (long)ceil(play_sec) + 20;
        pthread_mutex_lock(&pc.mu);
        while (!pc.ended && !pc.close_req && (max_frames == 0 || pc.frames_seen < max_frames)) {
            if (pc.toggle_pause) {
                pc.toggle_pause = false;
                paused = !paused;
                pthread_mutex_unlock(&pc.mu);
                AVPEEngineSetRate(eng, paused ? 0.0f : (float)rate);
                pthread_mutex_lock(&pc.mu);
                continue;
            }
            struct timespec step = dl;
            if (paused) {
                clock_gettime(CLOCK_REALTIME, &step);
                step.tv_nsec += 100000000L;
                if (step.tv_nsec >= 1000000000L) { step.tv_sec++; step.tv_nsec -= 1000000000L; }
                int wr = pthread_cond_timedwait(&pc.cv, &pc.mu, &step);
                if (wr == ETIMEDOUT) dl.tv_sec += 1;
                continue;
            }
            if (pthread_cond_timedwait(&pc.cv, &pc.mu, &dl) != 0) break;
        }
        bool closed = pc.close_req;
        bool play_ok = (closed || pc.ended || (max_frames > 0 && pc.frames_seen >= max_frames));
        size_t frames_now = pc.frames_seen;
        uint32_t pres_now = pc.presents;
        pthread_mutex_unlock(&pc.mu);
        CHECK(play_ok, "playback timed out (ended=%d frames=%zu presents=%u)", !closed, frames_now, pres_now);

        bool seek_ok = false;
        if (has_seek && !closed) {
            int64_t target_us = 0;
            if (dur_us > 0 && seek_sec > (double)dur_us / 1e6) target_us = dur_us / 2;
            else if (seek_sec >= (double)INT64_MAX / 1e6) target_us = dur_us > 0 ? dur_us / 2 : 0;
            else target_us = (int64_t)(seek_sec * 1e6);
            pthread_mutex_lock(&pc.mu);
            size_t before = pc.frames_seen;
            pc.max_frames = 0;
            pc.seek_done = false;
            pc.seek_ok = false;
            pthread_mutex_unlock(&pc.mu);
            AVPEEngineSeek(eng, target_us, pc.seek_token);
            clock_gettime(CLOCK_REALTIME, &dl);
            dl.tv_sec += 15;
            pthread_mutex_lock(&pc.mu);
            while (!pc.seek_done && !pc.close_req && pthread_cond_timedwait(&pc.cv, &pc.mu, &dl) == 0) {}
            closed = pc.close_req;
            seek_ok = (!closed && pc.seek_done && pc.seek_ok && pc.frames_seen > before);
            bool sdone = pc.seek_done, sok = pc.seek_ok;
            size_t sf = pc.frames_seen;
            pthread_mutex_unlock(&pc.mu);
            CHECK(closed || seek_ok, "seek failed (done=%d ok=%d frames=%zu before=%zu)", sdone, sok, sf, before);
        }

        bool has_audio = AVPEEngineHasAudio(eng);
        AVPEEngineDestroy(eng);
        pthread_mutex_lock(&pc.mu);
        pc.pump_stop = true;
        uint32_t total_presents = pc.presents;
        size_t total_frames = pc.frames_seen, ref_hits = pc.ref_hits;
        closed = pc.close_req;
        pthread_cond_broadcast(&pc.cv);
        pthread_mutex_unlock(&pc.mu);
        pthread_join(pump_thread, NULL);
        pthread_cond_destroy(&pc.cv);
        pthread_mutex_destroy(&pc.mu);
        dh_window_destroy(conn, win);
        dh_disconnect(conn);
        free(ref_seen);
        free(refs);

        CHECK(closed || total_presents >= min_presents, "presents %u < min %zu", total_presents, min_presents);
        printf("darling_vplay: %s %dx%d %.2ffps dur=%.2fs audio=%d(%dHz/%dch) frames=%zu presents=%u",
               clip, vid_w, vid_h, vid_fps, (double)dur_us / 1e6,
               has_audio ? 1 : 0, aud_sr, aud_ch, total_frames, total_presents);
        if (n_refs > 0) printf(" ref_unique=%zu/%zu", ref_hits, n_refs);
        if (has_seek) printf(" seek=%s", seek_ok ? "OK" : "CLOSED");
        printf("\n");
    }
    return 0;
}
