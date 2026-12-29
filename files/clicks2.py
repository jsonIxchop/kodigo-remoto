# clicks2.py <tag>: 40 taps the way the mobile client sends them (no coordinates in the button events), while X11 windows come and go
import sys, act, time, message_pb2 as pb
c = act.connect()
if c:
    print('  displays', [(d.x, d.y, d.width, d.height) for d in c.info.displays], 'ended', c.hold(5)); r = None
    pts = [(300, 200), (900, 300), (400, 600), (1600, 300), (1900, 500), (700, 100)]
    for i in range(40):
        try:
            c.mouse(0, *pts[i % len(pts)]); c.send(pb.Message(mouse_event=pb.MouseEvent(mask=9))); c.hold(0.05); c.send(pb.Message(mouse_event=pb.MouseEvent(mask=10))); r = c.hold(0.6)
        except OSError as e: r = r or repr(e)
        if r: print('  ENDED after tap', i + 1, r); break
    else: print('  40 taps, still connected')
    c.close()
time.sleep(1); print('  server:', act.box('pgrep -af "[r]ustdesk --server" | grep -v sudo | cut -c1-70').strip())
