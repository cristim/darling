"""draft.py <names.tsv> <out dir> [--tier A|B|C]: Swift declarations of AppStoreKit from raw imported names.

Writes <out>/ask_*.swift, <out>/standins/*, <out>/UNDECIDED.tsv. Reads hand/*.swift next to this script and never writes there.
A body is written in any hand/<file>.swift as
    // body: <raw name of the member; the one after //@ in the generated file>
    <statements>
    // end
and the next run puts it in place of the stopped body. A run fails if a block matches no declaration.
Tier A: Swift, Foundation and existing JetEngine types only. B: plus JetUI and SDK frameworks. C: everything, with stand-ins.
"""
import collections, os, re, sys
import demangle, tables

OWN = "AppStoreKit"
NOMINAL = ("Structure", "Class", "Enum", "Protocol", "TypeAlias")
KEYWORDS = set("associatedtype class deinit enum extension fileprivate func import init inout internal let open operator private "
               "protocol public rethrows static struct subscript typealias var break case continue default defer do else "
               "fallthrough for guard if in repeat return switch where while as Any catch false is nil super self Self throw throws "
               "true try".split())


def ident(s):
    return "`%s`" % s if s in KEYWORDS else s


def child(node, kind):
    return next((c for c in node[2] if c[0] == kind), None)


def unwrap(node):
    while node[0] == "Type":
        node = node[2][0]
    return node


def path_of(node):
    """(module, names...) of a nominal node, through extension contexts."""
    node = unwrap(node)
    if node[0].startswith("BoundGeneric"):
        node = unwrap(node[2][0])
    if node[0] == "Extension":
        return path_of(node[2][1])
    if node[0] == "Module":
        return (node[1],)
    return path_of(node[2][0]) + (node[2][1][1],)


def walk(node):
    yield node
    for c in node[2]:
        yield from walk(c)


class Undecided(Exception):
    pass


class Model:
    def __init__(self, rows):
        self.rows = rows
        self.kinds = {}                      # path -> node kind, for every module
        self.arity = collections.Counter()   # path -> generic parameter count
        self.undecided = []                  # (raw name, reason)
        self.hashed = set()                  # types used as a Set element or a Dictionary key
        self.member_types = collections.defaultdict(set)  # protocol path -> associated type names a signature uses
        for name, tree in rows:
            for n in walk(tree):
                if n[0] in NOMINAL:
                    self.kinds[path_of(n)] = n[0]
                elif n[0].startswith("BoundGeneric"):
                    p, args = path_of(n), child(n, "TypeList")
                    self.arity[p] = max(self.arity[p], len(args[2]))
                    needs = {("Swift", "Set"): 1, ("Swift", "Dictionary"): 1, ("AppKit", "NSDiffableDataSourceSnapshot"): 2}
                    for key in map(unwrap, args[2][:needs.get(p, 0)]):
                        if key[0] in NOMINAL or key[0].startswith("BoundGeneric"):
                            self.hashed.add(path_of(key))
                elif n[0] == "DependentAssociatedTypeRef" and child(n, "Type"):
                    self.member_types[path_of(child(n, "Type"))].add(child(n, "Identifier")[1])
                elif n[0] == "Extension" and child(n, "DependentGenericSignature"):
                    count = max([int(x[2][1][1]) + 1 for x in walk(child(n, "DependentGenericSignature"))
                                 if x[0] == "DependentGenericParamType" and x[2][0][1] == "0"] or [0])
                    self.arity[path_of(n[2][1])] = max(self.arity[path_of(n[2][1])], count)
            self.generic_context(tree)
        # A requirement "T: P, T.Name" names the associated type through the signature's requirements.
        for _, tree in rows:
            self.signature_members(tree)

    def generic_context(self, tree):
        """A class, struct or enum whose member uses a parameter the member does not declare is generic."""
        what, ctx, node, _, _ = classify(tree)
        if what not in ("var", "func", "subscript", "init") or ctx[0] not in ("Structure", "Class", "Enum"):
            return
        own = any(c[0] == "DependentGenericParamCount" for n in walk(node) if n[0] == "DependentGenericSignature" for c in n[2])
        for n in walk(node):
            if n[0] == "DependentGenericParamType":
                depth, index = int(n[2][0][1]), int(n[2][1][1])
                if depth == 0 and not own:
                    self.arity[path_of(ctx)] = max(self.arity[path_of(ctx)], index + 1)
                elif depth == 1:
                    self.arity[path_of(ctx)] = max(self.arity[path_of(ctx)], 1)

    def signature_members(self, tree):
        for sig in (n for n in walk(tree) if n[0] == "DependentGenericType"):
            bounds = {}
            for r in sig[2][0][2]:
                if r[0] == "DependentGenericConformanceRequirement":
                    bounds.setdefault(repr(unwrap(r[2][0])), []).append(r[2][1])
            for n in walk(sig):
                if n[0] == "DependentMemberType":
                    name = child(n[2][1], "Identifier")[1]
                    for proto in bounds.get(repr(unwrap(n[2][0])), []):
                        if unwrap(proto)[0] == "Protocol":
                            self.member_types[path_of(proto)].add(name)

    def note(self, raw, reason):
        if (raw, reason) not in self.undecided:
            self.undecided.append((raw, reason))


