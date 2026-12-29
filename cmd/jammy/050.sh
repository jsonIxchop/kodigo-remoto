. $HOME/w/src/files/lib.sh; guest gnome-shell
cat > $W/py/cmwin.py <<'P'
import act, sys, time
for n in 1, 2, 3:
    c = act.connect()
    if c:
        r = c.hold(12); print('  ended', r, 'frames', c.frames); print('  manager windows:', act.box('for w in $(xdotool search --onlyvisible --class rustdesk 2>/dev/null); do echo "$(xdotool getwindowname $w) $(xdotool getwindowgeometry $w | tail -1)"; done; pgrep -af "[r]ustdesk --cm" | cut -c1-60').split('\n')); c.pic('%s-cm%d' % (sys.argv[1], n)); c.close()
    time.sleep(8)
P
one() { vm "export DEBIAN_FRONTEND=noninteractive; rm -f /var/crash/*; apt-get install -yq --allow-downgrades /root/$1.deb > /tmp/rd.log 2>&1; echo install=\$?; dpkg -l rustdesk | tail -1 | awk '{print \$3}'; systemctl restart rustdesk"; sleep 12; py cmwin.py $1-$2; vm 'ls /var/crash; dmesg | grep -i segfault | tail -3 | cut -c1-200; dmesg -C; f=$(ls -t /home/alice/.local/share/logs/RustDesk/cm/*.log | head -3); grep -ahA6 "ot signal" $f | head -12 | cut -c1-200'; }
vm "sed -i 's/^\[daemon\]/[daemon]\nWaylandEnable=false/' /etc/gdm3/custom.conf; systemctl restart gdm"; sleep 30; vm 'loginctl show-session $(loginctl list-sessions --no-legend | grep alice | awk "{print \$1}" | tail -1) -p Type; ls /dev/dri'
echo "################ 1.2.2, normal boot, X11"; one 1.2.2 kms
vm "printf 'GRUB_CMDLINE_LINUX_DEFAULT=\"nomodeset console=ttyS0\"\n' > /etc/default/grub.d/99-nomodeset.cfg; update-grub 2>&1 | tail -1"; rbt 70; vm 'cat /proc/cmdline; ls /dev/dri 2>&1'
for V in 1.2.2 nightly 1.2.3; do [ $V = 1.2.3 ] && get 1.2.3 x86_64.deb; echo "################ $V, nomodeset"; one $V nms; done
