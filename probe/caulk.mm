// caulk::platform::process_name(int), called by name with a guessed result type; run as its own process.
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string>
#include <unistd.h>
int main(int c, char **v) {
	void *l = dlopen("/System/Library/PrivateFrameworks/caulk.framework/Versions/A/caulk", RTLD_NOW);
	auto f = (std::string (*)(int))dlsym(l, "_ZN5caulk8platform12process_nameEi"); if (!f) return puts("missing"), 1;
	int p = !strcmp(v[1], "self") ? getpid() : !strcmp(v[1], "parent") ? getppid() : atoi(v[1]);
	std::string s = f(p); printf("%s: %zu <%s>\n", v[1], s.size(), s.c_str()); return 0; }
