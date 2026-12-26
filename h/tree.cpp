// tree NAME: the expected values of the new tests, and one case per safety measure. Exit 0 if it passes.
#include "tree.h"
static uint32_t uses_depth(){return activeUses?activeUses->depth:0;}
#include <thread>
#include <semaphore>
static int failures=0;
#define CHECK(c) do{if(!(c)){printf("  failed line %d: %s\n",__LINE__,#c);++failures;}}while(0)
enum{I=1,O=2,T=4};
using S=std::vector<OAGSubgraphRef>;
std::map<std::string,std::function<void()>> cases={
{"diamond",[]{ auto s=sub(); auto top=value(s,1); auto l=sum(s,{top}), r=sum(s,{top}), b=sum(s,{l,r}), last=sum(s,{b});
  CHECK(visited(top,O)==Ids{top}); CHECK(get(last)==2); uint64_t t=OAG::graphData.transactions;
  CHECK(visited(top,O)==(Ids{top,l,r,b,last})); CHECK(visited(last,I)==(Ids{last,b,l,r,top})); CHECK(visited(l,0)==Ids{l}); CHECK(visited(l,T)==Ids{l});
  CHECK(visited(l,I|O)==(Ids{l,top,b,r,last}));
  Ids seen; CHECK(search(top,O,[&](OAGAttribute a){seen.push_back(a); return a==l;})); CHECK(seen==(Ids{top,l})); CHECK(OAG::graphData.transactions==t); CHECK(uses_depth()==0); }},
{"order",[]{ auto s=sub(); auto p=value(s,1),q=value(s,2),r=value(s,3); auto rpq=sum(s,{r,p,q}), qrp=sum(s,{q,r,p}); CHECK(get(qrp)==6); CHECK(get(rpq)==6);
  CHECK(visited(rpq,I)==(Ids{rpq,p,q,r})); CHECK(visited(p,O)==(Ids{p,qrp,rpq})); set(r,9); CHECK(get(rpq)==12); CHECK(get(qrp)==12);
  CHECK(visited(rpq,I)==(Ids{rpq,p,q,r})); CHECK(visited(p,O)==(Ids{p,qrp,rpq})); }},
{"contexts",[]{ auto a=sub(0), o=sub(1); auto src=value(a,1); auto same=sum(a,{src}), far=sum(o,{src}), back=sum(a,{far}); CHECK(get(same)==1); CHECK(get(back)==1);
  CHECK(visited(src,O)==(Ids{src,same})); CHECK(visited(src,O|T)==(Ids{src,same,far,back})); CHECK(visited(back,I)==Ids{back}); CHECK(visited(back,I|T)==(Ids{back,far,src})); }},
{"offset_indirect",[]{ auto s=sub(); auto src=value(s,1); auto part=offset(s,src); auto ind=indirect(s,src);
  CHECK(visited(ind,I)==Ids{src}); CHECK(visited(ind,O)==Ids{}); auto vp=sum(s,{part}), vi=sum(s,{ind}); CHECK(get(vp)==1); CHECK(get(vi)==1);
  CHECK(visited(src,O)==(Ids{src,vp,vi})); CHECK(visited(part,O)==(Ids{src,vp,vi})); CHECK(visited(vp,I)==(Ids{vp,src})); CHECK(visited(vi,I)==(Ids{vi,src}));
  CHECK(visited(ind,0)==Ids{}); CHECK(visited(ind,I)==Ids{src}); CHECK(visited(ind,O)==Ids{vi}); CHECK(visited(ind,I|O)==(Ids{src,vi,vp})); }},
{"orphan_indirect",[]{ auto s=sub(), t=sub(); auto src=value(t,1); auto ind=indirect(s,src); auto r=sum(s,{ind}); CHECK(get(r)==1); invalidate(t);
  CHECK(visited(r,I)==Ids{r}); CHECK(visited(ind,I|O)==Ids{r}); CHECK(visited(ind,O)==Ids{r}); CHECK(visited(src,O)==Ids{src}); }},
{"indirect_order",[]{ auto s=sub(); auto p=value(s,1),q=value(s,2); auto ind=indirect(s,p); auto r=sum(s,{q,ind}); CHECK(get(r)==3); CHECK(visited(r,I)==(Ids{r,q,p}));
  auto both=sum(s,{ind,q,p}); CHECK(get(both)==4); CHECK(visited(both,I)==(Ids{both,p,q})); }},
{"dropped",[]{ auto s=sub(); auto p=value(s,1),q=value(s,2),use=value(s,0); auto r=rule(s,[=]{return get(use)==0?get(p):get(q);}); CHECK(get(r)==1); set(use,1);
  CHECK(visited(r,I)==(Ids{r,p,use})); CHECK(get(r)==2); CHECK(visited(r,I)==(Ids{r,q,use})); CHECK(visited(p,O)==Ids{p}); }},
{"running_rule",[]{ auto s=sub(); auto src=value(s,1); static Ids seen; static int runs; runs=0; static OAGAttribute self; self=rule(s,[=]{ if(++runs==2) seen=visited(self,I); return get(src); });
  CHECK(get(self)==1); set(src,2); CHECK(get(self)==2); CHECK(seen==(Ids{self,src})); }},
// Inside a rule the invalidated are kept and searched.
{"invalidated_in_rule",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto r=sum(d,{src}); CHECK(get(r)==1); static Ids seen, from; auto out=rule(s,[=]{ invalidate(d); seen=visited(src,O); from=visited(r,I); return 1; });
  CHECK(get(out)==1); CHECK(seen==(Ids{src,r})); CHECK(from==(Ids{r,src})); CHECK(visited(src,O)==Ids{src}); }},
