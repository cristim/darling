# sqlite3 and curses load and work
import os, sys, tempfile, traceback

def main():
    import sqlite3
    path = os.path.join(tempfile.mkdtemp(prefix='applebump.'), 'test.db')
    db = sqlite3.connect(path)
    db.execute('create table t (n integer, s text)')
    db.executemany('insert into t values (?, ?)', [(1, u'one'), (2, u'zwei \u00fc')])
    db.commit()
    db.close()
    rows = sqlite3.connect(path).execute('select n, s from t order by n desc').fetchall()
    assert rows == [(2, u'zwei \u00fc'), (1, u'one')], rows
    import curses
    import curses.panel
    curses.setupterm('xterm', 1)
    assert curses.tigetstr('clear'), 'no clear sequence for xterm'
    return 'sqlite3 %s, curses %s' % (sqlite3.sqlite_version, curses.version)

try:
    print('RESULT PASS %s' % main())
except Exception as e:
    traceback.print_exc()
    print('RESULT FAIL %s: %s' % (type(e).__name__, e))
    sys.exit(1)
