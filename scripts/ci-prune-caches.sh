#!/usr/bin/env bash
# Deletes the older caches of ONE ccache on the ref this CI run builds, right after the run saved its own, then keeps the
# repository's caches under a budget by deleting other branches' and pull requests' caches before main's.
#
#   scripts/ci-prune-caches.sh <key prefix>        e.g. ccache-Linux-gcc-   (the key is <prefix><run id>)
#   scripts/ci-prune-caches.sh --budget-only       only the second step
#
# Needs the `gh` CLI, GH_TOKEN and GH_REPO in the environment and `actions: write` on the token. ci.yml runs it after each
# "Save ccache" step (also in a failed round: those rounds save too, and a newer round of the same pull request would
# otherwise leave every one of them in the repository's 10 GB until GitHub's least-recently-used eviction picks main's
# caches first). A cancelled job saves but does not run this: the newer round that cancelled it may be downloading the
# cache it would delete, and that round deletes them all after its own save.
#
# Step 1, this ref's older copies of the one ccache. Safe by construction:
#   - only caches of GITHUB_REF (this pull request or branch) are listed, never another ref's;
#   - only keys that are exactly <prefix><digits>: ccache-Linux-linux- does not touch ccache-Linux-linux-asan-<id>;
#   - nothing is deleted unless the cache this run saved (<prefix>$GITHUB_RUN_ID) is in the list, so a save that failed
#     keeps the older cache, and the run's own cache is never deleted.
#
# Step 2, the budget. GitHub evicts the least recently used caches once the repository holds more than 10 GB, and those are
# main's: a pull request restores main's caches at the start of its round and saves its own, newer ones, at the end of
# the build. main's set is about 6 GB and a pull request's about 4.5, so one big pull request was enough for main's next
# run to start cold (an ASan shard then built for 134 min and hit its time limit). So while the caches add up to more
# than FA_CI_CACHE_BUDGET_BYTES (default 8.5e9, below GitHub's limit by about what the jobs of one round save at once),
# this deletes caches of every ref except FA_CI_CACHE_KEEP_REF (default refs/heads/main), least recently used first,
# never the cache this job just saved. A pull request whose cache goes starts that job from main's in its next round:
# it compiles what the pull request changed, not everything.
#
# Any failure prints a warning and exits 0: pruning is housekeeping and must not turn a job red.
set -uo pipefail

warn() { echo "::warning::ci-prune-caches: $*"; }

: "${GITHUB_REF:?GITHUB_REF is not set: this script runs inside GitHub Actions}"
: "${GITHUB_RUN_ID:?GITHUB_RUN_ID is not set}"

prefix="${1:?usage: ci-prune-caches.sh <key prefix, e.g. ccache-Linux-gcc-> | --budget-only}"
current=""
[[ "$prefix" == "--budget-only" ]] || current="${prefix}${GITHUB_RUN_ID}"

prune_this_ref() {
    local base="${prefix%-}" keys deleted=0 id key
    if ! keys=$(gh cache list --ref "$GITHUB_REF" --key "$prefix" --limit 100 --json id,key --jq '.[] | "\(.id) \(.key)"' 2>&1); then
        warn "could not list the caches of $GITHUB_REF (a pull request from a fork has a read-only token): $keys"
        return 1
    fi
    keys="${keys//$'\r'/}"  # gh.exe on Windows may end lines with CRLF
    if ! grep -qxE "[0-9]+ ${current}" <<< "$keys"; then
        echo "The cache $current is not in the list (the save failed, was skipped, or is not visible yet): nothing deleted."
        return 0
    fi
    while read -r id key; do
        [[ -n "$id" && "$key" != "$current" ]] || continue
        if [[ "$key" =~ ^${base}-[0-9]+$ ]]; then
            if gh cache delete "$id" > /dev/null 2>&1; then
                echo "Deleted the older cache $key ($id)."
                deleted=$((deleted + 1))
            else
                warn "could not delete the cache $key ($id)"
            fi
        fi
    done <<< "$keys"
    echo "Kept $current; deleted $deleted older cache(s) of $GITHUB_REF."
}

keep_under_budget() {
    local budget="${FA_CI_CACHE_BUDGET_BYTES:-8500000000}" keep_ref="${FA_CI_CACHE_KEEP_REF:-refs/heads/main}"
    local list total=0 freed=0 deleted=0 id size ref key
    if ! [[ "$budget" =~ ^[0-9]+$ ]]; then
        warn "FA_CI_CACHE_BUDGET_BYTES must be a number of bytes, got '$budget': the budget step is skipped"
        return 0
    fi
    # Oldest use first: the order GitHub's own eviction would follow, without main's caches.
    if ! list=$(gh cache list --limit 1000 --sort last_accessed_at --order asc --json id,sizeInBytes,ref,key \
            --jq '.[] | "\(.id) \(.sizeInBytes) \(.ref) \(.key)"' 2>&1); then
        warn "could not list the repository's caches: $list"
        return 0
    fi
    list="${list//$'\r'/}"
    while read -r id size ref key; do
        [[ "$size" =~ ^[0-9]+$ ]] && total=$((total + size))
    done <<< "$list"
    echo "The repository's caches hold $total bytes (budget $budget)."
    (( total > budget )) || return 0
    while read -r id size ref key; do
        (( total - freed > budget )) || break
        [[ -n "$id" && "$size" =~ ^[0-9]+$ && "$ref" != "$keep_ref" ]] || continue
        # Never a cache of this round: every job of the run saves its own right after its build, and deleting another job's
        # (least recently used, since it was saved earlier) left that job a cold build when its failed run was rerun (M103:
        # the Linux job's cache, saved a minute before Coverage's, was gone when it was rerun after its timeout).
        [[ "$ref" == "$GITHUB_REF" && "$key" == *-"$GITHUB_RUN_ID" ]] && continue
        if gh cache delete "$id" > /dev/null 2>&1; then
            echo "Over the budget: deleted $key of $ref ($size bytes, used least recently)."
            freed=$((freed + size))
            deleted=$((deleted + 1))
        else
            # Another job of this round may have deleted it a moment ago.
            echo "Could not delete $key of $ref ($id): already gone?"
        fi
    done <<< "$list"
    echo "Deleted $deleted cache(s), $freed bytes; $((total - freed)) left."
    (( total - freed <= budget )) || warn "still over the budget with every other ref's cache deleted (main's and this round's are kept): $((total - freed)) bytes"
}

if [[ -n "$current" ]]; then
    prune_this_ref || exit 0  # the token cannot list caches: the budget step could not delete either
fi
keep_under_budget
exit 0