// What another thread holds is not searched.
{"held_elsewhere",[]{ auto s=sub(), d=sub(); auto src=value(d,1); auto r=sum(s,{src}); CHECK(get(r)==1); auto other_src=value(s,0); std::binary_semaphore holding{0}, finish{0};
  std::thread other([&]{ visited(other_src,O,[&](auto){holding.release(); finish.acquire();}); });
  holding.acquire(); CHECK(visited(src,O,[&](auto){invalidate(d);})==Ids{src}); CHECK(findAttribute(src)!=nullptr); CHECK(visited(r,I)==Ids{r}); CHECK(visited(src,O)==Ids{src}); finish.release(); other.join(); }},
// An offset invalidated while another thread holds it: gone for the search, also as a start.
{"offset_held_elsewhere",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto view=offset(d,src); auto r=sum(s,{view}); CHECK(get(r)==1); auto other_src=value(s,0); std::binary_semaphore holding{0}, finish{0};
  std::thread other([&]{ visited(other_src,O,[&](auto){holding.release(); finish.acquire();}); });
  holding.acquire(); invalidate(d); CHECK(findAttribute(view)!=nullptr); CHECK(visited(r,I)==Ids{r}); CHECK(visited(src,O)==Ids{src}); CHECK(visited(view,O)==Ids{view}); finish.release(); other.join(); }},
{"callback_outside_rule",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto r=sum(d,{src}); CHECK(get(r)==1); static Ids seen; static OAGAttribute from; static OAGSubgraphRef doomed; from=src; doomed=d;
  OAGGraphWithUpdate(src,+[](const void*){ invalidate(doomed); seen=visited(from,O); },nullptr); CHECK(seen==Ids{src}); }},
{"rule_in_destroy",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto a=sum(d,{src}), b=sum(d,{src}); get(a); get(b); static Ids seen; static int calls; static OAGAttribute from, ask; calls=0; from=src; ask=rule(s,[]{ seen=visited(from,O); return 1; });
  onDestroy=[]{ if(++calls==2) get(ask); }; invalidate(d); onDestroy=nullptr; CHECK(calls>=2); CHECK(seen==Ids{src}); }},
