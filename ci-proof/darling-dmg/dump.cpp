// Prints every entry of a disk image's volume.
#include "DiskImage.h"
#include <iostream>
#include <string>

static void walk(ReadOnlyVolume& volume, const std::string& path)
{
	for (const auto& entry : volume.listDirectory(path))
	{
		const std::string child = (path == "/" ? "" : path) + "/" + entry.first;
		const auto st = volume.stat(child);
		std::cout << child << " mode=" << std::oct << st.st_mode << std::dec << " size=" << st.st_size;
		if (S_ISDIR(st.st_mode))
		{
			std::cout << std::endl;
			walk(volume, child);
			continue;
		}
		std::string content(64, 0);
		content.resize(std::max(volume.openFile(child)->read(&content[0], content.size(), 0), 0));
		std::cout << " [" << content << "]" << std::endl;
	}
}

int main(int, char** argv)
{
	DiskImage image;
	openDiskImage(argv[1], image);
	std::cout << "volume=" << image.volumeName() << " kind=" << image.volume->filesystemKind() << std::endl;
	walk(*image.volume, "/");
}
