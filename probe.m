// How CAShapeLayer trims a stroke to strokeStart and strokeEnd. Public API; prints numbers only.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#define W 240
#define H 120
static unsigned char px[W*H*4];
static void draw(const char *label, CAShapeLayer *l) {
  memset(px,0,sizeof px); CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB(); CGContextRef c = CGBitmapContextCreate(px,W,H,8,W*4,cs,kCGImageAlphaPremultipliedLast);
  [l renderInContext:c]; CGContextFlush(c); double sum = 0; int x0=W,y0=H,x1=-1,y1=-1;
  for (int y=0;y<H;y++) for (int x=0;x<W;x++) { int a = px[((H-1-y)*W+x)*4+3]; sum += a/255.0; if (a>127) { if(x<x0)x0=x; if(x>x1)x1=x; if(y<y0)y0=y; if(y>y1)y1=y; } }
  printf("%-34s area %8.2f box %d %d %d %d\n", label, sum, x0,y0,x1,y1); CGContextRelease(c); CGColorSpaceRelease(cs); }
static CAShapeLayer *mk(CGPathRef p, double s, double e) { CAShapeLayer *l = [CAShapeLayer layer]; l.bounds = CGRectMake(0,0,W,H); l.anchorPoint = CGPointZero; l.path = p; l.fillColor = NULL; l.strokeColor = CGColorGetConstantColor(kCGColorBlack); l.lineWidth = 4; l.strokeStart = s; l.strokeEnd = e; return l; }
int main(void) { @autoreleasepool {
  CGPathRef ps[8]; const char *pn[] = {"lines 40+120","curve+line","two parts 40+80","rect 80x20","ellipse","closed at start","line+move+line close","point+line"};
  CGMutablePathRef p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,60,20); CGPathAddLineToPoint(p,0,180,20); ps[0]=p;
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddCurveToPoint(p,0,20,20,20,20,180,20); CGPathAddLineToPoint(p,0,220,20); ps[1]=p;
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,60,20); CGPathMoveToPoint(p,0,100,60); CGPathAddLineToPoint(p,0,180,60); ps[2]=p;
  ps[3] = CGPathCreateWithRect(CGRectMake(20,20,80,20),0); ps[4] = CGPathCreateWithEllipseInRect(CGRectMake(20,20,80,80),0);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,100,20); CGPathAddLineToPoint(p,0,100,60); CGPathAddLineToPoint(p,0,20,20); CGPathCloseSubpath(p); ps[5]=p;
  p = CGPathCreateMutable(); CGPathAddRect(p,0,CGRectMake(20,20,40,40)); CGPathAddRect(p,0,CGRectMake(100,20,40,40)); ps[6]=p;
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,100,20); ps[7]=p;
  double r[][2] = {{0,1},{0,.5},{0,.25},{.25,.5},{.5,1},{.75,1},{0,.1},{.9,1},{.6,.4},{.5,.5},{-1,.5},{0,2},{0,0},{1,1},{0,.999},{.001,1}};
  for (int i=0;i<8;i++) for (int j=0;j<16;j++) { char s[64]; snprintf(s,64,"%s %.3g..%.3g",pn[i],r[j][0],r[j][1]); draw(s, mk(ps[i],r[j][0],r[j][1])); }
  CAShapeLayer *l; for (int k=0;k<3;k++) { l = mk(ps[0],.25,.75); l.lineCap = k==0?kCALineCapButt:k==1?kCALineCapRound:kCALineCapSquare; char s[64]; snprintf(s,64,"lines .25...75 cap %d",k); draw(s,l); l = mk(ps[4],0,.25); l.lineCap = l.lineCap; }
  for (int k=0;k<4;k++) { l = mk(ps[0],k*.1,.5+k*.1); l.lineDashPattern = @[@10,@6]; char s[64]; snprintf(s,64,"dashed 10 6 start %.1f",k*.1); draw(s,l); printf("  columns:"); int was=0; for (int x=0;x<W;x++) { int on = px[((H-1-20)*W+x)*4+3]>127; if (on!=was) printf(" %d",x); was=on; } printf("\n"); }
  l = mk(ps[3],0,.5); l.fillColor = l.strokeColor; l.strokeColor = NULL; draw("fill only 0...5",l);
  l = mk(ps[3],0,1); l.lineJoin = kCALineJoinMiter; draw("rect whole, miter",l); l = mk(ps[3],0,.99999); draw("rect .99999",l);
  l = mk(ps[4],0,.25); draw("ellipse quarter",l); l = mk(ps[4],.125,.375); draw("ellipse .125...375",l); l = mk(ps[4],0,.1); draw("ellipse .1",l);
  l = mk(ps[0],0,1); l.strokeStart = NAN; printf("start nan reads %f\n", l.strokeStart); l.strokeEnd = 3; printf("end 3 reads %f\n", l.strokeEnd); l.strokeEnd = -1; printf("end -1 reads %f\n", l.strokeEnd);
} return 0; }
