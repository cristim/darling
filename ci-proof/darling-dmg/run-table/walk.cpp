// walk <image> <block size>: one line per entry "type<TAB>sha256<TAB>path" from a full sequential read of each
// file, then random unaligned reads checked against it. walk <image> raw: sha256 of each Apple_HFS partition.
#include "DiskImage.h"
#include "DMGDisk.h"
#include "FileReader.h"
#include <openssl/sha.h>
#include <sys/stat.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <vector>
#include <algorithm>

static std::vector<uint8_t> slurp(Reader& r, uint32_t block)
{
	std::vector<uint8_t> out(r.length()), buf(block);
	for (uint64_t off = 0; off < out.size();)
	{
		const uint32_t want = std::min<uint64_t>(block, out.size() - off);
		const int32_t n = r.read(buf.data(), want, off);
		if (n != int32_t(want))
			throw std::runtime_error("short read at " + std::to_string(off) + ": " + std::to_string(n));
		memcpy(&out[off], buf.data(), n);
		off += n;
	}
	return out;
}
static std::string sha(const std::vector<uint8_t>& d)
{
	unsigned char md[32];
	char hex[65];
	SHA256(d.data(), d.size(), md);
	for (int i = 0; i < 32; i++)
		sprintf(hex + 2 * i, "%02x", md[i]);
	return hex;
}
static int errors, files;
static void walk(ReadOnlyVolume& v, const std::string& dir, uint32_t block, int depth)
{
	if (depth > 64)
		throw std::runtime_error("directories nested too deeply");
	for (const auto& [name, st] : v.listDirectory(dir.empty() ? "/" : dir))
	{
		const std::string path = dir + "/" + name;
		try
		{
			if (S_ISDIR(st.st_mode))
			{
				walk(v, path, block, depth + 1);
				continue;
			}
			auto r = v.openFile(path);
			const uint64_t len = r->length();
			// one byte at a time only for small files
			const auto data = slurp(*r, block == 1 && len > 65536 ? 4097 : block);
			files++;
			for (int i = 0; i < 20 && len > 1; i++)
			{
				const uint64_t off = 1 + rand() % (len - 1);
				uint8_t b[70000];
				const int32_t want = std::min<uint64_t>(1 + rand() % sizeof(b), len - off);
				const int32_t n = r->read(b, want, off);
				if (n != want || memcmp(b, &data[off], n))
					throw std::runtime_error("unaligned read at " + std::to_string(off) + " of " + std::to_string(want) + " gave " + std::to_string(n));
			}
			printf("%c\t%s\t%s\n", S_ISLNK(st.st_mode) ? 'l' : 'f', sha(data).c_str(), path.c_str() + 1);
		}
		catch (const std::exception& e)
		{
			fprintf(stderr, "ERROR %s: %s\n", path.c_str(), e.what());
			errors++;
		}
	}
}
int main(int argc, char** argv)
{
	if (argc != 3)
		return 2;
	try
	{
		if (!strcmp(argv[2], "raw"))
		{
			DMGDisk disk(std::make_shared<FileReader>(argv[1]));
			const auto& parts = disk.partitions();
			for (size_t i = 0; i < parts.size(); i++)
				if (parts[i].type == "Apple_HFS")
				{
					const auto d = slurp(*disk.readerForPartition(i), 8191);
					printf("%s\t%zu\n", sha(d).c_str(), d.size());
				}
			return 0;
		}
		DiskImage image;
		openDiskImage(argv[1], image);
		walk(*image.openVolume(), "", atoi(argv[2]), 0);
	}
	catch (const std::exception& e)
	{
		fprintf(stderr, "ERROR open: %s\n", e.what());
		return 1;
	}
	fprintf(stderr, "block %s: %d files and links read, %d errors\n", argv[2], files, errors);
	return errors || !files;
}
