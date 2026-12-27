// Which of our guessed keys are in the actions that KillLayerAnimations sets? Prints our guesses only.
#import <QuartzCore/QuartzCore.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool { CALayer *p = [CALayer layer]; ((void (*)(id))dlsym(dlopen("/System/Library/PrivateFrameworks/AMPDesktopUI.framework/AMPDesktopUI", RTLD_NOW), "KillLayerAnimations"))(p); int n = 0, z = 0;
	for (NSString *k in @[ @"anchorPoint", @"backgroundColor", @"borderColor", @"borderWidth", @"bounds", @"contents", @"contentsRect", @"contentsScale", @"cornerRadius", @"filters", @"compositingFilter", @"foregroundColor", @"frame", @"hidden", @"mask", @"onLayout", @"onDraw", @"onOrderIn", @"onOrderOut", @"opacity", @"position", @"shadowColor", @"shadowOffset", @"shadowOpacity", @"shadowPath", @"shadowRadius", @"sublayers", @"sublayerTransform", @"transform", @"zPosition", @"string", @"path" ]) { id o = p.actions[k]; if (o) { n++; z += o == [NSNull null]; printf("guess %s is a key\n", [k UTF8String]); } }
	printf("%d guesses of %lu keys, %d with NSNull\n", n, (unsigned long)p.actions.count, z); return 0; } }
