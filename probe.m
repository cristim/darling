// More on how CAShapeLayer trims a stroke to strokeStart and strokeEnd. Public API; prints numbers only.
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

static CGMutablePathRef poly(int n, double R) { CGMutablePathRef p = CGPathCreateMutable(); for (int k=0;k<n;k++) { double a = 2*M_PI*k/n; if (k) CGPathAddLineToPoint(p,0,120+R*cos(a),60+R*sin(a)); else CGPathMoveToPoint(p,0,120+R,60); } CGPathCloseSubpath(p); return p; }
static void both(const char *n, CGPathRef p, double s, double e) { for (int k=0;k<2;k++) { CAShapeLayer *l = mk(p,s,e); l.lineWidth = 12; l.lineCap = k ? kCALineCapRound : kCALineCapButt; char t[80]; snprintf(t,80,"%s %.4g..%.4g %s",n,s,e,k?"round":"butt"); draw(t,l); } }
int main(void) { @autoreleasepool {
  CGPathRef rect = CGPathCreateWithRect(CGRectMake(20,20,80,20),0);
  double e[] = {.7,.8,.9,.95}; for (int i=0;i<4;i++) { draw("rect 0..x w4", mk(rect,0,e[i])); } draw("rect .1..1 w4", mk(rect,.1,1));
  both("triangle",poly(3,45),0,2/3.0); both("triangle",poly(3,45),0,2/3.0-1e-4); both("triangle",poly(3,45),0,2/3.0+1e-4); both("triangle",poly(3,45),1/3.0,1); both("triangle",poly(3,45),1/3.0,2/3.0);
  for (int n=5;n<8;n++) for (int k=1;k<n;k++) both("polygon",poly(n,45),0,(double)k/n);
  CGMutablePathRef p = CGPathCreateMutable(); for (int k=0;k<11;k++) CGPathAddRect(p,0,CGRectMake(5+k*21,20,10,10));
  for (int k=1;k<11;k+=2) { CAShapeLayer *l = mk(p,k/11.0,1); l.lineWidth = 2; l.lineCap = kCALineCapRound; char t[80]; snprintf(t,80,"eleven squares %d/11..1",k); draw(t,l); }
  p = CGPathCreateMutable(); for (int k=0;k<2;k++) { double x = 20+k*100; CGPathMoveToPoint(p,0,x,20); CGPathAddLineToPoint(p,0,x+40,20); CGPathAddLineToPoint(p,0,x+40,60); CGPathAddLineToPoint(p,0,x,60); CGPathAddLineToPoint(p,0,x,20); CGPathCloseSubpath(p); }
  both("returning squares",p,0,.5); both("returning squares",p,.5,1);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,60,20); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80); CGPathMoveToPoint(p,0,160,20); CGPathAddLineToPoint(p,0,200,20);
  both("line dot line",p,0,.5); both("line dot line",p,.5,1); both("line dot line",p,0,1); both("line dot line",p,0,.75); both("line dot line",p,.25,.5);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80); CGPathMoveToPoint(p,0,160,20); CGPathAddLineToPoint(p,0,200,20);
  both("dot line",p,0,.5); both("dot line",p,.5,1); both("dot line",p,.0001,1);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,160,20); CGPathAddLineToPoint(p,0,200,20); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80);
  both("line dot",p,0,.5); both("line dot",p,.5,1); both("line dot",p,0,.9999); both("line dot",p,0,1);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80);
  both("dot",p,0,1); both("dot",p,0,.5); both("dot",p,.5,1);
} return 0; }
