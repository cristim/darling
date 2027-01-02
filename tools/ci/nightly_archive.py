#!/usr/bin/env python3
"""Deterministic tar/gzip, SHA-256, JSON, hygiene, and manifest helpers for nightly macOS userland builds."""
import gzip, hashlib, json, os, re, shutil, subprocess, sys, tarfile

HOME_LEAK_RE = re.compile(r"(/Users/[A-Za-z0-9._-]+|/home/[A-Za-z0-9._-]+)")
SAFE_NAME_RE = re.compile(r"^[A-Za-z0-9._-]+$")
SAFE_HEX_RE = re.compile(r"^[0-9a-f]{64}$")
TAB_LINE_RE = re.compile(r"^([0-9a-f]{64})  (\S+)  (\S+)$")


def die(msg, code=1):
    sys.stderr.write("nightly-macos-userland: FAIL: " + msg + "\n")
    sys.exit(code)


def read_text(path, label=None):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return f.read()
    except (OSError, UnicodeDecodeError) as e:
        die("cannot read %s: %s" % (label or os.path.basename(path), e))


def read_json(path):
    try:
        obj = json.loads(read_text(path, path))
    except json.JSONDecodeError as e:
        die("malformed JSON in %s: %s" % (path, e))
    if not isinstance(obj, dict):
        die("expected JSON object in %s" % path)
    return obj


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def is_safe_rel(rel, allow_trailing_slash=False):
    if not rel or "\x00" in rel or rel.startswith("/") or "\\" in rel:
        return False
    if allow_trailing_slash and rel.endswith("/"):
        rel = rel[:-1]
        if not rel:
            return False
    return all(p not in ("", ".", "..") for p in rel.split("/"))


def strip_dot_slash(name):
    while name.startswith("./"):
        name = name[2:]
    return name


def check_no_home_leak(label, text):
    m = HOME_LEAK_RE.search(text)
    if m:
        die("%s contains a home-directory path leak (%s)" % (label, m.group(1)))


def check_tar_safe(tar_path):
    names, seen = [], set()
    try:
        with tarfile.open(tar_path, "r:gz") as tf:
            for member in tf.getmembers():
                raw = member.name
                name = strip_dot_slash(raw)
                if name in (".", ""):
                    continue
                if member.isblk() or member.ischr() or member.isfifo() or member.isdev() or member.islnk():
                    die("archive %s contains forbidden member type %r" % (os.path.basename(tar_path), raw))
                if not is_safe_rel(name, allow_trailing_slash=member.isdir()):
                    die("archive %s contains unsafe path %r" % (os.path.basename(tar_path), raw))
                norm = name.rstrip("/")
                if norm in seen:
                    die("archive %s contains duplicate path %r" % (os.path.basename(tar_path), raw))
                seen.add(norm)
                if member.issym():
                    link = member.linkname
                    if not link or "\x00" in link or link.startswith("/"):
                        die("archive %s contains unsafe symlink %r -> %r" % (os.path.basename(tar_path), raw, link))
                    resolved = os.path.normpath(os.path.join(os.path.dirname(norm), link))
                    if resolved == ".." or resolved.startswith("../") or resolved.startswith("/"):
                        die("archive %s symlink escapes root %r -> %r" % (os.path.basename(tar_path), raw, link))
                names.append(norm if not member.isdir() else name)
    except (tarfile.TarError, OSError) as e:
        die("invalid archive %s: %s" % (os.path.basename(tar_path), e))
    return names


def make_deterministic_tar(src_dir, out_tar):
    with open(out_tar, "wb") as raw:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw, mtime=0) as gz:
            with tarfile.open(fileobj=gz, mode="w", format=tarfile.PAX_FORMAT) as tf:
                for root, dirs, files in os.walk(src_dir, followlinks=False):
                    dirs.sort()
                    files.sort()
                    entries = sorted([d for d in dirs if os.path.islink(os.path.join(root, d))] + files)
                    for name in entries:
                        full = os.path.join(root, name)
                        rel = os.path.relpath(full, src_dir)
                        if not is_safe_rel(rel):
                            die("refusing to pack unsafe relative path %r" % rel)
                        info = tf.gettarinfo(full, arcname=rel)
                        info.uid = info.gid = info.mtime = 0
                        info.uname = info.gname = ""
                        if os.path.islink(full):
                            tf.addfile(info)
                        elif info.isreg():
                            with open(full, "rb") as f:
                                tf.addfile(info, f)
                        else:
                            die("refusing to pack unsupported entry %r" % rel)


def write_json(path, obj):
    text = json.dumps(obj, indent=2, sort_keys=True) + "\n"
    check_no_home_leak(os.path.basename(path), text)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def md_cell(text):
    return str(text).replace("\r", " ").replace("\n", " ").replace("\t", " ").replace("|", "\\|")


def host_lipo_archs(path):
    if not shutil.which("lipo"):
        return None
    p = subprocess.run(["lipo", "-archs", path], capture_output=True, text=True)
    return p.stdout.strip().split() if p.returncode == 0 else None


def verify_guest_manifest(payload, manifest_path):
    text = read_text(manifest_path, "manifest.txt")
    check_no_home_leak("manifest.txt", text)
    if "_elfcalls" in text:
        die("manifest.txt reports forbidden _elfcalls reference")
    lines = [l.strip() for l in text.splitlines() if l.strip() and not l.startswith("#")]
    if not lines:
        die("manifest.txt is empty")
    tab_entries = [TAB_LINE_RE.match(l) for l in lines]
    if all(tab_entries):
        for m in tab_entries:
            want_sha, _, rel = m.groups()
            if not is_safe_rel(rel):
                die("unsafe manifest path %r" % rel)
            full = os.path.join(payload, rel)
            if not os.path.isfile(full) or os.path.islink(full):
                die("manifest target missing: %s" % rel)
            got = sha256_file(full)
            if got != want_sha:
                die("manifest SHA-256 mismatch for %s: got %s, want %s" % (rel, got, want_sha))
        return len(tab_entries)
    kv = {}
    for l in lines:
        k, sep, v = l.partition(" ")
        if not sep:
            die("malformed manifest line: %r" % l)
        kv[k] = v.strip()
    want_sha = kv.get("sha256", "")
    if not SAFE_HEX_RE.fullmatch(want_sha):
        die("manifest missing valid sha256")
    install_name = kv.get("install_name", "").lstrip("/")
    if not install_name or not is_safe_rel(install_name):
        die("manifest missing valid install_name")
    target = os.path.join(payload, install_name)
    if not os.path.isfile(target) or os.path.islink(target):
        die("manifest target missing: %s" % install_name)
    got = sha256_file(target)
    if got != want_sha:
        die("manifest SHA-256 mismatch for %s: got %s, want %s" % (install_name, got, want_sha))
    return 1
