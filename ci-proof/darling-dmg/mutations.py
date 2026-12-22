# name, old, new
import subprocess, sys, shutil
tree, build, mutate = sys.argv[1:4]
src = tree + '/src/DiskImage.cpp'
shutil.copy(src, src + '.good')
M = [
 ('magic', 'be(header.magic) != 0x0100 || ', ''),
 ('name-length', 'header.diskName[0] >= sizeof(header.diskName)\n\t\t\t|| ', ''),
 ('no-data', 'dataSize == 0 || ', ''),
 ('sectors', 'dataSize % 512 != 0 || ', ''),
 ('tag-size', ' || (tagSize != 0 && tagSize != dataSize / 512 * 12)', ''),
 ('truncated', 'throw io_error("Truncated DiskCopy', 'return nullptr; throw io_error("Truncated DiskCopy'),
 ('trailing', 'if (file->length() > expected)', 'if (false)'),
 ('checksum', 'if (checksum != be(header.dataChecksum))', 'if (false)'),
 ('rotate', 'checksum >> 1 | checksum << 31', 'checksum << 1 | checksum >> 31'),
 ('no-hfs', 'throw function_not_implemented_error("No HFS volume', 'if (0) throw function_not_implemented_error("No HFS volume'),
]
failed = []
for name, old, new in M:
    shutil.copy(src + '.good', src)
    subprocess.check_call(['python3', '-I', mutate, src, old, new])
    b = subprocess.run(['cmake', '--build', build, '--target', 'DiskCopy42Test', '-j4'], capture_output=True, text=True)
    if b.returncode:
        print(name, 'BUILD FAILED', b.stderr[-500:]); failed.append(name); continue
    r = subprocess.run(['ctest', '--test-dir', build, '-R', 'DiskCopy42', '--output-on-failure'], capture_output=True, text=True, timeout=300)
    lines = r.stdout.splitlines()
    why = [l[:110] for l in lines if l.startswith('FAIL:') or 'ERROR:' in l or 'Timeout' in l][:2] or lines[-4:]
    print(name, 'caught' if r.returncode else 'SURVIVED', why if r.returncode else '', flush=True)
    if not r.returncode:
        failed.append(name)
shutil.copy(src + '.good', src)
sys.exit(1 if failed else 0)
