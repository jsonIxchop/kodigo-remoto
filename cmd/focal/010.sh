. $HOME/w/src/files/lib.sh; host https://cloud-images.ubuntu.com/releases/20.04/release/ubuntu-20.04-server-cloudimg-amd64.img
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq ubuntu-desktop-minimal linux-modules-extra-$(uname -r) x11-utils xdotool wmctrl > /tmp/apt.log 2>&1; echo apt=$?; tail -1 /tmp/apt.log
sed -i 's/^\[daemon\]/[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=alice/' /etc/gdm3/custom.conf; systemctl set-default graphical.target; mkdir -p /home/alice/.config; echo yes > /home/alice/.config/gnome-initial-setup-done; chown -R alice: /home/alice/.config
dpkg -l gnome-control-center libcheese8 pipewire libpipewire-0.2-1 gstreamer1.0-pipewire 2>/dev/null | awk '/^ii/{print $2,$3}'
X
rbt 60; vm 'for s in $(loginctl list-sessions --no-legend | awk "{print \$1}"); do loginctl show-session $s -p Name -p Type -p Class | tr "\n" " "; echo; done'; guest gnome-shell; shot focal-boot
users() { xbg gnome-shell 'G_MESSAGES_DEBUG= gnome-control-center user-accounts > /tmp/gcc.log 2>&1; echo "exit $?" >> /tmp/gcc.log'; sleep 9; shot focal-$1; xs gnome-shell 'wmctrl -l | cut -c1-80; pgrep -x gnome-control-c >/dev/null && echo "Settings is running" || echo "Settings is NOT running"; tail -4 /tmp/gcc.log | cut -c1-220; pkill -x gnome-control-c'; vm 'dmesg | grep -iE "segfault|traps" | tail -2; journalctl -b --since "-20s" --no-pager | grep -iE "gnome-control|pipewire" | tail -6 | cut -c1-200; ls /var/crash'; sleep 2; }
echo "# before"; users before; get 1.3.0 x86_64.deb; get nightly x86_64.deb
for v in 1.3.0 nightly; do echo; echo "# after installing $v"; vm "DEBIAN_FRONTEND=noninteractive apt-get install -yq /root/$v.deb > /tmp/rd.log 2>&1; echo install=\$?; grep -A4 'NEW packages' /tmp/rd.log | head -6; dpkg -l | grep pipewire | awk '{print \$2,\$3}'"; for i in 1 2; do users $v-$i; done; done
echo; echo "# with the pipewire package too"; vm "DEBIAN_FRONTEND=noninteractive apt-get install -yq pipewire > /tmp/rd.log 2>&1; echo install=\$?; dpkg -L pipewire | head -30"; users pipewire
echo; echo "# only gstreamer1.0-pipewire, without RustDesk"; vm "apt-get purge -yq pipewire rustdesk >/dev/null 2>&1; dpkg -l | grep pipewire | awk '{print \$1,\$2,\$3}'"; users gst-only
