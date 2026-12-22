[Back to the index](../README.md)

# Commands: fs

## `fs.delete` (modifies state)

Delete a file or folder from the project.

Capabilities: read, writeProject

Folders need recursive=true. factoria.json and ENGINE_FEEDBACK.json cannot be deleted. Not undoable unless the project is under version control. Inside .factoria/ (screenshots, saves, AI transcripts) only the scratch folder .factoria/tmp/ can be deleted, the same folder fs.write and scene.save may write to. An AI tool's configuration (.claude/, .mcp.json and the others fs.write names) cannot be deleted either. With expectedRevision (the `revision` of fs.read) a file that changed since is not deleted: stale_revision; it applies to a file, not to a folder. Example: {"path":"scripts/old.js"} or {"path":".factoria/tmp","recursive":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative path. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `recursive` | boolean | no | Delete a folder and everything in it. Default false. |
| `expectedRevision` | string | no | The `revision` fs.read returned; the delete fails with stale_revision if the file has changed since. Files only. Absent: no check. |

## `fs.edit` (modifies state)

Replace exact text in a file (must match exactly once unless replaceAll).

Capabilities: read, writeProject

Example: {"path":"scripts/player.js","find":"speed = 300","replace":"speed = 360"}. Fails if 'find' is not found or matches several places; include more surrounding text to make it unique. Same write rule as fs.write (inside .factoria/ only .factoria/tmp/ may be edited). In a factoria.json the text is matched as fs.read shows it, with storage.encryptionSecret as "(hidden)": an edit that leaves "(hidden)" as the secret keeps the real one. With expectedRevision (the `revision` of fs.read or of the last write) the edit only happens if the file still has it, else stale_revision with the file's current first 2 KB; the result carries the new `revision`.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative file path. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `find` | string | yes | Exact text to find (whitespace-sensitive). |
| `replace` | string | yes | Replacement text (may be empty to delete). |
| `replaceAll` | boolean | no | Replace every occurrence. Default false. |
| `expectedRevision` | string | no | The `revision` fs.read or the last write returned; the edit fails with stale_revision if the file has changed since. Absent: no check. |

## `fs.list`

List files and folders in the project.

Capabilities: read

Project-relative. Hides the tools' folders (.factoria, version control) except the scratch folder .factoria/tmp. Example: {"path":"scenes","recursive":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | Folder to list (default: project root). Path the command reads. |
| `recursive` | boolean | no | Descend into subfolders. Default false. |
| `glob` | string | no | Only paths matching this glob, e.g. "**/*.js". |
| `limit` | integer | no | Maximum entries returned. Default 500. |

## `fs.read`

Read a text file (optionally a line range).

Capabilities: read

Example: {"path":"scripts/player.js","startLine":1,"endLine":80}. Binary files are refused. Set numbered=true to get line numbers for fs.edit planning. In any file called factoria.json (the project's, or one of a project inside it) the value of storage.encryptionSecret (the key that seals the game's saves) is shown as "(hidden)", here and in fs.search; fs.write of a file that says "(hidden)" keeps the real secret. The result's `revision` (16 hex characters: the sha256 of the file's bytes as stored, line endings included, of the whole file even for a line range) is what fs.write, fs.edit and fs.delete take as expectedRevision, so a change made by another chat since you read the file is not overwritten. A text file up to 1 MiB gets its `revision` here; a larger or binary one cannot be read by fs.read, so its revision comes only from the result of the fs.write or fs.edit that last changed it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative file path. Path the command reads. |
| `startLine` | integer | no | First line (1-based). Default 1. |
| `endLine` | integer | no | Last line, inclusive (default: end of file). Default 0. |
| `numbered` | boolean | no | Prefix every line with its number and a tab. Default false. |

## `fs.search`

Search text in project files (substring or regex).

Capabilities: read

Skips binary files and .factoria/.git. Example: {"query":"RigidBody2D","glob":"**/*.json"} or {"query":"onUpdate\\(","regex":true}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `query` | string | yes | Text or regular expression (ECMAScript). |
| `regex` | boolean | no | Treat query as a regular expression. Default false. |
| `caseSensitive` | boolean | no | Case-sensitive match. Default false. |
| `path` | string | no | Folder to search (default: project root). Path the command reads. |
| `glob` | string | no | Only files matching this glob, e.g. "**/*.js". |
| `limit` | integer | no | Maximum matches returned. Default 100. |

## `fs.write` (modifies state)

Create or overwrite a file (text, or binary via base64; parent folders are created; the write is atomic).

Capabilities: read, writeProject

Example: {"path":"scripts/enemy.js","content":"export default class ..."}. For binary files such as PNG sprites pass encoding="base64" and the base64 of the bytes as content (e.g. {"path":"sprites/hero.png","encoding":"base64","content":"iVBORw0KGgo..."}). For small changes to an existing file prefer fs.edit. .json files are checked for syntax and a warning is returned if invalid; run project.validate afterwards. The file is replaced atomically (a temporary file is renamed over it), so hot reload never reads a half-written file. Writing into .factoria/ is refused except .factoria/tmp/, the scratch folder for throw-away files (the same rule as scene.save). So is writing an AI tool's configuration (.claude/, .codex/, .cursor/, .gemini/, .vscode/, .mcp.json): it decides what those tools may run, so the user edits it (managed_path_denied). Every write returns the file's new `revision`. With expectedRevision (a revision from fs.read, or null for "the file must not exist yet") a file that changed since is not overwritten: stale_revision. The check and the write use the same bytes read once, under one lock that fs.edit and fs.delete share, so two calls of this process cannot both pass the check; another process (a git checkout, an editor) can still change the file between the check and the rename.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative file path. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `content` | string | yes | Full new file content (base64 text when encoding=base64). |
| `encoding` | string ["utf8","base64"] | no | "utf8" writes content as text; "base64" decodes it and writes the bytes (images, audio). Default "utf8". |
| `overwrite` | boolean | no | Allow replacing an existing file. Default true. |
| `expectedRevision` | any | no | The `revision` fs.read (or the last write) returned. A string: the write only happens if the file still has that revision, else the call fails with stale_revision and the hint holds the file's current first 2 KB. null: create-only, fails with stale_revision if the file already exists (two chats cannot both create it). Absent: no check. |

