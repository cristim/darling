#import <CoreGraphics/CGBitmapContext.h>
#import <Foundation/Foundation.h>
typedef struct CGDisplayList *CGDisplayListRef;

// The recording is kept as pixels, two to a unit of the list's space, not as drawing
// operations as on macOS: a list played at a larger scale is blurred, and the context of a
// list has that transform instead of the identity.
static const CGFloat DarlingDisplayListScale = 2;

@interface _DarlingDisplayList : NSObject
{
@public
    CGRect _rect;
    CGContextRef _recording;
}
@end

@implementation _DarlingDisplayList

- (void)dealloc
{
    CGContextRelease(_recording);
    [super dealloc];
}

@end

#define LIST(list) ((_DarlingDisplayList *)(list))

// The second argument of macOS's function, if it has more than the rectangle, is unknown.
CGDisplayListRef CGDisplayListCreateWithRect(CGRect rect)
{
    _DarlingDisplayList *list = [[_DarlingDisplayList alloc] init];
    list->_rect = CGRectIsNull(rect) ? CGRectZero : CGRectStandardize(rect);
    return (CGDisplayListRef)list;
}

// QUIRK: every context of a list adds to the same recording, which is clipped to the list's
// rectangle. Tier 2 (black-box), macOS 26, tests/src/coregraphics_display_list.m.
CGContextRef CGDisplayListContextCreate(CGDisplayListRef list)
{
    if (list == NULL)
        return NULL;
    if (LIST(list)->_recording == NULL) {
        CGRect rect = LIST(list)->_rect;
        size_t width = MAX(1, ceil(rect.size.width * DarlingDisplayListScale));
        size_t height = MAX(1, ceil(rect.size.height * DarlingDisplayListScale));
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        CGContextRef recording = CGBitmapContextCreate(NULL, width, height, 8, 0, space,
            (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(space);
        if (recording == NULL)
            return NULL;
        CGContextScaleCTM(recording, DarlingDisplayListScale, DarlingDisplayListScale);
        CGContextTranslateCTM(recording, -rect.origin.x, -rect.origin.y);
        CGContextClipToRect(recording, rect);
        LIST(list)->_recording = recording;
    }
    return CGContextRetain(LIST(list)->_recording);
}

void CGDisplayListDrawInContext(CGDisplayListRef list, CGContextRef context)
{
    if (list == NULL || context == NULL || LIST(list)->_recording == NULL)
        return;
    CGContextRef recording = LIST(list)->_recording;
    CGImageRef image = CGBitmapContextCreateImage(recording);
    CGRect rect = LIST(list)->_rect;
    rect.size.width = CGBitmapContextGetWidth(recording) / DarlingDisplayListScale;
    rect.size.height = CGBitmapContextGetHeight(recording) / DarlingDisplayListScale;
    CGContextDrawImage(context, rect, image);
    CGImageRelease(image);
}

void CGDisplayListRelease(CGDisplayListRef list)
{
    [LIST(list) release];
}

// On macOS playback then skips the operations that lie wholly outside the box, and draws the
// others whole (observed on macOS 26). One image cannot do that, so all of it is drawn.
void CGDisplayListSetBoundingBox(CGDisplayListRef list, CGRect box)
{
}
