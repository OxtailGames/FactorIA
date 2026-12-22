---
name: agent-work
description: How the main session of FactorIA runs subagents - which agent, model and effort for each task, how to split a milestone into packages and order them, what a brief carries, who writes the acceptance tests of a risky package, review and fix rounds, POLISH. Load it before the first Agent call of a session and before planning, briefing, reviewing or sending back a package. Not for subagents.
---

# Agent work

For the main session, the orchestrator: whoever starts subagents. A subagent has its own file in `.claude/agents/`.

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
- **Acceptance tests of a risky package.** Risky means a failure loses or corrupts a user's data, opens a security hole
  or gives a result that depends on the machine: save files and migrations, file formats, undo, export and signing,
  project trust, determinism, threads. The tests that decide whether such a package is done are written first, by a
  worker that will not implement it: usually the one that lands the shared headers and stubs, working from the spec and
  against the public API or the commands, and checking that each test fails for the right reason. The headers merge
  into the milestone branch as usual; the commit with the tests goes only on the branch the implementing worker starts
  from, because on the milestone branch it would turn every other worker's suite red. Both briefs, the implementing
  worker's and the reviewer's, name those test files. The worker adds tests of its own but never changes, skips or
  deletes those; if one is wrong it says so in its report, and the orchestrator checks it and decides. Any other
  package: the worker writes its own tests, as always.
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
