"""Builds one host C program from a tree's real sources plus a shim.

extract.py headers <source dir with the .c/.m files> <out.c> [mutation]
A mutation is a text replacement in the cut-out code; it must match, or this fails.
"""
import re, sys, os

HERE = os.path.dirname(os.path.realpath(__file__))
MUTATIONS = {
    'headers': {
        'semicolon': ('CFSTR("%@,%@")', 'CFSTR("%@; %@")'),
        'no-nil-guard': (' || value == NULL', ''),
        'no-later-removal': ('while (idx != kCFNotFound && CFURLRequestRemoveHTTPField(req, idx))', 'while (0)'),
        'removes-replaced': ('idx + 1', 'idx'),
        'lookup-broken': ('CFIndex found = CFURLRequestFirstFieldIndex(request, key, 0);', 'CFIndex found = kCFNotFound;'),
    },
}

def read(name):
    with open(os.path.join(SRC, name)) as f:
        return f.read()

def block(text, start):
    i = text.index(start)
    return text[i:text.index('\n}\n', i) + 3]

def mutate(code):
    if MUTATION:
        old, new = MUTATIONS[KIND][MUTATION]
        assert old in code, 'mutation %s does not match' % MUTATION
        code = code.replace(old, new)
    return code

def build_headers():
    c = read('CFURLRequest.c')
    funcs = ''.join(block(c, '\n' + s) for s in (
        'CFIndex CFURLRequestFirstFieldIndex(', 'CFStringRef CFURLRequestGetHeaderFieldValue(',
        'Boolean CFURLRequestRemoveHTTPField(', 'Boolean CFURLRequestReplaceHTTPField(',
        'CFIndex CFURLRequestAddValueForHTTPField('))
    method = block(read('NSURLRequest.m'), '- (void)setValue:(NSString *)value forHTTPHeaderField:')
    method = method.replace('- (void)setValue:(NSString *)value forHTTPHeaderField:(NSString *)field',
                            'static void setValue(CFMutableURLRequestRef self_, CFStringRef value, CFStringRef field)')
    method = method.replace('[self _CFURLRequest]', 'self_')
    method = re.sub(r'\bnil\b', 'NULL', method)
    return mutate(funcs + method)

KIND, SRC, OUT = sys.argv[1:4]
MUTATION = sys.argv[4] if len(sys.argv) > 4 else None
if KIND == '--list':
    print(' '.join(MUTATIONS[SRC]))
    sys.exit(0)
body = build_headers()
with open(os.path.join(HERE, 'shimheaders.h')) as f:
    shim = f.read()
with open(os.path.join(HERE, 'mainheaders.c')) as f:
    program = shim + body + f.read()
with open(OUT, 'w') as f:
    f.write(program)
