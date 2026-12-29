. $HOME/w/src/files/lib.sh; guest plasmashell; get 1.2.3 x86_64.deb
xs plasmashell 'kscreen-doctor -o 2>/dev/null | grep -aE "Output|Geometry" | head; pkill konsole'; xbg plasmashell 'konsole -e bash -c "while :; do cat >> /tmp/typed; done"'; sleep 4; shot kub-konsole
for V in 1.4.3 nightly 1.2.3; do echo; echo "################ $V"; vm "export DEBIAN_FRONTEND=noninteractive; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk; rm -f /tmp/typed; pkill -f xdg-desktop-portal-kde"; sleep 8; opt "" 12 | grep -E "21118|server"
xbg plasmashell "timeout 170 dbus-monitor --session \"interface=org.kde.StatusNotifierWatcher\" > /tmp/tray-$V.log 2>&1"
picker 40 Virtual-1 & sleep 3; RD_PLATFORM=Android py clicks.py $V-13379-android; wait %1; shot $V-13379-after
RD_PLATFORM=Windows py clicks.py $V-13379-windows; sleep 3
echo "# tray items registered and removed: $(vm "grep -c 'path=/StatusNotifierWatcher.*member=StatusNotifierItemRegistered' /tmp/tray-$V.log; grep -c 'path=/StatusNotifierWatcher.*member=StatusNotifierItemUnregistered' /tmp/tray-$V.log" | tr '\n' ' ')"; vm "grep -A1 'path=/StatusNotifierWatcher' /tmp/tray-$V.log | grep -oE 'time=[0-9.]*|member=.*|string.*' | paste - - - | head -30"
vm 'journalctl -b --since "-3min" --no-pager | grep -iE "segfault|dumped|X Error|panicked" | tail -5 | cut -c1-200'; rlogs 6 3; done
