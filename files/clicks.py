# clicks.py <tag>: moves, clicks and types as the platform in RD_PLATFORM
import os, sys, act, time, message_pb2 as pb
c = act.connect()
if c:
    r = c.hold(6); print('  as', os.environ.get('RD_PLATFORM', 'Linux'), 'displays', [(d.x, d.y, d.width, d.height, d.name) for d in c.info.displays], 'frames', c.frames, 'ended', r); c.pic(sys.argv[1])
    for i in range(10): c.mouse(0, 300 + i * 20, 200 + i * 10)
    r = c.hold(2); print('  after moves: ended', r)
    for n, (x, y) in enumerate(((400, 250), (600, 300), (28, 772), (500, 320))):
        try: c.click(x, y); r = c.hold(2)
        except OSError as e: r = repr(e)
        print('  after click', n + 1, 'at', (x, y), 'ended', r)
        if r: break
    if not r: c.type('abc'); c.ret(); print('  after typing: ended', c.hold(2), 'typed', repr(act.box('cat /tmp/typed'))); c.pic(sys.argv[1] + '-2'); c.close()
