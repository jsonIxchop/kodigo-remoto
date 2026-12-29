. $HOME/w/src/files/lib.sh
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive
apt-get install -yq kde-plasma-desktop plasma-workspace sddm konsole kwrite xdg-desktop-portal-kde pipewire wireplumber at-spi2-core python3-gi gir1.2-atspi-2.0 libinput-tools xdotool x11-utils > /tmp/apt.log 2>&1; echo apt=$?; tail -1 /tmp/apt.log; dpkg -l plasma-workspace kwin-wayland | awk '/^ii/{print $2,$3}'; ls /usr/share/wayland-sessions /usr/share/xsessions
systemctl enable sddm
X
rbt 45; vm 'for s in $(loginctl list-sessions --no-legend | awk "{print \$1}"); do loginctl show-session $s -p Name -p Type -p Class | tr "\n" " "; echo; done; ls /dev/dri; ps -u alice -o comm= | sort | uniq -c | sort -rn | head -20'; shot kub-boot
