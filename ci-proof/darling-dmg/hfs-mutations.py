# Each check of the compressed HFS+ fix removed in turn; ClassicHFSReadPathTest must then fail.
import subprocess, sys
tree, build = sys.argv[1:3]
Z, H, A, F, S = [tree + '/src/' + n for n in ('HFSZlibReader.cpp', 'HFSHighLevelVolume.cpp', 'HFSAttributeBTree.cpp',
    'HFSFork.cpp', 'SubReader.cpp')]
M = [
 (Z, 'runLength > compressBound(RUN_LENGTH) || ', ''),
 (Z, ' || runStart + runLength > m_reader->length()', ''),
 (F, 'if (count <= 0 || offset >= be(m_fork.logicalSize))', 'if (offset >= be(m_fork.logicalSize))'),
 (S, 'if (count <= 0 || offset >= m_size)', 'if (offset >= m_size)'),
 (Z, 'numEntries > MAX_RUNS || ', ''),
 (Z, 'uncompressedSize > uint64_t(numEntries) * RUN_LENGTH', 'false'),
 (Z, 'if (uncompressedSize > RUN_LENGTH)', 'if (false)'),
 (Z, 'if (readRun(runIndex, waste, thistime, m_lastEnd) <= 0)', 'readRun(runIndex, waste, thistime, m_lastEnd); if (false)'),
 (Z, ' || status == Z_NEED_DICT', ''),
 (Z, ' || offset >= m_uncompressedSize', ''),
 (H, 'if (hdr->uncompressed_size > holder.size() - 16)', 'if (false)'),
 (H, 'catch (const io_error&)', 'catch (const std::logic_error&)'),
 (A, 'be(data->attrSize) > room - sizeof(*data)', 'false'),
]
good = {p: open(p).read() for p in (Z, H, A, F, S)}
failed = []
for path, old, new in M:
    if good[path].count(old) != 1:
        print('BAD PATTERN', old); failed.append(old); continue
    open(path, 'w').write(good[path].replace(old, new))
    b = subprocess.run(['cmake', '--build', build, '--target', 'ClassicHFSReadPathTest', '-j4'], capture_output=True, text=True)
    if b.returncode:
        print('BUILD FAILED', old, b.stderr[-300:]); failed.append(old)
    else:
        r = subprocess.run(['ctest', '--test-dir', build, '-R', 'ClassicHFSReadPath', '--timeout', '60', '--output-on-failure'], capture_output=True, text=True, timeout=300)
        lines = r.stdout.splitlines()
        why = [l[:110] for l in lines if 'fixture:' in l or 'ERROR:' in l or 'Timeout' in l][:2] or lines[-4:]
        print('caught ' if r.returncode else 'SURVIVED', repr(old)[:60], why if r.returncode else '', flush=True)
        if not r.returncode:
            failed.append(old)
    open(path, 'w').write(good[path])
sys.exit(1 if failed else 0)
