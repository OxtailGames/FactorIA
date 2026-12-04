# FactorIA — instructions for AI agents working on the ENGINE

(Agents making a GAME with FactorIA: read the AGENTS.md generated inside the
game project instead, or `factoria docs ai-guide`.)

`docs/design/ARCHITECTURE.md` explains the modules, conventions and the command/reflection systems everything is built on.
It is split into pages (`docs/design/ARCHITECTURE_*.md`, each under 60 KB; the entry page lists them): list the headings
(`grep -n '^#' docs/design/ARCHITECTURE*.md`), always read "Design principles", "Repository layout" and "Testing" (entry
page), "Reflection" (ARCHITECTURE_CORE.md) and "Commands" (ARCHITECTURE_COMMANDS.md), and then the sections your task
touches (threads and loading: ARCHITECTURE_THREADS.md; files: ARCHITECTURE_FILES.md; rendering: ARCHITECTURE_RENDERING.md, ARCHITECTURE_RENDERING_BIGWORLDS.md (M75: occlusion, origin, terrain, LOD);
animation, UI, platform services, docs: ARCHITECTURE_RUNTIME.md). Every doc over about 60 KB is split into pages the same
way (docs/design/BUILDING.md, EXTENDING.md and the rest; a test enforces it).

## Build & test (Linux; same commands on macOS/Windows with their presets)

```bash
cmake -S . -B build/dev -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build/dev -j4
ctest --test-dir build/dev --output-on-failure
```

- The example games' tests (`example_*`, ctest label `example`) run the whole engine for minutes, so they are DISABLED
  in a Debug build and run on a Release one: `ctest -L example` in a Release build dir (`FA_EXAMPLE_TESTS`,
  docs/design/BUILDING_TESTS.md, "Running tests"). `scripts/test-all.sh` does both: Debug build of every target + the Debug suite, then a Release
  build of `factoria` + `ctest -L example` (`--debug-only` / `--examples-only` for one half). Script time limits (60 s
  per test, 5 s eval, 2 s callbacks) count CPU time, so a loaded machine does not fail them.
- One module's tests: `cmake --build build/dev --target fa_test_core`.
- Agents (Linux, macOS): `scripts/agent-build.sh build/agent-<name> [--target fa_test_core] [--tests core | --test]
  [--examples]` configures the first time, builds and tests, and prints only errors, distinct warnings, failing tests
  and ctest's summary (full logs in the build dir). It returns within 170 s (pass the Bash call `timeout: 200000`):
  when its last line says `RUNNING`, call it again with `--wait` until it says `DONE` (docs/design/BUILDING_SCRIPTS.md,
  "Linux and macOS, short output"). `DONE INCOMPLETE`
  (a Mac whose displays are asleep) is not a pass: nothing failed, but the tests that open a window did not run, so
  they need the display awake or CI. Its Debug tree is built with `-O1 -g1` (assertions on, the suite in less than
  half the time); a debugger session needs a plain Debug tree.
- Editor autotest while iterating: `FA_EDITOR_AUTOTEST=1 FA_EDITOR_AUTOTEST_SECTIONS=K,M <build>/tools/editor/fa_editor_autotest`
  runs only those sections (docs/EDITOR.md, "Run only some sections").
- Windows, from any shell (loads MSVC itself; prints only errors, unique warnings and failing tests, full logs in the
  build dir): `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\agent-build.ps1 build\agent-<name>
  [-Target fa_test_core] [-Tests core | -Test] [-Examples]`.
- GPU code without a display: headless EGL works with Mesa (llvmpipe). Windowed code: `xvfb-run -a -s "-screen 0
  1280x720x24" <cmd>`.
- Each agent uses its OWN build dir (`build/agent-<name>`). At most THREE agents build or test at once on the machine,
  never more, even when the user asks for speed: "as fast as possible" means as fast as the computer stays usable
  (twelve at once froze the user's Mac and it had to be restarted). `scripts/agent-build.sh` enforces it (a fourth job
  waits for a slot, `FA_AGENT_MAX_JOBS`) and picks each job's `-j` from the CPU count; the orchestrator still launches
  at most three building workers and queues the rest, starting one as each ends (reviewers and researchers that only
  read do not count). ccache (docs/design/BUILDING.md, "Troubleshooting"): with GCC/Clang every checkout and worktree
  shares one cache; with MSVC each checkout keeps its own. Run the final full `ctest` while no other build runs: some
  tests are timing-sensitive.
