[Back to the index](../README.md)

# Commands: ai

## `agent.cost`

Since 0.22.0.

Read the transcript of one AI CLI run that made a game (scripts/agent-cost.sh): steps and tokens to the first playable build, engine errors met and missed.

Capabilities: read

Reads `transcript` (the lines of `claude -p --output-format stream-json --verbose`) and returns {format, cli, model, brief, factoriaVersion, exitStatus, elapsedSeconds, cliVersion, total {steps, toolCalls, minutes, tokens, stepTokens, costUsd, inputTokens, outputTokens, cacheWriteTokens, cacheReadTokens, stopReason, cliTurns}, firstPlayable {reached, playAutoCalls, firstPlayAutoStep, step, toolCalls, minutes, tokens}, finalGame {reachedLastLevel, phases, levelPhases, ended, endedWhy, scriptErrors}, engineErrors {count, byCode, first[]}, notCaught {count, items[]}, notes[]}. A step is one model message. Reading a transcript costs nothing; recording one with scripts/agent-cost.sh spends real AI quota (docs/AI_COSTS.md): run it only when the user asks. Example: {"transcript":"/tmp/agent-cost.x/transcript.jsonl","finalPlay":"/tmp/agent-cost.x/final-play.json","cli":"claude","model":"sonnet"}.

