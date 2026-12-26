/*
 * Copyright (C) 2026 Lubos Dolezel
 *
 * CAMetalLayer: another thread goes on getting drawables while the main thread
 * is busy. Qt renders on a thread of its own and crashes on a nil drawable.
 * It does not get the drawable of a frame that the GPU has not finished.
 *
 * Needs a display (Xvfb is enough) and a Metal device (any Vulkan driver,
 * e.g. lavapipe). Prints SKIP and exits 0 without a device.
 */
#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#include <unistd.h>

static int failures;

static void render(id<CAMetalDrawable> drawable, id<MTLCommandQueue> queue, id<MTLSharedEvent> hold)
{
	MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor renderPassDescriptor];
	pass.colorAttachments[0].texture = drawable.texture;
	pass.colorAttachments[0].loadAction = MTLLoadActionClear;
	pass.colorAttachments[0].storeAction = MTLStoreActionStore;
	id<MTLCommandBuffer> commands = [queue commandBuffer];
	if (hold)
		[commands encodeWaitForEvent: hold value: 1];
	[[commands renderCommandEncoderWithDescriptor: pass] endEncoding];
	[commands presentDrawable: drawable];
	[commands commit];
}

static void renderFrames(CAMetalLayer *layer, id<MTLCommandQueue> queue)
{
	for (int i = 0; i < 12; i++) @autoreleasepool {
		CFTimeInterval start = CACurrentMediaTime();
		id<CAMetalDrawable> drawable = [layer nextDrawable];
		int waited = (CACurrentMediaTime() - start) * 1000;
		if (drawable == nil) {
			printf("FAIL: %lu drawables, frame %d: nil after %d ms\n", (unsigned long)layer.maximumDrawableCount, i, waited);
			failures++;
			return;
		}
		render(drawable, queue, nil);
	}
	printf("ok: %lu drawables\n", (unsigned long)layer.maximumDrawableCount);
}

// All drawables wait for the GPU, which waits for the event.
static void holdFrames(CAMetalLayer *layer, id<MTLCommandQueue> queue, id<MTLSharedEvent> hold)
{
	@autoreleasepool {
		for (NSUInteger i = 0; i < layer.maximumDrawableCount; i++) {
			id<CAMetalDrawable> drawable = [layer nextDrawable];
			if (drawable == nil) {
				printf("FAIL: held frame %lu: nil\n", (unsigned long)i);
				failures++;
				return;
			}
			render(drawable, queue, hold);
		}
		CFTimeInterval start = CACurrentMediaTime();
		id<CAMetalDrawable> early = [layer nextDrawable];
		int waited = (CACurrentMediaTime() - start) * 1000;
		printf("%s: %s after %d ms while no frame is finished\n", early ? "FAIL" : "ok", early ? "a drawable" : "nil", waited);
		if (early)
			failures++;
	}
}

int main(void)
{
	@autoreleasepool {
		id<MTLDevice> device = MTLCreateSystemDefaultDevice();
		if (device == nil) {
			printf("SKIP: no Metal device\n");
			return 0;
		}
		[NSApplication sharedApplication];
		id<MTLCommandQueue> queue = [device newCommandQueue];
		for (NSUInteger count = 2; count <= 3; count++) {
			NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 64, 48)
				styleMask: NSWindowStyleMaskBorderless backing: NSBackingStoreBuffered defer: NO];
			[window setReleasedWhenClosed: NO];
			CAMetalLayer *layer = [CAMetalLayer layer];
			layer.device = device;
			layer.pixelFormat = MTLPixelFormatBGRA8Unorm;
			// Not the size of the view, so that Darling does not present through a swapchain.
			layer.drawableSize = CGSizeMake(100, 80);
			layer.maximumDrawableCount = count;
			window.contentView.layer = layer;
			window.contentView.wantsLayer = YES;
			[window orderFrontRegardless];
			[[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.5]];

			// The main thread runs no run loop until all frames are made.
			dispatch_semaphore_t done = dispatch_semaphore_create(0);
			[NSThread detachNewThreadWithBlock: ^{
				renderFrames(layer, queue);
				id<MTLSharedEvent> hold = [device newSharedEvent];
				usleep(200000);
				holdFrames(layer, queue, hold);
				hold.signaledValue = 1;
				renderFrames(layer, queue);
				dispatch_semaphore_signal(done);
			}];
			dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
			[window close];
		}
	}
	if (failures == 0)
		printf("PASS\n");
	return failures ? 1 : 0;
}
