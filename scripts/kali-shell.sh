#!/system/bin/sh
exec chroot /data/local/nhsystem/kali-arm64 /bin/sh -c 'PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin; export HOME=/root; export TERM=xterm; cd /root; exec /bin/bash'
