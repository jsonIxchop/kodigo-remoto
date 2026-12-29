# 13387: clicks between windows on Mint Cinnamon with the Flatpak
. $HOME/w/src/files/lib.sh; guest nemo-desktop
vm 'systemctl stop rustdesk; apt-get purge -yq rustdesk >/dev/null 2>&1; pkill -x rustdesk; DEBIAN_FRONTEND=noninteractive apt-get install -yq firefox >/dev/null 2>&1; which firefox; flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo; echo remote=$?'
cat > page.html <<'H'
<body style="margin:0"><textarea autofocus style="width:100%;height:95vh" oninput="document.title='T:'+this.value"></textarea><script>document.title='T:'</script>
H
vmcp page.html root@127.0.0.1:/home/alice/page.html; vm 'chown alice: /home/alice/page.html'
for V in 1.4.3 nightly; do echo; echo "################ Flatpak $V"; get $V x86_64.flatpak; vm "flatpak uninstall -y --noninteractive com.rustdesk.RustDesk >/dev/null 2>&1; timeout 900 flatpak install -y --noninteractive /root/$V.flatpak 2>&1 | tail -2; flatpak list --app"
vmsh <<X
pkill -x rustdesk; pkill -x xed; pkill -f firefox; pkill -x xterm; sleep 1; C=/home/alice/.var/app/com.rustdesk.RustDesk/config/rustdesk; rm -rf /home/alice/.var/app/com.rustdesk.RustDesk; mkdir -p \$C
printf "password = '%s'\n" "$RDPW" > \$C/RustDesk.toml; printf "[options]\ndirect-server = 'Y'\ncustom-rendezvous-server = '127.0.0.1'\nallow-auto-update = 'N'\nverification-method = 'use-permanent-password'\n" > \$C/RustDesk2.toml; chown -R alice: /home/alice/.var; rm -f /tmp/term; : > /home/alice/x.txt; chown alice: /home/alice/x.txt
X
xbg nemo-desktop 'gsettings set org.x.editor.preferences.editor create-backup-copy false; xed ~/x.txt'; xbg nemo-desktop 'xterm -T terminal -e bash -c "cat > /tmp/term"'; xbg nemo-desktop 'firefox --new-window file:///home/alice/page.html'; sleep 25
xs nemo-desktop 'P() { w=$(wmctrl -l | grep -i "$1" | head -1 | cut -d" " -f1); wmctrl -ir $w -b remove,maximized_vert,maximized_horz; sleep 0.3; wmctrl -ir $w -e 0,$2; }; P x.txt 10,30,600,340; P terminal 640,30,600,340; P "T:" 10,400,600,340; wmctrl -lG'
xbg nemo-desktop 'flatpak run com.rustdesk.RustDesk > /tmp/fp.log 2>&1'; sleep 15; xs nemo-desktop 'w=$(wmctrl -l | grep -E "RustDesk$" | head -1 | cut -d" " -f1); wmctrl -ir $w -b add,hidden; xdotool windowminimize $w'; vm 'ss -ltnp | grep 21118 | cut -c1-120; ps -eo user,args | grep "[r]ustdesk" | cut -c1-90'; shot $V-13387-before
RD_PLATFORM=Windows T=400 py focus.py $V-13387; shot $V-13387-after; vm "find /home/alice/.var -name '*.log' -mmin -5 | grep server | xargs grep -ahE 'ERROR|panic|signal' | grep -vE '2111|udit|IPv6|expected' | tail -5 | cut -c1-200"; vm 'pkill -x rustdesk; flatpak kill com.rustdesk.RustDesk'; done
