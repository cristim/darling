#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -o probe || exit 1
PF=/System/Library/PrivateFrameworks
r() { ./probe "$PF/$1.framework/$1" "$2" "$3"; rc=$?; [ $rc = 0 ] || echo "RC $1 $3 $rc"; }
for c in RCPEventStream RCPInlinePlayer RCPPlayerPlaybackOptions; do r Recap class $c; done
for c in VKCImageAnalysisOverlayView VKCImageAnalyzer VKCImageAnalyzerRequest; do r VisionKitCore class $c; done
for c in ICQInAppAction ICQInAppMessaging; do r iCloudQuotaUI class $c; done
for s in ICQCurrentInAppMessageChangedNotification ICQInAppMessageKey ICQUIInAppMessageReasonManageStorageDeleteAlert ICQUIMessagePlacementInAppConcise; do r iCloudQuotaUI sym $s; done
r AccountsUI sym ACUIRevealAccountInPreferencePane
r Recap class NoSuchClassControl
r Recap sym NoSuchSymbolControl
swiftc -swift-version 5 predicate.swift -o predicate && { ./predicate; echo "PREDICATE rc=$?"; }
exit 0
