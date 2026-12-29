# 5667: a 2560x1440 remote shown by a controlling side with a 1024x600 screen
. files/lib.sh; get 1.2.3; get nightly
for b in host ctl; do start ubuntu:24.04; [ $b = host ] && HOST_IP=$IP; docker rename box $b; docker exec -e DEBIAN_FRONTEND=noninteractive $b bash -c "apt-get update -q >/dev/null 2>&1; apt-get install -yq $UB mesa-utils >/tmp/apt.log 2>&1; echo $b apt=\$?"; docker exec -e RD_PW $b bash /w/files/box.sh user; done
dd_() { docker exec -d -u u -e DISPLAY=:87 $1 bash -c 'export DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1; '"$2"; }
for V in 1.2.3 nightly; do for S in 1920x1080 2560x1440; do echo; echo "################ $V, remote $S"
for b in host ctl; do docker exec $b pkill -x rustdesk; docker exec $b bash /w/files/box.sh rd /w/pkg/$V.deb | grep -v ldd; done
docker exec -u u host bash /w/files/box.sh x :87 -screen 0 ${S}x24 >/dev/null; docker exec -u u ctl bash /w/files/box.sh x :87 -screen 0 1024x600x24 >/dev/null; dd_ host 'openbox & xsetroot -solid "#2266aa"; xterm -geometry 200x60+20+20 -e "while :; do ls -lR /usr | head -50; sleep 1; done"'; dd_ ctl openbox
docker exec -u u host bash /w/files/box.sh server :87 | tail -1; dd_ ctl "rustdesk --connect $HOST_IP --password $RD_PW > /tmp/ui.log 2>&1"; sleep 28
docker cp ctl:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null 2>&1 && convert xwd:/tmp/s.xwd $O/small-$V-$S.png; identify -format '%f %wx%h %k colours mean=%[fx:mean]\n' $O/small-$V-$S.png; done; done
docker exec -u u -e DISPLAY=:87 ctl bash -c 'LIBGL_ALWAYS_SOFTWARE=1 glxinfo -l 2>/dev/null | grep -E "OpenGL renderer|GL_MAX_TEXTURE_SIZE" | head -2'
