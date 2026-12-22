import sys
s=open(sys.argv[1]).read(); name=sys.argv[3]
def body(start):
    i=s.index(start); return i, s.index('\n}\n', i)
b32=body('_dispatch_transform_from_base32_with_table(dispatch_data_t data,\n')
b64=body('_dispatch_transform_from_base64(dispatch_data_t data)\n{')
def rep(span,a,b):
    # raises, and so fails the job, if the text is not there
    j=s.index(a,*span); return s[:j]+b+s[j+len(a):]
reset=('pad = 0;\n\t\t\t}','\n\t\t\t}')
table={
    'b64-noreset':(b64,)+reset,
    'b64-noclamp':(b64,'MIN(pad, 3)','pad'),
    'b64-clamp2':(b64,'MIN(pad, 3)','MIN(pad, 2)'),
    'b64-notrim':(b64,'ptr -= MIN(pad, 3);',''),
    'b32-noreset':(b32,)+reset,
    'b32-case1':(b32,'ptr -= 1;',''),
    'b32-case3':(b32,'ptr -= 2;','ptr -= 1;'),
    'b32-case4':(b32,'ptr -= 3;','ptr -= 2;'),
    'b32-case6':(b32,'ptr -= 4;','ptr -= 3;'),
    'b32hex-size':((0,len(s)),'sizeof(base32hex_decode_table) / sizeof(*base32hex_decode_table)',
            'sizeof(base32hex_encode_table) / sizeof(*base32hex_encode_table)'),
}
open(sys.argv[2],'w').write(rep(*table[name]))
