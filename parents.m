#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
int main(void) { dlopen("/System/Library/PrivateFrameworks/NewsCore.framework/NewsCore", RTLD_NOW);
	for (NSString *n in @[@"FCArticleHeadline", @"FCArticleHeadlinesFetchOperation", @"FCAssetsFetchOperation", @"FCReadingHistory", @"FCTagIDFeature", @"FCOperation"]) {
		for (Class c = NSClassFromString(n); c; c = class_getSuperclass(c)) printf("%s ", class_getName(c)); puts(""); }
	void *l = dlopen("/System/Library/PrivateFrameworks/NewsCore.framework/NewsCore", RTLD_NOW); id (*d)(void) = dlsym(l, "NewsCoreUserDefaults"); printf("same object %d\n", d() == d()); return 0; }
