. $HOME/w/src/files/lib.sh; host https://dl.rockylinux.org/pub/rocky/9/images/x86_64/Rocky-9-GenericCloud-Base.latest.x86_64.qcow2
vmsh <<'X'
setenforce 0; sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
dnf install -y epel-release >/dev/null 2>&1; dnf install -y --setopt=install_weak_deps=False gdm gnome-shell gnome-session-xsession gnome-terminal gedit xorg-x11-server-Xorg xorg-x11-drv-libinput xorg-x11-utils xdotool libxdo mesa-dri-drivers dejavu-sans-fonts > /tmp/dnf.log 2>&1; echo dnf=$?; tail -2 /tmp/dnf.log; rpm -q gnome-shell xorg-x11-server-Xorg gdm
sed -i 's/^#\?WaylandEnable=.*/WaylandEnable=false/; s/^\[daemon\]/[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=alice/' /etc/gdm/custom.conf; grep -q WaylandEnable=false /etc/gdm/custom.conf || sed -i 's/^\[daemon\]/[daemon]\nWaylandEnable=false/' /etc/gdm/custom.conf; cat /etc/gdm/custom.conf | grep -v "^#"; systemctl set-default graphical.target; systemctl disable --now firewalld 2>/dev/null
X
rbt 45; vm 'loginctl list-sessions --no-legend; for s in $(loginctl list-sessions --no-legend | awk "{print \$1}"); do loginctl show-session $s -p Name -p Type -p Class | tr "\n" " "; echo; done; ps -ef | grep -E "[X]org" | cut -c1-150'; shot r9-boot
