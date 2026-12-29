. $HOME/w/src/files/lib.sh; guest plasmashell
cat > $W/rfb.py <<'P'
import socket,struct,time,sys
s=socket.create_connection(('127.0.0.1',5901)); s.recv(12); s.sendall(b'RFB 003.008\n'); n=s.recv(1)[0]; s.recv(n); s.sendall(b'\x01'); s.recv(4); s.sendall(b'\x01'); h=s.recv(24); s.recv(struct.unpack('>I',h[20:24])[0])
s.sendall(struct.pack('>BxHii',2,2,-308,0)); s.sendall(struct.pack('>BBHHHH',3,0,0,0,1,1)); time.sleep(1)
s.sendall(struct.pack('>BxHHBx',251,1280,800,1)+struct.pack('>IHHHHI',0,0,0,1280,800,0)); s.settimeout(None)
while s.recv(65536): pass
P
(setsid nohup python3 $W/rfb.py >/dev/null 2>&1 &); sleep 12; vm 'cat /sys/class/drm/card*-Virtual-*/status; DEBIAN_FRONTEND=noninteractive apt-get install -yq xterm wmctrl >/dev/null 2>&1'; xs plasmashell 'kscreen-doctor output.Virtual-2.enable output.Virtual-2.position.1280,0 2>&1 | tail -1; sleep 2; kscreen-doctor -o | grep -aE "Output|Geometry"'
xbg plasmashell 'pkill systemsettings; while :; do xterm -geometry 50x12+$((RANDOM%2 ? 200 : 1500))+150 -e sleep 1.3 & sleep 0.7; done'
for V in 1.4.3 nightly; do echo; echo "################ $V, two outputs"; vm "export DEBIAN_FRONTEND=noninteractive; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk; rm -f /home/alice/.config/rustdesk/*wayland* ; dmesg -C"; sleep 8; opt "" 12 | grep -E "21118"
picker 45 "Virtual-1 Virtual-2" & sleep 3; RD_PLATFORM=Android py clicks2.py $V; wait %1; shot $V-13379c; for i in 1 2 3; do sleep 4; RD_PLATFORM=Android py clicks2.py $V; done
vm 'dmesg | grep -iE "segfault|trap" | tail -3; ls /var/crash 2>/dev/null; for f in $(find /home/alice/.local/share/logs/RustDesk/server -name "*.log" -mmin -6); do grep -ahE "ot signal|panic|X Error" $f | tail -3; done; journalctl -b --since "-6min" --no-pager | grep -E "X Error|BadWindow|Failed request|Major opcode" | tail -4 | cut -c1-200'; done
vm 'pkill -f "xterm -geometry"; pkill -f "while :"'
