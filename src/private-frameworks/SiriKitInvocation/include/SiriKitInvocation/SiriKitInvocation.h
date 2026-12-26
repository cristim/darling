/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#ifndef SIRIKITINVOCATION_H
#define SIRIKITINVOCATION_H

#import <Foundation/Foundation.h>

#ifndef SIRIKITINVOCATION_EXPORT
#define SIRIKITINVOCATION_EXPORT __attribute__((visibility("default")))
#endif

/* GUESS: signatures unknown. */
SIRIKITINVOCATION_EXPORT void *SKIDefaultLog(void);

/* Data by the Rung 4 probe. GUESS: type and value. */
SIRIKITINVOCATION_EXPORT extern const void * const SKILogSubsystem;

/* GUESS: unprobed version symbols; placeholders matching this stub's version 1.0.0. */
SIRIKITINVOCATION_EXPORT extern const double SiriKitInvocationVersionNumber;
SIRIKITINVOCATION_EXPORT extern const unsigned char SiriKitInvocationVersionString[];

SIRIKITINVOCATION_EXPORT @interface SKIAnnounceDirectInvocationUtilities : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIAnnounceNotificationDirectInvocationPayload : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIDirectInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIDirectInvocationContext : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIDirectInvocationPayload : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIFitnessInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIFoundationalAnnounceInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIHomeAutomationInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIMapsInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIMediaControlsInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIMessagesGatekeeperPayload : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIMessagesInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIMusicInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKINotebookInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKINotificationsInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIPhoneInvocation : NSObject @end
SIRIKITINVOCATION_EXPORT @interface SKIVoiceShortcutsInvocation : NSObject @end

#endif
