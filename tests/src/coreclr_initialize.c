// CFLAGS:
// Starts the .NET runtime in the directory given (default: where coreclr_fetch.sh puts it) and calls one managed
// method. Every .NET application does this before its own code runs.
#include <dirent.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef int (*initialize_fn)(const char *, const char *, int, const char **, const char **, void **, unsigned int *);
typedef int (*create_delegate_fn)(void *, unsigned int, const char *, const char *, const char *, void **);

int main(int argc, char **argv) {
    const char *dir = argc > 1 ? argv[1] : "/private/tmp/coreclr-test/shared/Microsoft.NETCore.App/10.0.16";
    char path[4096];
    setvbuf(stdout, NULL, _IONBF, 0);
    setenv("DOTNET_SYSTEM_GLOBALIZATION_INVARIANT", "1", 1);

    DIR *d = opendir(dir);
    if (d == NULL) {
        printf("FAIL no runtime in %s\n", dir);
        return 2;
    }
    size_t used = 0, size = 1 << 20;
    char *assemblies = calloc(1, size);
    for (struct dirent *e; (e = readdir(d)) != NULL;) {
        size_t n = strlen(e->d_name);
        if (n > 4 && strcmp(e->d_name + n - 4, ".dll") == 0 && used < size)
            used += snprintf(assemblies + used, size - used, "%s%s/%s", used ? ":" : "", dir, e->d_name);
    }
    closedir(d);

    snprintf(path, sizeof(path), "%s/libcoreclr.dylib", dir);
    void *lib = dlopen(path, RTLD_NOW | RTLD_LOCAL);
    if (lib == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 3;
    }
    printf("loaded\n");
    initialize_fn initialize = (initialize_fn)dlsym(lib, "coreclr_initialize");
    create_delegate_fn create_delegate = (create_delegate_fn)dlsym(lib, "coreclr_create_delegate");
    if (initialize == NULL || create_delegate == NULL) {
        printf("FAIL dlsym\n");
        return 4;
    }

    const char *keys[] = {"TRUSTED_PLATFORM_ASSEMBLIES", "NATIVE_DLL_SEARCH_DIRECTORIES"};
    const char *values[] = {assemblies, dir};
    void *host = NULL;
    unsigned int domain = 0;
    int hr = initialize(argv[0], "test", 2, keys, values, &host, &domain);
    printf("coreclr_initialize 0x%08x\n", (unsigned int)hr);
    if (hr < 0)
        return 5;

    int (*processor_count)(void) = NULL;
    hr = create_delegate(host, domain, "System.Private.CoreLib", "System.Environment", "get_ProcessorCount",
                         (void **)&processor_count);
    printf("coreclr_create_delegate 0x%08x\n", (unsigned int)hr);
    if (hr < 0)
        return 6;
    int count = processor_count();
    printf("%s Environment.ProcessorCount = %d\n", count > 0 ? "PASS" : "FAIL", count);
    return count > 0 ? 0 : 7;
}
