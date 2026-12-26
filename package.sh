#!/bin/bash
set -euo pipefail
rm -rf dist nitin-os
mkdir dist nitin-os
# Installer package: full latest commands, cumulative.
cp -r commands system wallpapers install.sh VERSION README.md nitin-os/
(cd nitin-os && sha256sum commands/nitin commands/nitin-* system/* wallpapers/*.png > SHA256SUMS)
tar -czf dist/nitin-os.tar.gz nitin-os
cp install.sh dist/install.sh
# ISO parts easy to download, each under GitHub's 2 GB asset limit.
size=$(stat -c%s Nitin-OS.iso)
parts=$(( (size + 1900000000 - 1) / 1900000000 ))
[ "$parts" -lt 3 ] && parts=3
chunk=$(( (size + parts - 1) / parts ))
echo "ISO $size bytes in $parts parts"
split -b "$chunk" -d -a3 Nitin-OS.iso dist/Nitin-OS.iso.part
sha256sum Nitin-OS.iso > dist/SHA256SUMS-ISO
cd dist
sha256sum Nitin-OS.iso.part* >> SHA256SUMS-ISO
cat Nitin-OS.iso.part* | cmp - ../Nitin-OS.iso
sed 's/$/\r/' ../Merge.bat > Merge.bat
ls -lh
