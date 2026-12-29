. $HOME/w/src/files/lib.sh; guest gnome-shell
vmsh <<X
dnf install -y gcc python3-devel kernel-headers >/dev/null 2>&1; pip3 install pynput 2>&1 | tail -1; systemctl disable --now rustdesk; dnf remove -y rustdesk >/dev/null 2>&1; rpm -i --nodeps --noscripts /root/1.1.9.rpm; rpm -q rustdesk
rm -rf /home/alice/.config/rustdesk /tmp/RustDesk*; mkdir -p /home/alice/.config/rustdesk; printf "password = '%s'\n" "$RDPW" > /home/alice/.config/rustdesk/RustDesk.toml; printf "[options]\ndirect-server = 'Y'\ncustom-rendezvous-server = '127.0.0.1'\nverification-method = 'use-permanent-password'\n" > /home/alice/.config/rustdesk/RustDesk2.toml; chown -R alice: /home/alice/.config
X
xbg gnome-shell 'rustdesk --server > /tmp/server.log 2>&1'; sleep 8; vm 'pgrep -af "[r]ustdesk --|[p]ynput"; tail -3 /tmp/server.log'
for r in 1 2; do py latency.py r9-119p-lower$r Legacy 'the quick brown fox jumps over the lazy dog'; py latency.py r9-119p-mixed$r Legacy 'The Quick BROWN Fox: 12345 (jumps) over @home!'; py latency.py r9-119p-accents$r Legacy 'àéîõü ñç äöß €uro àéîõü ñç äöß'; done; shot r9-119p
vm 'pgrep -af "[r]ustdesk --|[p]ynput"; tail -5 /tmp/server.log'
