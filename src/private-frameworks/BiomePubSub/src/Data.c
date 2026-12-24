// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <darling-stubs.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_BPSPubSubErrorDomain") = CFSTR("BPSPubSubErrorDomain");
const double stub_n0000 __asm__("_BiomePubSubVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_BiomePubSubVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s11BiomePubSub10PublishersO12HandleEventsV5innerSo09BPSHandleF0CyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s11BiomePubSub10PublishersO12HandleEventsVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s11BiomePubSub10PublishersO12HandleEventsVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s11BiomePubSub10PublishersO12OrderedMergeV5innerSo010BPSOrderedF0CvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s11BiomePubSub10PublishersO12OrderedMergeVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s11BiomePubSub10PublishersO12OrderedMergeVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s11BiomePubSub10PublishersO13CombineLatestV5innerSo010BPSCombineF0Cy23ObjectiveCPublisherTypeQzAIQy_GvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s11BiomePubSub10PublishersO13CombineLatestVy_xq_GAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s11BiomePubSub10PublishersO13CombineLatestVy_xq_GAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s11BiomePubSub10PublishersO16RemoveDuplicatesV5innerSo09BPSRemoveF0CyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s11BiomePubSub10PublishersO16RemoveDuplicatesVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s11BiomePubSub10PublishersO16RemoveDuplicatesVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s11BiomePubSub10PublishersO3MapV5innerSo6BPSMapCyxq_GvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s11BiomePubSub10PublishersO3MapVy_xq_GAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s11BiomePubSub10PublishersO3MapVy_xq_GAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s11BiomePubSub10PublishersO3ZipV5innerSo6BPSZipCy23ObjectiveCPublisherTypeQzAIQy_GvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("_$s11BiomePubSub10PublishersO3ZipVy_xq_GAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s11BiomePubSub10PublishersO3ZipVy_xq_GAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s11BiomePubSub10PublishersO4LastV5innerSo7BPSLastCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_$s11BiomePubSub10PublishersO4LastVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("_$s11BiomePubSub10PublishersO4LastVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("_$s11BiomePubSub10PublishersO4ScanV5innerSo7BPSScanCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("_$s11BiomePubSub10PublishersO4ScanVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("_$s11BiomePubSub10PublishersO4ScanVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("_$s11BiomePubSub10PublishersO5MergeV5innerSo8BPSMergeCy23ObjectiveCPublisherTypeQzAIQy_GvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("_$s11BiomePubSub10PublishersO5MergeVy_xq_q0_GAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_$s11BiomePubSub10PublishersO5MergeVy_xq_q0_GAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("_$s11BiomePubSub10PublishersO5TimerV5innerSo8BPSTimerCvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("_$s11BiomePubSub10PublishersO5TimerVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0039[64] __asm__("_$s11BiomePubSub10PublishersO5TimerVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0040[64] __asm__("_$s11BiomePubSub10PublishersO6BufferV5innerSo9BPSBufferCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0042[64] __asm__("_$s11BiomePubSub10PublishersO6BufferVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0043[64] __asm__("_$s11BiomePubSub10PublishersO6BufferVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0044[64] __asm__("_$s11BiomePubSub10PublishersO6FilterV5innerSo9BPSFilterCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0046[64] __asm__("_$s11BiomePubSub10PublishersO6FilterVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0047[64] __asm__("_$s11BiomePubSub10PublishersO6FilterVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0048[64] __asm__("_$s11BiomePubSub10PublishersO6FutureV5innerSo9BPSFutureCvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0050[64] __asm__("_$s11BiomePubSub10PublishersO6FutureVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0051[64] __asm__("_$s11BiomePubSub10PublishersO6FutureVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0052[64] __asm__("_$s11BiomePubSub10PublishersO6ReduceV5innerSo9BPSReduceCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0054[64] __asm__("_$s11BiomePubSub10PublishersO6ReduceVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0055[64] __asm__("_$s11BiomePubSub10PublishersO6ReduceVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0056[64] __asm__("_$s11BiomePubSub10PublishersO7CollectV5innerSo10BPSCollectCvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0058[64] __asm__("_$s11BiomePubSub10PublishersO7CollectVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0059[64] __asm__("_$s11BiomePubSub10PublishersO7CollectVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0060[64] __asm__("_$s11BiomePubSub10PublishersO7FlatMapV5innerSo07BPSFlatF0Cyxq_GvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0062[64] __asm__("_$s11BiomePubSub10PublishersO7FlatMapVy_xq_GAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0063[64] __asm__("_$s11BiomePubSub10PublishersO7FlatMapVy_xq_GAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0064[64] __asm__("_$s11BiomePubSub10PublishersO7ZipManyV5innerSo06BPSZipF0CySo7NSArrayCGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0066[64] __asm__("_$s11BiomePubSub10PublishersO7ZipManyVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0067[64] __asm__("_$s11BiomePubSub10PublishersO7ZipManyVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0068[64] __asm__("_$s11BiomePubSub10PublishersO8DebounceV5innerSo11BPSDebounceCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0070[64] __asm__("_$s11BiomePubSub10PublishersO8DebounceVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0071[64] __asm__("_$s11BiomePubSub10PublishersO8DebounceVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0072[64] __asm__("_$s11BiomePubSub10PublishersO8SequenceV5innerSo11BPSSequenceCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0074[64] __asm__("_$s11BiomePubSub10PublishersO8SequenceVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0075[64] __asm__("_$s11BiomePubSub10PublishersO8SequenceVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0076[64] __asm__("_$s11BiomePubSub10PublishersO8ThrottleV5innerSo11BPSThrottleCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0078[64] __asm__("_$s11BiomePubSub10PublishersO8ThrottleVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0079[64] __asm__("_$s11BiomePubSub10PublishersO8ThrottleVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0080[64] __asm__("_$s11BiomePubSub10PublishersO9CorrelateV5innerSo12BPSCorrelateCyxq_q0_q1_GvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0082[64] __asm__("_$s11BiomePubSub10PublishersO9CorrelateVy_xq_q0_q1_GAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0083[64] __asm__("_$s11BiomePubSub10PublishersO9CorrelateVy_xq_q0_q1_GAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0084[64] __asm__("_$s11BiomePubSub10PublishersO9MergeManyV5innerSo08BPSMergeF0CySo7NSArrayCGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0086[64] __asm__("_$s11BiomePubSub10PublishersO9MergeManyVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0087[64] __asm__("_$s11BiomePubSub10PublishersO9MergeManyVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0088[64] __asm__("_$s11BiomePubSub10PublishersO9MulticastV5innerSo12BPSMulticastCvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0090[64] __asm__("_$s11BiomePubSub10PublishersO9MulticastVy_xGAA17PublisherProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0091[64] __asm__("_$s11BiomePubSub10PublishersO9MulticastVy_xGAA21PublisherBaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0093[64] __asm__("_$s11BiomePubSub10PublishersON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0095[64] __asm__("_$s11BiomePubSub11SubscribersO12DrivableSinkCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0097[64] __asm__("_$s11BiomePubSub11SubscribersO4SinkCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0099[64] __asm__("_$s11BiomePubSub11SubscribersON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0101[64] __asm__("_$s11BiomePubSub17PublisherProtocolP5inner23ObjectiveCPublisherTypeQzvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0102[64] __asm__("_$s11BiomePubSub17PublisherProtocolPAA0d4BaseE0Tb") __attribute__((aligned(16))) = {0};
unsigned char stub_z0103[64] __asm__("_$s11BiomePubSub17PublisherProtocolPyx23ObjectiveCPublisherTypeQzcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0104[64] __asm__("_$s11BiomePubSub17PublisherProtocolTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0105[64] __asm__("_$s11BiomePubSub21BookmarkablePublisherV5innerSo014BMBookmarkableE0CyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0107[64] __asm__("_$s11BiomePubSub21BookmarkablePublisherVyxGAA0E12BaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0108[64] __asm__("_$s11BiomePubSub21BookmarkablePublisherVyxGAA0E8ProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0110[64] __asm__("_$s11BiomePubSub21PublisherBaseProtocolTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0111[64] __asm__("_$s11BiomePubSub9PublisherV5innerSo12BPSPublisherCyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0113[64] __asm__("_$s11BiomePubSub9PublisherVyxGAA0D12BaseProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0114[64] __asm__("_$s11BiomePubSub9PublisherVyxGAA0D8ProtocolAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0115[64] __asm__("_$s23ObjectiveCPublisherType11BiomePubSub17PublisherProtocolPTl") __attribute__((aligned(16))) = {0};
unsigned char stub_z0116[64] __asm__("_$s6Output11BiomePubSub21PublisherBaseProtocolPTl") __attribute__((aligned(16))) = {0};
unsigned char stub_z0117[64] __asm__("_$sSa11BiomePubSubRlzClE11bmPublisherAA10PublishersO8SequenceVy_xGvpMV") __attribute__((aligned(16))) = {0};
DARLING_STUB_SWIFT_DESCRIPTOR("$s11BiomePubSub17PublisherProtocolMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s11BiomePubSub21PublisherBaseProtocolMp", 0x10043, "0")
