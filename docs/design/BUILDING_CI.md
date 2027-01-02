# Building FactorIA: formatting, before a push and continuous integration

Part of [Building FactorIA](BUILDING.md) (the entry page lists every page).

## Formatting and lint

First-party C and C++ (`.c .cc .cpp .h .hpp` under `engine/`, `tools/`, `player/`, `platforms/`, `examples/`,
`templates/`) follows `.clang-format` (the CLAUDE.md style: 4 spaces, 120 columns, attached braces, no indent inside
namespaces, indented `case`, `T* p`, two spaces before a trailing comment; includes keep the order the author wrote).
`.clang-format-ignore` lists what is never formatted: `external/`, the shader headers `tools/shaders` generates and the
byte-exact test data. Objective-C (`.m`, `.mm`) is not formatted. `.editorconfig` has the whitespace rules for every other
file type (LF, UTF-8, final newline; CRLF only for `.bat` and `.cmd`, as `.gitattributes` says).

```bash
scripts/format.sh                      # format every file in place
scripts/format.sh --check              # change nothing; list the files that need it, exit 1 if any
scripts/format.sh --changed origin/main        # only the files changed against a base (and uncommitted ones)
scripts/format.sh --check --changed origin/main
scripts/tidy-changed.sh origin/main    # clang-tidy over the changed .cpp files
```

The scripts use one pinned `clang-format` and `clang-tidy` (the versions are at the top of `scripts/lint-tools.sh`;
formatting differs between versions, so a different one gives different results). The first run installs them as pip
wheels into a venv in `build/lint-venv`: nothing is installed system wide, and it is the same on macOS, Linux and
Windows (Git Bash). To change a version, edit that file.

`.clang-tidy` enables bug finders only (use after move, dangling views, `sizeof` mistakes, `memset` and string
constructor mistakes, redundant expressions, `std::move` of a const...), no style or modernizing checks, and every hit
is an error. `scripts/tidy-changed.sh <base> [build-dir]` runs them over the first-party `.cpp` files changed against
the base, with the `compile_commands.json` of a CMake configure (`build/tidy`, configured on first use). The headers a
build writes are made first, by themselves: each embedded-files command (`fa_embed_files` in
`cmake/FactoriaHelpers.cmake`) belongs to its own `fa_embed_<name>` target, which the library waits for, so asking for a
header builds no library (about ten steps, the embedded files and the build fingerprint, no compiler run, a few seconds;
a command that belongs to the library it feeds makes Ninja build everything that library links first, about 970 steps).
Files that only a commit of `.git-blame-ignore-revs` changed (a repository-wide reformat) are left out. A false
positive: rewrite the line or end it with `// NOLINT(<check>)` and a reason.

Both scripts exit 0 when clean, 1 when they found something (files to format, a tidy diagnostic) and 2 when the tool
or its setup failed (no Python, pip, git diff against an unknown base, a CMake configure, a clang crash): a 2 is never a
finding. `scripts/tidy-changed.sh --all` checks every first-party `.cpp` (about an hour on a laptop; the CI job only
checks what a change touches). The configure also builds the one generated header the sources need
(`fa_build_fingerprint.h`).

CI has a `lint` job (Ubuntu, cheap, part of `CI result`): `scripts/format.sh --check --changed <base>` and
`scripts/tidy-changed.sh <base>`, where the base is the pull request's base commit (the commit before, on a push);
`scripts/ci-preflight.sh --lint-only` runs the same steps on your machine ("Before a push"). When
every file is formatted, set `FORMAT_SCOPE: all` in that job's `env` in `.github/workflows/ci.yml` and the check covers
the whole repository. A repository-wide reformat is one commit with no other change; add its hash to a `.git-blame-ignore-revs` file
(`git config blame.ignoreRevsFile .git-blame-ignore-revs`) so `git blame` skips it.

## Before a push

`scripts/ci-preflight.sh` is the one command to run before every push, so the PR passes GitHub CI the first time. It
covers what CI exercises and a developer machine does not (Windows file semantics, waits and budgets on loaded 4-vCPU VMs,
compilers other than yours, other platforms):

1. **Risk scan.** The lines the branch adds (`git diff <base>...HEAD`, base `origin/main`) are checked against a table of
   patterns that failed CI before: `std::ofstream` or `rename`/`remove` on files others may hold open, `sleep_for`, wall-clock
   time and timeouts in tests and editor autotests, perf/memory budget files, platform `#if` branches, `.glsl` edits without
   regenerated headers, render-backend code, headers using `std::format`/`<ranges>`/`<thread>`/`<chrono>`/`<cstring>` without
   the include, `long`/`%ld` formats, text parsing that may see CRLF, case-only path clashes and workflow changes. It prints
   file:line, why it matters and what to check. The table is the `RULES` block of the script: add a line to add a pattern.
   The scan reads commits only, and never fails the run unless `--strict`.
2. **Lint.** What the `lint` job of CI runs, against the same base: `scripts/format.sh --check --changed <base>`,
   `scripts/check-ci-cache-keys.py`, `scripts/check-ci-pins.py` (see "Pinned actions and downloads"),
   `scripts/check-player-includes.py` (player/ and templates/ never include `fa/runtime/internal/`),
   `scripts/ctest_shard.py --self-test` and `scripts/tidy-changed.sh <base>` (clang-tidy, the slow one: `FA_TIDY_JOBS`,
   half the CPUs by default). Each has its own line in the summary, and one that fails does not stop the others.
   `--lint-only` runs the risk scan and this step and nothing else: it builds nothing and takes minutes, so run it
   before every push, also the push of a fix (a file left unformatted costs a whole CI round).
