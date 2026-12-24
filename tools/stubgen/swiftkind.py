# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers
"""Classify Swift symbol names and guess argument registers from demangled text."""
import re

# Each rule names the trailing mangling operators it accepts; no match means 'unknown'.
_RULES = [
    ('async_ptr', r'Tu'),
    ('resume', r'T[QY]\d*_'),
    ('unknown', r'TEHF'),             # accessible function record
    ('data',
     r'M[nVcomfpsQFBALIP]|MX[XM]'    # type, protocol and reflection records
     r'|W[PCVGpzL]|Wv[di]'           # witness tables, enum cases, once token, field offsets
     r'|T[qblnL]'                    # method, conformance and associated type descriptors
     r'|vpZ?'                        # stored variables
     r'|(?:[VCOG]|_p|S[A-SU-Za-z]|yt|_t)N'),  # full type metadata
    ('function',
     r'FZ?|f[CcDdEeiP]|f[AUu]\d*_'   # functions, init/deinit, default args, closures
     r'|[vi](?:[gsGMrmwWxyi]|[al][uoOp])Z?'  # accessors of variables and subscripts
     r'|M[aurUi]|W[aIltTbZ]|WO[bcdefghrsy]'  # accessor, instantiation, once and outlined code
     r'|T[jWRrAaoODcN]'),            # thunks, partial applies, default conformance
]
_RULES = [(kind, re.compile(r'(?:%s)\Z' % rx)) for kind, rx in _RULES]

_INT = {'Swift.' + n for n in (
    'Int UInt Int8 Int16 Int32 Int64 UInt8 UInt16 UInt32 UInt64 Bool '
    'OpaquePointer UnsafeRawPointer UnsafeMutableRawPointer').split()}
_FLOAT = {'Swift.Double', 'Swift.Float', 'CoreGraphics.CGFloat'}
_GENERIC_INT = re.compile(
    r'Swift\.(?:UnsafePointer|UnsafeMutablePointer|Array|Dictionary|Set)(?=<)')
_OWNERSHIP = re.compile(r'(?:(?:__owned|__shared|borrowing|consuming|sending) )+')


def swift_kind(name):
    """Return 'function', 'data', 'async_ptr', 'resume' or 'unknown'."""
    if not re.match(r'_?\$[sS].', name):
        return 'unknown'
    return next((kind for kind, rx in _RULES if rx.search(name)), 'unknown')


def _scan(s, start=0):
    """Yield (index, char, bracket depth); the '>' of an arrow is not a bracket."""
    depth = 0
    for i in range(start, len(s)):
        c = s[i]
        if c in ')]>' and not (c == '>' and s[i - 1:i] == '-'):
            depth -= 1
        yield i, c, depth
        if c in '([<':
            depth += 1


def _close(s, start):
    """Index of the bracket closing s[start], or -1."""
    return next((i for i, c, d in _scan(s, start) if d == 0 and i > start
                 and c in ')]>' and s[i - 1:i + 1] != '->'), -1)


def _split(group):
    cuts = [-1] + [i for i, c, d in _scan(group) if c == ',' and d == 0] + [len(group)]
    return [group[a + 1:b].strip() for a, b in zip(cuts, cuts[1:])] if group else []


def _register(t):
    """Register letter for one parameter or value type, None if not certain."""
    own = _OWNERSHIP.match(t)
    t = t[own.end():] if own else t
    if t.startswith('inout ') or t in _INT:
        return 'i'
    if t in _FLOAT:
        return 'd'
    if t == 'Swift.String':
        return 's'
    generic = _GENERIC_INT.match(t)
    opening = generic.end() if generic else 0
    if (generic or t.startswith('[')) and _close(t, opening) == len(t) - 1:
        return 'i'
    return None


def _unlabel(item):
    return re.sub(r'^[^\s:()\[\]<>]+: ', '', item)


