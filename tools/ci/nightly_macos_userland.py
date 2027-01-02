#!/usr/bin/env python3
"""Build, assemble, and verify nightly macOS-host Darling userland artifacts.

Commands:
  guest <arm64|x86_64|i386|ppc> <out_dir>
  engine <arm64|x86_64> <out_dir>
  assemble <in_dir> <out_dir> [--strict] [--commit SHA] [--date YYYYMMDD]
  verify <nightly_dir>
"""
import datetime, os, re, shutil, subprocess, sys, tarfile, tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nightly_archive import (  # noqa: E402
    SAFE_HEX_RE, SAFE_NAME_RE, check_no_home_leak, check_tar_safe, die, host_lipo_archs,
    is_safe_rel, make_deterministic_tar, md_cell, read_json, read_text, sha256_file,
    verify_guest_manifest, write_json,
)

EXPECTED_GUESTS = ("arm64", "x86_64", "i386", "ppc")
EXPECTED_ENGINES = ("arm64", "x86_64")
EXPECTED_COMPONENTS = tuple("guest/" + a for a in EXPECTED_GUESTS) + tuple("engine/" + a for a in EXPECTED_ENGINES)
VALID_STATES = ("built", "partial", "absent", "failed")
SAFE_COMMIT_RE = re.compile(r"^[0-9a-f]{7,40}$")
SAFE_DATE_RE = re.compile(r"^[0-9]{8}$")


def run_with_status(component, status_path, fn):
    try:
        fn()
    except SystemExit as e:
        if e.code not in (0, None) and not os.path.isfile(status_path):
            write_json(status_path, {"component": component, "state": "failed", "reason": "exited %s" % e.code})
        raise
    except Exception as e:
        write_json(status_path, {"component": component, "state": "failed", "reason": str(e)[:200]})
        die("%s: %s" % (component, e))


def fail_status(component, status_path, msg):
    write_json(status_path, {"component": component, "state": "failed", "reason": msg[:200]})
    die("%s: %s" % (component, msg))


def cmd_guest(src, arch, out_dir):
    if arch not in EXPECTED_GUESTS:
        die("unsupported guest arch %r (expected one of %s)" % (arch, ", ".join(EXPECTED_GUESTS)), 64)
    os.makedirs(out_dir, exist_ok=True)
    component = "guest/" + arch
    status_path = os.path.join(out_dir, "status.json")

    def work():
        userland_dir = os.path.join(src, "src/startup/mldr/macos/userland")
        full_recipe = os.path.join(userland_dir, "build_userland.sh")
        dh_recipe = os.path.join(userland_dir, "build_darlinghost.sh")
        if not os.path.isfile(full_recipe) and not os.path.isfile(dh_recipe):
            write_json(status_path, {
                "component": component, "state": "absent",
                "reason": "not in this tree: build_userland.sh / build_darlinghost.sh",
            })
            print("absent   %s  not in this tree: build_userland.sh / build_darlinghost.sh" % component)
            return
        payload = os.path.join(out_dir, "payload")
        os.makedirs(payload, exist_ok=True)
        if os.path.isfile(full_recipe):
            state, reason = "built", ""
            p = subprocess.run(["/bin/bash", full_recipe, "--arch", arch, "--out", payload], cwd=src)
            if p.returncode != 0:
                fail_status(component, status_path, "build_userland.sh exited %d" % p.returncode)
        else:
            state, reason = "partial", "only libdarlinghost built; build_userland.sh not in this tree"
            with tempfile.TemporaryDirectory(prefix="dh-build-") as tmp:
                p = subprocess.run(["/bin/bash", dh_recipe, arch, tmp], cwd=src)
                if p.returncode != 0:
                    fail_status(component, status_path, "build_darlinghost.sh exited %d" % p.returncode)
                arch_dir = os.path.join(tmp, arch)
                if not os.path.isdir(arch_dir):
                    fail_status(component, status_path, "build_darlinghost.sh left no %s output directory" % arch)
                shutil.copytree(arch_dir, payload, symlinks=True, dirs_exist_ok=True,
                                ignore=lambda d, names: ["work"] if os.path.realpath(d) == os.path.realpath(arch_dir) else [])
        manifest = os.path.join(payload, "manifest.txt")
        if not os.path.isfile(manifest):
            fail_status(component, status_path, "missing manifest.txt")
        verify_guest_manifest(payload, manifest)
        archive_name = "guest-%s.tar.gz" % arch
        archive_path = os.path.join(out_dir, archive_name)
        make_deterministic_tar(payload, archive_path)
        file_count = len(check_tar_safe(archive_path))
        if file_count < 2:
            fail_status(component, status_path, "payload contains no artifact beyond manifest.txt")
        obj = {
            "component": component, "state": state, "arch": arch, "archive": archive_name,
            "archive_sha256": sha256_file(archive_path), "manifest_sha256": sha256_file(manifest),
            "file_count": file_count,
        }
        if reason:
            obj["reason"] = reason
        write_json(status_path, obj)
        print("%-8s %s  %s (%d files)" % (state, component, archive_name, file_count))

    run_with_status(component, status_path, work)


