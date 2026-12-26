#import <Foundation/Foundation.h>
#import <objc/message.h>
#define S(o,s,t,...) ((t)objc_msgSend)(o, sel_registerName(s), ##__VA_ARGS__)
#include <dlfcn.h>
int main(void){ @autoreleasepool { dlopen("/System/Library/PrivateFrameworks/ProtocolBuffer.framework/ProtocolBuffer", RTLD_NOW); Class c=NSClassFromString(@"PBDataReader"); uint8_t b[16]={0x3f};
 for (int pos=0; pos<=20; pos+=10) { id r=S([c alloc],"initWithData:",id(*)(id,SEL,id),[NSData dataWithBytes:b length:16]); S(r,"setPosition:",void(*)(id,SEL,size_t),(size_t)pos); double d=S(r,"readDouble",double(*)(id,SEL)); printf("readDouble at %d: %g position %zu error %d\n",pos,d,S(r,"position",size_t(*)(id,SEL)),S(r,"hasError",BOOL(*)(id,SEL)));
  r=S([c alloc],"initWithData:",id(*)(id,SEL,id),[NSData dataWithBytes:b length:16]); S(r,"setPosition:",void(*)(id,SEL,size_t),(size_t)pos); BOOL k=S(r,"skipValueWithTag:type:",BOOL(*)(id,SEL,uint32_t,uint8_t),1u,(uint8_t)1); printf("skip 64-bit at %d: %d position %zu error %d\n",pos,k,S(r,"position",size_t(*)(id,SEL)),S(r,"hasError",BOOL(*)(id,SEL))); } } }
