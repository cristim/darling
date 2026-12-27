# GeoServicesCore.framework provenance

There is no public documentation. The names come from the import records of Maps, the only application seen to use the framework.
Behavior was observed by calling the functions, found with `dlsym`, on macOS 26.7.3 (x86_64, hosted runner). No headers,
instruction listings, or method or instance variable lists were read.

| Fact | Status |
|---|---|
| Label, kind and quality of service class of the queues; one shared queue for each class, one block at a time | measured, [run 52036433296](https://github.com/cristim/darling/actions/runs/52036433296), [run 52036582253](https://github.com/cristim/darling/actions/runs/52036582253) |
| `geo_dispatch_async_qos` uses these shared queues | measured, [run 52036875637](https://github.com/cristim/darling/actions/runs/52036875637) |
| The timer starts suspended, its times are a delay and an interval in seconds | measured, same run |
| The isolater: one thread at a time; taking it twice or asserting it from outside stops the program; its description | measured, first two runs |
| Signatures | inferred from the names and confirmed by these results |
| The shared queues are workloops on macOS | measured; here they are serial queues |
| Shared queue for a number above the highest class | macOS puts the number into the label; here it is the queue without a class |
| Leeway of the timer | unknown, 0 |
| How `geo_isolate_sync_data` differs from `geo_isolate_sync` | unknown, no difference was seen |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
