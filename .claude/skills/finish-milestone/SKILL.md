---
name: finish-milestone
description: How work on FactorIA reaches GitHub and the user's Mac - integration branch, version bump, changelog, checks before the push, pull request, auto-merge, CI rounds, local install, tag and cleanup. Load it before bumping the version, pushing, opening or merging a pull request, answering a red CI run, installing a version, tagging, or deleting branches and worktrees.
---

# Finishing a milestone

GitHub is touched once per milestone (or per block of milestones the user groups): one `m<N>/integrated` branch, one
PR, one version, one tag. Workers stay in local worktrees and branches; no per-package PRs, no pushes of work in
progress.

- Cut the branch from the latest `origin/main` (`git fetch` first) and merge `origin/main` into it again before the
  PR. If it needs work whose PR has not merged yet, cut it from that PR's branch.
- Version: the minor for a milestone (0.4.0 -> 0.5.0), the patch for a batch of fixes only. Bump `VERSION` in
  CMakeLists.txt, rename `## Unreleased` in CHANGELOG.md to it with a one-paragraph summary (CHANGELOG.md keeps `## Unreleased` and the newest minor version with its patches;
  the older minor versions live in `changelog/0.<n>.md`, so move the previous minor's sections there and link it; a test
  fails otherwise), set README.md's "Version x.y" line to the new minor and README.es.md's "al día en la versión x.y"
  note with it (a test compares both with CMakeLists.txt), replace every
  `"unreleased"` in tools/common/api_since.json with it and regenerate the docs and typings (docs/design/ARCHITECTURE_CORE.md,
  "Versions"). The user sees it in the window title and at the right end of the editor's menu bar.
  Also run `python3 -I scripts/check-vendored.py` (vendored trees against `external/VERSIONS.md`, published
  vulnerabilities from OSV; docs/design/BUILDING_RELEASE.md, "Vendored libraries") and read what it reports.
- Before the push: `scripts/ci-preflight.sh --lint-only` (the risk scan and what CI's `lint` job runs: format,
  clang-tidy on the changed sources, the CI cache keys and test split; minutes, no build), the Debug build of every
  target, the full Debug `ctest` and the example games' tests (`scripts/agent-build.sh build/agent-main --test
  --examples`, which shares the workers' compiler cache and prints only what failed; Windows:
  `scripts\agent-build.ps1 build\agent-main -Test -Examples`), and read the whole diff for what this host does not
  exercise: Windows file rules (a file open elsewhere cannot be replaced or deleted, file times step ~15 ms,
  case-insensitive paths, CRLF), waits, timeouts and speed or memory budgets a loaded 4-vCPU CI VM misses, MSVC and
  GCC warnings and missing includes, the GL and D3D11 paths of render code. No full `scripts/ci-preflight.sh` before
  the push (its test, stress and platform steps took hours and CI still found failures): CI is the cross-platform
  check. The full preflight and the native Windows check on the user's PC (`scripts/ci-remote-windows.sh`) are for
  when the user asks or to confirm a CI fix; the PC is often off: never switch it on or wake it, ask the user.
- Feedback guard: `factoria feedback collect examples/*` must match `private/ROADMAP.md` (count line, every open
  entry named); the case "the roadmap, when the checkout has it, counts and names..." of the `tooling` tests
  (`ctest -L tooling`) fails otherwise and says what to add. Where there is no `private/` (CI, a worktree) the case
  passes with a message and compares nothing, so run it in the main checkout or with
  `FA_PRIVATE_DIR=<main checkout>/private`.
- Open the PR and turn on auto-merge with a merge commit (no need to ask): `gh pr merge <n> --auto --merge`. If CI
  fails, fix it on the same branch and push again; never merge red. A PR that changes `.github/workflows/release.yml`
  is the exception: its Release run is not part of `CI result`, so merge it by hand once that run is green too.
- CI rounds: one push per round, with every fix the round has shown. A push cancels the round in flight, so before
  pushing wait for the build step of every job (MSVC, GCC and Clang report different errors, and every Ninja build
  lists all of its own) and read every red job, not the first one (`gh run view <id> --log-failed`). Then
  `scripts/ci-preflight.sh --lint-only` and the tests of the modules the fix touches, and push once. A red round must
  wake the session: have the harness watch the PR's checks where it can (the desktop app's PR tools) instead of
  waiting for the user to ask (M94: a round stayed red and unread for three hours and twenty minutes). A test the diff
  does not touch that passed in the round before is run again (`gh run rerun <id> --failed`) and named to the user;
  a second failure is a bug to fix, never a third run.
- Install every new version on the user's Mac too: build the macOS universal package (the macOS job of
  .github/workflows/release.yml: Android, iOS and Web players plus the `macos-release` universal build;
  on the Mac the untracked `build/build-release-local.sh` of the main checkout does it, output
  `build/dist/FactorIA-macos-universal.tar.gz`), keep the old
  install as `~/FactorIA-<old version>`, swap each file of `~/FactorIA` by rename (`mv`, never copy over a binary) so
  a running editor survives, and check that `~/FactorIA/factoria --version` prints the new version. Do not run
  `factoria setup launcher`: the running editor restarts through the Dock app and the new one refreshes the launcher.
- Once the PR merges: tag `v<version>` on its merge commit, only with the user's OK and once the CI run of that
  commit on `main` is green (`gh run list --commit <sha> --workflow CI`): a tag no longer runs CI.
- Delete the local branch, the task's worktrees (agent worktrees included) and its `build/agent-<name>` dirs. Leave
  the main checkout on `main`, up to date with `origin/main`, clean.
