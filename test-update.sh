#!/bin/bash
set -euo pipefail
export source_dir=$PWD/dist
app=$PWD/nitin
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
curl() {
    cp "$source_dir/${2##*/}" "$4"
    if [[ ${CORRUPT:-} && $4 == *.part000 ]]; then echo bad >> "$4"; fi
}
export -f curl
if CORRUPT=1 bash "$app" update; then exit 1; fi
test ! -e Nitin-OS.iso
bash "$app" update
cmp Nitin-OS.iso "$source_dir/../Nitin-OS.iso"
