// How layers redraw while a property is animated: +needsDisplayForKey:, dynamic properties. Public API; numbers and our own names only.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#import <OpenGL/gl.h>
#import <OpenGL/OpenGL.h>
#include <stdio.h>
static CARenderer *R; static CALayer *root; static double T; static const char *phase = "";
static unsigned char px[64*64*4];
@interface Ring : CALayer @property (nonatomic) CGFloat progress; @property (nonatomic) CGPoint spot; @property (nonatomic, retain) id thing; @property (nonatomic) CGColorRef tint; @property (nonatomic) CGFloat plain; @property (nonatomic) int whole; @property (nonatomic) CGPathRef line; @property (nonatomic) BOOL flag; @end
static void show(id v) { if (!v) { printf("nil"); return; } CFTypeID t = CFGetTypeID((CFTypeRef)v); if (t == CGColorGetTypeID()) { const CGFloat *c = CGColorGetComponents((CGColorRef)v); for (size_t i = 0; i < CGColorGetNumberOfComponents((CGColorRef)v); i++) printf("%.3f ", c[i]); }
  else if (t == CGPathGetTypeID()) { CGRect b = CGPathGetPathBoundingBox((CGPathRef)v); printf("path %.3f %.3f %.3f %.3f", b.origin.x,b.origin.y,b.size.width,b.size.height); }
  else if ([v isKindOfClass:[NSNumber class]]) printf("%.4f", [v doubleValue]); else if ([v isKindOfClass:[NSString class]]) printf("string of length %lu", (unsigned long)[v length]);
  else if ([v isKindOfClass:[NSArray class]]) { printf("("); for (id x in v) show(x), printf(" "); printf(")"); }
  else if ([v isKindOfClass:[NSValue class]]) { NSUInteger n = 0; NSGetSizeAndAlignment([v objCType], &n, NULL); CGFloat d[16] = {0}; if (n <= sizeof d) { [v getValue:d]; for (NSUInteger i = 0; i < n/sizeof(CGFloat); i++) printf("%.4f ", d[i]); } } else printf("other"); }
