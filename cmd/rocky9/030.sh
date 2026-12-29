. $HOME/w/src/files/lib.sh; guest gnome-shell
xs gnome-shell 'gsettings set org.gnome.desktop.session idle-delay 0; gsettings set org.gnome.desktop.screensaver lock-enabled false; gdbus call --session --dest org.gnome.ScreenSaver --object-path /org/gnome/ScreenSaver --method org.gnome.ScreenSaver.SetActive false'
vmsh <<'X'
rpm -qp --requires /root/1.1.9.rpm | grep -vE "rpmlib" | tr '\n' ' '; echo; for p in $(rpm -qp --requires /root/1.1.9.rpm | grep -vE "rpmlib|uming|\(" | awk '{print $1}'); do dnf install -y $p >/dev/null 2>&1 || echo "no $p"; done
rpm -i --nodeps --noscripts /root/1.1.9.rpm; rpm -q rustdesk; systemctl stop rustdesk 2>/dev/null; ldd $(readlink -f $(which rustdesk)) | grep "not found"; ls -l /usr/lib/rustdesk
X
xbg gnome-shell 'rustdesk --server > /tmp/server.log 2>&1'; sleep 8; vm 'pgrep -af "[r]ustdesk"; ss -ltnp | grep 21118; tail -5 /tmp/server.log'
py latency.py r9-119-lower Legacy 'the quick brown fox jumps over the lazy dog'; shot r9-119-lower
py latency.py r9-119-mixed Legacy 'The Quick BROWN Fox: 12345 (jumps) over @home!'; shot r9-119-mixed
vm 'pgrep -af "[r]ustdesk"; tail -5 /tmp/server.log; top -bn1 | head -12 | tail -6'
