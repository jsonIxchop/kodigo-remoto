. $HOME/w/src/files/lib.sh; guest gnome-shell
cat > py/cmwin.py <<'P'
import act, sys, time
for n in 1, 2:
    c = act.connect()
    if c:
        r = c.hold(12); print('  ended', r, 'frames', c.frames); print('  windows:', act.box('for w in $(xdotool search --onlyvisible --class rustdesk 2>/dev/null); do echo "$(xdotool getwindowname $w) $(xdotool getwindowgeometry $w | tail -1)"; done; pgrep -af "[r]ustdesk --cm" | cut -c1-60').split('\n')); c.pic('%s-cm%d' % (sys.argv[1], n)); c.close()
    time.sleep(8)
P
for V in 1.2.2 nightly; do echo "################ $V"; vm "export DEBIAN_FRONTEND=noninteractive; rm -f /var/crash/*; pkill -f apport-gtk; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk"; sleep 10; vm 'ss -ltnp | grep -c 21118'; py cmwin.py $V-5661; vm 'ls -la /var/crash | tail -n +4; dmesg | grep -i segfault | tail -3; dmesg -C'; rlogs 5 1 | grep signal; done
echo "# the same guest without nomodeset"; vm "rm -f /etc/default/grub.d/99-nomodeset.cfg; update-grub 2>&1 | tail -1"; rbt 70; vm 'cat /proc/cmdline; ls /dev/dri; loginctl show-session $(loginctl list-sessions --no-legend | grep alice | awk "{print \$1}" | head -1) -p Type'
