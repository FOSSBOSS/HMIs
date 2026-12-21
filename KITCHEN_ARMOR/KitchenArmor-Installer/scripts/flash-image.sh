#!/bin/bash
# Explicitly destructive: writes a completed image to a spare removable SD card.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: sudo $0 IMAGE.img /dev/WHOLE-SD-DISK" >&2; exit 2; }
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
IMG=$(realpath "$1"); DEV=$(realpath "$2")
[[ -f $IMG && -b $DEV && $(lsblk -dnro TYPE "$DEV") == disk ]] || { echo 'Expected a regular image and whole disk, not a partition.' >&2; exit 1; }
[[ -f $IMG.sha256 ]] || { echo 'Missing image checksum; refusing to flash unverified image.' >&2; exit 1; }
(cd "$(dirname "$IMG")"; sha256sum -c "$(basename "$IMG").sha256")
read -r rm tran < <(lsblk -dnro RM,TRAN "$DEV")
[[ $rm == 1 || ${tran:-} == usb ]] || { echo 'Only removable disks or USB readers accepted.' >&2; exit 1; }
[[ $(blockdev --getss "$DEV") == 512 ]] || { echo 'Expected 512-byte logical sectors.' >&2; exit 1; }
[[ $(blockdev --getsize64 "$DEV") -ge $(stat -c %s "$IMG") ]] || { echo 'Target too small.' >&2; exit 1; }
if lsblk -nr -o MOUNTPOINTS "$DEV" | grep -q '[^[:space:]]'; then echo 'Target or child is mounted/in use; unmount it first.' >&2; exit 1; fi
# Also refuse a device with stacked consumers (LVM, crypt, md, etc.).
while read -r node; do
    if [[ -n $(ls -A "/sys/class/block/${node##*/}/holders" 2>/dev/null) ]]; then echo "Active block consumer: $node" >&2; exit 1; fi
done < <(lsblk -nrpo NAME "$DEV")
lsblk -o NAME,SIZE,MODEL,SERIAL,TRAN,RM,MOUNTPOINTS "$DEV"
echo "ALL DATA ON $DEV WILL BE LOST. Image: $IMG"
read -r -p "Type exactly ERASE $DEV to continue: " confirm
[[ $confirm == "ERASE $DEV" ]] || exit 1
dd if="$IMG" of="$DEV" bs=4M conv=fsync status=progress
sync
cmp -n "$(stat -c %s "$IMG")" "$IMG" "$DEV"
echo 'Readback verified. Remove card safely and cold boot the HMI.'
