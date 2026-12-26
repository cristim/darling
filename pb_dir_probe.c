#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

int main(void)
{
	char gdir[1024];
	const char *tmp = getenv("TMPDIR");
	FSRef dirRef, fileRef, outRef;
	FSCatalogInfo info;
	Boolean isDir = false;
	UniChar dummy[] = { 'd' };
	UniChar name256[256];
	UniChar fileName[] = { 'f', '1' };
	UniChar dirName[] = { 'd', '1' };
	UniChar longName[] = { 'l', '1' };
	UInt32 outDirID = 0x77777;
	FSRefParam pb;
	OSErr err;
	char fpath[1024];
	int i;

	setvbuf(stdout, NULL, _IOLBF, 0);
	for (i = 0; i < 256; i++)
		name256[i] = 'a';

	snprintf(gdir, sizeof(gdir), "%s/pbdir.XXXXXX", tmp && *tmp ? tmp : "/tmp");
	if (!mkdtemp(gdir)) {
		perror("mkdtemp");
		return 1;
	}
	err = FSPathMakeRef((const UInt8 *) gdir, &dirRef, &isDir);
	printf("setup FSPathMakeRef=%d isDir=%d\n", (int) err, (int) isDir);

	snprintf(fpath, sizeof(fpath), "%s/f1", gdir);
	close(open(fpath, O_CREAT | O_WRONLY, 0644));
	err = FSPathMakeRef((const UInt8 *) fpath, &fileRef, &isDir);
	printf("setup file FSPathMakeRef=%d isDir=%d\n", (int) err, (int) isDir);

	// 1. FSCreateDirectoryUnicode checks
	outDirID = 0x77777;
	err = FSCreateDirectoryUnicode(NULL, 1, dummy, kFSCatInfoNone, NULL, &outRef, NULL, &outDirID);
	printf("FSCreateDirectoryUnicode(parent=NULL): err=%d outDirID=0x%x\n", (int) err, (unsigned) outDirID);

	outDirID = 0x77777;
	err = FSCreateDirectoryUnicode(&dirRef, 0, NULL, kFSCatInfoNone, NULL, &outRef, NULL, &outDirID);
	printf("FSCreateDirectoryUnicode(len=0,name=NULL): err=%d outDirID=0x%x\n", (int) err, (unsigned) outDirID);

	outDirID = 0x77777;
	err = FSCreateDirectoryUnicode(&dirRef, 0, dummy, kFSCatInfoNone, NULL, &outRef, NULL, &outDirID);
	printf("FSCreateDirectoryUnicode(len=0,name=dummy): err=%d outDirID=0x%x\n", (int) err, (unsigned) outDirID);

	outDirID = 0x77777;
	err = FSCreateDirectoryUnicode(&dirRef, 256, name256, kFSCatInfoNone, NULL, &outRef, NULL, &outDirID);
	printf("FSCreateDirectoryUnicode(len=256): err=%d outDirID=0x%x\n", (int) err, (unsigned) outDirID);

	outDirID = 0x77777;
	err = FSCreateDirectoryUnicode(&fileRef, 2, longName, kFSCatInfoNone, NULL, &outRef, NULL, &outDirID);
	printf("FSCreateDirectoryUnicode(parent=file): err=%d outDirID=0x%x\n", (int) err, (unsigned) outDirID);

	// 2. PBCreateDirectoryUnicodeSync checks
	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = NULL;
	pb.nameLength = 1;
	pb.name = dummy;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(parent=NULL): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = &dirRef;
	pb.nameLength = 0;
	pb.name = NULL;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(len=0,name=NULL): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = &dirRef;
	pb.nameLength = 0;
	pb.name = dummy;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(len=0,name=dummy): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = &dirRef;
	pb.nameLength = 256;
	pb.name = name256;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(len=256): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = &fileRef;
	pb.nameLength = 2;
	pb.name = longName;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(parent=file): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	// 3. Valid directory + ioDirID vs nodeID + whichInfo/catInfo
	memset(&pb, 0, sizeof(pb));
	memset(&info, 0, sizeof(info));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = &dirRef;
	pb.nameLength = 2;
	pb.name = dirName;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(valid d1): err=%d ioResult=%d ioDirID=%d (0x%x)\n",
	       (int) err, (int) pb.ioResult, (int) pb.ioDirID, (unsigned) pb.ioDirID);
	if (err == noErr) {
		OSErr ciErr = FSGetCatalogInfo(&outRef, kFSCatInfoNodeID, &info, NULL, NULL, NULL);
		printf("FSGetCatalogInfo(d1): err=%d nodeID=%u (0x%x) match=%d\n",
		       (int) ciErr, (unsigned) info.nodeID, (unsigned) info.nodeID,
		       (int) (pb.ioDirID == (SInt32) info.nodeID));
		snprintf(fpath, sizeof(fpath), "%s/d1", gdir);
		rmdir(fpath);
	}

	// 4. Duplicate check on f1 via PBCreateDirectoryUnicodeSync
	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ioDirID = 0x55555;
	pb.ref = &dirRef;
	pb.nameLength = 2;
	pb.name = fileName;
	pb.newRef = &outRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(dup file f1): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	// 5. PBCreateFileUnicodeSync(len=0,name=NULL) and PBCreateFileUnicodeSync(len=256)
	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ref = &dirRef;
	pb.nameLength = 0;
	pb.name = NULL;
	pb.newRef = &outRef;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(len=0,name=NULL): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb));
	pb.ioResult = 12345;
	pb.ref = &dirRef;
	pb.nameLength = 256;
	pb.name = name256;
	pb.newRef = &outRef;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(len=256): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	snprintf(fpath, sizeof(fpath), "%s/f1", gdir);
	unlink(fpath);
	rmdir(gdir);
	return 0;
}
