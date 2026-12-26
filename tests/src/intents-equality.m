// CFLAGS: -fobjc-arc -framework Foundation -framework Intents
/* Equality of INSpeakableString, INPersonHandle and INFile, and the vocabulary identifier that
 * -[INSpeakableString initWithSpokenPhrase:] sets, as on macOS 26.7.3. */
#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#include <stdio.h>

static int failures;
#define CHECK(...) do { int ok = !!(__VA_ARGS__); printf("%s %s\n", ok ? "PASS" : "FAIL", #__VA_ARGS__); failures += !ok; } while (0)
#define S(v, p, h) [[INSpeakableString alloc] initWithVocabularyIdentifier:v spokenPhrase:p pronunciationHint:h]
#define H(v, t, l) [[INPersonHandle alloc] initWithValue:v type:t label:l]
#define F(d, n, t) [INFile fileWithData:[d dataUsingEncoding:NSUTF8StringEncoding] filename:n typeIdentifier:t]

static BOOL equal(id a, id b)
{
	return [a isEqual:b] && [b isEqual:a] && [a hash] == [b hash];
}

static BOOL different(id a, id b)
{
	return ![a isEqual:b] && ![b isEqual:a];
}

int main(void)
{
	@autoreleasepool {
		CHECK(equal(S(@"v", @"p", @"h"), S(@"v", @"p", @"h")) && equal(S(nil, @"p", nil), S(nil, @"p", nil)));
		CHECK(different(S(@"v", @"p", @"h"), S(@"w", @"p", @"h")) && different(S(@"v", @"p", @"h"), S(@"v", @"q", @"h")));
		CHECK(different(S(@"v", @"p", @"h"), S(@"v", @"p", @"i")) && different(S(nil, @"p", nil), S(@"v", @"p", nil)));
		CHECK(different(S(nil, @"p", nil), @"p") && equal(S(@"v", @"p", @"h"), [S(@"v", @"p", @"h") copy]));
		INSpeakableString *phrase = [[INSpeakableString alloc] initWithSpokenPhrase:@"p"];
		CHECK([phrase.vocabularyIdentifier isEqual:@"p"] && phrase.pronunciationHint == nil && equal(phrase, S(@"p", @"p", nil)));

		CHECK(equal(H(@"a", INPersonHandleTypeEmailAddress, nil), H(@"a", INPersonHandleTypeEmailAddress, nil)));
		CHECK([H(@"a", INPersonHandleTypeEmailAddress, @"l") isEqual:H(@"a", INPersonHandleTypeEmailAddress, @"m")]);
		CHECK(different(H(@"a", INPersonHandleTypeEmailAddress, nil), H(@"b", INPersonHandleTypeEmailAddress, nil)));
		CHECK(different(H(@"a", INPersonHandleTypeEmailAddress, nil), H(@"a", INPersonHandleTypePhoneNumber, nil)));
		CHECK(equal(H(nil, INPersonHandleTypeUnknown, nil), H(nil, INPersonHandleTypeUnknown, nil)));

		CHECK(equal(F(@"x", @"n", @"public.data"), F(@"x", @"n", @"public.data")));
		CHECK(different(F(@"x", @"n", @"public.data"), F(@"y", @"n", @"public.data")));
		CHECK(different(F(@"x", @"n", @"public.data"), F(@"x", @"m", @"public.data")));
		CHECK(different(F(@"x", @"n", @"public.data"), F(@"x", @"n", @"public.text")));
		NSURL *hosts = [NSURL fileURLWithPath:@"/etc/hosts"];
		INFile *file = [INFile fileWithFileURL:hosts filename:@"n" typeIdentifier:@"public.data"];
		CHECK(equal(file, [INFile fileWithFileURL:hosts filename:@"n" typeIdentifier:@"public.data"]) && equal(file, [file copy]));
		CHECK(different(file, [INFile fileWithFileURL:[NSURL fileURLWithPath:@"/etc/shells"] filename:@"n" typeIdentifier:@"public.data"]));
		CHECK(different(file, [INFile fileWithData:[NSData dataWithContentsOfURL:hosts] filename:@"n" typeIdentifier:@"public.data"]));
		printf("%d failures\n", failures);
		return failures != 0;
	}
}
