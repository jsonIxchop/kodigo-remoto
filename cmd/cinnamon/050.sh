# 13463: what a server that ended during a session leaves behind; and a first connection made at the login screen
. $HOME/w/src/files/lib.sh; . $F/mint.sh; guest nemo-desktop
for V in 1.4.6 nightly; do echo; echo "################ $V"; ctl_install $V
vm "export DEBIAN_FRONTEND=noninteractive; systemctl stop rustdesk; pkill -x rustdesk; umount -l /tmp/RustDesk*/cliprdr* 2>/dev/null; rm -rf /tmp/RustDesk*; apt-get install -yq --allow-downgrades /root/$V.deb > /tmp/rd.log 2>&1; echo install=\$?; systemctl restart rustdesk"; sleep 8; opt "" 12 | grep 21118 | cut -c1-60
echo "# 1. a normal session"; ctl_connect; fuse_state; paste_there $V-13463b-1
echo "# 2. the server killed during the session, then a new session"; vm 'pkill -9 -f "rustdesk --server"'; sleep 12; fuse_state; ctl_connect; fuse_state; paste_there $V-13463b-2; paste_here
echo "# 3. the service restarted during the session (what an update does), then a new session"; vm 'systemctl restart rustdesk'; sleep 14; ctl_connect; fuse_state; paste_there $V-13463b-3
rlogs 6 5 | grep -iE "fuse|clip|mount"
echo "# 4. first connected at the login screen, then logged in"; docker exec ctl pkill -x rustdesk; vm 'systemctl stop rustdesk; pkill -x rustdesk; umount -l /tmp/RustDesk*/cliprdr* 2>/dev/null; rm -rf /tmp/RustDesk*; sed -i "s/^autologin-user/#autologin-user/" /etc/lightdm/lightdm.conf; systemctl restart lightdm; sleep 8; systemctl start rustdesk'; sleep 15
fuse_state; ctl_connect 20; shot $V-greeter; fuse_state
vm 'sed -i "s/^#autologin-user/autologin-user/" /etc/lightdm/lightdm.conf; systemctl restart lightdm'; sleep 35; fuse_state; ctl_connect; fuse_state; paste_there $V-13463b-4; paste_here; rlogs 6 3 | grep -iE "fuse|clip|mount"; done; docker exec ctl pkill -x rustdesk
