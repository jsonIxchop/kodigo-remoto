# 5473: how much CPU the processes use, and how many there are
. $HOME/w/src/files/lib.sh; guest nemo-desktop; get 1.2.0 x86_64.deb
cpu() { vm 'sleep 4; pidstat -C rustdesk -l 10 1 2>/dev/null | grep -E "^Average" | awk "{\$1=\"\"; print}" | cut -c1-120'; vm 'ps -eo user,pid,args | grep -E "[r]ustdesk( |$)" | grep -v "bash -c" | cut -c1-100; echo "  windows: $(xs nemo-desktop "wmctrl -l | grep -ci rustdesk")"'; }
for V in 1.2.0 nightly; do echo; echo "################ $V"; vm "export DEBIAN_FRONTEND=noninteractive; pkill -x rustdesk; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk"; sleep 10
echo "# the service alone"; cpu
echo "# the window opened"; xbg nemo-desktop 'rustdesk'; sleep 10; shot $V-5473-open; cpu
echo "# the window closed"; xs nemo-desktop 'wmctrl -c RustDesk'; sleep 6; cpu
echo "# opened again"; xbg nemo-desktop 'rustdesk'; sleep 10; cpu
echo "# started once more while it is open"; xbg nemo-desktop 'rustdesk'; sleep 10; shot $V-5473-again; cpu
xs nemo-desktop 'wmctrl -c RustDesk; sleep 1; wmctrl -c RustDesk'; sleep 5; echo "# all closed"; cpu
echo "# without the service, two starts, then closed"; vm 'systemctl stop rustdesk; pkill -x rustdesk; sleep 2'; xbg nemo-desktop 'rustdesk'; sleep 8; xbg nemo-desktop 'rustdesk'; sleep 8; cpu; xs nemo-desktop 'wmctrl -c RustDesk; sleep 1; wmctrl -c RustDesk'; sleep 5; echo "# closed"; cpu; vm 'pkill -x rustdesk; true'; done