def cmd_engine(src, host_arch, out_dir):
    if host_arch not in EXPECTED_ENGINES:
        die("unsupported host engine arch %r (expected one of %s)" % (host_arch, ", ".join(EXPECTED_ENGINES)), 64)
    os.makedirs(out_dir, exist_ok=True)
    component = "engine/" + host_arch
    status_path = os.path.join(out_dir, "status.json")

    def work():
        candidates = (
            ("dmac", "src/startup/mldr/macos/dmac/build.sh", "env_out"),
            ("darlinghost", "src/desktop-integration/darlinghost/tools/build_host.sh", "pos_arch_out"),
        )
        present = [c for c in candidates if os.path.isfile(os.path.join(src, c[1]))]
        absent = [c[0] for c in candidates if not os.path.isfile(os.path.join(src, c[1]))]
        if not present:
            write_json(status_path, {
                "component": component, "state": "absent",
                "reason": "not in this tree: no macOS host engine build scripts present",
                "absent_parts": absent,
            })
            print("absent   %s  no macOS host engine build scripts in this tree" % component)
            return
        payload = os.path.join(out_dir, "payload")
        os.makedirs(payload, exist_ok=True)
        manifest_lines = []
        for name, rel, mode in present:
            part_out = os.path.join(payload, name)
            os.makedirs(part_out, exist_ok=True)
            script = os.path.join(src, rel)
            if mode == "pos_arch_out":
                cmd, env = ["/bin/bash", script, host_arch, part_out], dict(os.environ)
            else:
                cmd, env = ["/bin/bash", script], dict(os.environ, OUT=part_out, HOST_ARCH=host_arch)
            p = subprocess.run(cmd, cwd=src, env=env)
            if p.returncode != 0:
                fail_status(component, status_path, "%s exited %d" % (rel, p.returncode))
            built = []
            for root, dirs, files in os.walk(part_out, followlinks=False):
                dirs.sort()
                files.sort()
                for fn in files:
                    full = os.path.join(root, fn)
                    if os.path.isfile(full) and not os.path.islink(full):
                        built.append(full)
            if not built:
                fail_status(component, status_path, "%s produced no files" % name)
            for full in built:
                rel_f = os.path.relpath(full, payload)
                archs = host_lipo_archs(full)
                manifest_lines.append("%s  %s  %s" % (sha256_file(full), ",".join(archs) if archs else "data", rel_f))
        manifest_path = os.path.join(payload, "manifest.txt")
        manifest_text = "\n".join(manifest_lines) + "\n"
        check_no_home_leak("engine manifest.txt", manifest_text)
        with open(manifest_path, "w", encoding="utf-8") as f:
            f.write(manifest_text)
        archive_name = "engine-%s.tar.gz" % host_arch
        archive_path = os.path.join(out_dir, archive_name)
        make_deterministic_tar(payload, archive_path)
        file_count = len(check_tar_safe(archive_path))
        state = "built" if not absent else "partial"
        obj = {
            "component": component, "state": state, "host_arch": host_arch, "archive": archive_name,
            "archive_sha256": sha256_file(archive_path), "manifest_sha256": sha256_file(manifest_path),
            "file_count": file_count,
        }
        if absent:
            obj["absent_parts"] = absent
            obj["reason"] = "missing in this tree: " + ", ".join(absent)
        write_json(status_path, obj)
        print("%-8s %s  %s (%d files)" % (state, component, archive_name, file_count))

    run_with_status(component, status_path, work)


