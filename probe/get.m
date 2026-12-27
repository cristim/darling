#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
int main(int c, char **v) { const char *n[] = {"_AXSAutomationEnabled", "_AXSAccessibilityEnabled", "_AXSApplicationAccessibilityEnabled", "_AXSAutomaticSubtitlesShowWhenLanguageMismatch", "_AXSCommandAndControlEnabled"}; unsigned char (*g)(void) = dlsym(dlopen("/usr/lib/libAccessibility.dylib", 2), n[atoi(v[1])]); printf("%d\n", g ? g() : -1); }
