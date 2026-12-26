// More cases of the PhotosFormats checks, one line each.
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <dlfcn.h>
int main(void)
{
	@autoreleasepool {
		void *h = dlopen("/System/Library/PrivateFrameworks/PhotosFormats.framework/PhotosFormats", RTLD_NOW);
		BOOL (*live)(id) = dlsym(h, "PFIsLivePhotoBundleType"), (*library)(id) = dlsym(h, "PFIsPotentialPhotoLibraryAtURL"), (*trash)(id) = dlsym(h, "PFIsLibraryURLInTrash");
		for (NSString *t in @[@"com.apple.live-photo", @"com.apple.live-photo-bundle", @"com.apple.private.live-photo-bundle", @"com.apple.bundle", @"public.image"]) {
			UTType *type = [UTType typeWithIdentifier:t];
			printf("live %s: %s\n", t.UTF8String, type ? (live(type) ? "1" : "0") : "no such type");
		}
		NSFileManager *f = NSFileManager.defaultManager; NSString *d = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
		for (NSString *p in @[@"plain/database/Photos.sqlite", @"dir.photoslibrary/database/Photos.sqlite/x", @"other.photoslibrary/database/other", @"old.photolibrary/database/Photos.sqlite", @"root.photoslibrary/Photos.sqlite", @"a.aplibrary/database/x", @"m.migratedphotolibrary/database/x", @"U.PhotosLibrary/database/x", @"file.photoslibrary/database"]) {
			NSString *file = [d stringByAppendingPathComponent:p];
			[f createDirectoryAtPath:file.stringByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:NULL]; [NSData.data writeToFile:file atomically:NO];
			printf("library %s: %d\n", p.UTF8String, library([NSURL fileURLWithPath:[d stringByAppendingPathComponent:p.pathComponents[0]]]));
		}
		for (NSString *p in @[[NSHomeDirectory() stringByAppendingString:@"/.Trash"], [NSHomeDirectory() stringByAppendingString:@"/.Trash/a/b"], [NSHomeDirectory() stringByAppendingString:@"/x/.Trash/b"], [NSHomeDirectory() stringByAppendingString:@"/.Trash2/b"], @"/Volumes/Example/.Trashes/501/b", @"/.Trashes/501/b", @"/tmp/.Trash/b"])
			printf("trash %s: %d\n", [p stringByReplacingOccurrencesOfString:NSHomeDirectory() withString:@"~"].UTF8String, trash([NSURL fileURLWithPath:p]));
		NSString *e = [d stringByAppendingPathComponent:@"e.photoslibrary"]; [f createDirectoryAtPath:[e stringByAppendingPathComponent:@"database"] withIntermediateDirectories:YES attributes:nil error:NULL];
		printf("library with an empty database directory: %d\n", library([NSURL fileURLWithPath:e]));
		printf("web address: library %d trash %d\n", library([NSURL URLWithString:@"https://example.com/a"]), trash([NSURL URLWithString:@"https://example.com/a"]));
	}
	return 0;
}
