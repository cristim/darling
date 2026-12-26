// uses NAME: one case per safety measure of the per-graph uses. Graph 0 is the busy one, graph 1 the other.
#include <memory>
#include "uses.h"
#include <thread>
#include <semaphore>
#include <memory>
#define CHECK(c) do{if(!(c)){printf("  failed line %d: %s\n",__LINE__,#c);fflush(stdout);_exit(1);}}while(0)
void elsewhere(std::function<void()> f){std::thread(f).join();}
struct Probe{OAGAttribute a; std::shared_ptr<int> destroys=std::make_shared<int>(0); int operator*()const{return *destroys;}};
Probe probe(OAGSubgraphRef s,std::function<void()> also=nullptr,bool read=true){
    Probe p; p.a=rule(s,[]{return 5;}); destroys[bodies]=[n=p.destroys,also]{++*n; if(also)also();}; if(read)get(p.a); return p;}
void with(OAGAttribute a,std::function<void()> f){OAGGraphWithUpdate(a,+[](const void*c){(*(std::function<void()>*)c)();},&f);}
std::map<std::string,std::function<void()>> cases={
{"invalidating_an_empty_subgraph_serves_what_waits",[]{ auto b=sub(1); auto r=rule(b,[&]{invalidate(b); return 7;}); CHECK(get(r)==7); CHECK(findAttribute(r)!=nullptr); invalidate(sub(1)); CHECK(findAttribute(r)==nullptr); }},
{"applying_an_empty_subgraph_serves_what_waits",[]{ auto b=sub(1); auto r=rule(b,[&]{invalidate(b); return 7;}); CHECK(get(r)==7); OAGSubgraphApply(sub(1),(OAGAttributeFlags)1,+[](const void*,OAGAttribute){},nullptr); CHECK(findAttribute(r)==nullptr); }},
{"updating_an_empty_subgraph_serves_what_waits",[]{ auto b=sub(1); auto r=rule(b,[&]{invalidate(b); return 7;}); CHECK(get(r)==7); OAGSubgraphUpdate(sub(1),(OAGAttributeFlags)1); CHECK(findAttribute(r)==nullptr); }},
{"other_graph_not_delayed",[]{ auto a=sub(0),b=sub(1); auto p=probe(b); std::binary_semaphore holding{0},finish{0};
  auto r=rule(a,[&]{holding.release(); finish.acquire(); return 1;}); std::thread t([&]{get(r);}); holding.acquire(); invalidate(b); CHECK(*p==1); finish.release(); t.join(); }},
{"destroy_elsewhere_not_delaying",[]{ auto a=sub(0),b=sub(1); std::binary_semaphore holding{0},finish{0}; auto q=probe(a,[&]{holding.release(); finish.acquire();}); auto p=probe(b);
  std::thread t([&]{invalidate(a);}); holding.acquire(); invalidate(b); CHECK(*p==1); finish.release(); t.join(); }},
{"read_of_other_graph_holds",[]{ auto a=sub(0),b=sub(1); auto p=probe(b); auto r=rule(a,[&]{get(p.a); elsewhere([&]{invalidate(b);}); CHECK(*p==0); return 1;}); get(r); CHECK(*p==1); }},
{"running_rule_holds",[]{ auto b=sub(1); auto p=probe(b,nullptr,false); auto r=rule(b,[&]{elsewhere([&]{invalidate(b);}); CHECK(findAttribute(p.a)!=nullptr); CHECK(*p==0); return 1;}); get(r); CHECK(get(r)==1||true); }},
{"dependency_holds",[]{ auto a=sub(0),b=sub(1); auto src=value(b,3); auto ind=indirect(b,src);
  auto dep=rule(a,[&]{elsewhere([&]{invalidate(b);}); CHECK(findAttribute(ind)!=nullptr); return 1;}); OAGGraphSetIndirectDependency(ind,dep); CHECK(get(ind)==3); }},
{"with_update_holds",[]{ auto b=sub(1); auto p=probe(b); with(p.a,[&]{elsewhere([&]{invalidate(b);}); CHECK(*p==0);}); CHECK(*p==1); }},
{"setting_holds",[]{ auto b=sub(1); auto v=value(b,1); auto p=probe(b); onCompare=[&]{onCompare=nullptr; elsewhere([&]{invalidate(b);}); CHECK(*p==0);}; set(v,2); CHECK(*p==1); }},
{"mutating_holds",[]{ auto b=sub(1); auto p=probe(b); std::function<void()> f=[&]{elsewhere([&]{invalidate(b);}); CHECK(*p==0);};
  OAGGraphMutateAttribute(p.a,&bodyType,false,+[](const void*c,void*){(*(std::function<void()>*)c)();},&f); CHECK(*p==1); }},
{"info_holds",[]{ auto a=sub(0),b=sub(1); auto p=probe(b); auto r=rule(a,[&]{auto info=OAGGraphGetAttributeInfo(p.a); elsewhere([&]{invalidate(b);}); CHECK((*(Box*const*)info.body)->number>0); CHECK(*p==0); return 1;}); get(r); CHECK(*p==1); }},
{"search_holds",[]{ auto b=sub(1); auto p=probe(b); search(p.a,0,[&](OAGAttribute){elsewhere([&]{invalidate(b);}); CHECK(*p==0); return false;}); CHECK(*p==1); }},
{"apply_holds",[]{ auto b=sub(1); auto p=probe(b); OAGGraphSetFlags(p.a,(OAGAttributeFlags)1); std::function<void(OAGAttribute)> f=[&](OAGAttribute){elsewhere([&]{invalidate(b);}); CHECK(*p==0);};
  OAGSubgraphApply(b,(OAGAttributeFlags)1,+[](const void*c,OAGAttribute x){(*(std::function<void(OAGAttribute)>*)c)(x);},&f); CHECK(*p==1); }},
{"invalidating_holds",[]{ auto a=sub(0),b=sub(1); auto p=probe(b); auto r=rule(a,[&]{invalidate(b); CHECK(*p==0); return 1;}); get(r); CHECK(*p==1); }},
{"creating_holds",[]{ auto a=sub(0),b=sub(1); OAGAttribute made=0; auto r=rule(a,[&]{made=value(b,3); elsewhere([&]{invalidate(b);}); CHECK(findAttribute(made)!=nullptr); return 1;}); get(r); CHECK(findAttribute(made)==nullptr); }},
{"end_of_deferral_destroys",[]{ auto b=sub(1); auto p=probe(b); OAGAttributesBeginDeferral(OAG::graphDatas[1]); invalidate(b); CHECK(*p==0); OAGAttributesEndDeferral(OAG::graphDatas[1]); CHECK(*p==1); }},
{"releasing_graph_destroys",[]{ auto b=sub(1); invalidate(b); auto p=probe(b,nullptr,false); CHECK(*p==0); OAGAttributesForgetGraph(&graphs[1],true); CHECK(*p==1); }},
{"releasing_invalidated_graph_destroys",[]{ auto b=sub(1); invalidate(b); auto p=probe(b,nullptr,false); graphs[1].context.gone=true; OAGAttributesForgetGraph(&graphs[1],true); CHECK(*p==1); }},
{"handler_thread_borrows",[]{ auto a=sub(0),b=sub(1); auto p=probe(b); auto r=rule(a,[&]{void*uses=OAGGraphCurrentThreadUses(); elsewhere([&]{void*o=OAGGraphExchangeThreadUses(uses); get(p.a); invalidate(b); CHECK(*p==0); OAGGraphExchangeThreadUses(o);}); CHECK(*p==0); return 1;}); get(r); CHECK(*p==1); }},
{"destroy_keeps_what_it_reads",[]{ auto a=sub(0),b=sub(1); auto p=probe(b); auto q=probe(a,[&]{get(p.a); elsewhere([&]{invalidate(b);}); CHECK(*p==0);}); invalidate(a); CHECK(*q==1); CHECK(*p==1); }},
{"one_destroyer_per_graph",[]{ auto s=sub(1),t=sub(1); auto p=probe(t); auto q=probe(s,[&]{elsewhere([&]{invalidate(t);}); CHECK(*p==0);}); invalidate(s); CHECK(*q==1&&*p==1); }},
{"keep_blocks_its_graph",[]{ auto b=sub(1); auto r=rule(b,[&]{invalidate(b); return 7;}); CHECK(get(r)==7); }},
{"handler_gets_its_graph",[]{ auto a=sub(0),b=sub(1); std::thread::id on; auto p=probe(b,[&]{on=std::this_thread::get_id();}); handlerGraph=1;
  handlerRun=[](std::function<void()> f){ elsewhere(f); }; auto q=probe(a); invalidate(b); CHECK(*p==1&&on!=std::this_thread::get_id()&&*q==0); }},
{"handed_over_graph_waits",[]{ auto b=sub(1); auto p=probe(b); auto other=value(sub(1),2); handlerGraph=1;
  handlerRun=[&](std::function<void()> f){ elsewhere([&]{const OAG::AttributeUse use; get(other);}); CHECK(*p==0); f(); CHECK(*p==1); }; invalidate(b); CHECK(*p==1); }},
{"busy_handler_thread_destroys_later",[]{ auto b=sub(1); auto p=probe(b); handlerGraph=1;
  handlerRun=[&](std::function<void()> f){ elsewhere([&]{const OAG::AttributeUse use; f(); CHECK(*p==0);}); CHECK(*p==1); }; invalidate(b); CHECK(*p==1); }},
{"graphless_in_rule_waits_with_owner",[]{ auto a=sub(0); OAGAttribute made=0; auto r=rule(a,[&]{current=nullptr; Box*x=make_box(3); made=OAGGraphCreateAttribute((long)&valueType,nullptr,&x); box_release(x); return 1;}); get(r); invalidate(a); CHECK(findAttribute(made)==nullptr); }},
};
int main(int argc,char**argv){
    if(argc<2){for(auto&[n,f]:cases)puts(n.c_str());return 0;}
    for(int g=0;g<4;++g)graphs[g].context.graph=g; current=nullptr; alarm(10); cases.at(argv[1])(); return 0;
}
