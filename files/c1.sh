. files/lib.sh; get 1.2.3; get nightly
start ubuntu:24.04; docker exec -e DEBIAN_FRONTEND=noninteractive box bash -c "apt-get update -q >/dev/null; apt-get install -yq $UB > /tmp/apt.log 2>&1; echo apt=\$?"; r user
one() { # one <tag> <display> <xvfb args...>
  local t=$1 d=$2; shift 2; echo; echo "## $V $t: Xvfb $d $*"; docker exec box sh -c "sed -i 's/:[0-9]*\$/$d/' /tmp/sess"; u x $d "$@"
  D=$d ux openbox; D=$d ux "xterm -geometry 90x30+20+20 -e bash -c 'cat > /tmp/typed'"; D=$d.1 ux 'xsetroot -solid "#2266aa"; xterm -geometry 60x20+50+50'; D=$d.0 ux 'xsetroot -solid "#226622"'; sleep 2
  [ -n "$PRE" ] && docker exec -u u -e DISPLAY=$d box bash -c "$PRE"
  u server $d | tail -3; py c1.py $V-$t $d; u logs 4; }
for V in 1.2.3 nightly; do echo "################ $V"; r rd /w/pkg/$V.deb
one single :87 -screen 0 1280x800x24
one twoscreens :87 -screen 0 1280x800x24 -screen 1 1024x768x24
one xinerama :87 +xinerama -screen 0 1280x800x24 -screen 1 1024x768x24
one norandr :100 -screen 0 1280x800x24 -extension RANDR
one display100 :100 -screen 0 1280x800x24
PRE='xrandr --setmonitor A 2560/600x1440/340+0+0 screen; xrandr --setmonitor B 2560/600x1440/340+1920+0 none; xrandr --listmonitors' one viewport :87 -screen 0 3840x1080x24
PRE='xrandr --setmonitor A 1840/600x1035/340+0+0 screen; xrandr --listmonitors' one underscan-small :87 -screen 0 1920x1080x24
done
