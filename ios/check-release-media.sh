#!/bin/bash
# Validate media bytes before a production archive is produced.
set -euo pipefail
cd "$(dirname "$0")"
fail() { printf 'error: Nature Sounds TY archive blocked: %s\n' "$*" >&2; exit 1; }
files=(
    NatureSoundsTY/Sounds/{rain,oceanwaves,forest,waterfall,whitenoise}.mp3
    NatureSoundsTY/Assets.xcassets/{home,rain,ocean,forest,waterfall,white,hub}.imageset/image.jpg
    NatureSoundsTY/Assets.xcassets/AppIcon.appiconset/icon.png
)
[[ "${PRODUCT_BUNDLE_IDENTIFIER:-}" != org.naturesoundsty.candidate && -n "${PRODUCT_BUNDLE_IDENTIFIER:-}" ]] || fail 'set the verified existing listing bundle identifier.'
[[ -n "${DEVELOPMENT_TEAM:-}" ]] || fail 'set the existing developer team.'
[[ -f MediaClearance.sha256 ]] || fail 'no release-cleared media hash manifest. Clear the redistribution rights first.'
allowed=( NatureSoundsTY/Sounds/README.txt NatureSoundsTY/Assets.xcassets/Contents.json )
for file in "${files[@]}"; do
    [[ -f "$file" && ! -L "$file" ]] || fail "missing approved media: $file."
    want=$(awk -v path="$file" '$2 == path && NF == 2 {print $1}' MediaClearance.sha256)
    [[ "$want" =~ ^[0123456789abcdef]{64}$ ]] || fail "missing unique approved SHA-256 for $file."
    have=$(shasum -a 256 "$file" | awk '{print $1}')
    [[ "$want" == "$have" ]] || fail "media differs from cleared version: $file."
    allowed+=("$file")
    if [[ "$file" == *.jpg || "$file" == *.png ]]; then
        allowed+=("$(dirname "$file")/Contents.json")
    fi
done
while IFS= read -r file; do
    found=false
    for path in "${allowed[@]}"; do
        if [[ "$file" == "$path" ]]; then found=true; break; fi
    done
    [[ "$found" == true && ! -L "$file" ]] || fail "unexpected asset could be bundled: $file."
done < <(find NatureSoundsTY/Assets.xcassets NatureSoundsTY/Sounds \( -type f -o -type l \) -print)
icon="NatureSoundsTY/Assets.xcassets/AppIcon.appiconset/icon.png"
dimensions=$(/usr/bin/sips -g pixelWidth -g pixelHeight -g hasAlpha "$icon")
grep -q 'pixelWidth: 1024$' <<<"$dimensions" || fail 'icon must be 1024 pixels wide.'
grep -q 'pixelHeight: 1024$' <<<"$dimensions" || fail 'icon must be 1024 pixels tall.'
grep -q 'hasAlpha: no$' <<<"$dimensions" || fail 'icon must have no alpha channel.'
[[ "${ASSETCATALOG_COMPILER_APPICON_NAME:-}" == AppIcon ]] || fail 'enable the approved AppIcon set in the local build configuration.'
printf '%s\n' 'Nature Sounds TY release media matches the reviewed allowlist.'
