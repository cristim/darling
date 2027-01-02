// Standalone CoreMIDI regression test (no libdispatch, no Blocks).
// Covers client/endpoint/port lifecycle, properties, unaligned multi-packet
// MIDIPacketList, async FIFO worker-thread delivery, MIDI 2.0 event list
// downgrade, and CFRunLoop notifications.
#include <CoreMIDI/CoreMIDI.h>
#include <CoreFoundation/CoreFoundation.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

static int failures;
#define CHECK(x) do { if (!(x)) { printf("FAIL line %d: %s\n", __LINE__, #x); failures++; } } while (0)

typedef struct {
    pthread_mutex_t mu;
    pthread_cond_t cv;
    int count;
    int off_thread;
    MIDITimeStamp times[16];
    UInt16 lengths[16];
    Byte first[16][4];
    void *refCon;
    void *connRefCon;
    pthread_t owner;
} Capture;

static void captureInit(Capture *c)
{
    memset(c, 0, sizeof(*c));
    pthread_mutex_init(&c->mu, NULL);
    pthread_cond_init(&c->cv, NULL);
    c->off_thread = 1;
    c->owner = pthread_self();
}

static void captureDestroy(Capture *c)
{
    pthread_cond_destroy(&c->cv);
    pthread_mutex_destroy(&c->mu);
}

static void readProc(const MIDIPacketList *list, void *refCon, void *connRefCon)
{
    Capture *c = (Capture *)refCon;
    pthread_t self = pthread_self();
    const MIDIPacket *pkt = &list->packet[0];

    pthread_mutex_lock(&c->mu);
    c->refCon = refCon;
    c->connRefCon = connRefCon;
    if (pthread_equal(self, c->owner))
        c->off_thread = 0;
    for (UInt32 i = 0; i < list->numPackets; i++) {
        MIDITimeStamp ts = 0;
        UInt16 len = 0;
        memcpy(&ts, &pkt->timeStamp, sizeof(ts));
        memcpy(&len, &pkt->length, sizeof(len));
        if (c->count < 16) {
            c->times[c->count] = ts;
            c->lengths[c->count] = len;
            memcpy(c->first[c->count], pkt->data, len < 4 ? len : 4);
        }
        c->count++;
        pkt = MIDIPacketNext(pkt);
    }
    pthread_cond_broadcast(&c->cv);
    pthread_mutex_unlock(&c->mu);
}

static int waitForCount(Capture *c, int want, int timeoutMs)
{
    struct timespec dl;
    clock_gettime(CLOCK_REALTIME, &dl);
    dl.tv_sec += timeoutMs / 1000;
    dl.tv_nsec += (long)(timeoutMs % 1000) * 1000000L;
    if (dl.tv_nsec >= 1000000000L) {
        dl.tv_sec++;
        dl.tv_nsec -= 1000000000L;
    }
    pthread_mutex_lock(&c->mu);
    while (c->count < want) {
        if (pthread_cond_timedwait(&c->cv, &c->mu, &dl) != 0)
            break;
    }
    int got = c->count;
    pthread_mutex_unlock(&c->mu);
    return got;
}

static struct {
    int added, removed, setup, property;
    MIDIObjectRef lastChild;
    MIDIObjectType lastType;
    pthread_t thread;
} notes;

static void notifyProc(const MIDINotification *msg, void *refCon)
{
    CHECK(refCon == &notes);
    notes.thread = pthread_self();
    if (msg->messageID == kMIDIMsgObjectAdded) {
        const MIDIObjectAddRemoveNotification *n = (const MIDIObjectAddRemoveNotification *)msg;
        notes.added++;
        notes.lastChild = n->child;
        notes.lastType = n->childType;
    } else if (msg->messageID == kMIDIMsgObjectRemoved) {
        const MIDIObjectAddRemoveNotification *n = (const MIDIObjectAddRemoveNotification *)msg;
        notes.removed++;
        notes.lastChild = n->child;
        notes.lastType = n->childType;
    } else if (msg->messageID == kMIDIMsgSetupChanged) {
        notes.setup++;
    } else if (msg->messageID == kMIDIMsgPropertyChanged) {
        notes.property++;
    }
}

static void spin(void)
{
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);
}

