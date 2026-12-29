W=$HOME/w; F=$W/src/files; O=$W/out; P=$W/pic; mkdir -p $O $P $W/pkg $W/py; cd $W
[ -f sec ] || { echo "RDPW=$(openssl rand -hex 8); OSPW=e$(openssl rand -hex 4)" > sec; }; . ./sec; export RD_PW=$RDPW OUT=$P
SSHO="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=5 -i $W/vmkey"
vm() { ssh $SSHO -p 2222 root@127.0.0.1 "$@" < /dev/null; }
vmsh() { ssh $SSHO -p 2222 root@127.0.0.1 bash -s; }
vmcp() { scp -q $SSHO -P 2222 "$@"; }
mon() { echo "$*" | sudo socat - UNIX-CONNECT:$W/mon.sock >/dev/null; }
wait_ssh() { for i in $(seq 100); do vm true 2>/dev/null && return 0; sleep 3; done; echo "ssh timeout"; return 1; }
shot() { mon "screendump /tmp/q.ppm"; sleep 1; sudo chmod a+r /tmp/q.ppm; convert /tmp/q.ppm $P/$1.png; echo "screen $1: $(identify -format '%wx%h %k colours mean=%[fx:mean]' $P/$1.png)"; }
get() { local v=$1 s=$2 n=$1; [ $v = nightly ] && n=1.5.5; [ -f pkg/$v.${s##*.} ] || curl -fsSLo pkg/$v.${s##*.} https://github.com/rustdesk/rustdesk/releases/download/$v/rustdesk-$n-$s; sha256sum pkg/$v.${s##*.}; vmcp pkg/$v.${s##*.} root@127.0.0.1:/root/; }
py() { ( cp $F/*.py $W/py/; cd $W/py; [ -f message_pb2.py ] || protoc --python_out=. -I $F $F/message.proto; timeout ${T:-240} python3 "$@" 2>&1 ); }
host() { # host <image url>
  sudo chmod 666 /dev/kvm; sudo apt-get update -q >/dev/null
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq --no-install-recommends qemu-system-x86 qemu-utils cloud-image-utils socat imagemagick ffmpeg python3-protobuf protobuf-compiler >/dev/null 2>&1; echo host-apt=$?
  curl -fsSLo base.img "$1" || echo "NO IMAGE"; ls -l base.img
  qemu-img create -q -f qcow2 -F qcow2 -b base.img vm.qcow2 40G; ssh-keygen -q -t ed25519 -N '' -f vmkey
  cat > user-data <<UD
#cloud-config
disable_root: false
ssh_pwauth: false
users:
  - name: alice
    plain_text_passwd: $OSPW
    lock_passwd: false
    shell: /bin/bash
runcmd:
  - mkdir -p /root/.ssh
  - echo "$(cat vmkey.pub)" > /root/.ssh/authorized_keys
UD
  cloud-localds seed.img user-data
  sudo qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 10240 ${VGA:--device virtio-vga,xres=1280,yres=800} -display none \
    -drive file=vm.qcow2,if=virtio -drive file=seed.img,if=virtio,format=raw \
    -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22,hostfwd=tcp:127.0.0.1:21118-:21118 -device virtio-net-pci,netdev=n0 \
    -monitor unix:$W/mon.sock,server,nowait -serial file:$W/serial.log -daemonize
  wait_ssh; vm 'cloud-init status --wait; uname -r; . /etc/os-release; echo $PRETTY_NAME'
}
rbt() { vm 'systemctl reboot' || true; sleep 15; wait_ssh; sleep ${1:-25}; }
# settings, after the service is up
opt() { vmsh <<X
rustdesk --option custom-rendezvous-server 127.0.0.1; rustdesk --option direct-server Y; rustdesk --option allow-auto-update N; rustdesk --option verification-method use-permanent-password; $1
rustdesk --password $RDPW; sleep 2; systemctl restart rustdesk; sleep ${2:-10}; ss -ltnp | grep 21118 | cut -c1-120; pgrep -af "[r]ustdesk --" | cut -c1-100
X
}
# xs <process of the session> <command>: run in alice's session
xs() { vmsh <<X
P=\$(pgrep -u alice -x "$1" | head -1); [ -n "\$P" ] || { echo "no $1"; exit 1; }
while IFS= read -r -d '' v; do case \$v in DISPLAY=*|WAYLAND_DISPLAY=*|XAUTHORITY=*|DBUS_SESSION*|XDG_*|HOME=*|USER=*|LOGNAME=*|PATH=*|DESKTOP_SESSION=*|LANG=*) export "\$v";; esac; done < /proc/\$P/environ
cd /home/alice; setpriv --reuid=alice --regid=alice --init-groups bash -c '$2'
X
}
rlogs() { vm "for f in \$(find /root/.local/share/logs /home/alice/.local/share/logs -name '*.log' 2>/dev/null); do echo \"== \$f\"; grep -aE 'ERROR|WARN|panic|Failed' \$f | grep -vE '21116|21114|heartbeat|udit|STUN|hwcodec|cuda' | tail -${1:-8} | cut -c1-230; done"; }
guest() { vmcp $F/xs $F/reader.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/xs /usr/local/bin/reader.py'; export SESSION=$1; }
xs() { vm "xs '$1' $(printf %q "$2")"; }
xbg() { vm "setsid xs '$1' $(printf %q "$2") >/tmp/xbg.log 2>&1 </dev/null &"; }
# picker <seconds> <output>: answers the KDE portal's screen dialog while it is on the screen
picker() { local e=$((SECONDS + $1)) n; vmcp $F/kde-picker.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/kde-picker.py'
  while [ $SECONDS -lt $e ]; do n=$(xs plasmashell 'timeout 20 python3 /usr/local/bin/kde-picker.py dump' 2>/dev/null); if echo "$n" | grep -q "'Share'"; then echo "$n" > $O/picker.txt; for o in $2; do xs plasmashell "timeout 20 python3 /usr/local/bin/kde-picker.py focus $o" | tail -1; sleep 1; mon sendkey spc; sleep 1; done; shot picker-$((SECONDS)); xs plasmashell 'timeout 20 python3 /usr/local/bin/kde-picker.py share' | tail -1; sleep 4; fi; sleep 1; done; }
rlogs() { vm "for f in \$(find /root/.local/share/logs /home/alice/.local/share/logs -name '*.log' -mmin -${2:-4} 2>/dev/null | grep -v hwcodec); do grep -aE 'ERROR|WARN|panic|Failed|ot signal' \$f | grep -vE '21116|21114|heartbeat|udit|STUN|cuda|IPv6|manager exit' | tail -${1:-8} | cut -c1-230 | sed \"s#^#\$(basename \$(dirname \$f)): #\"; done"; }
