// CFLAGS: -O1 -iframework Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/System/Library/PrivateFrameworks -Wl,-F/System/Library/PrivateFrameworks -framework Heimdal -framework GSS
// Kerberos and GSS without a server: principals, the AES keys of RFC 3962 appendix B, encryption, GSS names.
#include <GSS/GSS.h>
#include <Heimdal/krb5.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(x) do { if (!(x)) { printf("FAIL: line %d: %s\n", __LINE__, #x); return 1; } } while (0)

static int kerberos(void)
{
	// password "password", salt "ATHENA.MIT.EDUraeburn", 1200 iterations
	static const unsigned char expected[32] = {
		0x55, 0xa6, 0xac, 0x74, 0x0a, 0xd1, 0x7b, 0x48, 0x46, 0x94, 0x10, 0x51, 0xe1, 0xe8, 0xb0, 0xa7,
		0x54, 0x8d, 0x93, 0xb0, 0xab, 0x30, 0xa8, 0xbc, 0x3f, 0xf1, 0x62, 0x80, 0x38, 0x2b, 0x8c, 0x2a };
	unsigned char iterations[4] = { 0, 0, 0x04, 0xb0 };
	krb5_context context;
	krb5_principal principal;
	krb5_crypto crypto;
	krb5_keyblock key;
	krb5_data password = { 8, "password" }, opaque = { 4, iterations }, sealed, opened;
	krb5_salt salt = { KRB5_PW_SALT, { 21, "ATHENA.MIT.EDUraeburn" } };
	char* name;

	CHECK(krb5_init_context(&context) == 0);
	CHECK(krb5_parse_name(context, "host/server.example.com@EXAMPLE.COM", &principal) == 0);
	CHECK(krb5_unparse_name(context, principal, &name) == 0);
	CHECK(strcmp(name, "host/server.example.com@EXAMPLE.COM") == 0);

	CHECK(krb5_string_to_key_data_salt_opaque(context, ETYPE_AES256_CTS_HMAC_SHA1_96, password, salt, opaque, &key) == 0);
	CHECK(key.keyvalue.length == 32 && memcmp(key.keyvalue.data, expected, 32) == 0);

	CHECK(krb5_crypto_init(context, &key, 0, &crypto) == 0);
	CHECK(krb5_encrypt(context, crypto, KRB5_KU_USAGE_SEAL, "seventeen letters", 17, &sealed) == 0);
	CHECK(krb5_decrypt(context, crypto, KRB5_KU_USAGE_SEAL, sealed.data, sealed.length, &opened) == 0);
	CHECK(opened.length == 17 && memcmp(opened.data, "seventeen letters", 17) == 0);
	((unsigned char*) sealed.data)[sealed.length / 2] ^= 1;
	CHECK(krb5_decrypt(context, crypto, KRB5_KU_USAGE_SEAL, sealed.data, sealed.length, &opened) != 0);
	krb5_free_context(context);
	return 0;
}

static int gss(void)
{
	OM_uint32 minor;
	gss_OID_set mechs;
	gss_name_t name;
	gss_buffer_desc in = { 20, "host@srv.example.com" }, out;
	int krb5 = 0;

	CHECK(gss_indicate_mechs(&minor, &mechs) == GSS_S_COMPLETE);
	for (size_t i = 0; i < mechs->count; i++)
		krb5 |= gss_oid_equal(&mechs->elements[i], GSS_KRB5_MECHANISM);
	CHECK(krb5);
	CHECK(gss_import_name(&minor, &in, GSS_C_NT_HOSTBASED_SERVICE, &name) == GSS_S_COMPLETE);
	CHECK(gss_display_name(&minor, name, &out, NULL) == GSS_S_COMPLETE);
	CHECK(out.length == in.length && memcmp(out.value, in.value, in.length) == 0);
	return 0;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	if (kerberos() || gss())
		return 1;
	printf("PASS\n");
	return 0;
}
