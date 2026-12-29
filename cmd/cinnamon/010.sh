. $HOME/w/src/files/lib.sh; host https://cloud-images.ubuntu.com/releases/24.04/release/ubuntu-24.04-server-cloudimg-amd64.img
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive
# Mint 22.2 on its Ubuntu 24.04 base
gpg --batch --keyserver hkps://keyserver.ubuntu.com --recv-keys 27DEB15644C6B3CF3BD7D291300F846BA25BAE09 2>&1 | tail -1; gpg --batch --export 27DEB15644C6B3CF3BD7D291300F846BA25BAE09 > /usr/share/keyrings/mint.gpg
echo "deb [signed-by=/usr/share/keyrings/mint.gpg] http://packages.linuxmint.com zara main upstream import backport" > /etc/apt/sources.list.d/mint.list
printf 'Package: *\nPin: release o=linuxmint\nPin-Priority: 700\n' > /etc/apt/preferences.d/mint
apt-get update -q 2>&1 | tail -2; apt-get install -yq xorg cinnamon nemo xed gnome-terminal lightdm slick-greeter xdotool wmctrl x11-utils flatpak sysstat libayatana-appindicator3-1 > /tmp/apt.log 2>&1; echo apt=$?; tail -2 /tmp/apt.log
dpkg -l cinnamon muffin nemo xed | awk '/^ii/{print $2,$3}'
printf '[Seat:*]\nautologin-user=alice\nuser-session=cinnamon\n' > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice; systemctl set-default graphical.target
X
rbt 40; vm 'loginctl list-sessions --no-legend; ps -u alice -o comm= | sort | uniq -c | sort -rn | head -20'; shot cin-boot
