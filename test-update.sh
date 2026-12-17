#!/bin/bash
set -euo pipefail
# Test cumulative update: good package installs, corrupt package is rejected
# and version is not changed.
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/pkg/nitin-os/commands" "$work/bin" "$work/www"
cp commands/nitin-* "$work/pkg/nitin-os/commands/"
cp install.sh README.md "$work/pkg/nitin-os/"
echo 9.9.9 > "$work/pkg/nitin-os/VERSION"
(cd "$work/pkg/nitin-os" && sha256sum commands/nitin-* > SHA256SUMS)
tar -czf "$work/www/nitin-os.tar.gz" -C "$work/pkg" nitin-os
export NITIN_UPDATE_BASE="file://$work/www"
# Redirect sudo installs to a test folder.
cat > "$work/bin/sudo" <<EOF
#!/bin/bash
if [ "\$1" = install ]; then shift; exec install "\$@" ; fi
if [ "\$1" = tee ]; then cat > "$work/version"; exit 0; fi
exec "\$@"
EOF
chmod +x "$work/bin/sudo"
# Point install target to test bin by PATH trick: replace /usr/local/bin in a copy.
sed "s|/usr/local/bin|$work/bin|g; s|/etc/nitin-version|$work/version|g" commands/nitin-update > "$work/nitin-update"
chmod +x "$work/nitin-update"
PATH="$work/bin:$PATH" bash "$work/nitin-update"
test "$(cat "$work/version")" = 9.9.9
test -x "$work/bin/nitin-help"
# Corrupt one command inside the package: update must fail, version stays.
echo bad >> "$work/pkg/nitin-os/commands/nitin-help"
tar -czf "$work/www/nitin-os.tar.gz" -C "$work/pkg" nitin-os
echo 8.8.8 > "$work/pkg/nitin-os/VERSION"
tar -czf "$work/www/nitin-os.tar.gz" -C "$work/pkg" nitin-os
if PATH="$work/bin:$PATH" bash "$work/nitin-update"; then
  echo "Corrupt update was accepted"
  exit 1
fi
test "$(cat "$work/version")" = 9.9.9
echo "Update test passed."
