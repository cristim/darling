import subprocess, sys, shutil
tree, build = sys.argv[1:3]
I, D = tree + '/src/ISO9660Volume.cpp', tree + '/src/DiskImage.cpp'
M = [
 # directory limit, loop check, CE limit, Rock Ridge over Joliet, HFS before ISO
 (I, 'if (node.size() > MaxDirectorySize)', 'if (false)'),
 (I, 'if (memory > MaxDirectoryMemory)', 'if (false)'),
 (I, 'throw io_error("ISO 9660 directory loop")', '(void)0'),
 (I, 'continuations == MaxContinuations || ', ''),
 (I, ' || next.size > SectorSize', ''),
 (I, 'if (!m_rockRidge && joliet)', 'if (joliet)'),
 (D, '\tfor (size_t i = 0; i < parts.size(); i++)\n\t{\n\t\tif (parts[i].type == "Apple_HFS"', '\tif (openIfISO9660(image.file, image)) return;\n\tfor (size_t i = 0; i < parts.size(); i++)\n\t{\n\t\tif (parts[i].type == "Apple_HFS"'),
 (I, 'extent.offset > length || ', ''),
 (I, 'extent.size > length - extent.offset', 'false'),
 (I, 'extent.size && (', '('),
 (I, 'length < RecordHeaderSize + 1 || ', ''),
 (I, 'length > available - at ||', ''),
 (I, '||\n\t\t\t\t\t\tRecordHeaderSize + record[32] > length', ''),
 (I, 'if (record[26] || record[27])', 'if (false)'),
 (I, 'raw != section || ', ''),
 (I, '\t\tif (!section.empty())\n\t\t\tthrow', '\t\tif (false)\n\t\t\tthrow'),
 (I, 'if (file.directory())\n', 'if (false)\n'),
 (I, 'if (le16(descriptor + 128) != SectorSize)', 'if (false)'),
 (I, ' || !(root[25] & Directory)', ''),
 (I, 'if (!found)\n', 'if (false)\n'),
 (I, ' || name == ".."', ''),
 (I, " || name.find('/') != std::string::npos", ''),
 (I, 'length < 4 || ', ''),
 (I, ' || length > area.size() - at', ''),
 (I, ' || p[at + 1] > length - at - 2', ''),
 (I, 'if (entry.target.size() > MaxLinkTarget)', 'if (false)'),
 (I, 'if (entry.name.size() > MaxName)', 'if (false)'),
 (I, 'if (self[0] < sizeof(self))', 'if (false)'),
 (I, ' + record[1]) * SectorSize', ') * SectorSize'),
 (I, ' + m_skip;', ';'),
 (I, ' || (record[25] & Associated)', ''),
 (I, 'children.emplace(name, std::move(file))', 'children.insert_or_assign(name, std::move(file))'),
 (I, 'file.extents.push_back(node.extents.front());', ''),
 (I, 'offset -= extent.size;\n', ''),
 (I, 'if (entry.relocated)', 'if (false)'),
 (I, 'if (entry.childBlock)', 'if (false)'),
 (I, 'separate = !(flags & (1 | 8));', 'separate = true;'),
 (I, 'entry.permissions = le32(p + 4) & 0777;', 'entry.permissions = 0444;'),
 (I, 'entry.compressed = true;', ';'),
 (I, 'if (!root.hasPermissions)', 'if (false)'),
 (I, 'RecordHeaderSize + 15', 'RecordHeaderSize + 1'),
 (I, 'if (found != m_cache.end())', 'if (false)'),
 (I, 'offset > length || uint64_t(count) > length - offset || ', ''),
 (I, 'DirectoryCost = 1024', 'DirectoryCost = 0'),
 (I, 'extent.offset + offset);', 'uint32_t(extent.offset + offset));'),
 (D, 'catch (const std::runtime_error&)', 'catch (const std::logic_error&)'),
 (D, ' || openIfISO9660(image.file, image))\n', ')\n'),
 (D, 'if (openIfISO9660(partition, image))', 'if (false)'),
 (D, '&& openIfISO9660(image.file, image))', '&& false)'),
]
good = {p: open(p).read() for p in (I, D)}
failed = []
for path, old, new in M:
    name = repr(old)[:60]
    if good[path].count(old) != 1:
        print('BAD PATTERN', name); failed.append(name); continue
    open(path, 'w').write(good[path].replace(old, new))
    b = subprocess.run(['cmake', '--build', build, '--target', 'ISO9660Test', '-j4'], capture_output=True, text=True)
    if b.returncode:
        print('BUILD FAILED', name, b.stderr[-300:]); failed.append(name)
    else:
        r = subprocess.run(['ctest', '--test-dir', build, '-R', 'ISO9660', '--output-on-failure'], capture_output=True, text=True, timeout=300)
        lines = r.stdout.splitlines()
        why = [l[:110] for l in lines if 'FAIL:' in l or 'ERROR:' in l or 'Timeout' in l][:2] or lines[-4:]
        print('caught ' if r.returncode else 'SURVIVED', name, why if r.returncode else '', flush=True)
        if not r.returncode:
            failed.append(name)
    open(path, 'w').write(good[path])
sys.exit(1 if failed else 0)
