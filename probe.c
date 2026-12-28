// Kind, superclass and layout (public Swift ABI, what MemoryLayout and class_getSuperclass give) of types that FaceTime and Phone import, by name.
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
static void lib(const char *name, const char *path) { printf("== %s loads: %d\n", name, dlopen(path, RTLD_NOW) != NULL); }
static void type(const char *sym) {
    struct { void **m; size_t s; } (*f)(size_t) = dlsym(RTLD_DEFAULT, sym); if (!f) { printf("%s absent\n", sym); return; }
    void **m = f(0).m; uintptr_t kind = (uintptr_t)m[0]; void **w = m[-1];
    if (kind > 0x7ff) { Class c = (Class)m, s = class_getSuperclass(c); const char *n = s ? class_getName(s) : "";
        static const char *g[] = {"NSObject", "_TtCs12_SwiftObject", "UIViewController", "UIView", "UIResponder"}; const char *hit = "other";
        for (int i = 0; i < 5; i++) if (!strcmp(n, g[i])) hit = g[i];
        printf("%s class, superclass %s, instance %zu\n", sym, hit, class_getInstanceSize(c)); }
    else printf("%s kind 0x%lx size %zu stride %zu align %zu\n", sym, (long)kind, (size_t)w[8], (size_t)w[9], (((uintptr_t)w[10]) & 0xff) + 1);
}
int main(void) {
    lib("FaceTimeMac", "/System/iOSSupport/System/Library/PrivateFrameworks/FaceTimeMac.framework/FaceTimeMac");
    type("$s11FaceTimeMac0C21ApplicationControllerCMa");
    type("$s11FaceTimeMac18LaunchByUrlMonitorCMa");
    type("$s11FaceTimeMac7MenuBarCMa");
    type("$s11FaceTimeMac7OpenURLVMa");
    fflush(stdout);
    lib("CallsAppUI", "/System/iOSSupport/System/Library/PrivateFrameworks/CallsAppUI.framework/CallsAppUI");
    type("$s10CallsAppUI0B4TypeOMa");
    type("$s10CallsAppUI21RecentsViewControllerCMa");
    type("$s10CallsAppUI29VoicemailDetailViewControllerCMa");
    fflush(stdout);
    lib("CallsAppServices", "/System/iOSSupport/System/Library/PrivateFrameworks/CallsAppServices.framework/CallsAppServices");
    type("$s16CallsAppServices11RecentsItemVMa");
    type("$s16CallsAppServices19FavoritesDataSourceCMa");
    type("$s16CallsAppServices21RecentsItemDataSourceCMa");
    type("$s16CallsAppServices30RecentsDataSourceConfigurationV18CoalescingStrategyOMa");
    type("$s16CallsAppServices30RecentsDataSourceConfigurationVMa");
    fflush(stdout);
    lib("CommunicationTrust", "/System/Library/PrivateFrameworks/CommunicationTrust.framework/CommunicationTrust");
    type("$s18CommunicationTrust9BlockListCMa");
    fflush(stdout);
    lib("FaceTimeAuthentication", "/System/iOSSupport/System/Library/PrivateFrameworks/FaceTimeAuthentication.framework/FaceTimeAuthentication");
    type("$s22FaceTimeAuthentication26DaemonConnectionControllerCMa");
    fflush(stdout);
    lib("CommunicationsUI", "/System/iOSSupport/System/Library/PrivateFrameworks/CommunicationsUI.framework/CommunicationsUI");
    type("$s16CommunicationsUI16GlassDimmingViewC14GradientValuesVMa");
    type("$s16CommunicationsUI16GlassDimmingViewCMa");
    type("$s16CommunicationsUI19FilterMenuViewModelC6ActionOMa");
    fflush(stdout);
    lib("FaceTimeMessageStore", "/System/Library/PrivateFrameworks/FaceTimeMessageStore.framework/FaceTimeMessageStore");
    type("$s20FaceTimeMessageStore0C0CMa");
    type("$s20FaceTimeMessageStore0C12FetchOptionsVMa");
    type("$s20FaceTimeMessageStore0C3KeyOMa");
    type("$s20FaceTimeMessageStore0C6UpdateCMa");
    type("$s20FaceTimeMessageStore0C9SortOrderOMa");
    type("$s20FaceTimeMessageStore0cD12FetchRequestV15QuerySearchTypeOMa");
    type("$s20FaceTimeMessageStore0cD12FetchRequestVMa");
    type("$s20FaceTimeMessageStore0cD5QueryOMa");
    type("$s20FaceTimeMessageStore10TranscriptVMa");
    type("$s20FaceTimeMessageStore11HistoryItemOMa");
    type("$s20FaceTimeMessageStore14ParticipantKeyVMa");
    type("$s20FaceTimeMessageStore15VersionedChangeVMa");
    type("$s20FaceTimeMessageStore18GroupedHistoryItemVMa");
    type("$s20FaceTimeMessageStore18HistoryChangeEventOMa");
    type("$s20FaceTimeMessageStore24HistoryCoalescingManagerCMa");
    type("$s20FaceTimeMessageStore6PersonVMa");
    fflush(stdout);
    lib("FaceTimeNotificationCore", "/System/Library/PrivateFrameworks/FaceTimeNotificationCore.framework/FaceTimeNotificationCore");
    type("$s24FaceTimeNotificationCore15AlertIdentifierOMa");
    type("$s24FaceTimeNotificationCore18AlertConfigurationCMa");
    fflush(stdout);
    lib("FaceTimeSettingsUI", "/System/iOSSupport/System/Library/PrivateFrameworks/FaceTimeSettingsUI.framework/FaceTimeSettingsUI");
    fflush(stdout);
    lib("FaceTimeDockSupport", "/System/Library/PrivateFrameworks/FaceTimeDockSupport.framework/FaceTimeDockSupport");
    fflush(stdout);
    printf("== done\n");
    return 0;
}
