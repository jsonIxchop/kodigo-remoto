. files/lib.sh; get 1.2.3 0.x86_64.rpm; get nightly 0.x86_64.rpm
start fedora:38; docker exec box bash -c "dnf install -y xorg-x11-server-Xvfb xterm dbus-daemon dbus-x11 procps-ng mesa-dri-drivers mesa-libEGL mesa-libGLES sudo xfwm4 xfconf xfce4-settings xdotool xclip xrandr xsetroot cpio libxdo gtk3 alsa-lib libva gstreamer1-plugins-base libayatana-appindicator-gtk3 >/tmp/dnf.log 2>&1; echo dnf=\$?; rpm -q xfwm4"; r user
for V in 1.2.3 nightly; do echo "################ $V"; r rd /w/pkg/$V.rpm
for m in "compositor=on box=false" "compositor=off box=false" "compositor=off box=true"; do echo; echo "## $V xfwm4 $m"
u x :87 -screen 0 1280x800x24; docker exec -d -u u -e DISPLAY=:87 box bash -c 'export DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus); set -- '"$m"'; xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s $([ $1 = compositor=on ] && echo true || echo false); xfconf-query -c xfwm4 -p /general/box_move -n -t bool -s ${2#box=}; xfwm4 >/tmp/wm.log 2>&1'; sleep 3
ux "xterm -T first -geometry 60x15+100+100"; sleep 1; ux ": > /tmp/t2; xterm -T second -geometry 60x20+600+300 -e bash -c 'while :; do cat >> /tmp/t2; done'"; sleep 1
ux "xterm -geometry 20x3+1000+20 -e bash -c 'while :; do date +%N; sleep 0.1; done'"; sleep 1
docker exec -u u -e DISPLAY=:87 box bash -c 'xdotool search --name "^first$" windowmove 100 120; xdotool search --name "^second$" windowmove 600 300; sleep 1; for n in first second; do xdotool search --name "^$n$" getwindowgeometry; done'
u server :87 | tail -2; py c3.py $V-$(echo $m | tr ' =' '--'); shot $V-$(echo $m | tr ' =' '--')-host; done; done