3. **`scripts/test-all.sh`**, with the same environment variables.
4. **Stress.** The editor autotests (`editor_autotest_*`, in the Debug dir) and the example tests (`example_<name>_*`, in the
   Release dir) the diff touches run with `ctest --repeat until-fail:N` while one CPU burner per core keeps the machine busy.
   `tools/editor/**` selects the editor autotests, `examples/<name>/**` that example's tests, `engine/**`, `tools/cli/**`,
   `tools/common/**`, `external/**` and the CMake files all of both; docs and scripts select nothing. The example tests get twice their
   ctest limit (`FA_EXAMPLE_TEST_TIMEOUT`) in this pass, since the burners halve their CPU; it is put back afterwards. The
   burners are killed when the script ends, fails or is interrupted. `--plan` prints the selection only.
5. **Other platforms.** The `scripts/ci-local.sh` jobs this host supports (Mac: `macos ios web android`; Linux: `linux windows
   android web`; a job without its tooling skips itself), then on a Mac `scripts/ci-docker.sh linux` (the Linux job in
   Docker; its MinGW + Wine Windows job is not a reference on a Mac, see below) and `scripts/ci-remote-windows.sh`, the
   native Windows check on a PC (exit 0 pass, 1 fail, 77 not set up, PC off or nobody logged in: reported as SKIP).

It ends with a PASS/FAIL/SKIP table with the time of each step and exits 1 if any step failed. Logs:
`build/ci-logs/preflight-<step>.log`.

```bash
scripts/ci-preflight.sh                      # everything
scripts/ci-preflight.sh --lint-only          # risk scan + lint (minutes, no build): before every push
scripts/ci-preflight.sh --quick              # risk scan + lint + test-all only
scripts/ci-preflight.sh --no-stress --no-platforms
scripts/ci-preflight.sh --repeat 5 --base origin/main --strict
scripts/ci-preflight.sh --scan-only          # the risk scan alone (seconds)
scripts/ci-preflight.sh --no-test --no-platforms  # stress only, on the build dirs of an earlier run
```

On a Windows host the script (Git Bash) runs the risk scan and the lint step without clang-tidy, and then points to `scripts\agent-build.ps1 build\agent-<name>
-Test -Examples`, the Windows build and test path.

## Continuous integration (local, no GitHub minutes)

CI runs on your own machine with one script. It runs every job the host can run
and reports the others as skipped, with the reason:

```bash
./scripts/ci-local.sh            # all jobs this machine supports
./scripts/ci-local.sh linux      # just one job
```

| Job | Runs on | What it checks |
|---|---|---|
| `linux` | Linux, or a Mac with Docker (see below) | full build + every ctest suite (GPU tests through Xvfb + Mesa llvmpipe) |
| `windows` | Linux with `g++-mingw-w64-x86-64-posix` (+ `wine64 wine` to run tests), or a Mac with Docker (see below) | Windows x64 cross-build (D3D11 backend), every unit-test `.exe` under Wine, and a CLI smoke test that creates, validates, tests and renders a game through D3D11 |
| `android` | any host with `ANDROID_NDK_HOME` (NDK r27+) | `factoria_player` for arm64-v8a |
| `macos` | a Mac | macOS build + ctest |
| `ios` | a Mac with Xcode | iOS Simulator app bundle with a demo game |
| `web` | any host with `EMSDK` set (Emscripten 6.0.10), Node 22+ and Chrome or Chromium (`CHROME_BIN`) | the web player (`web-release`), the `factoria` CLI, a template game exported with `--platform web`, the zip checked as itch.io takes it (`index.html` at the root, at most 1000 files and 500 MB) and the export run in headless Chrome until `player: 60 frames rendered` (`scripts/web-smoke.sh`) |
| `sniper` | Linux with Docker or Podman, or a Mac with Docker; only when named (`./scripts/ci-local.sh sniper`) | the Linux release programs built in the Steam Runtime sniper container, their symbol versions checked, and run in the sniper runtime (`scripts/build-sniper.sh all`) |

Logs go to `build/ci-logs/`. The exit code is non-zero if any job that ran failed.

**Linux and Windows jobs on a Mac (Docker).** Run `./scripts/setup-docker-macos.sh` once: it installs Colima and the
Docker CLI with Homebrew and starts a Colima VM (Apple Virtualization.framework with Rosetta, 6 CPUs, 8 GiB, 100 GiB
disk; `FA_DOCKER_CPUS`, `FA_DOCKER_MEMORY` and `FA_DOCKER_DISK` change them). It is safe to run again. After that
`./scripts/ci-local.sh` runs the `linux`, `windows` and `sniper` jobs through `./scripts/ci-docker.sh`, which you can
also run on its own (`./scripts/ci-docker.sh linux windows`; exit code 77 means Docker is not set up, and `ci-local.sh`
then skips those jobs). The jobs run in an Ubuntu 24.04 `linux/amd64` container (`tools/ci/docker/Dockerfile`, the
GitHub runner's OS, built the first time) with the checkout mounted at `/src`. The Linux build trees, ccache, the Wine
prefix and `~/.factoria` in the container live in Docker volumes (`factoria-ci-home` for ccache, the Wine prefix and
`~/.factoria`; `factoria-ci-linux-<hash>` and `factoria-ci-windows-<hash>` for the build trees), so the second run is
warm and your macOS build directories never see a Linux object. Each checkout and git worktree has its own build-tree
volumes, named by a hash of its path: a tree shared by two checkouts would keep objects newer than the other branch's
sources and link them; the shared ccache keeps a new worktree's first build fast. `FA_CI_DOCKER_RESET=1` deletes
this checkout's volumes and the shared one; the volumes of a removed worktree stay until `docker volume prune`. A worktree's git directory is mounted read-only at its host path, so the
build has an identity in the container.

What the container does not reproduce. The `linux` job is the reliable one: the same Ubuntu 24.04 and GCC as the
runner, with three differences. The `*_perf` budget tests are not run (the numbers are the runner's; emulated x86-64
uses about 30% more memory and twice the CPU time; `FA_CI_DOCKER_PERF=1` runs them), and an example game's test may
run 900 s instead of 300 (`FA_EXAMPLE_TEST_TIMEOUT`; the longest takes ~170 s on the runner and over 300 s emulated). The image has Node 22 like the
runner, so the feedback server's tests run. The `windows` job (MinGW-w64 under
Wine) is not a reference on a Mac: Ubuntu's Wine 9.0 under Rosetta has no `atan2` in its HLSL compiler, so every
test that renders through D3D11 fails, some Windows file and process tests fail on the bind mount, and a hung
program is stopped after `FA_CI_WINE_TIMEOUT` seconds (600). The build half of that job (the MinGW cross-compile)
does catch Windows compile and link errors. For the Windows tests use a Windows host (`scripts/ci-remote-windows.sh`
or the native MSVC build). Neither job reproduces MSVC, WARP, or the GitHub runner's CPU and ccache state.

