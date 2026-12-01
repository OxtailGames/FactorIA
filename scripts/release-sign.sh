#!/usr/bin/env bash
#
# The signing half of a release (docs/design/BUILDING_RELEASE.md, "Signing the release checksums"): the `publish` job
# of .github/workflows/release.yml runs it with the release key, and the job `sign-check` of the same workflow runs it
# on every pull request that changes the workflow, with a key made on the spot, so the whole path (the libraries the
# signing factoria needs, the list, the signature, the check) is exercised before a tag depends on it. Ubuntu runner.
#
#   scripts/release-sign.sh prepare <dist> <signer dir>
#       Unpacks <dist>/FactorIA-linux-x64.tar.gz (the factoria of the release itself) into <signer dir>, installs the
#       shared libraries that factoria needs and the runner lacks (apt; found with `ldd`, never a fixed guess), and
#       fails with an ::error:: that lists what `ldd` still reports as "not found".
#   scripts/release-sign.sh sums <dist> <tag>
#       Writes <dist>/RELEASE_VERSION (the tag, vMAJOR.MINOR.PATCH) and <dist>/SHA256SUMS (the sha256sum of every file of
#       <dist>, names only, sorted; RELEASE_VERSION is in the list).
#   scripts/release-sign.sh sign <dist> <signer dir> --key-env NAME | --key-file PATH
#       Writes <dist>/SHA256SUMS.sig, the Ed25519 signature of the list, with the private key in the environment variable
#       NAME (64 hex characters) or in a key file `crypto.keygen` wrote. Nothing here prints the key.
#   scripts/release-sign.sh verify <dist> <signer dir> <public key>
#       Checks the signature against the public key (64 hex characters), then every file against the list.
#   scripts/release-sign.sh throwaway <signer dir> <key file>
#       Makes a key pair with `crypto.keygen` (the private key into <key file>, which must not exist) and prints the
#       public key. For a pull request: that key signs a list nobody publishes.
#
# <dist> and <signer dir> may be relative; they are made absolute first (the commands of factoria read relative paths
# inside a project folder).
set -euo pipefail

die() {
    if [[ -n "${GITHUB_ACTIONS:-}" ]]; then echo "::error::$*" >&2; else echo "error: $*" >&2; fi
    exit 1
}

usage() { sed -n '2,/^set -euo/{/^set -euo/d;s/^# \{0,1\}//;p}' "${BASH_SOURCE[0]}"; }

abs_dir() { (cd "$1" 2> /dev/null && pwd) || die "the folder '$1' does not exist"; }

# The Ubuntu 24.04 package that holds a shared library, for the libraries a Linux factoria can be linked against (X11,
# OpenGL/EGL, ALSA; engine/platform/CMakeLists.txt) and the usual neighbours. A library not listed stops the script with
# its name, so the table grows by one line when that happens.
package_for_soname() {
    case "$1" in
        libEGL.so.1) echo libegl1 ;;
        libGL.so.1) echo libgl1 ;;
        libGLX.so.0) echo libglx0 ;;
        libGLdispatch.so.0) echo libglvnd0 ;;
        libOpenGL.so.0) echo libopengl0 ;;
        libGLESv2.so.2) echo libgles2 ;;
        libX11.so.6) echo libx11-6 ;;
        libXi.so.6) echo libxi6 ;;
        libXcursor.so.1) echo libxcursor1 ;;
        libXrandr.so.2) echo libxrandr2 ;;
        libXext.so.6) echo libxext6 ;;
        libXfixes.so.3) echo libxfixes3 ;;
        libXrender.so.1) echo libxrender1 ;;
        libXinerama.so.1) echo libxinerama1 ;;
        libxcb.so.1) echo libxcb1 ;;
        libxkbcommon.so.0) echo libxkbcommon0 ;;
        libasound.so.2) echo libasound2t64 ;;
        libvulkan.so.1) echo libvulkan1 ;;
        libcurl.so.4) echo libcurl4t64 ;;
        libwayland-client.so.0) echo libwayland-client0 ;;
        *) ;;
    esac
}

# The libraries `ldd` cannot find for $1, one soname per line.
missing_libs() { { ldd "$1" 2>&1 || true; } | awk '/not found/ { print $1 }' | sort -u; }

install_missing_libs() {
    local fa="$1" round missing so pkg pkgs unknown sudo=() updated=0
    if [[ "$(id -u)" -ne 0 ]]; then sudo=(sudo); fi
    for round in 1 2 3; do
        missing="$(missing_libs "$fa")"
        [[ -n "$missing" ]] || return 0
        pkgs=()
        unknown=()
        while read -r so; do
            [[ -n "$so" ]] || continue
            pkg="$(package_for_soname "$so")"
            if [[ -n "$pkg" ]]; then pkgs+=("$pkg"); else unknown+=("$so"); fi
        done <<< "$missing"
        if [[ "${#unknown[@]}" -gt 0 ]]; then
            die "$fa needs shared libraries that this runner lacks and scripts/release-sign.sh knows no package for: ${unknown[*]}. Add them to package_for_soname() (the list of what is missing is: $(ldd "$fa" 2>&1 | grep 'not found' | sed 's/^[[:space:]]*//' | tr '\n' ';'))"
        fi
        echo "==> round $round: $fa lacks $(echo "$missing" | tr '\n' ' ')-> apt installs ${pkgs[*]}"
        if [[ "$updated" == 0 ]]; then
            # A stale or half-failing package index must not stop the install of packages that may be in the cache.
            "${sudo[@]}" apt-get update -o Acquire::Retries=3 || echo "::warning::apt-get update failed; installing from the package lists the runner has"
            updated=1
        fi
        "${sudo[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends -o Acquire::Retries=3 "${pkgs[@]}" ||
            die "apt-get could not install ${pkgs[*]}, which $fa needs"
    done
    missing="$(missing_libs "$fa")"
    if [[ -n "$missing" ]]; then
        die "$fa still lacks shared libraries after installing their packages: $(ldd "$fa" 2>&1 | grep 'not found' | sed 's/^[[:space:]]*//' | tr '\n' ';')"
    fi
}

