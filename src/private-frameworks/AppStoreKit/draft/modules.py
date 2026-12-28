"""modules.py <names.tsv> <out.tsv>: every type of another module in the signatures, how many names need it, where it exists."""
import collections, sys
import demangle, tables
from draft import OWN, ext_modules

# Framework of an imported C or Objective-C type, by prefix; the first match wins.
PREFIX = (("ASK", "AppStoreKit (own)"), ("ASD", "AppStoreDaemon"), ("AMSUI", "AppleMediaServicesUI"), ("AMS", "AppleMediaServices"),
          ("AV", "AVFoundation"), ("AC", "Accounts"), ("GK", "GameKit"), ("LP", "LinkPresentation"), ("JU", "JetUI"),
          ("CA", "QuartzCore"), ("CG", "CoreGraphics"), ("NS", "Foundation or AppKit"))
# darlinghq/darling master, read through the tree API on 2026-12-28 (private-frameworks, frameworks and submodules).
MASTER = {
    "Swift": "darling-swift (submodule)", "Foundation": "darling-swift overlay", "CoreGraphics": "darling-swift overlay",
    "ObjectiveC": "darling-swift overlay", "Combine": "OpenCombine submodule", "SwiftUI": "OpenSwiftUI submodule",
    "AppKit": "cocotron submodule; Swift overlay type unverified", "Foundation or AppKit": "submodules, type unverified",
    "QuartzCore": "cocotron submodule, type unverified", "AVFoundation": "framework", "Accounts": "framework", "GameKit": "framework",
    "LinkPresentation": "framework", "AppleMediaServices": "framework", "AppleMediaServicesUI": "framework (ObjC), no Swift module checked",
    "AppStoreDaemon": "nowhere", "AppState": "nowhere (being written)", "GameCenterUI": "nowhere", "FeatureFlags": "framework, Swift types not checked",
    "JetEngine": "empty stub", "JetUI": "empty stub",
}
# Classes and protocols seen in the framework's header or sources on master.
AMS_IN_MASTER = set("AMSPromise AMSBag AMSFamilyMember AMSURLResult AMSURLSession AMSAuthenticateRequest AMSDialogRequest "
                    "AMSProcessInfo AMSBagProtocol ACAccountStore AVPlayerItem".split())


def main():
    names_file, out = sys.argv[1:]
    names = [l.split("\t")[0] for l in open(names_file) if l.startswith("_$s")]
    count, mods = collections.Counter(), collections.defaultdict(set)
    for raw, tree in demangle.trees(names):
        seen = ext_modules(tree)
        for p in seen | {("Swift",)}:
            if p == ("Swift",):
                continue
            count[p] += 1
    rows = []
    for p, n in count.items():
        mod = p[0]
        if mod == "__C":
            mod = next(m for pre, m in PREFIX if p[1].startswith(pre))
        master = MASTER.get(mod, "")
        if p[0] == "__C" and p[1] in AMS_IN_MASTER:
            master = "declared"
        elif mod in ("AppleMediaServices", "GameKit", "Accounts", "LinkPresentation", "AVFoundation"):
            master = "framework, type not found"
        branch = ""
        if p[0] == "JetEngine":
            branch = "feat/jetengine-swift" if p[1] in tables.JETENGINE_HAVE and len(p) == 2 else "nowhere"
            if p == ("JetEngine", "MetricsLogger", "Configuration"):
                branch = "feat/jetengine-swift"
        elif mod == "JetUI":
            branch = "feat/jetui-swift" if p[1] in tables.JETUI_HAVE or p[1].startswith("JU") else "nowhere"
        rows.append((mod, ".".join(p[1:]), n, master, branch))
    rows.sort(key=lambda r: (-r[2], r[0], r[1]))
    with open(out, "w") as f:
        f.write("module\ttype\tnames\tdarling master\tfeature branch\n")
        f.writelines("\t".join(map(str, r)) + "\n" for r in rows)
    print("%d types of %d modules" % (len(rows), len({r[0] for r in rows})))


if __name__ == "__main__":
    main()
