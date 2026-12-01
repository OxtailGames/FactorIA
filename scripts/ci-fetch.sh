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

# The file is read from stdin, never named on the command line: `sha256sum <name>` puts a backslash in front of the hash
# when the name holds one (a Windows runner's $RUNNER_TEMP is D:\a\_temp), and `shasum` prints the name after the hash.
sha256_of() {
    if command -v sha256sum > /dev/null 2>&1; then
        sha256sum < "$1" | cut -d' ' -f1
    elif command -v shasum > /dev/null 2>&1; then
        shasum -a 256 < "$1" | cut -d' ' -f1
    else
        # The path travels in the environment, so a quote in it cannot end the PowerShell string.
        FA_FETCH_FILE="$1" powershell -NoProfile -Command \
            '(Get-FileHash -Algorithm SHA256 -LiteralPath $env:FA_FETCH_FILE).Hash.ToLower()' | tr -d '\r'
    fi
}

part="$out.part"
trap 'rm -f "$part"' EXIT  # a failed download or a wrong hash leaves no .part
rm -f "$part" "$out"
# GitHub release assets sometimes answer a non-standard 5xx (curl: (22) ... error: 618) that --retry alone does not retry;
# --retry-all-errors does (curl 7.71 and newer: Ubuntu 22.04 and later, macOS, Git for Windows).
curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "$part" "$url"
actual="$(sha256_of "$part")"
if [ "$actual" != "$expected" ]; then
    rm -f "$part"
    echo "::error::$name downloaded from $url is not the pinned file: expected SHA-256 $expected, got $actual"
    exit 1
fi
mv "$part" "$out"
echo "$name: SHA-256 $actual matches the pin"
