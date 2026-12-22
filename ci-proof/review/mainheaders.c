static int fails;
#define expect(c, m) do { int ok = (c); printf("%s %s\n", ok ? "PASS" : "FAIL", m); fails += !ok; } while (0)
static int is(CFStringRef a, const char *b) { return a && !strcmp(a, b); }
static struct _CFURLRequest s, *r = &s;
static void reset(int n, const char **k, const char **v)
{
    r->_keys = calloc(1, sizeof *r->_keys); r->_values = calloc(1, sizeof *r->_values); r->_mutable = 1;
    for (int i = 0; i < n; i++) { CFArrayAppendValue(r->_keys, k[i]); CFArrayAppendValue(r->_values, v[i]); }
}
static CFStringRef get(const char *k) { CFIndex i = CFURLRequestFirstFieldIndex(r, k, 0); return i < 0 ? 0 : r->_values->v[i]; }
int main(void)
{
    setvbuf(stdout, 0, _IONBF, 0);
    const char *k[] = {"X-D", "X-Keep", "x-d", "x-D"}, *v[] = {"1", "keep", "2", "3"};
    reset(0, 0, 0);
    setValue(r, "a=1", "cookie");
    CFURLRequestAddValueForHTTPField(r, "Cookie", "b=2");
    expect(is(get("Cookie"), "a=1,b=2"), "cookies joined with a comma, name in any case");
    setValue(r, "a", "X-A"); CFURLRequestAddValueForHTTPField(r, "x-a", "b");
    expect(is(get("X-A"), "a,b"), "other fields joined with a comma");
    reset(4, k, v); setValue(r, 0, "X-d");
    expect(!get("x-d") && r->_keys->n == 1 && r->_values->n == 1, "setValue nil removes every spelling");
    reset(4, k, v); setValue(r, "new", "x-d");
    expect(r->_keys->n == 2 && r->_values->n == 2 && is(get("X-D"), "new") && is(get("X-Keep"), "keep"), "setValue leaves one spelling with the new value");
    reset(2, k, v);
    expect(is(CFURLRequestGetHeaderFieldValue(r, "x-keep"), "keep") && !CFURLRequestGetHeaderFieldValue(r, "absent"), "GetHeaderFieldValue ignores case");
    reset(4, k, v); r->_mutable = 0; setValue(r, 0, "X-d"); setValue(r, "new", "X-d");
    expect(r->_keys->n == 4 && is(get("X-d"), "1"), "immutable request is unchanged and setValue returns");
    reset(2, k, v); CFURLRequestAddValueForHTTPField(r, "x-keep", 0);
    expect(r->_keys->n == 2 && is(get("X-Keep"), "keep"), "addValue nil keeps a present field");
    reset(0, 0, 0); CFURLRequestAddValueForHTTPField(r, "X-Absent", 0);
    expect(r->_keys->n == 0, "addValue nil on an absent field adds nothing");
    return fails != 0;
}
