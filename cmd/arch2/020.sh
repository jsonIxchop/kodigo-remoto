. $HOME/w/src/files/lib.sh; guest xfwm4; get 1.4.6 0-x86_64.pkg.tar.zst; get nightly 0-x86_64.pkg.tar.zst; vm 'cd /root; for v in 1.4.6 nightly; do mv $v.zst $v.pkg.tar.zst; done; ls -l /root/*.zst'
xbg xfwm4 'pkill -f xfce4-display-settings; xterm -geometry 60x20+100+100 & xterm -geometry 60x20+1400+300'
lay() { echo; echo "## $V: $1"; xs xfwm4 "xrandr $2; sleep 3; xrandr --listmonitors; xrandr | head -1"; T=100 py mouse2.py $V-$3; shot $V-$3-head0; }
for V in 1.4.6 nightly; do echo "################ $V"; vm "pacman -U --noconfirm /root/$V.pkg.tar.zst > /tmp/rd.log 2>&1; echo install=\$?; tail -2 /tmp/rd.log; systemctl enable --now rustdesk; systemctl restart rustdesk"; sleep 6; opt "" 12
lay "two 1280x800 side by side" "--output Virtual-1 --mode 1280x800 --pos 0x0 --scale 1x1 --primary --output Virtual-2 --mode 1280x800 --pos 1280x0 --scale 1x1" plain
lay "second one left of the primary and lower" "--output Virtual-1 --mode 1280x800 --pos 1024x0 --primary --output Virtual-2 --mode 1024x768 --pos 0x200" left
lay "second one scaled 1.5" "--output Virtual-1 --mode 1280x800 --pos 0x0 --primary --output Virtual-2 --mode 1280x800 --scale 1.5x1.5 --pos 1280x0" scaled
lay "a viewport: 1600x1000 shown on 1280x800" "--output Virtual-2 --off --output Virtual-1 --mode 1280x800 --scale-from 1600x1000 --pos 0x0" viewport
lay "panning in 2560x1440" "--output Virtual-1 --mode 1280x800 --scale 1x1 --panning 2560x1440" panning
xs xfwm4 "xrandr --output Virtual-1 --panning 0x0 --mode 1280x800 --scale 1x1 --pos 0x0 --primary --output Virtual-2 --mode 1280x800 --scale 1x1 --pos 1280x0"; done; rlogs 4