int main(void)
{
    __attribute__((aligned(8))) unsigned char buf[512];
    MIDIPacketList *list = (MIDIPacketList *)buf;
    __attribute__((aligned(8))) unsigned char ebuf[256];
    MIDIEventList *elist = (MIDIEventList *)ebuf;
    Capture dest, input;
    captureInit(&dest);
    captureInit(&input);

    MIDIClientRef client = 0;
    MIDIEndpointRef src = 0, dst = 0;
    MIDIPortRef inPort = 0, outPort = 0;
    int tag = 0x55;

    CHECK(kMIDIPropertyName && CFEqual(kMIDIPropertyName, CFSTR("name")));
    CHECK(kMIDIPropertyDisplayName && CFEqual(kMIDIPropertyDisplayName, CFSTR("displayName")));
    CHECK(kMIDIPropertyUniqueID && CFEqual(kMIDIPropertyUniqueID, CFSTR("uniqueID")));
    CHECK(kMIDIPropertyProtocolID && CFEqual(kMIDIPropertyProtocolID, CFSTR("protocol")));

    CHECK(MIDIClientCreate(CFSTR("portable"), notifyProc, &notes, &client) == noErr && client != 0);
    CHECK(MIDISourceCreate(client, CFSTR("src"), &src) == noErr && src != 0);
    CHECK(MIDIDestinationCreate(client, CFSTR("dst"), readProc, &dest, &dst) == noErr && dst != 0);
    spin();
    CHECK(notes.added == 2 && notes.setup >= 2);
    CHECK(notes.lastChild == dst && notes.lastType == kMIDIObjectType_Destination);
    CHECK(pthread_equal(notes.thread, pthread_self()));
    CHECK(MIDIGetNumberOfSources() == 1 && MIDIGetSource(0) == src);
    CHECK(MIDIGetNumberOfDestinations() == 1 && MIDIGetDestination(0) == dst);

    /* Property CRUD + unique ID lookup */
    CFStringRef sprop = NULL;
    CHECK(MIDIObjectGetStringProperty(src, kMIDIPropertyName, &sprop) == noErr && sprop && CFEqual(sprop, CFSTR("src")));
    if (sprop) CFRelease(sprop);
    CHECK(MIDIObjectSetStringProperty(src, kMIDIPropertyModel, CFSTR("synth")) == noErr);
    sprop = NULL;
    CHECK(MIDIObjectGetStringProperty(src, kMIDIPropertyModel, &sprop) == noErr && sprop && CFEqual(sprop, CFSTR("synth")));
    if (sprop) CFRelease(sprop);

    const uint8_t raw[3] = { 1, 2, 3 };
    CFDataRef data = CFDataCreate(kCFAllocatorDefault, raw, sizeof(raw));
    CFDataRef gotData = NULL;
    CHECK(MIDIObjectSetDataProperty(src, kMIDIPropertyImage, data) == noErr);
    CHECK(MIDIObjectGetDataProperty(src, kMIDIPropertyImage, &gotData) == noErr && gotData && CFEqual(gotData, data));
    CFRelease(data);
    if (gotData) CFRelease(gotData);

    CFStringRef dk = CFSTR("k"), dv = CFSTR("v");
    CFDictionaryRef dict = CFDictionaryCreate(kCFAllocatorDefault, (const void **)&dk, (const void **)&dv, 1,
        &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionaryRef gotDict = NULL;
    CHECK(MIDIObjectSetDictionaryProperty(src, kMIDIPropertyNameConfigurationDictionary, dict) == noErr);
    CHECK(MIDIObjectGetDictionaryProperty(src, kMIDIPropertyNameConfigurationDictionary, &gotDict) == noErr && gotDict && CFEqual(gotDict, dict));
    CFRelease(dict);
    if (gotDict) CFRelease(gotDict);
    CHECK(MIDIObjectRemoveProperty(src, kMIDIPropertyNameConfigurationDictionary) == noErr);
    CHECK(MIDIObjectGetDictionaryProperty(src, kMIDIPropertyNameConfigurationDictionary, &gotDict) == kMIDIUnknownProperty);

    SInt32 srcId = 0, dstId = 0;
    MIDIObjectRef found = 0;
    MIDIObjectType ftype = kMIDIObjectType_Other;
    CHECK(MIDIObjectGetIntegerProperty(src, kMIDIPropertyUniqueID, &srcId) == noErr);
    CHECK(MIDIObjectGetIntegerProperty(dst, kMIDIPropertyUniqueID, &dstId) == noErr);
    CHECK(MIDIObjectSetIntegerProperty(src, kMIDIPropertyUniqueID, dstId) == kMIDIIDNotUnique);
    CHECK(MIDIObjectFindByUniqueID(srcId, &found, &ftype) == noErr && found == src && ftype == kMIDIObjectType_Source);
    int prevProps = notes.property;
    CHECK(MIDIObjectSetIntegerProperty(src, kMIDIPropertyUniqueID, 77777) == noErr);
    spin();
    CHECK(notes.property >= prevProps + 1);
    CHECK(MIDIObjectFindByUniqueID(77777, &found, &ftype) == noErr && found == src);

    /* Unaligned multi-packet MIDIPacketList + overflow guard */
    const Byte noteA[3] = { 0x90, 60, 100 };
    const Byte noteB[3] = { 0x80, 60, 0 };
    MIDIPacket *p = MIDIPacketListInit(list);
    CHECK(MIDIPacketListAdd(list, 16, p, 10, 3, noteA) == NULL);
    p = MIDIPacketListAdd(list, sizeof(buf), p, 10, 3, noteA);
    CHECK(p != NULL);
    p = MIDIPacketListAdd(list, sizeof(buf), p, 20, 3, noteB);
    CHECK(p != NULL && list->numPackets == 2);

    /* Ports + FIFO worker-thread delivery */
    CHECK(MIDIOutputPortCreate(client, CFSTR("out"), &outPort) == noErr);
    CHECK(MIDIInputPortCreate(client, CFSTR("in"), readProc, &input, &inPort) == noErr);
    CHECK(MIDISend(outPort, dst, list) == noErr);
    memset(buf, 0, sizeof(buf));
    CHECK(waitForCount(&dest, 2, 2000) == 2);
    CHECK(dest.off_thread == 1 && dest.refCon == &dest);
    CHECK(dest.times[0] == 10 && dest.lengths[0] == 3 && !memcmp(dest.first[0], noteA, 3));
    CHECK(dest.times[1] == 20 && dest.lengths[1] == 3 && !memcmp(dest.first[1], noteB, 3));

    /* FIFO ordering across 8 sequential sends */
    for (int i = 0; i < 8; i++) {
        Byte msg[3] = { 0x90, (Byte)(60 + i), 90 };
        p = MIDIPacketListInit(list);
        CHECK(MIDIPacketListAdd(list, sizeof(buf), p, (MIDITimeStamp)(100 + i), 3, msg) != NULL);
        CHECK(MIDISend(outPort, dst, list) == noErr);
    }
    CHECK(waitForCount(&dest, 10, 2000) == 10);
    for (int i = 0; i < 8; i++) {
        CHECK(dest.times[2 + i] == (MIDITimeStamp)(100 + i));
        CHECK(dest.first[2 + i][1] == (Byte)(60 + i));
    }

    /* MIDI 2.0 event list downgrade to MIDI 1.0 MIDIReadProc */
    uint32_t ump = (0x2u << 28) | (0x90u << 16) | (64u << 8) | 127u;
    MIDIEventPacket *ep = MIDIEventListInit(elist, kMIDIProtocol_1_0);
    CHECK(MIDIEventListAdd(elist, sizeof(ebuf), ep, 300, 1, &ump) != NULL);
    CHECK(MIDISendEventList(outPort, dst, elist) == noErr);
    CHECK(waitForCount(&dest, 11, 2000) == 11);
    CHECK(dest.times[10] == 300 && dest.lengths[10] == 3);
    CHECK(dest.first[10][0] == 0x90 && dest.first[10][1] == 64 && dest.first[10][2] == 127);

    /* MIDIReceived: disconnected -> silent, connected -> delivered with connRefCon */
    p = MIDIPacketListInit(list);
    CHECK(MIDIPacketListAdd(list, sizeof(buf), p, 50, 3, noteA) != NULL);
    CHECK(MIDIReceived(src, list) == noErr);
    CHECK(waitForCount(&input, 1, 150) == 0);
    CHECK(MIDIPortConnectSource(inPort, src, &tag) == noErr);
    CHECK(MIDIReceived(src, list) == noErr);
    CHECK(waitForCount(&input, 1, 2000) == 1);
    CHECK(input.off_thread == 1 && input.connRefCon == &tag && input.times[0] == 50);
    CHECK(MIDIPortDisconnectSource(inPort, src) == noErr);
    CHECK(MIDIReceived(src, list) == noErr);
    CHECK(waitForCount(&input, 2, 150) == 1);

    /* Disposal notifications and cleanup */
    int prevRemoved = notes.removed;
    CHECK(MIDIEndpointDispose(src) == noErr);
    spin();
    CHECK(notes.removed == prevRemoved + 1 && notes.lastChild == src);
    CHECK(MIDIReceived(src, list) == kMIDIUnknownEndpoint);
    CHECK(MIDIPortDispose(inPort) == noErr);
    CHECK(MIDIPortDispose(outPort) == noErr);
    CHECK(MIDIClientDispose(client) == noErr);
    CHECK(MIDIClientDispose(client) == kMIDIInvalidClient);
    CHECK(MIDIGetNumberOfSources() == 0 && MIDIGetNumberOfDestinations() == 0);

    captureDestroy(&input);
    captureDestroy(&dest);
    if (!failures)
        puts("PASS");
    return failures != 0;
}