def parse_assemble_args(args):
    if len(args) < 2:
        die("usage: assemble <in_dir> <out_dir> [--strict] [--commit SHA] [--date YYYYMMDD]", 64)
    in_dir, out_dir, strict, commit = args[0], args[1], False, "unknown"
    date = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d")
    i = 2
    while i < len(args):
        if args[i] == "--strict":
            strict = True
            i += 1
        elif args[i] == "--commit" and i + 1 < len(args) and SAFE_COMMIT_RE.fullmatch(args[i + 1]):
            commit = args[i + 1]
            i += 2
        elif args[i] == "--date" and i + 1 < len(args) and SAFE_DATE_RE.fullmatch(args[i + 1]):
            date = args[i + 1]
            i += 2
        else:
            die("invalid assemble argument %r" % args[i], 64)
    return in_dir, out_dir, strict, commit, date


def cmd_assemble(args):
    in_dir, out_dir, strict, commit, date = parse_assemble_args(args)
    if not os.path.isdir(in_dir):
        die("input directory does not exist: %s" % in_dir)
    os.makedirs(out_dir, exist_ok=True)
    found = {}
    for root, dirs, files in os.walk(in_dir):
        dirs.sort()
        if "status.json" in files:
            spath = os.path.join(root, "status.json")
            data = read_json(spath)
            comp, state = data.get("component"), data.get("state")
            if not isinstance(comp, str) or comp not in EXPECTED_COMPONENTS:
                die("unexpected component %r in %s" % (comp, spath))
            if not isinstance(state, str) or state not in VALID_STATES:
                die("invalid state %r for %s" % (state, comp))
            if comp in found:
                die("duplicate status.json for %s" % comp)
            found[comp] = (root, data)
    missing = [c for c in EXPECTED_COMPONENTS if c not in found]
    if missing:
        die("missing status.json for expected components: " + ", ".join(missing))
    failed = [c for c in EXPECTED_COMPONENTS if found[c][1]["state"] == "failed"]
    if failed:
        die("component build failed: " + ", ".join(failed))

    with tempfile.TemporaryDirectory(prefix="nightly-stage-") as stage:
        manifest_components, counts = {}, {"built": 0, "partial": 0, "absent": 0}
        txt_lines = ["# Darling macOS userland nightly", "commit=%s" % commit, "date=%s" % date, ""]
        for comp in EXPECTED_COMPONENTS:
            cdir, data = found[comp]
            state = data["state"]
            entry = {"state": state}
            if state in ("built", "partial"):
                arch_name, want_sha = data.get("archive"), data.get("archive_sha256")
                if not isinstance(arch_name, str) or not SAFE_NAME_RE.fullmatch(arch_name):
                    die("unsafe archive name %r for %s" % (arch_name, comp))
                if not isinstance(want_sha, str) or not SAFE_HEX_RE.fullmatch(want_sha):
                    die("invalid archive_sha256 %r for %s" % (want_sha, comp))
                arch_path = os.path.join(cdir, arch_name)
                if not os.path.isfile(arch_path):
                    die("missing archive %s for %s" % (arch_name, comp))
                got_sha = sha256_file(arch_path)
                if got_sha != want_sha:
                    die("SHA-256 mismatch for %s: got %s, manifest has %s" % (comp, got_sha, want_sha))
                members = check_tar_safe(arch_path)
                if not members:
                    die("archive %s for %s is empty" % (arch_name, comp))
                dest_rel = comp + ".tar.gz"
                dest_path = os.path.join(stage, dest_rel)
                os.makedirs(os.path.dirname(dest_path), exist_ok=True)
                shutil.copy2(arch_path, dest_path)
                entry.update({"archive": dest_rel, "archive_sha256": got_sha, "file_count": len(members)})
                if "absent_parts" in data:
                    entry["absent_parts"] = data["absent_parts"]
                if "reason" in data:
                    entry["reason"] = str(data["reason"])
                txt_lines.append("%-8s %-14s %s  %s" % (state, comp, got_sha, dest_rel))
            else:
                reason = str(data.get("reason", "absent"))
                entry["reason"] = reason
                txt_lines.append("%-8s %-14s %s" % (state, comp, reason))
            counts[state] += 1
            manifest_components[comp] = entry

        if strict and (counts["absent"] > 0 or counts["partial"] > 0):
            die("--strict failed: %(built)d built, %(partial)d partial, %(absent)d absent" % counts)

        short = commit[:10] if commit != "unknown" else "unknown"
        tar_name = "darling-macos-userland-%s-%s.tar.gz" % (short, date)
        write_json(os.path.join(stage, "MANIFEST.json"), {
            "schema": 1, "commit": commit, "date": date, "archive": tar_name,
            "strict": strict, "summary": counts, "components": manifest_components,
        })
        txt_text = "\n".join(txt_lines) + "\n"
        check_no_home_leak("MANIFEST.txt", txt_text)
        with open(os.path.join(stage, "MANIFEST.txt"), "w", encoding="utf-8") as f:
            f.write(txt_text)
        tar_out = os.path.join(out_dir, tar_name)
        make_deterministic_tar(stage, tar_out)
        for fn in ("MANIFEST.json", "MANIFEST.txt"):
            shutil.copy2(os.path.join(stage, fn), os.path.join(out_dir, fn))
        sums_text = "\n".join([
            "%s  %s" % (sha256_file(tar_out), tar_name),
            "%s  MANIFEST.json" % sha256_file(os.path.join(out_dir, "MANIFEST.json")),
            "%s  MANIFEST.txt" % sha256_file(os.path.join(out_dir, "MANIFEST.txt")),
        ]) + "\n"
        check_no_home_leak("SHA256SUMS", sums_text)
        with open(os.path.join(out_dir, "SHA256SUMS"), "w", encoding="utf-8") as f:
            f.write(sums_text)
        print("assembled %s: %d built, %d partial, %d absent" % (tar_name, counts["built"], counts["partial"], counts["absent"]))
        summary_file = os.environ.get("GITHUB_STEP_SUMMARY")
        if summary_file:
            with open(summary_file, "a", encoding="utf-8") as sf:
                sf.write("### macOS userland nightly (%s, %s)\n\n" % (md_cell(short), md_cell(date)))
                sf.write("%(built)d built, %(partial)d partial, %(absent)d absent\n\n" % counts)
                sf.write("| component | state | detail |\n|---|---|---|\n")
                for comp in EXPECTED_COMPONENTS:
                    e = manifest_components[comp]
                    detail = e.get("archive_sha256", e.get("reason", ""))
                    if e["state"] == "partial" and e.get("reason"):
                        detail = "%s (%s)" % (e.get("archive_sha256", ""), e["reason"])
                    sf.write("| %s | %s | %s |\n" % (md_cell(comp), md_cell(e["state"]), md_cell(detail)))


