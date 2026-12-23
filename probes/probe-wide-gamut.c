// Guest probe (Apple CoreGraphics from the shared cache): prints CGColorSpaceIsWideGamutRGB for the cases that
// Apple's documentation does not settle. Each call runs in a child so that a crash is printed and the rest run.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

static void ask(const char *what, CGColorSpaceRef space)
{
    fflush(stdout);
    pid_t pid = fork();
    if (pid == 0) {
        printf("%s: %d\n", what, CGColorSpaceIsWideGamutRGB(space));
        fflush(stdout);
        _exit(0);
    }
    int status = 0;
    waitpid(pid, &status, 0);
    if (!WIFEXITED(status))
        printf("%s: signal %d\n", what, WTERMSIG(status));
}

#define NAMED(n) do { CGColorSpaceRef s = CGColorSpaceCreateWithName(n); \
    if (s != NULL) ask(#n, s); else printf(#n ": not created\n"); } while (0)

int main(void)
{
    ask("NULL", NULL);
    ask("DeviceRGB", CGColorSpaceCreateDeviceRGB());
    CGColorSpaceRef p3 = CGColorSpaceCreateWithName(kCGColorSpaceDisplayP3);
    const unsigned char palette[3] = {255, 0, 0};
    ask("Indexed(DisplayP3)", CGColorSpaceCreateIndexed(p3, 0, palette));
    ask("Pattern(DisplayP3)", CGColorSpaceCreatePattern(p3));
    const CGFloat white[3] = {0.950456, 1.0, 1.089058};
    const CGFloat mix[9] = {0.467708, 0.226152, 0.006301, 0.289429, 0.69652, 0.064609, 0.193319, 0.077328, 1.018147};
    ask("CalibratedRGB(identity)", CGColorSpaceCreateCalibratedRGB(white, NULL, NULL, NULL));
    ask("CalibratedRGB(84% adapted, 88% unadapted)", CGColorSpaceCreateCalibratedRGB(white, NULL, NULL, mix));
    NAMED(kCGColorSpaceGenericRGB);
    NAMED(kCGColorSpaceExtendedSRGB);
    NAMED(kCGColorSpaceExtendedLinearSRGB);
    NAMED(kCGColorSpaceDCIP3);
    NAMED(kCGColorSpaceROMMRGB);
    NAMED(kCGColorSpaceITUR_2100_PQ);
    NAMED(kCGColorSpaceDisplayP3_HLG);
    NAMED(kCGColorSpaceITUR_2020_sRGBGamma);
    return 0;
}
