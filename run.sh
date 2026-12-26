#!/bin/bash
sw_vers
clang -Wall probe.m -framework Foundation -o probe || exit 1
F=/System/Library/Frameworks/Foundation.framework/Foundation
./probe $F NSLog
./probe $F NSCocoaErrorDomain
./probe /System/Library/PrivateFrameworks/AccountsUI.framework/AccountsUI ACUIRevealAccountInPreferencePane
./probe /System/Library/PrivateFrameworks/iCloudQuotaUI.framework/iCloudQuotaUI ICQInAppMessageKey