**The shader compiler.** Custom materials (`*.material.json`) are compiled with sokol-shdc, a separate program the
build does not make (the release downloads carry it next to `factoria`, see Releasing). Install the pinned one with the CLI you just built: `factoria setup shaders` (about 10 MB, SHA-256
checked, into `~/.factoria/tools/sokol-shdc/<commit>/`; `SOKOL_SHDC=/path/to/sokol-shdc` or a sokol-shdc next to
`factoria` also works). Without it the doctests that run the real compiler (`real sokol-shdc: ...` in `fa_test_tooling`,
the exports of materials) skip themselves and `factoria validate` only warns, so a change to the shaders can look green
while untested. The CI jobs that run ctest on a desktop (Linux, Windows, macOS) and `ci-local.sh linux` therefore run
`factoria setup shaders` right after the build (it fails when the install does) and run ctest with
`FA_REQUIRE_SHDC=1`: with it those doctests FAIL when no compiler is found instead of skipping, so a broken install
cannot turn into silent skips (the variable is not set locally, where skipping is the right answer on a machine without the
compiler). On Windows, Windows Defender flags the pinned `sokol-shdc.exe` by mistake and may remove it (the setup says so
when it sees it go); if it happens on a runner, the job fails at that step or at the tests, never skips. The `Linux (Steam
Runtime sniper)` job builds release programs and runs no ctest, so it does not install the compiler; the Windows (MinGW +
Wine) job of `ci-local.sh` runs the unit-test programs without it, and the MSVC run of `ci-local.sh` (`build.ps1`) does
not set `FA_REQUIRE_SHDC`.
MinGW is not MSVC: Visual Studio-only issues still need `scripts/build.ps1` on a
Windows PC.

`.github/workflows/ci.yml` runs the full five-platform matrix (Linux, Windows/MSVC,
macOS, iOS Simulator, Android) on GitHub-hosted runners; standard hosted runners
are free for public repositories. It runs once per change:

- **Pull requests**: every push to a branch with an open pull request.
- **`main`**: every push (including merged pull requests).
- **Other branches**: no automatic run, so a PR branch is not built twice. Start
  one by hand from the Actions tab ("Run workflow"; every job) or open a pull request.
- **`v*` tags**: no run of this workflow. The tag goes on the merge commit of a pull request: the push to `main` already
  ran this workflow on that very commit, so a run on the tag would repeat it. Check that run is green before tagging
  (`gh run list --commit <sha> --workflow CI`; a later push to `main` cancels it, then run it again from the Actions tab);
  `release.yml` builds and tests the packages on the tag.

