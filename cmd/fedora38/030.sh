. $W/src/files/wl.sh
# 5761 with real clicks on the Plasma 5.27 dialog
clicks() { rm -f /tmp/share.txt; ( for i in $(seq 9); do sleep 1.5; sess 'python3 /usr/local/bin/share.py dump' > /tmp/s1.txt 2>&1; grep -q "'Screen Sharing'" /tmp/s1.txt && { sleep 1; vm 'python3 /usr/local/bin/absclick.py 1330 557'; screen $1-dlg; vm 'python3 /usr/local/bin/absclick.py 1369 827'; echo "dialog answered at round $i" >> /tmp/share.txt; break; }; done ) & }
t() { pat; clicks $1; ctl $1 "login wait=30; sleep 5; check; shot a; click 300 200; click 1800 900; map 38,56,54; android xY; close" | grep -v PEERINFO; share_log | tail -2; patlog; screen $1; }
for v in 1.2.3 nightly; do
 echo "##### $v rpm, service"; rdpkg $v rpm | tail -7; [ $v = nightly ] && t f30-$v-svc
 echo "##### $v rpm, the app window is the host"; [ $v = nightly ] && vm 'systemctl stop rustdesk; sleep 2'; sess_bg gui '/usr/bin/rustdesk'; sleep 12; t f30-$v-gui; vm 'systemctl -M alice@.host --user stop gui'; done
echo "##### 1.2.3 rpm with SELinux permissive: the service can start --server"; rdpkg 1.2.3 rpm | tail -1; vm 'setenforce 0; getenforce; sleep 12'; where; t f30-permissive
