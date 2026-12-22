# headers.py <darling tree>: check out the submodules that dangling header links of the SDK point into.
import os, subprocess, sys
tree = os.path.realpath(sys.argv[1])
def git(*args):
    return subprocess.run(['git', '-C', tree] + list(args), capture_output=True, text=True, check=True).stdout
modules = [l.split()[1] for l in git('config', '-f', '.gitmodules', '--get-regexp', r'\.path$').splitlines()]
roots = ['Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk', 'framework-include',
         'framework-private-include']
done = set()
wanted = {'src/external/libcxx'}
for _ in range(6):
    wanted -= done
    if wanted:
        print('submodules:', ' '.join(sorted(wanted)), flush=True)
        subprocess.run(['git', '-C', tree, 'submodule', 'update', '--init', '--recursive', '--depth', '1', '--jobs', '8', '-q', '--']
                       + sorted(wanted), check=True)
        done |= wanted
    wanted = set()
    listed = subprocess.run(['find', '-L'] + [os.path.join(tree, r) for r in roots if os.path.isdir(os.path.join(tree, r))]
                            + ['-type', 'l'], capture_output=True, text=True).stdout
    for link in listed.splitlines():
        target = os.path.relpath(os.path.realpath(link), tree)
        wanted |= {m for m in modules if target == m or target.startswith(m + '/')}
    wanted -= done
    if not wanted:
        break
print(len(done), 'submodules checked out')
