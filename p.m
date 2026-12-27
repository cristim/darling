#import <Foundation/Foundation.h>
#import <DiscRecording/DiscRecording.h>
#define P(f,...) do{ @try{ printf(f "\n",__VA_ARGS__);}@catch(id e){printf("EXC line %d\n",__LINE__);} fflush(stdout);}while(0)
#define T(x) do{ @try{ x; }@catch(id e){printf("EXC line %d\n",__LINE__);} fflush(stdout);}while(0)
static OSStatus cb(DRTrackRef t, UInt32 m, void *p){ return noErr; }
static void ncb(DRNotificationCenterRef c, void *o, CFStringRef n, DRTypeRef ob, CFDictionaryRef i){}
static int key(NSDictionary*d,CFStringRef k){ return d[(__bridge id)k]!=nil; }
static void dump(const char *tag, CFDictionaryRef dr){
  NSDictionary *d=(__bridge NSDictionary*)dr; printf("%s null %d count %lu\n",tag,!d,(unsigned long)d.count);
  CFStringRef ks[]={kDRBurnRequestedSpeedKey,kDRBurnAppendableKey,kDRBurnOverwriteDiscKey,kDRBurnVerifyDiscKey,kDRBurnCompletionActionKey,kDRBurnUnderrunProtectionKey,kDRBurnTestingKey,kDRSynchronousBehaviorKey,kDRBurnFailureActionKey,kDREraseTypeKey,kDRTrackLengthKey,kDRBlockSizeKey,kDRBlockTypeKey,kDRDataFormKey,kDRSessionFormatKey,kDRTrackModeKey,kDRVerificationTypeKey,kDRStatusStateKey,kDRStatusPercentCompleteKey,kDRCDTextLanguageKey,kDRCDTextCharacterCodeKey,kDRCDTextNSStringEncodingKey,kDRCDTextCFStringEncodingKey,kDRCDTextMCNISRCKey,kDRCDTextTitleKey,kDRMaxBurnSpeedKey,kDRPreGapLengthKey,kDRTrackPacketTypeKey,kDRBurnStrategyKey,kDRDeviceBurnSpeedsKey};
  for(int i=0;i<(int)(sizeof ks/sizeof *ks);i++){ id v=d[(__bridge id)ks[i]]; if(!v) continue;
    printf(" %s k%d",tag,i); if([v isKindOfClass:[NSNumber class]]) printf(" num %g bool %d",[v doubleValue], CFGetTypeID((__bridge CFTypeRef)v)==CFBooleanGetTypeID());
    else if([v isKindOfClass:[NSString class]]) printf(" str len %lu eqMount %d eqEject %d eqNone %d eqStateNone %d",(unsigned long)[v length],[v isEqual:(__bridge id)kDRBurnCompletionActionMount],[v isEqual:(__bridge id)kDRBurnCompletionActionEject],[v isEqual:(__bridge id)kDRBurnFailureActionNone],[v isEqual:(__bridge id)kDRStatusStateNone]);
    else printf(" other msf %d",[v isKindOfClass:NSClassFromString(@"DRMSF")]); printf("\n"); }
}
int main(void){ @autoreleasepool {
  CFTypeID ids[]={DRBurnGetTypeID(),DREraseGetTypeID(),DRDeviceGetTypeID(),DRTrackGetTypeID(),DRFileGetTypeID(),DRFolderGetTypeID(),DRCDTextBlockGetTypeID(),DRNotificationCenterGetTypeID(),DRTrackGetTypeID(),DRTrackGetTypeID()};
  for(int i=0;i<10;i++){int dup=0; for(int j=0;j<10;j++) if(i!=j&&ids[i]==ids[j]) dup=1; P("id %d nz %d dup %d",i,ids[i]!=0,dup);}
  CFArrayRef a=DRCopyDeviceArray(); P("devs null %d n %ld",!a,a?CFArrayGetCount(a):-1);
  P("dev bsd null %d",DRDeviceCopyDeviceForBSDName(CFSTR("disk99"))==NULL);
  DRNotificationCenterRef nc=DRNotificationCenterCreate(); P("nc %d type %d",nc!=NULL,nc&&CFGetTypeID(nc)==DRNotificationCenterGetTypeID());
  CFRunLoopSourceRef s=DRNotificationCenterCreateRunLoopSource(nc); P("src %d type %d",s!=NULL,s&&CFGetTypeID(s)==CFRunLoopSourceGetTypeID());
  T(DRNotificationCenterAddObserver(nc,(void*)1,ncb,kDRDeviceAppearedNotification,NULL)); T(DRNotificationCenterRemoveObserver(nc,(void*)1,NULL,NULL)); P("obs ok %d",1);
  /* folders and files */
  DRFolderRef f=DRFolderCreateVirtual(CFSTR("Root Name.x")); P("folder %d type %d virt %d parent0 %d children %u",f!=NULL,CFGetTypeID(f)==DRFolderGetTypeID(),DRFSObjectIsVirtual(f),DRFSObjectGetParent(f)==NULL,(unsigned)DRFolderCountChildren(f));
  CFStringRef bn=DRFSObjectCopyBaseName(f); P("base eq %d",bn&&CFEqual(bn,CFSTR("Root Name.x")));
  UInt32 e=99,x=99; UInt32 m=0; T(DRFSObjectGetFilesystemMask(f,&x,&e)); P("mask explicit %u effective %u",(unsigned)x,(unsigned)e);
  CFStringRef fss[]={kDRAllFilesystems,kDRISO9660,kDRISO9660LevelOne,kDRISO9660LevelTwo,kDRJoliet,kDRHFSPlus,kDRUDF};
  DRFileRef file=DRFileCreateVirtualWithData(CFSTR("a long file name with spaces (1).text"),"abc",3);
  P("file %d type %d virt %d parent0 %d",file!=NULL,CFGetTypeID(file)==DRFileGetTypeID(),DRFSObjectIsVirtual(file),DRFSObjectGetParent(file)==NULL);
  for(int i=0;i<7;i++){ CFStringRef sp=DRFSObjectCopySpecificName(file,fss[i]), mn=DRFSObjectCopyMangledName(file,fss[i]); CFStringRef base=CFSTR("a long file name with spaces (1).text");
    P("fs %d specific null %d len %ld eq %d | mangled null %d len %ld eq %d",i,!sp,sp?CFStringGetLength(sp):-1,sp&&CFEqual(sp,base),!mn,mn?CFStringGetLength(mn):-1,mn&&CFEqual(mn,base)); }
  CFDictionaryRef sn=DRFSObjectCopySpecificNames(file), mns=DRFSObjectCopyMangledNames(file); P("names %ld mangled %ld",sn?CFDictionaryGetCount(sn):-1,mns?CFDictionaryGetCount(mns):-1);
  CFDictionaryRef fp=DRFSObjectCopyFilesystemProperties(file,kDRAllFilesystems,false); P("fsprops %ld",fp?CFDictionaryGetCount(fp):-1);
  P("prop null %d",DRFSObjectCopyFilesystemProperty(file,kDRAllFilesystems,kDRInvisible,false)==NULL);
  T(DRFolderAddChild(f,file)); P("children %u parent %d",(unsigned)DRFolderCountChildren(f),DRFSObjectGetParent(file)==f);
  CFArrayRef ch=DRFolderCopyChildren(f); P("copychildren %ld same %d",ch?CFArrayGetCount(ch):-1,ch&&CFArrayGetCount(ch)&&CFArrayGetValueAtIndex(ch,0)==file);
  T(DRFolderRemoveChild(f,file)); P("children %u parent0 %d",(unsigned)DRFolderCountChildren(f),DRFSObjectGetParent(file)==NULL);
  T(DRFolderAddChild(f,file));
  CFURLRef ru=DRFSObjectCopyRealURL(file); P("virtual url null %d",!ru);
  mkdir("/tmp/drp",0755); mkdir("/tmp/drp/d",0755); [@"x" writeToFile:@"/tmp/drp/.hid" atomically:NO encoding:4 error:0]; [@"hello" writeToFile:@"/tmp/drp/one.txt" atomically:NO encoding:4 error:0];
  DRFolderRef rf=DRFolderCreateRealWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:@"/tmp/drp"]); P("real %d virt %d children %u",rf!=NULL,rf&&DRFSObjectIsVirtual(rf),rf?(unsigned)DRFolderCountChildren(rf):0);
  if(rf){ CFStringRef b=DRFSObjectCopyBaseName(rf); P("real base %d url %d",b&&CFEqual(b,CFSTR("drp")),DRFSObjectCopyRealURL(rf)!=NULL);
    T(DRFolderAddChild(rf,DRFolderCreateVirtual(CFSTR("v")))); P("real add children %u",(unsigned)DRFolderCountChildren(rf));
    T(DRFolderConvertRealToVirtual(rf)); P("converted virt %d children %u url0 %d",DRFSObjectIsVirtual(rf),(unsigned)DRFolderCountChildren(rf),DRFSObjectCopyRealURL(rf)==NULL); }
  P("missing real null %d",DRFolderCreateRealWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:@"/tmp/drp/nope"])==NULL);
  P("file as folder null %d",DRFolderCreateRealWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:@"/tmp/drp/one.txt"])==NULL);
  P("folder as file null %d",DRFileCreateRealWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:@"/tmp/drp"])==NULL);
  /* tracks */
  DRTrackRef tr=DRFilesystemTrackCreate(f); P("fstrack %d type %d",tr!=NULL,tr&&CFGetTypeID(tr)==DRTrackGetTypeID());
  dump("fst",DRTrackGetProperties(tr)); P("fst est %llu",(unsigned long long)DRTrackEstimateLength(tr));
  NSDictionary *tp=@{(id)kDRBlockSizeKey:@2352,(id)kDRBlockTypeKey:@0,(id)kDRDataFormKey:@0,(id)kDRSessionFormatKey:@0,(id)kDRTrackModeKey:@0,(id)kDRTrackLengthKey:@100};
  DRTrackRef t2=DRTrackCreate((__bridge CFDictionaryRef)tp,cb); P("track %d",t2!=NULL); if(t2){dump("trk",DRTrackGetProperties(t2)); P("trk est %llu",(unsigned long long)DRTrackEstimateLength(t2));}
  P("empty track null %d",DRTrackCreate((__bridge CFDictionaryRef)@{},cb)==NULL);
  P("overhead %llu %llu",(unsigned long long)DRFilesystemTrackEstimateOverhead(1000,2048,1),(unsigned long long)DRFilesystemTrackEstimateOverhead(1000,2048,8));
  /* cdtext */
  DRCDTextBlockRef c=DRCDTextBlockCreate(CFSTR("en"),kCFStringEncodingISOLatin1); P("cdt %d type %d",c!=NULL,c&&CFGetTypeID(c)==DRCDTextBlockGetTypeID());
  dump("cdp",DRCDTextBlockGetProperties(c)); CFArrayRef td=DRCDTextBlockGetTrackDictionaries(c); P("tracks %ld",td?CFArrayGetCount(td):-1);
  T(DRCDTextBlockSetValue(c,2,kDRCDTextTitleKey,CFSTR("abc"))); td=DRCDTextBlockGetTrackDictionaries(c); P("tracks %ld",td?CFArrayGetCount(td):-1);
  CFTypeRef v=NULL; T(v=DRCDTextBlockGetValue(c,2,kDRCDTextTitleKey)); P("val eq %d",v&&CFEqual(v,CFSTR("abc"))); T(v=DRCDTextBlockGetValue(c,0,kDRCDTextTitleKey)); P("val0 null %d",!v);
  T(v=DRCDTextBlockGetValue(c,50,kDRCDTextTitleKey)); P("val50 null %d",!v);
  P("flatten %u",(unsigned)DRCDTextBlockFlatten(c));
  /* burn erase */
  DRBurnRef b=DRBurnCreate(NULL); P("burn null dev %d",b!=NULL);
  if(b){ dump("bst",DRBurnCopyStatus(b)); dump("bpr",DRBurnGetProperties(b)); P("bdev0 %d",DRBurnGetDevice(b)==NULL);
    OSStatus r=0; T(r=DRBurnWriteLayout(b,tr)); P("write err %08x",(unsigned)r); dump("bst2",DRBurnCopyStatus(b)); T(DRBurnAbort(b)); dump("bst3",DRBurnCopyStatus(b));}
  DREraseRef er=DREraseCreate(NULL); P("erase null dev %d",er!=NULL); if(er){ dump("est",DREraseCopyStatus(er)); dump("epr",DREraseGetProperties(er)); OSStatus r=0; T(r=DREraseStart(er)); P("erase err %08x",(unsigned)r);}
  P("session %d",0);
  SInt32 codes[]={0,0x80020064,0x80020020,0x80020061,12345};
  for(int i=0;i<5;i++){CFStringRef z=DRCopyLocalizedStringForDiscRecordingError(codes[i]); P("errstr %d null %d len %ld",i,!z,z?CFStringGetLength(z):-1);}
  CFStringRef z=DRCopyLocalizedStringForSenseCode(2); P("sense null %d len %ld",!z,z?CFStringGetLength(z):-1);
  z=DRCopyLocalizedStringForValue(CFSTR("nonsense")); P("valstr null %d eq %d",!z,z&&CFEqual(z,CFSTR("nonsense")));
  P("speed %d",1);
  NumVersion nv=DRGetVersion(); P("version %d %d",nv.majorRev,nv.minorAndBugRev);
}}
