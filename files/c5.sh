. files/lib.sh; get 1.2.3; get nightly
for img in ubuntu:22.04 debian:11 debian:12; do
start $img; docker exec -e DEBIAN_FRONTEND=noninteractive box bash -c "apt-get update -q >/dev/null; apt-get install -yq $(echo $UB | sed 's/libasound2t64/libasound2/') pulseaudio pulseaudio-utils sox > /tmp/apt.log 2>&1; echo apt=\$?; tail -1 /tmp/apt.log"; r user
for V in 1.2.3 nightly; do echo; echo "################ $V on $img $(uname -m)"; r rd /w/pkg/$V.deb
u x :87 -screen 0 1280x800x24; ux openbox; ux "xterm -geometry 60x10+20+600 -e bash -c 'while :; do date; sleep 0.2; done'"
docker exec -u u -e DISPLAY=:87 box bash -c 'export XDG_RUNTIME_DIR=/run/user/$(id -u); pulseaudio --check || pulseaudio -D --exit-idle-time=-1; sleep 1; pactl load-module module-null-sink sink_name=s1 >/dev/null; pactl set-default-sink s1; pactl info | grep Default'
ux 'export XDG_RUNTIME_DIR=/run/user/$(id -u); sox -q -n -r 48000 -c 2 /tmp/t.wav synth 120 sine 440; paplay /tmp/t.wav'; sleep 2
u server :87 | tail -3; py c5.py $V-$(echo $img | tr ':' '-'); u logs 6; done; done
