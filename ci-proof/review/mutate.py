# usage: mutate.py FILE OLD NEW : replace OLD (must occur) in FILE
import sys
p, old, new = sys.argv[1:]
t = open(p).read()
if old not in t:
    sys.exit("mutation text not found: " + old)
open(p, "w").write(t.replace(old, new))
