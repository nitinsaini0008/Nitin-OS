#!/bin/bash
set -euo pipefail
rm -rf dist nitin-os
mkdir dist nitin-os
# Installer package: full latest commands, cumulative.
cp -r commands system wallpapers install.sh VERSION README.md nitin-os/
(cd nitin-os && sha256sum commands/nitin commands/nitin-* system/* wallpapers/*.png > SHA256SUMS)
tar -czf dist/nitin-os.tar.gz nitin-os
cp install.sh dist/install.sh
# ISO in only 3 parts, easy to download.
size=$(stat -c%s Nitin-OS.iso)
chunk=$(( (size + 2) / 3 ))
split -b "$chunk" -d -a3 Nitin-OS.iso dist/Nitin-OS.iso.part
sha256sum Nitin-OS.iso > dist/SHA256SUMS-ISO
cd dist
sha256sum Nitin-OS.iso.part* >> SHA256SUMS-ISO
cat Nitin-OS.iso.part* | cmp - ../Nitin-OS.iso
sed 's/$/\r/' ../Merge.bat > Merge.bat
ls -lh
