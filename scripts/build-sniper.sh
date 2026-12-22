#!/usr/bin/env bash
#
# Builds the Linux release the way the release packages are built: inside the Steam Runtime "sniper" SDK container
# (glibc 2.31, GCC 14, CMake 3.25), with libstdc++ and libgcc linked statically, so the programs run on the Steam Linux
# Runtime "sniper" (what Steam runs Linux games in, also on the Steam Deck), Ubuntu 20.04 and newer, Debian 11 and newer.
# It needs Docker or Podman, found in that order (the image is about 1.2 GB); on Linux only. CI runs the same script
# (the job `Linux (Steam Runtime sniper)` of .github/workflows/ci.yml, and the `linux-x64` package of release.yml).
#
#   ./scripts/build-sniper.sh [build|check|smoke|all] [-- <cmake configure arguments>]
#
#   build   Configures and builds the preset `linux-sniper` (Release, no tests) in the SDK container into
#           build/linux-sniper: factoria (CLI + editor), factoria_player and factoria_player_vulkan. Arguments after `--` go to `cmake --preset`,
#           e.g. `-- -DFA_UPDATE_REPO=OxtailGames/FactorIA` (the release does that).
#   check   In the SDK container: fails when factoria or a player imports a glibc, GLIBCXX, CXXABI or GCC symbol
#           version newer than the sniper runtime provides (objdump -T; the limits are read from the container's own
#           libc.so.6, libstdc++.so.6 and libgcc_s.so.1, which are the runtime's).
#   smoke   In the sniper RUNTIME container (the `platform` image, the one games run in): ldd finds every library,
#           `factoria_player --version` (and factoria_player_vulkan's), `factoria version`, `factoria new --template 2d-empty` and one headless frame
#           (`factoria run --headless --frames 1`, on Mesa's software renderer). Nothing else is installed there.
#   all     build, check and smoke (the default).
#
# The images come from Valve's registry. A pull that fails or hangs (CI saw "TLS handshake timeout" and a pull that
# stayed silent for more than 12 minutes) is cut off after FA_SNIPER_PULL_TIMEOUT seconds and tried FA_SNIPER_PULL_TRIES
# times; when the registry still fails, the same image is built here from the files Valve publishes next to it
# (https://repo.steampowered.com/steamrt-images-sniper/snapshots/<tag>/: the sysroot tarball and its Dockerfile, which is
# what the registry image is made of), checked against the SHA-256 pinned below and against the snapshot's SHA256SUMS,
# and tagged with the registry name, so nothing else in this script changes.
#
# Environment:
#   FA_SNIPER_TAG        image tag of both images (default: the pinned one below; `latest` follows Valve's releases)
#   FA_CCACHE_DIR        ccache directory on this machine, mounted into the build (default: ~/.cache/ccache)
#   FA_SNIPER_PULL_TIMEOUT   seconds a `pull` may take before it is cut off (default 600)
#   FA_SNIPER_PULL_TRIES     pulls to try before building from the mirror (default 3)
#   FA_SNIPER_FROM_MIRROR=1  skip the registry and build the images from the mirror (to test that path)
#   FA_SNIPER_MIRROR         the mirror's folder of snapshots (default: Valve's repo.steampowered.com one)
#
# Inside a sniper container already (a CI job with `container:`, a distrobox made from the SDK image) the steps run in
# place, without Docker.
set -euo pipefail