# ---------------------------------------------------------------- rendering types

class Render:
    def __init__(self, model, protocol_self=False, names=None):
        self.model, self.names = model, names
        self.protocol_self = protocol_self

    def param(self, depth, index):
        if self.protocol_self and depth == 0 and index == 0:
            return "Self"
        if depth == 0 and self.names:
            return self.names[index]
        return "T%d_%d" % (depth, index)

    def name(self, path):
        mod, rest = path[0], [ident(x) for x in path[1:]]
        if mod == "__C":
            return tables.C_NAMES.get(path[1], path[1])
        return ".".join([mod] + rest)

    def type(self, node):
        node = unwrap(node)
        k, ch = node[0], node[2]
        if k in NOMINAL:
            return self.name(path_of(node))
        if k.startswith("BoundGeneric"):
            path = path_of(node)
            args = [self.type(a) for a in child(node, "TypeList")[2]]
            if path == ("Swift", "Optional"):
                return "%s?" % self.tight(child(node, "TypeList")[2][0])
            if path == ("Swift", "Array"):
                return "[%s]" % args[0]
            if path == ("Swift", "Dictionary"):
                return "[%s: %s]" % tuple(args)
            return "%s<%s>" % (self.name(path), ", ".join(args))
        if k == "DependentGenericParamType":
            return self.param(int(ch[0][1]), int(ch[1][1]))
        if k == "DependentMemberType":
            return "%s.%s" % (self.type(ch[0]), child(ch[1], "Identifier")[1])
        if k == "Tuple":
            return "(%s)" % ", ".join(self.element(e) for e in ch)
        if k in ("FunctionType", "NoEscapeFunctionType", "EscapingAutoClosureType", "AutoClosureType"):
            return self.function(node)
        if k == "ProtocolList":
            protos = [self.type(t) for t in ch[0][2]]
            return "any " + " & ".join(protos) if protos else "Any"
        if k == "ProtocolListWithAnyObject":
            protos = [self.type(t) for t in ch[0][2][0][2]]
            return "any " + " & ".join(protos + ["Swift.AnyObject"]) if protos else "Swift.AnyObject"
        if k == "ProtocolListWithClass":
            return "any " + " & ".join([self.type(ch[1])] + [self.type(t) for t in ch[0][2][0][2]])
        if k == "ExistentialMetatype":
            inner = self.type(ch[0])
            return "any (%s).Type" % inner[4:] if inner.startswith("any ") else "%s.Type" % inner
        if k == "Metatype":
            inner = self.type(ch[0])
            return "(%s).Type" % inner if inner.startswith("any ") or inner == "Any" else "%s.Type" % inner
        if k == "DynamicSelf":
            return "Self"
        if k == "ConstrainedExistential":
            proto = self.type(unwrap(ch[0])[2][0][2][0])
            same = [self.type(r[2][1]) for r in ch[1][2]]
            return "%s<%s>" % (proto, ", ".join(same))
        raise Undecided("type node %s not handled" % k)

    def tight(self, node):
        s = self.type(node)
        if unwrap(node)[0].endswith(("FunctionType", "ClosureType")) or s.startswith("any "):
            return "(%s)" % s
        return s

    def element(self, e):
        name = child(e, "TupleElementName")
        if child(e, "VariadicMarker"):
            return self.type(child(e, "Type")[2][0][2][1][2][0]) + "..."
        return ("%s: " % ident(name[1]) if name else "") + self.type(child(e, "Type"))

    def args(self, fn):
        """[(label in tuple or None, type node)] of a function type."""
        t = unwrap(child(fn, "ArgumentTuple")[2][0])
        if t[0] == "Tuple":
            return [(child(e, "TupleElementName"), unwrap(child(e, "Type")), child(e, "VariadicMarker")) for e in t[2]]
        return [(None, t, None)]

    def parameter(self, node, variadic=None):
        node = unwrap(node)
        k = node[0]
        if variadic:
            return self.type(child(node, "TypeList")[2][0]) + "..."
        if k == "FunctionType":
            return "@escaping " + self.function(node)
        if k == "EscapingAutoClosureType":
            return "@autoclosure @escaping " + self.function(node)
        if k == "AutoClosureType":
            return "@autoclosure " + self.function(node)
        if k == "InOut":
            return "inout " + self.type(node[2][0])
        if k == "Owned":
            return "__owned " + self.type(node[2][0])
        if k == "Shared":
            return "__shared " + self.type(node[2][0])
        return self.type(node)

    def effects(self, fn):
        return (" async" if child(fn, "AsyncAnnotation") else "") + (" throws" if child(fn, "ThrowsAnnotation") else "")

    def function(self, fn):
        params = ", ".join(self.parameter(t, v) for _, t, v in self.args(fn))
        return "(%s)%s -> %s" % (params, self.effects(fn), self.type(child(fn, "ReturnType")[2][0]))

    def where(self, sig):
        out = []
        for r in sig[2]:
            if r[0] == "DependentGenericConformanceRequirement":
                proto = self.type(r[2][1])
                out.append("%s: %s" % (self.type(r[2][0]), proto[4:] if proto.startswith("any ") else proto))
            elif r[0] == "DependentGenericSameTypeRequirement":
                out.append("%s == %s" % (self.type(r[2][0]), self.type(r[2][1])))
            elif r[0] != "DependentGenericParamCount":
                raise Undecided("requirement %s not handled" % r[0])
        return " where " + ", ".join(out) if out else ""

    def signature(self, type_node, depth):
        """(generic parameter list, where clause, function type node or plain type node)"""
        node = unwrap(type_node)
        if node[0] != "DependentGenericType":
            return "", "", node
        sig, inner = node[2][0], unwrap(node[2][1])
        count = sum(int(c[1]) for c in sig[2] if c[0] == "DependentGenericParamCount")
        gen = "<%s>" % ", ".join(self.param(depth, i) for i in range(count)) if count else ""
        return gen, self.where(sig), inner


