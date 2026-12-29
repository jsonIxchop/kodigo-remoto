. $HOME/w/src/files/lib.sh; vm poweroff; sleep 12; sudo pkill qemu-system; sleep 2
sudo qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 10240 -vga std -display none -drive file=vm.qcow2,if=virtio -drive file=seed.img,if=virtio,format=raw \
  -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22,hostfwd=tcp:127.0.0.1:21118-:21118 -device virtio-net-pci,netdev=n0 -monitor unix:$W/mon.sock,server,nowait -serial file:$W/serial.log -daemonize
wait_ssh; sleep 60; vm 'cat /proc/cmdline; ls /dev/dri /dev/fb* 2>&1; for s in $(loginctl list-sessions --no-legend | awk "{print \$1}"); do loginctl show-session $s -p Name -p Type -p Class | tr "\n" " "; echo; done; ps -ef | grep -E "[X]org" | cut -c1-150; systemctl status gdm --no-pager | tail -5; lspci | grep -i vga'; shot jam-boot
