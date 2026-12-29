# 13463: files copied in the file manager of the controlling Mint, pasted on the controlled Mint, with two real clients
. files/lib.sh; get 1.4.3; get nightly
DOCKER="--device /dev/fuse --cap-add SYS_ADMIN --security-opt apparmor=unconfined"
start linuxmintd/mint21.3-amd64; HOST_IP=$IP; docker rename box host 2>/dev/null
start linuxmintd/mint22-amd64; docker rename box ctl
for b in host ctl; do docker exec -e DEBIAN_FRONTEND=noninteractive $b bash -c "apt-get update -q >/dev/null 2>&1; T=\$(apt-cache show libasound2t64 >/dev/null 2>&1 && echo libasound2t64 || echo libasound2); apt-get install -yq nemo fuse3 xvfb xterm dbus-x11 procps libgl1-mesa-dri libegl1 libgles2 sudo xclip openbox xdotool x11-xserver-utils x11-utils libgtk-3-0 libxdo3 \$T libva2 libva-drm2 libva-x11-2 libgstreamer-plugins-base1.0-0 gstreamer1.0-pipewire libayatana-appindicator3-1 curl fonts-dejavu-core >/tmp/apt.log 2>&1; echo $b apt=\$?; dpkg -l nemo | tail -1 | awk '{print \$2,\$3}'; grep PRETTY /etc/os-release"
  docker exec -e RD_PW $b bash /w/files/box.sh user; done
ds() { docker exec -u u -e DISPLAY=:87 $1 bash -c 'export DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1; '"$2"; }
dd_() { docker exec -d -u u -e DISPLAY=:87 $1 bash -c 'export DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1; '"$2"; }
sh_() { docker cp $1:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null 2>&1 && convert xwd:/tmp/s.xwd $O/$2.png; }
for V in 1.4.3 nightly; do echo "################ $V"
for b in host ctl; do docker exec $b bash -c 'umount -l /tmp/RustDesk*/cliprdr* 2>/dev/null; pkill nemo; true'; docker exec $b bash /w/files/box.sh rd /w/pkg/$V.deb | tail -1; docker exec -u u $b bash /w/files/box.sh x :87 -screen 0 1280x900x24; dd_ $b openbox; done
docker exec -u u ctl bash -c 'rm -rf ~/src; mkdir -p ~/src; head -c 300000 /dev/urandom > ~/src/report.bin; sha256sum ~/src/report.bin'
docker exec -u u host bash -c 'rm -rf ~/dst ~/src2; mkdir -p ~/dst ~/src2; head -c 200000 /dev/urandom > ~/src2/back.bin; sha256sum ~/src2/back.bin'; docker exec -u u ctl bash -c 'rm -rf ~/dst2; mkdir ~/dst2'
docker exec -u u host bash /w/files/box.sh server :87 | tail -2
dd_ ctl "rustdesk --connect $HOST_IP --password $RD_PW > /tmp/ui.log 2>&1"; sleep 25
ds ctl 'xdotool search --name "" getwindowname %@ 2>/dev/null | sort -u | grep -v "^$"'; sh_ ctl $V-ctl-session; sh_ host $V-host-session
echo "# text, both ways"; dd_ ctl 'printf text-a | xclip -selection clipboard'; sleep 3; ds host 'timeout 5 xclip -selection clipboard -o; echo'; dd_ host 'printf text-b | xclip -selection clipboard'; sleep 3; ds ctl 'timeout 5 xclip -selection clipboard -o; echo'
echo "# file: controlling side -> controlled side"; dd_ ctl 'nemo --no-desktop ~/src'; sleep 6
ds ctl 'w=$(xdotool search --onlyvisible --name "^src$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+a; sleep 1; xdotool key ctrl+c; sleep 2; echo "copied: $(timeout 5 xclip -selection clipboard -o -t TARGETS | tr "\n" " ")"; timeout 5 xclip -selection clipboard -o -t x-special/gnome-copied-files; echo'; sh_ ctl $V-ctl-copied; sleep 5
echo "# on the controlled side"; ds host 'echo "targets: $(timeout 8 xclip -selection clipboard -o -t TARGETS | tr "\n" " ")"; timeout 8 xclip -selection clipboard -o -t x-special/gnome-copied-files; echo; mount | grep -i rustdesk'
dd_ host 'nemo --no-desktop ~/dst'; sleep 6; ds host 'w=$(xdotool search --onlyvisible --name "^dst$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+v; sleep 12; sha256sum ~/dst/* 2>&1'; sh_ host $V-host-pasted
echo "# file: controlled side -> controlling side"; dd_ host 'nemo --no-desktop ~/src2'; sleep 6
ds host 'w=$(xdotool search --onlyvisible --name "^src2$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+a; sleep 1; xdotool key ctrl+c; sleep 2'; sleep 5
ds ctl 'echo "targets: $(timeout 8 xclip -selection clipboard -o -t TARGETS | tr "\n" " ")"; timeout 8 xclip -selection clipboard -o -t x-special/gnome-copied-files; echo'
dd_ ctl 'nemo --no-desktop ~/dst2'; sleep 6; ds ctl 'w=$(xdotool search --onlyvisible --name "^dst2$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+v; sleep 12; sha256sum ~/dst2/* 2>&1'; sh_ ctl $V-ctl-pasted
for b in host ctl; do echo "-- log $b"; docker exec $b bash -c 'for f in $(find /home/u/.local/share/logs -name "*.log"); do grep -aiE "clip|fuse|cliprdr|file" $f | grep -vE "hwcodec|audit" | tail -12 | cut -c1-220; done'; done; docker exec host pkill -x rustdesk; docker exec ctl pkill -x rustdesk; sleep 3; done
