import sys,re
src=open(sys.argv[1]).read()
def between(a,b):
    i=src.index(a); return src[i:src.index(b,i)]
out=between('static const unsigned char base32_encode_table','#pragma mark dispatch_transform_buffer')
out=out.replace('#pragma mark -\n','')
out+=between('static dispatch_data_t\n_dispatch_transform_from_base32_with_table','static dispatch_data_t\n_dispatch_transform_to_base32_with_table')
out+=between('static dispatch_data_t\n_dispatch_transform_from_base64','static dispatch_data_t\n_dispatch_transform_to_base64')
open(sys.argv[2],'w').write(out)
t=open(sys.argv[3]).read()
i=t.index('// Decodes the input as two regions')
open(sys.argv[4],'w').write(t[i:t.index('#pragma mark - main',i)])
