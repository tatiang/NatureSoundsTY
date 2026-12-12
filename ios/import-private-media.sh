#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $# = 1 ]] || { echo "Usage: $0 /absolute/path/to/the/original-candidate.zip" >&2; exit 64; }
zip=$1
expected=e7cae6860ab9ee4b0cdb4a943d85c870339a7587c792b51cd70736b3ae57f0b7
actual=$(shasum -a 256 "$zip" | awk '{print $1}')
[[ "$actual" = "$expected" ]] || { echo "Candidate ZIP checksum does not match; nothing was imported." >&2; exit 65; }
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
unzip -q "$zip" -d "$temp"
source="$temp/NatureSoundsTY_iOS_v2.0.1/NatureSoundsTY"
cp "$source/"*.mp3 NatureSoundsTY/Sounds/
mkdir -p PrivateArtwork
for set in "$source/Assets.xcassets/"*set; do
    if [[ "$(basename "$set")" = AppIcon.appiconset ]]; then
        # The ZIP's 1094x1823 image is not a valid App Store icon.
        cp -R "$set" PrivateArtwork/
        continue
    fi
    dest="NatureSoundsTY/Assets.xcassets/$(basename "$set")"
    mkdir -p "$dest"
    cp "$set/"* "$dest/"
done
printf '%s\n' "Candidate icon held privately; provide a verified original square icon separately."
printf '%s\n' "Imported private development media only. Do not publish without clearance."
