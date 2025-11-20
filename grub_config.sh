#!/usr/bin/env bash
set -euo pipefail
set -x

sed -i 's/^[[:space:]]*#GRUB_DISABLE_OS_PROBER=false/GRUB_DISABLE_OS_PROBER=false/' /etc/default/grub

efibootmgr

grub-install --target=x86_64-efi --efi-directory=/boot --recheck

efibootmgr

echo "PLEASE REBOOT"