// Two offsets of one member share a record: it is followed while the first one read is there.
{"second_view_destroyed",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto a=offset(s,src); auto b=offset(d,src); auto r=sum(s,{a,b}); CHECK(get(r)==2); invalidate(d); CHECK(visited(r,I)==(Ids{r,src})); CHECK(visited(src,O)==(Ids{src,r})); }},
{"deferred_views",[]{ for(bool through:{false,true}){ auto s=sub(), d=sub(); auto src=value(s,1); auto view=through?indirect(d,src):offset(d,src); auto r=sum(s,{view}); CHECK(get(r)==1);
  OAGAttributesBeginDeferral(OAG::graphData); invalidate(d); CHECK(findAttribute(view)==nullptr);
  CHECK(visited(r,I)==(Ids{r,src})); CHECK(visited(src,O)==(Ids{src,r})); CHECK(visited(view,O)==(through?Ids{r}:Ids{src,r}));
  OAGAttributesEndDeferral(OAG::graphData); CHECK(visited(r,I)==Ids{r}); CHECK(visited(src,O)==Ids{src}); CHECK(visited(view,O)==Ids{view}); release(d); release(s);} }},
{"later_deferral",[]{ for(bool through:{false,true}){ auto s=sub(), d=sub(); auto src=value(s,1); auto view=through?indirect(d,src):offset(d,src); auto r=sum(s,{view}); CHECK(get(r)==1);
  OAGAttributesBeginDeferral(OAG::graphData); CHECK(OAGAttributesBeginDeferral(OAG::graphData)); invalidate(d); CHECK(OAGAttributesBeginDeferral(OAG::graphData)); CHECK(visited(r,I)==(Ids{r,src}));
  static Ids in; static OAGAttribute asked; asked=r; auto ask=rule(s,[]{ OAGAttributesEndDeferral(OAG::graphData); in=visited(asked,I); return 1; });
  CHECK(visited(r,I)==(Ids{r,src})); get(ask); CHECK(in==Ids{r});
  OAGAttributesBeginDeferral(OAG::graphData); CHECK(visited(r,I)==Ids{r}); CHECK(visited(src,O)==(Ids{src,ask}) || visited(src,O)==Ids{src}); CHECK(visited(view,O)==Ids{view}); OAGAttributesEndDeferral(OAG::graphData); release(d); release(s); } }},
// A rule that runs under a deferral searches what was destroyed in it, not what was destroyed before.
{"rule_under_deferral",[]{ auto s=sub(), d=sub(), e=sub(); auto src=value(s,1); auto a=offset(d,src), b=offset(e,src); auto x=sum(s,{a}), y=sum(s,{b}); get(x); get(y); invalidate(d); CHECK(visited(x,I)==Ids{x});
  OAGAttributesBeginDeferral(OAG::graphData); invalidate(e); static Ids fromX, fromY; static OAGAttribute ax, ay; ax=x; ay=y; auto ask=rule(s,[]{ fromX=visited(ax,I); fromY=visited(ay,I); return 1; }); get(ask); CHECK(fromX==Ids{x}); CHECK(fromY==(Ids{y,src})); OAGAttributesEndDeferral(OAG::graphData); }},
{"destroyed_source_of_offset",[]{ auto s=sub(), d=sub(); auto src=value(d,1); auto view=offset(s,src); auto r=sum(s,{view}); CHECK(get(r)==1); invalidate(d); CHECK(visited(r,I)==Ids{r}); CHECK(visited(view,O)==Ids{src}); }},
{"read_several_ways",[]{ auto s=sub(); auto src=value(s,1); auto a=offset(s,src); auto q=value(s,2); auto b=offset(s,src); auto f=sum(s,{a,q,b}), bk=sum(s,{b,q,a}), only=sum(s,{b,q}); get(f); get(bk); get(only);
  CHECK(visited(f,I)==(Ids{f,src,q})); CHECK(visited(bk,I)==(Ids{bk,src,q})); CHECK(visited(only,I)==(Ids{only,q,src})); set(q,3); get(f); get(bk); CHECK(visited(f,I)==(Ids{f,src,q})); CHECK(visited(bk,I)==(Ids{bk,src,q})); }},
