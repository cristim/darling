/*
 This file is part of Darling.

 Copyright (C) 2026 Lubos Dolezel

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// The perspective warps of vImage: every destination pixel is read from the source through the inverse of the matrix.
//
// QUIRK: macOS behaviour that the public vImage documentation does not give, described in the comments below. Evidence:
// black-box observation (tier 2) of Apple's vImage, loaded from the macOS shared cache in a Darling guest, arm64
// only (guest probe G-XM77). Tests of this file: tests/src/vimage_perspective.c.
//
// kvImageInterpolationNearest gives macOS's values on every image compared. kvImageInterpolationLinear can differ by
// one unit of an integer or half pixel, and by up to 8 of 65535 on rows of 1000 pixels: macOS places the pixels with
// slightly different rounding.

#include <Accelerate/vImage.h>
#include <math.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>

#include "vImageInternal.h"

// A fused multiply-add would change the positions.
#pragma STDC FP_CONTRACT OFF

typedef enum { SAMPLE_8, SAMPLE_16U, SAMPLE_16F } Sample;

// The matrix as rows: x' = r[0] . (x, y, 1), y' = r[1] . (x, y, 1), w = r[2] . (x, y, 1).
typedef struct {
    double r[3][3];
} Matrix;

static Matrix adjugate(const Matrix *m) {
    Matrix result;
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j) {
            const double *p = m->r[(j + 1) % 3], *q = m->r[(j + 2) % 3];
            result.r[i][j] = p[(i + 1) % 3] * q[(i + 2) % 3] - p[(i + 2) % 3] * q[(i + 1) % 3];
        }
    return result;
}

static double determinant(const Matrix *m, const Matrix *adjugate) {
    return m->r[0][0] * adjugate->r[0][0] + m->r[0][1] * adjugate->r[1][0] + m->r[0][2] * adjugate->r[2][0];
}

// The map of the unit square (0, 0), (1, 0), (1, 1), (0, 1) to four points, up to a factor
// (P. Heckbert, Fundamentals of Texture Mapping and Image Warping, 1989, section 2.2.3).
static Matrix from_square(const float p[4][2]) {
    const double x0 = p[0][0], y0 = p[0][1], x1 = p[1][0], y1 = p[1][1], x3 = p[3][0], y3 = p[3][1];
    const double dx1 = x1 - p[2][0], dy1 = y1 - p[2][1], dx2 = x3 - p[2][0], dy2 = y3 - p[2][1];
    const double sx = x0 - x1 + p[2][0] - x3, sy = y0 - y1 + p[2][1] - y3;
    const double w = dx1 * dy2 - dx2 * dy1, g = sx * dy2 - dx2 * sy, h = dx1 * sy - sx * dy1;
    return (Matrix){ { { (x1 - x0) * w + g * x1, (x3 - x0) * w + h * x3, x0 * w },
                       { (y1 - y0) * w + g * y1, (y3 - y0) * w + h * y3, y0 * w },
                       { g, h, w } } };
}

// QUIRK: see the top of the file. The matrix is scaled to v = 1. Source points without a map from the square are an
// invalid parameter and leave *transform alone; destination points with three on a line give the same error, but the
// matrix, which has no inverse, is written. The flags are ignored.
vImage_Error vImageGetPerspectiveWarp(const float srcPoints[4][2], const float destPoints[4][2],
                                      vImage_PerpsectiveTransform *transform, vImage_Flags flags) {
    (void)flags;
    if (!srcPoints || !destPoints || !transform)
        return kvImageNullPointerArgument;
    const Matrix source = from_square(srcPoints), dest = from_square(destPoints), back = adjugate(&source);
    if (determinant(&source, &back) == 0)
        return kvImageInvalidParameter;
    Matrix m;
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j)
            m.r[i][j] = dest.r[i][0] * back.r[0][j] + dest.r[i][1] * back.r[1][j] + dest.r[i][2] * back.r[2][j];
    const double v = m.r[2][2];
    if (v == 0) // the source's origin goes to infinity: not observed, our choice
        return kvImageInvalidParameter;
    transform->a = (float)(m.r[0][0] / v), transform->b = (float)(m.r[1][0] / v);
    transform->c = (float)(m.r[0][1] / v), transform->d = (float)(m.r[1][1] / v);
    transform->tx = (float)(m.r[0][2] / v), transform->ty = (float)(m.r[1][2] / v);
    transform->vx = (float)(m.r[2][0] / v), transform->vy = (float)(m.r[2][1] / v);
    transform->v = 1;
    const Matrix inverse = adjugate(&m);
    return determinant(&m, &inverse) == 0 ? kvImageInvalidParameter : kvImageNoError;
}

static void load(const uint8_t *pixel, Sample sample, size_t channels, float value[4]) {
    for (size_t c = 0; c < channels; ++c) {
        if (sample == SAMPLE_8) {
            value[c] = pixel[c];
            continue;
        }
        uint16_t bits;
        memcpy(&bits, pixel + 2 * c, sizeof(bits));
        value[c] = sample == SAMPLE_16F ? half_to_float(bits) : bits;
    }
}

static void store(uint8_t *pixel, Sample sample, size_t channels, const float value[4]) {
    for (size_t c = 0; c < channels; ++c) {
        if (sample == SAMPLE_8) {
            pixel[c] = (uint8_t)(value[c] + 0.5f);
            continue;
        }
        const uint16_t bits = sample == SAMPLE_16F ? float_to_half(value[c]) : (uint16_t)(value[c] + 0.5f);
        memcpy(pixel + 2 * c, &bits, sizeof(bits));
    }
}

// The source, as an image without borders: outside lies the background, or the nearest edge pixel if that is NULL.
typedef struct {
    const vImage_Buffer *image;
    const void *background;
    size_t bytes; // of one pixel
} Source;

static const uint8_t *pixel_at(const Source *s, int64_t x, int64_t y) { // y counts from the bottom row
    const int64_t right = (int64_t)s->image->width - 1, top = (int64_t)s->image->height - 1;
    if (s->background && (x < 0 || x > right || y < 0 || y > top))
        return s->background;
    x = x < 0 ? 0 : x > right ? right : x;
    y = y < 0 ? 0 : y > top ? top : y;
    return (const uint8_t *)s->image->data + (size_t)(top - y) * s->image->rowBytes + (size_t)x * s->bytes;
}

// Far outside, all positions are alike. A NaN (a point on the horizon, or a NaN in the matrix) goes there too.
static double limit(float position, size_t size) {
    return !(position > -2) ? -2 : position < (double)size + 1 ? position : (double)size + 1;
}

// QUIRK: see the top of the file. Pixels are points at whole coordinates, and y counts from the bottom row of either
// image. The inverse is found in double and used in float. Nearest rounds ties to even. Pixels behind the horizon
// (w < 0) are not treated apart.
static void warp_pixels(const Source *source, const vImage_Buffer *dest, const Matrix *inverse, bool linear,
                        Sample sample, size_t channels) {
    float m[3][3];
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j)
            m[i][j] = (float)inverse->r[i][j];
    for (size_t row = 0; row < dest->height; ++row) {
        uint8_t *out = (uint8_t *)dest->data + row * dest->rowBytes;
        const float y = (float)(dest->height - 1 - row);
        for (size_t column = 0; column < dest->width; ++column, out += source->bytes) {
            const float x = (float)column, w = m[2][0] * x + m[2][1] * y + m[2][2];
            const double sx = limit((m[0][0] * x + m[0][1] * y + m[0][2]) / w, source->image->width);
            const double sy = limit((m[1][0] * x + m[1][1] * y + m[1][2]) / w, source->image->height);
            if (!linear) {
                memcpy(out, pixel_at(source, (int64_t)rint(sx), (int64_t)rint(sy)), source->bytes);
                continue;
            }
            const int64_t left = (int64_t)floor(sx), low = (int64_t)floor(sy);
            const float fx = (float)(sx - left), fy = (float)(sy - low);
            float p[4][4], value[4];
            for (int i = 0; i < 4; ++i)
                load(pixel_at(source, left + (i & 1), low + (i >> 1)), sample, channels, p[i]);
            for (size_t c = 0; c < channels; ++c) {
                const float below = p[0][c] + (p[1][c] - p[0][c]) * fx, above = p[2][c] + (p[3][c] - p[2][c]) * fx;
                value[c] = below + (above - below) * fy;
            }
            store(out, sample, channels, value);
        }
    }
}

// QUIRK: see the top of the file. The checks come in this order, and the size query answers 0, as no temporary memory
// is used. The Planar8 and Planar16U functions want exactly one of kvImageBackgroundColorFill and kvImageEdgeExtend;
// for the others the background is the default. rowBytes is not checked. A NaN in the matrix is no error.
static vImage_Error warp(const vImage_Buffer *src, const vImage_Buffer *dest, const vImage_PerpsectiveTransform *t,
                         vImage_WarpInterpolation interpolation, const void *background, vImage_Flags flags,
                         Sample sample, size_t channels) {
    const vImage_Flags known = kvImageBackgroundColorFill | kvImageEdgeExtend | kvImageDoNotTile |
        kvImageGetTempBufferSize | kvImagePrintDiagnosticsToConsole;
    if (!src || !dest || !t || !src->data || !dest->data)
        return kvImageNullPointerArgument;
    if (!dest->width || !dest->height)
        return kvImageNoError;
    if (flags & ~known)
        return kvImageUnknownFlagsBit;
    if (flags & kvImageGetTempBufferSize)
        return 0;
    if (interpolation != kvImageInterpolationNearest && interpolation != kvImageInterpolationLinear)
        return kvImageInvalidParameter;
    const bool edge = flags & kvImageEdgeExtend, fill = flags & kvImageBackgroundColorFill;
    if (channels == 1 && sample != SAMPLE_16F && edge == fill)
        return kvImageInvalidParameter;
    const Matrix m = { { { t->a, t->c, t->tx }, { t->b, t->d, t->ty }, { t->vx, t->vy, t->v } } };
    for (int i = 0; i < 9; ++i)
        if (isinf(m.r[i / 3][i % 3]))
            return kvImageInvalidParameter;
    Matrix inverse = adjugate(&m);
    const double d = determinant(&m, &inverse);
    if (d == 0)
        return kvImageInvalidParameter;
    for (int i = 0; i < 9; ++i)
        inverse.r[i / 3][i % 3] *= 1 / d;
    if (edge && (!src->width || !src->height))
        return kvImageBufferSizeMismatch;
    if (!edge && !background) // Apple crashes
        return kvImageNullPointerArgument;
    const Source source = { src, edge ? NULL : background, channels * (sample == SAMPLE_8 ? 1 : 2) };
    warp_pixels(&source, dest, &inverse, interpolation == kvImageInterpolationLinear, sample, channels);
    return kvImageNoError;
}

#define WARP(name, Back, pixel, sample, channels) \
    vImage_Error vImagePerspectiveWarp_##name(const vImage_Buffer *src, const vImage_Buffer *dest, void *tempBuffer, \
            const vImage_PerpsectiveTransform *transform, vImage_WarpInterpolation interpolation, Back back, \
            vImage_Flags flags) { \
        (void)tempBuffer; \
        return warp(src, dest, transform, interpolation, pixel, flags, sample, channels); \
    }

WARP(Planar8, Pixel_8, &back, SAMPLE_8, 1)
WARP(Planar16U, Pixel_16U, &back, SAMPLE_16U, 1)
WARP(Planar16F, Pixel_16F, &back, SAMPLE_16F, 1)
WARP(ARGB8888, Pixel_8888, back, SAMPLE_8, 4)
WARP(ARGB16U, Pixel_ARGB_16U, back, SAMPLE_16U, 4)
WARP(ARGB16F, Pixel_ARGB_16F, back, SAMPLE_16F, 4)
