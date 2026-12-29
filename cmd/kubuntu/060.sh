. $HOME/w/src/files/lib.sh; guest plasmashell
xbg plasmashell 'for i in $(seq 700); do xterm -geometry 50x12+$((RANDOM%2 ? 200 : 1500))+150 -e sleep 1.3 & sleep 0.7; done'
for V in 1.4.3 nightly; do echo; echo "################ $V, both outputs shared"; vm "export DEBIAN_FRONTEND=noninteractive; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk"; sleep 8
opt 'rustdesk --option wayland-restore-token ""; for f in /home/alice/.config/rustdesk/*.toml /root/.config/rustdesk/*.toml; do sed -i "/restore-token/d" $f; done; rm -f /home/alice/.config/rustdesk/*wayland*' 12 | grep 21118
picker 45 "Virtual-1 Virtual-2" & sleep 3; RD_PLATFORM=Android py clicks2.py $V; wait %1; shot $V-13379d; for i in 1 2 3; do sleep 4; RD_PLATFORM=Android py clicks2.py $V; done
vm 'dmesg | grep -iE "segfault|trap" | tail -3; for f in $(find /home/alice/.local/share/logs/RustDesk/server -name "*.log" -mmin -6); do grep -ahE "ot signal|panic|X Error" $f | tail -3; done; journalctl -b --since "-6min" --no-pager | grep -E "X Error|BadWindow|Failed request|Major opcode" | tail -4 | cut -c1-200'; done