SNIPER_REGISTRY=registry.gitlab.steamos.cloud/steamrt/sniper
# Both images, same tag. Pinned so a build is reproducible; Valve publishes a new tag about every month
# (https://gitlab.steamos.cloud/steamrt/sniper/sdk): to upgrade, change the tag and see that `all` still passes.
SNIPER_PINNED_TAG=3.0.20261007.263965
SNIPER_TAG="${FA_SNIPER_TAG:-$SNIPER_PINNED_TAG}"
# The mirror of the same snapshot and the SHA-256 of its files for SNIPER_PINNED_TAG (move them with the tag: they are the
# lines of the snapshot's SHA256SUMS for `com.valvesoftware.SteamRuntime.{Sdk,Platform}-amd64,i386-sniper-sysroot.{tar.gz,Dockerfile}`).
# Another tag has no pin here: its files are checked against the SHA256SUMS the mirror serves for it.
SNIPER_MIRROR="${FA_SNIPER_MIRROR:-https://repo.steampowered.com/steamrt-images-sniper/snapshots}"
SNIPER_SHA256_SDK_TARBALL=5094af0838534bcd1153e9081cf4e16334285d1241c9b004fd4e12d8f9fa17b8
SNIPER_SHA256_SDK_DOCKERFILE=ac12a4f66ab33cb728757a09ab1691aa30e5f03c9958441a21c018dea29a4eb4
SNIPER_SHA256_PLATFORM_TARBALL=9f5254fadc0d1762ef38226afe6b5d74bb3e7f617f09cbc2f649096393b48e83
SNIPER_SHA256_PLATFORM_DOCKERFILE=f32bcd209b10bea1de58ef2a07d71f286cfd249e62b2cf9b40c194534dcf4a07
SDK_IMAGE="$SNIPER_REGISTRY/sdk:$SNIPER_TAG"
PLATFORM_IMAGE="$SNIPER_REGISTRY/platform:$SNIPER_TAG"
PRESET=linux-sniper
OUT="build/$PRESET"
# factoria_player_vulkan: the Vulkan variant of the player (FA_PLAYER_VULKAN, on by default on Linux), which runs
# factoria_player where Vulkan cannot start. factoria_player_dev: the development player (docs/LIVE_EDITS.md).
PROGRAMS=("$OUT/tools/cli/factoria" "$OUT/player/factoria_player" "$OUT/player/factoria_player_vulkan"
    "$OUT/player/factoria_player_dev")
# The SDK image has GCC 10 by default, which has no std::format; GCC 14 is installed next to it.
CC_NAME=gcc-14
CXX_NAME=g++-14

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

die() { echo "error: $*" >&2; exit 1; }

# A GitHub Actions annotation in CI, a plain message elsewhere.
fail_msg() {
    if [[ -n "${GITHUB_ACTIONS:-}" ]]; then echo "::error::$*"; else echo "error: $*" >&2; fi
}

usage() { sed -n '2,/^set -euo/{/^set -euo/d;s/^# \{0,1\}//;p}' "${BASH_SOURCE[0]}"; }

in_steamrt() { [[ "$(. /etc/os-release 2>/dev/null && echo "${ID:-}")" == steamrt ]]; }

# ---- steps that run inside a sniper container --------------------------------------------------------------------------

inside_build() {
    for tool in "$CC_NAME" "$CXX_NAME" cmake ninja; do
        command -v "$tool" > /dev/null ||
            die "$tool is not in this container ($SNIPER_TAG). Is it the sniper SDK image ($SNIPER_REGISTRY/sdk)? The platform image has no compilers."
    done
    export CC="$CC_NAME" CXX="$CXX_NAME"
    cd "$ROOT"
    echo "==> $(. /etc/os-release && echo "$PRETTY_NAME $BUILD_ID"), $("$CXX_NAME" --version | head -n 1), $(cmake --version | head -n 1), glibc $(ldd --version | head -n 1 | sed 's/.* //')"
    cmake --preset "$PRESET" "$@"
    # -k 0: keep building after a failure, so one run reports every broken file (and ccache stores the ones that compiled).
    cmake --build --preset "$PRESET" --parallel -- -k 0
    if command -v ccache > /dev/null; then ccache --show-stats | head -n 12 || true; fi
    ls -l "${PROGRAMS[@]}"
}

# The newest version tagged PREFIX_x.y.z in the text on stdin ("GLIBC_2.31" -> 2.31).
newest_version() { { grep -oE "${1}_[0-9]+(\.[0-9]+)*" || true; } | sed "s/^${1}_//" | sort -uV | tail -n 1; }

