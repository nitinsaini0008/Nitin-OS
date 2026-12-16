#!/bin/bash
set -euo pipefail
mkdir dist
split -b 1000000000 -d -a3 Nitin-OS.iso dist/Nitin-OS.iso.part
sha256sum Nitin-OS.iso > dist/SHA256SUMS
cd dist
sha256sum Nitin-OS.iso.part* >> SHA256SUMS
cat Nitin-OS.iso.part* | cmp - ../Nitin-OS.iso
sed 's/$/\r/' ../Merge.bat > Merge.bat
