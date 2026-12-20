"""Compile production scan bodies with deterministic host loader and I/O seams.

--write-only emits the translation unit without using a compiler. --inherited
reconstructs the preserved inherited source in a scratch directory and executes
the identical renamed-export assertion against that actual lookup body.
"""

import argparse
import pathlib
import re
import subprocess
import tempfile


HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent / "dyld"


def function(source, signature):
    start = source.index(signature)
    opening = source.index("{", start)
    tokens = re.finditer(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|//[^\n]*|/\*.*?\*/|[{}]',
                         source[opening:], re.S)
    depth = 0
    for token in tokens:
        if token.group() == "{":
            depth += 1
        elif token.group() == "}":
            depth -= 1
            if depth == 0:
                return source[start:opening + token.end()]
    raise ValueError(signature)


def generate(root, inherited=False):
    trace = (root / "src/MissingSymbolTrace.cpp").read_text()
    macho = (root / "src/ImageLoaderMachO.cpp").read_text()
    compressed = (root / "src/ImageLoaderMachOCompressed.cpp").read_text()
    mega = (root / "src/ImageLoaderMegaDylib.cpp").read_text()
    dyld = (root / "src/dyld2.cpp").read_text()
    loader = (root / "src/ImageLoader.cpp").read_text() if not inherited else ""
    program = (HERE / "scan_host.cpp.in").read_text()
    lookup = function(macho, "const ImageLoader::Symbol* ImageLoaderMachO::findExportedSymbol(")
    if inherited:
        definitions = """
namespace mst {
bool gEnabled=false, gScanActive=true, gScanBudgetHit=false;
uint32_t gScanLookupGen=1;
static uint64_t sScanVisits=0;
static const uint64_t MST_MAX_VISITS=1000000;
""" + function(trace, "void noteScanVisit()") + "}\n"
        return program.split("/*PRODUCTION_TRACE*/")[0] + definitions + lookup + "\n" + program.split("/*ALIAS_PROBE*/")[1].split("/*FULL_PROBES*/")[0] + "\nint main(){ alias_probe(); }\n"
    definitions = trace[trace.index("namespace mst {"):trace.index("// Darling's stat")]
    definitions += "\n" + trace[trace.index("struct GlobalDyldLock"):trace.index("static void stop(")]
    for name in ["static char* appendString(", "static char* appendEscaped(", "static bool fits("]:
        definitions += function(trace, name) + "\n"
    definitions += """
static bool createLogFile() {
    if (failLogOpen) { sStopped=true; dyld::log("first log open failed"); return false; }
    sLogFd=1; return true;
}
static void writeLine(const char* line, size_t len) { lines.emplace_back(line,len); sLogBytes+=len; }
"""
    for name in ["static void writeFinal(", "static size_t formatRecord(", "static void writeMissingRecord(",
                 "void recordMissing(", "static void writeClosedRecord(", "static uint64_t fnv1a(",
                 "static bool dedupeSeenAdd(", "static bool sameBytes(", "static bool isInitialTrigger(", "static void reportImport("]:
        definitions += function(trace, name) + "\n"
    definitions += trace[trace.index("static void scanBudgetExceeded()"):trace.index("// The first-miss scan (PLAN")]
    definitions += function(trace, "static void runScan(") + "\n"
    definitions += function(trace, "void recordAndScan(") + "\n}\n"
    functions = lookup + "\n" + function(compressed, "void ImageLoaderMachOCompressed::mstDecideImport(")
    classic = (root / "src/ImageLoaderMachOClassic.cpp").read_text()
    functions += "\n" + function(classic, "const ImageLoader::Symbol* ImageLoaderMachOClassic::findShallowExportedSymbol(")
    functions += "\n" + function(compressed, "const ImageLoader::Symbol* ImageLoaderMachOCompressed::findShallowExportedSymbol(").replace("ImageLoaderMachOCompressed::", "ActualCompressed::")
    span_start = re.search(r"\tuint(?:32|64)_t\s+linkeditFileOffsetStart =", macho).start()
    span_end = macho.index("\n\tif ( symTabCmd != NULL )", span_start)
    functions += "\nvoid strict_spans(const SegmentCommand* linkeditSegCmd, const DyldInfoCommand* dyldInfoCmd, const DataCommand* chainedFixupsCmd, const DataCommand* exportsTrieCmd, bool inCache, const ImageLoader::LinkContext& context) {\n" + macho[span_start:span_end] + "\n}\n"
    for signature in ["const uint8_t* ImageLoader::trieWalk(", "uintptr_t ImageLoader::read_uleb128(", "intptr_t ImageLoader::read_sleb128("]:
        functions += "\n" + function(loader, signature)
    for signature in ["void ImageLoaderMachOCompressed::eachBind(", "void ImageLoaderMachOCompressed::eachLazyBind("]:
        functions += "\n" + function(compressed, signature)
    analyzer = (root / "dyld3/MachOAnalyzer.cpp").read_text()
    chained = function(analyzer, "static bool chainedImportNameInPool(")
    functions += "\n#define BUILDING_DYLD 1\n" + chained + "\n#undef BUILDING_DYLD\n"
    functions += "\n#define BUILDING_DYLD 0\nnamespace ordinaryAnalyzer {\n" + chained + "\n}\n#undef BUILDING_DYLD\n"
    # Keep the full production iterator; only Blocks syntax is adapted to host lambdas.
    iterator = function(analyzer, "void MachOAnalyzer::forEachChainedFixupTarget(")
    iterator = iterator.replace("void (^callback)(int libOrdinal, const char* symbolName, uint64_t addend, bool weakImport, bool& stop)", "Callback callback")
    iterator = iterator.replace("^(const LinkEditInfo&", "[&](const LinkEditInfo&")
    functions += "\n" + function(analyzer, "static bool chainedImportsFit(") + "\n" + iterator
    macho_file = (root / "dyld3/MachOFile.h").read_text()
    helpers = "template<typename T>\n" + function(macho_file, "inline bool greaterThanAddOrOverflow(uint64_t")
    helpers += "\n#define VM_PROT_READ 1\n#define VM_PROT_WRITE 2\n#define VM_PROT_EXECUTE 4\n"
    helpers += function(macho_file, "struct SegmentInfo\n") + ";\n"
    chain_header = (root / "include/mach-o/fixup-chains.h").read_text()
    for name in ["dyld_chained_fixups_header", "dyld_chained_import", "dyld_chained_import_addend", "dyld_chained_import_addend64"]:
        helpers += "\n" + function(chain_header, "struct " + name + "\n") + ";\n"
    helpers += "\n" + re.search(r"enum\s*\{\s*DYLD_CHAINED_IMPORT\s*=.*?\};", chain_header, re.S).group()
    constants = (pathlib.Path("/home/cristi/src/darling/src/external/cctools/include/mach-o/loader.h")).read_text()
    constants = "\n".join(re.findall(r"^#define (?:BIND_(?:OPCODE|IMMEDIATE|TYPE)_|EXPORT_SYMBOL_FLAGS_REEXPORT)[^\n]+", constants, re.M))
    for header_path in ["src/ImageLoaderMachO.h", "dyld3/MachOFile.h"]:
        constants += "\n" + "\n".join(re.findall(r"#\s*define BIND_(?:OPCODE_THREADED|SUBOPCODE_THREADED\w*|TYPE_THREADED\w*)[^\n]+", (root / header_path).read_text()))
    functions = constants + "\n" + functions
    functions += "\nnamespace dyld {\n" + function(dyld, "static bool findExportedSymbol(const char* name, bool onlyInCoalesced") + "\n}\n"
    functions += "\n" + function(mega, "const ImageLoader::Symbol* ImageLoaderMegaDylib::findExportedSymbol(")
    functions += "\n" + function(mega, "bool ImageLoaderMegaDylib::flatFindSymbol(")
    # Wrappers are included from the actual header, including their disabled branch.
    header = (root / "src/MissingSymbolTrace.h").read_text()
    wrappers = "namespace mst {\n" + function(header, "inline void onMissing(") + "\n" + function(header, "inline void onCompressedMissing(") + "\n}\n"
    callsites = "struct RealHookSites : ImageLoaderMachOCompressed {\n"
    index = 0
    for filename, wrapper in [("ImageLoaderMachOClassic.cpp", "onMissing"), ("ImageLoaderMachOCompressed.cpp", "onCompressedMissing")]:
        source = (root / "src" / filename).read_text()
        calls = re.findall(r'mst::(on\w*Missing)\(symbolName, this->getPath\(\), (.*?)\);\s*(throwSymbolNotFound\([^;]+;)', source)
        assert len(calls) == 3 and all(call[0] == wrapper for call in calls), calls
        for called, expected, original_throw in calls:
            callsites += f"void hook{index}(const ImageLoader* definedInImage) {{ const auto* target=definedInImage; const char* symbolName=\"_trigger\"; const auto& context=dyld::gLinkContext; const char* versMismatch=\"\"; mst::{called}(symbolName,this->getPath(),{expected}); {original_throw} }}\n"
            index += 1
    callsites += "};\nvoid exercise_real_hook_sites(bool compressed) { RealHookSites s; for(int i=0;i<3;++i) { try { switch(i+3*compressed) {\n"
    for i in range(6):
        callsites += f"case {i}: s.hook{i}(&s); break;\n"
    callsites += "} } catch(const char*) {} } }\n"
    generated = program.replace("/*PRODUCTION_TYPES*/", helpers).replace("/*PRODUCTION_TRACE*/", definitions).replace("/*PRODUCTION_FUNCTIONS*/", functions + wrappers + callsites)
    if "void beginScanImport(const char* name)" in trace:
        generated = generated.replace("beginScanImport()", "beginScanImport(nullptr)").replace("void beginScanImport(nullptr);", "void beginScanImport(const char*);")
    return generated


