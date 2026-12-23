# exit 0 pass, 1 fail, 77 skipped (not a pass)
import sys, traceback
def done(verdict, reason=''):
    sys.stdout.write('RESULT %s %s\n' % (verdict, reason))
    sys.stdout.flush()
    sys.exit({'PASS': 0, 'SKIP': 77}.get(verdict, 1))
def run(main):
    try:
        done('PASS', main() or '')
    except SystemExit:
        raise
    except BaseException as e:
        traceback.print_exc()
        done('FAIL', ('%s: %s' % (type(e).__name__, e)).replace('\n', ' ')[:300])
def main():
    import _scproxy
    # SCDynamicStoreCopyProxies asks configd; without an answer this is None
    settings = _scproxy._get_proxy_settings()
    assert isinstance(settings, dict) and 'exclude_simple' in settings, repr(settings)
    return 'proxy settings from the dynamic store'
run(main)
