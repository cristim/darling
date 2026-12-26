#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <map>
#include <optional>
#include <string>
#include <pthread.h>
#include <set>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>
#include <unistd.h>
#define _Nullable
#define _Nonnull
#define OAG_SWIFT_CONTEXT
#define OAG_SWIFT_CC(x)
#define OAG_NOEXCEPT noexcept
using OAGAttribute=uint32_t; using OAGTypeID=const void*; using OAGValueOptions=uint32_t; using OAGAttributeFlags=uint8_t;
using OAGInputOptions=uint32_t; using OAGCachedValueOptions=uint32_t; using OAGValueState=uint32_t; using OAGChangedValueFlags=uint32_t;
enum:uint32_t{OAGChangedValueFlagsChanged=1,OAGValueStateNone=0,OAGValueStateDirty=1,OAGValueStateUpdating=2,OAGValueStateValueExists=16,OAGValueStateMainThread=32,OAGAttributeTypeFlagsMainThread=8,OAGAttributeTypeFlagsExternal=16,OAGComparisonOptionsComparisonModeEquatableAlways=3};
enum:uint32_t{OAGCachedValueOptions_1=1};
using OAGGraphContextRef=void*;
struct OAGValue{const void*value;OAGChangedValueFlags flags;};
struct OAGAttributeType{OAGTypeID self_id,value_id;}; struct OAGAttributeInfo{OAGAttributeType*type;const void*body;};
// A value or body is one pointer to a counted box, so a copy too many leaks and one too few is a use after free.
struct Box{int number;std::atomic<int> refs;};
inline std::atomic<long> liveBoxes{0};
inline Box*make_box(int n){++liveBoxes;return new Box{n,{1}};}
inline void box_release(Box*b){if(--b->refs==0){--liveBoxes;b->number=-1;delete b;}}
inline void on_box_deinit(Box*);
inline void*OAGGraphGetGraphContext(struct OAGGraphStorage*){return nullptr;}
#ifdef TREE
// The real tree code: a subgraph has a context, and the flag the dealloc and Invalidate set.
struct StubSubgraph{bool invalid=false;void*context=nullptr;void setInvalid(bool b){invalid=b;}bool isInvalid()const{return invalid;}void*get_context()const{return context;}void invalidate_and_delete_(bool){}};
struct OAGSubgraphStorage{StubSubgraph*subgraph;};
#else
struct OAGSubgraphStorage{std::vector<OAGSubgraphStorage*> children;bool invalid=false;bool graphReleased=false;int id=0;};
#endif
using OAGSubgraphRef=OAGSubgraphStorage*;
namespace swift{struct OpaqueValue;}
using OAGSearchOptions=uint32_t; enum:uint32_t{OAGSearchOptionsSearchInputs=1,OAGSearchOptionsSearchOutputs=2,OAGSearchOptionsTraverseGraphContexts=4};
namespace OAG{template<class R,class...A>struct ClosureFunction{using F=R(*)(const void*,A...);F f=nullptr;const void*c=nullptr;ClosureFunction()=default;template<class G>ClosureFunction(G g,const void*ctx):f((F)g),c(ctx){}R operator()(A...a)const{return f(c,a...);}const void*context()const{return c;}};}
void released_value(Box*);
namespace OAG{
inline bool mayLoseOwner=false;
[[noreturn]] inline void precondition_failure(const char*f,...){if(mayLoseOwner&&!strncmp(f,"no subgraph for a cached",24))_exit(20);if(mayLoseOwner&&!strncmp(f,"cached attribute",16))_exit(21);puts(f);fflush(stdout);abort();}
struct AttributeID{enum class Kind{Null=2};uint32_t v;explicit AttributeID(uint32_t x):v(x){}void checkIsDirect()const{}};
namespace swift{struct VW{size_t getSize()const{return 8;}size_t getAlignment()const{return 8;}size_t getStride()const{return 8;}};
struct metadata{VW w;const VW*getValueWitnesses()const{return &w;}
void vw_destroy(::swift::OpaqueValue*v)const{Box*b=*(Box**)v;*(Box**)v=(Box*)(uintptr_t)0x10;released_value(b);}
void vw_initializeWithTake(::swift::OpaqueValue*a,::swift::OpaqueValue*b)const{memcpy((void*)a,(void*)b,8);*(Box**)b=(Box*)(uintptr_t)0x10;}
void vw_initializeWithCopy(::swift::OpaqueValue*a,::swift::OpaqueValue*b)const{Box*x=*(Box**)b;++x->refs;*(Box**)a=x;}};}
struct DestructionQueue{uint32_t holds=0;bool pending=false,destroying=false,handingOver=false;};
struct Graph{DestructionQueue destruction; struct Context{int graph=0; bool gone=false;bool isInvalid()const{return gone;}void notify_invalidation(uint32_t);Graph&get_graph();};
 std::atomic<uint64_t> nodes{0},createdNodes{0},updates{0},changes{0},mainThreadUpdates{0}; std::atomic<bool> needsUpdate{false}; std::atomic<uint64_t> transactions{0}; std::atomic<uint64_t> subgraphs{0},createdSubgraphs{0}; bool deferringSubgraphInvalidation=false; uint64_t deferrals=0; bool thread_is_updating()const{return cur!=0;} const void value_mark_all()const noexcept;
static inline thread_local uintptr_t cur=0; static inline std::function<void()> onTx; static void deliver(Graph*,uint32_t); struct UpdateScope{uintptr_t p;UpdateScope(Graph*g,void*,bool c=true,uint32_t keep=2):p(cur){const bool tx=c&&g&&!cur;if(tx)++g->transactions;cur=(uintptr_t)this&~1ul;if(tx)deliver(g,keep);}~UpdateScope(){cur=p;}};
static bool updates_are_hidden(){return cur&1;}};
}
struct OAGGraphStorage{OAG::Graph::Context context;}; using OAGGraphRef=OAGGraphStorage*;
namespace OAG{ inline Graph graphDatas[4]; inline Graph&graphData=graphDatas[0]; inline Graph&Graph::Context::get_graph(){return graphDatas[graph];} }
OAGSubgraphRef OAGSubgraphGetCurrent();
struct OAGGraphStorage; OAGGraphStorage* OAGSubgraphGetGraph(OAGSubgraphRef);
inline std::function<void()> onCompare;
inline bool OAGCompareValues(const void*a,const void*b,OAGTypeID,uint32_t){if(onCompare){auto f=onCompare; f();}return (*(Box*const*)a)->number==(*(Box*const*)b)->number;}
OAGAttribute OAGGraphGetCurrentAttribute();bool OAGGraphHasValue(OAGAttribute);
OAGSubgraphRef OAGGraphGetAttributeSubgraph2(OAGAttribute);OAGGraphRef OAGGraphGetAttributeGraph(OAGAttribute);
void OAGGraphUpdateValue(OAGAttribute);
void OAGAttributesBeginUse(); void OAGAttributesEndUse(OAGAttribute keep);
bool OAGAttributesBeginDeferral(OAG::Graph&); void OAGAttributesEndDeferral(OAG::Graph&);
inline void OAG::Graph::deliver(Graph*g,uint32_t keep){ if(!g->needsUpdate.exchange(false)&&!onTx) return; OAGAttributesBeginUse(); if(onTx){auto f=onTx;onTx=nullptr;f();} OAGAttributesEndUse(keep); }
namespace OAG { struct AttributeUse { AttributeUse(){OAGAttributesBeginUse();} ~AttributeUse(){OAGAttributesEndUse(0x2);} }; }
