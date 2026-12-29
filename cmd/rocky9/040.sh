. $HOME/w/src/files/lib.sh; guest gnome-shell
vm 'rpm -q --scripts rustdesk | grep -n "pip\|pynput"; dnf install -y python3-pip >/dev/null 2>&1; pip3 install pynput 2>&1 | tail -1; pkill -x rustdesk; pkill -f pynput_service; sleep 1'
xbg gnome-shell 'rustdesk --server > /tmp/server.log 2>&1'; sleep 8; vm 'pgrep -af "[r]ustdesk|[p]ynput"; tail -3 /tmp/server.log'
py latency.py r9-119p-lower Legacy 'the quick brown fox jumps over the lazy dog'; shot r9-119p-lower
py latency.py r9-119p-mixed Legacy 'The Quick BROWN Fox: 12345 (jumps) over @home!'; shot r9-119p-mixed
py latency.py r9-119p-accents Legacy 'àéîõü ñç äöß €uro àéîõü ñç äöß'; shot r9-119p-accents
vm 'pgrep -af "[r]ustdesk|[p]ynput"; tail -5 /tmp/server.log; pkill -x rustdesk; pkill -f pynput_service; rm -rf /home/alice/.config/rustdesk'
echo "################ nightly"; vm 'rpm -e --noscripts rustdesk; dnf install -y /root/nightly.rpm > /tmp/rd.log 2>&1; echo install=$?; systemctl enable --now rustdesk'; sleep 8; opt "" 12
for m in Map Translate Legacy; do py latency.py r9-n-$m $m 'the quick brown fox jumps over the lazy dog'; done
for m in Translate Legacy; do py latency.py r9-n-$m-mixed $m 'The Quick BROWN Fox: 12345 (jumps) over @home!'; py latency.py r9-n-$m-accents $m 'àéîõü ñç äöß €uro àéîõü ñç äöß'; done; shot r9-n; rlogs 5