// A later evaluation that reads only the later offset moves the source behind q.
{"read_key_per_evaluation",[]{ auto s=sub(); auto src=value(s,1); auto a=offset(s,src); auto q=value(s,2); auto b=offset(s,src); auto use=value(s,0);
  auto r=rule(s,[=]{ int n=get(use)==0?get(a):0; return n+get(b)+get(q); }); get(r); CHECK(visited(r,I)==(Ids{r,src,q,use})); set(use,1); get(r); CHECK(visited(r,I)==(Ids{r,q,src,use})); }},
{"leads_on",[]{ for(bool orphan:{false,true}){ auto s=sub(), d=sub(); auto src=value(d,1); auto ind=indirect(s,src); auto one=sum(s,{ind}), two=sum(s,{ind}); get(one); get(two); OAGAttribute direct=0; if(!orphan){direct=sum(s,{src}); get(direct);} else invalidate(d);
  CHECK(visited(one,I|O)==(orphan?Ids{one,two}:Ids{one,src,two,direct})); } }},
{"invalidates_next",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto r=sum(d,{src}); auto out=sum(s,{r}); CHECK(get(out)==1); CHECK(visited(src,O,[&](auto){invalidate(d);})==Ids{src}); }},
{"invalidates_self",[]{ auto s=sub(); auto src=value(s,1); auto r=sum(s,{src}); CHECK(get(r)==1); int read=0;
  CHECK(visited(src,O,[&](auto a){invalidate(s); CHECK(findAttribute(a)!=nullptr); read=get(src);})==Ids{src}); CHECK(read==1); CHECK(findAttribute(src)==nullptr); }},
// Deferred: invalidated but not destroyed is skipped like destroyed.
{"deferred",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto r=sum(d,{src}); auto out=sum(s,{r}); CHECK(get(out)==1); OAGAttributesBeginDeferral(OAG::graphData);
  const Ids all{src,r,out}; CHECK(visited(src,O,[&](auto){invalidate(d);})==all); CHECK(visited(src,O)==all); CHECK(visited(r,I)==(Ids{r,src})); CHECK(visited(r,O)==(Ids{r,out}));
  OAGAttributesEndDeferral(OAG::graphData); CHECK(visited(src,O)==Ids{src}); }},
{"invalidates_given",[]{ auto s=sub(), d=sub(); auto src=value(d,1); auto r=sum(s,{src}); CHECK(get(r)==1); CHECK(visited(src,O,[&](auto){invalidate(d);})==Ids{src}); }},
{"invalidates_given_in_rule",[]{ auto s=sub(), d=sub(); auto src=value(d,1); auto r=sum(s,{src}); CHECK(get(r)==1); static Ids seen; auto out=rule(s,[=]{ seen=visited(src,O,[&](auto){invalidate(d);}); return 1; });
  CHECK(get(out)==1); CHECK(seen==(Ids{src,r})); }},
{"deferred_given",[]{ auto s=sub(), d=sub(); auto src=value(d,1); auto r=sum(s,{src}); CHECK(get(r)==1); OAGAttributesBeginDeferral(OAG::graphData);
  CHECK(visited(src,O,[&](auto){invalidate(d);})==(Ids{src,r})); OAGAttributesEndDeferral(OAG::graphData); }},
