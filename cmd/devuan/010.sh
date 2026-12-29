. $W/src/files/wl.sh
host; sudo apt-get install -yq debootstrap >/dev/null 2>&1; curl -sfLo k.deb http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2025.08.09_all.deb; mkdir -p k; dpkg-deb -x k.deb k; ls k/usr/share/keyrings
truncate -s 24G vm.raw; mkfs.ext4 -qF vm.raw; mkdir -p mnt; sudo mount -o loop vm.raw mnt; sudo ln -sf sid /usr/share/debootstrap/scripts/daedalus
sudo debootstrap --keyring=$PWD/k/usr/share/keyrings/devuan-archive-keyring.gpg --include=linux-image-amd64,initramfs-tools,sysvinit-core,dbus,openssh-server,ifupdown,isc-dhcp-client,sudo,ca-certificates,procps,iproute2 daedalus mnt http://deb.devuan.org/merged > /tmp/deb.log 2>&1; echo debootstrap=$?; tail -2 /tmp/deb.log
sudo tee mnt/root/s.sh >/dev/null <<X
export DEBIAN_FRONTEND=noninteractive; mount -t proc proc /proc; mount -t sysfs sys /sys
echo "deb http://deb.devuan.org/merged daedalus main" > /etc/apt/sources.list; apt-get update -q >/dev/null
apt-get install -yq elogind libpam-elogind kde-plasma-desktop plasma-workspace-wayland sddm xdg-desktop-portal-kde pipewire wireplumber gstreamer1.0-pipewire python3-gi gir1.2-gtk-3.0 gir1.2-atspi-2.0 at-spi2-core python3-gi-cairo python3-evdev kscreen xwayland libxdo3 libvdpau1 libva2 wl-clipboard > /tmp/apt.log 2>&1; echo apt=\$?; tail -2 /tmp/apt.log
useradd -m -s /bin/bash alice; echo "alice:$OSPW" | chpasswd; mkdir -p /root/.ssh /etc/sddm.conf.d; chmod 700 /root/.ssh; echo "$(cat vmkey.pub)" > /root/.ssh/authorized_keys; chmod 600 /root/.ssh/authorized_keys
printf 'auto lo\niface lo inet loopback\nauto eth0\niface eth0 inet dhcp\n' > /etc/network/interfaces; echo devuan > /etc/hostname; echo '127.0.0.1 localhost devuan' > /etc/hosts; echo '/dev/vda / ext4 defaults 0 1' > /etc/fstab
printf '[Autologin]\nUser=alice\nSession=plasmawayland\n' > /etc/sddm.conf.d/a.conf; ls /usr/share/wayland-sessions
mkdir -p /home/alice/.config; printf '[Daemon]\nAutolock=false\n' > /home/alice/.config/kscreenlockerrc; chown -R alice: /home/alice; echo QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1 >> /etc/environment; ps -p 1; ls /run/systemd 2>/dev/null; umount /proc /sys
X
sudo chroot mnt bash /root/s.sh; sudo cp mnt/boot/vmlinuz-* vmlinuz; sudo cp mnt/boot/initrd.img-* initrd; sudo umount mnt; sudo chmod a+r vmlinuz initrd
sudo qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 11000 -device virtio-vga,id=vga0,xres=1920,yres=1080 -display none -drive file=vm.raw,if=virtio,format=raw -kernel vmlinuz -initrd initrd -append "root=/dev/vda rw net.ifnames=0 console=tty0" -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22,hostfwd=tcp:127.0.0.1:21118-:21118 -device virtio-net-pci,netdev=n0 -device qemu-xhci -device usb-tablet -monitor unix:$W/mon.sock,server,nowait -daemonize
wait_ssh; sleep 40; vm 'cat /proc/1/comm; ps -eo user,args | grep -E "kwin_wayland|pipewire|wireplumber|portal" | grep -v grep | head; dpkg -l pipewire kwin-wayland xdg-desktop-portal-kde | tail -3 | cut -c1-70'; screen boot
