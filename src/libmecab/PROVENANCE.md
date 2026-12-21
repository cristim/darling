# MeCab

- Upstream: <https://github.com/taku910/mecab>, Taku Kudo's repository.
- Version: 0.996, commit 61b90ba6e669dc2d7d533d4a80d206f3b31d52b1 (upstream has no tags),
  unmodified, as the submodule `src/external/mecab` (fork
  <https://github.com/cristim/darling-mecab>).
- Licence: BSD (`mecab/BSD` in the submodule). `mecab/COPYING`: "released under any of the GPL (see
  the file GPL), the LGPL (see the file LGPL), or the BSD License (see the file BSD)." BSD is the
  permissive choice. Copyright Taku Kudo and Nippon Telegraph and Telephone Corporation.
- Use: `src/libmecab` builds `/usr/lib/libmecab.dylib`. `config.h` there is written by hand from
  `mecab/config.h.in` and `mecab/configure.in`. `libmecab.exp` holds 80 of the 82 export names of
  macOS's library (names only); no Apple binary was disassembled and no private header was read.
- Gaps, and why this is HELD (not to be pushed or installed): `mecab_get_feature` and
  `mecab_get_lastname_length` are exported by macOS and are not in upstream. macOS's CoreNLP imports
  both strongly from `/usr/lib/libmecab.dylib` (import names only). With this library in place, its
  other mecab calls would use our objects while these two would be missing, or Apple's functions
  would be mixed with our objects. Their signatures are unknown; Mac probe data is needed.
- No dictionary is included, and nobody has checked that this version reads macOS's dictionaries.
  The default resource file is upstream's `/usr/local/etc/mecabrc`; macOS's value is unknown.
