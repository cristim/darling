// CFLAGS: -framework CoreFoundation -framework CoreServices -lsqlite3
/* darling#4108 proof (ci-proof branch, not for merge): prints LaunchServices handler lookups over public UTIs and
   extensions, a hash of them and the time of 20 passes. Always exits 0; the before and after arms are compared by hand. */
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <sqlite3.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>
static const char *U[] = {
 "public.swift-source","public.plain-text","public.folder","public.data","public.content","public.item","public.text","public.html","public.xml","public.json",
 "public.c-header","public.c-source","public.c-plus-plus-source","public.objective-c-source","public.shell-script","public.python-script","public.ruby-script","public.perl-script","public.yaml","public.csv",
 "public.image","public.png","public.jpeg","public.tiff","public.gif","public.svg-image","public.audio","public.mp3","public.movie","public.mpeg-4",
 "public.pdf","com.adobe.pdf","com.apple.xcode.project","com.apple.property-list","com.apple.application-bundle","com.apple.bundle","com.apple.package","public.directory","public.executable","public.unix-executable",
 "public.zip-archive","public.archive","public.url","public.rtf","public.utf8-plain-text","PUBLIC.SWIFT-SOURCE","PUBLIC.PLAIN-TEXT","public.nonexistent-type-xyz","com.example.nope","public.volume" };
#define N (sizeof U / sizeof *U)
static double ms(void){ struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec*1000.0+t.tv_nsec*1e-6; }
static unsigned long long H = 1469598103934665603ULL;
static void mix(const char *s){ for(; *s; s++){ H ^= (unsigned char)*s; H *= 1099511628211ULL; } H ^= 0xff; H *= 1099511628211ULL; }
static void mixcf(CFStringRef s){ char b[1024]; if(s && CFStringGetCString(s,b,sizeof b,kCFStringEncodingUTF8)) mix(b); else mix("(null)"); }
static void putcf(CFStringRef s){ char b[1024]; if(s && CFStringGetCString(s,b,sizeof b,kCFStringEncodingUTF8)) fputs(b,stdout); else fputs("(null)",stdout); }
/* extension lookups: recorded once, outside the timed loop */
static const char *E[] = { "swift","SWIFT","txt","Txt","png","pdf","zip","nonexistentext" };
static void exts(void){
  for (size_t i=0;i<sizeof E / sizeof *E;i++){
    CFStringRef e = CFStringCreateWithCString(NULL,E[i],kCFStringEncodingUTF8);
    CFURLRef url = NULL;
    OSStatus err = LSGetApplicationForInfo(kLSUnknownType,kLSUnknownCreator,e,kLSRolesAll,NULL,&url);
    char path[1024]="none"; if(url && !CFURLGetFileSystemRepresentation(url,true,(UInt8*)path,sizeof path)) strcpy(path,"(unreadable)");
    char code[16]; snprintf(code,sizeof code,"%d",(int)err);
    printf("ext %s app=%s err=%s\n",E[i],path,code);
    mix(E[i]); mix(path); mix(code);
    if(url) CFRelease(url);
    CFRelease(e);
  }
}
static void one(int record){
  for (size_t i=0;i<N;i++){
    CFStringRef u = CFStringCreateWithCString(NULL,U[i],kCFStringEncodingUTF8);
    CFStringRef d = LSCopyDefaultRoleHandlerForContentType(u,kLSRolesAll);
    CFArrayRef a = LSCopyAllRoleHandlersForContentType(u,kLSRolesAll);   /* before printing: the Darling stub puts() a line */
    if(record){ mix(U[i]); mixcf(d); printf("uti %s default=",U[i]); putcf(d); fputs(" all=",stdout); }
    if(d) CFRelease(d);
    if(record){
      CFIndex n = a?CFArrayGetCount(a):0; CFMutableArrayRef c = CFArrayCreateMutableCopy(NULL,0,a?a:(CFArrayRef)CFArrayCreate(NULL,NULL,0,&kCFTypeArrayCallBacks));
      CFArraySortValues(c,CFRangeMake(0,n),(CFComparatorFunction)CFStringCompare,NULL);
      for(CFIndex k=0;k<n;k++){ CFStringRef h=CFArrayGetValueAtIndex(c,k); mixcf(h); if(k) putchar(','); putcf(h); }
      putchar('\n');
      CFRelease(c);
    }
    if(a) CFRelease(a);
    CFRelease(u);
  }
}
static int check(void){
  const char *home=getenv("HOME"); char cmd[1024];
  snprintf(cmd,sizeof cmd,"find %s/Library /var /private -name 'launchservices*.db' 2>/dev/null",home?home:"");
  FILE *p=popen(cmd,"r"); char path[1024]; int any=0;
  while(p && fgets(path,sizeof path,p)){ path[strcspn(path,"\n")]=0; sqlite3 *db; if(sqlite3_open_v2(path,&db,SQLITE_OPEN_READONLY,NULL)) continue;
    sqlite3_stmt *s; printf("db %s\n",path); any=1;
    if(sqlite3_prepare_v2(db,"select name from sqlite_master where type='index'",-1,&s,NULL)==SQLITE_OK){ while(sqlite3_step(s)==SQLITE_ROW) printf("index %s\n",sqlite3_column_text(s,0)); sqlite3_finalize(s);} sqlite3_close(db); }
  if(p) pclose(p); if(!any) puts("no launchservices db found"); return 0; }
/* launchservicesd fills its database after boot: wait until it has not changed for 30 s (at most 300 s) */
static void settle(void){
  const char *home=getenv("HOME"); char cmd[1024], path[1024]=""; long long last=-1; int stable=0;
  for(int t=0;t<300;t+=5){
    snprintf(cmd,sizeof cmd,"find %s/Library /var /private -name 'launchservices*.db*' 2>/dev/null",home?home:"");
    FILE *p=popen(cmd,"r"); long long sum=0;
    while(p && fgets(path,sizeof path,p)){ struct stat st; path[strcspn(path,"\n")]=0; if(!stat(path,&st)) sum+=st.st_size+st.st_mtime; }
    if(p) pclose(p);
    if(sum && sum==last){ if((stable+=5)>=30){ printf("ls-bench settled after %d s\n",t); return; } } else stable=0;
    last=sum; sleep(5);
  }
  puts("ls-bench NOT settled after 300 s");
}
int main(int argc,char**argv){
  setvbuf(stdout,NULL,_IONBF,0);
  if(argc>1 && !strcmp(argv[1],"--check-indexes")) return check();
  LSGetApplicationForInfo(kLSUnknownType,kLSUnknownCreator,CFSTR("txt"),kLSRolesAll,NULL,NULL);   /* start launchservicesd */
  settle();
  one(1);                       /* warm-up and hashed pass */
  exts();
  double t=ms(); for(int r=0;r<20;r++) one(0); double e=ms()-t;
  printf("ls-bench total_ms=%.3f\nls-bench-hash %016llx\n",e,H); return 0; }
