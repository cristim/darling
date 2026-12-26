// The real attribute and tree code of the worktree over stubs, for tree.cpp (directed) and treefuzz.cpp.
#define TREE
#include "stub.h"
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
OAGGraphStorage graphs[4];
thread_local OAGSubgraphRef current=nullptr;
std::map<long,std::function<int()>> updates; std::map<int,std::function<void()>> destroys; long nextType=1;
std::function<void()> onDestroy;
extern "C" const void *OAGSwiftRuleValueMetadata(long){return &valueType;}
extern "C" const void *OAGSwiftRuleBodyMetadata(long){return &bodyType;}
extern "C" uint32_t OAGSwiftRuleFlags(long){return 0;}
extern "C" void OAGSwiftRetainRuleType(long){}
extern "C" void OAGSwiftReleaseRuleType(long){}
OAGSubgraphRef OAGSubgraphGetCurrent(){return current;}
thread_local int handlerGraph=-1; std::function<void(std::function<void()>)> handlerRun=[](std::function<void()> f){f();};
extern "C" const void *OAGSwiftMainThreadHandlerGraph(){return handlerGraph<0?nullptr:&graphs[handlerGraph];}
extern "C" void OAGSwiftRunOnMainThread(void (*f)(const void *), const void *c){handlerRun([&]{f(c);});}
extern "C" void OAGSwiftUpdateRule(long i, void *, OAGAttribute){const int v=updates[i](); Box*b=make_box(v); OAGGraphSetOutputValue(&b,&valueType); box_release(b);}
extern "C" void OAGSwiftDestroyBody(long, void *body){const int key=(*(Box**)body)->number; if(destroys.count(key))destroys[key](); if(onDestroy)onDestroy();}
void released_value(Box*b){box_release(b);}
void OAG::Graph::Context::notify_invalidation(uint32_t){}
OAGSubgraphRef sub(int context=0){
    auto*s=new OAGSubgraphStorage{new StubSubgraph{false,&graphs[context]}};
    pthread_mutex_lock(&linksLock); graphs[context].context.graph=context; links[s].graph=&OAG::graphDatas[context]; links[s].contextID=context+1; ++OAG::graphDatas[context].subgraphs; pthread_mutex_unlock(&linksLock);
    return s;
}
// What dealloc does.
void release(OAGSubgraphRef s){
    invalidate_subtree(s); OAGAttributesForgetSubgraph(s);
    pthread_mutex_lock(&linksLock); links.erase(s); pthread_mutex_unlock(&linksLock);
    delete s->subgraph; delete s;
}
void invalidate(OAGSubgraphRef s){OAGSubgraphInvalidate(s);}
OAGAttribute value(OAGSubgraphRef s,int n){auto*o=current;current=s;Box*b=make_box(n);auto a=OAGGraphCreateAttribute((long)&valueType,nullptr,&b);box_release(b);current=o;return a;}
int bodies=1000;
OAGAttribute rule(OAGSubgraphRef s,std::function<int()> f){
    auto*o=current;current=s; long t=2*(nextType++)+1; updates[t]=f; Box*b=make_box(++bodies);
    auto a=OAGGraphCreateAttribute(t,&b,nullptr); box_release(b); current=o; return a;}
int get(OAGAttribute a){auto v=OAGGraphGetValue(a,0,&valueType); return v.value?(*(Box*const*)v.value)->number:-1;}
void set(OAGAttribute a,int n){Box*b=make_box(n);OAGGraphSetValue(a,&b,&valueType);box_release(b);}
OAGAttribute indirect(OAGSubgraphRef s,OAGAttribute a){auto*o=current;current=s;auto r=OAGGraphCreateIndirectAttribute2(a,8);current=o;return r;}
OAGAttribute offset(OAGSubgraphRef s,OAGAttribute a){auto*o=current;current=s;auto r=OAGGraphCreateOffsetAttribute2(a,0,8);current=o;return r;}
OAGAttribute sum(OAGSubgraphRef s,std::vector<OAGAttribute> in){return rule(s,[in]{int n=0;for(auto a:in)n+=get(a);return n;});}
using Ids=std::vector<OAGAttribute>;
bool search(OAGAttribute a,uint32_t options,std::function<bool(OAGAttribute)> body){
    return OAGGraphSearch(a,options,+[](const void*c,OAGAttribute x)->const bool{return (*(std::function<bool(OAGAttribute)>*)c)(x);},&body);
}
Ids visited(OAGAttribute a,uint32_t options,std::function<void(OAGAttribute)> act=nullptr){
    Ids r; search(a,options,[&](OAGAttribute x){r.push_back(x); if(act)act(x); return false;}); return r;
}
std::vector<OAGSubgraphRef> children(OAGSubgraphRef s){std::vector<OAGSubgraphRef> r; for(uint32_t i=0;i<OAGSubgraphGetChildCount(s);++i)r.push_back(OAGSubgraphGetChild(s,i,nullptr)); return r;}
