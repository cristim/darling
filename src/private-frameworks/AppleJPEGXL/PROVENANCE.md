# AppleJPEGXL.framework

- Sources: libjxl <https://github.com/libjxl/libjxl> v0.13.0 (5a7da83447212fe4900fc29ce97430b881caa67e), BSD-3-Clause
  with a patent grant (PATENTS); highway <https://github.com/google/highway> 457c891775a7397bdb0376bb1031e6e027af1c48,
  dual-licensed Apache-2.0 / BSD-3-Clause (its README; taken as BSD-3-Clause, LICENSE-BSD3; source file headers name
  Apache-2.0); skcms <https://skia.googlesource.com/skcms> 96d9171c94b937a1b5f0293de7309ac16311b722, BSD-3-Clause;
  brotli from the tree (MIT). All unmodified.
- include/jxl holds the four headers that upstream's CMake generates.
- AppleJPEGXL.exp holds the 115 export names of macOS's library (names only); the newer API of v0.13.0 stays
  unexported. The install name and architectures come from AppleJPEGXL.tbd in Xcode's MacOSX SDK (x86_64, arm64,
  arm64e); the tree's own SDK has no AppleJPEGXL. No Apple binary or private source was read.
- Unchecked: which libjxl release macOS's library was built from. The public structures are the same in v0.9.4
  through v0.13.0 apart from added enumeration values, and v0.9.4 lacks one of the 115 names.
