#!/usr/bin/env bash
set -euo pipefail
set -x

# COLORS
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
RESET="\e[0m"

_DISK=""
_TARGET=""

# get flag values
for arg in "$@"; do
  case $arg in
    --disk=*)
      _DISK="${arg#*=}"
      ;;
    --target=*)
      _TARGET="${arg#*=}"
      ;;
    *)
      echo -e "${RED}Invalid flag: ${RESET} $arg"
      echo -e "${YELLOW}Usage:${RESET} $0 --disk=/dev/sdX --target=/mnt/whatever"
      exit 1
      ;;
  esac
done

# validate flags
if [ -z "$_TARGET" ]; then
  echo -e "${RED}--target is required${RESET}"
  exit 1
fi

if [ -z "$_DISK" ]; then
  echo -e "${RED}--disk is required${RESET}"
  exit 1
fi

# check block device
if [[ ! -b "$_DISK" ]]; then
  echo -e "${RED}Error:${RESET} $_DISK is not a valid block device"
  exit 1
fi

# check target exists
if [[ ! -d "$_TARGET" ]]; then
  echo -e "${RED}ERROR:${RESET} target directory does not exist ($_TARGET)"
  exit 1
fi

# check root
if [[ "$EUID" -ne 0 ]]; then
  echo -e "${RED}Please run as root or sudo${RESET}"
  exit 1
fi

# check if disk is already mounted
if mountpoint -q "$_TARGET"; then
  echo -e "${RED}Error:${RESET} $_TARGET already mounted"
  exit 1
fi

echo -e "${BLUE}mounting disk...${RESET}"
echo -e "${YELLOW}DISK:${RESET} $_DISK"
echo -e "${YELLOW}TARGET:${RESET} $_TARGET"
mount "$_DISK" "$_TARGET"
echo -e "${GREEN}DISK MOUNTED${RESET}"

echo -e "${BLUE}Running os-prober...${RESET}"
os-prober
echo -e "${GREEN}os-prober success${RESET}"

echo -e "${BLUE}Making grub config...${RESET}"
grub-mkconfig -o /boot/grub/grub.cfg
echo -e "${GREEN}SUCCESS${RESET}"

echo -e "${GREEN}ALREADY SUCCESS 🚀${RESET}"
echo -e "${YELLOW}PLEASE REBOOT${RESET}"
echo "good luck 🍀"