# ---------------------------------------------------------------- members

class Member:
    def __init__(self, what, node, static):
        self.what, self.node, self.static = what, node, static
        self.flags = set()
        self.raws = {}        # accessor or role -> raw name

    @property
    def raw(self):
        return sorted(self.raws.items())[0][1]


def classify(tree):
    """(what, context node, member node or None, static, role flags) of one global."""
    flags, static = set(), False
    kids = tree[2]
    if kids[0][0] == "AsyncFunctionPointer":
        flags.add("Tu")
        kids = kids[1:]
    node = kids[0]
    while True:
        k = node[0]
        if k == "Static":
            static, node = True, node[2][0]
        elif k in ("DispatchThunk", "MethodDescriptor", "PropertyDescriptor"):
            flags.add({"DispatchThunk": "Tj", "MethodDescriptor": "Tq", "PropertyDescriptor": "pd"}[k])
            node = node[2][0]
        elif k in ("Getter", "Setter", "ModifyAccessor"):
            flags.add({"Getter": "get", "Setter": "set", "ModifyAccessor": "modify"}[k])
            node = node[2][0]
        else:
            break
    if node[0] == "Variable":
        return "var", node[2][0], node, static, flags
    if node[0] == "Subscript":
        return "subscript", node[2][0], node, static, flags
    if node[0] == "Function":
        return "func", node[2][0], node, static, flags
    if node[0] in ("Allocator", "Constructor"):
        flags.add("fC" if node[0] == "Allocator" else "fc")
        return "init", node[2][0], node, False, flags
    if node[0] == "EnumCase":
        f = node[2][0]
        return "case", f[2][0], f, False, flags
    if node[0] in ("ProtocolConformanceDescriptor", "ProtocolWitnessTable"):
        return "conformance", node[2][0], None, False, flags
    if node[0] in ("BaseConformanceDescriptor", "AssociatedConformanceDescriptor", "AssociatedTypeDescriptor",
                   "OpaqueTypeDescriptor", "TypeMetadataAccessFunction", "NominalTypeDescriptor", "ProtocolDescriptor",
                   "MethodLookupFunction", "Metaclass", "Destructor", "TypeMetadata", "TypeMangling"):
        return node[0], node[2][0] if node[2] else node, node, False, flags
    return "unhandled", node, node, False, flags


