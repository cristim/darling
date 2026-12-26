// CFLAGS: -fobjc-arc -framework Foundation -framework CoreData
// Copyright (C) 2026 Darling Developers
// Doubles and floats are the same after they were saved in an XML store and read again. The test also passes on macOS.
#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { printf("FAIL line %d: %s\n", __LINE__, #condition); failures++; } } while (0)

static NSManagedObjectContext *openStore(NSManagedObjectModel *model, NSURL *url)
{
	NSPersistentStoreCoordinator *coordinator = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
	NSError *error = nil;
	if (![coordinator addPersistentStoreWithType:NSXMLStoreType configuration:nil URL:url options:nil error:&error]) {
		printf("FAIL store: %s\n", error.description.UTF8String);
		exit(1);
	}
	NSManagedObjectContext *context = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
	context.persistentStoreCoordinator = coordinator;
	return context;
}

int main(void)
{
	@autoreleasepool {
		const double doubles[] = {0, 1, 0.1, 0.1 + 0.2, 1.0 / 3, 123456789.123456789, 9007199254740991, 1e22, 1e-20, -2.5};
		const float floats[] = {0, 1, 0.1f, 16777216, 1.0f / 3, 123456.78f, 9999999, 1e10f, 1e-10f, -2.5f};
		const int count = sizeof(doubles) / sizeof(doubles[0]);

		NSMutableArray *properties = [NSMutableArray array];
		for (NSArray *one in @[@[@"order", @(NSInteger32AttributeType)], @[@"d", @(NSDoubleAttributeType)], @[@"f", @(NSFloatAttributeType)]]) {
			NSAttributeDescription *attribute = [NSAttributeDescription new];
			attribute.name = one[0];
			attribute.attributeType = [one[1] integerValue];
			attribute.optional = YES;
			[properties addObject:attribute];
		}
		NSEntityDescription *entity = [NSEntityDescription new];
		entity.name = @"Item";
		entity.managedObjectClassName = @"NSManagedObject";
		entity.properties = properties;
		NSManagedObjectModel *model = [NSManagedObjectModel new];
		model.entities = @[entity];

		NSURL *url = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[[[NSUUID UUID] UUIDString] stringByAppendingString:@".xml"]]];
		NSManagedObjectContext *context = openStore(model, url);
		for (int i = 0; i < count; i++) {
			NSManagedObject *item = [NSEntityDescription insertNewObjectForEntityForName:@"Item" inManagedObjectContext:context];
			[item setValue:@(i) forKey:@"order"];
			[item setValue:@(doubles[i]) forKey:@"d"];
			[item setValue:@(floats[i]) forKey:@"f"];
		}
		NSError *error = nil;
		CHECK([context save:&error]);

		NSArray *items = [openStore(model, url) executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Item"] error:&error];
		CHECK(items.count == count);
		for (NSManagedObject *item in items) {
			int i = [[item valueForKey:@"order"] intValue];
			double d = [[item valueForKey:@"d"] doubleValue];
			float f = [[item valueForKey:@"f"] floatValue];
			if (d != doubles[i] || f != floats[i]) {
				printf("FAIL %d: %.17g and %.9g, not %.17g and %.9g\n", i, d, f, doubles[i], floats[i]);
				failures++;
			}
		}
		[[NSFileManager defaultManager] removeItemAtURL:url error:NULL];
	}
	puts(failures ? "FAILED" : "PASS");
	return failures != 0;
}
