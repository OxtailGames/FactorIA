# What making a game with AI costs

Making a game with an AI costs tokens, and tokens cost money or plan quota. This guide says what a whole game cost in a
real run (measured, not guessed), what makes a run cheap or dear, how to put a ceiling on it and where to see what was
spent. Model prices are the ones FactorIA carries (**as of 2026-12-22**, the table in [AI_PROVIDERS.md](AI_PROVIDERS.md#costs)) and
asset prices are in section 4 ("Asset generation", looked up 2026-11-06); they change, so your provider's invoice is what counts.

## 1. What costs money

**LLM tokens.** Every step the AI takes (read a file, edit a scene, run a test) is one request to the model. A request is
billed in four kinds of tokens:

| Kind | What it is | Sonnet 5.5 price per 1M |
|---|---|---|
| input | new text the model reads this step | $2 |
| output | what the model writes (text, tool calls, thinking) | $10 |
| cache write | the context stored so the next step can reuse it | $2.50 (5-minute cache); $4 (1-hour cache) |
| cache read | the stored context read again | $0.10 |

(Opus 5.5 is $4 input / $20 output / $0.20 cache read; Haiku 5.5 is $0.10 / $0.50 / $0.01 up to 100,000
input tokens and five times as much above. A cache write costs 1.25 times
the input price for a 5-minute cache and twice the input price for a 1-hour cache; Claude Code writes the 1-hour kind, and
the live estimate prices each kind as the message reports it (`cache_creation.ephemeral_1h_input_tokens`). A model the
table does not list counts at the highest listed price, marked as an estimate ([AI_PROVIDERS.md](AI_PROVIDERS.md#costs)).)

You pay for tokens in one of two ways:

- **Per token (API key).** The provider bills each request. FactorIA's built-in agent (`anthropic`, `openai`, ...) counts
  the tokens and estimates the cost as it goes, so it can stop at a limit you set (section 4).
- **A subscription plan (Claude Code, Codex).** You pay the plan, not the tokens. The plan allows a number of tokens per
  5-hour window and per week; when a window is full you wait for it to reset. The cost shown is an estimate at API prices,
  useful to compare runs, not a bill. Plan limits are shared by every chat and every program that uses the plan.

**Asset generation.** Pictures, sounds, music, voices and 3D models made by an asset provider are billed per call by that
provider, not in tokens. FactorIA carries a price table for the built-in asset providers (`assetPricing`, with the day it
was looked up and where it is published), puts an **estimate** in every result, refuses a call that would pass the limits
`limits.maxAssetCostUsd` and asks you before an expensive one: see "Asset generation" in section 4. `limits.maxCostUsd` covers
model tokens only. The `fake` provider costs nothing: build the whole flow with it, look at the first real result, and only
then generate a batch.

## 2. What a game cost

These numbers come from building **Lantern Keep**, a complete 2D platformer with menus, saves, achievements,
accessibility options, store setup and two extra languages (its project is yours to read if you got it with
`project.create {example: "lantern-keep"}`). Six Sonnet 5.5 workers built it, one package each, on 2026-10-19. What the
numbers are:

- A **Claude Code subscription run**: each worker followed the game's generated `AGENTS.md` and read `factoria docs`.
  Nothing was billed per token; the dollar figures price the same tokens at the API rates above, for comparison.
- The six workers only. The orchestrator that planned and reviewed them is not included.
- The workers also built and tested the engine checkout (the game lived inside it), and that part is in these numbers. A
  game maker working in an installed project spends a bit less than this.
- A "step" is one request to the model (one assistant message in the transcript).

| Package | Steps | Minutes | Average context per step | Cache read | Cache write | Output (est.) | Cost at API rates |
|---|---|---|---|---|---|---|---|
| P1 core game, English and Spanish, menu kit | 105 | 34 | 244k | 25.2M | 398k | 55k | $4.06 |
| P2 save slots, level select | 37 | 12 | 96k | 3.4M | 129k | 25k | $0.91 |
| P3 achievements, stats, leaderboards, shop | 65 | 22 | 133k | 8.4M | 199k | 37k | $1.71 |
| P4 accessibility and assist options | 79 | 22 | 131k | 10.1M | 191k | 32k | $1.81 |
| P5 shipping setup | 83 | 16 | 135k | 11.0M | 205k | 27k | $1.88 |
| P6 German and Arabic, final pass | 97 | 23 | 165k | 15.8M | 267k | 46k | $2.70 |
| **Total** | **466** | | | **73.9M** | **1.39M** | **222k** | **$13.07** |

P2 to P5 ran at the same time, so the wall-clock time of the whole game was about 90 minutes.

What the table says:

- **A whole finished game cost about $13 at API rates, in 466 steps** (the token counts of the runs at today's Sonnet 5.5
  prices). About 56% of that is cache reads ($7.39), 27% cache writes ($3.47) and 17% output (about $2.22); fresh input is
  nothing. The AI mostly *reads*.
- **Output is an estimate, and the totals are a floor.** Claude Code's transcripts do not record the final output
  count of a step (they keep the count from the start of the stream, a few tokens) and do not store thinking at all,
  although thinking is billed as output. So output is estimated from what the model wrote (tool calls and text) at 3.75
  characters per token (3.5 to 4 moves the total by about $0.1) and thinking is not counted. The real figure is higher.
- **A step costs about $0.02 to $0.04 (est.)**, and a package $1 to $4 (37 to 105 steps). The first package, which makes
  the game from nothing, costs the most because its context grows to a quarter of a million tokens.
- **Prompts were long**: P1 averaged 244k per step and P6 165k. Sonnet has one price for any size (Haiku 5.5 does not: above
  100,000 input tokens it costs five times as much). With the uncounted thinking, treat the figures as a floor for API
  billing and as a size comparison for plans.
- Per kind of task (from these six packages, and from simple arithmetic on them, not a promise): a **new feature that
  touches one system** (saves, a shop, accessibility options) is 40 to 80 steps and $1 to $2; **a whole new game core**
  is about 100 steps and $4; a **small fix** that needs a look, one edit and one test run is a handful of steps, a few cents
  to a few tens of cents (steps x context x $0.10 per million, plus one cache write). A level or a content-only change
  falls in between and depends on how much the AI must read first.

The jam-sized examples (`sky-hopper`, `neon-swarm`, `gem-roller`, `block-push`) were built by sessions whose transcripts
could not be told apart from the rest with confidence, so there is no second data point yet.

**How this was measured, to repeat it.** Claude Code keeps every session as a `.jsonl` file under
`~/.claude/projects/<project folder>/`, and subagent runs under `<session>/subagents/agent-*.jsonl`. Each assistant line
has `message.usage` (`input_tokens`, `output_tokens`, `cache_read_input_tokens`, `cache_creation_input_tokens`) and
`message.model`. Find the file whose first user message names the package, count each distinct `message.id` once (a message
can be written several times while it streams), sum the three input fields (`input_tokens` and the two cache fields), and price them with `builtin_pricing` in
`tools/ai/src/types.cpp` (`input x in + output x out + cache read x read + cache write x write`, per million tokens). `output_tokens` there is not
the final count, so estimate output instead: add the characters of every `text` block and of every `tool_use` `input`
(as JSON) and `thinking` block in those lines (each line counted once, by `uuid`), and divide by 3.75. Thinking blocks
are empty in these files, so thinking is missing from the result.

## 3. What drives the cost

**Context size times number of steps.** Each step sends the whole conversation again. The cache makes that 20 times cheaper
than new input ($0.10 against $2 per million for Sonnet 5.5) but it is not free, and it is where almost all the money goes. A task
that takes twice the steps in a context twice as large costs four times as much.

- **Long chats.** A chat that has been going for hours carries everything said so far in every step. Open a new chat tab for
  a new task (AI panel, [EDITOR.md](EDITOR.md)); the project files are the memory, not the chat. The built-in agent does not
  trim its history ([AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_AGENT.md#conversations-and-resume)).
- **Compaction.** `maxContextTokens` on a role (at least 100000, **AI > Roles...** in the editor, the role's **context**) caps how
  much conversation a session keeps: past it, the earlier turns become a summary and each step reads less. It works with
  Claude Code and the Anthropic API ([AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_CONFIG.md#roles)).
- **Screenshots.** A picture is tokens too. FactorIA scales big pictures to 1568 px on the long side, which is what the
  model looks at anyway ([EDITOR.md](EDITOR.md)). Take a screenshot where you need to see something, not after every edit.
- **Roles.** Your messages go to the orchestrator (Opus, the dearest model). It plans and reviews, and hands the work to
  the worker (Sonnet, half the price of Opus) and small edits to the fast role (Haiku, a fortieth of Opus). Let it delegate: do not pick `--role orchestrator` for work a worker can do. `--no-delegate` turns that off, so only
  use it when you want everything done by one model.
- **Effort.** `effort` (`low` to `max`, per role) is how much the model thinks, and thinking is output at $10 per million.
  The defaults are `medium` for the worker and `xhigh` for the orchestrator.
- **Tool definitions.** Every step also carries the definitions of the tools the model may call. Offering every command in
  full is about 870 KB, around 230k tokens, on every step before any conversation (measured on the 372 commands of the test registry of the 0.19.0 engine, 2026-11-09;
  the agent reaches about 385 and the number grows with each version): that alone is far more than a short task reads. The built-in agent now sends the commands it needs most in full and lists the rest in one line each (see below).
  Claude Code defers tools by itself.
- **Clear tasks.** "Add a coin counter on screen" costs less than "make it better": a vague task makes the AI read and try
  more before it acts. Point it at the files and the doc to use (`factoria docs read finishing`).

### The tool list: a fixed prefix of about 70 KB instead of 330 KB

The built-in agent (API providers) sends the core commands, the tool groups of its role and two helper tools in full, and
lists every other command as a line of the system prompt that the model describes (`tool_describe`) and calls (`tool_call`)
when it needs it ([AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_AGENT.md#tool-groups-and-the-catalog) has the mechanism and the reasons). The tool
list and the catalog do not change while the conversation goes on, so the provider's prompt cache keeps working: the first
step writes the prefix once, every later step reads it back at the cache price.

Measured with a scripted provider (no model, no money) on the real command registry, by the test
`tool catalog: a scripted task on the real registry...` in `tools/cli/tests/tool_catalog_test.cpp`; run it to get the
numbers of your version (`fa_test_cli -tc="*catalog*"` prints them). The figures below are an example, taken on
2026-11-09 with the 0.19.0 engine, and they move with every command added. The task is five tool steps and an answer:
`fs_list`, `project_validate`, `scene_list_entities`, then `ui.state`, a command that is not a core tool (through
`tool_describe` and `tool_call`; one direct call when every tool is in full). Sizes are what the request carries, in
bytes, and tokens are bytes divided by 3.75 (an estimate, not a provider count):

| First step of the task | System prompt | Tool definitions | Conversation | Total |
|---|---|---|---|---|
| Every command in full (372 tools, the test registry) | 4.0 KB (1.1k tokens) | 847.3 KB (231.4k tokens) | 0.03 KB | **851.4 KB (232.5k tokens)** |
| Core commands + catalog (41 tools, the catalog is about 37 KB of the system prompt) | 40.7 KB (11.1k tokens) | 59.0 KB (16.1k tokens) | 0.03 KB | **99.7 KB (27.2k tokens)** |

That is 88% less on every step. Over the whole task, the catalog run takes six steps (one more: the describe) and sends
about 608 KB (166k tokens) against about 4 261 KB (1 164k tokens) with every tool in full: 86% less. Both figures count a
request's size before caching, so they say how much is read, not what it costs: read from the cache, the large prefix is cheap, which is why the
saving in dollars is smaller than the saving in tokens. What it does change is the size of the prefix that is written to the
cache once (at 1.25 times the input price on Anthropic) and the room left in the context window.

**A real paid run was not done for these numbers.** They come from the request sizes of a scripted task; what a real model
spends also depends on how many `tool_describe` steps it takes (describe several commands in one call; the system prompt
tells it to) and on whether it picks the right command from a line of text. If you see an agent describe the same command
twice or call the wrong one, tell it in `ENGINE_FEEDBACK.json`: the one-line summaries are the catalog's weak point.

To see it in your own project: the Context bar's tooltip in the editor's AI panel splits the last call into system prompt (and
catalog), tool definitions and conversation; `factoria call ai.session_timeline` returns the same per step and for the run in
`context`; `factoria call ai.tool_plan '{"role":"artist"}'` shows what a role would send. A role that always needs a
category in full says so in `ai.json`: `"roles": {"worker": {"toolGroups": ["anim"]}}`; `["all"]` brings back the old
behaviour (every command in full on every step).

### Topic guides as skills: a shorter system prompt

The guides for exporting, publishing, shaders, 3D physics, tile levels, the menu kit and the rest, and the craft guides of the
artist and audio roles, used to be part of the system prompt (or of the project's `AGENTS.md`) on every step. They are now
[skills](SKILLS.md): the prompt has one line per skill and the model reads the full guide only when the task needs it
(`skills_read`), so the cost is paid once, in the step that reads it, not in every step of every chat.

System prompt of each role, in bytes of text (without the tool catalog and without the task), before and after. The "after"
counts the one-line skill list a built-in agent gets; Claude Code lists skills itself, so its prompt is the shorter of the two:

| Role | Before | After |
|---|---|---|
| orchestrator | 5 553 | 4 647 |
| orchestrator, artist and audio roles switched off (it does the art and audio itself) | 7 596 | 5 504 |
| worker | 3 890 | 2 982 |
| fast | 1 887 | 1 887 |
| artist | 5 122 | 3 048 |
| audio | 4 921 | 2 669 |
| artCritic, reviewer | 3 919, 4 039 | the same (they are offered no skill) |

The `AGENTS.md` that `factoria new` writes into a project went from 17.7 KB to about 12 KB, and the AI agents read it at the
start of every session. Divide bytes by 3.75 for a token estimate. These are sizes of text, measured with the real prompt
builder; they say how much is sent, not what it costs (the prompt is cached, see above). A step that reads a skill adds that
skill's `SKILL.md` to the conversation, once.

### Savers that learn from your runs

Three more savers of the built-in agent (switches in Settings > AI > Token savers, `savers` in `ai.json`; [AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_EXTENSIONS.md#token-savers)):
a loop guard that answers a command failing the same way three times with a short redirect instead of more model steps (its
optional judge costs one short call per redirect, counted in the run), tool groups your project's runs keep loading, proposed
for loading up front only when you accept, and project facts proposed for `AGENTS.md`. They are not measured on a paid run: the
guard and the proposals are tested with a scripted provider.

### Efficiency feedback: telling the engine where the steps went

The savers above work on one project's runs. What an engine fix would save in every game (a topic guide, an example, an option on a
command) is reported instead: `factoria ai retrospective` measures the waste in your transcripts, files at most three entries of
`kind: "efficiency"` that pass the gate and costs one short call of the fast role (shown in the result). The thresholds, what is refused
(a different model or limit is your setting, not the engine's) and how the numbers are measured:
[ENGINE_FEEDBACK.md](ENGINE_FEEDBACK.md#efficiency-feedback) and [AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_EXTENSIONS.md#retrospective).

### TokenEconomizer with Claude Code: measured

[TokenEconomizer](https://github.com/microsoft/TokenEconomizer) is a Claude Code plugin with similar savers for Claude Code
itself: a loop guard, a deny list of the tools a repository never uses, and learned facts injected at session start. FactorIA
can load it as an extension plugin (Settings > AI > Extensions, [AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_EXTENSIONS.md#extensions)). We measured it on
six paid runs (2026-11-01, engine 0.11.0): the same task on a fresh copy of Sky Hopper (a double-jump feather pickup: a new
prefab, a legend letter, a placement in level 1 and three tests), `factoria ai run --role worker --no-delegate` with Claude
Code and Sonnet at medium effort, three runs with the plugin and three without, alternated, the project reset to the same
commit between runs. `inheritUserPlugins` was off in both arms, so nothing else of the user's Claude Code setup was loaded,
and the plugin kept its state in a folder of its own (`TOKENECONOMIZER_HOME`). Every run finished and left the tests green.

| Run | With the plugin: cost, steps | Without: cost, steps |
|---|---|---|
| 1 | $0.64, 39 | $0.43, 35 |
| 2 | $0.38, 31 | $0.33, 24 |
| 3 | $0.25, 19 | $0.31, 28 |
| Total | $1.27 | $1.08 |

The difference is noise, not the plugin: its own report after the three runs says it injected no fact (they are off by
default), proposed no tool for the deny list (it waits for more sessions of evidence) and redirected no loop (none happened),
with 0 tokens of overhead. Over three runs it neither saved nor cost anything measurable; what it learns needs many sessions
of the same repository, so judge it on your own projects over weeks with `/tokeneconomizer:status`, not on a short trial. Run
to run, the same task varied by a factor of 2.5 in cost in each arm, so compare averages of several runs, never one.

## 4. How to cap it

Put limits in your user-level `ai.json` (`~/.factoria/ai.json`, on Windows `%APPDATA%\factoria\ai.json`):

```json
{ "limits": { "maxTurns": 40, "maxCostUsd": 5, "maxTotalTokens": 20000000 } }
```

| Limit | Meaning | Default |
|---|---|---|
| `maxTurns` | model requests per role in one run | 40 |
| `maxCostUsd` | estimated dollars for the whole run, delegated work included (0 = unlimited) | 0 |
| `maxTotalTokens` | tokens of all kinds for the whole run, cache reads included (0 = unlimited) | 0 |
| `maxConcurrentRuns` | how many chats of the editor's AI panel can run at the same time (1 to 8); each run has its own `maxTurns`, `maxCostUsd` and `maxTotalTokens`, so the spending adds up across the runs, and the plan limits (Session, Week) are shared | 3 |
| `folderLocks` | a chat's run takes the lock of the folder of each project file it writes, and another run that writes in a folder a live run holds is refused (not a cost limit; [EDITOR_ASSISTANT.md](editor/EDITOR_ASSISTANT.md#several-chats-at-once)); `false` = no locks | `true` |
| `stuckAfterSeconds` | the editor's AI panel warns after this many seconds without any sign of activity from the agent (not a cost limit: it never stops anything, see [EDITOR.md](EDITOR.md)); 0 = never warn | 180 |

On the command line, `factoria ai run "<task>" --max-turns 20 --max-cost 2` overrides the first two for that run. The
command `ai.run` takes `maxTurns` and `maxCostUsd` too. There is no flag for `maxTotalTokens`: it is only in `ai.json`.
Count it with the cache: P1 above used 25.6M tokens.

**When a limit is reached** the agent stops before its next request (a request already sent finishes). The run ends with
an error that says which limit and how to raise it (`Stopped after 40 turns`, or `Cost budget reached ($5.012000 >= $5.000000)`),
and its stop reason is `max_turns` or `budget`. Nothing is undone: the edits already made stay in the project. Split the
task or raise the limit and ask again; in the editor, a follow-up message continues the same conversation.

These limits belong to FactorIA's built-in agent (API providers). **Claude Code and Codex run their own loop**, so FactorIA
does not enforce `maxTurns`, `maxCostUsd` or `maxTotalTokens` on them. With a subscription the ceiling is the plan: the
5-hour and weekly windows. The editor shows how full they are, and you can always press Stop.

Asset providers have their own limits and their own question (below); `maxCostUsd` does not count them.

### Asset generation

An asset call (`assets.generate_image`, `_sprite_sheet`, `assets.directions_from_image`, `_sound`, `_music`, `_voice`, `_model`, `image.inpaint`,
`image.generate_layer`, the Image panel's Inpaint selection and Generate layer) can cost real money. Before the provider is
called FactorIA does three things, in this order, and the call is made only if all three allow it:

1. **It estimates the price** from the provider's `assetPricing` table (below). The result of every call carries
   `estimatedCostUsd` and `costIsEstimate: true`, and a `cost` object with the basis (`4 x 1024x1024 auto at $0.167`), what the
   run and the project have spent so far, and when the prices were looked up. It is an **estimate**: the provider's own bill
   decides, a plan's credits can change it, and a call that fails after the provider answered is still billed. The `fake`
   provider and your own programs (`asset-command`, a local server) cost 0 and never ask.
2. **It checks the limits** (`limits.maxAssetCostUsd`, below). A call that would pass one is refused with an error that says
   which limit, what is spent, what this call would add and how to raise it. Nothing was sent.
3. **It asks you** when the estimate is above `limits.askAboveUsd` (default $0.50), when the price is unknown, or when this call
   **together with the calls since your last yes that were not asked about** is above it: a batch of ten $0.10 pictures costs
   what one $1.00 call costs, and is asked about the same way (the question comes with the call that takes the total over the
   limit, and says what came before it). Below that it just goes on.

`assets.generate_image` with `count` (2 to 4 candidates for one asset, [ASSETS.md](ASSETS.md), "Candidates for one asset") is ONE
call for these three steps: the estimate is the price of all the candidates (`plan.count` and `estimatedCostUsd` of the batch), the
limits are checked against that total and there is one question for the batch, all before the first picture is asked for. When the
provider fails part way, what was made is counted, the estimate of the rest is given back, and the error names the candidate files
that were written.

`assets.directions_from_image` is ONE call for these steps too: one request per direction, the estimate is their total, and there is
one question for all of them. A direction made by mirroring (`mirrorMissing`) costs nothing; `dryRun` shows the estimate and calls no
provider. When the provider fails for some directions, the ones that were made are counted and the rest of the estimate is given back.

```json
{ "limits": { "askAboveUsd": 0.5, "maxAssetCostUsd": { "perRun": 5, "perDay": 20 } } }
```

| Limit | Meaning | Default |
|---|---|---|
| `limits.maxAssetCostUsd.perRun` | estimated dollars of asset calls in one agent run (a chat's run in the editor; the whole process for the CLI and MCP; 0 = no limit) | 0 |
| `limits.maxAssetCostUsd.perDay` | estimated dollars of asset calls of this project today, counted across every editor, terminal and agent (0 = no limit) | 0 |
| `limits.askAboveUsd` | a call estimated above this, or whose total with the unasked calls since your last yes is, waits for your yes; 0 asks before every paid call | 0.50 |

They go in `ai.json` or in a project's `.factoria/ai/settings.json` ([AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_CONFIG.md#per-project)), and
in the editor in **Settings > AI > Assets > Spending limits**. With a per-run or per-day limit set and a price the table does not
know, the call is refused (FactorIA cannot count what it cannot price): set the price in `assetPricing` or call a provider
that has one.

**The day total.** The per-day total is a file in your user folder (`asset-spend.json` next to `ai.json`), changed under the same
cross-process lock as your other FactorIA files, so a second editor or a terminal counts into the same total and one project's
spending never counts against another's. A day is the local calendar day. If the lock cannot be taken (another program keeps it
busy), the call is refused when a per-day limit is set (nothing is counted, and the error says so) and goes ahead with a
warning in its result when there is none. A call that fails gives its estimate back, on the day it was counted (a call that
runs past midnight does not leave a hole in the next day). A refund that cannot be written (the lock is busy) is reported in
the warnings of the next asset call that goes ahead (a call that is refused, or that answers `needsApproval`, does not use up the
notice; the one after it carries it) and in the log (the editor's Console, the terminal's stderr): the total then keeps the money
until you edit `asset-spend.json`. In the editor a refund warning of an Image panel call also lands in the Console; the panel's own
status line shows the warnings only of a call that made its picture. The file is read with a few quick retries (another program may be replacing it); one that has another shape
than this version writes (a hand edit) is reported with the JSON pointer of the problem and is never overwritten.

**Who says yes.** The card exists only in the editor, and only for the runs the editor started itself: its AI Assistant chats, the
CLI agents it launches (they reach FactorIA through the editor's own MCP endpoint) and the Image panel's **Make it**. A command run
from a terminal (`factoria call`), a script, or an MCP client that started its own `factoria mcp` does not see a card even if an
editor is open on the same project: it gets the `needsApproval` answer below, and the editor's day total counts its spending anyway.

- **In the editor** a paid call that needs your yes puts a card under the chat's messages: what is going to be made, how many,
  with which provider, the estimate and when the prices were looked up. **Approve** makes this one, **Approve all for this run**
  stops the questions for the rest of this chat's run (the limits still hold), **Cancel** declines it: the assistant is told
  you said no and carries on without it. The assistant waits meanwhile; the editor does not. The chat's tab shows `?`, a
  card in another chat's tab raises a toast, and the "may be stuck" warning stays quiet while a card waits. The buttons are the
  first thing on the card, so a long prompt or a narrow panel never hides them (the text below them scrolls). **Approve** also
  starts the count of unasked small calls again. The **Stop** button of the run ends the wait as `cancelled` (the assistant is
  told you stopped it, not that you said no) and the card goes. In the editor the assistant's `approved` argument is **ignored**:
  only your click on the card says yes, so an AI cannot answer for you. The Image panel's popup shows the estimate (worked out in
  the background) and **Make it** is your approval; it asks the same limits and the same day total, and counts into a run of its own
  (`perRun` applies to the Image panel's calls of the open project, not to the chats' runs or to the CLI's).
- **From the CLI, MCP or a script** the command does not make the call: it returns `{"needsApproval": true, "plan": {...}}`
  (`command`, `what`, `count`, `provider`, `model`, `estimatedCostUsd`, `basis`, `prompt`, `priceChecked`). An AI must tell its
  user what will be made, how many, with which provider and the estimate, and **ask**. Only after the user says yes does it call
  again with the same arguments and `approved: true`. An AI never sets `approved: true` on its own and never raises a limit; the
  user changes limits in the settings. `approved` counts only here, where nobody else can be asked (no editor card): the editor
  ignores it. Calls that name no run (the CLI, an MCP client outside the editor) add up **per process**: a CLI command is one
  run, and an MCP server that stays up counts everything it did since it started (the unasked total, and `perRun`) until a yes
  with `approved: true` starts the unasked count again. A CLI agent (Claude Code, Codex) or another MCP client that waits for
  you in the editor can hit its own tool-call timeout (often 60 to 120 seconds): the card stays, and if you approve it later the
  picture is still made and written, but the agent has already been told the call was abandoned. Answer the card soon, or ask
  again after answering.

`dryRun: true` on `image.inpaint` and `image.generate_layer` returns the estimate and sends nothing.

#### Prices

The built-in providers ship these figures (US dollars, an estimate, **looked up on 2026-11-06**). The pricing pages change:
the date and the page are in every result (`cost.priceChecked`, `cost.priceSource`) and in `ai.providers`, and a figure that is
the engine's own derivation says so (`priceUnverified`).

| Provider | Kind | Price | Where it comes from |
|---|---|---|---|
| `openai` | image (`gpt-image-1`) | 1024x1024: $0.011 low, $0.042 medium, $0.167 high; 1024x1536 and 1536x1024: $0.016, $0.063, $0.25. Quality `auto` is priced as `high`: the provider chooses, and the estimate must not be low | the model page, https://developers.openai.com/api/docs/models/gpt-image-1 |
| `openai` | voice (`gpt-4o-mini-tts`) | $0.015 per 1000 characters | **Unverified**: the model is billed per token; $0.015 is OpenAI's rule of thumb for a minute of speech, about 1000 characters |
| `elevenlabs` | voice | $0.08 per 1000 characters (Multilingual v2; Flash and Turbo cost less) | https://elevenlabs.io/pricing/api. **Unverified**: read off a summary of the page, not confirmed by hand |
| `elevenlabs` | sound effects | $0.12 per minute of audio | the same page; **unverified** |
| `elevenlabs` | music | $0.15 per minute of audio | the same page; **unverified** |
| `meshy` | 3D model | $0.40 per model | **Unverified**: a text-to-3D preview is 20 API credits on meshy-6 and the latest model, and Meshy does not publish a price per credit; $0.02 is the Pro plan's, https://docs.meshy.ai/en/api/pricing |

The `openai` image figures belong to `gpt-image-1` (`assetPricing.model`). A picture made with any other model (`model` in the
call, or the model ai.json routes to) is priced with the same figures and marked `priceUnverified`, with a note naming both models:
the engine did not read that model's price list. What the table does not cover: OpenAI's newer image models are billed per token and its page has no per-picture table for them,
so route images to one of them with your own price (below); the figures above are for the model FactorIA defaults to, and we
could not confirm that OpenAI still serves it (a report says it is retired from 2026-10-23, after this table was written: if
the provider answers that the model does not exist, route to a current one). Sizes the providers draw are fixed (1024x1024,
1536x1024, 1024x1536), whatever size the file ends up. A sound or music call that leaves the length to the provider is priced at
10 s and 60 s. Your own plan, free credits and discounts are not known to FactorIA.

**Your own prices.** `assetPricing` on an asset provider in your `ai.json` replaces the built-in one (a provider you define
needs one to be priced; without it its price is unknown: the call asks the user, and a per-run or per-day limit refuses it):

```json
{ "providers": { "openai": { "assetPricing": {
    "image": { "1024x1024": { "low": 0.02, "high": 0.19 } },
    "voicePer1000Chars": 0.015, "soundPerSecond": 0.002, "musicPerSecond": 0.0025, "model3d": 0.5,
    "checked": "2026-11-06", "source": "https://example.com/my-price-list" } } } }
```

`image` is a price for any size (`"image": 0.04`) or a table by size and quality; the sizes are the ones the provider draws.
`checked` and `source` are shown on the card and in the results. `model` names the image model the figures were read for; a picture
made with another model is marked unverified. `unverified` lists the kinds (`image`, `voice`, `sound`, `music`, `model3d`)
whose figure you did not confirm.

## 5. How to see what you spent

- **In the editor**, the usage lines above the AI transcript: **Session (5h)** and **Week** (plan windows, with the time
  they reset), **Context** (tokens in the window now), **Tokens** (in / out / cache) and **API cost est.** of the chat
  ([EDITOR.md](EDITOR.md), [AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_AGENT.md#usage-display)); hover **Context** to see where the last call's
  context went (system prompt, tool definitions, conversation; estimated). The plan windows are the provider's and sit above
  the chat tabs; the rest belongs to the chat. The dollars are what the same tokens would cost on the pay-per-token API:
  with a subscription (Claude Code / Codex sign-in) none of it is charged on top of the plan, and plan percentages are
  what the provider reports.
- **While it runs**, Tokens and Cost in the editor grow with every model call, including a delegated worker's, instead of
  jumping at the end. Until the CLI's own total arrives the cost is the engine's estimate (price table or the provider's
  `pricing`); the CLI's figure replaces it when the agent finishes. The plan windows (Session, Week) are reported by Claude
  Code once per message, so they update when the next message starts. The limits of section 4 are checked against these live
  numbers: a Claude Code or Codex run is stopped when it crosses them (`"stopReason": "budget"`), not after the fact.
- **On the command line**, `factoria ai run` ends with a line such as `--- done: end_turn, 41 turns, 1830000 tokens, ~$0.55`. With `--json` each event carries `costUsd`.
- **In the transcripts**, one file per run in `<project>/.factoria/ai/sessions/<time>-<role>.jsonl` (a delegated worker has
  its own, `<time>-worker-1.jsonl`). The built-in agent writes one line per model request with `"kind": "assistant"`, a
  `usage` object (`inputTokens`, `outputTokens`, `cacheCreationTokens`, `cacheReadTokens`) and `costUsd`. Claude Code and Codex
  transcripts only hold the text and tool calls (`"kind": "usage"` lines carry no numbers); for those, use the editor's
  display. The same line has `context`: the estimated split of that request into system prompt, tool definitions and
  conversation (bytes and tokens), and `ai.session_timeline` sums it up per step.

An AI (or a script) adds up a project's built-in agent runs like this:

```python
import glob, json
tokens = cost = 0
for path in glob.glob(".factoria/ai/sessions/*.jsonl"):
    for line in open(path, encoding="utf8"):
        row = json.loads(line)
        if row.get("kind") == "assistant":
            tokens += sum(row["usage"].values())
            cost += row["costUsd"]
print(tokens, "tokens, about", round(cost, 2), "dollars")
```

Run it after a session, or ask the AI to run it and report. For API providers outside the engine's price table, add
`"pricing"` to the provider in `ai.json` or `costUsd` stays 0 and only token limits apply
([AI_PROVIDERS.md](AI_PROVIDERS.md#costs)).

## Measuring what a game costs an AI with no context

The numbers above come from our own long sessions. To see what the engine costs a game AI that knows nothing about it, run the
measure by hand (**it spends quota of the CLI you run**: a run of Claude Code with `sonnet` was about 4 minutes and $0.64 at API
rates in the table below, more when the AI struggles; it is capped at 400 model turns and 90 minutes):

```bash
scripts/agent-cost.sh --cli claude --model sonnet                  # engine: ~/FactorIA; result: feedback/agent-cost/<version>-claude.json
scripts/agent-cost.sh --factoria /path/to/engine/folder --workdir /tmp/run1   # another engine, a folder you keep
scripts/agent-cost.sh --report-only /tmp/run1 --reporter build/dev/tools/cli/factoria   # report an earlier run again
```

The script creates an empty folder outside the repository (`game/` inside it is the AI's working directory), starts the CLI there
with a clean environment (`env -i`: a PATH of the throw-away `bin/` plus the system essentials, and `ANTHROPIC_API_KEY` or
`CLAUDE_CODE_OAUTH_TOKEN` when you have set one; no other variables of yours) and, for Claude Code, only the project's settings
(no user plugins, skills or MCP servers). It gives the CLI the fixed brief
(`BRIEF_ID` `platformer-3-levels-v1`, the text is in the script) and records the whole transcript (`transcript.jsonl` in the
folder, next to `game/`). Then it runs `play.auto` on the final game and calls `factoria call agent.cost`. Only `claude` is wired
in; another CLI needs an entry in `run_cli`.

What the measured AI may do, exactly:

- Claude Code runs with `--permission-mode acceptEdits` (never `bypassPermissions`). Its file tools write inside the work folder
  only and are refused for any path outside it, including reads of your home (`~/.zshrc`, `~/.ssh`). Checked by hand on this
  machine with only `Bash(factoria version:*)` allowed: a write inside the folder worked; a write outside, a read of `~/.zshrc`
  and `ls ~/.ssh` were all denied. Re-check it after a CLI upgrade.
- Shell commands (first line of defence, an allow-list; `scripts/agent-cost.sh --print-policy` prints every rule): the
  subcommands `factoria new`, `templates`, `run`, `screenshot`, `test`, `validate`, `commands`, `api`, `docs`, `version` and
  `help`, and `factoria call` only as `factoria call <command>` with the command name right after `call` (no flag, no quote
  before it: so no `--batch`, `--json`, `-p`, `--project`), for the offline families a game developer needs: `scene.*`,
  `tilemap.*`, `ui.*`, `game.*`, `play.*`, `physics.*`, `prefab.*`, `script.*`, `input.*`, `render.*`, `load.*`, `nav.*`,
  `feel.*`, `vfx.*`, `i18n.*`, `perf.*`, `anim.*`, `shader.*`, `material.*`, `docs.*`, `api.*`, `project.info`,
  `project.validate`, `project.test`, `project.templates`, `checkpoint.list`, `checkpoint.diff`, `checkpoint.create`,
  `skills.list` and `skills.read`. There is no `ls`, `cat`, `cp`... entry: the AI uses its file tools (Claude Code lets its
  read-only shell commands run inside the work folder).
- Paths: no `factoria` subcommand may get an absolute path, a `~` path or a `..` path, on the command line, inside a JSON
  argument or after an `@` (`factoria new /tmp/x`, `screenshot ../a.png`, `call game.screenshot '{"path":"/tmp/a.png"}'` are
  denied), because those commands write where they are told. The deny globs are an approximation of the CLI's matcher, so the
  script also audits the transcript after the run and lists any `factoria` command that carried such a path.
- Deny rules (defence in depth; a deny wins over an allow): `factoria setup`, `feedback`, `ai`, `editor`, `export`, `mcp`,
  `dap`, `hooks`, `session`, and `factoria call` with a leading flag or quote, with `--batch` or `--project` anywhere, or with
  `setup*`, `feedback*`, `ai*` (`ai.run` would start another agent outside the budget cap), `engine*` (updates), `update*`,
  `self_update*`, `publish*`, `ios_sim*`, `skills.new`, `platform*`, `project.export`, `project.create`, `assets*`, `image*`,
  `model*`, `music*`, `audio*`, `fs*`, `storage*` and `sign*` (providers and the network).
  `scripts/agent-cost-policy-check.sh` checks both lists against the bypasses a review found (`call --batch`, `call --json
  feedback.share`, `call "feedback.share"`, `call -p . ...`, `ai.run`, `engine.update_status`, `skills.new`) and against the
  commands the AI needs, and the path cases above; it spends nothing (ctest `agent_cost_policy`). It matches the rules as shell globs, which approximates Claude
  Code's matcher, so it is a check of the lists, not of the CLI.
- The second line, behind both lists: the throw-away `HOME` and the engine copy (next point). Even a command that got through
  could not change your installed engine or your `~/.factoria`, but it could still reach the network from the copy, which is
  why the first line is an allow-list.
- The `factoria` the AI runs is a wrapper over a COPY of the engine made in the work folder, with a throw-away `HOME`, so no
  command can change your installed engine, your `~/.factoria` or your settings.
- The CLI's own `HOME`: with `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` set (or `--isolated-home`) the CLI runs with a
  throw-away `HOME` and `CLAUDE_CONFIG_DIR` too, so your global `CLAUDE.md` and memory cannot load into the run. Without a token
  it logs in from your real `HOME`, so it keeps it: the script prints a warning, and the result says in its `notes` (and
  `homeIsolated` in the input) that the run may carry your global instructions. The init line of the transcript lists the MCP
  servers and plugins the CLI loaded; the script warns if it is not empty. Whether `--setting-sources project` leaves out
  `~/.claude/CLAUDE.md` in the version you use was not checked (it takes a model call): compare a run with `--isolated-home`.
  `--bare` is not used because it needs an API key. `claude --version` is recorded as `cliVersion`.
- Caps: `--max-turns` (400), `--max-usd` (5, the CLI's own `--max-budget-usd`), `--max-seconds` (5400) and `--final-seconds`
  (600, the `play.auto` that checks the finished game, which runs the AI's own code). The wall-clock cap is a watchdog that kills
  the CLI's whole process group (TERM, then KILL after 5 s) and it is recorded as the exit status. Ctrl-C (or a TERM) sent to the
  script stops the CLI's group the same way, because the CLI runs in its own group and would not get the signal otherwise.
  `scripts/agent-cost-selftest.sh` (ctest `agent_cost_script`) proves it with a fake CLI that starts a child and sleeps, and
  also the clean environment, the throw-away `HOME`, the wrapper in a folder whose path holds a quote, the final cap and the
  outside-path audit; it spends nothing. A real terminal Ctrl-C (SIGINT) is not in the test, only TERM.

What the result (`factoria.agent-cost/1`) says:

- `total`: model messages (`steps`, one per assistant message), tool calls, minutes, tokens processed (input + cache + output) and
  the cost at API rates; `cliTurns` is the CLI's own turn count. `tokens` is the CLI's own total from the `result` line of the
  transcript; `stepTokens` is the sum over the assistant lines, whose output counts are partial, so it is lower. The tokens of
  `firstPlayable` are a sum of the step ones too, a lower bound.
- `firstPlayable`: the first `factoria call play.auto` whose answer ended `"won"` and lists at least three distinct `phases`
  (the brief asks for three levels), with the step, tool calls, minutes and tokens up to it. `play.auto` names a phase by the scene
  that was loaded (a new one each time the scene changes) or by a `game.phase` mark, so a game that moves between levels by loading
  scenes shows one phase per level; a game that swaps levels inside one scene shows one phase unless it calls `game.phase`. The
  check is therefore a proxy, not proof. A phase named like a menu, title, credits, game over or win screen is not a level, and the
  `ended` of `play.auto` is trusted only as far as the AI's own autoplay is (a note says so). `finalGame` carries `levelPhases`
  and `endedWhy` too. `reached: false` means no `play.auto` of the run met it (`playAutoCalls` says how many it
  ran). `finalGame` is the same check on the finished game, run by the script (`phases`, `ended`, `scriptErrors`).
- `engineErrors`: failed `factoria` calls, by error code (`none` when the failure gave no code, e.g. a `factoria info` that
  crashed), with the first ones; a failed `factoria test`, `factoria validate` or `factoria run` counts only with a code (their
  failures are the game's tests, files and scripts, not the engine). `notCaught`: outputs of `factoria run`, `play.auto`, `factoria test` and the game logs that show a script error
  (`script error`, `Uncaught`, `TypeError`...) while a `factoria test` had passed; a doc or a file the AI read that quotes one
  does not count. The result also has `cliVersion` (`claude --version`).

Latest numbers (`brief` `platformer-3-levels-v1`, engine 0.21.0, Claude Code 2.1.318, `sonnet`, 2026-11-11, the "before" of M100):

| | steps | tool calls | minutes | tokens processed | cost at API rates |
|---|---|---|---|---|---|
| whole run | 39 | 55 | 3.6 | 2,098,048 (21,221 written) | $0.64 |
| to the first playable build | none: the AI never ran `play.auto` | | | | |

(The tokens are the sum over the steps, as the report counted them then. The CLI's own `result` line says 2,118,333 for the
same run, which is what `total.tokens` shows since M100 polish; `feedback/agent-cost/0.21.0-claude.json` predates `stepTokens`
and `cliVersion` and was not re-run, because that costs quota.)

The AI started from the `2d-platformer` template, wrote two more level scenes and a goal prefab, and its 13 tests passed, but it
never ran `play.auto`. The script's own `play.auto` of the final game ended "won" with ONE phase (`scenes/main.scene.json`). The
three scenes exist and `player.js` loads the next one when the player touches the goal, and the tests prove it by moving the player
onto each goal; but the template's bot stops at x=2464, before the goal at x=2480, and a bot that ran right stayed in level 1 for 120 s.
So the game is NOT shown playable from level 1 to 3 on foot. No engine error met, none missed. Telling "third level reached" apart from
"first level won" without the one-phase proxy would need the brief to ask for a `game.phase` call per level: that is a new `BRIEF_ID`
and a new run, not done yet.
One run is one sample: the same brief gives different numbers on another day.

## Short version

- A finished game of Lantern Keep's size was about 470 steps and $13 at API rates (a floor), with Sonnet workers; most of it is
  re-reading context.
- Keep chats short, one task per tab; let the orchestrator delegate; screenshots only where needed.
- Set `limits.maxCostUsd` and `maxTurns` for API runs, and watch Session and Week for subscription runs.
- After a long run, `factoria ai retrospective` files what an engine fix would save in every game ([ENGINE_FEEDBACK.md](ENGINE_FEEDBACK.md#efficiency-feedback)).
- Generate assets with `fake` first; each real asset call is billed by its provider.
