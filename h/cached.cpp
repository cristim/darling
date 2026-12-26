// directed NAME: one C++ port of a test per safety measure. Exit 0 if it passes.
#include "stub.h"
#include <thread>
#include <semaphore>
#include "attr.inc"
#include "defer.inc"
static uint32_t uses_depth(){return activeUses?activeUses->depth:0;}
static void tick(OAG::Graph&g){ const OAG::AttributeUse use; pthread_mutex_lock(&attributeLock); hold_locked(&g.destruction); pthread_mutex_unlock(&attributeLock); }
namespace {
const OAG::swift::metadata valueType{}, bodyType{};
OAGGraphStorage graphs[1];
OAGSubgraphRef current=nullptr;
const OAG::swift::metadata otherType{};
std::map<long,const OAG::swift::metadata*> typeBody; std::map<long,std::function<int()>> updates; std::map<int,std::function<void()>> destroys; long nextType=1;
std::map<int,std::function<void()>> deinits; std::function<void(uint32_t)> onInvalidation;
bool handler=false; std::function<void()> handlerFirst; int handlerEntries=0;
int failures=0;
}
#define CHECK(c) do{if(!(c)){printf("  failed line %d: %s\n",__LINE__,#c);++failures;}}while(0)
extern "C" const void *OAGSwiftRuleValueMetadata(long){return &valueType;}
extern "C" const void *OAGSwiftRuleBodyMetadata(long i){return typeBody.count(i)?typeBody[i]:&bodyType;}
std::set<long> externals; std::function<void()> retainHook;
extern "C" uint32_t OAGSwiftRuleFlags(long i){return externals.count(i)?OAGAttributeTypeFlagsExternal:0;}
extern "C" void OAGSwiftRetainRuleType(long){if(retainHook){auto f=retainHook;f();}}
extern "C" void OAGSwiftReleaseRuleType(long){}
OAGSubgraphRef OAGSubgraphGetCurrent(){return current;}
OAGGraphRef OAGSubgraphFindGraph(OAGSubgraphRef s,OAG::Graph**data){*data=&OAG::graphData; return s->graphReleased?nullptr:&graphs[0];}
OAGGraphRef OAGSubgraphGetGraph(OAGSubgraphRef s){OAG::Graph*d; return OAGSubgraphFindGraph(s,&d);}
bool OAGSubgraphIsInvalidated(OAGSubgraphRef s){return s->invalid;}
extern "C" const void *OAGSwiftMainThreadHandlerGraph(){return handler?&graphs[0]:nullptr;}
extern "C" void OAGSwiftUpdateRule(long i, void *, OAGAttribute){const int v=updates[i](); Box*b=make_box(v); OAGGraphSetOutputValue(&b,&valueType); box_release(b);}
extern "C" void OAGSwiftDestroyBody(long i, void *body){const int key=(*(Box**)body)->number; if(destroys.count(key))destroys[key]();}
extern "C" void OAGSwiftRunOnMainThread(void (*f)(const void *), const void *c){++handlerEntries; CHECK(handlerEntries<3); if(handlerEntries<3&&handlerFirst)handlerFirst(); f(c);}
void released_value(Box*b){const bool last=b->refs==1; const int n=b->number; box_release(b); if(last&&deinits.count(n)){auto f=deinits[n];deinits.erase(n);f();}}
void OAG::Graph::Context::notify_invalidation(uint32_t a){ if(onInvalidation) onInvalidation(a); }
namespace {
OAGSubgraphRef sub(){return new OAGSubgraphStorage;}
void invalidate(OAGSubgraphRef s){const OAG::AttributeUse use; s->invalid=true; OAGAttributesInvalidateSubgraphs({s});}
OAGAttribute value(OAGSubgraphRef s,int n){auto*o=current;current=s;Box*b=make_box(n);auto a=OAGGraphCreateAttribute((long)&valueType,nullptr,&b);box_release(b);current=o;return a;}
int bodies=1000;
OAGAttribute rule(OAGSubgraphRef s,std::function<int()> f,std::function<void()> destroy=nullptr){
    auto*o=current;current=s; long t=2*(nextType++)+1; updates[t]=f; Box*b=make_box(++bodies); if(destroy)destroys[bodies]=destroy;
    auto a=OAGGraphCreateAttribute(t,&b,nullptr); box_release(b); current=o; return a;}
int get(OAGAttribute a){auto v=OAGGraphGetValue(a,0,&valueType); return v.value?(*(Box*const*)v.value)->number:-1;}
void set(OAGAttribute a,int n){Box*b=make_box(n);OAGGraphSetValue(a,&b,&valueType);box_release(b);}
bool exists(OAGAttribute a){return OAGAttributeExists(a);}
OAGAttribute indirect(OAGSubgraphRef s,OAGAttribute a){auto*o=current;current=s;auto r=OAGGraphCreateIndirectAttribute2(a,8);current=o;return r;}
OAGAttribute offset(OAGSubgraphRef s,OAGAttribute a){auto*o=current;current=s;auto r=OAGGraphCreateOffsetAttribute2(a,0,8);current=o;return r;}

OAGAttribute upd(OAGAttribute a){return a;}
// cached reads: the body is a box with `key`; the rule made for it runs `f`.
int made=0;
struct Make{const OAG::swift::metadata*type; std::function<int()> f; std::function<void()> during;};
long makeIndex(const void*c,void*){auto*m=(Make*)c; if(m->during){auto d=m->during; m->during=nullptr; d();} long t=2*(nextType++)+1; updates[t]=m->f; typeBody[t]=m->type; ++made; return t;}
int cached(OAGAttribute owner,int key,std::function<int()> f,int hash=0,uint32_t options=0,const OAG::swift::metadata*type=&bodyType,std::function<void()> during=nullptr,const void**pointer=nullptr){
    Make m{type,f,during}; Box*b=make_box(key); OAGChangedValueFlags fl=0;
    const void*v=OAGGraphReadCachedAttribute(hash,type,&b,&valueType,options,owner,&fl,makeIndex,&m); box_release(b); if(pointer)*pointer=v; return (*(Box*const*)v)->number;}
int ifExists(OAGAttribute owner,int key,int hash=0,const OAG::swift::metadata*type=&bodyType){
    Box*b=make_box(key); OAGChangedValueFlags fl=0; const void*v=OAGGraphReadCachedAttributeIfExists(hash,type,&b,&valueType,0,owner,&fl); box_release(b); return v?(*(Box*const*)v)->number:-1;}
std::function<int()> returns(int n){return [n]{return n;};}
size_t nodes(){return OAG::graphData.nodes;}
void apply(OAGSubgraphRef s,std::function<void()> f){auto*o=current;current=s;f();current=o;}
std::map<std::string,std::function<void()>> cases={
{"released_value_waits_with_its_owner",[]{ auto a=sub(); OAGAttribute o=0; auto r=rule(a,[&]{current=nullptr; o=value(nullptr,3); return 1;}); get(r); current=nullptr;
  std::binary_semaphore holding{0},finish{0}; std::thread holder([&]{const OAG::AttributeUse use; pthread_mutex_lock(&attributeLock); hold_locked(&OAG::graphData.destruction); pthread_mutex_unlock(&attributeLock); holding.release(); finish.acquire();});
  holding.acquire(); invalidate(a); OAGAttributesForgetSubgraph(a); CHECK(findAttribute(o)!=nullptr); CHECK(cached(o,1,returns(2))==2); finish.release(); holder.join(); CHECK(attributes==nullptr);}},
{"two_threads",[]{ std::binary_semaphore holding{0}, finish{0}; auto a=sub(), b=sub(); auto o=value(b,0); CHECK(cached(o,1,returns(2))==2);
  int destroys=0; std::thread::id ranOn; const auto mine=std::this_thread::get_id(); auto r=rule(a,returns(1),[&]{++destroys; ranOn=std::this_thread::get_id();}); get(r);
  onCompare=[&]{onCompare=nullptr; holding.release(); finish.acquire();};
  std::thread other([&]{CHECK(cached(o,1,returns(2))==2);}); holding.acquire(); invalidate(a); CHECK(destroys==1&&ranOn==mine); finish.release(); other.join(); }},
{"external_owner",[]{ auto s=sub(); auto in=value(s,1); externals.insert(2*nextType+1); auto o=rule(s,returns(0)); set(o,0); auto r=rule(s,[&]{return cached(o,1,[&]{return get(in)*2;});}); CHECK(get(r)==2); set(in,3); CHECK(get(r)==6);}},
{"hidden_own_read",[]{ auto s=sub(); auto in=value(s,1); OAGAttribute r=0; r=rule(s,[&]{int v; OAG::Graph::cur|=1; v=cached(r,1,[&]{return get(in)*2;}); OAG::Graph::cur&=~1ul; return v;}); CHECK(get(r)==2); set(in,3); CHECK(!(OAGGraphGetValueState(r)&OAGValueStateDirty));}},
{"callback_no_current",[]{ auto s=sub(); auto r=rule(s,returns(1)); get(r); OAGGraphWithUpdate(r,+[](const void*){CHECK(cache_subgraph(0x2)==nullptr);},nullptr);}},
{"shares",[]{ auto s=sub(),child=sub(); auto o=value(s,0),o2=value(s,0),co=value(child,0); auto n=nodes();
  CHECK(ifExists(o,1)==-1); CHECK(cached(o,1,returns(2))==2); CHECK(cached(o,1,returns(9))==2); CHECK(cached(o2,1,returns(9))==2); CHECK(nodes()==n+1);
  CHECK(cached(o,2,returns(4))==4); CHECK(cached(o,1,returns(7),0,0,&otherType)==7); CHECK(ifExists(co,1)==-1); CHECK(cached(co,1,returns(8))==8);
  invalidate(child); CHECK(ifExists(o,1)==2); apply(s,[&]{CHECK(ifExists(0x2,1)==2);}); CHECK(cachedAttributes.size()==3); invalidate(s); CHECK(cachedAttributes.empty()); CHECK(uses_depth()==0);}},
{"invalid_owner",[]{ OAG::mayLoseOwner=true; auto s=sub(),c=sub(); auto o=value(c,0); invalidate(c); current=s; CHECK(ifExists(o,1)==-1); CHECK(ifExists(0x2,1)==-1); cached(o,1,returns(2)); CHECK(false);}},
{"no_current",[]{ OAG::mayLoseOwner=true; CHECK(ifExists(0x2,1)==-1); cached(0x2,1,returns(2)); CHECK(false);}},
{"dead_under_deferral",[]{ auto s=sub(); auto o=value(s,0); cached(o,1,returns(2)); OAGAttributesBeginDeferral(OAG::graphData); invalidate(s); CHECK(exists(o)); CHECK(ifExists(o,1)==2); CHECK(cached(o,2,returns(4))==4); CHECK(ifExists(o,2)==4); OAGAttributesEndDeferral(OAG::graphData); CHECK(!exists(o)); CHECK(cachedAttributes.empty()); CHECK(ifExists(o,1)==-1);}},
{"marked_subgraph",[]{ auto s=sub(); auto o=value(s,0); cached(o,1,returns(2)); s->invalid=true; CHECK(ifExists(o,1)==2); apply(s,[]{CHECK(ifExists(0x2,1)==2);});}},
{"invalidated_by_equality",[]{ auto s=sub(); auto o=value(s,0); cached(o,1,returns(2)); onCompare=[&]{onCompare=nullptr; invalidate(s);}; CHECK(ifExists(o,1)==-1); CHECK(!exists(o));}},
{"invalidated_by_equality_read",[]{ OAG::mayLoseOwner=true; auto s=sub(); auto o=value(s,0); cached(o,1,returns(2)); onCompare=[&]{onCompare=nullptr; invalidate(s);}; cached(o,1,returns(2)); CHECK(false);}},
{"no_use_held",[]{ auto s=sub(),t=sub(); auto o=value(s,0); auto a=value(t,0); cached(o,1,returns(2)); bool ran=false; onCompare=[&]{onCompare=nullptr; ran=true; invalidate(t); CHECK(!exists(a));}; CHECK(cached(o,1,returns(2))==2); CHECK(ran);}},
{"body_gone_in_equality",[]{ auto s=sub(); auto o=value(s,0); cached(o,1,returns(2)); onCompare=[&]{onCompare=nullptr; invalidate(s);}; CHECK(ifExists(o,1)==-1);}},
{"makes_itself_while_making",[]{ auto s=sub(); auto o=value(s,0); auto n=nodes(); CHECK(cached(o,1,returns(2),0,0,&bodyType,[&]{cached(o,1,returns(2));})==2); CHECK(nodes()==n+1); CHECK(cachedAttributes.size()==1);}},
{"invalidated_while_making",[]{ OAG::mayLoseOwner=true; auto s=sub(); auto o=value(s,0); cached(o,1,returns(2),0,0,&bodyType,[&]{invalidate(s);}); CHECK(false);}},
{"marked_while_making",[]{ auto s=sub(); auto o=value(s,0); OAGAttributesBeginUse(); CHECK(cached(o,1,returns(2),0,0,&bodyType,[&]{invalidate(s);})==2); CHECK(ifExists(o,1)==2); OAGAttributesEndUse(0x2); CHECK(!exists(o)); CHECK(cachedAttributes.empty());}},
{"reads_itself",[]{ OAG::mayLoseOwner=true; auto s=sub(); auto o=value(s,0); cached(o,1,[&]{CHECK(ifExists(o,1)==-1); return cached(o,1,returns(2));}); CHECK(false);}},
{"reads_itself_later",[]{ auto s=sub(); auto o=value(s,0),in=value(s,1); std::function<int()> f=[&]{int x=get(in); int old=ifExists(o,1); return x+(old<0?0:old);}; CHECK(cached(o,1,f)==1); set(in,2); CHECK(cached(o,1,f)==3);}},
{"destroy_reads",[]{ auto s=sub(),t=sub(); auto o=value(s,0),p=value(t,0); cached(o,1,returns(2)); int seen=0; auto r=rule(s,returns(1),[&]{seen=cached(p,1,returns(9))+ifExists(o,1);}); get(r); invalidate(s); CHECK(seen==11); CHECK(cachedAttributes.size()==1);}},
{"owned_by_owner_not_rule",[]{ auto s=sub(),t=sub(); auto o=value(s,0); auto in=value(s,1); int runs=0; auto r=rule(t,[&]{int v=0; ++runs; v=cached(o,1,[&]{return get(in)*2;}); return v;}); apply(s,[&]{CHECK(get(r)==2);}); invalidate(t); CHECK(ifExists(o,1)==2);}},
{"nil_owner_in_rule",[]{ auto s=sub(),t=sub(); auto in=value(s,1); auto r=rule(s,[&]{return cached(0x2,1,[&]{return get(in)*2;});}); apply(t,[&]{CHECK(get(r)==2);}); auto o=value(s,0); CHECK(ifExists(o,1)==2); set(in,3); CHECK(get(r)==6);}},
{"reader_depends",[]{ auto s=sub(); auto o=value(s,0),in=value(s,1); int runs=0; auto r=rule(s,[&]{++runs; return cached(o,1,[&]{return get(in)%2;});}); get(r); set(in,3); CHECK(get(r)==1); CHECK(runs==2);}},
{"rule_owner",[]{ auto s=sub(); auto in=value(s,1); int owners=0,readers=0; auto o=rule(s,[&]{return ++owners;}); auto r=rule(s,[&]{++readers; return cached(o,1,[&]{return get(in)*2;});}); get(o); CHECK(get(r)==2); set(in,3); CHECK(get(o)==1); CHECK(get(r)==6); CHECK(readers==2);}},
{"rule_owner_outside",[]{ auto s=sub(); auto in=value(s,1); int owners=0; auto o=rule(s,[&]{return ++owners;}); get(o); CHECK(cached(o,1,[&]{return get(in)*2;})==2); set(in,3); CHECK(!(OAGGraphGetValueState(o)&OAGValueStateDirty)); CHECK(get(o)==1);}},
{"owner_gone_reader_clean",[]{ auto s=sub(),t=sub(); auto o=value(t,0); auto r=rule(s,[&]{return cached(o,1,returns(2));}); get(r); invalidate(t); CHECK(!(OAGGraphGetValueState(r)&OAGValueStateDirty)); CHECK(get(r)==2);}},
{"released",[]{ auto s=sub(); auto o=value(s,0); const void*p=nullptr; cached(o,1,returns(2),0,0,&bodyType,nullptr,&p); invalidate(s); CHECK((*(Box*const*)p)->number==2);}},
{"uncounted",[]{ auto s=sub(); auto o=value(s,0),in=value(s,1); auto r=rule(s,[&]{return cached(o,1,[&]{return get(in);},0,1);}); uint64_t u=OAG::graphData.updates; get(r); CHECK(OAG::graphData.updates-u==2); set(in,2); get(r); CHECK(OAG::graphData.updates-u==3); set(in,3); CHECK(cached(o,1,returns(0),0,1)==3); CHECK(OAG::graphData.updates-u==4);}},
{"many",[]{ auto s=sub(); auto o=value(s,0); for(int i=0;i<200;++i)cached(o,i,returns(i),i); int compares=0; onCompare=[&]{++compares;}; for(int i=0;i<200;++i)CHECK(ifExists(o,i,i)==i); CHECK(compares==200);}},
{"table_leak",[]{ auto s=sub(); auto o=value(s,0); retainHook=[&]{retainHook=nullptr; invalidate(s);}; OAGAttributesBeginUse(); cached(o,1,returns(2)); OAGAttributesEndUse(0x2); CHECK(cachedAttributes.empty()); CHECK(!exists(o)); s->invalid=false; auto o2=value(s,0); CHECK(ifExists(o2,1)==-1);}},
{"P_existing",[]{ auto s=sub(),c=sub(); auto o=value(c,0); cached(o,1,returns(2)); int seen=0; auto r=rule(s,[&]{invalidate(c); seen=cached(o,1,returns(9)); return 0;}); get(r); CHECK(seen==2); CHECK(!exists(o)); CHECK(cachedAttributes.empty());}},
{"P_new_key",[]{ auto s=sub(),c=sub(); auto o=value(c,0); int seen=0; auto r=rule(s,[&]{invalidate(c); seen=cached(o,1,returns(9)); seen+=ifExists(o,1); return 0;}); get(r); CHECK(seen==18); CHECK(!exists(o)); CHECK(cachedAttributes.empty()); CHECK(nodes()==1);}},
{"P_subgraph_freed",[]{ auto s=sub(),c=sub(); auto o=value(c,0); cached(o,1,returns(2)); auto r=rule(s,[&]{invalidate(c); OAGAttributesForgetSubgraph(c); CHECK(cachedAttributes.empty()); CHECK(ifExists(o,1)==-1); return 0;}); get(r); c->invalid=false; auto o2=value(c,0); CHECK(ifExists(o2,1)==-1);}},
{"P_nil_owner_destroyed_in_equality",[]{ auto s=sub(); apply(s,[&]{ cached(0x2,1,returns(2)); onCompare=[&]{onCompare=nullptr; invalidate(s);}; CHECK(cached(0x2,1,returns(9))==9);}); }},
{"P_destroy_reads_own",[]{ auto s=sub(); OAGAttribute o=value(s,0); int seen=0; auto r=rule(s,returns(1),[&]{seen=cached(o,1,returns(9));}); get(r); invalidate(s); CHECK(seen==9); CHECK(cachedAttributes.empty()); CHECK(nodes()==0);}},
{"offset_owner_own",[]{ auto a=sub(),b=sub(); auto o=value(b,0); auto part=offset(a,o); auto other=value(a,0); CHECK(cached(part,1,returns(2))==2); CHECK(ifExists(o,1)==-1); CHECK(ifExists(other,1)==2); invalidate(b); CHECK(ifExists(part,1)==2); CHECK(cached(part,3,returns(4))==4); invalidate(a); CHECK(cachedAttributes.empty());}},
{"offset_own_subgraph_gone",[]{ OAG::mayLoseOwner=true; auto s=sub(),t=sub(); auto o=value(s,0); auto off=offset(t,o); invalidate(t); cached(off,1,returns(2)); CHECK(false);}},
{"released_while_making",[]{ auto s=sub(); auto o=value(s,0); retainHook=[&]{retainHook=nullptr; invalidate(s); OAGAttributesForgetSubgraph(s);}; OAGAttributesBeginUse(); CHECK(cached(o,1,returns(2))==2); CHECK(cachedAttributes.empty()); CHECK(nodes()==2); OAGAttributesEndUse(0x2); CHECK(nodes()==0);}},
{"released_in_rule",[]{ auto s=sub(),c=sub(); auto o=value(c,0); CHECK(cached(o,1,returns(2))==2); int runs=0,seen=0; auto r=rule(s,[&]{invalidate(c); OAGAttributesForgetSubgraph(c); CHECK(ifExists(o,1)==-1); auto f=[&]{++runs; CHECK(cached(0x2,2,returns(5))==5); CHECK(cachedAttributes.empty()); return 2;}; seen=cached(o,1,f)*10+cached(o,1,f); CHECK(cachedAttributes.empty()); CHECK(nodes()==7); return 0;}); get(r); CHECK(seen==22); CHECK(runs==2); CHECK(nodes()==1);}},
{"released_own_subgraph",[]{ auto s=sub(); int seen=0; auto r=rule(s,[&]{invalidate(s); OAGAttributesForgetSubgraph(s); seen=cached(0x2,1,returns(2))+cached(0x2,1,returns(2)); CHECK(cachedAttributes.empty()); return 7;}); current=nullptr; CHECK(get(r)==7); CHECK(seen==4); tick(OAG::graphData); CHECK(nodes()==0);}},
{"released_under_deferral",[]{ auto s=sub(); auto o=value(s,0); OAGAttributesBeginDeferral(OAG::graphData); invalidate(s); OAGAttributesForgetSubgraph(s); CHECK(cached(o,1,returns(2))==2); CHECK(cached(o,1,returns(3))==3); CHECK(cachedAttributes.empty()); CHECK(nodes()==3); OAGAttributesEndDeferral(OAG::graphData); CHECK(nodes()==0);}},
{"released_by_equality",[]{ auto s=sub(); auto o=value(s,0); cached(o,1,returns(2)); onCompare=[&]{onCompare=nullptr; invalidate(s); OAGAttributesForgetSubgraph(s);}; OAGAttributesBeginUse(); CHECK(cached(o,1,returns(9))==2); CHECK(cachedAttributes.empty()); OAGAttributesEndUse(0x2); CHECK(nodes()==0);}},
{"owner_never_in_subgraph",[]{ OAG::mayLoseOwner=true; auto o=value(nullptr,0); cached(o,1,returns(2)); CHECK(false);}},
{"released_nested",[]{ auto s=sub(); auto o=value(s,0); int seen=0; auto r=rule(s,[&]{invalidate(s); OAGAttributesForgetSubgraph(s); seen=cached(o,1,[&]{return cached(0x2,2,returns(5));}); CHECK(cachedAttributes.empty()); return 7;}); current=nullptr; CHECK(get(r)==7); CHECK(seen==5); tick(OAG::graphData); CHECK(nodes()==0);}},
{"swift_current_invalidated",[]{ auto s=sub(),c=sub(); auto in=value(s,1); int runs=0; auto f=[&]{++runs; return get(in)*2;}; apply(c,[&]{CHECK(cached(0x2,1,f)==2); invalidate(c); CHECK(nodes()==1); CHECK(ifExists(0x2,1)==-1); CHECK(cached(0x2,1,f)==2);}); CHECK(runs==2); CHECK(nodes()<=2); tick(OAG::graphData); CHECK(nodes()==1);}},
{"swift_released_in_rule",[]{ auto s=sub(),c=sub(); auto in=value(s,1); auto o=value(c,0); int runs=0; auto f=[&]{++runs; return get(in)*2;}; CHECK(cached(o,1,f)==2); int a=0,b=0,c1=0,added=0; auto r=rule(s,[&]{invalidate(c); OAGAttributesForgetSubgraph(c); a=ifExists(o,1); b=cached(o,1,f); int n=nodes(); c1=cached(o,1,f); added=nodes()-n; return 0;}); CHECK(get(r)==0); CHECK(a==-1&&b==2&&c1==2); CHECK(added==1); CHECK(runs==3); tick(OAG::graphData); CHECK(nodes()==2);}},
{"offset_without_subgraph",[]{ auto s=sub(); auto o=value(s,0); auto off=offset(nullptr,offset(nullptr,o)); CHECK(cached(off,1,returns(2))==2); CHECK(ifExists(o,1)==2); invalidate(s); CHECK(cachedAttributes.empty()); CHECK(nodes()==0);}},
{"released_offset_owner",[]{ auto s=sub(),t=sub(); auto o=value(s,0); auto off=offset(t,o); size_t added=0; auto r=rule(s,[&]{invalidate(t); OAGAttributesForgetSubgraph(t); size_t n=nodes(); for(int i=0;i<5;++i) cached(off,1,returns(2)); added=nodes()-n; return 0;}); uint64_t u=OAG::graphData.updates; get(r); CHECK(added==5); CHECK(OAG::graphData.updates-u==6); OAGAttributesForgetGraph(&graphs[0],true); CHECK(leftValues.empty());}},
};
}
int main(int argc,char**argv){
    if(argc<2){for(auto&[n,f]:cases)puts(n.c_str());return 0;}
    current=nullptr; cases.at(argv[1])(); return failures!=0;
}
