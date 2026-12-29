# 13463: the installed service on the Mint 22.2 guest, a Mint 22 container as the controlling side
. $HOME/w/src/files/lib.sh; guest nemo-desktop
docker pull -q linuxmintd/mint22-amd64; docker rm -f ctl >/dev/null 2>&1; docker run -d --name ctl --init --network host --shm-size 1g --device /dev/fuse --cap-add SYS_ADMIN --security-opt seccomp=unconfined --security-opt apparmor=unconfined -v $W/src/files:/w/files:ro -v $W/pkg:/w/pkg:ro linuxmintd/mint22-amd64 sleep infinity >/dev/null
for v in 1.4.3 1.4.6 nightly; do get $v x86_64.deb; done
docker exec -e DEBIAN_FRONTEND=noninteractive ctl bash -c "apt-get update -q >/dev/null 2>&1; apt-get install -yq nemo fuse3 xvfb xterm dbus-x11 procps libgl1-mesa-dri libegl1 libgles2 sudo xclip openbox xdotool x11-xserver-utils x11-utils libgtk-3-0 libxdo3 libasound2t64 libva2 libva-drm2 libva-x11-2 libgstreamer-plugins-base1.0-0 gstreamer1.0-pipewire libayatana-appindicator3-1 curl fonts-dejavu-core >/tmp/apt.log 2>&1; echo apt=\$?"
docker exec -e RD_PW ctl bash /w/files/box.sh user
ds() { docker exec -u u -e DISPLAY=:87 ctl bash -c 'export DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1; '"$1"; }
db() { docker exec -d -u u -e DISPLAY=:87 ctl bash -c 'export DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1; '"$1"; }
cshot() { docker cp ctl:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null 2>&1 && convert xwd:/tmp/s.xwd $P/$1.png; }
ds 'mkdir -p ~/src; head -c 300000 /dev/urandom > ~/src/report.bin; sha256sum ~/src/report.bin'; xs nemo-desktop 'mkdir -p ~/src2; head -c 200000 /dev/urandom > ~/src2/back.bin; sha256sum ~/src2/back.bin'
for V in 1.4.3 1.4.6 nightly; do echo; echo "################ $V on both sides, installed package and service on the controlled side"
vm "export DEBIAN_FRONTEND=noninteractive; umount -l /tmp/RustDesk*/cliprdr* 2>/dev/null; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk"; sleep 6; opt "" 12
docker exec ctl bash -c 'umount -l /tmp/RustDesk*/cliprdr* 2>/dev/null; pkill nemo; pkill -x rustdesk'; docker exec ctl bash /w/files/box.sh rd /w/pkg/$V.deb | tail -1; docker exec -u u ctl bash /w/files/box.sh x :87 -screen 0 1280x900x24 >/dev/null; db openbox
ds 'rm -rf ~/dst2; mkdir ~/dst2'; xs nemo-desktop 'pkill -x nemo; rm -rf ~/dst; mkdir ~/dst'
db "rustdesk --connect 127.0.0.1 --password $RD_PW > /tmp/ui.log 2>&1"; sleep 25; cshot $V-13463-session
vm 'ps -eo user,args | grep "[r]ustdesk --" | cut -c1-90'
db 'printf text-a | xclip -selection clipboard'; sleep 4; echo "text on the controlled side: $(xs nemo-desktop 'timeout 5 xclip -selection clipboard -o')"
echo "# file: controlling side -> controlled side"; db 'nemo --no-desktop ~/src'; sleep 6
ds 'w=$(xdotool search --onlyvisible --name "^src$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+a; sleep 1; xdotool key ctrl+c; sleep 1; timeout 5 xclip -selection clipboard -o -t x-special/gnome-copied-files; echo'; sleep 5
xs nemo-desktop 'echo "targets: $(timeout 8 xclip -selection clipboard -o -t TARGETS | tr "\n" " ")"; timeout 8 xclip -selection clipboard -o -t x-special/gnome-copied-files; echo; mount | grep -i rustdesk; for d in /tmp/RustDesk*/cliprdr-server; do ls -l $d; done'
xbg nemo-desktop 'nemo --no-desktop ~/dst'; sleep 7; xs nemo-desktop 'w=$(xdotool search --onlyvisible --name "^dst$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+v; sleep 12; echo "pasted:"; sha256sum ~/dst/* 2>&1'; shot $V-13463-host-pasted
echo "# file: controlled side -> controlling side"; xbg nemo-desktop 'nemo --no-desktop ~/src2'; sleep 6
xs nemo-desktop 'w=$(xdotool search --onlyvisible --name "^src2$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+a; sleep 1; xdotool key ctrl+c'; sleep 6
db 'nemo --no-desktop ~/dst2'; sleep 6; ds 'w=$(xdotool search --onlyvisible --name "^dst2$" | tail -1); xdotool windowactivate --sync $w; sleep 1; xdotool key ctrl+v; sleep 12; echo "pasted:"; sha256sum ~/dst2/* 2>&1'; cshot $V-13463-ctl-pasted
vm 'for f in $(find /root/.local/share/logs /home/alice/.local/share/logs -name "*.log" -mmin -4 2>/dev/null); do echo "== $f"; grep -aiE "clip|fuse" $f | grep -aE "ERROR|WARN" | grep -v flush | tail -5 | cut -c1-220; done'; done
docker exec ctl pkill -x rustdesk
