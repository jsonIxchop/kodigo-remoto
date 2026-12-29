import sys, act, time, message_pb2 as pb
c = act.connect()
if c:
    print('  displays', [(d.x, d.y, d.width, d.height) for d in c.info.displays], 'ended', c.hold(3)); r = None
    for i in range(60):
        try: c.mouse(0, 200 + (i % 6) * 150, 200); c.send(pb.Message(mouse_event=pb.MouseEvent(mask=9))); c.hold(0.05); c.send(pb.Message(mouse_event=pb.MouseEvent(mask=10))); r = c.hold(0.5)
        except OSError as e: r = r or repr(e)
        if r: print('  ENDED after tap', i + 1, r); break
    else: print('  60 taps in %.0f s, still connected' % (time.time() - c.login))
    c.close()
time.sleep(1); print('  server still running:', bool(act.box("pgrep -f 'rustdesk --server'").strip()))
