. $HOME/w/src/files/lib.sh; guest plasmashell
vm 'for f in $(ls -t $(find /home/alice/.local/share/logs/RustDesk /root/.local/share/logs -name "*.log" -mmin -40 | grep -E "server|service") | head -6); do echo "== $f"; grep -aiE "wayland|pipewire|portal|restore|stream|capturer|panic|signal|timeout|display" $f | sed -E "s/[0-9]{9,}/N/g" | tail -14 | cut -c1-230; done'
vm 'journalctl -b --since "-40min" --no-pager | grep -iE "xdg-desktop-portal|kwin_wayland|pipewire" | tail -12 | cut -c1-220'
