// fuzz SEED0 SEED1: random programs that create, link, read, change and invalidate. Each seed runs in one process state.
#include "stub.h"
#include "attr.inc"
#include "defer.inc"
#include <unistd.h>
#include <random>
#include <sys/wait.h>
#include <sanitizer/lsan_interface.h>

static uint32_t uses_depth(){return activeUses?activeUses->depth:0;}
static void tick(OAG::Graph&g){ const OAG::AttributeUse use; pthread_mutex_lock(&attributeLock); hold_locked(&g.destruction); pthread_mutex_unlock(&attributeLock); }
namespace {
std::mt19937 rng;
int R(int n){return n<=0?0:(int)(rng()%n);}
const OAG::swift::metadata valueType{}, bodyType{};
OAGGraphStorage graphStorage; bool graphGone=false;
std::vector<OAGSubgraphRef> subgraphs; // live handles
std::vector<OAGSubgraphRef> dead;
OAGSubgraphRef current=nullptr;
std::vector<OAGAttribute> ids;  // everything ever made
std::map<long,int> typeRefs;    // rule type index -> references
long nextType=1;
struct Read{OAGAttribute a;int value;bool weak;bool ok;bool midrun=false;};
struct RuleState{std::vector<Read> reads;bool dirtyRun=false;bool judged=false;int runs=0;};
std::map<OAGAttribute,RuleState> rules;
std::set<OAGAttribute> indirects, externals, offsets;
int now_of(OAGAttribute a); int depth=0; std::vector<bool> defers;
struct Saw{uint64_t update=0; int value=0, prev=0; bool has=false, hasPrev=false;};
std::map<std::pair<OAGAttribute,OAGAttribute>,Saw> saw; int steps=0; std::vector<bool*> running; bool handler=false; int handlerMode=0; bool verbose=false; bool creating=true;
}
extern "C" const void *OAGSwiftRuleValueMetadata(long){return &valueType;}
extern "C" const void *OAGSwiftRuleBodyMetadata(long){return &bodyType;}
extern "C" uint32_t OAGSwiftRuleFlags(long){return 0;}
extern "C" void OAGSwiftRetainRuleType(long i){++typeRefs[i];}
extern "C" void OAGSwiftReleaseRuleType(long i){if(--typeRefs[i]<0){puts("BUG rule type over-released");abort();}}
OAGSubgraphRef OAGSubgraphGetCurrent(){return current;}
static OAG::Graph secondGraph;
OAGGraphRef OAGSubgraphFindGraph(OAGSubgraphRef s,OAG::Graph**data){*data=(s->id&1)?&secondGraph:&OAG::graphData; return s->graphReleased?nullptr:&graphStorage;}
OAGGraphRef OAGSubgraphGetGraph(OAGSubgraphRef s){OAG::Graph*d; return OAGSubgraphFindGraph(s,&d);}
bool OAGSubgraphIsInvalidated(OAGSubgraphRef s){return s->invalid;}
extern "C" const void *OAGSwiftMainThreadHandlerGraph(){return handler&&!graphGone?&graphStorage:nullptr;}

