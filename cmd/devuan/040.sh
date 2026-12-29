. $W/src/files/wl.sh
vm 'cat > /usr/local/bin/asalice <<"X"
#!/bin/bash
# asalice <command string>: in the environment of the running Plasma session
p=$(pgrep -u alice -x plasmashell | head -1)
while IFS= read -r -d "" kv; do case "$kv" in DISPLAY=*|WAYLAND_DISPLAY=*|XDG_*|DBUS_SESSION*|XAUTHORITY=*|QT_*|HOME=*|USER=*|LANG=*) export "$kv";; esac; done < /proc/$p/environ
cd /home/alice; exec runuser -u alice -- bash -c "$1"
X
chmod 755 /usr/local/bin/asalice'
sess() { vm "asalice $(printf %q "$1")"; }
sess_bg() { local u=$1; shift; vm "setsid nohup asalice $(printf %q "exec $*") > /tmp/$u.log 2>&1 & sleep 0.3"; }
vmcp $F/pat.py $F/share.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/*.py'
vm 'pkill -f "[p]owerdevil"; chmod -x /usr/lib/x86_64-linux-gnu/libexec/org_kde_powerdevil 2>/dev/null; true'
wake() { mon 'sendkey shift'; mon 'mouse_move 20 20'; mon 'mouse_move -10 -10'; sleep 3; }
svc() { vm 'pkill -9 -x rustdesk; sleep 1; setsid nohup /usr/bin/rustdesk --service >/var/log/rustdesk-service.log 2>&1 & sleep 14'; }
one() { wake; sess_bg pat 'python3 /usr/local/bin/pat.py'; sleep 4; vm 'head -1 /tmp/pat.log'; rm -f /tmp/share.txt; ( for i in $(seq 9); do sleep 1; sess 'python3 /usr/local/bin/share.py Virtual-1' > /tmp/s1.txt 2>&1; [ $i = 4 ] && { screen $1-t4; vm 'ps -eo user,args | grep -E "[p]ortal|[p]ipewire"' > $O/ps-$1.txt; }; grep -q "^press True" /tmp/s1.txt && { tail -1 /tmp/s1.txt > /tmp/share.txt; break; }; done ) & ctl $1 "login wait=20; sleep 4; check; shot a; click 300 200; click 1800 900; map 38,56; close" | grep -v PEERINFO; share_log | tail -1; screen $1; vm 'grep -E "BTN|KEY" /tmp/pat.log | tail -6; pkill -f "[p]at.py"'; }
dl() { vm 'f=$(ls -t /home/alice/.local/share/logs/RustDesk/server/*.log 2>/dev/null | head -1); grep -aE "ortal|ipewire|streamer|uinput|ompositor" $f | tail -8 | cut -c1-200'; }
for v in 1.2.3 nightly; do echo "##### $v, as installed (PipeWire not running)"; rdpkg $v deb | head -4; vm '[ -e /usr/bin/rustdesk ] || { echo "the package made no /usr/bin/rustdesk"; ln -s /usr/lib/rustdesk/rustdesk /usr/bin/rustdesk; }; ps -eo user,args | grep -cE "[p]ipewire"'
 # the first start with no settings, then the settings again
 svc; vm "for kv in 'custom-rendezvous-server 127.0.0.1' 'direct-server Y' 'verification-method use-permanent-password'; do timeout 10 rustdesk --option \$kv >/dev/null 2>&1; done; timeout 10 rustdesk --password $RDPW 2>&1 | tail -1"; svc; where; one d40-$v-stock; dl
 echo "##### $v, PipeWire and WirePlumber started in the session"; sess_bg pw 'pipewire'; sleep 1; sess_bg wp 'wireplumber'; sleep 3; vm 'ps -eo user,args | grep -E "^alice.*(pipewire|wireplumber)$"; pkill -f "[x]dg-desktop-portal"; sleep 1'; svc; one d40-$v-pw; dl
 vm 'pkill -9 -x pipewire; pkill -9 -x wireplumber; pkill -f "[x]dg-desktop-portal"; pkill -9 -x rustdesk; sleep 1'; done
