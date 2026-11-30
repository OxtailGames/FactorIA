#!/usr/bin/env bash
# Downloads one file for a CI job and checks its SHA-256 BEFORE anything uses it.
#
#   scripts/ci-fetch.sh <url> <sha256> <output file>
#
# The file is written as <output file>.part and renamed only once its hash matched, so a wrong or half-written
# download is never left under the real name. A mismatch deletes it and stops the job with one line that names the
# file, the expected and the actual hash (docs/design/BUILDING_CI.md, "Pinned actions and downloads"). The hash tool is
# whichever the runner has: sha256sum (Linux, Git Bash on Windows), `shasum -a 256` (macOS) or PowerShell's Get-FileHash.
# Used by .github/workflows/ci.yml and release.yml (ccache and Inno Setup on Windows); each workflow lists its pinned
# URL, version and SHA-256 in one `env:` block at its top.
set -euo pipefail

if [ "$#" -ne 3 ]; then
    echo "usage: ci-fetch.sh <url> <sha256> <output file>" >&2
    exit 2
fi
url="$1"
expected="$(printf '%s' "$2" | tr 'A-F' 'a-f')"
out="$3"
name="${out##*[/\\]}"

if ! printf '%s' "$expected" | grep -Eq '^[0-9a-f]{64}$'; then
    echo "::error::ci-fetch.sh: the expected SHA-256 of $name is not 64 hex digits: '$2'"
    exit 2
fi

sha256_of() {
    if command -v sha256sum > /dev/null 2>&1; then
        sha256sum "$1" | cut -d' ' -f1
    elif command -v shasum > /dev/null 2>&1; then
        shasum -a 256 "$1" | cut -d' ' -f1
    else
        powershell -NoProfile -Command "(Get-FileHash -Algorithm SHA256 -LiteralPath '$1').Hash.ToLower()" | tr -d '\r'
    fi
}

part="$out.part"
rm -f "$part" "$out"
curl -fsSL --retry 3 --retry-delay 5 -o "$part" "$url"
actual="$(sha256_of "$part")"
if [ "$actual" != "$expected" ]; then
    rm -f "$part"
    echo "::error::$name downloaded from $url is not the pinned file: expected SHA-256 $expected, got $actual"
    exit 1
fi
mv "$part" "$out"
echo "$name: SHA-256 $actual matches the pin"
