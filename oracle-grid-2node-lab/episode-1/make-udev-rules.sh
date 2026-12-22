#!/bin/bash
# Run as root on BOTH nodes. Gives each shared disk a fixed name in /dev/exalab, by its serial number.
# The order is the order in the VMX file: scsi1:0, scsi1:1, ...
names=(QUORUM_DB OCR1 OCR2)
rules=/etc/udev/rules.d/99-exalab-asm.rules
# the shared controller is the one that holds the 2 GB quorum disk
for d in /sys/block/sd*; do
  [ "$(lsblk -dnbo SIZE /dev/${d##*/})" = $((2*1024**3)) ] && q=$(basename "$(readlink -f $d/device)") && host=${q%%:*}
done
[ -n "$host" ] || { echo "2 GB quorum disk not found: check the VMX lines"; exit 1; }
: > "$rules"
for d in /sys/block/sd*; do
  hctl=$(basename "$(readlink -f $d/device)"); [ "${hctl%%:*}" = "$host" ] || continue
  t=$(echo "$hctl" | cut -d: -f3); n=${names[$t]}; [ -n "$n" ] || continue
  s=$(udevadm info -q property -n /dev/${d##*/} | sed -n 's/^ID_SERIAL=//p')
  [ -n "$s" ] || { echo "no serial for $n: is disk.EnableUUID set?"; exit 1; }
  echo "KERNEL==\"sd*\", ENV{DEVTYPE}==\"disk\", ENV{ID_SERIAL}==\"$s\", SYMLINK+=\"exalab/$n\", OWNER=\"grid\", GROUP=\"asmadmin\", MODE=\"0660\"" >> "$rules"
done
udevadm control --reload-rules; udevadm trigger --subsystem-match=block --action=change; udevadm settle
ls -l /dev/exalab/; echo "$(ls /dev/exalab | wc -l) disks (must be 3)"
