. $HOME/w/src/files/lib.sh; U=https://cloud-images.ubuntu.com/releases/25.10/release/ubuntu-25.10-server-cloudimg-amd64.img; curl -fsI $U >/dev/null || U=https://cloud-images.ubuntu.com/questing/current/questing-server-cloudimg-amd64.img
VGA="-device virtio-vga,id=vga0,max_outputs=2,xres=1280,yres=800 -vnc 127.0.0.1:1,display=vga0,head=1" host $U
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; apt-get update -q 2>&1 | tail -2; grep -rhE "^(URIs|deb)" /etc/apt/sources.list* | head -3
apt-get update -q 2>&1 | grep -q "404\|no longer has a Release" && sed -i -E 's#(archive|security).ubuntu.com#old-releases.ubuntu.com#' /etc/apt/sources.list.d/*.sources && apt-get update -q | tail -1
apt-get install -yq kde-plasma-desktop plasma-workspace sddm konsole kwrite xdg-desktop-portal-kde pipewire wireplumber at-spi2-core python3-gi gir1.2-atspi-2.0 libinput-tools linux-modules-extra-$(uname -r) xdotool x11-utils > /tmp/apt.log 2>&1; echo apt=$?; tail -1 /tmp/apt.log; dpkg -l plasma-workspace kwin-wayland | awk '/^ii/{print $2,$3}'; ls /usr/share/wayland-sessions /usr/share/xsessions
mkdir -p /etc/sddm.conf.d /home/alice/.config/environment.d; printf '[Autologin]\nUser=alice\nSession=plasma\n' > /etc/sddm.conf.d/a.conf; echo QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1 > /home/alice/.config/environment.d/a11y.conf; chown -R alice: /home/alice/.config; systemctl enable sddm; systemctl set-default graphical.target
X
rbt 45; vm 'for s in $(loginctl list-sessions --no-legend | awk "{print \$1}"); do loginctl show-session $s -p Name -p Type -p Class | tr "\n" " "; echo; done; ls /dev/dri; ps -u alice -o comm= | sort | uniq -c | sort -rn | head -20'; shot kub-boot
