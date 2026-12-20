"""Exercise the scan's actual dedupe implementation on the host."""

import pathlib
import subprocess
import tempfile
import unittest


class ScanDedupeTest(unittest.TestCase):
    def test_a_full_table_returns_for_an_unseen_import(self):
        source = (pathlib.Path(__file__).resolve().parents[1] / "dyld" / "src"
                  / "MissingSymbolTrace.cpp").read_text()
        slots = source[source.index("static const size_t MST_DEDUPE_SLOTS") :]
        slots = slots[: slots.index(";") + 1]
        caps = source[source.index("static const size_t MST_MAX_NAME") : source.index("static const size_t MST_MAX_LOG")]
        fits = source[source.index("static bool fits(") : source.index("// <exe>-<pid>")]
        table = source[source.index("struct DedupeSlot") : source.index("// Darling's stat")]
        functions = source[source.index("static uint64_t fnv1a") : source.index("static void reportImport")]
        program = (
            "#include <cstddef>\n#include <cstdint>\n#include <cassert>\n"
            "#include <string>\nvoid noteScanVisit() {}\n" + caps + slots + table + fits + functions + """
int main() {
    assert(!dedupeSeenAdd("same", "library-a"));
    assert(dedupeSeenAdd("same", "library-a"));
    assert(!dedupeSeenAdd("same", "library-b"));
    for (size_t i = 2; i < MST_DEDUPE_SLOTS; ++i) {
        std::string name = "import-" + std::to_string(i);
        assert(!dedupeSeenAdd(name.c_str(), "library-a"));
    }
    assert(dedupeSeenAdd("same", "library-a"));
    assert(!dedupeSeenAdd("after-table-full", "library-a"));
}
"""
        )
        with tempfile.TemporaryDirectory(prefix="mst-dedupe-") as directory:
            binary = pathlib.Path(directory) / "dedupe"
            subprocess.run(
                ["clang++", "-std=c++17", "-x", "c++", "-", "-o", str(binary)],
                input=program, text=True, capture_output=True, check=True,
            )
            subprocess.run([str(binary)], timeout=2, check=True)


if __name__ == "__main__":
    unittest.main()
