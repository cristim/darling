#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>

static void probe(const char *image, const char *name, NSArray<NSString *> *guesses)
{
	void *handle = dlopen(image, RTLD_NOW);
	__unsafe_unretained id const *address = (__unsafe_unretained id const *)dlsym(handle, name);
	if (!address) { printf("constant %s: missing\n", name); return; }
	id value = *address;
	if (![value isKindOfClass:[NSString class]]) { printf("constant %s: not a string\n", name); return; }
	printf("constant %s: class %s length %lu\nconstant %s:", name, [NSStringFromClass([value class]) UTF8String], (unsigned long)[value length], name);
	for (NSUInteger i = 0; i < guesses.count; i++)
		printf(" %lu=%s", (unsigned long)i, [value isEqualToString:guesses[i]] ? "equal" : "no");
	printf("\n");
}

int main(void)
{
	@autoreleasepool {
		probe("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", "AMSAccountFlagAgeVerificationExpiration", @[@"ageVerificationExpiration", @"AgeVerificationExpiration", @"ageVerificationExpirationDate", @"ageVerificationExpiry", @"ageVerificationExpiryDate", @"ageVerificationExpirationTime", @"ageVerificationExpirationTimestamp", @"ageVerificationExpires", @"ageVerificationExpiresAt", @"ageVerificationExpired", @"ageVerification", @"ageVerificationExp", @"ageVerificationExpDate", @"ageVerifiedExpiration", @"ageVerifiedExpirationDate", @"ageVerifiedExpiry", @"verificationExpiration", @"accountFlagAgeVerificationExpiration", @"AccountFlagAgeVerificationExpiration", @"AMSAccountFlagAgeVerificationExpiration", @"ageverificationexpiration", @"ageVerificationExpiration_", @"age-verification-expiration", @"age_verification_expiration", @"com.apple.AppleMediaServices.ageVerificationExpiration", @"com.apple.AppleMediaServices.accountflag.ageverificationexpiration", @"accountFlags.ageVerificationExpiration", @"ageVerification.expiration", @"isAgeVerificationExpired", @"ageVerificationValidUntil"]);
		probe("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", "AMSHTTPHeaderSetUserCookies", @[@"X-Set-User-Cookies", @"X-Set-User-Cookie", @"Set-User-Cookies", @"Set-User-Cookie", @"X-Set-Cookie", @"X-Set-Cookies", @"Set-Cookie", @"Set-Cookie2", @"Set-Cookies", @"X-User-Cookies", @"X-User-Cookie", @"User-Cookies", @"x-set-user-cookies", @"x-set-user-cookie", @"set-user-cookies", @"X-Apple-Set-User-Cookies", @"X-Apple-Set-User-Cookie", @"X-Apple-Set-Cookie", @"X-Apple-Set-Cookies", @"X-Apple-User-Cookies", @"X-Set-Apple-User-Cookies", @"X-Set-Apple-Store-Cookies", @"X-Apple-Store-Set-User-Cookies", @"X-AMS-Set-User-Cookies", @"X-Set-UserCookies", @"Set-UserCookies", @"setUserCookies", @"SetUserCookies", @"HTTPHeaderSetUserCookies", @"X-Set-Cookie-User", @"x-apple-set-user-cookies", @"Cookie"]);
		probe("/System/Library/PrivateFrameworks/AuthKit.framework/AuthKit", "AKAuthenticationDSIDKey", @[@"AKAuthenticationDSID", @"AuthenticationKeyDSID", @"AuthenticationDSID", @"AuthenticationDSIDKey", @"authenticationDSID", @"DSID", @"dSID", @"DSIDKey", @"dSIDKey", @"_dSID", @"AKDSID", @"AKDSIDKey", @"AKAuthDSID", @"AKAuthDSIDKey", @"kAKAuthenticationDSIDKey", @"AKAuthenticationResultsDSIDKey", @"AKAuthenticationResultDSIDKey", @"AKdSID", @"com.apple.authkit.dSID", @"com.apple.authkit.dsid", @"com.apple.AuthKit.DSID", @"com.apple.authkit.authentication.dSID", @"akAuthenticationDSID", @"AKAccountDSID", @"dsid", @"Dsid", @"AKAuthenticationDsidKey", @"AKDsid", @"dsPrsId", @"DsPrsId", @"dsPersonID", @"dsidKey", @"X-Apple-I-DSID", @"AKUserDSID"]);
		probe("/System/Library/PrivateFrameworks/AuthKit.framework/AuthKit", "AKAuthenticationPasswordKey", @[@"AKAuthenticationPassword", @"AuthenticationKeyPassword", @"AuthenticationPassword", @"AuthenticationPasswordKey", @"authenticationPassword", @"Password", @"password", @"PasswordKey", @"passwordKey", @"_password", @"AKPassword", @"AKPasswordKey", @"AKAuthPassword", @"AKAuthPasswordKey", @"kAKAuthenticationPasswordKey", @"AKAuthenticationResultsPasswordKey", @"AKAuthenticationResultPasswordKey", @"AKpassword", @"com.apple.authkit.password", @"com.apple.AuthKit.Password", @"com.apple.authkit.authentication.password", @"akAuthenticationPassword", @"AKAccountPassword", @"pwd", @"Pwd", @"userPassword", @"AKUserPassword", @"AKAuthenticationUserPassword", @"AKAuthenticationPwdKey", @"pw", @"AKAuthenticationPassword_", @"passphrase"]);
		probe("/System/Library/PrivateFrameworks/AuthKit.framework/AuthKit", "AKAuthenticationRememberPasswordKey", @[@"AKAuthenticationRememberPassword", @"AuthenticationKeyRememberPassword", @"AuthenticationRememberPassword", @"AuthenticationRememberPasswordKey", @"authenticationRememberPassword", @"RememberPassword", @"rememberPassword", @"RememberPasswordKey", @"rememberPasswordKey", @"_rememberPassword", @"AKRememberPassword", @"AKRememberPasswordKey", @"AKAuthRememberPassword", @"AKAuthRememberPasswordKey", @"kAKAuthenticationRememberPasswordKey", @"AKAuthenticationResultsRememberPasswordKey", @"AKAuthenticationResultRememberPasswordKey", @"AKrememberPassword", @"com.apple.authkit.rememberPassword", @"com.apple.authkit.rememberpassword", @"com.apple.AuthKit.RememberPassword", @"com.apple.authkit.authentication.rememberPassword", @"akAuthenticationRememberPassword", @"AKAccountRememberPassword", @"shouldRememberPassword", @"AKShouldRememberPassword", @"AKAuthenticationShouldRememberPassword", @"AKAuthenticationShouldRememberPasswordKey", @"rememberPwd", @"rememberpassword", @"remember-password", @"remember_password", @"rememberMe", @"shouldSavePassword"]);
	}
	return 0;
}
