. $HOME/w/src/files/lib.sh
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive
gpg --batch --keyserver hkps://keyserver.ubuntu.com --recv-keys 302F0738F465C1535761F965A6616109451BBBF2 2>&1 | tail -1; gpg --batch --export 302F0738F465C1535761F965A6616109451BBBF2 > /usr/share/keyrings/mint.gpg
apt-get update -q 2>&1 | tail -2; apt-get install -yq xorg cinnamon nemo xed gnome-terminal lightdm slick-greeter xdotool wmctrl x11-utils xterm xclip flatpak sysstat libayatana-appindicator3-1 > /tmp/apt.log 2>&1; echo apt=$?; tail -2 /tmp/apt.log
dpkg -l cinnamon muffin nemo xed | awk '/^ii/{print $2,$3}'
printf '[Seat:*]\nautologin-user=alice\nuser-session=cinnamon\n' > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice; systemctl set-default graphical.target
X
rbt 40; vm 'loginctl list-sessions --no-legend; ps -u alice -o comm= | sort | uniq -c | sort -rn | head -20'; shot cin-boot