total.tokens is input + cache + output of the CLI's own result line (stepTokens and firstPlayable.tokens add up the per-step counts, whose output tokens are partial: a lower bound). firstPlayable is the first `factoria call play.auto` whose answer ended "won" after at least `levels` (default 3) phases that are not named like a menu, title, credits or end screen, the scenes it loaded (named by their path) and the game.phase marks it made (what play.auto records; levels loaded inside one scene show only if the game calls game.phase, so a correct game can be missed; "won" is said by the game's own autoplay script, which the AI may have written, so endedWhy is kept); finalGame reads `finalPlay`, the answer of play.auto on the finished game. engineErrors are failed `factoria` calls (a test run, `factoria validate` or `factoria run` only when it gave a code), by error code, or under "none" when the failure gave no code; notCaught are outputs of `factoria run`, `play.auto`, a test run or game.logs that show a script error (script error, uncaught, TypeError...) while a `factoria test` had passed (docs or scene reads that quote the words do not count). `cliVersion` and `homeIsolated` (false: the CLI ran with the real HOME, so the user's CLAUDE.md and memory may have loaded; the report says so in notes) record how the run was made.

| Argument | Type | Required | Description |
|---|---|---|---|
| `transcript` | string | yes | Absolute path of the stream-json transcript (at most 64 MB). |
| `finalPlay` | string | no | Absolute path of a file with the answer of play.auto on the final game. |
| `cli` | string | no |  Default "claude". |
| `model` | string | no |  |
| `brief` | string | no | The id of the brief the run was given. |
| `factoriaVersion` | string | no |  |
| `cliVersion` | string | no | `claude --version` of the CLI that ran. |
| `homeIsolated` | boolean | no | true when the CLI ran with a throw-away HOME, false with the real one. |
| `exitStatus` | integer | no |  |
| `elapsedSeconds` | integer | no |  |
| `levels` | integer | no | How many levels the brief asks for. Default 3. |

## `ai.extensions`

Since 0.11.0.

Show the extensions (plugins, skills, hooks) AI runs load, per role, and what stops one from loading.

Capabilities: read

The user's "extensions" in ai.json plus the project's .factoria/extensions.json (docs/AI_PROVIDERS.md, Extensions). Returns {inheritUserPlugins, projectFile:{path, exists, hash, trusted, error}, entries:[{kind plugin|skill|hooks, name, source user|project, enabled, roles, target (the folder it resolves to), problem + fix when it cannot load, trusted for a project's plugin or hooks}], roles:{<role>:{provider, providerKind, receives:[{kind, name, source}], skipped:[{kind, name, source, reason, fix}], notes, userPluginsOff, projectSettingsSkipped}}, claudeSettings:{files:[{path, exists, needsTrust, grants (what in the file runs a program or widens what the AI may do: hooks, enabledPlugins, statusLine, env, permissions.allow, defaultMode...)}], needsTrust, trusted, loadedByClaudeCode, message + fix when a file needs trust and the project is not trusted: Claude Code then runs without them}, denyRules:[{file, rule, tool, fix}] (rules in the project's .claude/settings*.json that remove FactorIA's own tools from Claude Code), scope}. Example: {"role":"worker"}

Claude Code uses plugins, skills and hooks; Codex uses skills only; a generic CLI uses plugins and hooks when its argv has {plugin_dirs} / {settings}; the API providers (anthropic, openai-compatible) use skills and hooks in FactorIA's own loop, not plugins. A plugin or hook that comes from a project loads only after the USER trusts the project in the editor (AI settings > Extensions); no command can grant that. Read-only.

| Argument | Type | Required | Description |
|---|---|---|---|
| `role` | string | no | Only this role (orchestrator, worker, fast, artist, audio, artCritic, reviewer). Omit for all. |

## `ai.hooks`

Since 0.11.0.

List the hooks (programs and JavaScript modules run on events) and the recent runs of every hook.

Capabilities: read

The "hooks" entries of `extensions` in ai.json and the project's .factoria/extensions.json (docs/HOOKS.md). Returns {entries:[{name, source user|project, enabled, roles, runsProgram, trusted (a project's entry that starts a program), events:{<Event>:[{matcher, handlers:[{type command|js|http|prompt|agent, target (the command, the module or the url), timeout?, runsHere}]}]}, problem + fix when it cannot be used}], events (the events FactorIA runs: SessionStart, UserPromptSubmit, PreToolUse, PostToolUse, PostToolUseFailure, Stop, SessionEnd, and beforeCommand / afterCommand around every command of the registry; a call refused with capability_denied is not hooked), defaultTimeoutSeconds, notRun (handlers only Claude Code runs), recentRuns:[{event, matched, extension, source, type, target, startedMs, ms, exitCode, timedOut, failed, error, decision, reason, output, stderr}] (this process's last runs, newest last)}. Read-only. Example: {"recent":20}

| Argument | Type | Required | Description |
|---|---|---|---|
| `role` | string | no | Only the entries this role loads (orchestrator, worker, fast, artist, audio, artCritic, reviewer). Omit for all. |
| `recent` | integer | no | How many recent runs to include. Default 50. |

## `ai.hooks_test` (modifies state)

Since 0.11.0.

Run the configured hooks of one event with a sample input and show what they decide.

Capabilities: read, network, process, spend

Try a hook before relying on it: runs the handlers configured for `event` whose matcher fits `match` with `input` as the event's JSON (the common fields session_id, cwd, hook_event_name... are added), exactly as the AI loop or the registry would. The handlers REALLY run (a program does what it does). Returns {event, matched, groups, outcome:{blocked, reason, blockedBy, stop, stopReason, context, feedback, systemMessages, allowed, updatedInput?, failed, runs:[{...exitCode, ms, decision, reason, output, stderr, failed, error}]}, skipped, note?}. `match` is what the matcher is compared with: the tool name (PreToolUse, PostToolUse, PostToolUseFailure), the command name (beforeCommand, afterCommand), the source of SessionStart or the reason of SessionEnd. A project's hooks that start a program run only after the user trusts the project in the editor. Example: {"event":"PreToolUse","match":"scene_spawn","input":{"tool_name":"scene_spawn","tool_input":{"name":"Coin"}}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `event` | string | yes | SessionStart, UserPromptSubmit, PreToolUse, PostToolUse, PostToolUseFailure, Stop, SessionEnd, beforeCommand or afterCommand. |
| `match` | string | no | What the matcher is compared with (tool name, command name, source). Omit for events without a matcher. Default "". |
| `input` | object | no | The event's own fields, e.g. {tool_name, tool_input} for PreToolUse, {command, args} for beforeCommand, {prompt} for UserPromptSubmit. Default {}. |
| `role` | string | no | Whose entries count for the AI events (the engine's command events use every role's). Default "orchestrator". |

## `ai.memory`

Since 0.53.0.

List the project memory: the facts, decisions and preferences the AI keeps about this project.

Capabilities: read

The AI keeps short entries about THIS project between chats in .factoria/ai/memory.json (gitignored; docs/AI_PROVIDERS_EXTENSIONS.md, Project memory). The newest entries are in the system prompt of the editor AI; this lists them all. Returns {entries:[{id, kind fact|decision|preference, text, links:[id], source user|ai|savers, created, lastSeen}], count, total}, newest lastSeen first. With deleted:true it lists the entries that were deleted lately (the last 200, newest deletion first) instead, each with deletedAt and reason; ai.memory_set {restore:id} brings one back. A memory file that cannot be read is an error with the JSON pointer of the problem; this command only reads and leaves the file where it is (the next ai.memory_set moves it aside as memory.json.broken and starts empty). Read-only. Example: {"kind":"decision","query":"palette","limit":10}

| Argument | Type | Required | Description |
|---|---|---|---|
| `kind` | string ["fact","decision","preference"] | no | Only entries of this kind. |
| `query` | string | no | Only entries whose text contains this (case-insensitive). |
| `limit` | integer | no | At most this many entries (default: all). |
| `deleted` | boolean | no | List the deleted entries (what ai.memory_set restore can bring back) instead of the live ones. Default false. |

## `ai.memory_consolidate` (modifies state)

Since 0.53.0.

Tidy the project memory: merge duplicates, drop facts about things that are gone, link related entries.

Capabilities: read, writeProject, network, process, spend

One pass over .factoria/ai/memory.json. Rules, no model: entries of the same kind and source with the same text, or one inside the other as whole words, are merged (the older id stays; what a merge removes or rewrites is kept as deleted "merged into mem-N", restorable); a FACT that names a project file or command that is gone is dropped (skipped, with a note, when there is no factoria.json or most files are missing); entries naming the same file, command or `entity` are linked. With model:true (default) and an AI role, a text model also proposes merges and links, checked against the store (an invented or unseen id, or removing a user entry, is ignored and listed in `ignored`; a user's text never changes). The five newest old files are kept (memory.json.bak, .bak.1 ...). dryRun:true writes nothing. It also runs by itself every `memory.consolidateEveryRuns` finished runs (rules only unless `memory.consolidateWithModel`); agents do not get it (tokens). Returns {dryRun, changed, backup, merged, dropped, linked, ignored, notes, counts, modelUsed, modelNote, model, summary}. Example: {"dryRun":true}. Details: docs/ai-providers/AI_PROVIDERS_EXTENSIONS.md, "Consolidating the memory".

| Argument | Type | Required | Description |
|---|---|---|---|
| `dryRun` | boolean | no | Only report what would change: no file is written, no backup. Default false. |
| `model` | boolean | no | Also ask a text model for merges and links when an AI role can be reached. false: the rules only (free). Default true. |

## `ai.memory_delete` (modifies state)

Since 0.53.0.

Delete an entry of the project memory (and the links to it); it can be restored.

Capabilities: read, writeProject

Removes the entry `id` from .factoria/ai/memory.json and the links other entries had to it. The entry is kept in the file's list of deleted entries (the last 200): ai.memory with deleted:true lists them and ai.memory_set {restore:id} brings one back. An unknown id is an error with a did-you-mean. Returns {id, deleted, restorable}. Example: {"id":"mem-3"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | The entry's id, as ai.memory shows it. |

## `ai.memory_set` (modifies state)

Since 0.53.0.

Remember a fact, decision or preference about this project, edit an entry of the memory, or restore a deleted one.

Capabilities: read, writeProject

Adds an entry to the project memory (.factoria/ai/memory.json), or edits the one with `id`. Use it when the user states a decision or a preference that later chats should know ("always use the pixel font"), one short statement per entry. Text inside <private>...</private> (any letter case, spaces allowed inside the brackets) is cut out before anything is stored; a text that is only private stores nothing (stored:false). At most 1000 bytes of text and 500 entries. `links` are ids of related entries; an unknown id is an error with a did-you-mean. An edit WITHOUT `links` keeps the entry's links; `links:[]` clears them. `source` says who spoke: when an AI calls this command (an agent session, the editor's MCP endpoint, a CLI agent) the stored source is always `ai`, whatever is passed; `user` is only kept when the user's own call (the editor's Memory page, `factoria call`) passes it. `restore:id` brings back an entry that ai.memory_delete or the consolidation removed (ai.memory with deleted:true lists them); it needs no other field and the links other entries had to it do not come back. Returns {stored, id, created, privateRemoved, entry, note}. Example: {"kind":"preference","text":"Menus use the pixel font at 16 px"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | no | Edit this entry (an id from ai.memory). Leave out to add a new one. |
| `kind` | string ["fact","decision","preference"] | no | fact: true about the project; decision: the user chose it; preference: how the user likes things done. Required unless restore is given. |
| `text` | string | no | The statement, at most 1000 bytes. <private>...</private> spans are removed. Required unless restore is given. |
| `links` | array | no | Ids of related entries. Left out on an edit: the links stay. []: no links. |
| `source` | string ["user","ai"] | no | Who said it (default ai; an edit keeps the entry's source). An AI caller always gets ai. |
| `restore` | string | no | The id of a deleted entry to bring back (ai.memory with deleted:true lists them). No other field is used. |

## `ai.models` (modifies state)

List the models each AI provider offers (the values for roles.<role>.model).

Capabilities: read, network, process

Asks the providers themselves, so newly released models show up: Claude Code through its CLI (aliases such as opus first, then full names; no model call, no usage), the Anthropic API and OpenAI-compatible APIs through GET /models. Codex and generic CLIs cannot list their models: their entry has an error. Without `provider` it lists every provider that ai.providers reports available; one provider's failure is in its own entry (error, hint) and does not fail the call. Returns {providers:[{name, models:[{id, name, description, resolved}], error?, hint?}]}: id is the value for roles.<role>.model, name the display name (empty when the provider gives none), description one line, resolved the model an alias stands for (empty for a full name). Example: {"provider":"claude-code"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `provider` | string | no | Only this provider (a name from ai.providers). Omit for every available one. |

## `ai.plugin_install` (modifies state)

Since 0.11.0.

Install a Claude Code marketplace plugin (the user's action) and add it to ai.json extensions.

Capabilities: read, writeAnywhere, network, process

Runs the Claude Code CLI's own commands with the executable of the claude-code provider: `claude plugin marketplace add <marketplace>`, then `claude plugin install <plugin> --scope user`; a step already done (the marketplace listed by `claude plugin marketplace list`, the plugin installed for the user by `claude plugin list`; an install for one folder does not count) is skipped. Then adds a plugin entry name@marketplace to the user's ai.json "extensions" (the other keys stay), with `roles`. It installs software, so only the USER starts it (the editor's Settings > AI > Token savers > Add TokenEconomizer, or the CLI); the built-in agent and the MCP server never offer it. `preset` "tokeneconomizer" fills marketplace microsoft/TokenEconomizer, plugin tokeneconomizer@tokeneconomizer and requiresPython 3.10 (checks python3 / python before installing). `dryRun` returns what it would do. Returns {ok, dryRun, provider, command, marketplace, plugin, python:{required, command, version, ok, message}, steps:[{id marketplace|plugin|entry, command, needed, status would_run|not_needed|done|skipped|failed, detail}], entry:{name, added, present, path}, message}. Failures name the step, what the CLI said and how to fix it. Example: {"preset":"tokeneconomizer","dryRun":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `preset` | string ["tokeneconomizer"] | no | A known plugin: fills marketplace, plugin and requiresPython (your own values win). |
| `marketplace` | string | no | What `claude plugin marketplace add` takes: owner/repo of GitHub, a git URL or a path. |
| `plugin` | string | no | name@marketplace, as `claude plugin install` takes it. |
| `roles` | array | no | Roles that load the entry (default: orchestrator, worker, fast, artist, audio). |
| `name` | string | no | The entry's name in ai.json (default: the plugin's name). |
| `note` | string | no | The entry's note. |
| `requiresPython` | string | no | Minimum Python version the plugin needs, e.g. 3.10. Checked before installing. |
| `dryRun` | boolean | no | Report the commands and whether each is needed; install nothing. |

## `ai.providers`

List configured AI providers and roles, or diagnose which ones are usable (doctor).

Capabilities: read

action "list" (default) shows providers and the role mapping from ~/.factoria/ai.json. action "doctor" also checks for CLIs (claude, codex, ant) and API keys (never printed). `assets` maps each kind of asset (image, sound, music, voice, model3d) to the provider that generates it (assets.generate_* commands). The list only reads the config; the doctor starts the CLIs to ask their version, so it needs the Process capability (a read-only caller gets capability_denied). Example: {"action":"doctor"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `action` | string ["list","doctor"] | no | list or doctor. Default "list". |

## `ai.retrospective` (modifies state)

Since 0.17.0.

Look back at this project's recorded AI runs, find where they wasted steps, minutes or tokens and file at most three efficiency entries.

Capabilities: read, writeProject, network, process, spend

Efficiency feedback without writing the report by hand (docs/ENGINE_FEEDBACK.md, "Efficiency feedback"; docs/AI_PROVIDERS.md, "Retrospective"). Step 1 is mechanical, no model: it reads the transcripts of <project>/.factoria/ai/sessions and measures the usual waste (the same command failing with the same code, the same doc or file read again and again, tool results over 40 KB, five or more screenshots in a row, calls that waited a minute or more, long edit-run-check loops, commands an open ENGINE_FEEDBACK workaround already names). The same transcripts always give the same candidates and numbers. Step 2 is one short call of the fast role that picks at most three candidates a fix in the ENGINE would remove and writes each as an entry; every entry goes through the same gate as feedback.report with kind "efficiency" (threshold per fix type, the cheapest fix, dedupe by fix), and what the gate refuses comes back in `dropped` with the reason. A lesson that is true only of this game becomes a project-fact proposal instead (ai.savers shows it; ai.saver_fact accepts it). Example: {"since":"2026-11-01"}

Nothing is shared or sent: entries stay in ENGINE_FEEDBACK.json like any other. Evidence already counted by an open efficiency entry is skipped (`alreadyFiled`). It also checks the fixes of earlier entries: an efficiency entry the engine fixed (fixed-in-engine, with the version, the day and what one occurrence cost before) is compared with the same pattern in the transcripts since that day, when the engine of this build is at least the fixing version; the answer (waiting, gone, worked, partial, no_change) is returned in `fixChecks` and recorded on the entry (`fixCheck`, nothing is written with candidatesOnly), and a pattern a fix did not remove is filed again with `afterFix` set to that version. Returns {sessions:[{id, agent, steps, minutes, tokens, costUsd, estimated}], candidates:[{id, pattern, summary, count, spans, measured, maxShare, potentialSaving, suggestedFix, appliesTo, projectOnly}], alreadyFiled, fixChecks:[{entry, pattern, fixedIn, fixedAt, result, sessionsAfter, spansAfter, ratio, before, after?, text}], filed:[{candidate, id, merged, title, fixType, saving, measured}], dropped:[{candidate, code, reason}], skipped:[{id, reason}] (transcripts not read: over 64 MB, or past the 256 MB one pass reads), facts:[{candidate, id, line}], model, usage, costUsd (what the model call cost), note}. Without a model (no key, fast role off and no orchestrator) the candidates come back and `note` says why. It runs by itself after a long run when ai.json savers.retrospective is on (150 model calls or $3 by default). One runs at a time: a second call gets code busy. A Stop while it works returns code cancelled and files nothing. Spends tokens of the fast role.

| Argument | Type | Required | Description |
|---|---|---|---|
| `sessions` | array | no | Transcripts to read, by file name in .factoria/ai/sessions (20261014-153012-orchestrator, with or without .jsonl; ai.session_timeline names them). Omit for the newest 40. |
| `since` | string | no | Only transcripts that began at or after this UTC date (2026-11-01) or date and time (2026-11-01T09:30). Omit for all. |
| `candidatesOnly` | boolean | no | Only the mechanical pass: no model is asked and nothing is filed. Free and repeatable. Default false. |

## `ai.review` (modifies state)

Since 0.4.0.

Ask the art critics (kind art) or the game reviewers (kind game) for their opinion and a score (blocks until done).

Capabilities: read, writeProject, network, process, spend

Starts `count` read-only AI reviewers (1 to 5, one after the other, each with a different persona; the first is always the all-rounder, so the score of one reviewer stays comparable over time). They play the current build (REVIEW.md first), never change the project, and write a report with a score from 0 to 10 and sub-scores. Each review is saved in <project>/.factoria/ai/reviews/ and returned: {reviews:[{id, path, persona, score, subScores, summary, text, and for a pixel-art game's art critique pixelArt: {rule: {score, note}}}], averageScore, costUsd, errors}. Only a person asks for reviews: the orchestrator is told not to call this. The roles artCritic and reviewer of ~/.factoria/ai.json choose the models. Example: {"kind":"game","count":3,"focus":"the first five minutes"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `kind` | string ["art","game"] | yes | art: the art critics (role artCritic). game: the game reviewers (role reviewer). |
| `count` | integer | no | How many critics or reviewers, each with a different persona. Default 1. |
| `focus` | string | no | Something to pay special attention to (optional), e.g. "the UI" or "the boss fight". |
| `provider` | string | no | Override the role's provider. |
| `model` | string | no | Override the role's model. |
| `maxTurns` | integer | no |  |
| `maxCostUsd` | number | no | Cost limit of each review. |
| `stream` | boolean | no |  Default true. |

## `ai.review_feedback` (modifies state)

Since 0.10.0.

Check an ENGINE_FEEDBACK.json entry's `share` text before it can be shared: a real gap, about the engine, not possible yet.

Capabilities: read, writeProject, network, process, spend

Run this after feedback.report when you wrote a `share` text (the editor's Send feedback window runs it on every text it is about to send). A cheap model checks the entry against the engine's command list and documentation: (1) the gap is real, (2) it is about the engine and not about the game, (3) the engine cannot already do it. The text also goes through the automatic sanitizer, which refuses anything with names, paths or quotes from the game. On a PASS the entry is marked reviewed: true and, if the text needed it, `share` is rewritten in engine terms (components, fields, commands and API names only; nothing about the game). On a FAIL nothing is changed: you get `reasons` (which check failed and why) and `fix`, what to change (rewrite the share text, use what the engine already has, or drop `share`). The model is the "fast" role of ai.json, the cheapest one (the orchestrator when fast is off; docs/AI_PROVIDERS.md). The result is {id, pass, checks:{real, aboutEngine, notPossibleYet, sanitizer}, reasons, fix, rewritten, reviewed, share, role}. Example: {"id":"FB-0003"} It never changes the sharing mode and never sends anything.

This command never changes the sharing mode and never sends anything: only a person decides whether entries leave the machine. With `share` it reviews that text instead of the saved one and writes nothing (the answer's `share` is the text to use, `stored` is false): the editor's Send feedback window does this before it stores what it sends.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | The entry to review, e.g. FB-0003 (feedback.list shows the ids). It needs a `share` text, saved or given in `share`. |
| `share` | object | no | A share text to review instead of the saved one: {title, missing, suggestion?, workaround?}. Nothing is written to the file. |

## `ai.reviews`

Since 0.4.0.

List the saved reviews of the art critics and the game reviewers, newest first, with their scores.

Capabilities: read

Reads <project>/.factoria/ai/reviews/. Each entry has id, path, role, persona, time, engineVersion, gameVersion, score (0 to 10, null when none), subScores, summary and, for a pixel-art game's art critique, pixelArt ({rule: {score, note}}); `text` (the report) only with includeText. Use it to see how the score changes between builds. Example: {"kind":"game","limit":10}

| Argument | Type | Required | Description |
|---|---|---|---|
| `kind` | string ["art","game"] | no | Only the art critiques or only the game reviews. Omit for both. |
| `limit` | integer | no | At most this many (newest first). |
| `includeText` | boolean | no | Include each report's full text. Default false. |

## `ai.run` (modifies state)

Run an AI agent on a task in the current project (blocks until it finishes).

Capabilities: read, writeProject, network, process, spend

Uses the provider/model mapped to `role` in ~/.factoria/ai.json with this project's AI settings laid over it (the project's .factoria/ai/settings.json, once the user accepted it; ai.settings.get says what the project runs with) (default role orchestrator). CLI providers (claude-code, codex) run their own loop with the FactorIA MCP server attached; API providers run the built-in tool loop. An orchestrator that is itself a CLI agent delegates with this tool: role "worker" (code), "fast" (small edits), "artist" (all the art) or "audio" (all the sound) and a self-contained task; the result's finalText is the sub-agent's report. The roles artCritic and reviewer are refused here: only the user asks for reviews (ai.review). A role the user turned off (roles.<role>.enabled false in ai.json) is refused too (error role_off): do that work yourself. An agent started by another agent counts one level deeper (FACTORIA_AGENT_DEPTH); past limits.maxAgentDepth the call fails with delegation_too_deep. costUsd is an estimate; costNote, when present, names the models that have no listed price and were counted at the highest one of the provider, so the figure may be far above the real cost. Example: {"task":"Add a pause menu","role":"orchestrator","maxCostUsd":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `task` | string | yes | What the agent should do. |
| `role` | string ["orchestrator","worker","fast","artist","audio"] | no |  Default "orchestrator". |
| `provider` | string | no | Override the role's provider (e.g. claude-code, codex, openrouter). |
| `model` | string | no | Override the role's model. |
| `maxTurns` | integer | no |  |
| `maxCostUsd` | number | no |  |
| `stream` | boolean | no |  Default true. |

## `ai.saver_fact` (modifies state)

Since 0.11.0.

Accept or decline a proposed project fact: one line added to the project's AGENTS.md.

Capabilities: read, writeProject

A command that failed with the same error code in several runs until a later call of it worked proposes one line for AGENTS.md (ai.savers lists them with their id). Accept appends the line under "## Project facts" in the project's AGENTS.md (created when missing); `line` replaces the proposed line. Nothing is written before an accept. Decline: not proposed again. Forget: undecided again (the line is not removed from AGENTS.md). Returns {id, status, written?, file?}. Example: {"id":"scene.load:not_found","answer":"accept"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | The fact's id as ai.savers shows it: command:code. |
| `answer` | string ["accept","decline","forget"] | yes | accept (write it), decline or forget (back to undecided). |
| `line` | string | no | With accept: the line to write instead of the proposed one. |

## `ai.saver_group` (modifies state)

Since 0.11.0.

Accept or decline a proposed tool group for this project (loaded in full up front from the next run).

Capabilities: read, writeProject

The runs of a project count the commands they load from the tool catalog (ai.savers shows the counts and proposals). Accept: from the next run on, `role` loads the commands of `group` (a command category such as assets or anim) in full besides its own toolGroups, in this project only (kept in .factoria/ai/savers.json; ai.json is not changed). Decline: the group is not proposed again. Forget: undecided again. Nothing is ever denied: a command outside the loaded groups stays reachable through the catalog. Returns {role, group, status, note}. Example: {"role":"worker","group":"assets","answer":"accept"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `role` | string | yes | The role that gets the group: orchestrator, worker, fast, artist, audio, artCritic or reviewer. |
| `group` | string | yes | A command category (the part of a command name before the dot, e.g. assets). |
| `answer` | string ["accept","decline","forget"] | yes | accept, decline or forget (back to undecided). |

## `ai.savers`

Since 0.11.0.

Show the engine's token savers (loop guard, learned tool groups, project facts), what this project's runs learned and the proposals waiting for an answer.

Capabilities: read

The engine has these savers, each with a switch in ai.json "savers" and in the editor's Settings > AI > Token savers (docs/AI_PROVIDERS.md, Token savers): the loop guard, learned tool groups and project facts of the built-in agent loop (the API providers) and the retrospective after a long run (ai.retrospective). Returns {switches:{loopGuard, loopGuardJudge, learnedToolGroups, projectFacts, retrospective, retrospectiveSteps, retrospectiveCostUsd}, thresholds, projectFile:{path, exists} (.factoria/ai/savers.json), runs:{<role>:n}, groups:{<role>:{<group>:{runs, commands:{<command>:n}, status accepted|declined|""}}} (the commands the runs loaded from the tool catalog), acceptedGroups:{<role>:[group]}, facts:{<id>:{runs, status, line}}, proposals:{toolGroups:[{role, group, runs, commands, definitionBytes}], facts:[{id, command, code, runs, line}]}}. A proposal changes nothing until it is accepted with ai.saver_group or ai.saver_fact; nothing is ever denied. Read-only. Example: {}

## `ai.session_timeline`

Since 0.9.0.

Show where the time of a recorded AI session went: the long gaps and what was going on in each.

Capabilities: read

Reads one transcript of <project>/.factoria/ai/sessions/ (every event has "t", the UTC time with ms; tool_end has "ms", the duration of the tool; thinking has "ms", how long the model thought, also when its text is hidden). Returns `gaps`: each pause of at least minGapSeconds with start, end, seconds, activity (tool, thinking, model = waiting for the model, user = waiting for the user) and detail (the tool's name...), and `totals` per activity with the tools sorted by time. A session recorded before events carried times gives hasTimes false and a note. `context` splits what each model call carried (built-in agent only): per step the system prompt, the tool definitions and the conversation, in bytes and estimated tokens, plus how many commands were tools and how many only catalog lines, and the totals of the run. Example: {"minGapSeconds":60}

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | no | File name of the session (20261014-153012-orchestrator or with .jsonl) in .factoria/ai/sessions. Omit for the newest. |
| `minGapSeconds` | number | no | List only the gaps at least this long (seconds). Totals always count every gap. Default 30. |

## `ai.settings.get`

Since 0.17.0.

Show the AI settings (roles, limits, assets, savers, tool servers, extensions) with where each value comes from: this project, your defaults or the engine.

Capabilities: read

The AI settings of a project resolve key by key: the engine's defaults, then your ~/.factoria/ai.json, then the project's own file (<project>/.factoria/ai/settings.json), docs/AI_PROVIDERS.md "Per project". scope "resolved" (default) returns {scope, project (the folder, or null), values:[{pointer, value, source}], projectSettings} with the values the project runs with (JSON pointers like /roles/artist/enabled or /limits/maxTurns) and `source` "project", "you" or "default"; projectSettings is the file's state when the project has one. scope "project" returns the project file itself: {scope, project, file, exists, overrides (the raw file), applied, pendingTrust, pending:[{pointer, from, to}], invalidError}. A project file the user has not accepted on this computer (it came inside a copied project, or an AI wrote it with ai.settings.set) has no effect yet: pendingTrust is true and `pending` lists what it would change; an invalid one that is not accepted is in invalidError and has no effect either. scope "user" returns your own ai.json view: {scope, configPath, configFound, values}. Read-only; providers and keys are never part of the values. Example: {"scope":"resolved"}

In scope "user" `source` is "you" (the file sets the value, or it differs from the engine's) or "default". Scopes "resolved" and "user" also return permissionModes: [{provider, kind, pointer, mode, default, source, values:[{value, allows, dangerous}]}], what each CLI agent (claude-code, codex) may do without asking and every value it accepts with a line on what it allows (docs/AI_PROVIDERS.md "Permission mode"); only the user changes it, with ai.settings.set scope "user".

| Argument | Type | Required | Description |
|---|---|---|---|
| `scope` | string ["resolved","project","user"] | no | resolved: what this project runs with, each value with its source. project: the project's own file. user: your ai.json. Default "resolved". |

## `ai.settings.set` (modifies state)

Since 0.17.0.

Change one AI setting of this project; a project change waits for the user to accept it in the editor. Your own defaults (scope user) only the user changes.

Capabilities: read, writeProject

Writes ONE value, named by its JSON pointer as ai.settings.get lists them (/roles/artist/enabled, /roles/worker/model, /limits/maxCostUsd, /limits/maxAssetCostUsd/perRun and /limits/maxAssetCostUsd/perDay (the most that paid asset generation may spend, estimated dollars, 0 = no limit), /limits/askAboveUsd (a generation estimated above this waits for the user's yes), /savers/loopGuard, /assets/image/provider, /assetSources/images, /mcpServers/<name> true or false, /extensions/plugins/<name> true or false). scope "project" writes <project>/.factoria/ai/settings.json (only what differs from your defaults is kept). scope "user" writes the user's own ~/.factoria/ai.json defaults and is only for the user (`factoria call`): an AI agent or MCP client that asks for it gets the error user_only, and the user changes them in the editor (Settings > AI > Roles, Your defaults). `value` null removes the setting: from the project file (it goes back to your default) or from ai.json (it goes back to the engine's). Example: {"scope":"project","pointer":"/roles/artist/enabled","value":false} Do not raise the asset limits or askAboveUsd to get a generation past the guard: those are the user's decision.

/providers/<name>/permissionMode (scope "user" only, never in a project's file) is what a CLI agent may do without asking: claude-code manual, plan, dontAsk, acceptEdits, auto or bypassPermissions; codex read-only, default, workspace-write or danger-full-access. ai.settings.get lists every value with what it allows; bypassPermissions and danger-full-access remove the guard rails, so only the user picks them. A new provider for a role or asset route drops its model, effort and voice. A project can only NAME providers, tool servers and extensions that your ai.json defines, and never holds a command, address, header, environment or key: such keys, and pointers that are not settings, are refused with where they belong and a "did you mean" (errors unknown_pointer, rejected_key, invalid_setting). Do not raise the asset limits or askAboveUsd to get a generation past the guard: those are the user's decision, and a project file you write waits for the user's acceptance anyway. IMPORTANT: this command NEVER accepts a project file: setting a value never writes ai-trust.json. A project file written here is NOT applied until the user accepts it once in the editor (Settings > AI > Roles, with this project open); until then the project runs with the user's settings. Setting a value in an already accepted file makes the whole file wait for acceptance again. Removing a value (null) from an accepted file keeps it accepted (it only gets smaller; its acceptance is updated to the smaller file), and a removal that empties the file deletes it and forgets its acceptance; removing a value from a file that is not accepted leaves it waiting. The result says so: needsAcceptance true plus a hint. Returns {ok, scope, pointer, removed (true only when a value was really taken out: null for a setting the file did not hold changes nothing, says removed false and a hint that nothing changed), value (what you asked for), runsWith (what the project runs with right now, which is unchanged while its file waits), source (where runsWith comes from), file, needsAcceptance, applied, hint}; scope "user" also returns changed: [{pointer, from, to}], every setting whose value is different now (a new provider for a role also drops its model, effort and voice).

| Argument | Type | Required | Description |
|---|---|---|---|
| `scope` | string ["project","user"] | yes | project: this project's file (waits for the user's acceptance). user: the user's ai.json defaults; refused for an AI agent or MCP client (only the user changes them). |
| `pointer` | string | yes | JSON pointer of one value, like /roles/artist/enabled (ai.settings.get lists them). |
| `value` | any | yes | The new value (boolean, number, string, or an array for /assetSources/<category>). null removes the setting. |

## `ai.tool_plan`

Since 0.11.0.

Show which commands the built-in AI agent of a role gets as tools in full and which only as catalog lines.

Capabilities: read

The built-in agent (API providers) does not send every command's definition on every step: it gets the core commands (files, docs, scene, running the game, validating, scripts) and the tool groups of the role (ai.json roles.<role>.toolGroups, default: artist assets, audio assets and audio) in full, plus tool_describe and tool_call, and lists the other commands in its system prompt. Returns `tools` (name and estimated bytes of each tool sent), `catalogCommands`, the estimated `toolBytes`/`toolTokens` against `fullBytes`/`fullTokens` (every command in full), `groups` (the tool groups loaded), `notes` (a group that matches nothing, with suggestions) and `categories` (per category: commands, inCatalog, inFull). CLI agents (claude-code...) choose their own tools; this plan is what the API providers get. Example: {"role":"artist","catalog":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `role` | string | no | Role to plan for: orchestrator, worker, fast, artist, audio, artCritic, reviewer. Default "orchestrator". |
| `catalog` | boolean | no | Also list every catalog command (command, category, summary). Default false. |

## `ai.tool_servers`

Since 0.8.0.

List the external tool servers (MCP) the user configured in ai.json, and optionally test them.

Capabilities: read

The user's "mcpServers" (docs/AI_PROVIDERS.md, External tools): services such as Scenario (game art) or local programs whose tools the AI may call. Each entry has name, type (http|stdio), target (URL without its query, or program), enabled, roles (who gets it), usesKey, keySource (where the key was found, never the key), problem (what is missing, "" when ready) and note. With test:true each enabled, ready server is contacted (initialize + tools/list; no tool is called, nothing is spent) and gets `connected`, `server` (how it introduced itself), `tools` [{name, description}] or `error` + `hint`. Keys are never returned. `name` limits the call to one server. The plain list only reads the config; test:true starts programs and opens connections, so it needs the Process and Network capabilities (a read-only caller gets capability_denied). Example: {"test":true,"name":"scenario"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `test` | boolean | no | Connect to each server and list its tools. Default false. |
| `name` | string | no | Only this server (a name from the list). |

