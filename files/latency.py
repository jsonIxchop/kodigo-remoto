# latency.py <tag> <mode> <text>: types it, compares the times at which it was sent with those at which the terminal got it
import sys, time, act, message_pb2 as pb
tag, mode, text = sys.argv[1:4]
KC = dict(zip('qwertyuiop', range(24, 34))); KC.update(zip('asdfghjkl', range(38, 47))); KC.update(zip('zxcvbnm', range(52, 59))); KC[' '] = 65
act.box('rm -f /tmp/keys; setsid gnome-terminal --geometry 80x20+100+100 -- python3 /usr/local/bin/reader.py /tmp/keys >/dev/null 2>&1 &'); time.sleep(5)
a = time.time(); g = float(act.box('date +%s.%N')); off = g - (a + time.time()) / 2
c = act.connect()
if c:
    c.hold(3); c.click(400, 300); c.hold(1); sent = []
    pinger = "for i in $(seq 200); do a=$(date +%s%N); gdbus call --session --dest org.gnome.Shell --object-path /org/gnome/Shell --method org.freedesktop.DBus.Properties.Get org.gnome.Shell ShellVersion >/dev/null 2>&1; echo $((($(date +%s%N)-a)/1000000)); sleep 0.1; done > /tmp/ping"
    act.box('rm -f /tmp/ping; setsid bash -c %s >/dev/null 2>&1 &' % act.shlex.quote(pinger))
    for ch in text:
        sent.append(time.time() + off)
        if mode == 'Map': c.key(mode=pb.Map, chr=KC[ch])
        elif mode == 'Translate': c.send(pb.Message(key_event=pb.KeyEvent(mode=pb.Translate, down=True, press=True, seq=ch))); c.hold(0.1)
        else: c.key(chr=ord(ch))
    f = c.frames; r = c.hold(8); got = [l.split() for l in act.box('cat /tmp/keys').splitlines()]
    s = ''.join(bytes.fromhex(x[1]).decode(errors='replace') for x in got); t = [float(x[0]) for x in got for _ in bytes.fromhex(x[1]).decode(errors='replace')]
    print('  %s: sent %d characters in %.1f s, the terminal got %d: %r' % (mode, len(text), sent[-1] - sent[0], len(s), s), 'ended', r)
    if s == text: d = [round((b - a) * 1000) for a, b in zip(sent, t)]; print('  delay ms: median %d, max %d' % (sorted(d)[len(d) // 2], max(d)))
    elif t: print('  last character arrived %.1f s after the last one was sent' % (t[-1] - sent[-1]))
    p = [int(x) for x in act.box('cat /tmp/ping').split()]; print('  GNOME Shell answers on D-Bus, ms: median %d, max %d of %d' % (sorted(p)[len(p) // 2], max(p), len(p)) if p else '  no pings'); c.pic(tag); c.close()
act.box('pkill -f reader.py')
