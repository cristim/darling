# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers
"""Function-or-data classification of C symbol names from an SDK .tbd, which lists names and nothing else.

Data read as a function reads code bytes as a pointer and a function emitted as data jumps into zeroes, so the
default is a function and data needs a rule. classify() returns (kind, doubtful); doubtful names are listed in
each PR body. kind: func, ptr (zero pointer-size data), string (self-named CFString), vnum (zero double),
vstr (empty char array), blob (64 zero bytes of Swift or C++ data).
"""
import re

from swiftkind import swift_kind
from tbd import Fail


# one token of a <type> in template arguments (Itanium C++ ABI 5.1.5); the scan gives up at anything else
TEMPLATE_TOKEN = re.compile(r"[vwbcahstijlmxynofdegzPRKVOCGMr]|D[acdefhinpsu]|[Uu](?=\d)|L[a-z]n?\d+E"
                            r"|S(?:[0-9A-Z]*_|[tabsiod])|A\d*_")


def plain_variable(n):
    """Whether n is a <name> with nothing after it, which makes it a variable: a function has at least one parameter
    type there. None when the template arguments or the nested name cannot be scanned."""
    head = re.match(r"_Z(N?)(?:St)?", n)
    base = depth = len(head[1])
    i, named = head.end(), False
    while i < len(n):
        if m := re.compile(r"(B?)(\d+)").match(n, i):
            if not depth and named and not m[1]:
                break  # an unnested name is over, this is a class parameter type
            i, named = m.end() + int(m[2]), True
        elif n[i] == "I" or depth > base and n[i] in "NJF":
            depth, i = depth + 1, i + 1
        elif depth and n[i] == "E":
            depth, i = depth - 1, i + 1
            if not depth:
                break
        elif depth > base:
            if not (m := TEMPLATE_TOKEN.match(n, i)):
                return None
            i = m.end()
        elif not depth:
            break
        else:  # operators, constructors, destructors and qualified members are functions
            return False if re.compile(r"[a-z]|C[1-5I]|D[0-5]|[KVRO]").match(n, i) else None
    return None if depth > base else not depth and i == len(n)


# a zero result of a function with one of these words in its name would read as a passed check or an opened lock
ABORT_WORDS = {"verify", "unlock", "authenticate", "validate", "seal", "trust"}


# swift-demangle's words for a function that only serves the one it names
HELPER = re.compile(r"(?:type metadata|method lookup function|default argument \d+) ")
ACCESSORS = {"getter", "setter", "modify", "read", "unsafeAddressor", "unsafeMutableAddressor"}


def base_name(text):
    """A demangled function's own name, without the types and modules around it, its parameters and its result."""
    if HELPER.match(text):
        return ""
    text = re.sub(r"\((\w+) in \w+\)", r"\1", re.sub(r"\(extension in \w+\):|\(anonymous namespace\)", "", text))
    text = text.replace("->", "")  # its > closes no bracket
    while (shorter := re.sub(r"<[^<>]*>", "", text)) != text:
        text = shorter
    parts = re.split(r"\.|::| ", re.split(r"\(| : ", text)[0].rstrip())
    return parts[-2] if len(parts) > 1 and parts[-1] in ACCESSORS else parts[-1]


def aborts(name, demangled=None):
    """Whether the function's own name has one of ABORT_WORDS as a whole word (not `invalidate` or `trusted`). A Swift
    or C++ name needs its demangled text."""
    own = name if demangled is None else base_name(demangled)
    return any(w.lower() in ABORT_WORDS for w in re.findall(r"[A-Z]+(?![a-z])|[A-Z]?[a-z]+", own))


