# focus.py <tag>: clicks from window to window and types in each (13387)
import os, sys, act, time, message_pb2 as pb
tag = sys.argv[1]; c = act.connect()
act_ = lambda: act.box('xdotool getactivewindow getwindowname 2>&1').strip()[:60]
if c:
    print('  login OK', [(d.width, d.height) for d in c.info.displays], 'ended', c.hold(4))
    names = {'editor': (300, 250), 'terminal': (950, 200), 'browser': (300, 600)}; bad = 0; want = {k: '' for k in names}
    order = ['editor', 'terminal', 'browser', 'editor', 'browser', 'terminal', 'menu', 'editor', 'desktop', 'browser', 'menu', 'terminal', 'editor', 'menu', 'browser', 'desktop', 'terminal']
    for i, n in enumerate(order):
        if n == 'menu':
            c.click(20, 782); r = c.hold(1.5); c.type('calc'); c.hold(1)
            if i == 6: c.pic(tag + '-menu')
            c.key(control_key=pb.Escape); r = c.hold(0.7) or r
        elif n == 'desktop': c.click(1200, 560); r = c.hold(0.7)
        else:
            c.click(*names[n]); r = c.hold(0.7); w = 'x%d ' % i; c.type(w); want[n] += w; r = c.hold(0.7) or r
        print('  %2d click on %-8s active window: %r%s' % (i, n, act_(), ' ENDED %s' % (r,) if r else ''))
        if r: break
    c.click(*names['editor']); c.key(chr=ord('s'), modifiers=[pb.Control]); c.click(*names['terminal']); c.ret(); c.hold(1.5); c.pic(tag + '-end')
    got = {'editor': act.box('cat ~/x.txt'), 'terminal': act.box('cat /tmp/term'), 'browser': act.box("wmctrl -l | grep -o 'T:.*' | head -1")[2:]}
    for k in names: g = got[k].replace('\n', ''); print('  %-8s typed %r, has %r %s' % (k, want[k], g, 'OK' if want[k].strip() in g else 'DIFFERENT'))
    c.close()