def _parse(line):
    """Return the parameter strings of a declaration, [] if its form is not understood."""
    bad = []
    if 'repeat ' in line:  # parameter packs
        return bad
    s = re.sub(r'\(extension in [^)]*\):', '', line)
    s = re.sub(r'\((\S+) in _[0-9A-Fa-f]+\)', r'\1', s)  # private names
    # operator symbols such as '<' would unbalance the bracket count
    s = re.sub(r'(?<=\.)[^\w\s()]+ (?:infix|prefix|postfix)(?=[<(])', 'op', s)
    s = s.removeprefix('dispatch thunk of ').removeprefix('static ')
    # a space in the name means a descriptor, thunk, closure or other wrapper
    end = next((i for i, c, d in _scan(s) if d == 0 and c in '( '), None)
    if end is None or '.' not in s[:end]:
        return bad
    head, rest = s[:end], s[end:]
    accessor = rest.startswith(' : ')
    setter = accessor and head.endswith('.setter')
    if accessor:
        if setter and not head.endswith('.subscript.setter'):
            return [rest[3:]]
        if not head.endswith(('.subscript.setter', '.subscript.getter')):
            return bad
        rest = rest[3:]
        if rest.startswith('<'):
            rest = rest[_close(rest, 0) + 1:].lstrip()
    close = _close(rest, 0) if rest.startswith('(') else -1
    # typed throws does not match, nor does async: it may hide a leading actor argument
    tail = re.fullmatch(r'(?: throws| rethrows)? -> (.+)', rest[close + 1:])
    if close < 0 or not tail:
        return bad
    params, result = _split(rest[1:close]), tail[1]
    if setter:
        return [result] + params
    # an indirect element of a tuple result takes a leading argument register
    own = _OWNERSHIP.match(result)
    result = result[own.end():] if own else result
    if result.startswith('(') and _close(result, 0) == len(result) - 1:
        elements = _split(result[1:-1])
        if len(elements) > 1 and any(_register(_unlabel(e)) is None for e in elements):
            return bad
    return params


def argspec(demangled):
    """One letter per argument in register order: i integer, d float, s String (two integers).

    i and d give the register class, not the width (Bool, Int8 to Int32 and Float leave the
    upper bits undefined).
    Hidden generic metadata/witness arguments follow these and self is not one: neither is labelled.
    How many registers exist per architecture is the caller's business.
    """
    spec = ''
    for param in _parse(demangled):
        letter = _register(_unlabel(param))
        if letter is None:
            break
        spec += letter
    return spec


# What may hold a K that is not the throws marker: substitutions (AK, SK) and identifiers. S after R is a requirement.
# Indices (A3_, q3_, qd_3_, r2_) are taken too, so that any other number is the length of an identifier, which
# may begin with _ or a digit (lib/Demangling/Demangler.cpp, demangleIdentifier).
_SUBSTITUTION = re.compile(
    r'A(?:\d*[a-z])*\d*[A-Z]|(?<!R)S\d*[A-Za-z]|(?:[Aqr]|Q[A-Za-z]|R[a-z]?|d_)[1-9]\d*_')
_LENGTH = re.compile(r'[1-9]\d*')
# K (not YK typed, XK autoclosure or YaK async) ends the function's own signature: only a generic signature and the
# entity suffix follow; an initializer's function type closes with c first. Accessors do not mangle their effects.
_THROWS = re.compile(r'(?<![YX])(?<!Ya)(?<!YaYb)K(?:(?:(?![cX])[^c]*l)?FZ?|c(?:[^c]*lu)?f[Cc])(?:Tj)?$')


def _mask(symbol):
    """The symbol with each substitution and identifier replaced by a dot."""
    out, i = '', 0
    while i < len(symbol):
        found, length = _SUBSTITUTION.match(symbol, i), _LENGTH.match(symbol, i)
        out += '.' if found or length or symbol[i] == '0' else symbol[i]
        if found:
            i = found.end()
        elif length:
            i = length.end() + int(length[0])
        elif symbol[i] == '0' and symbol[i + 1:i + 2].isalnum():
            # word substitutions: letters (the last one upper case) between literal pieces, a final 0 or piece
            i += 1
            while True:
                letters = re.compile('[a-z]*[A-Z]?').match(symbol, i)[0]
                i, more = i + len(letters), not letters[-1:].isupper()
                length = _LENGTH.match(symbol, i)
                if not length:
                    i += symbol[i:i + 1] == '0'
                    break
                i = length.end() + int(length[0])
                if not more:
                    break
        else:
            i += 1
    return out


def throws(symbol):
    """Whether the symbol is a synchronous Swift function whose own type has an untyped throws."""
    return symbol.startswith(('_$s', '_$S')) and bool(_THROWS.search(_mask(symbol)))
