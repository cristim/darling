// rev NAME: reviewer's cases. Graph 0 and 1; build against 16a5429 (do_) and the final code (dn).
#include <memory>
#include <thread>
#include <semaphore>
#include "uses.h"
#define CHECK(c) do{if(!(c)){printf("  failed line %d: %s\n",__LINE__,#c);fflush(stdout);_exit(1);}}while(0)
void elsewhere(std::function<void()> f){std::thread(f).join();}
struct Mk{std::function<void()> during; std::function<int()> f;};
int cached(OAGAttribute owner,int key,std::function<int()> f,std::function<void()> during=nullptr){
  Mk m{during,f}; Box*b=make_box(key); OAGChangedValueFlags fl=0;
  const void*v=OAGGraphReadCachedAttribute(0,&bodyType,&b,&valueType,0,owner,&fl,+[](const void*c,void*)->long{auto*m=(Mk*)c; if(m->during){auto d=m->during;m->during=nullptr;d();} long t=2*(nextType++)+1; updates[t]=m->f; return t;},&m);
  box_release(b); return (*(Box*const*)v)->number;}
void forget(int g){OAGSubgraphsForgetGraph(g+1); OAGAttributesForgetGraph(&graphs[g],true); OAGAttributesEndDeferral(OAG::graphDatas[g]);}
void anyUse(){auto s=sub(2); auto a=rule(s,[]{return 1;}); get(a); invalidate(s);}
OAGAttribute destroyRule(OAGSubgraphRef s,int*n){auto a=rule(s,[]{return 5;}); destroys[bodies]=[n]{++*n;}; return a;}
// One rule holds four graphs, more than fit without the list on the heap.
void many(){ static bool done=false; if(done)return; done=true; auto a=sub(0),b=sub(1),c=sub(2),d=sub(3); int n=0; auto x=destroyRule(b,&n),y=destroyRule(c,&n),z=destroyRule(d,&n); get(x); get(y); get(z);
  auto r=rule(a,[&]{ get(x); get(y); get(z); CHECK(activeUses->count==4&&activeUses->more); elsewhere([&]{invalidate(b); invalidate(c); invalidate(d);}); CHECK(n==0); CHECK(get(x)==5&&get(y)==5&&get(z)==5); return 1;});
  CHECK(get(r)==1); CHECK(n==3); CHECK(ownUses.count==0&&!ownUses.more); for(int g=0;g<4;++g)CHECK(OAG::graphDatas[g].destruction.holds==0); }
std::map<std::string,std::function<void()>> cases={
{"thread_exit",[]{ static pthread_key_t key; pthread_key_create(&key,[](void*p){invalidate((OAGSubgraphRef)p);}); int n=0; auto a=sub(0),b=sub(1); auto d=destroyRule(b,&n); get(d);
  auto r=rule(a,[]{return 1;}); elsewhere([&]{pthread_setspecific(key,b); get(r);}); CHECK(n==1); }},
{"cached_owner_of_other_graph",[]{ auto a=sub(0),b=sub(1); auto o=value(b,3); auto r=rule(a,[&]{return cached(o,1,[]{return 2;},[&]{elsewhere([&]{invalidate(b);});});}); CHECK(get(r)==2); }},
{"offset_left_on_release",[]{ auto b=sub(1); auto src=value(b,1); auto c=sub(1); invalidate(c); auto o=offset(c,src); CHECK(findAttribute(o)); forget(1); anyUse(); CHECK(findAttribute(o)==nullptr); }},
{"made_after_graph_release",[]{ auto b=sub(1); forget(1); invalidate(b); int n=0; auto a=destroyRule(b,&n); anyUse(); CHECK(n==1); CHECK(findAttribute(a)==nullptr); }},
{"left_value_freed_under_rule",[]{ auto a=sub(0),b=sub(1); auto p=rule(b,[]{return 5;}); get(p); auto r=rule(a,[&]{elsewhere([&]{invalidate(b);}); const void*v=OAGGraphGetValue(p,0,&valueType).value; elsewhere([&]{forget(1);}); CHECK((*(Box*const*)v)->number==5); return 1;}); get(r); }},
{"other_graph_goes_while_kept",[]{ auto a=sub(0),b=sub(1); int n=0; auto d=destroyRule(b,&n); get(d); auto r=rule(a,[&]{invalidate(a); invalidate(b); return 7;}); CHECK(get(r)==7); printf("  destroys of the other graph at the end of the read: %d\n",n); }},
{"weak_check_then_read",[]{ auto a=sub(0),b=sub(1); auto p=rule(b,[]{return 5;}); auto r=rule(a,[&]{ CHECK(OAGAttributeExists(p)); elsewhere([&]{invalidate(b);}); return get(p);}); CHECK(get(r)==5); }},
{"read_of_evaluated",[]{ auto a=sub(0),b=sub(1); auto p=rule(b,[]{return 5;}); get(p); auto r=rule(a,[&]{ elsewhere([&]{invalidate(b);}); return get(p);}); CHECK(get(r)==5); }},
{"input_of_last_run",[]{ auto a=sub(0),b=sub(1); auto in=value(a,1); auto src=value(b,1); auto p=rule(b,[&]{return get(src);}); bool go=false; auto r=rule(a,[&]{int x=get(in); if(go){elsewhere([&]{OAGGraphInvalidateValue(p); invalidate(b);});} return x+get(p);}); CHECK(get(r)==2); go=true; set(in,2); CHECK(get(r)==3); }},
{"two_cached_by_equality",[]{ auto s=sub(0); auto o=value(s,0); cached(o,5,[]{return 1;}); int n=0; onCompare=[&]{ if(++n==2) cached(o,1,[]{return 2;}); }; CHECK(cached(o,1,[]{return 2;})==2); onCompare=nullptr; printf("  cached: %zu, wanted 2\n",cachedAttributes.size()); CHECK(cachedAttributes.size()==2); }},
{"many_graphs",[]{ many(); }},
{"many_graphs_at_thread_exit",[]{ static pthread_key_t key; pthread_key_create(&key,[](void*){ many(); }); auto a=sub(0); auto o=rule(a,[]{return 1;}); elsewhere([&]{pthread_setspecific(key,&key); get(o);}); }},
};
int main(int c,char**v){ if(c<2){for(auto&[n,f]:cases)puts(n.c_str());return 0;} for(int g=0;g<4;++g)graphs[g].context.graph=g; alarm(20); cases.at(v[1])(); return 0;}