def ext_modules(tree):
    """Modules and names of every foreign type in one name's tree."""
    return {path_of(n) for n in walk(tree) if n[0] in NOMINAL and path_of(n)[0] not in ("Swift", OWN)}


def tier_of_path(p):
    mod = p[0]
    if mod in ("Foundation", "CoreGraphics", "ObjectiveC"):
        return "A"
    if mod == "__C":
        if p[1] in tables.C_FOUNDATION or p[1] in tables.C_OWN:
            return "A"
        return "C" if p[1] in tables.C_PRIVATE else "B"
    if mod == "JetEngine":
        return "A" if p[1] in tables.JETENGINE_HAVE else "C"
    if mod == "JetUI":
        return "B" if p[1] in tables.JETUI_HAVE else "C"
    return "B" if mod in tables.SDK_MODULES else "C"


def tier_of(tree):
    return max([tier_of_path(p) for p in ext_modules(tree)] or ["A"])


class Decls:
    """Everything that will be written, keyed by where it goes."""

    def __init__(self, model, rows):
        self.model = model
        self.members = collections.OrderedDict()  # scope key -> {member key: Member}
        self.conf = collections.OrderedDict()     # (type path, protocol path) -> raw
        self.bases = collections.defaultdict(list)
        self.assoc = collections.defaultdict(dict)  # protocol path -> {name: [constraint]}
        self.open_classes = set()
        self.types = set()
        for raw, tree in rows:
            for p in (path_of(n) for n in walk(tree) if n[0] in NOMINAL):
                if p[0] == OWN:
                    self.types.update(p[:i] for i in range(2, len(p) + 1))
            try:
                self.add(raw, tree)
            except Undecided as e:
                model.note(raw, str(e))

    def scope(self, ctx):
        """(type path, constraint clause, is extension)"""
        if ctx[0] == "Extension":
            sig = child(ctx, "DependentGenericSignature")
            path = path_of(ctx[2][1])
            names = tables.FOREIGN_PARAMS.get(path)
            where = Render(self.model, self.model.kinds.get(path) == "Protocol", names).where(sig) if sig else ""
            return path, where, True
        if ctx[0] == "Module":
            return (ctx[1],), "", False
        return path_of(ctx), "", False

    def add(self, raw, tree):
        what, ctx, node, static, flags = classify(tree)
        if what == "conformance":
            pc = ctx
            self.conf.setdefault((path_of(pc[2][0]), path_of(pc[2][1])), raw)
            return
        if what == "BaseConformanceDescriptor":
            self.bases[path_of(node[2][0])].append(path_of(node[2][1]))
            return
        if what == "AssociatedTypeDescriptor":
            ref = node[2][0]
            self.assoc[path_of(child(ref, "Type"))].setdefault(child(ref, "Identifier")[1], [])
            return
        if what == "AssociatedConformanceDescriptor":
            ref = node[2][1][2][0]
            names = self.assoc[path_of(node[2][0])].setdefault(child(ref, "Identifier")[1], [])
            names.append(path_of(node[2][2]))
            return
        if what == "MethodLookupFunction":
            self.open_classes.add(path_of(ctx))
            return
        if what in ("OpaqueTypeDescriptor", "TypeMetadataAccessFunction", "NominalTypeDescriptor", "ProtocolDescriptor",
                    "Metaclass", "Destructor", "TypeMetadata"):
            return
        if what == "TypeMangling":
            raise Undecided("the demangler reads this as a bare type, so the member cannot be rebuilt")
        if what == "unhandled":
            raise Undecided("global node %s not handled" % node[0])
        path, where, is_ext = self.scope(ctx)
        if what == "init" or what == "case":
            key_node = node[2][1:]
        else:
            key_node = node[2][1:]
        key = (what, static, repr(key_node))
        scope = (path, where, is_ext and (path[0] != OWN or where != "" or self.model.kinds.get(path) == "Protocol"))
        m = self.members.setdefault(scope, collections.OrderedDict()).setdefault(key, Member(what, node, static))
        m.flags |= flags
        role = "".join(sorted(flags)) or "direct"
        m.raws[role] = raw
        if self.model.kinds.get(path) == "Class" and not scope[2] and ("Tq" in flags or "fc" in flags):
            self.open_classes.add(path)