@implementation Ring
@dynamic progress, spot, thing, tint, plain, whole, line, flag;
+ (BOOL)needsDisplayForKey:(NSString *)k { static NSArray *a; if (!a) a = [@[@"progress",@"spot",@"thing",@"tint",@"whole",@"line",@"flag"] retain]; return [a containsObject:k] || [super needsDisplayForKey:k]; }
- (id)initWithLayer:(id)l { self = [super initWithLayer:l]; printf("  %s initWithLayer: progress %.4f\n", phase, self.progress); return self; }
- (void)display { printf("  %s display: is model %d, progress %.4f\n", phase, self == [self modelLayer], self.progress); [super display]; }
- (void)drawInContext:(CGContextRef)c { printf("  %s draw: is model %d, progress %.4f, model %.4f\n", phase, self == [self modelLayer], self.progress, ((Ring *)[self modelLayer]).progress); CGContextSetRGBFillColor(c,1,0,0,1); CGContextFillRect(c, CGRectMake(0,0,self.bounds.size.width*self.progress,self.bounds.size.height)); }
@end
static int width(int y) { int n = 0; for (int x=0;x<64;x++) n += px[(y*64+x)*4] > 127; return n; }
static void frame(const char *name, double t) { phase = name; [CATransaction flush]; glClearColor(0,0,0,1); glClear(GL_COLOR_BUFFER_BIT); [R beginFrameAtTime:T+t timeStamp:NULL]; [R addUpdateRect:R.bounds]; [R render]; double n = R.nextFrameTime - (T+t); [R endFrame]; glFinish(); glReadPixels(0,0,64,64,GL_RGBA,GL_UNSIGNED_BYTE,px); printf("%-22s red %d next %.3f\n", name, width(32), n); }
static CABasicAnimation *A(NSString *k, id f, id t) { CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:k]; a.fromValue = f; a.toValue = t; a.duration = 1; a.beginTime = T; a.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]; return a; }
static void presented(const char *n, CALayer *l, NSString *k, id f, id t) { @try { CABasicAnimation *a = A(k,f,t); a.beginTime = 0; a.speed = 0; a.timeOffset = .25; [l addAnimation:a forKey:@"v"]; [CATransaction flush]; phase = "-"; id v = [[l presentationLayer] valueForKeyPath:k]; printf("%-26s ", n); show(v); printf("\n"); } @catch (NSException *e) { printf("%-26s raised %s\n", n, e.name.UTF8String); } [l removeAllAnimations]; [CATransaction flush]; }
int main(void) { @autoreleasepool {
  setvbuf(stdout,NULL,_IOLBF,0); [NSApplication sharedApplication]; [CATransaction setDisableActions:YES];
  CGLPixelFormatAttribute at[] = {kCGLPFAColorSize,32,kCGLPFAAlphaSize,8,0}; CGLPixelFormatObj pf; GLint n; CGLContextObj c; CGLChoosePixelFormat(at,&pf,&n); CGLCreateContext(pf,NULL,&c); CGLSetCurrentContext(c);
  GLuint tex, fb; glGenTextures(1,&tex); glBindTexture(GL_TEXTURE_2D,tex); glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA8,64,64,0,GL_RGBA,GL_UNSIGNED_BYTE,NULL); glGenFramebuffersEXT(1,&fb); glBindFramebufferEXT(GL_FRAMEBUFFER_EXT,fb); glFramebufferTexture2DEXT(GL_FRAMEBUFFER_EXT,GL_COLOR_ATTACHMENT0_EXT,GL_TEXTURE_2D,tex,0);
  glViewport(0,0,64,64); glMatrixMode(GL_PROJECTION); glLoadIdentity(); glOrtho(0,64,0,64,-1,1); glMatrixMode(GL_MODELVIEW); glLoadIdentity();
  R = [[CARenderer rendererWithCGLContext:c options:nil] retain]; root = [[CALayer layer] retain]; root.bounds = CGRectMake(0,0,64,64); root.anchorPoint = CGPointZero; R.layer = root; R.bounds = root.bounds;
  const char *kn[] = {"strokeEnd","strokeStart","path","lineWidth","fillColor","strokeColor","lineDashPhase","miterLimit","lineCap","lineDashPattern","fillRule","bounds","contents","opacity"};
  for (int i=0;i<14;i++) printf("shape layer needs display for %-16s %d (plain %d)\n", kn[i], [CAShapeLayer needsDisplayForKey:@(kn[i])], [CALayer needsDisplayForKey:@(kn[i])]);
  for (NSString *k in @[@"colors",@"locations",@"startPoint",@"endPoint",@"type"]) printf("gradient layer needs display for %s %d\n", k.UTF8String, [CAGradientLayer needsDisplayForKey:k]);
  for (NSString *k in @[@"string",@"fontSize",@"font",@"foregroundColor",@"wrapped"]) printf("text layer needs display for %s %d\n", k.UTF8String, [CATextLayer needsDisplayForKey:k]);
  Ring *r = [Ring layer]; phase = "setup"; r.frame = CGRectMake(0,0,64,64); printf("-- unset: progress %.3f whole %d thing %d tint %d\n", r.progress, r.whole, r.thing != nil, r.tint != NULL);
  printf("needsDisplay before %d\n", r.needsDisplay); r.progress = .5; printf("after progress %d\n", r.needsDisplay); r.plain = 3; [root addSublayer:r]; T = CACurrentMediaTime(); frame("still",0); r.plain = 4; printf("after plain %d\n", r.needsDisplay); r.progress = .5; printf("after the same progress %d\n", r.needsDisplay); frame("still 2",.01);
  T = CACurrentMediaTime()+10; [r addAnimation:A(@"progress",@0,@1) forKey:@"p"]; printf("after adding %d\n", r.needsDisplay); frame("before start",-1); frame("at .25",.25); frame("at .5",.5); frame("at .5 again",.5); frame("at .75",.75); frame("after end",1.5); frame("after end 2",1.6);
  [r removeAllAnimations]; frame("removed",1.7); [r addAnimation:A(@"plain",@0,@1) forKey:@"p"]; frame("plain at .5",.5); [r removeAllAnimations]; frame("plain removed",.6);
  CABasicAnimation *g = A(@"progress",@0,@1); g.beginTime = 0; CAAnimationGroup *gr = [CAAnimationGroup animation]; gr.animations = @[g]; gr.duration = 1; gr.beginTime = T; [r addAnimation:gr forKey:@"g"]; frame("group at .25",.25); [r removeAllAnimations]; frame("group removed",.3);
  r.contents = nil; r.progress = .25; frame("changed value",.4);
  presented("number",r,@"progress",@0,@1); presented("number no from",r,@"progress",nil,@1); presented("int",r,@"whole",@0,@10); presented("bool",r,@"flag",@0,@1); r.spot = CGPointMake(8,8); presented("point",r,@"spot",[NSValue valueWithPoint:NSMakePoint(0,0)],[NSValue valueWithPoint:NSMakePoint(4,8)]); presented("point member",r,@"spot.x",@0,@4);
  presented("string",r,@"thing",@"a",@"bbb"); presented("array",r,@"thing",@[@0,@1],@[@4,@5]); presented("array lengths",r,@"thing",@[@0],@[@4,@5]); r.tint = CGColorGetConstantColor(kCGColorBlack); presented("color",r,@"tint",(id)[NSColor colorWithSRGBRed:0 green:0 blue:0 alpha:1].CGColor,(id)[NSColor colorWithSRGBRed:1 green:.5 blue:0 alpha:1].CGColor); presented("plain number",r,@"plain",@0,@1); presented("undeclared",r,@"nothing",@0,@1);
  CGPathRef a = CGPathCreateWithRect(CGRectMake(0,0,10,10),0), b = CGPathCreateWithRect(CGRectMake(10,20,30,50),0), e = CGPathCreateWithEllipseInRect(CGRectMake(10,20,30,50),0), rr = CGPathCreateWithRoundedRect(CGRectMake(10,20,30,50),4,4,0); CGMutablePathRef l3 = CGPathCreateMutable(); CGPathMoveToPoint(l3,0,0,0); CGPathAddLineToPoint(l3,0,8,0); CGPathAddLineToPoint(l3,0,8,8); CGMutablePathRef l2 = CGPathCreateMutable(); CGPathMoveToPoint(l2,0,0,0); CGPathAddLineToPoint(l2,0,40,40);
  r.line = a; presented("path rects",r,@"line",(id)a,(id)b); CAShapeLayer *s = [CAShapeLayer layer]; [root addSublayer:s]; s.path = a; presented("shape path rects",s,@"path",(id)a,(id)b); presented("shape rect to ellipse",s,@"path",(id)a,(id)e); presented("shape ellipse to rounded",s,@"path",(id)e,(id)rr); presented("shape three to two",s,@"path",(id)l3,(id)l2); presented("shape two to three",s,@"path",(id)l2,(id)l3);
  presented("fillColor",s,@"fillColor",(id)CGColorGetConstantColor(kCGColorBlack),(id)CGColorGetConstantColor(kCGColorWhite)); presented("dash pattern",s,@"lineDashPattern",@[@0,@4],@[@8,@8]); presented("miterLimit",s,@"miterLimit",@0,@8); presented("lineCap",s,@"lineCap",kCALineCapButt,kCALineCapRound);
  CAGradientLayer *gl = [CAGradientLayer layer]; [root addSublayer:gl]; id k = (id)CGColorGetConstantColor(kCGColorBlack), w = (id)CGColorGetConstantColor(kCGColorWhite); gl.colors = @[k,w]; presented("colors",gl,@"colors",@[k,w],@[w,k]); presented("colors lengths",gl,@"colors",@[k,w],@[w,k,w]); presented("endPoint",gl,@"endPoint",[NSValue valueWithPoint:NSMakePoint(0,0)],[NSValue valueWithPoint:NSMakePoint(1,1)]);
  printf("LASTLINE\n");
} return 0; }