# True when version $1 is not newer than $2.
version_le() { [[ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" == "$2" ]]; }

system_lib() {
    local d
    for d in /lib/x86_64-linux-gnu /usr/lib/x86_64-linux-gnu; do
        if [[ -e "$d/$1" ]]; then echo "$d/$1"; return; fi
    done
    die "$1 is not in this container: check needs the sniper SDK image, whose libraries are the runtime's."
}

inside_check() {
    cd "$ROOT"
    command -v objdump > /dev/null || die "objdump is not in this container: run check in the sniper SDK image."
    local failed=0 file spec prefix lib limit used imports bad line
    for file in "${PROGRAMS[@]}"; do
        if [[ ! -f "$file" ]]; then
            fail_msg "$file does not exist: run ./scripts/build-sniper.sh build first"
            failed=1
            continue
        fi
        echo "==> $file"
        objdump -p "$file" | sed -n 's/^ *NEEDED */    needs /p'
        imports="$(objdump -T "$file" | grep -F '*UND*' || true)"
        # PREFIX:the library of the runtime that defines those versions.
        for spec in GLIBC:libc.so.6 GLIBCXX:libstdc++.so.6 CXXABI:libstdc++.so.6 GCC:libgcc_s.so.1; do
            IFS=: read -r prefix lib <<< "$spec"
            used="$(newest_version "$prefix" <<< "$imports")"
            [[ -n "$used" ]] || continue
            limit="$(objdump -T "$(system_lib "$lib")" | newest_version "$prefix")"
            [[ -n "$limit" ]] || die "cannot read the $prefix versions of $lib in this container"
            echo "    newest ${prefix} version it imports: ${prefix}_$used (the sniper runtime's $lib defines up to ${prefix}_$limit)"
            if version_le "$used" "$limit"; then continue; fi
            failed=1
            # The imports that are too new: "version symbol" per line.
            bad="$(awk -v p="${prefix}_" '{ for (i = 1; i <= NF; i++) { v = $i; gsub(/[()]/, "", v); if (index(v, p) == 1) print substr(v, length(p) + 1), $NF } }' <<< "$imports" |
                while read -r v sym; do version_le "$v" "$limit" || echo "${prefix}_$v $sym"; done | sort -urV | head -n 6 | tr '\n' ',' | sed 's/,$//; s/,/, /g')" || true
            case "$prefix" in
                GLIBC) line="it was not built against the sniper glibc. Build it with ./scripts/build-sniper.sh (the sniper SDK container), not on a newer system" ;;
                *) line="libstdc++/libgcc must be linked statically (-DFA_LINUX_STATIC_LIBSTDCXX=ON, the linux-sniper preset)" ;;
            esac
            fail_msg "$file needs ${prefix}_$used ($bad) but the sniper runtime only provides ${prefix}_$limit in $lib: it would not start there. Fix: $line"
        done
    done
    [[ "$failed" == 0 ]] || exit 1
    echo "==> check passed: nothing newer than the sniper runtime provides"
}

inside_smoke() {
    cd "$ROOT"
    local fa="$ROOT/${PROGRAMS[0]}" player="$ROOT/${PROGRAMS[1]}" vulkan="$ROOT/${PROGRAMS[2]}" dev="$ROOT/${PROGRAMS[3]}"
    local f missing tmp out version player_version vulkan_version dev_version
    echo "==> $(. /etc/os-release && echo "$PRETTY_NAME $BUILD_ID"), glibc $(ldd --version | head -n 1 | sed 's/.* //')"
    for f in "$fa" "$player" "$vulkan" "$dev"; do
        [[ -x "$f" ]] || die "$f does not exist: run ./scripts/build-sniper.sh build first"
        missing="$(ldd "$f" | grep 'not found' || true)"
        if [[ -n "$missing" ]]; then
            fail_msg "$f needs libraries the sniper runtime does not have: $(echo "$missing" | sed 's/^[[:space:]]*//' | tr '\n' ';')"
            exit 1
        fi
    done
    ldd "$fa" | sed 's/^/    /'

    tmp="$(mktemp -d)"
    export HOME="$tmp/home"
    mkdir -p "$HOME"
    # Mesa picks its software renderer (llvmpipe) when there is no GPU; this keeps a machine that has one from using it.
    export LIBGL_ALWAYS_SOFTWARE=1

    version="$("$fa" version)"
    player_version="$("$player" --version)"
    echo "$version"
    echo "$player_version"
    [[ "${player_version#factoria_player }" == "${version#factoria }" ]] ||
        { fail_msg "'$player_version' and '$version' are different versions"; exit 1; }
    # --version prints before any GPU is touched: the variant answers it itself, without handing over to the GL player.
    vulkan_version="$("$vulkan" --version)"
    echo "$vulkan_version"
    [[ "$vulkan_version" == "$player_version" ]] ||
        { fail_msg "factoria_player_vulkan says '$vulkan_version', factoria_player '$player_version'"; exit 1; }
    dev_version="$("$dev" --version)"
    echo "$dev_version"
    [[ "$dev_version" == "$player_version" ]] ||
        { fail_msg "factoria_player_dev says '$dev_version', factoria_player '$player_version'"; exit 1; }

    "$fa" new "$tmp/game" --template 2d-empty
    # The run succeeds without a GPU too when no frame is drawn, so the screenshot proves a GPU context worked.
    out="$("$fa" run "$tmp/game" --headless --frames 1 --render-all --screenshot-at 0 --screenshot-pattern "$tmp/frame_{frame}.png" 2>&1)" ||
        { echo "$out"; fail_msg "'factoria run --headless --frames 1' failed in the sniper runtime (output above)"; exit 1; }
    echo "$out"
    [[ -s "$tmp/frame_0.png" ]] || { fail_msg "the headless frame wrote no screenshot ($tmp/frame_0.png) in the sniper runtime"; exit 1; }
    rm -rf "$tmp"
    echo "==> smoke passed"
}

