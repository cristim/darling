#import <ImageIO/CGImageDestination.h>
#import <Onyx2D/O2ImageDestination.h>
#import <Onyx2D/O2ImageSource.h>
#import "ImageIOScaling.h"

#include <CoreFoundation/CoreFoundation.h>
#include <objc/runtime.h>
#include <stdio.h>

// Set on a destination (associated object) when an image could not be added; CGImageDestinationFinalize then fails.
static char ImageIOFailureKey;

const CFStringRef kCGImageDestinationLossyCompressionQuality=(CFStringRef)@"kCGImageDestinationLossyCompressionQuality";
const CFStringRef kCGImageDestinationBackgroundColor=(CFStringRef)@"kCGImageDestinationBackgroundColor";
const CFStringRef kCGImageDestinationDPI=(CFStringRef)@"kCGImageDestinationDPI";

// Observed on a real Mac (macOS 26.1, probe line 10-12): the key's own name, like its siblings above.
// kCGImageDestinationImageMaxPixelSize is documented by Apple (ImageIO, kCGImageDestinationImageMaxPixelSize): a CFNumber; if
// present, the destination rescales the image as needed to fit within the maximum width and height, and if the key is
// absent it retains the native image size. So CGImageDestinationAddImage and AddImageFromSource scale an image down to fit
// (aspect ratio kept) and add an image that already fits unchanged: that part is not a guess.
// GUESS (not in the public documentation): that the key is read from the per-image properties of those two calls and not
// from the options of the destination; that the scaled dimensions round to nearest with a minimum of one pixel; that the
// scaled copy is a device RGB bitmap like a thumbnail; that a value that is not a number of at least 1 is ignored.
// If the scaled copy cannot be made the image is not added at all: a line on stderr names the cause and
// CGImageDestinationFinalize returns false.
// kCGImageDestinationOptimizeColorForSharing and kCGImageDestinationPreserveGainMap are accepted and have no effect: the
// image keeps its color space and no gain map is ever written.
const CFStringRef kCGImageDestinationImageMaxPixelSize = CFSTR("kCGImageDestinationImageMaxPixelSize");
const CFStringRef kCGImageDestinationOptimizeColorForSharing = CFSTR("kCGImageDestinationOptimizeColorForSharing");
const CFStringRef kCGImageDestinationPreserveGainMap = CFSTR("kCGImageDestinationPreserveGainMap");

CFTypeID CGImageDestinationGetTypeID(void) {
   return O2ImageDestinationGetTypeID();
}

CFArrayRef CGImageDestinationCopyTypeIdentifiers(void) {
   return O2ImageDestinationCopyTypeIdentifiers();
}

CGImageDestinationRef CGImageDestinationCreateWithData(CFMutableDataRef data,CFStringRef type,size_t imageCount,CFDictionaryRef options) {
   return (CGImageDestinationRef)O2ImageDestinationCreateWithData(data,type,imageCount,options);
}

CGImageDestinationRef CGImageDestinationCreateWithDataConsumer(CGDataConsumerRef dataConsumer,CFStringRef type,size_t imageCount,CFDictionaryRef options) {
   return (CGImageDestinationRef)O2ImageDestinationCreateWithDataConsumer((O2DataConsumerRef)dataConsumer,type,imageCount,options);
}

CGImageDestinationRef CGImageDestinationCreateWithURL(CFURLRef url,CFStringRef type,size_t imageCount,CFDictionaryRef options) {
   return (CGImageDestinationRef)O2ImageDestinationCreateWithURL(url,type,imageCount,options);
}

void CGImageDestinationSetProperties(CGImageDestinationRef self,CFDictionaryRef properties) {
   O2ImageDestinationSetProperties((O2ImageDestinationRef)self,properties);
}

void CGImageDestinationAddImage(CGImageDestinationRef self,CGImageRef image,CFDictionaryRef properties) {
   size_t limit=ImageIOPixelLimit(properties,kCGImageDestinationImageMaxPixelSize);
   if (limit!=0 && image!=NULL && (O2ImageGetWidth((O2ImageRef)image)>limit || O2ImageGetHeight((O2ImageRef)image)>limit)) {
      O2ImageRef scaled=NULL;
      NSString *cause=@"the bitmap could not be created";
      @try {
         scaled=ImageIOCreateImageWithin((O2ImageRef)image,limit);
      } @catch (NSException *exception) {
         // The bitmap allocation raises when the scaled size cannot be allocated.
         cause=[exception reason];
      }
      if (scaled==NULL) {
         // Never fall back to the full-size image: the caller asked for a bounded one.
         fprintf(stderr,"ImageIO: CGImageDestinationAddImage could not scale the image to kCGImageDestinationImageMaxPixelSize %zu: %s\n",limit,[cause UTF8String]);
         objc_setAssociatedObject((id)self,&ImageIOFailureKey,(id)kCFBooleanTrue,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
         return;
      }
      O2ImageDestinationAddImage((O2ImageDestinationRef)self,scaled,properties);
      O2ImageRelease(scaled);
      return;
   }
   O2ImageDestinationAddImage((O2ImageDestinationRef)self,(O2ImageRef)image,properties);
}

void CGImageDestinationAddImageFromSource(CGImageDestinationRef self,CGImageSourceRef imageSource,size_t index,CFDictionaryRef properties) {
   if (ImageIOPixelLimit(properties,kCGImageDestinationImageMaxPixelSize)!=0) {
      O2ImageRef image=O2ImageSourceCreateImageAtIndex((O2ImageSourceRef)imageSource,index,NULL);
      CGImageDestinationAddImage(self,(CGImageRef)image,properties);
      O2ImageRelease(image);
      return;
   }
   O2ImageDestinationAddImageFromSource((O2ImageDestinationRef)self,(O2ImageSourceRef)imageSource,index,properties);
}


bool CGImageDestinationFinalize(CGImageDestinationRef self) {
   if (objc_getAssociatedObject((id)self,&ImageIOFailureKey)!=nil) {
      return false;
   }
   return O2ImageDestinationFinalize((O2ImageDestinationRef)self);
}

void CGImageDestinationAddImageAndMetadata(CGImageDestinationRef self, CGImageRef image, CGImageMetadataRef metadata, CFDictionaryRef properties) {
   CGImageDestinationAddImage(self, image, properties);
}

CGMutableImageMetadataRef CGImageMetadataCreateMutable(void) {
   return (CGMutableImageMetadataRef)CFDictionaryCreateMutable(kCFAllocatorDefault, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
}

CGImageMetadataTagRef CGImageMetadataTagCreate(CFStringRef xmlns, CFStringRef prefix, CFStringRef name, int type, CFTypeRef value) {
   return (CGImageMetadataTagRef)CFRetain(value ? value : (CFTypeRef)kCFNull);
}

bool CGImageMetadataSetTagWithPath(CGMutableImageMetadataRef metadata, CGImageMetadataTagRef parent, CFStringRef path, CGImageMetadataTagRef tag) {
   if (metadata && path && tag) {
      CFDictionarySetValue((CFMutableDictionaryRef)metadata, path, (const void*)tag);
      return true;
   }
   return false;
}
