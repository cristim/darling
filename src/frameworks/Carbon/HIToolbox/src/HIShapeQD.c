/*
 * Copyright (C) 2026 Lubos Dolezel
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#if !defined(__LP64__) || defined(DARLING_CLASSIC_LP64)
#include <HIToolbox/HIShape.h>
#include <CarbonCore/MacErrors.h>
#include <QD/QD.h>

OSStatus HIShapeSetQDClip(HIShapeRef inShape, CGrafPtr inPort)
{
	if (!inShape || !inPort || CFGetTypeID(inShape) != HIShapeGetTypeID())
		return paramErr;
	RgnHandle clip = NewRgn();
	if (!clip)
		return memFullErr;

	OSStatus status = HIShapeGetAsQDRgn(inShape, clip);
	if (status == noErr)
		SetPortClipRegion(inPort, clip);
	DisposeRgn(clip);
	return status;
}
#endif
