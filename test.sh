#!/bin/bash
set -eu
qemu-system-x86_64 -accel tcg -cpu max -m 2048 -smp 2 -display none -serial file:serial.log -nic none -no-reboot -smbios type=1,product=NITIN_CI -cdrom Nitin-OS.iso &
pid=$!
trap 'kill "$pid" || true; tail -100 serial.log' EXIT
for i in {1..360}; do
  sleep 2
  kill -0 "$pid"
  if grep -q NITIN_TEST_FAILED serial.log; then exit 1; fi
  if grep -q '^NITIN_BOOT_OK' serial.log; then exit 0; fi
done
exit 1
