. $HOME/w/src/files/lib.sh; host https://cloud-images.ubuntu.com/releases/22.04/release/ubuntu-22.04-server-cloudimg-amd64.img
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq ubuntu-desktop-minimal linux-modules-extra-$(uname -r) x11-utils xdotool > /tmp/apt.log 2>&1; echo apt=$?; tail -1 /tmp/apt.log
sed -i 's/^\[daemon\]/[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=alice/' /etc/gdm3/custom.conf
printf 'GRUB_CMDLINE_LINUX_DEFAULT="nomodeset console=ttyS0"\n' > /etc/default/grub.d/99-nomodeset.cfg; update-grub 2>&1 | tail -1; systemctl set-default graphical.target; mkdir -p /home/alice/.config; echo yes > /home/alice/.config/gnome-initial-setup-done; chown -R alice: /home/alice/.config
X
rbt 60; vm 'cat /proc/cmdline; ls /dev/dri 2>&1; for s in $(loginctl list-sessions --no-legend | awk "{print \$1}"); do loginctl show-session $s -p Name -p Type -p Class | tr "\n" " "; echo; done; ps -ef | grep -E "[X]org" | cut -c1-150'; shot jam-boot