# ---------------------------------------------------------------- emitting

class Emitter:
    def __init__(self, model, decls, hand):
        self.model, self.decls, self.hand, self.used_hand = model, decls, hand, set()
        self.type_where = {}

    def body(self, raw, label, value=None):
        if raw in self.hand:
            self.used_hand.add(raw)
            return "{\n%s\n}" % self.hand[raw]
        if value:
            return '{ return notWrittenValue("%s") as %s }' % (label, value)
        return '{ notWritten("%s") }' % label

    def label(self, path, name):
        return ".".join((path[1:] if path[0] == OWN else path) + (name,))

    def context_depth(self, path):
        return 1 if self.model.arity[path] or self.model.kinds.get(path) == "Protocol" else 0

    def member(self, scope, m):
        """One declaration, as text ending in its marker."""
        path, where, is_ext = scope
        kind = self.model.kinds.get(path, "Module")
        in_protocol = kind == "Protocol" and not is_ext
        r = Render(self.model, kind == "Protocol", tables.FOREIGN_PARAMS.get(path) if is_ext else None)
        if in_protocol and not ({"Tj", "Tq"} & m.flags):
            raise Undecided("protocol member without requirement descriptor or thunk")
        dispatched = bool({"Tj", "Tq"} & m.flags)
        prefix = ""
        if not in_protocol:
            prefix = "public "
            if kind == "Class" and not is_ext and path[0] == OWN:
                if "Tq" in m.flags:
                    prefix = "open " if path in self.decls.open_classes and m.what != "init" else "public "
                elif not dispatched and m.what != "init":
                    prefix = "public final " if not m.static else "public "
        static = ""
        if m.static:
            static = "class " if kind == "Class" and dispatched and not is_ext else "static "
        depth = self.context_depth(path)
        node = m.node
        if m.what == "var":
            name, tnode = node[2][1][1], node[2][-1]
            t = r.type(tnode)
            settable = bool({"set", "modify"} & m.flags)
            opaque = unwrap(tnode)[0] == "OpaqueReturnType"
            if opaque:
                proto, value = tables.opaque(path, name)
                self.model.note(m.raw, "opaque result: the protocol is not in the name, %s assumed" % proto)
                return "%s%svar %s: some %s %s" % (prefix, static, ident(name), proto,
                                                   self.body(m.raw, self.label(path, name), value))
            if in_protocol:
                return "%svar %s: %s { get%s }" % (static, ident(name), t, " set" if settable else "")
            label = self.label(path, name)
            get = self.raw_for(m, "get")
            text = "get %s" % self.body(get, label)
            if settable:
                text += " set %s" % self.body(self.raw_for(m, "set"), label + ".set")
            return "%s%svar %s: %s { %s }" % (prefix, static, ident(name), t, text)
        if m.what == "subscript":
            labels = self.labels(node)
            gen, wh, fn = r.signature(child(node, "Type"), depth)
            params = []
            for i, (_, t, v) in enumerate(r.args(fn)):
                lab = labels[i] if i < len(labels) else "_"
                params.append(("" if lab == "_" else lab + " ") + "p%d: %s" % (i, r.parameter(t, v)))
            ret = r.type(child(fn, "ReturnType")[2][0])
            head = "%s%ssubscript%s(%s) -> %s%s" % (prefix, static, gen, ", ".join(params), ret, wh)
            settable = bool({"set", "modify"} & m.flags)
            if in_protocol:
                return head + " { get%s }" % (" set" if settable else "")
            label = self.label(path, "subscript")
            text = "get %s" % self.body(self.raw_for(m, "get"), label)
            if settable:
                text += " set %s" % self.body(self.raw_for(m, "set"), label + ".set")
            return "%s { %s }" % (head, text)
        if m.what == "case":
            name = node[2][1][1]
            _, wh, fn = r.signature(child(node, "Type"), depth)
            if wh:
                owner = next((path[:i] for i in range(2, len(path) + 1) if self.model.arity[path[:i]]), path)
                self.type_where[owner] = wh
            result = unwrap(child(fn, "ReturnType")[2][0])
            if result[0] == "FunctionType":
                elems = []
                args = r.args(result)
                single = len(args) == 1 and unwrap(child(result, "ArgumentTuple")[2][0])[0] == "Tuple"
                if single:
                    self.model.note(m.raw, "enum case: its one payload is labelled and the label is not in the name, 'value' assumed")
                for lab, t, _ in args:
                    elems.append(("%s: " % ident(lab[1]) if lab else "value: " if single else "") + r.type(t))
                recursive = any(re.search(r"\b%s\b(?!\.)" % re.escape(r.name(path)), e) for e in elems)
                return "%scase %s(%s)" % ("indirect " if recursive else "", ident(name), ", ".join(elems))
            return "case %s" % ident(name)
        labels = self.labels(node)
        gen, wh, fn = r.signature(child(node, "Type"), depth)
        params, names = [], []
        for i, (tl, t, v) in enumerate(r.args(fn)):
            lab = labels[i] if i < len(labels) else "_"
            names.append(lab)
            params.append("%s p%d: %s" % (ident(lab) if lab != "_" else "_", i, r.parameter(t, v)))
        sig = ", ".join(params)
        if m.what == "init":
            ret = unwrap(child(fn, "ReturnType")[2][0])
            failable = "?" if ret[0] == "BoundGenericEnum" and path_of(ret) == ("Swift", "Optional") and path != ("Swift", "Optional") else ""
            word = ""
            if kind == "Class" and not in_protocol:
                if is_ext:
                    word = "convenience "
                elif path[0] != OWN:
                    word = ""
                elif dispatched:
                    word = "required "
            head = "%s%sinit%s%s(%s)%s%s" % (prefix, word, failable, gen, sig, r.effects(fn), wh)
            if in_protocol:
                return head
            raw = self.raw_for(m, "fC")
            return "%s %s" % (head, self.body(raw, self.label(path, "init")))
        fname = node[2][1]
        op = fname[0] in ("InfixOperator", "PrefixOperator", "PostfixOperator")
        name = fname[1] if op else ident(fname[1])
        if op:
            params = ["p%d: %s" % (i, r.parameter(t, v)) for i, (_, t, v) in enumerate(r.args(fn))]
            sig = ", ".join(params)
            if fname[0] != "InfixOperator":
                static += fname[0][:-8].lower() + " "
        ret_node = child(fn, "ReturnType")[2][0]
        opaque = unwrap(ret_node)[0] == "OpaqueReturnType"
        value = None
        if opaque:
            proto, value = tables.opaque(path, fname[1])
            self.model.note(m.raw, "opaque result: the protocol is not in the name, %s assumed" % proto)
            ret = "some " + proto
        else:
            ret = r.type(ret_node)
        arrow = "" if ret == "()" else " -> " + ret
        space = " " if op else ""
        head = "%s%sfunc %s%s%s(%s)%s%s%s" % (prefix, static, name, space, gen, sig, r.effects(fn), arrow, wh)
        if in_protocol:
            return head
        return "%s %s" % (head, self.body(self.raw_for(m, "direct"), self.label(path, fname[1]), value))

    def raw_for(self, m, role):
        if role in m.raws:
            return m.raws[role]
        if role == "direct":
            return m.raws.get("Tu", m.raw)
        for k, v in sorted(m.raws.items()):
            if role in k and "Tj" not in k and "Tq" not in k:
                return v
        return m.raw

    def labels(self, node):
        ll = child(node, "LabelList")
        return [c[1] if c[0] == "Identifier" else "_" for c in ll[2]] if ll else []