def classify(name, framework):
    """name is the full .tbd name, e.g. _kFooKey; framework is the product name of the library that exports it."""
    n = name[1:] if name.startswith("_") else name
    if n.startswith(("$s", "$S")):
        kind = swift_kind(name)
        if kind == "unknown":
            raise Fail("%s: swiftkind cannot place this Swift name" % name)
        # async function pointer records are 8 bytes; other Swift data (descriptors, metadata, witness tables) is 64
        # zero bytes, so a reader of a small header stays inside the object. A real use of a Swift type still fails.
        return {"async_ptr": "ptr", "data": "blob"}.get(kind, "func"), False
    if n.startswith("_Z"):
        # Itanium C++ ABI 5.1.4: vtable, VTT, typeinfo, typeinfo name, guard variable and temporary are objects, as are
        # the GNU construction vtable (TC) and template parameter object (TA). Thunks (Th, Tv, Tc) and the TLS wrapper
        # and init (TW, TH) are code. A local static (_ZZ) without a guard cannot be told from a lambda's members here
        if re.match(r"_Z(?:T[VTISCA]|GV|GR)", n):
            return "blob", False
        variable = plain_variable(n)
        if variable:
            return "blob", False
        # a variable that could not be scanned ends with E
        return "func", n.startswith("_ZZ") or variable is None and n.endswith("E")
    if re.match(r"(?:[a-z][a-z0-9_]*_log)$", n) or re.match(r"g[A-Z]", n):
        return "ptr", False
    # libDER tables with their sizes, and embedded certificates: the probe finds them next to the code, so only the name tells
    if re.fullmatch(r"DER\w*ItemSpecs|(?!k[A-Z]|Img4Decode)\w+(?:_CERTIFICATE(?:_[A-Z0-9]+)*|IM4C(?:_len)?)"
                    r"|\w+_(?:pubkey|signature)_pad\d", n):
        return "blob", False
    # Biome columns and stream identifiers, IDS property keys and service names: always data where the probe saw them
    if re.fullmatch(r"BM(?!\w*(?:For[A-Z]|SQLColumn))\w+(?:Column|Identifier)|IDSVCProperty\w+|(?!k[A-Z])\w+MachServiceName", n):
        return "ptr", False
    # the <Framework>VersionNumber/<Framework>VersionString pair of a framework's version stamp; any other name that
    # merely ends this way (AMSupportGetLibraryVersionString) is a function
    if re.fullmatch("(?:[A-Z]{2,3})?" + re.escape(framework) + r"Version(Number|String)", n):
        return ("vnum" if n.endswith("Number") else "vstr"), False
    kind = "func"
    if re.match(r"k[A-Z]", n) or (re.search(r"(?:ErrorDomain|Notification|Key)$", n)
                                  and not re.search(r"(?:For|Add|Copy|Remove|Set)(?:Key|Domain)$", n)):
        kind = "string"
    # a double-underscore name or one ending WithKey/FromKey/WithNotification is a function that merely ends that way
    if kind == "string" and (n.startswith("_") or re.search(r"(?:(?:With|From)Key|WithNotification)$", n)):
        kind = "func"
    # a name ending Key is a function when a verb is the first word after a short uppercase prefix (AMFICopyFooSigningKey,
    # CSFDEStoreKey), or any whole CamelCase word before a key-kind noun (PCSIdentityGetPublicKey, PCSDeleteBoundaryKey).
    # Getter, Setting, Storage and Address are not verbs; k-names, Notification and ErrorDomain names stay data
    verb_key = False
    if kind == "string" and n.endswith("Key") and not re.match(r"k[A-Z]", n):
        # crypto-key vocabulary: extend per batch, and only with an assert in tests/stubgen-ingest.py for the name that needs it
        verbs = "Copy|Create|Get|Delete|Add|Remove|Store|Unlock|Update|Check|Unwrap|Roll|Decode|Put"
        nouns = "Public|Private|Master|Zone|Boundary|Wrapped|Unwrapped|Wrapping|Recovery|PCS|PCSSP|Pub|Full|SysCfg"
        verb_key = bool(re.match(r"(?:[A-Z]{1,6})?(?:Copy|Create|Get|Set)[A-Z]", n)) or bool(
            re.fullmatch(r"[A-Z]{2,6}(?:%s)Key" % verbs, n)) or (
            bool(re.search(r"(?:%s)(?![a-z])" % verbs, n)) and bool(re.search(r"(?:%s)Key$" % nouns, n)))
    if verb_key:
        kind = "func"
    # k-names may be integers or flags rather than strings; flag-like function names may be integers too
    doubtful = (kind == "string" and not re.search(r"(?:Key|Domain|Notification|Name|Identifier|Path)$", n)) or \
        (kind == "func" and (verb_key or bool(re.search(r"(?:Flag|Flags|Mask|Max|Min|Version)$", n))))
    return kind, doubtful


def apply_probe_kind(name, kind, doubtful, probe):
    """Folds a guest probe's mapping kind into the name rules: writable or read-only data makes a function a
    pointer; a string name in data stays a CFSTR. A pointer needs a load-time fixup, so none is in executable memory: a
    string or pointer name there is constant data when it starts with k or g, else a function, and turns doubtful. A Swift name's kind comes from its mangling, so it is never doubted here. A probe hit
    never clears `doubtful`."""
    if probe in ("data-ro", "data-rw") and kind == "func":
        return "ptr", doubtful
    if probe == "exec-mapped" and re.match(r"__k[A-Z]", name):  # the name rules take every __ name for a function
        return "blob", True
    if probe == "exec-mapped" and kind in ("string", "ptr") and not name.startswith(("_$s", "_$S")):
        return "blob" if re.match(r"_[gk][A-Z]", name) else "func", True
    return kind, doubtful