cmd_prepare() {
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    local dist signer fa
    dist="$(abs_dir "$1")"
    mkdir -p "$2"
    signer="$(abs_dir "$2")"
    [[ -f "$dist/FactorIA-linux-x64.tar.gz" ]] || die "$dist/FactorIA-linux-x64.tar.gz does not exist: the factoria that signs is the one of the Linux package of this release"
    tar -xzf "$dist/FactorIA-linux-x64.tar.gz" -C "$signer"
    fa="$signer/FactorIA/factoria"
    [[ -x "$fa" ]] || die "$fa is not in the Linux package (or is not executable)"
    install_missing_libs "$fa"
    "$fa" version
}

cmd_sums() {
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    local dist tag list
    dist="$(abs_dir "$1")"
    tag="$2"
    # The updater and `factoria setup players` require RELEASE_VERSION to equal the tag they asked for.
    if ! printf '%s' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
        die "the tag '$tag' is not vMAJOR.MINOR.PATCH: the updater could not place this release"
    fi
    # RELEASE_VERSION is made before the list, so the signed list names it like every other file: whoever serves old
    # signed files under a newer tag (a rollback) is told by it.
    printf '%s\n' "$tag" > "$dist/RELEASE_VERSION"
    list="$(mktemp)"  # outside <dist>: the list does not name itself
    (cd "$dist" && find . -maxdepth 1 -type f -printf '%P\n' | LC_ALL=C sort | xargs -d '\n' sha256sum) > "$list"
    test -s "$list"
    grep -q '  RELEASE_VERSION$' "$list"
    mv "$list" "$dist/SHA256SUMS"
    chmod 644 "$dist/SHA256SUMS"  # mktemp made it 0600
    cat "$dist/SHA256SUMS"
}

cmd_sign() {
    [[ $# -eq 4 ]] || { usage >&2; exit 2; }
    local dist signer fa args
    dist="$(abs_dir "$1")"
    signer="$(abs_dir "$2")"
    fa="$signer/FactorIA/factoria"
    [[ -x "$fa" ]] || die "$fa does not exist: run 'release-sign.sh prepare' first"
    [[ -s "$dist/SHA256SUMS" ]] || die "$dist/SHA256SUMS does not exist: run 'release-sign.sh sums' first"
    case "$3" in
        --key-env)
            [[ -n "${!4:-}" ]] || die "the environment variable $4 is empty: a release is never published without a signed SHA256SUMS"
            args="$(jq -cn --arg file "$dist/SHA256SUMS" --arg keyEnv "$4" '{file: $file, keyEnv: $keyEnv}')"
            ;;
        --key-file)
            args="$(jq -cn --arg file "$dist/SHA256SUMS" --arg key "$4" '{file: $file, key: $key}')"
            ;;
        *) usage >&2; exit 2 ;;
    esac
    "$fa" call crypto.sign_file "$args" --no-graphics
}

cmd_verify() {
    [[ $# -eq 3 ]] || { usage >&2; exit 2; }
    local dist signer fa args
    dist="$(abs_dir "$1")"
    signer="$(abs_dir "$2")"
    fa="$signer/FactorIA/factoria"
    [[ -x "$fa" ]] || die "$fa does not exist: run 'release-sign.sh prepare' first"
    printf '%s' "$3" | grep -Eq '^[0-9a-f]{64}$' || die "the public key '$3' is not 64 lowercase hex characters"
    args="$(jq -cn --arg file "$dist/SHA256SUMS" --arg publicKey "$3" '{file: $file, publicKey: $publicKey}')"
    "$fa" call crypto.verify_file "$args" --no-graphics
    (cd "$dist" && sha256sum -c SHA256SUMS)
}

cmd_throwaway() {
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    local signer fa out
    signer="$(abs_dir "$1")"
    fa="$signer/FactorIA/factoria"
    [[ -x "$fa" ]] || die "$fa does not exist: run 'release-sign.sh prepare' first"
    [[ ! -e "$2" ]] || die "the key file $2 exists: a throwaway key is made fresh"
    mkdir -p "$(dirname "$2")"
    out="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
    "$fa" call crypto.keygen "$(jq -cn --arg out "$out" '{out: $out}')" --no-graphics | jq -r .publicKey
}

command -v jq > /dev/null || die "jq is not installed"
case "${1:-}" in
    prepare) shift; cmd_prepare "$@" ;;
    sums) shift; cmd_sums "$@" ;;
    sign) shift; cmd_sign "$@" ;;
    verify) shift; cmd_verify "$@" ;;
    throwaway) shift; cmd_throwaway "$@" ;;
    -h | --help) usage ;;
    *) usage >&2; exit 2 ;;
esac
