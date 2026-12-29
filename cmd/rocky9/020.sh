. $HOME/w/src/files/lib.sh; guest gnome-shell; get 1.1.9 fedora28-centos8.rpm; get nightly 0.x86_64.rpm
vmsh <<X
dnf install -y /root/1.1.9.rpm > /tmp/rd.log 2>&1; echo install 1.1.9=\$?; tail -4 /tmp/rd.log; systemctl stop rustdesk; systemctl disable rustdesk 2>/dev/null
for h in /home/alice; do mkdir -p \$h/.config/rustdesk; printf "password = '%s'\n" "$RDPW" > \$h/.config/rustdesk/RustDesk.toml; printf "[options]\ndirect-server = 'Y'\ncustom-rendezvous-server = '127.0.0.1'\nallow-auto-update = 'N'\nverification-method = 'use-permanent-password'\n" > \$h/.config/rustdesk/RustDesk2.toml; done; chown -R alice: /home/alice/.config
X
xbg gnome-shell 'rustdesk --server > /tmp/server.log 2>&1'; sleep 8; vm 'pgrep -af "[r]ustdesk"; ss -ltnp | grep 21118; tail -5 /tmp/server.log'
py latency.py r9-119-lower Legacy 'the quick brown fox jumps over the lazy dog'; shot r9-119-lower
py latency.py r9-119-mixed Legacy 'The Quick BROWN Fox: 12345 (jumps) over @home!'; shot r9-119-mixed
vm 'pgrep -af "[r]ustdesk"; tail -5 /tmp/server.log; top -bn1 | head -12 | tail -6'