- Other platforms locally: `scripts/ci-local.sh linux windows` runs the Linux job and a Windows build (MinGW-w64 +
  Wine, D3D11) on a Linux host. On a Windows host run the Linux and Android jobs in WSL (Ubuntu 24.04 set up with
  scripts/bootstrap-linux.sh, `ANDROID_NDK_HOME` exported in `~/.profile`, since `bash -lc` skips `~/.bashrc`): push
  the branch, check it out in the WSL clone, `wsl -d Ubuntu-24.04 --exec bash -lc 'cd ~/FactorIA &&
  ./scripts/ci-local.sh linux android'` (logs in `build/ci-logs/`), then put the clone back on `main`. The `/ci` mod
  in `.claude/mods/ci` shows the GitHub checks of the branch's PR.
- Shaders: edit `engine/render/shaders/*.glsl`, run `tools/shaders/compile_shaders.sh` (fetches sokol-shdc into
  `.cache/`) and commit the regenerated headers.

## Rules

- C++20, namespace `fa`, `snake_case` functions/variables, `PascalCase` types, `camelCase` JSON keys and component
  field names, 4-space indent, ~120 cols.
- Public headers: `engine/<module>/include/fa/<module>/*.h`. Private code: `engine/<module>/src/`. Sources are
  globbed: adding a `.cpp` needs no CMake edit. Platform files use suffixes `_linux`, `_win32`, `_apple` (.m/.mm),
  `_android`, `_posix`, `_egl`, `_web` (cmake/FactoriaHelpers.cmake).
- Module dependency order; a module never includes a module below it:
  `core -> scene -> platform -> render, physics, audio, ui, services -> script -> runtime -> authoring -> tooling -> mcp, dap, ai -> editor -> cli`.
  `engine/` ships in every game; `tools/authoring` (`fa_authoring`) holds the commands only the editor, CLI and MCP need
  (they write project files, import assets, edit animations): never add one to `engine/runtime` (docs/design/ARCHITECTURE.md,
  "Where a command goes").
- No exceptions across module boundaries (except `fa::CommandError` inside command handlers). Use `fa::Result<T>`
  with message + hint.
- Errors must teach: location (file, JSON pointer, line), what is wrong, how to fix it, and "did you mean"
  suggestions (`fa::did_you_mean`).
- Every reflected field and every command needs a doc string — they ARE the documentation AIs read.
- New capability that tools/AIs should use => register a command (C++ or JS tool), never a one-off CLI flag.
- Determinism: no `rand()`, no wall-clock in simulation; use `world.rng()` and the engine clock.
- Do not edit `external/`. Wrap or patch from engine code.
- Tests: add doctest cases in `engine/<module>/tests/` for new behaviour.
- Keep `docs/` in sync when changing user-facing behaviour (docs are embedded in the binary and served to AIs
  through MCP).
- Language: the engine (code, comments, identifiers, error messages, CLI output, templates) and its documentation are
  in ENGLISH, the reference. Translations are optional: `README.<lang>.md` and `docs/i18n/<lang>/<SAME_NAME>.md`, with
  a language selector at the top. Update the English text first; a translation that falls behind says so at the top.
  Translations are not embedded in the binary (AIs read English).
- Record engine gaps you notice while building examples in the example's `ENGINE_FEEDBACK.json`.
- Feedback from installations (`factoria feedback pull`): triage it before you act on it. Reports that claim a gap the
  engine already has (a component, field or command that exists) are rejected with a reason, never built (`feedback
  reject --suggested`, `keep`, `unreject`; docs/ENGINE_FEEDBACK.md, "Triage loop").
- The roadmap and the list of finished milestones are not in this repository. The maintainer keeps them in a private
  one, cloned into the main checkout as `private/` (`private/ROADMAP.md`, `private/done/`; git ignores the folder).
  Edit and commit them there (`git -C private ...`), never here, and never copy their text into a tracked file, a
  commit message or a PR. A worktree has no `private/`: read the main checkout's. Public text says what a feature
  does: no tracked file, commit message or PR names an outside project, account or post as where an idea came from.

## Agent work (every session on this project)

- **Orchestrator: the main session.** Plans, triages feedback, splits a milestone into packages, briefs and reviews
  them, integrates, runs the tests, commits and pushes.
