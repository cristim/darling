// Sizes of the existential containers of a framework's protocols, through the public runtime: numbers only.
import Darwin

dlopen("/System/Library/PrivateFrameworks/TeaFoundation.framework/TeaFoundation", RTLD_NOW)

func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }

let names = ["AssemblyType", "ResolverType", "BundleAssemblyType", "SceneStateManagerType", "StartupTaskType", "SceneStateMonitor",
             "ApplicationStateManagerType", "Disposable", "ContextType", "Identifiable", "BinaryDecodable", "BinaryEncodable",
             "ShortDescribable", "ScenePhaseObserver", "AsyncURLHandlerType", "ShortDescriptionType", "ScenePhaseManagerType",
             "ApplicationStateMonitor", "BackgroundTaskManagerType", "CallbackRegistrationType", "FixedSizeTypeBinaryCodable"]
for name in names {
    let mangled = "13TeaFoundation\(name.utf8.count)\(name)_p"
    if let type = _typeByName(mangled) {
        print(name, _openExistential(type, do: size))
    } else {
        print(name, "none")
    }
}
