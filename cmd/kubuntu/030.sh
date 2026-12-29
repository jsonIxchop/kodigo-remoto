. $HOME/w/src/files/lib.sh; guest plasmashell; for v in 1.4.3 nightly; do get $v x86_64.deb; done
xbg plasmashell 'konsole --geometry 700x400+100+80 -e bash -c "while :; do cat >> /tmp/typed; done"'; sleep 5; shot kub-konsole
for V in 1.4.3 nightly; do echo; echo "################ $V"; vm "export DEBIAN_FRONTEND=noninteractive; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk; rm -f /tmp/typed"; sleep 8; opt "" 12; vm 'ps -eo user,args | grep "[r]ustdesk --" | cut -c1-90'
xbg plasmashell "timeout 130 dbus-monitor --session \"interface=org.kde.StatusNotifierWatcher\" > /tmp/tray-$V.log 2>&1"
picker 45 & RD_PLATFORM=Android py clicks.py $V-13379-android; wait; shot $V-13379-after
RD_PLATFORM=Windows py clicks.py $V-13379-windows; sleep 3
echo "# tray items that came and went"; vm "grep -E 'member=StatusNotifierItem|string' /tmp/tray-$V.log | tail -40 | cut -c1-160"; vm 'journalctl -b --since "-4min" --no-pager | grep -iE "rustdesk.*(panic|segfault|signal|core)|X Error" | tail -5 | cut -c1-200'; rlogs 5; done