def load_hand(directory):
    """Blocks '// body: <raw name>' ... '// end' and '// members: <type>' ... '// end'."""
    hand = {}
    if os.path.isdir(directory):
        for f in sorted(os.listdir(directory)):
            if f.endswith(".swift"):
                text = open(os.path.join(directory, f)).read()
                for kind, key, body in re.findall(r"^// (body|members): (\S+)\n(.*?)^// end$", text, re.M | re.S):
                    if key in hand:
                        raise SystemExit("hand: %s written twice" % key)
                    hand[key] = body.rstrip("\n")
    return hand


def main():
    args = sys.argv[1:]
    tier = "C"
    if "--tier" in args:
        i = args.index("--tier")
        tier = args[i + 1]
        del args[i:i + 2]
    names_file, out = args
    names = [line.split("\t")[0] for line in open(names_file).read().splitlines() if line]
    swift = [n for n in names if n.startswith("_$s")]
    rows = demangle.trees(swift)
    model = Model(rows)
    objc = [n for n in names if not n.startswith("_$s")]
    kept = [(n, t) for n, t in rows if tier_of(t) <= tier]
    decls = Decls(model, kept)
    for n in objc:
        meta = re.match(r"_OBJC_METACLASS_\$__TtC11AppStoreKit\d+(\w+)$", n)
        if meta:
            decls.open_classes.add((OWN, meta[1]))
        else:
            model.note(n, "C or Objective-C name: not a Swift declaration, not drafted")
    hand = load_hand(os.path.join(os.path.dirname(os.path.abspath(__file__)), "hand"))
    emitter = Emitter(model, decls, hand)
    model.note("*", "default arguments: no imported name shows one, none declared")
    model.note("*", "public or open, final or not: only what thunks and descriptors show; a member without them is final")
    model.note("*", "stored layout, frozen or not, class bound generics: nothing is declared that the names do not show")
    import layout
    files = layout.files(emitter, tier, rows)
    if tier == "C":
        stale = [k for k in hand if k not in emitter.used_hand]
        if stale:
            raise SystemExit("hand blocks without a declaration: " + " ".join(stale))
        import standins
        files.update(standins.files(model, rows))
    files["UNDECIDED.tsv"] = "".join("%s\t%s\n" % u for u in sorted(model.undecided))
    files["covered.tsv"] = "".join("%s\t%s\n" % (n, tier_of(t)) for n, t in kept)
    for name, text in files.items():
        p = os.path.join(out, name)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w") as f:
            f.write(text)
    stray = [f for f in os.listdir(out) if f.startswith("ask_") and f not in files]
    if stray:
        raise SystemExit("files of an older run in %s, use a new directory: %s" % (out, stray[:3]))
    print("tier %s: %d of %d names, %d files, %d undecided rows" % (tier, len(kept), len(names), len(files), len(model.undecided)))


if __name__ == "__main__":
    main()
