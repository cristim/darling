// The names of NWActivity that Weather imports, looked up in Network.framework.
#include <dlfcn.h>
#include <stdio.h>
static const char *names[] = {
    "$s7Network10NWActivityC14parentActivityACSgvg",
    "$s7Network10NWActivityC14parentActivityACSgvs",
    "$s7Network10NWActivityC16CompletionReasonO7failureyA2EmFWC",
    "$s7Network10NWActivityC16CompletionReasonO7successyA2EmFWC",
    "$s7Network10NWActivityC16CompletionReasonO9cancelledyA2EmFWC",
    "$s7Network10NWActivityC16CompletionReasonOMa",
    "$s7Network10NWActivityC16CompletionReasonOMn",
    "$s7Network10NWActivityC5labelSivg",
    "$s7Network10NWActivityC5token10Foundation4UUIDVvg",
    "$s7Network10NWActivityC6domainSivg",
    "$s7Network10NWActivityC8activateyyF",
    "$s7Network10NWActivityC8complete6reasonyAC16CompletionReasonO_tF",
    "$s7Network10NWActivityCMa",
    "$s7Network10NWActivityCMn",
};
int main(void)
{
    void *library = dlopen("/System/Library/Frameworks/Network.framework/Network", RTLD_NOW);
    int missing = 0;
    if (library == NULL) {
        printf("no library: %s\n", dlerror());
        return 1;
    }
    for (unsigned i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
        if (dlsym(library, names[i]) == NULL) {
            printf("missing %s\n", names[i]);
            missing++;
        }
    }
    printf("%d of 14 missing\n%s\n", missing, missing ? "FAIL" : "PASS");
    return missing != 0;
}
