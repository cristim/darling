import re,collections
kinds=collections.defaultdict(set)
stack=[]
def path(n):
    k,t,ch=n
    if k=="Module": return t
    if k in("Structure","Class","Enum","Protocol","OtherNominalType"):
        a=path(ch[0]); b=[c for c in ch[1:] if c[0] in("Identifier","PrivateDeclName")]
        return f"{a}.{b[0][1]}" if a and b else None
    if k=="Extension": return path(ch[1])
    if k=="Type": return path(ch[0])
    return None
def walk(n):
    k,t,ch=n
    if k in("Structure","Class","Enum","Protocol"):
        p=path(n)
        if p and p.split('.')[0] in("JetEngine","JetUI","_JetEngine_SwiftUI"): kinds[p].add(k)
    if k.startswith("BoundGeneric"):
        p=path(ch[0])
        if p and p.split('.')[0] in("JetEngine","JetUI","_JetEngine_SwiftUI"):
            al=[c for c in ch[1:] if c[0]=="TypeList"]
            kinds[p].add("generic%d"%(len(al[0][2]) if al else 0))
    for c in ch: walk(c)
for block in open("tree.txt").read().split("Demangling for ")[1:]:
    root=None; st=[]
    for l in block.split("\n")[1:]:
        m=re.match(r'^( *)kind=(\w+)(?:, (?:text|index)="?(.*?)"?)?$',l)
        if not m: continue
        d=len(m[1])//2; n=(m[2],m[3],[])
        del st[d:]
        if st: st[-1][2].append(n)
        st.append(n)
        if d==0: root=n
    if root: walk(root)
for p in sorted(kinds): print(p,' '.join(sorted(kinds[p])))