namespace {
bool readable(OAGAttribute a){
    pthread_mutex_lock(&attributeLock);
    const OAGAttribute s=find_source_locked(a).first;
    auto *src=findAttribute(s);
    const bool ok = src ? !(src->selfDestroyed&&!src->hasValue) : leftValues.count(s)!=0 && leftValues.at(s).parent==0x2;
    pthread_mutex_unlock(&attributeLock);
    return ok;
}
OAGAttribute pick(){return ids.empty()?0x2:ids[R(ids.size())];}
OAGAttribute pick_below(OAGAttribute limit){
    for(int i=0;i<8;++i){OAGAttribute a=pick(); if(a!=0x2&&a<limit) return a;}
    return 0x2;
}
void invalidate_subgraph(OAGSubgraphRef s){
    if(getenv("NOINV")&&creating) return;
    const OAG::AttributeUse use;
    std::vector<OAGSubgraphRef> pending{s},doomed;
    while(!pending.empty()){auto*n=pending.back();pending.pop_back();if(n->invalid)continue;n->invalid=true;doomed.push_back(n);for(auto*c:n->children)pending.push_back(c);}
    OAGAttributesInvalidateSubgraphs(doomed);
}
void release_subgraph(OAGSubgraphRef s){
    if(getenv("NOINV")&&creating) return;
    invalidate_subgraph(s);
    OAGAttributesForgetSubgraph(s);
    for(auto*o:subgraphs) o->children.erase(std::remove(o->children.begin(),o->children.end(),s),o->children.end());
    for(auto*o:dead) o->children.erase(std::remove(o->children.begin(),o->children.end(),s),o->children.end());
    s->id=-1; dead.push_back(s);   // freed at the end: the adopt and forget paths must not need it
}
OAGSubgraphRef new_subgraph(){auto*s=new OAGSubgraphStorage;s->graphReleased=graphGone;s->id=(int)subgraphs.size();subgraphs.push_back(s);return s;}
OAGSubgraphRef some_subgraph(){
    std::vector<OAGSubgraphRef> live; for(auto*s:subgraphs) if(s->id>=0) live.push_back(s);
    if(live.empty()||R(6)==0){ if(subgraphs.size()<12){auto*n=new_subgraph(); if(!live.empty()&&R(3)==0) live[R(live.size())]->children.push_back(n); return n;} }
    return live.empty()?nullptr:live[R(live.size())];
}
bool dependency_pending(OAGAttribute a){
    pthread_mutex_lock(&attributeLock);
    bool pending=false;
    for(OAGAttribute i=a;i!=0x2;i=parent_of_locked(i).first){
        auto*e=findAttribute(i);
        if(e&&e->storage==nullptr&&e->dependency!=0x2){auto*d=findAttribute(e->dependency); if(d&&is_stale_locked(d)) pending=true;}
    }
    pthread_mutex_unlock(&attributeLock);
    return pending;
}
int read_attribute(OAGAttribute a, OAGAttribute recorderOverride, bool weak, bool &ok){
    ok=false;
    if(dependency_pending(a)){ if(recorderOverride!=0x2) return -7; weak=true; }
    if(!weak && !readable(a)) return -7;
    pthread_mutex_lock(&attributeLock); const auto before=find_source_locked(a); pthread_mutex_unlock(&attributeLock);
    const OAGValue v = recorderOverride==0x2 ? OAGAttributeReadValue(a,0,&valueType,weak)
        : OAGGraphGetInputValue(recorderOverride,a,0,&valueType);
    if(v.value==nullptr) return -5;
    Box*b=*(Box*const*)v.value;
    if(b->number<0){puts("BUG dead box");abort();}
    const OAGAttribute rec=recorderOverride==0x2?updatingAttribute:recorderOverride;
    {
        pthread_mutex_lock(&attributeLock);
        // By the key of the record: a destroyed offset or indirect attribute shares that of what it read through.
        const ReadKey key=read_key(a);
        const auto src=find_source_locked(a);
        if(src!=before) saw.erase({rec,src.first});
        auto*e=findAttribute(rec); auto*x=findAttribute(src.first);
        if(src==before&&rec!=src.first&&key.size==kWhole&&key.offset==0&&src.second==0&&e&&e->updating&&x&&!x->subgraphInvalid){
            auto&s=saw[{rec,find_source_locked(a).first}]; if(s.update!=e->update){s.hasPrev=s.has; s.prev=s.value; s.update=e->update;}
            if(getenv("T"))printf("SAW rec %u upd %llu a %u src %u v %d flags %d gen %llu\n",rec,(unsigned long long)e->update,a,src.first,b->number,(int)v.flags,(unsigned long long)x->generation); if(s.hasPrev&&s.prev!=b->number&&!(v.flags&1)){printf("MISSED rule %u read %u as %d after %d without the flag\n",rec,a,b->number,s.prev);fflush(stdout);_exit(3);}
            s.has=true; s.value=b->number;
        }
        pthread_mutex_unlock(&attributeLock);
    }
    ok=true; return b->number;
}
OAGAttribute make_input(){Box*b=make_box(R(5));OAGAttribute a=OAGGraphCreateAttribute((long)&valueType,nullptr,&b);box_release(b);ids.push_back(a);return a;}
OAGAttribute make_rule(){
    long t=2*(nextType++)+1; typeRefs[t]=1;
    Box*b=make_box(R(5)); Box*init=R(8)==0?make_box(99):nullptr;
    OAGAttribute a=OAGGraphCreateAttribute(t,&b,init?&init:nullptr); box_release(b); if(init)box_release(init);
    OAGSwiftReleaseRuleType(t);
    ids.push_back(a); rules[a]; return a;
}
void make_something(){
    if(!creating||ids.size()>40) return;
    switch(R(6)){
    case 0: make_input(); break;
    case 1: case 2: make_rule(); break;
    case 3: {OAGAttribute s=pick(); if(s!=0x2){OAGAttribute a=OAGGraphCreateOffsetAttribute2(s,0,8); if(a!=0x2){ids.push_back(a);offsets.insert(a);}}} break;
    default: {OAGAttribute s=pick(); if(s!=0x2){OAGAttribute a=OAGGraphCreateIndirectAttribute2(s,8); if(a!=0x2){ids.push_back(a);indirects.insert(a);}}} break;
    }
}
void chaos(bool inRule);
}
void released_value(Box*b){
    const bool last=b->refs==1; const int n=b->number;
    box_release(b);
    // A deinitializer that uses the graph.
    if(last && creating && depth<3 && steps<400 && R(12)==0){++depth; if(verbose)printf(" deinit of %d\n",n); chaos(false); --depth;}
}
void OAG::Graph::Context::notify_invalidation(uint32_t a){ if(depth<3&&R(5)==0){++depth; (void)OAGAttributeExists(a); chaos(false); --depth;} }

