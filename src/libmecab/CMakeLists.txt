# SPDX-License-Identifier: GPL-3.0-or-later
project(libmecab)

# /usr/lib/libmecab.dylib, built from the MeCab sources in src/external/mecab (see PROVENANCE.md).
# The source list and the definitions are those of upstream's src/Makefile.am and configure.in.
set(MECAB_DIR ${CMAKE_SOURCE_DIR}/src/external/mecab/mecab)

set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -nostdinc -w")

set(mecab_sources
	char_property.cpp connector.cpp context_id.cpp dictionary.cpp dictionary_compiler.cpp
	dictionary_generator.cpp dictionary_rewriter.cpp eval.cpp feature_index.cpp iconv_utils.cpp
	lbfgs.cpp learner.cpp learner_tagger.cpp libmecab.cpp nbest_generator.cpp param.cpp
	string_buffer.cpp tagger.cpp tokenizer.cpp utils.cpp viterbi.cpp writer.cpp
)
list(TRANSFORM mecab_sources PREPEND ${MECAB_DIR}/src/)

set(DYLIB_INSTALL_NAME "/usr/lib/libmecab.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1019.0.0")

add_darling_library(mecab SHARED ${mecab_sources})
target_compile_options(mecab PRIVATE -O2)
make_fat(mecab)
# gnu++14: the sources predate C++17
set_target_properties(mecab PROPERTIES CXX_STANDARD 14)
target_include_directories(mecab PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_compile_definitions(mecab PRIVATE
	HAVE_CONFIG_H
	DIC_VERSION=102
	"MECAB_DEFAULT_RC=\"/usr/local/etc/mecabrc\"")
target_link_libraries(mecab cxx system iconv)
# Export only names that macOS's library exports
set_property(TARGET mecab APPEND_STRING PROPERTY
	LINK_FLAGS " -Wl,-exported_symbols_list,${CMAKE_CURRENT_SOURCE_DIR}/libmecab.exp")

install(TARGETS mecab DESTINATION libexec/darling/usr/lib)
install(FILES ${MECAB_DIR}/BSD DESTINATION libexec/darling/usr/share/licenses/mecab)