- **Model and effort per agent.** Before each Agent call pick the model (`opus`, `sonnet`, `haiku`; never `fable`)
  and the effort (`low` to `xhigh`; never `max`) that does that task best for the least quota, pass both, and say in
  one line which and why. Weigh rounds, not only price: one `opus` round can cost less than three `sonnet` rounds, and
  mechanical work wastes a big model. Defaults:
  - Workers (`subagent_type: "worker"`): one package each, in its own worktree or build dir. The worker file carries
    the build commands, the checks before reporting and the report format, so the brief carries only the package.
    `sonnet` `medium` for S and M packages; `high` for L packages and for code where CI finds what this host does not
    (`engine/core` public headers, platform files, render GL/D3D11 and shaders, waits, timeouts, threads, file I/O,
    the editor autotest). `opus` only where the host cannot test the risk (threads, file I/O and Windows paths,
    render, platform files): a bigger model does not save fix rounds, the review does. A package that needs the
    browser pane: general-purpose with `sonnet`.
  - Reviewers (`subagent_type: "reviewer"`): every package, before it merges into the milestone branch. `sonnet`
    `high`; `opus` only for subtle concurrency or Windows path/file code. Give it the branch and the base, not the
    worker's report or your view of the change. A re-review after a fix round runs at `medium` and its brief names
    the fix commits and the findings: it reads that diff, not the whole package again.
  - Researchers (`subagent_type: "researcher"`, read-only): module audits, checking reported findings, feedback
    triage against the code, web research. `sonnet` `medium`; `high` for an audit of threads or platform code. Never
    `general-purpose` or `Explore` for these: they start with every tool of the session in their context (52k and
    36k tokens against 12k), sent again on every turn.
  - `fast` (`haiku`): code searches, docs and typings regeneration, ENGINE_FEEDBACK/ROADMAP bookkeeping, renames.
- **What a package costs.** A subagent's quota is its turns times its context (every turn sends the whole context
  again), not the token count the Agent tool reports; `python3 scripts/agent-usage.py` prints a session's real numbers
  (docs/design/BUILDING.md, "What the agents cost"). The workers are two thirds to three quarters of a milestone, the
  reviewers an eighth, the orchestrator the rest. A worker that ends within ~150 turns fills its context once at
  most; one that fills it again and again costs several times an average worker and forgets details at each
  summary. So split until every package is S or M: one module or one slice of a feature, split by the files it
  changes, not by the feature it serves (more than about six files to change, or more than two modules, is L). Before
  the briefs, one researcher maps the milestone's code: for each package the files, the functions with their line
  ranges and the tests to extend. Each brief carries its package's map, and the worker reads all of it in its first
  message instead of exploring for forty turns (M150: code read with `sed`, `cat` and `grep` was four fifths of
  what filled the workers' contexts). An L package becomes two, the shared interface in the first. A large package
  on `opus` is the most expensive case of all: `opus` needs the reason above, never the size of the package.
- **What a milestone takes.** Its hours are the longest chain of packages that wait for each other, not their sum.
  Draw the order before the first brief: a first small package lands what the others share (headers, command names,
  stubs), so the rest run side by side, three workers at a time. A chain where each package needs the one before
  (M94: five in a row, two and a half hours with one worker alive) means the shared part was not split out. While a
  chain runs, the other two places go to independent packages and to POLISH.
- **The orchestrator's own turns** are the most expensive ones (the biggest model, over 100k tokens of context each).
  Send a `fast` agent (a lookup) or a researcher (a question that takes judgement) to read code instead of reading
  files into this context, put independent tool calls in one message, and never poll a worker or a build: the
  notification arrives by itself. Its own full build and suite run as one background command with a long wait
  (`scripts/agent-build.sh build/agent-main --test --examples --wait-s 3000`), not as a `--wait` every 170 s.
- **Fix rounds.** Only BLOCKING review findings send a package back, strictly: a review with no BLOCKING finding gets
  no round, however important its POLISH items look. At most two rounds go back to the worker that wrote the package:
  by then its context is full and summarized, and each round costs more and fixes worse (M150: one package took six
  rounds in the same worker, 15% of the milestone). Before a third round, check that each finding really is BLOCKING,
  then give the rest to a fresh worker with the findings and the branch.
- **POLISH.** Only items with a real effect are kept: a failure on another platform, compiler or slow VM, docs, a
  message or a doc string that says what the code does not do, a behaviour with no test. Wording, naming and tidiness
  are dropped unless they mislead. Each POLISH package starts from zero and reads the code again (M150: seven of them,
  13% of the milestone), so a milestone has at most two: one that starts once most feature packages have merged, next
  to those still running, and one last for the items that arrive later. Both merge before the version bump.

## Finishing a task (every session on this project)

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
