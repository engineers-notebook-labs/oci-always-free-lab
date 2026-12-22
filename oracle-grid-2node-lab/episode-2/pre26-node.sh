#!/bin/bash
# [root] BOTH nodes: prepare for the 26ai Grid upgrade
dnf -y -q install compat-openssl10 fontconfig 2>&1 | tail -2
printf 'kernel.panic = 10\nkernel.panic_on_oops = 1\n' > /etc/sysctl.d/97-exalab-26ai.conf; sysctl -q -p /etc/sysctl.d/97-exalab-26ai.conf
sed -i 's/GROUP="asmadmin"/GROUP="asmdba"/' /etc/udev/rules.d/99-exalab-asm.rules; udevadm control --reload-rules; udevadm trigger --subsystem-match=block --action=change; udevadm settle
grep -q '/dev/shm' /etc/fstab || echo 'tmpfs /dev/shm tmpfs defaults,size=2g 0 0' >> /etc/fstab; mount -o remount,size=2g /dev/shm
for p in /var/tmp/.oracle /tmp/.oracle /usr/tmp/.oracle; do grep -q "^x $p" /usr/lib/tmpfiles.d/tmp.conf || echo "x $p*" >> /usr/lib/tmpfiles.d/tmp.conf; done
echo "$(hostname -s): $(rpm -q compat-openssl10 fontconfig | tr '\n' ' ') panic=$(sysctl -n kernel.panic) shm=$(df -m /dev/shm | awk 'NR==2{print $2}')MB"; ls -lL /dev/exalab | awk 'NR>1{print $1,$3,$4,$NF}' | sort -u | head -8
