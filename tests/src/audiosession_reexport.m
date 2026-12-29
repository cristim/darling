// CFLAGS: -Wall -Wextra -Werror -fno-objc-arc -framework Foundation
/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */
/*
 * Verifies that /System/Library/PrivateFrameworks/AudioSession.framework/AudioSession loads
 * and re-exports AVAudioSession and AVAudioSessionInterruptionNotification from AVFAudio
 * (verified with RTLD_FIRST so plain LC_LOAD_DYLIB cannot pass) without duplicating the class.
 */
#import <Foundation/Foundation.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>

static int failures;

static void check(const char *label, int ok)
{
	if (!ok) {
		fprintf(stderr, "FAIL: %s\n", label);
		failures++;
	}
}

int main(void)
{
	@autoreleasepool {
		void *as = dlopen("/System/Library/PrivateFrameworks/AudioSession.framework/AudioSession",
			RTLD_NOW | RTLD_FIRST);
		check("dlopen AudioSession (RTLD_FIRST)", as != NULL);
		if (!as) {
			fprintf(stderr, "dlerror: %s\n", dlerror());
			return 1;
		}

		NSString *const *notifSym = (NSString *const *)dlsym(as, "AVAudioSessionInterruptionNotification");
		check("dlsym AVAudioSessionInterruptionNotification", notifSym != NULL && *notifSym != NULL);
		if (notifSym && *notifSym) {
			check("notification string value",
				[*notifSym isEqualToString:@"AVAudioSessionInterruptionNotification"]);
		}

		Class cls = NSClassFromString(@"AVAudioSession");
		check("NSClassFromString(AVAudioSession)", cls != Nil);

#ifdef __OBJC2__
		void *clsSym = dlsym(as, "OBJC_CLASS_$_AVAudioSession");
		check("dlsym OBJC_CLASS_$_AVAudioSession", clsSym != NULL);
		check("re-exported class pointer matches ObjC runtime class", clsSym == (void *)cls);
#endif

		if (cls != Nil) {
			SEL sharedSel = NSSelectorFromString(@"sharedInstance");
			check("AVAudioSession respondsToSelector:sharedInstance", [cls respondsToSelector:sharedSel]);
			id (*msgSendShared)(id, SEL) = (id (*)(id, SEL))objc_msgSend;
			id inst = msgSendShared(cls, sharedSel);
			check("[AVAudioSession sharedInstance] non-nil", inst != nil);
		}
	}

	if (failures)
		return 1;
	printf("PASS: audiosession-reexport\n");
	return 0;
}
