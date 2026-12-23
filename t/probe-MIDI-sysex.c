// cc probe-MIDI-sysex.c -framework CoreMIDI -framework CoreFoundation -o probe-MIDI-sysex   (macOS 14 or later)
// SysEx7 words: 0x3 g s n d1 d2, then d3..d6. Status s: 0 complete, 1 start, 2 continue, 3 end.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMIDI/CoreMIDI.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static const struct {
    const char *name;
    UInt32 words[6];
    ByteCount count;
    UInt8 group;
} cases[] = {
    { "baseline: one complete message, 3 bytes, group 0", { 0x30030102, 0x03000000 }, 2, 0 },
    { "same packet, asking group 1", { 0x30030102, 0x03000000 }, 2, 1 },
    { "message on group 5, asking group 5", { 0x35030102, 0x03000000 }, 2, 5 },
    { "complete, 6 bytes", { 0x30060102, 0x03040506 }, 2, 0 },
    { "complete, 0 bytes", { 0x30000000, 0 }, 2, 0 },
    { "start (6) and end (2)", { 0x30160102, 0x03040506, 0x30320708, 0 }, 4, 0 },
    { "start, continue, end", { 0x30160102, 0x03040506, 0x30260708, 0x090a0b0c, 0x30310d00, 0 }, 6, 0 },
    { "start only", { 0x30160102, 0x03040506 }, 2, 0 },
    { "continue only", { 0x30260708, 0x090a0b0c }, 2, 0 },
    { "end only", { 0x30320708, 0 }, 2, 0 },
    { "two complete messages, group 0", { 0x30020102, 0, 0x30020304, 0 }, 4, 0 },
    { "group 1 message then group 0 message, asking 0", { 0x31020102, 0, 0x30020304, 0 }, 4, 0 },
    { "no SysEx: a note on", { 0x20903c40 }, 1, 0 },
    { "note on, then the baseline message", { 0x20903c40, 0x30030102, 0x03000000 }, 3, 0 },
    { "status nibble 4", { 0x30430102, 0x03000000 }, 2, 0 },
    { "byte count 7", { 0x30070102, 0x03040506 }, 2, 0 },
    { "start without its second word", { 0x30160102 }, 1, 0 },
    { "baseline packet, group 16", { 0x30030102, 0x03000000 }, 2, 16 },
};

static void run_case(int i)
{
    static MIDIEventList list;
    printf("  calling MIDIEventListInit and MIDIEventListAdd\n");
    MIDIEventPacket *packet = MIDIEventListInit(&list, kMIDIProtocol_1_0);
    packet = MIDIEventListAdd(&list, sizeof(list), packet, 1, cases[i].count, cases[i].words);
    if (packet == NULL) {
        printf("  MIDIEventListAdd returned NULL\n");
        return;
    }
    printf("  packet holds %u words:", (unsigned)packet->wordCount);
    for (UInt32 w = 0; w < packet->wordCount; w++)
        printf(" %08x", (unsigned)packet->words[w]);
    printf("\n  calling MIDIEventPacketSysexBytesForGroup(group %u), outData preset to 0x1\n", cases[i].group);
    CFDataRef data = (CFDataRef)(uintptr_t)1;
    OSStatus status = MIDIEventPacketSysexBytesForGroup(packet, cases[i].group, &data);
    printf("  -> status %d\n", (int)status);
    if (data == (CFDataRef)(uintptr_t)1)
        printf("  outData not written\n");
    else if (data == NULL)
        printf("  outData NULL\n");
    else {
        CFIndex length = CFDataGetLength(data);
        printf("  outData %ld bytes:", (long)length);
        for (CFIndex b = 0; b < length; b++)
            printf(" %02x", CFDataGetBytePtr(data)[b]);
        printf("\n");
    }
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(30);
    if (argc > 1) {
        run_case(atoi(argv[1]));
        return 0;
    }
    for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
        printf("case %s\n", cases[i].name);
        char number[8];
        snprintf(number, sizeof(number), "%zu", i);
        char *args[] = { argv[0], number, NULL };
        pid_t child;
        int status = 0;
        if (posix_spawn(&child, argv[0], NULL, NULL, args, environ) != 0 || waitpid(child, &status, 0) != child)
            printf("  not run\n");
        else if (WIFSIGNALED(status))
            printf("  killed by signal %d\n", WTERMSIG(status));
    }
    return 0;
}