extern "C" void OAGSwiftUpdateRule(long, void *body, OAGAttribute attribute){
    ++steps;
    const int constant=(*(Box**)body)->number;
    std::vector<Read> reads; bool dirty=false; running.push_back(&dirty);
    int sum=constant;
    const int n=steps>300?0:R(4);
    // the same rule reads the same inputs while they are there
    std::vector<OAGAttribute> wanted;
    auto &state=rules[attribute];
    for(const auto &r:state.reads) if(R(4)!=0) wanted.push_back(r.a);
    for(int i=0;i<n;++i){OAGAttribute a=pick_below(attribute); if(a!=0x2) wanted.push_back(a);}
    if(wanted.size()>4) wanted.resize(4);
    for(OAGAttribute a:wanted){
        const bool weak=R(5)==0;
        bool ok; const int v=read_attribute(a,0x2,weak,ok);
        reads.push_back({a,v,weak,ok});
        sum+=v;
        if(depth<3&&creating&&R(14)==0){++depth; chaos(true); dirty=true; --depth;}
    }
    if(R(9)==0){bool c=OAGGraphAnyInputsChanged(nullptr,0); (void)c;}
    Box*out=make_box((sum%1000+1000)%1000);
    OAGGraphSetOutputValue(&out,&valueType); box_release(out);
    // the body is still ours after everything the run did
    if((*(Box**)body)->number!=constant){puts("BUG body changed under the rule");abort();}
    running.pop_back(); auto &after=rules[attribute];
    for(auto &r:reads) if(r.ok){const int n=now_of(r.a); if(n!=-9&&n!=r.value) r.midrun=true;}
    after.reads=reads; after.dirtyRun=dirty; after.judged=true; ++after.runs;
}
extern "C" void OAGSwiftDestroyBody(long, void *body){
    const int constant=(*(Box**)body)->number;
    if(depth<3&&steps<400&&R(3)==0){
        ++depth; chaos(false); --depth;
    }
    if((*(Box**)body)->number!=constant){puts("BUG body changed under destroy");abort();}
}
extern "C" void OAGSwiftRunOnMainThread(void (*function)(const void *), const void *context){
    // Uses the graph first, then runs the body or not.
    if(depth<3&&R(4)==0){++depth; chaos(false); --depth;}
    if(R(5)!=0) function(context);
}

