// SPDX-License-Identifier: GPL-3.0-or-later
// Guest test of /usr/lib/libmecab.dylib: compile a three-word dictionary with mecab_dict_index()
// and segment a sentence with it. Run in an empty writable directory.
// Build: clang++ -I src/external/mecab/mecab/src tests/src/nlp_mecab.cpp -lmecab -o nlp_mecab
#include <mecab.h>
#include <cstdio>
#include <cstring>

static void put(const char *name, const char *text)
{
	FILE *f = fopen(name, "w");
	if (f) {
		fputs(text, f);
		fclose(f);
	}
}

int main()
{
	put("dicrc", "cost-factor = 800\nbos-feature = BOS/EOS\neval-size = 1\n"
		"unk-eval-size = 1\nconfig-charset = UTF-8\n");
	put("char.def", "DEFAULT 0 1 0\nSPACE 0 1 0\nALPHA 1 1 0\n0x0020 SPACE\n0x0061..0x007A ALPHA\n");
	put("unk.def", "DEFAULT,0,0,0,unknown\nSPACE,0,0,0,space\nALPHA,0,0,10000,alpha\n");
	put("matrix.def", "1 1\n0 0 0\n");
	put("words.csv", "dar,0,0,10,first\nling,0,0,10,second\nmecab,0,0,10,third\n");

	const char *args[] = { "mecab-dict-index", "-d", ".", "-o", ".", "-f", "utf-8", "-t", "utf-8" };
	if (mecab_dict_index(9, const_cast<char **>(args)) != 0) {
		printf("FAIL nlp_mecab: mecab_dict_index\n");
		return 1;
	}
	put("mecabrc", "dicdir = .\n");

	mecab_t *tagger = mecab_new2("-r mecabrc -d . -Owakati");
	if (!tagger) {
		printf("FAIL nlp_mecab: mecab_new2: %s\n", mecab_strerror(0));
		return 1;
	}
	const char *out = mecab_sparse_tostr(tagger, "darlingmecab");
	int ok = out && strcmp(out, "dar ling mecab \n") == 0;
	printf("%s nlp_mecab: %s", ok ? "PASS" : "FAIL", out ? out : mecab_strerror(tagger));
	if (!ok)
		printf("\n");
	mecab_destroy(tagger);
	return !ok;
}
