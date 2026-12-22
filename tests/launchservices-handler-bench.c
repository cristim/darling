// CFLAGS: -framework CoreFoundation -framework CoreServices
/* darling#4108 proof (ci-proof branch, not for merge). Registers an application whose types, extensions and OSType are
   declared and claimed in mixed case, then asks the public lookups served by the two rewritten queries (the directory
   type handler query and the extension filter) in other cases. The rewrite adds COLLATE NOCASE so that indexes are
   used and keeps the matching of the queries before it, so every counted case passes with and without the change and a
   rewrite that lost the collation fails. INFO lines are matching that is case-sensitive with and without it. */
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define BUNDLE_ID "com.example.darling4108.ProofCase"

static int failures;
static char appSuffix[1100];	/* "/<temporary directory>/ProofCase.app", to tell this run's application from others */

static const char *plist =
"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
"<plist version=\"1.0\"><dict>\n"
" <key>CFBundleIdentifier</key><string>" BUNDLE_ID "</string>\n"
" <key>CFBundlePackageType</key><string>APPL</string>\n"
" <key>CFBundleExecutable</key><string>ProofCase</string>\n"
" <key>UTExportedTypeDeclarations</key><array>\n"
"  <dict><key>UTTypeIdentifier</key><string>com.example.ProofCase.Content</string>\n"
"   <key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><string>PcContent</string></dict></dict>\n"
"  <dict><key>UTTypeIdentifier</key><string>com.example.ProofCase.OsType</string>\n"
"   <key>UTTypeTagSpecification</key><dict><key>com.apple.ostype</key><string>PrOf</string></dict></dict>\n"
"  <dict><key>UTTypeIdentifier</key><string>com.example.ProofCase.OldExt</string>\n"
"   <key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><string>PcOldExt</string></dict></dict>\n"
" </array>\n"
" <key>CFBundleDocumentTypes</key><array>\n"
"  <dict><key>CFBundleTypeRole</key><string>Editor</string>\n"
"   <key>LSItemContentTypes</key><array><string>COM.Example.proofcase.CONTENT</string></array></dict>\n"
/* the two older keys are read only from a document type without LSItemContentTypes */
"  <dict><key>CFBundleTypeRole</key><string>Editor</string>\n"
"   <key>CFBundleTypeOSTypes</key><array><string>pRoF</string></array></dict>\n"
"  <dict><key>CFBundleTypeRole</key><string>Editor</string>\n"
"   <key>CFBundleTypeExtensions</key><array><string>pcoldEXT</string></array></dict>\n"
" </array>\n"
"</dict></plist>\n";

static void writeFile(const char *path, const char *text, mode_t mode) {
	FILE *f = fopen(path, "w");
	if (f == NULL || fputs(text, f) == EOF || fclose(f) != 0 || chmod(path, mode) != 0) {
		perror(path);
		exit(1);
	}
}

static void report(const char *what, const char *query, const char *got, int pass) {
	printf("case %s %s -> %s %s\n", what, query, got, pass ? "PASS" : "FAIL");
	if (!pass)
		failures++;
}

/* LSCopyDefaultRoleHandlerForContentType: kDirectoryTypeHandlerQuery */
static void role(const char *what, const char *type, const char *expected) {
	CFStringRef uti = CFStringCreateWithCString(NULL, type, kCFStringEncodingUTF8);
	CFStringRef handler = LSCopyDefaultRoleHandlerForContentType(uti, kLSRolesAll);
	char got[512] = "none";
	if (handler != NULL && !CFStringGetCString(handler, got, sizeof(got), kCFStringEncodingUTF8))
		strcpy(got, "(unreadable)");
	report(what, type, got, strcmp(got, expected) == 0);
	if (handler != NULL)
		CFRelease(handler);
	CFRelease(uti);
}

static int isOurApp(CFURLRef url, char *path, size_t size) {
	if (!CFURLGetFileSystemRepresentation(url, true, (UInt8 *) path, size)) {
		snprintf(path, size, "(unreadable)");
		return 0;
	}
	size_t length = strlen(path), suffix = strlen(appSuffix);
	return length >= suffix && strcmp(path + length - suffix, appSuffix) == 0;
}