namespace {
void chaos(bool inRule){
    for(bool*d:running)*d=true;
    ++steps; if(steps>500||graphGone&&R(2)) return;
    const OAGSubgraphRef saved=current; const void *savedUpdating=nullptr; bool applied=false;
    if(R(2)){ if(auto*s=some_subgraph()){current=s; if(R(2)){savedUpdating=OAGGraphExchangeUpdatingSubgraph(nullptr); applied=true;}} }
    const int ops=1+R(3);
    for(int i=0;i<ops;++i){
        const int op=R(25); static const char*off=getenv("OFF"); if(off){char k[8];snprintf(k,8,",%d,",op); if(strstr(off,k)) continue;}
        if(verbose)printf(" %*sop %d depth %d rule %d\n",depth*2,"",op,depth,(int)inRule);
        switch(op){
        case 0: case 1: make_something(); break;
        case 2: { OAGAttribute a=pick(); bool ok; if(a!=0x2) read_attribute(a,0x2,R(4)==0,ok);} break;
        case 3: { if(auto*s=some_subgraph()) if(R(2)) invalidate_subgraph(s);} break;
        case 4: { if(auto*s=some_subgraph()) if(R(3)==0&&s!=current&&s!=saved){release_subgraph(s);} } break;
        case 5: case 6: { OAGAttribute a=pick(); if(a==0x2) break;
            pthread_mutex_lock(&attributeLock);
            const auto*src=resolve_locked(a); const bool settable=src&&(src->ruleIndex==0);
            pthread_mutex_unlock(&attributeLock);
            if(settable){Box*b=make_box(R(5)); OAGGraphSetValue(a,&b,&valueType); box_release(b);} } break;
        case 7: { if(!indirects.empty()){auto it=indirects.begin();std::advance(it,R(indirects.size()));
            OAGAttribute s=R(4)==0?0x2:pick_below(*it); OAGGraphSetIndirectAttribute(*it,s);} } break;
        case 8: { if(!indirects.empty()){auto it=indirects.begin();std::advance(it,R(indirects.size()));
            OAGAttribute d=pick_below(*it); if(rules.count(d)) OAGGraphSetIndirectDependency(*it,d);} } break;
        case 9: { OAGAttribute a=pick(); if(a!=0x2) OAGGraphInvalidateValue(a);} break;
        case 10: { if(!rules.empty()){auto it=rules.begin();std::advance(it,R(rules.size())); OAGAttribute in=pick_below(it->first); if(in!=0x2) OAGGraphAddInput(it->first,in,0,0);} } break;
        case 11: { if(!rules.empty()){auto it=rules.begin();std::advance(it,R(rules.size()));
            OAGGraphMutateAttribute(it->first,&bodyType,R(2),+[](const void*,void*body){
                const int before=(*(Box**)body)->number; if(depth<3){++depth; chaos(false); --depth;}
                if((*(Box**)body)->number!=before){puts("BUG body destroyed inside mutate");abort();}},nullptr);} } break;
        case 12: { OAGAttribute a=pick(); if(a!=0x2){ (void)OAGGraphHasValue(a); (void)OAGGraphGetValueState(a); (void)OAGGraphGetAttributeGraph(a);(void)OAGGraphGetAttributeSubgraph2(a);(void)OAGAttributeExists(a);} } break;
        case 13: { OAGAttribute a=pick(); if(a!=0x2&&readable(a)) OAGGraphUpdateValue(a);} break;
        case 14: { const OAG::AttributeUse use; auto list=OAGAttributesOfSubgraphs(std::vector<OAGSubgraphRef>(subgraphs.begin(),subgraphs.end()),1,R(2));
            for(auto a:list){ if(R(3)==0&&readable(a)) OAGGraphUpdateValue(a); } } break;
        case 15: { OAGAttribute a=pick(); if(a!=0x2) OAGGraphSetFlags(a,1);} break;
        case 16: handler=!handler; break;
        case 17: { if(!rules.empty()&&!offsets.empty()){auto it=rules.begin();std::advance(it,R(rules.size()));auto o=offsets.begin();std::advance(o,R(offsets.size()));
                  if(*o<it->first&&readable(*o)){bool ok; read_attribute(*o,it->first,false,ok);} } } break;
        case 20: case 21: { OAGAttribute a=pick(); if(a!=0x2&&depth<3&&!graphGone){
            static OAGAttribute target; target=a;
            ++depth; OAGGraphWithUpdate(a,+[](const void*context){
                const OAGAttribute a=(OAGAttribute)(uintptr_t)context;
                for(int i=R(3);i>0;--i){OAGAttribute in=pick_below(a); if(in!=0x2){bool ok; read_attribute(in,0x2,R(4)==0,ok);}}
                if(R(3)==0){const bool c=OAGGraphAnyInputsChanged(nullptr,0);(void)c;}
                if(R(2)) chaos(false);
                if(R(4)==0){Box*b=make_box(R(5)); OAGGraphSetOutputValue(&b,&valueType); box_release(b);}
            },(const void*)(uintptr_t)a); --depth; } } break;
        case 22: if(!graphGone&&R(3)==0) (R(2)?secondGraph:OAG::graphData).value_mark_all(); break;
        case 23: if(creating&&R(2)) OAGAttributesBeginDeferral(R(2)?secondGraph:OAG::graphData); break;
        case 24: OAGAttributesEndDeferral(R(2)?secondGraph:OAG::graphData); break;
        default: { if(!rules.empty()){auto it=rules.begin();std::advance(it,R(rules.size())); bool ok; read_attribute(it->first,0x2,false,ok);} } break;
        }
    }
    if(applied) OAGGraphExchangeUpdatingSubgraph(savedUpdating);
    current=saved;
}

// A rule that is up to date holds the values that what it read in its latest run has now.
int now_of(OAGAttribute a){
    pthread_mutex_lock(&attributeLock);
    auto*src=resolve_locked(a); const OAGAttribute s=find_source_locked(a).first; int now=-9;
    if(src){ if(src->hasValue&&!is_stale_locked(src)) now=(*(Box**)src->storage)->number; }
    else { auto l=leftValues.find(s); if(l!=leftValues.end()&&l->second.value.buffer) now=(*(Box**)l->second.value.buffer)->number; }
    pthread_mutex_unlock(&attributeLock);
    return now;
}
void judge(){
    for(auto &[a,state]:rules){
        pthread_mutex_lock(&attributeLock);
        auto*e=findAttribute(a);
        const bool live=e&&!e->subgraphInvalid&&e->hasValue&&!e->needsEvaluation&&!e->updating&&!e->selfDestroyed;
        pthread_mutex_unlock(&attributeLock);
        if(!live||!state.judged||state.dirtyRun) continue;
        for(const Read &r:state.reads){
            if(!r.ok) continue;
            // reading a stale input would run it: only compare what is up to date
            pthread_mutex_lock(&attributeLock);
            auto*src=resolve_locked(r.a); OAGAttribute s=find_source_locked(r.a).first;
            pthread_mutex_unlock(&attributeLock); const int now=now_of(r.a); pthread_mutex_lock(&attributeLock);
            bool indirectDependency=false;
            for(OAGAttribute i=r.a;i!=0x2;i=parent_of_locked(i).first){auto*x=findAttribute(i); if(x&&x->storage==nullptr&&x->dependency!=0x2) indirectDependency=true;}
            // a destroyed attribute read by its own id is constant, and no change of it is told
            const bool gone=findAttribute(r.a)==nullptr && find_left_link(r.a)==nullptr;
            bool through=false; for(OAGAttribute i=r.a;i!=0x2;i=parent_of_locked(i).first) if(!findAttribute(i)) through=true;
            pthread_mutex_unlock(&attributeLock);
            if(now!=-9&&now!=r.value&&!indirectDependency&&!gone){
                if(graphGone){ state.judged=false; break; }
                printf("LOST%s%s rule %u read %u as %d, now %d\n",through?"-destroyed":"",r.midrun?"-midrun":"",a,r.a,r.value,now); fflush(stdout); if(r.midrun){ state.judged=false; break; } _exit(3);
            }
        }
    }
}
void run(unsigned seed){
    rng.seed(seed);
    current=new_subgraph(); new_subgraph(); new_subgraph();
    for(int i=0;i<3;++i){current=subgraphs[R(3)];make_input();}
    for(int i=0;i<3;++i){current=subgraphs[R(3)];make_rule();}
    for(int i=0;i<40&&steps<450;++i){
        current=nullptr; if(R(5)) current=some_subgraph();
        chaos(false);
        current=nullptr;
        if(!rules.empty()){auto it=rules.begin();std::advance(it,R(rules.size())); bool ok; if(!graphGone) read_attribute(it->first,0x2,false,ok);}
        judge();
        if(i==30&&R(4)==0){ for(auto*s:subgraphs) s->graphReleased=true; graphGone=true; OAGAttributesForgetGraph(&graphStorage,true); OAGAttributesEndDeferral(OAG::graphData); OAGAttributesEndDeferral(secondGraph); }
    }
    // Everything goes. The values left are freed with the graph, the attributes with their subgraphs.
    creating=false; handler=false; current=nullptr;
    OAGAttributesEndDeferral(secondGraph); OAGGraphEndDeferringSubgraphInvalidation(&graphStorage,false);
    for(auto*s:std::vector<OAGSubgraphRef>(subgraphs)) if(s->id>=0&&!s->invalid) invalidate_subgraph(s);
    for(auto*s:std::vector<OAGSubgraphRef>(subgraphs)) if(s->id>=0){ release_subgraph(s); }
    tick(OAG::graphData); tick(secondGraph);
    if(!graphGone) OAGAttributesForgetGraph(&graphStorage,true);
    // attributes made outside any subgraph are never destroyed
    if(uses_depth()!=0||OAG::graphData.destruction.holds!=0){printf("BUG uses %u %u left\n",uses_depth(),OAG::graphData.destruction.holds);fflush(stdout);_exit(9);}
    long kept=0, keptBoxes=0; std::set<Box*> boxes; std::map<long,int> expected;
    for(auto*e=attributes;e;e=e->next){ ++kept;
        if(e->ownerSubgraph!=nullptr||e->subgraphInvalid){printf("BUG attribute %u left behind, invalid %d queue %s pending %d holds %u parent %u graph %d\n",e->id,e->subgraphInvalid,e->queue==&graphlessDestruction?"none":e->queue==&secondGraph.destruction?"second":"first",e->queue->pending,e->queue->holds,e->parent,e->graph!=nullptr);fflush(stdout);_exit(4);}
        if(e->hasValue) boxes.insert(*(Box**)e->storage);
        if(e->body) boxes.insert(*(Box**)e->body);
        if(e->ruleIndex&&e->ruleIndex!=(long)&valueType) ++expected[e->ruleIndex];
    }
    for(auto&[id,l]:leftValues) if(l.value.buffer){
        if(l.graph!=nullptr){puts("BUG value left for the graph");_exit(5);}
        boxes.insert(*(Box**)l.value.buffer); }
    if((long)boxes.size()!=liveBoxes){printf("BUG leak: %ld boxes live, %zu reachable\n",liveBoxes.load(),boxes.size());_exit(6);}
    for(auto&[t,n]:typeRefs) if(t&1) if(n!=expected[t]){printf("BUG rule type refs %d expected %d\n",n,expected[t]);_exit(7);}
}
}
int main(int argc,char**argv){
    const unsigned first=atoi(argv[1]), last=atoi(argv[2]); verbose=argc>3;
    int bad=0;
    for(unsigned seed=first;seed<last;++seed){
        fflush(stdout);
        const pid_t pid=fork();
        if(pid==0){ alarm(10); if(!verbose) freopen("/dev/null","w",stderr); run(seed); if(getenv("LEAKS")&&__lsan_do_recoverable_leak_check()){fflush(stdout); _exit(8);} _exit(0);} 
        int status=0; waitpid(pid,&status,0);
        if(!WIFEXITED(status)||WEXITSTATUS(status)!=0){ ++bad; if(bad<=20||!WIFEXITED(status)||WEXITSTATUS(status)!=3) printf("BAD seed %u status %d/%d\n",seed,WIFEXITED(status)?WEXITSTATUS(status):-1,WIFSIGNALED(status)?WTERMSIG(status):0);}
    }
    printf("programs %u bad %d\n",last-first,bad);
    return bad!=0;
}