def generate_nondyld(root):
    analyzer = (root / "dyld3/MachOAnalyzer.cpp").read_text()
    full = generate(root)
    types = full[full.index("template<typename T>\ninline bool greaterThanAddOrOverflow(uint64_t"):full.index("#define BIND_OPCODE_MASK")]
    # This translation unit has no trace declarations or definitions at all.
    prefix = "#include <cassert>\n#include <cstddef>\n#include <cstdint>\n#include <cstring>\n#include <functional>\n#include <vector>\n#include <sys/mman.h>\n#include <unistd.h>\nstruct DataCommand { uint32_t dataoff=0,datasize=0; };\nvoid trap(){ assert(false); }\n"
    iterator = function(full, "void MachOAnalyzer::forEachChainedFixupTarget(")
    tests = function(full, "void analyzer_span_probes()")
    return prefix + types + "\n#define BUILDING_DYLD 0\n" + function(analyzer, "static bool chainedImportNameInPool(") + "\n" + function(analyzer, "static bool chainedImportsFit(") + "\n" + iterator + "\n" + tests + "\nint main(){analyzer_span_probes();}\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--write-only", type=pathlib.Path)
    parser.add_argument("--write-nondyld", type=pathlib.Path)
    parser.add_argument("--inherited", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="mst-scan-host-") as temporary:
        scratch = pathlib.Path(temporary)
        root = ROOT
        if args.inherited:
            root = scratch / "inherited"
            (root / "src").mkdir(parents=True)
            for name in ["ImageLoaderMachO.cpp", "ImageLoaderMachOCompressed.cpp", "ImageLoaderMegaDylib.cpp", "MissingSymbolTrace.cpp", "dyld2.cpp"]:
                data = subprocess.run(["git", "-C", str(ROOT), "show", "3a02d38:src/" + name], check=True, capture_output=True).stdout
                (root / "src" / name).write_bytes(data)
            # Only these reconstructed files are needed; inherited patch also has header hunks.
            subprocess.run(["git", "apply", "--unsafe-paths", "--directory=" + str(root),
                            "--include=" + str(root / "src/ImageLoaderMachO.cpp"), "--include=" + str(root / "src/MissingSymbolTrace.cpp"),
                            str(HERE.parent / "inherited-source-20261015.patch")], check=True)
        program = generate(root, args.inherited)
        if args.write_nondyld:
            args.write_nondyld.write_text(generate_nondyld(root))
        if args.write_only:
            args.write_only.write_text(program)
        if args.write_only or args.write_nondyld:
            return
        source = scratch / "scan.cpp"
        source.write_text(program)
        binary = scratch / "scan"
        subprocess.run(["clang++", "-std=c++17", "-O0", "-g", str(source), "-o", str(binary)], check=True)
        subprocess.run([str(binary)], check=True, timeout=20)
        if not args.inherited:
            source.write_text(generate_nondyld(root))
            subprocess.run(["clang++", "-std=c++17", "-O0", "-g", str(source), "-o", str(binary)], check=True)
            subprocess.run([str(binary)], check=True, timeout=20)


if __name__ == "__main__":
    main()