// Invalidated by an earlier call, destroyed before the next: nothing held between the calls.
{"no_use_between_calls",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto a=sum(s,{src}), b=sum(d,{src}); auto x=value(d,0); CHECK(get(a)==1); CHECK(get(b)==1);
  CHECK(visited(src,O,[&](auto n){ if(n==src){CHECK(uses_depth()==1); invalidate(d); CHECK(findAttribute(x)!=nullptr);} else CHECK(findAttribute(x)==nullptr); })==(Ids{src,a})); }},
{"destroyed_start",[]{ auto s=sub(); auto src=value(s,1); invalidate(s); CHECK(visited(src,O)==Ids{src}); CHECK(visited(0x2,I|O)==Ids{}); CHECK(visited(0,I)==Ids{}); CHECK(visited(src+1,I)==Ids{}); CHECK(visited(4000,I)==Ids{}); }},
{"inputs_as_left",[]{ auto s=sub(); auto a=value(s,1),b=value(s,2),use=value(s,0); auto r=rule(s,[=]{return get(use)==0?get(a):get(b);}); CHECK(get(r)==1);
  CHECK(visited(r,I,[&](auto n){ if(n==r){set(use,1); CHECK(get(r)==2);} })==(Ids{r,b,use})); CHECK(visited(a,O)==Ids{a});
  OAGGraphAddInput(r,a,0,0); CHECK(visited(a,O)==(Ids{a,r})); }},
{"nested",[]{ auto s=sub(); auto src=value(s,1); auto r=sum(s,{src}); CHECK(get(r)==1); std::vector<Ids> inner; CHECK(visited(src,O,[&](auto n){inner.push_back(visited(n,I));})==(Ids{src,r})); CHECK(inner==(std::vector<Ids>{{src},{r,src}})); }},
{"chain",[]{ auto s=sub(); Ids c{value(s,1)}; for(int i=0;i<2000;++i){c.push_back(sum(s,{c.back()})); CHECK(get(c.back())==1);} CHECK(visited(c[0],O)==c); }},
{"cycle",[]{ auto a=sub(), b=sub(), x=sub(); CHECK(OAGSubgraphIsAncestor(a,a)); OAGSubgraphAddChild2(a,b,0); OAGSubgraphAddChild2(b,a,0);
  CHECK(children(a)==S{b}); CHECK(children(b)==S{a}); CHECK(OAGSubgraphGetParentCount(a)==1); CHECK(OAGSubgraphIsAncestor(a,b)); CHECK(!OAGSubgraphIsAncestor(a,x));
  auto src=value(a,1); int runs=0; auto r=rule(b,[&]{++runs; return get(src);}); CHECK(!OAGSubgraphIntersects(a,1)); OAGGraphSetFlags(r,1); CHECK(OAGSubgraphIntersects(a,1));
  OAGSubgraphUpdate(a,1); CHECK(runs==1); CHECK(!OAGSubgraphIsDirty(a,1)); invalidate(a); CHECK(a->subgraph->invalid&&b->subgraph->invalid); }},
{"self",[]{ auto a=sub(); OAGSubgraphAddChild2(a,a,0); CHECK(children(a)==S{a}); CHECK(OAGSubgraphGetParentCount(a)==1); CHECK(OAGSubgraphIsAncestor(a,a)); invalidate(a); CHECK(a->subgraph->invalid); release(a); CHECK(links.empty()); }},
{"remove_order",[]{ auto p=sub(),b=sub(),c=sub(),d=sub(),x=sub(); OAGSubgraphAddChild2(p,b,1); OAGSubgraphAddChild2(p,c,2); OAGSubgraphAddChild2(p,d,3); OAGSubgraphRemoveChild(p,b);
  CHECK(children(p)==(S{d,c})); uint8_t tag=0; OAGSubgraphGetChild(p,0,&tag); CHECK(tag==3); CHECK(OAGSubgraphGetParentCount(b)==0); OAGSubgraphAddChild2(p,b,4); CHECK(children(p)==(S{d,c,b})); OAGSubgraphRemoveChild(p,x); CHECK(children(p)==(S{d,c,b})); }},
{"other_parents",[]{ auto a=sub(),b=sub(),c=sub(),o=sub(); OAGSubgraphAddChild2(a,c,0); OAGSubgraphAddChild2(b,c,0); OAGSubgraphAddChild2(b,o,0); invalidate(a);
  CHECK(!b->subgraph->invalid); CHECK(c->subgraph->invalid); CHECK(children(b)==S{o}); CHECK(OAGSubgraphGetParentCount(a)==0); OAGSubgraphAddChild2(b,c,0); CHECK(children(b)==S{o}); invalidate(o); CHECK(children(b)==S{}); }},
{"repeated",[]{ auto p=sub(),c=sub(); OAGSubgraphAddChild2(p,c,1); OAGSubgraphAddChild2(p,c,2); CHECK(children(p)==S{c}); CHECK(OAGSubgraphGetParentCount(c)==1); invalidate(p); OAGSubgraphAddChild2(p,c,0); CHECK(children(p)==S{}); }},
{"intersects",[]{ auto p=sub(),c=sub(),x=sub(); OAGSubgraphAddChild2(p,c,0); CHECK(!OAGSubgraphIntersects(p,1)); auto v=value(c,1); CHECK(!OAGSubgraphIntersects(p,1)); OAGGraphSetFlags(v,1);
  CHECK(OAGSubgraphIntersects(p,1)&&OAGSubgraphIntersects(c,1)&&OAGSubgraphIntersects(p,3)&&!OAGSubgraphIntersects(p,2)&&!OAGSubgraphIntersects(p,0)&&!OAGSubgraphIntersects(x,1));
  OAGGraphSetFlags(v,0); CHECK(!OAGSubgraphIntersects(p,1)); OAGGraphSetFlags(v,1); OAGSubgraphRemoveChild(p,c); CHECK(!OAGSubgraphIntersects(p,1)&&OAGSubgraphIntersects(c,1)); invalidate(c); CHECK(!OAGSubgraphIntersects(c,1)); }},
{"each_once",[]{ auto a=sub(),b=sub(); OAGSubgraphAddChild2(a,b,0); OAGSubgraphAddChild2(b,a,0); OAGSubgraphAddChild2(b,b,0); auto x=value(a,1),y=value(b,2); OAGGraphSetFlags(x,4); OAGGraphSetFlags(y,4);
  static Ids seen; OAGSubgraphApply(a,4,+[](const void*,OAGAttribute n){seen.push_back(n);},nullptr); CHECK(seen==(Ids{x,y})); }},
{"release_cycle",[]{ auto a=sub(),b=sub(); OAGSubgraphAddChild2(a,b,0); OAGSubgraphAddChild2(b,a,0); OAGSubgraphAddChild2(a,a,0); static int n=0;
  for(auto*s:{a,b}) OAGSubgraphAddObserver(s,+[](const void*){++n;},nullptr); release(a); CHECK(n==2); CHECK(b->subgraph->invalid); CHECK(children(b)==S{}); CHECK(OAGSubgraphGetParentCount(b)==0); release(b); CHECK(links.empty()&&observers.empty()); }},
{"index",[]{ auto a=sub(),b=sub(); CHECK(OAGSubgraphGetIndex(a)==0); OAGSubgraphSetIndex(a,7); OAGSubgraphAddChild2(b,a,0); CHECK(OAGSubgraphGetIndex(a)==7&&OAGSubgraphGetIndex(b)==0); OAGSubgraphSetIndex(a,~0u); CHECK(OAGSubgraphGetIndex(a)==~0u); }},
// Two threads: while one is inside the predicate the other's destructions wait, between its calls they do not.
{"two_threads",[]{ auto s=sub(), d=sub(); auto src=value(s,1); auto r=sum(s,{src}); CHECK(get(r)==1); auto x=value(d,0); std::binary_semaphore holding{0}, finish{0};
  std::thread other([&]{CHECK(visited(src,O,[&](auto n){ if(n==src){holding.release(); finish.acquire();} })==(Ids{src,r}));});
  holding.acquire(); invalidate(d); CHECK(findAttribute(x)!=nullptr); finish.release(); other.join(); CHECK(findAttribute(x)==nullptr); CHECK(uses_depth()==0); }},
{"two_threads_stress",[]{ auto s=sub(); auto src=value(s,1); std::atomic<bool> stop{false};
  std::thread other([&]{ while(!stop){ for(auto a:visited(src,I|O,[&](auto n){ (void)OAGGraphGetAttributeInfo(n); })) (void)a; } });
  for(int i=0;i<1500;++i){ auto t=sub(); auto a=sum(t,{src}); auto b=sum(t,{a}); auto ind=indirect(s,b); auto c=sum(s,{ind}); get(c); invalidate(t); release(t); }
  stop=true; other.join(); CHECK(uses_depth()==0); }},
};
int main(int argc,char**argv){
    if(argc<2){for(auto&[n,f]:cases)puts(n.c_str());return 0;}
    cases.at(argv[1])(); return failures!=0;
}
