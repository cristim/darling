// CFLAGS: -framework Foundation
#import <Foundation/Foundation.h>
int main(void) {
	volatile int *p = 0;
	NSLog(@"crashes now");
	*p = 1;
	return 0;
}
