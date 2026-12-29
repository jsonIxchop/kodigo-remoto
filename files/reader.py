# reader.py <file>: logs when each typed character reaches a terminal
import os, sys, termios, time, tty
fd = 0; old = termios.tcgetattr(fd); tty.setcbreak(fd)
with open(sys.argv[1], 'w', buffering=1) as o:
    while True:
        b = os.read(fd, 64); o.write('%.3f %s\n' % (time.time(), b.hex())); os.write(1, b)
