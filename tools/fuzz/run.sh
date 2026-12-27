#!/usr/bin/env bash
#
# Runs the libFuzzer targets of a build made with -DFA_FUZZ=ON (Clang), each for a number of seconds, over a copy of its
# corpus. The CI job `linux-fuzz` and a developer use the same script.
#
#   tools/fuzz/run.sh <build-dir> [seconds-per-target] [target...]
#
#   tools/fuzz/run.sh build/fuzz 60            # every target, one minute each
#   tools/fuzz/run.sh build/fuzz 600 pak json  # two targets, ten minutes each
#   FA_FUZZ_JOBS=4 tools/fuzz/run.sh build/fuzz 60  # four targets at once (default 1); each one's output is printed whole
#
# New inputs go to <build-dir>/fuzz-work/<target>/ (the repository's corpus is never written: copy a find you want to keep
# there yourself, tools/fuzz/README.md). A crash, a timeout or a sanitizer report leaves its input in
# <build-dir>/fuzz-crashes/ as crash-*, timeout-*, oom-* or leak-*; the script runs the other targets anyway and exits 1 at
# the end. Exit 2 (a missing program, an unknown target, a program that failed without leaving an input) means the run itself
# is broken, not that it found something; it wins over 1. Reproduce one with: <build-dir>/tools/fuzz/fa_fuzz_<target> <file>
set -uo pipefail

[[ $# -ge 1 ]] || { echo "usage: tools/fuzz/run.sh <build-dir> [seconds-per-target] [target...]" >&2; exit 2; }
build="$1"
seconds="${2:-60}"
shift 2 2>/dev/null || shift $#
root="$(cd "$(dirname "$0")/../.." && pwd)"
build="$(cd "$build" && pwd)" || { echo "run.sh: no build directory '$1'" >&2; exit 2; }
work="$build/fuzz-work"
crashes="$build/fuzz-crashes"
mkdir -p "$work" "$crashes"

targets=("$@")
if [[ ${#targets[@]} -eq 0 ]]; then
    for exe in "$build"/tools/fuzz/fa_fuzz_*; do
        [[ -f "$exe" && -x "$exe" ]] && targets+=("$(basename "$exe" | sed 's/^fa_fuzz_//')")
    done
fi
if [[ ${#targets[@]} -eq 0 ]]; then
    echo "run.sh: no fa_fuzz_* program in $build/tools/fuzz (configure with -DFA_FUZZ=ON and build the target fa_fuzz_all)" >&2
    exit 2
fi

# The targets read schemas/ relative to the repository root.
cd "$root"
export ASAN_OPTIONS="${ASAN_OPTIONS:-abort_on_error=0:detect_stack_use_after_return=1:strict_string_checks=1}"
export UBSAN_OPTIONS="${UBSAN_OPTIONS:-print_stacktrace=1:halt_on_error=1}"

failed=()  # targets that left an input in $crashes: findings
broken=()  # targets that did not run or failed without leaving an input: the run itself is broken

# Runs one target; its output goes to <work>/<target>.log when several run at once, so that they do not interleave.
fuzz_one() {
    "$build/tools/fuzz/fa_fuzz_$1" "$work/$1" "$root/tools/fuzz/corpus/$1" -max_total_time="$seconds" -timeout=20 \
        -rss_limit_mb=4096 -max_len=65536 -artifact_prefix="$crashes/$1-" -print_final_stats=1
}

# Files a finished target under findings or broken runs: a crash, timeout, out-of-memory or leak leaves its input behind; a
# program that fails without one (it did not start, a bad option, a missing library) is a broken run, not a finding.
judge() {
    local t="$1" status="$2"
    [[ $status -eq 0 ]] && return
    if [[ -n "$(find "$crashes" -maxdepth 1 -name "$t-*" -newer "$work/.started-$t" 2>/dev/null)" ]]; then
        echo "run.sh: $t failed (exit $status); the input is in $crashes" >&2
        failed+=("$t")
    else
        echo "run.sh: $t exited with $status and left no input in $crashes: the run itself is broken" >&2
        broken+=("$t")
    fi
}

jobs="${FA_FUZZ_JOBS:-1}"
[[ "$jobs" =~ ^[1-9][0-9]*$ ]] || { echo "run.sh: FA_FUZZ_JOBS must be a number from 1, not '$jobs'" >&2; exit 2; }
pids=()     # the targets under way, oldest first, with their names in `running`
running=()

# Waits for the oldest target under way (they all take the same time), prints its output and files its result.
finish_oldest() {
    local t="${running[0]}" status=0
    wait "${pids[0]}" || status=$?
    echo "::group::fuzz $t (${seconds} s)"
    cat "$work/$t.log"
    echo "::endgroup::"
    judge "$t" "$status"
    pids=("${pids[@]:1}")
    running=("${running[@]:1}")
}

for t in "${targets[@]}"; do
    if [[ ! -x "$build/tools/fuzz/fa_fuzz_$t" || ! -d "$root/tools/fuzz/corpus/$t" ]]; then
        echo "run.sh: unknown target '$t' (no $build/tools/fuzz/fa_fuzz_$t or no $root/tools/fuzz/corpus/$t)" >&2
        broken+=("$t")
        continue
    fi
    mkdir -p "$work/$t"
    touch "$work/.started-$t"
    if [[ $jobs -eq 1 ]]; then
        echo "::group::fuzz $t (${seconds} s)"
        status=0
        fuzz_one "$t" || status=$?
        echo "::endgroup::"
        judge "$t" "$status"
        continue
    fi
    [[ ${#pids[@]} -ge $jobs ]] && finish_oldest
    fuzz_one "$t" >"$work/$t.log" 2>&1 &
    pids+=($!)
    running+=("$t")
done
while [[ ${#pids[@]} -gt 0 ]]; do finish_oldest; done

if [[ ${#broken[@]} -gt 0 ]]; then
    echo "run.sh: not run, or failed without an input: ${broken[*]}${failed[*]:+ (findings in: ${failed[*]})}" >&2
    exit 2
fi
if [[ ${#failed[@]} -gt 0 ]]; then
    echo "run.sh: findings in: ${failed[*]}" >&2
    exit 1
fi
echo "run.sh: ${#targets[@]} target(s) ran ${seconds} s each without a finding"