A run only builds what the change can break (the `changes` job compares it with its
base): a change to docs only (`docs/`, `feedback/`, top-level `*.md`) builds nothing,
and the iOS and Android jobs run only when the change touches what they build or run
(`engine/`, `player/`, `platforms/`, `external/`, `cmake/`, `templates/`,
`tools/common/`, `tools/cli/`, `scripts/`, the top-level CMake files or `ci.yml`).
The jobs `Linux (Clang, ASan + UBSan)` and `Linux (Clang, TSan, threaded tests)` build with sanitizers and run the Debug
suite and the threaded tests ("Sanitizers" in [BUILDING_TESTS.md](BUILDING_TESTS.md#sanitizers)), each with its own ccache. The job `Linux (Steam Runtime sniper)` builds the Linux release programs as `release.yml` does and runs them in Valve's
sniper runtime image (`scripts/build-sniper.sh`, "Linux release" in [BUILDING_SCRIPTS.md](BUILDING_SCRIPTS.md#linux-release-scriptsbuild-snipersh)), with its own ccache. The last job,
`CI result`, fails if any job that ran failed or was cancelled, a job that never got a runner included (it reads the
run's list of jobs for those). It is the only check that
the branch protection of `main` requires, so a pull request with auto-merge on
(`gh pr merge <n> --auto --merge`) merges itself when it passes, and GitHub then
deletes its branch. `release.yml` is not part of `CI result`: a pull request that
changes it is merged by hand once its Release run is green.

The Linux and macOS test steps run `ctest --parallel` with the runner's vCPUs (4 on Linux, 3 on macOS). Windows runs
one test at a time: its editor autotests draw with the software D3D11 renderer (WARP), which already fills the runner's
4 vCPUs, so running tests side by side made the step slower and its timing-sensitive tests fail. Instead the Windows job is a
matrix of three machines (`Windows (... tests 1/3)` to `3/3`): each builds (with a warm ccache that takes about a
minute) and runs a third of the tests, chosen by `scripts/ctest_shard.py`. Every machine lists the same tests and
splits them the same way, balancing the expected time of each third with the times measured on the runner (the table
in the script, one per preset, taken from a green CI run named in its comment; a test not listed counts 2 s and a disabled one 0),
so a new test runs in exactly one shard (the script checks that before it runs anything, and `python scripts/ctest_shard.py
--self-test`, run by the `lint` job, checks the split on a made-up list). Only shard 1 saves the ccache and prints the
physics replay hash. `python scripts/ctest_shard.py --preset <preset> --shard 1 --of 3` runs one third on your machine too.
The `linux-asan` job is split the same way into two (`--preset linux-asan --of 2`, each shard with `ctest --parallel 4`, both
save the ccache and only shard 1 prunes the older ones, the shader compiler is fetched before the build, the failure artifacts are `linux-asan-test-output-1` and `-2`); its table holds the
times of a green run of the two shards (`tooling` is eight entries, `tooling_1` ... `tooling_8`, which `ctest -L tooling` runs;
`tools/common/CMakeLists.txt`, docs/design/ARCHITECTURE.md "Testing"). Two tests are much heavier than the rest under ASan +
UBSan: `render` (about 20 minutes on llvmpipe in one process) and `runtime` (about 13), each now four entries (eight for `render` on Windows; `render_1` ...
`render_4`, `runtime_1` ... `runtime_4`). An ASan build gives each the ctest property
`PROCESSORS 2`, so it takes two of the four slots: with four heavy processes together the runner stopped answering and
GitHub lost it a few minutes into the tests (when a table that counted `render` as 35 seconds put all of them on one
machine). An entry that grows is split before it nears the limit of a test: `tooling_5` ran every file no other entry
names, took 58 minutes on one machine and passed the limit of 75 on a slower one, and `runtime` passed the 600 seconds a
test has on the macOS runner. When a test grows much heavier, update
its time in the table from the shard's log (`ctest` prints each test's seconds). The performance budgets have the
`RUN_SERIAL` property, so `ctest` runs each of them alone and the other tests cannot skew their times.
A newer push to the same pull request or branch cancels the older run (not a manual "Perf baselines" run
of that ref: the event and the `perfBaselines` and `benchBaselines` ticks are part of the concurrency group). The `bench`
job builds only `fa_bench` and compares the engine's microbenchmarks with `tools/bench/baselines/linux-gcc.json`
(docs/PERFORMANCE.md, "Microbenchmarks"). A `_perf` test that passes inside
the warning band is invisible to ctest; the step "Performance warnings" of the Linux, Windows and macOS jobs lists those
in the job summary (`scripts/ci-perf-warnings.sh`, docs/PERFORMANCE.md "The band"). The same step lists the slowest
source files and test cases of every test executable whose cases took 60 s or more (the `[fa-slowest]` lines
`cmake/doctest_main.cpp` prints and ctest keeps in `LastTest.log`), so a suite that got slow on a CI machine (a software
GPU, a slower disk) says where the time goes. Locally: `FA_TEST_SLOWEST_MIN_S=0 <test executable>` prints them after any
run, `FA_TEST_SLOWEST=<n>` lists n of each (0 turns them off). A test executable whose resident memory reached 1 GB also
prints `[fa-memory]` lines, which the same step lists (and the `linux-asan` job, after its tests): the memory at the start,
at the end and at most (under AddressSanitizer also the live blocks and the sanitizer's heap), then the files and cases
after which the process held the most new resident memory. A case that frees what it took counts 0, so many small growths
that add up to the peak are memory nothing gives back. `FA_TEST_MEMORY_MIN_MB=0` prints them after any run,
`FA_TEST_MEMORY=<n>` lists n of each (0 turns them off). Each case is timed with the steady clock, not doctest's wall-clock
timer, so a machine that slept or synced its clock mid-run lists true times.
`FA_TEST_CASE_LIMIT_S=<seconds>` (900 in the Windows job) takes a test case that runs longer for hung: the executable prints
`[fa-hung]`, the case, its file and line and the stack of the test's thread twice, five seconds apart, and ends with code 3.
Without it such a case holds the job until the job's own limit, and nothing says which one it was.
Each job that compiles restores a ccache and saves it again right after the build, so a run whose tests fail still
leaves the next run a warm cache. Four rules keep that cache from shrinking, piling up or being pushed out:

- The trim (`ccache --evict-older-than 18000s`, which keeps only the entries this build used; five hours, because a cold ASan build
  passed two and would have dropped the objects it began with) runs only after a build
  that succeeded. A build that fails after a minute used almost nothing: trimming then would save a cache smaller than the
  one restored, and as the newest cache of the pull request it would hide `main`'s (Windows once restored 15 MB where
  `main`'s was 258 MB). Without the trim the saved cache is the restored one plus the new objects.
- The save runs whenever the build step started: after a green build, after a build that failed (the objects that did
  compile) and when a newer push cancelled the job in the middle of the build (`if: always() && ...`; the next round of
  the pull request starts warm instead of from the older cache: a cold Windows build takes 75-80 minutes, a warm one 8-14).
  It does not run when the restore failed or the build step was skipped (an earlier step failed), and Windows saves from
  shard 1 only.
- Every job that saved then deletes the older caches of the same ccache on the same branch or pull request
  (`scripts/ci-prune-caches.sh <key prefix>`, step "Delete this ref's older ccaches", which needs `actions: write` on the
  job's token). It lists only the caches of `GITHUB_REF`, only keys of exactly the form `<prefix><run id>` (so
  `ccache-Linux-gcc-` never touches another job's `ccache-Linux-linux-asan-<id>`), and deletes nothing unless the cache
  this run just saved is in the list. A failure is a warning, never a red job (a pull request from a fork has a read-only
  token). Failed and cancelled rounds save too, so without this the repository's 10 GB would fill with them and GitHub's
  eviction of the least recently used caches would remove `main`'s first, which every pull request starts from. A
  cancelled job saves but deletes nothing (`if: !cancelled() && ...`): the newer round that cancelled it may be
  downloading the very cache it would delete; that round deletes them all once it has saved its own. `CI result` still
  deletes the older ccaches of the ref at the end of a round, as a net under that.
- Only `main` saves the ccaches of the jobs `Fuzz` and `Coverage`, the two largest (1.4 to 1.7 GB each): a pull request restores
  `main`'s and saves none. With both copies the caches passed GitHub's limit and `main`'s other jobs built cold (0.82.0).
- The same script then keeps the repository's caches under a budget (`FA_CI_CACHE_BUDGET_BYTES`, 8.5e9 bytes by
  default, about what one round's jobs save at once below GitHub's 10 GB). GitHub evicts the least recently used caches
  past its limit, and those are `main`'s: a pull request restores them when its round starts and saves its own, newer
  copies after its builds. `main`'s set is about 6 GB and a big pull request's about 4.5, so a single pull request pushed
  out `main`'s ASan cache and the next `main` run built cold (134 minutes on a slow runner, past the job's time limit,
  2026-12-05). Over the budget the script deletes the caches of every ref except `refs/heads/main`
  (`FA_CI_CACHE_KEEP_REF`), least recently used first, never the ones its own round saved (the keys that end in the run id: the jobs of a round
  save one after another, and a job's cache deleted by a later job left a rerun of that job a cold build, M103). A pull
  request that loses a cache restores `main`'s in its next round and compiles only what it changed. `scripts/ci-prune-caches.sh
  --budget-only` runs that step alone. The ASan jobs' time limit (320 minutes) still fits a cold build and a shard's
  tests, and the APK job's (200) a cold CLI and player for two ABIs, for a cache that expires anyway (GitHub deletes caches unused for 7 days).

**Windows: the compiler is hashed by its content.** The Windows jobs that compile (`windows`, `bench-baselines`,
`perf-baselines`, and `package` of `release.yml`) run ccache as `cl.exe` (`CLToolPath`, `UseMultiToolTask`) and also
export `CCACHE_COMPILERCHECK=content`. ccache hashes the compiler it finds on `PATH` (the real `cl.exe`, not the shim),
by default by its size and modification time, and each new GitHub runner image installs Visual Studio again with new
file times. With the default, a main run whose second attempt restored the cache its first attempt had saved on another
image, with the same MSVC 19.44.35230.0, hit 30 objects of 2008 and compiled for two hours. With `content` the hash is
the bytes of `cl.exe`, so the same compiler on another image should hit; direct mode still hashes every header, so
another Windows SDK is a real miss, never a wrong hit. If a later run still misses across images, compare the
`ccache --show-stats --verbose` output of both runs and the image versions in "Set up job". All four jobs set the same
value (the cache is shared by prefix, and another value gives other hashes): the test `ci workflows: every job with
the Windows ccache shim ...` in `tools/common/tests/ci_workflow_test.cpp` fails for a shim job without it. The first
run after the setting entered was cold.

Every Ninja build of `ci.yml` (and `scripts/build-sniper.sh`, which `release.yml` uses too) runs `cmake --build ... -- -k 0`: after a compile error
Ninja keeps building everything that does not depend on the broken file, so one round lists every error and warning
(`FA_WARNINGS_AS_ERRORS`) instead of the first, and ccache stores every object that did compile for the next round. The
Windows builds (Visual Studio/MSBuild) and the iOS one (Xcode) take no `-k`; the baseline jobs pass it to Linux and macOS only.
A ccache is found by the START of its key (`restore-keys` gives a job the newest cache whose key begins with its prefix), so
no job's prefix may begin another job's key: the GCC job's `ccache-Linux-gcc-` (it was `ccache-Linux-linux-`, which the
Clang jobs' `ccache-Linux-linux-asan-`, `-tsan-`, `-fuzz-` and `-coverage-` also begin with, so the GCC job restored a Clang
cache and compiled everything again). `scripts/check-ci-cache-keys.py` reads every workflow in `.github/workflows`, expands
`runner.os` and the matrices, and fails the `lint` job with the file, line and both jobs when a restore prefix is a proper
prefix of another cache's key; two jobs that share a cache on purpose (`bench` reads the `linux` job's) have equal prefixes
and pass. Run it by hand after editing a key.
`./scripts/ci-local.sh` runs the same kind of checks on your own machine before
you push.

The job `Web (Emscripten, headless Chrome)` installs the Emscripten SDK (cached), builds the web player and the CLI,
exports a game with `factoria export --platform web` and runs `scripts/web-smoke.sh`: the zip check and the export opened
in the runner's Chrome until the player has rendered its first frames. On failure it uploads the screenshot and the
export. It runs when the mobile jobs do. `release.yml` builds the web player once and every release package carries it in
`FactorIA/web/` (`factoria_player.js` and `.wasm`), like the Android libraries in `FactorIA/mobile/`, and the small player of
playable ads (preset `web-playable`) in `FactorIA/web-playable/`.

The job `Web small player (Emscripten, -Oz, headless Chrome)` builds that small player, exports a 2D template game with
`factoria export --platform playable` (a `web` export refuses the small player) and runs `scripts/web-playable-smoke.sh`: the
report must say the page carries the `playable` player and loads no outside script, and the page, served alone as `index.html`,
runs in the runner's Chrome with no console or page error until 60 frames are rendered, a script of the game has logged, and
its `playable.end("won")` has shown the end card (`platforms/web/smoke.mjs --visible fa-end`). It then measures the player's
size (`scripts/player-size.sh`).

The mobile jobs also RUN the app: `ios` boots an iPhone simulator and builds the touch UI test while `ios-build` builds
the app, then runs it (`scripts/ios-smoke.sh`), and `android-emulator` boots an API 34 `x86_64` emulator with KVM,
installs the debug APK that `android-apk` built and starts it (`scripts/android-smoke.sh`). Both assert that the process
stays alive, the player logged `player: 60 frames rendered`, an audio device is open and being pulled, the app survives being sent to the
background and back and renders again, a tap in the middle of the screen reaches the player at the middle of the design
(on iOS a UI test taps, `platforms/ios/touch-test`), nothing crashed and the screenshot shows a picture (Android also
changes the font size), and upload their logs, the screenshot and crash reports as the artifacts `ios-smoke` and
`android-smoke` (look there when one of them fails). The `ios` job asks for the conclusion of `ios-build` while it
waits for the app, so a build that ended without one (failed, or cancelled because GitHub found no macOS runner) fails
the step at once with that message instead of timing out. The Android game also carries a native plugin (built by
`android-apk` with the NDK, outside the game's folder through `FA_CI_PLUGINS`), and the emulator job checks that its
script got the plugin's answers. What they cover and what not is in [MOBILE.md](../MOBILE.md).

### Gradle cache

The Android export (`factoria export --platform android`) runs the generated project's `./gradlew` with the default
Gradle user home (`~/.gradle`; nothing sets `GRADLE_USER_HOME`). Gradle downloads its distribution (services.gradle.org)
and every plugin and library (plugins.gradle.org, Maven Central, Google's Maven), and Maven Central answers `429 Too Many
Requests` to a runner that asks for all of them on every run (release run 46787256017 failed both attempts of the
Android smoke test that way; `main` once failed with "Could not find kotlin-stdlib").

- Cached: `~/.gradle/caches/modules-2` (the libraries) and `~/.gradle/wrapper/dists` (the Gradle distribution).
- Key: `gradle-<os>-<run id>` with the restore prefix `gradle-<os>-`: one rolling cache, the newest of the ref (a pull
  request falls back to `main`'s). It is not keyed on the template's versions: Gradle fetches whatever the cache lacks
  (a new AGP or Kotlin version only downloads its own files) and `ci-prune-caches.sh gradle-Linux-` keeps one cache per ref.
- `android-apk` of `ci.yml` restores it, saves it after a successful export and prunes the ref's older ones. The `package`
  job of `release.yml` only restores it (a tag's own cache is visible to no other ref, so the release gets `main`'s).
- Both jobs run the export twice at most: after a failure whose output names a failed download (`could not
  resolve|get|download`, timeouts, status 429 or 5xx) they wait (90 s in CI, 120 s in the release) and run it again,
  which downloads only what is still missing. Any other failure ends the step at once.
- `ci workflows: every job that runs the Android export restores a Gradle cache ...` (`ci_workflow_test.cpp`) fails for
  an export job without the restore or the wait.

### Test shader cache (Windows)

Every test gets `FA_CACHE_DIR=<build>/test-cache` (cmake/FactoriaHelpers.cmake), so the D3D11 bytecode the engine
compiles with `D3DCompile` lands in `<build>/test-cache/shaders` (docs/design/ARCHITECTURE_RENDERING.md, "The shader
cache"). A mesh material's lighting shader takes 15-30 s to compile on a runner and the render suite loads about twenty
materials, so a cold cache was most of the render test's 15 minutes on Windows.

- Cached: `build/windows-release/test-cache/shaders`, by each shard of the `windows` job (each runs other tests).
- Key: `test-shaders-<os>-<shard>-<hash>`, the hash of `engine/render/shaders/**`, `engine/render/src/shaders/**`, the
  fixture twins (`engine/render/tests/data/**/*.shader`) and `CMakeLists.txt` (the engine version is part of every
  file's key). No restore prefix: the cache never grows, and a change of any of them compiles cold once.
- A file whose full key (engine version, flags, source) does not match is only a miss, so an input the hash leaves
  out never makes a test read the wrong bytecode. The cold path stays tested by `shader_cache_tests.cpp` (its own folder).

### Pinned actions and downloads

What a workflow runs is named by its content, never by a name someone can move.

- **Actions.** Every `uses:` is `<action>@<40-hex commit>  # v<release>`: `actions/checkout@<sha>  # v7.0.1`. A tag or a
  branch is moved by whoever owns the action; a commit is not. The commit is the newest release of the same major (`v7`
  stays `v7`; a major is its own change). `actions/cache`, `cache/restore` and `cache/save` are one repository and one
  commit. `scripts/check-ci-pins.py` (the `lint` job and `ci-preflight.sh --lint-only`) and the test `ci_pins_test.cpp`
  fail on any `uses:` that is a tag, a branch or a short SHA, or has no version comment; `./` actions and `docker://`
  images are not checked. `.github/dependabot.yml` opens ONE grouped pull request a week with every newer minor or patch
  release (the commit and the comment move together); a new major is its own pull request. By hand: `gh api
  repos/<owner>/<repo>/git/ref/tags/<tag>` gives the object; when its `type` is `tag` (an annotated tag) run `gh api
  repos/<owner>/<repo>/git/tags/<sha>` and take its `object.sha`, the commit; `gh api
  repos/<owner>/<repo>/commits/<sha>` confirms it exists.
- **Downloads.** A file a job downloads and then runs or unpacks is listed once, at the top of its workflow (`env:` of
  `ci.yml` and `release.yml`: `WIN_CCACHE_VERSION`, `WIN_CCACHE_URL`, `WIN_CCACHE_SHA256`, and in `release.yml` the
  `INNOSETUP_*` ones) and fetched with `bash scripts/ci-fetch.sh <url> <sha256> <file>`. The script writes
  `<file>.part`, checks the SHA-256 (`sha256sum`, `shasum -a 256` or `Get-FileHash`, whichever the runner has) and
  renames it only when it matches; otherwise it deletes it and stops the job with `::error::` naming the file, the
  expected and the actual hash. The hashes come from the projects: ccache lists a SHA-256 for every asset of a release
  (`gh api repos/ccache/ccache/releases/tags/v<version>`), Inno Setup publishes it in the signed
  `innosetup-<version>.exe.issig` beside the installer (GitHub release `is-<version with _>` of `jrsoftware/issrc`). To
  move a pin, change the version, the URL and the hash together. The Windows installer is run only after the check, with
  `/VERYSILENT`. The downloads of the CI and release scripts (`ci-fetch.sh`, `package-appimage.sh`, `bundle-sokol-shdc.sh`,
  `compile_shaders.sh`) call `curl --retry 5 --retry-delay 5 --retry-all-errors`: GitHub's release assets sometimes answer
  a status curl does not count as transient (`error: 618`), which plain `--retry` gives up on. The WARP package keeps its own hash check (`WARP_SHA256` in `ci.yml`), and the tools `factoria setup`
  downloads are checked against the table of `fa/tooling/setup.h`. The test refuses a `curl`, `wget`,
  `Invoke-WebRequest` or `choco install` in a workflow (the WARP download is the one named exception), and it runs
  `ci-fetch.sh` on a `file://` URL: right hash keeps the file, wrong hash leaves neither the file nor its `.part`. The
  Emscripten SDK is pinned by commit, not by hash: the workflows `git init` it and fetch only `EMSDK_COMMIT` (`fetch --depth 1`, then check out `FETCH_HEAD`; the commit of
  the emsdk tag named like `EMSDK_VERSION`, the same one `factoria setup webplayer` downloads; `check-ci-pins.py` and
  the test fail on any clone or fetch of emsdk that names no such commit), then `emsdk install` the version of `EMSDK_VERSION`, and the
  cache key holds both. Not hashed: what `emsdk install` itself downloads (the toolchain, with emsdk's own checks), the
  `apt-get` and `brew` packages of the runner images, the Android SDK packages that `sdkmanager` installs
  (`ndk;27.2.12479018`, `cmake;3.31.6`, `build-tools;35.0.0`, `platforms;android-36` in `ci.yml` and `release.yml`:
  pinned by version, and `sdkmanager` checks the checksum its own repository manifest lists), the `clang-format` and
  `clang-tidy` wheels of `scripts/lint-tools.sh` (pinned by version in that file and installed by `pip` from PyPI, which
  checks the hash its index lists but not one recorded here: the per-platform wheels and their dependencies would need a
  `--require-hashes` list for every OS and Python), and the Gradle distribution of a CI build, which the wrapper checks
  itself (next item).
- **Gradle.** `platforms/android/gradle/wrapper/gradle-wrapper.properties` has `distributionSha256Sum`, which the
  wrapper checks against the distribution it downloads, and the wrapper jar is the one Gradle publishes for that
  version: `tools/ci/gradle-wrapper-pins.txt` records both hashes for the version and type (`-bin` or `-all`) that
  `distributionUrl` names (`gradle-<v>-<type>.zip.sha256` and `gradle-<v>-wrapper.jar.sha256` of
  `services.gradle.org/distributions`), and the check and the test compare the files with it, offline. The exporter
  copies this folder into every exported Android project, so an exported project has the same pinned wrapper. To move to
  another Gradle, take the jar from the `gradle/gradle` repository at tag `v<version>`
  (`gradle/wrapper/gradle-wrapper.jar`), add the line, and change `distributionUrl` and `distributionSha256Sum`.

### Checking Windows from the Mac

GitHub's Windows job (MSVC) is the one that fails most, and a Mac cannot build with MSVC. If you also have a Windows PC
on the same home network, the Mac can run the native check on it over SSH before a push: the commit checked out on the
Mac is pushed to a repository the check owns on the PC (to the ref `refs/heads/preflight/<branch>`), built in a
worktree of it, and checked with
`scripts\agent-build.ps1 build\agent-preflight -Test -Examples` (Debug build and ctest, then the Release build and the
example games' tests). The output streams to the Mac terminal. The PC needs no clone of FactorIA: the check works in its
own folder `%USERPROFILE%\FactorIA-remote` (a bare repository `repo.git` and the worktree `work`, whose `build\` is kept
between runs) and never touches any other folder. A folder that is a git repository of its own, or holds anything else, is
refused (`--repo` on the Mac, `-RemoteDir` on the PC pick another one).

**Setup, once** (two commands, one on each machine):

1. On the Mac: `scripts/setup-windows-remote.sh`. It creates the key `~/.ssh/factoria_windows` if missing and prints (and
   copies to the clipboard) one PowerShell line that carries `scripts/setup-windows-remote.ps1` and the public key.
2. On the PC: open PowerShell **as administrator** and paste that line (or, from a clone that has the script, run
   `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\setup-windows-remote.ps1 -PublicKey '<key>' [-RemoteDir C:\path\FactorIA-remote]`).
   It installs and starts the OpenSSH Server, opens port 22 on **private networks only** (the rule Windows creates itself
   is turned off; if the home network is set to "Public" it warns and gives the command to change it), makes PowerShell
   the SSH shell, authorizes the key (`C:\ProgramData\ssh\administrators_authorized_keys` with the ACL sshd requires for
   an administrator, `~\.ssh\authorized_keys` otherwise), creates the check's folder, checks git,
   Visual Studio 2022 with the C++ tools and its CMake and Ninja (what `agent-build.ps1` uses), prints what is missing with
   the `winget` / installer command to add it (it installs none of them), and ends by printing the command for the Mac.
   Running it again changes nothing that is already right.
3. On the Mac: run the command the PC printed, `scripts/setup-windows-remote.sh --host <ip> --user <name>` (with `--repo` only if the PC folder is not the default).
   It shows the `Host factoria-windows` block it will write to `~/.ssh/config` and asks first (a rerun replaces the
   block between its marker comments), stores the PC folder in `build/windows-remote.conf` of the main checkout and tests
   the connection (`scripts/ci-remote-windows.sh --check`).

**Every time:**

```bash
scripts/ci-remote-windows.sh              # Windows: Debug build + ctest + Release example games
scripts/ci-remote-windows.sh --no-examples
scripts/ci-remote-windows.sh --wsl        # also scripts/ci-local.sh linux android in the PC's WSL Ubuntu-24.04
```

Exit status: 0 = passed, 1 = a build or a test failed, 77 = the check could not be done or finished, which is not a
failure (`scripts/ci-preflight.sh` records it as a skip): not set up (the message names the setup script), the PC is off
or unreachable, the connection was lost halfway, or the windowed tests were skipped because nobody is logged in.

**The PC is often off, and the script never switches it on or puts it to sleep.** It first checks that the PC answers
(5 s at most). If it does not: in a terminal it asks "Can you switch it on?" and Enter means "I am switching it on, wait
for it" (it waits for sshd, up to `--wait-timeout SECONDS`, default 300, with a note every 15 s), `s` skips (exit 77). Without a
terminal (an AI agent runs it) it exits 77 at once saying so, and the agent asks you; once you say you are switching the
PC on, it runs the script again with `--wait`. While the PC is off, the MinGW cross-compile of the Docker `windows`
job and the Windows file rules that `ctest` turns on (see "Running tests" in [BUILDING_TESTS.md](BUILDING_TESTS.md#running-tests)) still cover part of what the MSVC check finds.
If the connection drops during the run (the PC went to sleep or off, the network failed) the script says which part had
run, that this is not a build or test failure, and exits 77; a dead PC is noticed after about a minute.
Only committed work is tested: uncommitted changes to tracked files are listed in a warning and not sent. The first run
builds everything cold on the PC; later runs reuse `build\agent-preflight` and `build\agent-preflight-release` in the
worktree. Do not start two runs at once (they share that worktree). The logs come back to `build/ci-logs/windows-remote/`.
**Windowed tests.** An SSH session on Windows has no desktop, so a D3D11 swap chain cannot be created there. The tests
that open a window carry the ctest label `window` (`editor_autotest_*`, `cli_player_frames`, `cli_plugin`, which exports
and runs a game) and are left out of the SSH run (`agent-build.ps1 -NoWindowTests`). The script then runs them in the desktop
session of the user logged in on the PC (`scripts\windows-run-interactive.ps1`, `agent-build.ps1 -WindowTestsOnly`): a
one-shot scheduled task with an interactive logon for that user, whose output and exit code come back through the SSH
session, and which is deleted afterwards even if the run is stopped (nothing persistent is left, and power and sleep
settings are not touched). While it runs, windows may flash on that desktop. If nobody is logged in, those tests are
reported as `SKIPPED` (not passed) in the summary and the exit status is 77; the one-line fix is to log in to the PC (it
can be locked afterwards) and run the script again.

**Timing checks in tests.** A test that asserts a speed budget scales it with `fa::test_speed_budget_scale()`
(`fa/core/perf.h`): 4 on an MSVC Debug build, whose unoptimized code ran `script_instrument`'s 1000 ms check in 2.1 s,
and 1 everywhere else, so an optimized build keeps the tight budget.

`--wsl` fetches the commit into its own clone `~/FactorIA-preflight` in WSL (made by the first run, from the PC's
`repo.git`); your `~/FactorIA` there is not used. It needs the WSL set-up of "Continuous integration" above, with
`ANDROID_NDK_HOME` exported in `~/.profile` for the android job. The linux job runs its tests under `xvfb-run` whenever it is
installed (WSL sets `DISPLAY=:0` in an SSH session where no X server answers) and with `LP_NUM_THREADS=4`, like the CI job's
4 vCPUs: llvmpipe's memory grows with its threads, and the examples' `peakMemoryMB` baselines were measured with four.
The perf budget tests (`*_perf`) are left out of the WSL run, as in `scripts/ci-docker.sh`: WSL on the PC measures about
10% more peak memory than GitHub's runner with the same commit, so they would fail without a regression
(`FA_CI_WSL_PERF=1` runs them). The CI job on GitHub's runner checks them, and `scripts/test-all.sh` runs them on this host.

