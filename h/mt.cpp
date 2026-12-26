// mt FIRST LAST THREADS: each thread works on its own graph, reads constants of the other graphs inside its rules,
// invalidates their subgraphs, and every pointer a rule got must stay readable until the rule ends.
#define TREE
#include "stub.h"
#include <thread>
#include <mutex>
#include <sys/wait.h>
#include <sys/prctl.h>
using OAGUniqueID=uint64_t; using OAGObserverID=long;
inline OAGUniqueID OAGMakeUniqueID(){static std::atomic<uint64_t> n{1000};return ++n;}
inline OAGGraphRef OAGGraphContextGetGraph(void*c){return (OAGGraphRef)c;}
extern "C" void*swift_retain(void*p){return p;}
extern "C" void swift_release(void*){}
#include "attr_cur.inc"
#include "defer.inc"
void OAGSubgraphAddChild2(OAGSubgraphRef,OAGSubgraphRef,uint8_t);
void OAGSubgraphUpdate(OAGSubgraphRef,OAGAttributeFlags);
#include "sub.inc"
const OAG::swift::metadata valueType{}, bodyType{};
constexpr int N=4, SUBS=6, TYPES=1<<12;
OAGGraphStorage graphs[N];
thread_local OAGSubgraphRef current=nullptr;
std::function<int()> updates[TYPES]; std::atomic<long> nextType{1};
extern "C" const void *OAGSwiftRuleValueMetadata(long){return &valueType;}
extern "C" const void *OAGSwiftRuleBodyMetadata(long){return &bodyType;}
extern "C" uint32_t OAGSwiftRuleFlags(long){return 0;}
extern "C" void OAGSwiftRetainRuleType(long){}
extern "C" void OAGSwiftReleaseRuleType(long){}
OAGSubgraphRef OAGSubgraphGetCurrent(){return current;}
thread_local int handlerGraph=-1; void on_other(std::function<void()> f);
extern "C" const void *OAGSwiftMainThreadHandlerGraph(){return handlerGraph<0?nullptr:&graphs[handlerGraph];}
extern "C" void OAGSwiftRunOnMainThread(void (*f)(const void *), const void *c){on_other([=]{f(c);});}
extern "C" void OAGSwiftUpdateRule(long i, void *, OAGAttribute a){ int v=0; if(handlerGraph>=0){ void*u=OAGGraphCurrentThreadUses(); on_other([&]{void*o=OAGGraphExchangeThreadUses(u); const void*sg=nullptr; OAGAttribute p=OAGGraphExchangeUpdatingAttribute(a,&sg); v=updates[i/2](); OAGGraphExchangeUpdatingAttribute(p,&sg); OAGGraphExchangeThreadUses(o);}); } else v=updates[i/2](); Box*b=make_box(v); OAGGraphSetOutputValue(&b,&valueType); box_release(b);}
extern "C" void OAGSwiftDestroyBody(long i, void *body){ if((*(Box**)body)->number%3==0) updates[i/2+TYPES/2](); }
void released_value(Box*b){box_release(b);}
void OAG::Graph::Context::notify_invalidation(uint32_t){}
OAGSubgraphRef sub(int g){
    auto*s=new OAGSubgraphStorage{new StubSubgraph{false,&graphs[g]}};
    pthread_mutex_lock(&linksLock); links[s].graph=&OAG::graphDatas[g]; links[s].contextID=g+1; ++OAG::graphDatas[g].subgraphs; pthread_mutex_unlock(&linksLock);
    return s;
}
void release(OAGSubgraphRef s){
    invalidate_subtree(s); OAGAttributesForgetSubgraph(s);
    pthread_mutex_lock(&linksLock); links.erase(s); pthread_mutex_unlock(&linksLock);
    delete s->subgraph; delete s;
}
// Constants of each graph, read from everywhere; their values never change.
std::atomic<OAGSubgraphRef> shared_[N][SUBS]; std::atomic<OAGAttribute> published[N][16];
std::mutex madeLock; std::vector<OAGSubgraphRef> made;
struct Rng{uint64_t s; int operator()(int n){s^=s<<13;s^=s>>7;s^=s<<17;return int(s%n);}};
thread_local Rng R{1}; thread_local int me=0, depth=0;
OAGAttribute value(OAGSubgraphRef s,int n){auto*o=current;current=s;Box*b=make_box(n);auto a=OAGGraphCreateAttribute((long)&valueType,nullptr,&b);box_release(b);current=o;return a;}
OAGAttribute rule(OAGSubgraphRef s,std::function<int()> f,std::function<void()> destroy){
    const long n=nextType++; if(n>=TYPES/2){puts("BUG types");_exit(2);}
    updates[n]=f; updates[n+TYPES/2]=[destroy]{destroy();return 0;};
    auto*o=current;current=s; Box*b=make_box(int(n)); auto a=OAGGraphCreateAttribute(2*n+1,&b,nullptr); box_release(b); current=o; return a;}