def cmd_verify(nightly_dir):
    if not os.path.isdir(nightly_dir):
        die("nightly directory does not exist: %s" % nightly_dir)
    for req in ("MANIFEST.json", "MANIFEST.txt", "SHA256SUMS"):
        p = os.path.join(nightly_dir, req)
        if not os.path.isfile(p) or os.path.getsize(p) == 0:
            die("missing or empty %s" % req)
        check_no_home_leak(req, read_text(p, req))
    sums = {}
    for line in read_text(os.path.join(nightly_dir, "SHA256SUMS"), "SHA256SUMS").splitlines():
        if not line:
            continue
        parts = line.split("  ", 1)
        if len(parts) != 2 or not SAFE_HEX_RE.fullmatch(parts[0]) or not is_safe_rel(parts[1]):
            die("malformed SHA256SUMS line: %r" % line)
        if parts[1] in sums:
            die("duplicate SHA256SUMS entry: %s" % parts[1])
        target = os.path.join(nightly_dir, parts[1])
        if not os.path.isfile(target):
            die("SHA256SUMS target missing: %s" % parts[1])
        if sha256_file(target) != parts[0]:
            die("SHA-256 mismatch for %s" % parts[1])
        sums[parts[1]] = parts[0]
    manifest = read_json(os.path.join(nightly_dir, "MANIFEST.json"))
    tar_name = manifest.get("archive")
    if not isinstance(tar_name, str) or not SAFE_NAME_RE.fullmatch(tar_name) or tar_name not in sums:
        die("MANIFEST.json archive %r missing from SHA256SUMS" % tar_name)
    for req in ("MANIFEST.json", "MANIFEST.txt"):
        if req not in sums:
            die("%s missing from SHA256SUMS" % req)
    comps = manifest.get("components")
    if not isinstance(comps, dict) or set(comps.keys()) != set(EXPECTED_COMPONENTS):
        die("MANIFEST.json components mismatch")
    tar_path = os.path.join(nightly_dir, tar_name)
    members = set(check_tar_safe(tar_path))
    counts = {"built": 0, "partial": 0, "absent": 0}
    with tarfile.open(tar_path, "r:gz") as tf, tempfile.TemporaryDirectory(prefix="nightly-ver-") as tmp:
        for req in ("MANIFEST.json", "MANIFEST.txt"):
            if req not in members:
                die("tarball %s missing %s" % (tar_name, req))
            with open(os.path.join(nightly_dir, req), "rb") as f:
                outer = f.read()
            if tf.extractfile(req).read() != outer:
                die("inner %s does not match outer %s" % (req, req))
        for comp in EXPECTED_COMPONENTS:
            e = comps[comp]
            if not isinstance(e, dict) or e.get("state") not in ("built", "partial", "absent"):
                die("component %s has non-verifiable entry" % comp)
            state = e["state"]
            counts[state] += 1
            if state in ("built", "partial"):
                rel, want_sha, want_n = e.get("archive"), e.get("archive_sha256"), e.get("file_count")
                if rel != comp + ".tar.gz" or rel not in members:
                    die("tarball %s missing or mismatched component archive %r" % (tar_name, rel))
                if not isinstance(want_sha, str) or not SAFE_HEX_RE.fullmatch(want_sha):
                    die("component %s has invalid archive_sha256" % comp)
                if not isinstance(want_n, int) or isinstance(want_n, bool) or want_n <= 0:
                    die("component %s has invalid file_count" % comp)
                inner_path = os.path.join(tmp, os.path.basename(rel))
                with tf.extractfile(rel) as src_f, open(inner_path, "wb") as dst_f:
                    shutil.copyfileobj(src_f, dst_f)
                if sha256_file(inner_path) != want_sha:
                    die("inner archive SHA-256 mismatch for %s" % comp)
                if len(check_tar_safe(inner_path)) != want_n:
                    die("inner archive file_count mismatch for %s" % comp)
    if manifest.get("summary") != counts:
        die("MANIFEST.json summary mismatch: got %r, expected %r" % (manifest.get("summary"), counts))
    print("verify   OK  %s (%d components checked)" % (tar_name, len(EXPECTED_COMPONENTS)))


def main():
    if len(sys.argv) < 3:
        die("usage: nightly_macos_userland.py <src> <guest|engine|assemble|verify> ...", 64)
    src, cmd, rest = sys.argv[1], sys.argv[2], sys.argv[3:]
    if cmd == "guest" and len(rest) == 2:
        cmd_guest(src, rest[0], rest[1])
    elif cmd == "engine" and len(rest) == 2:
        cmd_engine(src, rest[0], rest[1])
    elif cmd == "assemble":
        cmd_assemble(rest)
    elif cmd == "verify" and len(rest) == 1:
        cmd_verify(rest[0])
    else:
        die("usage: nightly_macos_userland.py <src> <guest|engine|assemble|verify> ...", 64)


if __name__ == "__main__":
    main()