# ---- starting a step in the container ----------------------------------------------------------------------------------

container_engine() {
    if command -v docker > /dev/null; then echo docker
    elif command -v podman > /dev/null; then echo podman
    else die "neither docker nor podman is installed. Install one (https://docs.docker.com/engine/install/ or 'apt install podman'), or run this inside a Steam Runtime sniper SDK container."
    fi
}

# ---- getting the images ------------------------------------------------------------------------------------------------

have_image() { "$1" image inspect "$2" > /dev/null 2>&1; }

# pull_image <engine> <image>: the pull, cut off after FA_SNIPER_PULL_TIMEOUT seconds, tried FA_SNIPER_PULL_TRIES times.
pull_image() {
    local engine="$1" image="$2" attempt tries="${FA_SNIPER_PULL_TRIES:-3}" limit="${FA_SNIPER_PULL_TIMEOUT:-600}"
    local cap=()
    if command -v timeout > /dev/null; then cap=(timeout -k 30 "$limit"); fi
    for ((attempt = 1; attempt <= tries; attempt++)); do
        echo "==> $engine pull $image (try $attempt of $tries, at most ${limit}s)"
        if ${cap[@]+"${cap[@]}"} "$engine" pull "$image"; then return 0; fi
        echo "warning: '$engine pull $image' failed or timed out (try $attempt of $tries)" >&2
        if [[ "$attempt" -lt "$tries" ]]; then sleep $((attempt * 15)); fi
    done
    return 1
}

# download_file <url> <file>
download_file() {
    curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors --connect-timeout 30 --max-time "${FA_SNIPER_DOWNLOAD_TIMEOUT:-1800}" -o "$2" "$1"
}

# build_image_from_mirror <engine> <sdk|platform> <image>: builds <image> from the sysroot tarball and the Dockerfile of the
# snapshot SNIPER_TAG on the mirror, after checking both against the pinned SHA-256 and the snapshot's SHA256SUMS.
build_image_from_mirror() {
    (
        local engine="$1" variant="$2" image="$3" title pin_tar pin_df name base tmp listed_tar listed_df want_tar want_df got
        case "$variant" in
            sdk) title=Sdk; pin_tar="$SNIPER_SHA256_SDK_TARBALL"; pin_df="$SNIPER_SHA256_SDK_DOCKERFILE" ;;
            platform) title=Platform; pin_tar="$SNIPER_SHA256_PLATFORM_TARBALL"; pin_df="$SNIPER_SHA256_PLATFORM_DOCKERFILE" ;;
            *) die "build_image_from_mirror: unknown image '$variant'" ;;
        esac
        # The Dockerfile ADDs the tarball by this name, commas included; the URL spells the commas %2C.
        name="com.valvesoftware.SteamRuntime.$title-amd64,i386-sniper-sysroot"
        base="$SNIPER_MIRROR/$SNIPER_TAG"
        tmp="$(mktemp -d)"
        trap 'rm -rf "$tmp"' EXIT
        echo "==> building $image from $base/ (the registry did not answer)"
        download_file "$base/SHA256SUMS" "$tmp/SHA256SUMS"
        listed_tar="$(awk -v n="$name.tar.gz" '{ f = $2; sub(/^\*/, "", f); if (f == n) print $1 }' "$tmp/SHA256SUMS")"
        listed_df="$(awk -v n="$name.Dockerfile" '{ f = $2; sub(/^\*/, "", f); if (f == n) print $1 }' "$tmp/SHA256SUMS")"
        [[ -n "$listed_tar" && -n "$listed_df" ]] || die "$base/SHA256SUMS does not list $name.tar.gz and $name.Dockerfile"
        if [[ "$SNIPER_TAG" == "$SNIPER_PINNED_TAG" ]]; then
            [[ "$listed_tar" == "$pin_tar" && "$listed_df" == "$pin_df" ]] ||
                die "the SHA256SUMS of $base lists $listed_tar and $listed_df for $name, but this script pins $pin_tar and $pin_df: the mirror's files changed, or the pins are wrong"
            want_tar="$pin_tar"; want_df="$pin_df"
        else
            echo "note: tag $SNIPER_TAG is not the pinned $SNIPER_PINNED_TAG: its files are checked against the mirror's own SHA256SUMS only"
            want_tar="$listed_tar"; want_df="$listed_df"
        fi
        download_file "$base/${name//,/%2C}.Dockerfile" "$tmp/$name.Dockerfile"
        got="$(sha256sum "$tmp/$name.Dockerfile" | cut -d' ' -f1)"
        [[ "$got" == "$want_df" ]] || die "$name.Dockerfile from $base is not the pinned file: SHA-256 $got, expected $want_df"
        download_file "$base/${name//,/%2C}.tar.gz" "$tmp/$name.tar.gz"
        got="$(sha256sum "$tmp/$name.tar.gz" | cut -d' ' -f1)"
        [[ "$got" == "$want_tar" ]] || die "$name.tar.gz from $base is not the pinned file: SHA-256 $got, expected $want_tar"
        echo "==> $name: SHA-256 of the tarball and the Dockerfile match"
        "$engine" build -t "$image" -f "$tmp/$name.Dockerfile" "$tmp"
    )
}

