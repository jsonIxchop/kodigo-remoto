. $HOME/w/src/files/lib.sh; VGA="-device virtio-vga,id=vga0,max_outputs=2,xres=1280,yres=800 -vnc 127.0.0.1:1,display=vga0,head=1" host https://geo.mirror.pkgbuild.com/images/latest/Arch-Linux-x86_64-cloudimg.qcow2
vmsh <<'X'
pacman -Syu --noconfirm --needed xorg-server xorg-xrandr xorg-xwininfo xf86-video-vesa lightdm lightdm-gtk-greeter xfce4 xterm xdotool mesa ttf-dejavu libpulse > /tmp/p.log 2>&1; echo pacman=$?; tail -1 /tmp/p.log; pacman -Q xorg-server xfwm4 lightdm mesa linux
printf '[LightDM]\nrun-directory=/run/lightdm\n[Seat:*]\nautologin-user=alice\nautologin-session=xfce\nsession-wrapper=/etc/lightdm/Xsession\ngreeter-session=lightdm-gtk-greeter\n' > /etc/lightdm/lightdm.conf; groupadd -rf autologin; gpasswd -a alice autologin; systemctl enable lightdm; systemctl set-default graphical.target
X
cat > $W/rfb.py <<'P'
import socket,struct,time,sys
s=socket.create_connection(('127.0.0.1',5901)); s.recv(12); s.sendall(b'RFB 003.008\n'); n=s.recv(1)[0]; s.recv(n); s.sendall(b'\x01'); s.recv(4); s.sendall(b'\x01'); h=s.recv(24); s.recv(struct.unpack('>I',h[20:24])[0])
s.sendall(struct.pack('>BxHii',2,2,-308,0)); s.sendall(struct.pack('>BBHHHH',3,0,0,0,1,1)); time.sleep(1)
s.sendall(struct.pack('>BxHHBx',251,1280,800,1)+struct.pack('>IHHHHI',0,0,0,1280,800,0)); s.settimeout(None)
while s.recv(65536): pass
P
rbt 20; (setsid nohup python3 $W/rfb.py >/dev/null 2>&1 &); sleep 15; vm 'cat /sys/class/drm/card*-Virtual-*/status; ps -ef | grep -E "[X]org|[x]fwm4" | cut -c1-150'; xs xfwm4 'xrandr | grep -E "^Screen|connected"; O=$(xrandr | awk "/ connected/{print \$1}"); set -- $O; [ -n "$2" ] && xrandr --output $1 --mode 1280x800 --pos 0x0 --primary --output $2 --mode 1280x800 --pos 1280x0; sleep 2; xrandr --listmonitors'; shot arch-boot