/* LSGetApplicationForInfo by extension: extensionFilterSQL. counted 0 prints an INFO line. */
static void extension(const char *what, const char *name, int expectApp, int counted) {
	CFStringRef ext = CFStringCreateWithCString(NULL, name, kCFStringEncodingUTF8);
	CFURLRef url = NULL;
	OSStatus status = LSGetApplicationForInfo(kLSUnknownType, kLSUnknownCreator, ext, kLSRolesAll, NULL, &url);
	char path[1100] = "none";
	int ours = url != NULL && isOurApp(url, path, sizeof(path));
	if (counted)
		report(what, name, path, expectApp ? status == noErr && ours : status == kLSApplicationNotFoundErr);
	else
		printf("case %s %s -> %s INFO\n", what, name, path);
	if (url != NULL)
		CFRelease(url);
	CFRelease(ext);
}

/* LSCopyApplicationURLsForURL of a file: the same filter, through copyApplicationsForFileExtension */
static void documentURL(const char *directory, const char *name) {
	char document[1100], got[1100] = "none";
	snprintf(document, sizeof(document), "%s/%s", directory, name);
	CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *) document, strlen(document), false);
	CFArrayRef apps = LSCopyApplicationURLsForURL(url, kLSRolesAll);
	int found = 0;
	for (CFIndex i = 0; apps != NULL && i < CFArrayGetCount(apps) && !found; i++)
		found = isOurApp(CFArrayGetValueAtIndex(apps, i), got, sizeof(got));
	report("applications-for-url", name, got, found);
	if (apps != NULL)
		CFRelease(apps);
	CFRelease(url);
}

int main(void) {
	setvbuf(stdout, NULL, _IONBF, 0);
	const char *tmp = getenv("TMPDIR");
	char directory[800], app[900], contents[960], macos[1000], info[1000], executable[1100];
	snprintf(directory, sizeof(directory), "%s/darling4108-XXXXXX", tmp != NULL && tmp[0] != '\0' ? tmp : "/tmp");
	if (mkdtemp(directory) == NULL) {
		perror(directory);
		return 1;
	}
	snprintf(app, sizeof(app), "%s/ProofCase.app", directory);
	snprintf(appSuffix, sizeof(appSuffix), "%s/ProofCase.app", strrchr(directory, '/'));
	snprintf(contents, sizeof(contents), "%s/Contents", app);
	snprintf(macos, sizeof(macos), "%s/MacOS", contents);
	snprintf(info, sizeof(info), "%s/Info.plist", contents);
	snprintf(executable, sizeof(executable), "%s/ProofCase", macos);
	if (mkdir(app, 0755) != 0 || mkdir(contents, 0755) != 0 || mkdir(macos, 0755) != 0) {
		perror(app);
		return 1;
	}
	writeFile(info, plist, 0644);
	writeFile(executable, "#!/bin/sh\nexit 0\n", 0755);

	/* launchservicesd answers only after its first scan of the applications, which can outlast one request's 30 s.
	   The reply comes after the registration is committed, so the lookups need no wait. */
	CFURLRef appURL = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *) app, strlen(app), true);
	OSStatus status = LSRegisterURL(appURL, true);
	for (int attempt = 1; status == kLSServerCommunicationErr && attempt < 10; attempt++) {
		sleep(5);
		status = LSRegisterURL(appURL, true);
	}
	CFRelease(appURL);
	char code[16];
	snprintf(code, sizeof(code), "%d", (int) status);
	report("register", "ProofCase.app", code, status == noErr);

	if (status == noErr) {
		role("role-by-content-type", "com.example.proofcase.content", BUNDLE_ID);
		role("role-by-content-type", "COM.EXAMPLE.PROOFCASE.CONTENT", BUNDLE_ID);
		role("role-by-ostype", "com.example.proofcase.ostype", BUNDLE_ID);
		role("role-by-ostype", "COM.EXAMPLE.PROOFCASE.OSTYPE", BUNDLE_ID);
		role("role-by-extension", "com.example.proofcase.oldext", BUNDLE_ID);
		role("role-by-extension", "COM.EXAMPLE.PROOFCASE.OLDEXT", BUNDLE_ID);
		role("role-unclaimed", "com.example.proofcase.nothing", "none");

		extension("app-by-uti-extension", "pccontent", 1, 1);
		extension("app-by-uti-extension", "PCCONTENT", 1, 1);
		extension("app-by-claimed-extension", "pcoldEXT", 1, 1);
		extension("app-by-claimed-extension", "pcoldext", 1, 0);
		extension("app-by-claimed-extension", "PCOLDEXT", 1, 0);
		extension("app-unclaimed-extension", "pcnothing", 0, 1);

		documentURL(directory, "document.pccontent");
		documentURL(directory, "document.PCCONTENT");
	}

	unlink(executable);
	unlink(info);
	rmdir(macos);
	rmdir(contents);
	rmdir(app);
	rmdir(directory);
	printf("failures=%d\n", failures);
	return failures != 0;
}
