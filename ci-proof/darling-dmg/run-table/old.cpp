// old <file holding the text of a <data> element>: the number of bytes darling-dmg 34d3a346 decoded from it.
#include <openssl/bio.h>
#include <openssl/evp.h>
#include <cstdio>
#include <cstdint>
#include <fstream>
#include <memory>
#include <string>
#include <vector>
static bool base64Decode(const std::string& input, std::vector<uint8_t>& output)
{
	BIO *b64, *bmem;
	std::unique_ptr<char[]> buffer(new char[input.length()]);
	int rd;

	b64 = BIO_new(BIO_f_base64());
	bmem = BIO_new_mem_buf((void*) input.c_str(), input.length());
	bmem = BIO_push(b64, bmem);
	//BIO_set_flags(bmem, BIO_FLAGS_BASE64_NO_NL);
	
	rd = BIO_read(bmem, buffer.get(), input.length());
	
	if (rd > 0)
		output.assign(buffer.get(), buffer.get()+rd);

	BIO_free_all(bmem);
	return rd >= 0;
}
int main(int, char** argv)
{
	std::ifstream f(argv[1], std::ios::binary);
	std::string in((std::istreambuf_iterator<char>(f)), {});
	std::vector<uint8_t> out;
	base64Decode(in, out);
	printf("%zu\n", out.size());
}
