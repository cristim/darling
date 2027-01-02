/* Copyright (C) 2026 Lubos Dolezel
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef _QD_Palettes_H_
#define _QD_Palettes_H_

#include <QD/QD.h>

#if !defined(__LP64__) || defined(DARLING_CLASSIC_LP64)
#ifdef __cplusplus
extern "C" {
#endif

void MacAnimatePalette(WindowRef dstWindow, CTabHandle srcCTab, short srcIndex, short dstEntry, short dstLength);
void MacResizePalette(PaletteHandle p, short size);

#ifdef __cplusplus
}
#endif
#endif
#endif
