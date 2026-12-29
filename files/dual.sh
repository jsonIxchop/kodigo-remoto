# 13379: taps while X11 windows open and close, one and two monitors
. files/lib.sh; get 1.4.3; get nightly
start ubuntu:24.04; docker exec -e DEBIAN_FRONTEND=noninteractive box bash -c "apt-get update -q >/dev/null; apt-get install -yq $UB wmctrl > /tmp/apt.log 2>&1; echo apt=\$?"; r user
for V in 1.4.3 nightly; do r rd /w/pkg/$V.deb | tail -1; for m in 1 2; do echo; echo "## $V, $m monitor(s), windows opening and closing"; u x :87 -screen 0 2560x800x24 >/dev/null; ux openbox; sleep 1
[ $m = 2 ] && docker exec -u u -e DISPLAY=:87 box sh -c 'xrandr --setmonitor A 1280/300x800/200+0+0 screen; xrandr --setmonitor B 1280/300x800/200+1280+0 none; xrandr --listmonitors'
ux 'while :; do timeout 0.35 xterm -geometry 40x10+$((RANDOM % 1200))+100; done'; ux 'while :; do timeout 0.21 xterm -geometry 40x10+$((RANDOM % 1200))+300; done'
u server :87 | tail -2; for n in 1 2; do py dual.py; docker exec box pgrep -f "rustdesk --server" >/dev/null || u server :87 >/dev/null; done; docker exec box bash -c 'pkill -f "while :"; pkill xterm; grep -hE "X Error|BadWindow|Major|Failed request" /tmp/server.log | tail -4; grep -ahE "signal|panic" $(ls -t /home/u/.local/share/logs/RustDesk/server/*.log | head -3) | cut -c1-200'; done; done
