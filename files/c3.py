import sys, act, message_pb2 as pb
tag = sys.argv[1]; c = act.connect()
geo = lambda n: act.box("xdotool search --name '^%s$' getwindowgeometry 2>&1 | grep Position" % n, timeout=4).strip()
if c:
    c.hold(3); print('  before', geo('first'))
    c.click(200, 120); c.hold(1); print('  after a click on the title bar', geo('first'))
    c.click(700, 400); c.type('two'); c.ret(); c.hold(1); print('  second window got:', repr(act.box('cat /tmp/t2', timeout=4)))
    f = c.frames
    c.mouse(0, 200, 120); c.mouse(9, 200, 120)
    for i in range(1, 11): c.mouse(0, 200 + i * 10, 120 + i * 20)
    c.hold(0.5); print('  while dragging', geo('first'), 'frames', c.frames - f); c.mouse(10, 300, 320); c.hold(1); print('  after the drag', geo('first'))
    c.click(800, 450); c.type('again'); c.ret(); c.hold(1); print('  second window got:', repr(act.box('cat /tmp/t2', timeout=4))); f = c.frames; r = c.hold(3); print('  frames in the next 3 s', c.frames - f, 'ended', r); c.pic(tag); c.close()