# ensure_image <sdk|platform>: the image is on this machine afterwards: already there, pulled from the registry, or built
# from the mirror.
ensure_image() {
    local variant="$1" image engine
    case "$variant" in sdk) image="$SDK_IMAGE" ;; platform) image="$PLATFORM_IMAGE" ;; esac
    engine="$(container_engine)"
    if [[ "${FA_SNIPER_FROM_MIRROR:-0}" == 1 ]]; then
        build_image_from_mirror "$engine" "$variant" "$image"
        return
    fi
    if have_image "$engine" "$image"; then
        echo "==> $image is already on this machine"
        return
    fi
    if pull_image "$engine" "$image"; then return; fi
    echo "warning: the registry did not give $image; building it from Valve's published sysroot instead" >&2
    build_image_from_mirror "$engine" "$variant" "$image"
}

# run_step <image> <rw|ro> <step> [arguments]: this script's step <step> inside <image>, with this checkout at /src.
run_step() {
    local image="$1" mode="$2"; shift 2
    local engine; engine="$(container_engine)"
    local args=(run --rm -v "$ROOT:/src:$mode" -w /src -e HOME=/tmp/fa-home -e GITHUB_ACTIONS)
    if [[ "$engine" == podman ]]; then
        # Rootless: the same user inside, and no SELinux relabelling of the checkout.
        args+=(--userns=keep-id --security-opt label=disable)
    else
        args+=(--user "$(id -u):$(id -g)")
    fi
    if [[ "$mode" == rw ]]; then
        local cache="${FA_CCACHE_DIR:-$HOME/.cache/ccache}"
        mkdir -p "$cache" "$ROOT/build"
        # ccache 4.2 in the image has no base_dir argument (CMakeLists.txt passes one from 4.8): the environment does the
        # same, and /src is the same path in every run, so the cache is shared between runs and checkouts.
        args+=(-v "$cache:/ccache" -e CCACHE_DIR=/ccache -e CCACHE_BASEDIR=/src -e CCACHE_NOHASHDIR=1)
    fi
    echo "==> $engine run $image: $*"
    "$engine" "${args[@]}" "$image" bash /src/scripts/build-sniper.sh "$@"
}

# ---- main --------------------------------------------------------------------------------------------------------------

step=all
case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    build|check|smoke|all) step="$1"; shift ;;
    ''|--) ;;
    *) usage >&2; die "unknown step '$1': use build, check, smoke or all" ;;
esac
if [[ "${1:-}" == -- ]]; then shift; fi
[[ "$(uname -s)" == Linux ]] || die "this script is for Linux (Docker or Podman, or WSL on Windows)."

# In a sniper container already (started by run_step, or a CI job with `container:`): run the steps in place. The platform
# image has no compilers, the SDK image has everything.
if in_steamrt; then
    case "$step" in
        build) inside_build "$@" ;;
        check) inside_check ;;
        smoke) inside_smoke ;;
        all) inside_build "$@"; inside_check; inside_smoke ;;
    esac
    exit 0
fi

case "$step" in
    build) ensure_image sdk; run_step "$SDK_IMAGE" rw build "$@" ;;
    check) ensure_image sdk; run_step "$SDK_IMAGE" ro check ;;
    smoke) ensure_image platform; run_step "$PLATFORM_IMAGE" ro smoke ;;
    all)
        # Both images first: a registry that is down is found now, not after the build.
        ensure_image sdk
        ensure_image platform
        run_step "$SDK_IMAGE" rw build "$@"
        run_step "$SDK_IMAGE" ro check
        run_step "$PLATFORM_IMAGE" ro smoke
        ;;
esac