const void* weak(OAGAttribute a){return OAGAttributeReadValue(a,0,&valueType,true).value;}
// Reads through the pointer: the storage lasts while the graph is held, also if a rule replaces its value.
int number(const void*v){ if(!v) return -1; pthread_mutex_lock(&attributeLock); Box*const box=*(Box*const*)v; const int n=box==(Box*)(uintptr_t)0x10?1:box->number; pthread_mutex_unlock(&attributeLock); if(n<0){puts("BUG freed value read");fflush(stdout);_exit(3);} return n;}
void invalidate(OAGSubgraphRef s){OAGSubgraphInvalidate(s);}
OAGSubgraphRef fresh(int g){auto*s=sub(g); std::lock_guard<std::mutex> l(madeLock); made.push_back(s); return s;}
void publish(int g,OAGSubgraphRef s){
    const OAGAttribute v=value(s,7+R(100));
    published[g][R(16)]=v;
    published[g][R(16)]=rule(s,[v]{return number(weak(v))+1;},[]{});
}
OAGAttribute any(){return published[R(N)][R(16)];}
thread_local std::vector<OAGSubgraphRef> own; thread_local std::vector<OAGAttribute> mine;
void step();
void on_other(std::function<void()> f){ auto o=own; auto m=mine; const int id=me,d=depth; const uint64_t s=R.s; std::thread([&]{own=o;mine=m;me=id;depth=d;R.s=s*31+7;f();}).join(); }
struct Mk{int k;};
// What a rule or a destroy() does: take pointers, do more, then read them.
int body(){
    if(own.empty()) return 1;
    const void*held[3]; for(auto&h:held) h=weak(R(3)&&!mine.empty()?mine[R(mine.size())]:any());
    // Only what this thread alone writes may change under its feet.
    for(auto&h:held) number(h);
    const void*kept[3]; OAGAttribute ids[3]; for(int i=0;i<3;++i){ids[i]=any(); kept[i]=weak(ids[i]);}
    if(depth<2){++depth; for(int i=R(3);i>0;--i) step(); --depth;}
    std::this_thread::yield();
    int sum=0; for(auto*k:kept) sum+=number(k)>0;
    return sum;
}
void step(){
    auto pick=[&]{return own[R(own.size())];};
    switch(R(19)){
    case 0: publish(me,shared_[me][R(SUBS)]); break;
    case 1: { const int g=R(4)?me:R(N), k=R(SUBS); auto*s=shared_[g][k].load(); if(R(2)){invalidate(s); if(g==me){auto*n=fresh(me); publish(me,n); shared_[me][k]=n;}} } break;
    case 2: if(nextType<TYPES/2-64){ mine.push_back(rule(pick(),[]{return body();},[]{ if(depth<2){++depth; body(); --depth;} })); } break;
    case 3: mine.push_back(value(pick(),R(100))); break;
    case 4: if(depth==0&&!mine.empty()) number(weak(mine[R(mine.size())])); else weak(mine.empty()?any():mine[R(mine.size())]); break;
    case 5: { auto*o=current; current=pick(); const OAGAttribute a=any(); if(weak(a)||true){ const OAGAttribute r=R(2)?OAGGraphCreateIndirectAttribute2(a,8):OAGGraphCreateOffsetAttribute2(a,0,8); if(r!=0x2){ const OAG::AttributeUse use; number(weak(r)); } } current=o; } break;
    case 6: if(depth<2){ auto*s=pick(); if(R(3)==0){invalidate(s); if(R(2)){auto*n=fresh(me); for(auto&o:own) if(o==s) o=n;}} else invalidate(pick()); } break;
    case 7: { const OAG::AttributeUse use; if(!mine.empty()){ const void*b=weak(mine[R(mine.size())]); if(depth<2){++depth; step(); --depth;} number(b); } } break;
    case 8: OAGSubgraphUpdate(pick(),0xff); break;
    case 9: if(R(2)) OAGAttributesBeginDeferral(OAG::graphDatas[me]); else OAGAttributesEndDeferral(OAG::graphDatas[me]); break;
    case 10: { const OAG::AttributeUse use; const void*k=weak(any()); std::this_thread::yield(); number(k); } break;
    case 12: if(depth<2){ ++depth; OAGGraphSearch(R(2)&&!mine.empty()?mine[R(mine.size())]:any(),R(8),+[](const void*,OAGAttribute x)->const bool{const void*v=weak(x); if(R(4)==0) step(); number(v); return R(6)==0;},nullptr); --depth; } break;
    case 13: if(!mine.empty()&&depth<2){ ++depth; OAGGraphMutateAttribute(mine[R(mine.size())],&bodyType,R(2),+[](const void*,void*b){ const int n=(*(Box**)b)->number; step(); if((*(Box**)b)->number!=n||n<0){puts("BUG body");fflush(stdout);_exit(7);} },nullptr); --depth; } break;
    case 14: if(!mine.empty()) OAGGraphInvalidateValue(mine[R(mine.size())]); break;
    case 15: if(!mine.empty()){ const OAG::AttributeUse use; const OAGAttribute a=mine[R(mine.size())]; if(weak(a)){ const auto i=OAGGraphGetAttributeInfo(a); if(depth<2){++depth;step();--depth;} if(i.type&&!i.type->value_id){puts("BUG info");fflush(stdout);_exit(8);} } } break;
    case 16: if(!mine.empty()) OAGGraphSetIndirectAttribute(mine[R(mine.size())],any()); break;
    case 17: handlerGraph=handlerGraph<0&&R(3)==0?me:-1; break;
    case 18: if(!mine.empty()&&nextType<TYPES/2-64){ const OAG::AttributeUse use; const OAGAttribute o=mine[R(mine.size())]; if(weak(o)&&cache_subgraph(o)){ Box*b=make_box(R(4)*3+1); OAGChangedValueFlags fl; OAGGraphReadCachedAttributeIfExists(0,&bodyType,&b,&valueType,0,o,&fl); box_release(b);} } break;
    case 11: if(!mine.empty()) OAGGraphSetFlags(mine[R(mine.size())],0xff); break;
    }
}
static uint32_t uses_depth(){return activeUses?activeUses->depth:0;}
void worker(int id,uint64_t seed){
    me=id; R.s=seed*7919+id+1; current=nullptr;

    for(int i=0;i<3;++i) own.push_back(fresh(me));
    for(int i=0;i<150;++i) step();
    handlerGraph=-1; OAGAttributesEndDeferral(OAG::graphDatas[me]);
    if(uses_depth()||ownUses.count||ownUses.more){puts("BUG uses left");fflush(stdout);_exit(9);}
}
void run(uint64_t seed,int threads){
    for(int g=0;g<N;++g) graphs[g].context.graph=g;
    R.s=seed+5;
    for(int g=0;g<N;++g) for(int k=0;k<SUBS;++k){auto*s=fresh(g); publish(g,s); publish(g,s); shared_[g][k]=s;}
    std::vector<std::thread> pool; for(int i=0;i<threads;++i) pool.emplace_back(worker,i,seed);
    for(auto&t:pool) t.join();
    for(int g=0;g<N;++g) OAGAttributesEndDeferral(OAG::graphDatas[g]);
    for(auto*s:made) invalidate(s);
    for(auto*s:made) release(s);
    // One more use of each graph serves what was left for one.
    for(int g=0;g<N;++g){ const OAG::AttributeUse use; pthread_mutex_lock(&attributeLock); hold_locked(&OAG::graphDatas[g].destruction); pthread_mutex_unlock(&attributeLock); }
    for(int g=0;g<N;++g){ auto&q=OAG::graphDatas[g].destruction; if(q.holds||q.destroying||q.handingOver){puts("BUG queue busy");fflush(stdout);_exit(10);} }
    for(auto*e=attributes;e;e=e->next) if(e->subgraphInvalid||e->ownerSubgraph){printf("BUG attribute %u left, pending %d\n",e->id,e->queue->pending);fflush(stdout);_exit(4);}
}
int main(int argc,char**argv){
    const uint64_t first=atoll(argv[1]),last=atoll(argv[2]); const int threads=argc>3?atoi(argv[3]):getenv("THREADS")?atoi(getenv("THREADS")):2;
    int bad=0;
    for(uint64_t seed=first;seed<last;++seed){
        fflush(stdout); const pid_t pid=fork();
        if(pid==0){prctl(PR_SET_PTRACER,PR_SET_PTRACER_ANY,0,0,0); alarm(getenv("NOALARM")?0:20); run(seed,threads); fflush(stdout); _exit(0);}
        int status=0; waitpid(pid,&status,0);
        if(!WIFEXITED(status)||WEXITSTATUS(status)){++bad; if(bad<6) printf("BAD seed %llu status %d/%d\n",(unsigned long long)seed,WIFEXITED(status)?WEXITSTATUS(status):-1,WIFSIGNALED(status)?WTERMSIG(status):0);}
    }
    printf("programs %llu bad %d\n",(unsigned long long)(last-first),bad); return bad!=0;
}
