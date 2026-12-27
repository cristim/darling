import sys,collections
K={}
for l in open("kinds-mangled.txt"):
    f=l.split(); K[f[0]]=f[1:]
def base(p):
    parts=p.split('.'); out=f"{len(parts[0])}{parts[0]}"
    for i in range(1,len(parts)):
        k=K.get('.'.join(parts[:i+1]))
        if not k: return None
        out+=f"{len(parts[i])}{parts[i]}"+{"Structure":"V","Class":"C","Enum":"O","Protocol":""}[k[0]]
    return out
protos=[p for p,k in K.items() if "Protocol" in k]
noms=[p for p,k in K.items() if k[0]!="Protocol"]
gens={p:int(x[7:]) for p,k in K.items() for x in k if x.startswith("generic")}
q=lambda xs:",\n    ".join(xs)
src='''// Asks the runtime about types whose names we already hold. Prints our names, yes/no and sizes only.
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

protocol CtlClassBound: AnyObject {}
protocol CtlOpaque {}
struct CtlBox<T> {}
struct CtlEqBox<T: Equatable> {}
struct Plain {}
struct Eq: Equatable {}
struct Ha: Hashable {}
struct Co: Codable {}
final class Cls {}

func sizeOf<T>(_ t: T.Type) -> String { "\\(MemoryLayout<T>.size) align=\\(MemoryLayout<T>.alignment)" }
func layout(_ name: String) -> String {
    guard let t = _typeByName(name) else { return "nil" }
    return _openExistential(t, do: sizeOf)
}
func found(_ name: String) -> String { _typeByName(name) == nil ? "nil" : "ok" }
let args: [(String, Any.Type)] = [("plain", Plain.self), ("equatable", Eq.self), ("hashable", Ha.self), ("codable", Co.self), ("class", Cls.self)]
func mangled(_ t: Any.Type) -> String { _mangledTypeName(t)! }
func bound(_ base: String, _ nested: Bool, _ list: [String]) -> String {
    let resolved = _typeByName(base + "y" + (nested ? "_" : "") + list.joined() + "G")
    return resolved == nil ? "nil" : "ok"
}

// Controls: without these exact answers the run is void.
let me = String(reflecting: Plain.self).split(separator: ".").first!
let own = "\\(me.utf8.count)\\(me)"
print("SY control class-bound", layout(own + "13CtlClassBound_p"))
print("SY control opaque", layout(own + "9CtlOpaque_p"))
var box = mangled(CtlBox<Int>.self), eqbox = mangled(CtlEqBox<Int>.self)
box.removeLast(3); eqbox.removeLast(3)
print("SY control box plain", bound(box, false, [mangled(Plain.self)]))
print("SY control eqbox plain", bound(eqbox, false, [mangled(Plain.self)]))
print("SY control eqbox equatable", bound(eqbox, false, [mangled(Eq.self)]))
'''
src+='''
#if canImport(Darwin)
for f in ["JetEngine", "JetUI"] {
    print("SY dlopen", f, dlopen("/System/Library/PrivateFrameworks/\\(f).framework/\\(f)", RTLD_NOW) == nil ? "failed" : "ok")
}
#endif
'''
src+="let protocols: [(String, String)] = [\n    "+q(f'("{p}", "{base(p.rsplit(".",1)[0]) if p.count(".")>1 else str(len(p.split(".")[0]))+p.split(".")[0]}{len(p.rsplit(".",1)[1])}{p.rsplit(".",1)[1]}_p")' for p in sorted(protos))+"\n]\n"
src+='for (n, m) in protocols { print("SY protocol", n, layout(m)) }\n'
src+="let nominals: [(String, String)] = [\n    "+q(f'("{p}", "{base(p)}")' for p in sorted(noms))+"\n]\n"
src+='for (n, m) in nominals { print("SY nongeneric", n, found(m)) }\n'
src+="let generics: [(String, String, Int, Bool)] = [\n    "+q(f'("{p}", "{base(p)}", {n}, {"true" if p.count(".")>1 else "false"})' for p,n in sorted(gens.items()))+"\n]\n"
src+='''for (name, base, count, nested) in generics {
    for (label, a) in args {
        var list = [String](repeating: mangled(a), count: count)
        if name.hasSuffix("ActionDispatcher") { list = ["9JetEngine15BaseObjectGraphC"]; if label != "class" { list = [mangled(a)] } }
        print("SY generic", name, count, label, bound(base, nested, list))
    }
}
print("SY generic ActionDispatcher graph", bound("9JetEngine16ActionDispatcherV", false, ["9JetEngine15BaseObjectGraphC"]))
print("SY size CGSize", layout("So6CGSizeV"))
print("SY size JUMeasurements", layout("So14JUMeasurementsV"))
print("SY done")
'''
open("kinds/probe.swift","w").write(src)
