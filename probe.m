// Superclass, conformances and string values of names that Mac Catalyst apps import from ContactsUI.
#include "probe_common.h"

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	g_probe_thread = pthread_self();
	@autoreleasepool {
		void *h = dlopen("/System/iOSSupport/System/Library/Frameworks/ContactsUI.framework/ContactsUI", RTLD_LAZY);
		printf("dlopen Catalyst ContactsUI %s\n", h ? "OK" : dlerror());
		if (!h)
			return 1;
		static const char *const classes[] = { "CNAvatarImageRendererSettings", "CNAvatarViewControllerSettings",
			"CNContactContentViewController", "CNMonogrammer", "CNUIFavoritesEntryPicker" };
		for (size_t i = 0; i < sizeof(classes) / sizeof(classes[0]); i++)
			inspect_class(classes[i]);
		probe_cfstring(h, "CNContactPickerViewControllerPickerDidHideNotification");
		probe_cfstring(h, "CNContactPickerViewControllerPickerDidShowNotification");
	}
	return 0;
}
