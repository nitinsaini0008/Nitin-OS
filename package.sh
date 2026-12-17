#!/bin/bash
set -euo pipefail
rm -rf dist nitin-os
mkdir dist nitin-os
# Installer package: full latest commands, cumulative.
cp -r commands install.sh VERSION README.md nitin-os/
(cd nitin-os && sha256sum commands/nitin-* > SHA256SUMS)
tar -czf dist/nitin-os.tar.gz nitin-os
cp install.sh dist/install.sh
# ISO parts, each below 1 GB.
split -b 300000000 -d -a3 Nitin-OS.iso dist/Nitin-OS.iso.part
sha256sum Nitin-OS.iso > dist/SHA256SUMS-ISO
cd dist
sha256sum Nitin-OS.iso.part* >> SHA256SUMS-ISO
cat Nitin-OS.iso.part* | cmp - ../Nitin-OS.iso
sed 's/$/\r/' ../Merge.bat > Merge.bat
ls -lh
