[Back to the index](../README.md)

# Commands: data

## `data.add` (modifies state)

Not released yet (on main after 0.54.0).

Add one or more rows to a table.

Capabilities: read, writeProject

Adds the row object `row` (or the list `rows`): {column: value}, the id column included; missing cells take the column's default. They go at the end, or right after the row `after`. The table is checked as a whole before it is written: a duplicate id, a missing required cell, a value of the wrong kind or a `row` cell that points at nothing refuse the edit and the file stays as it was; a file of another kind in an `asset` cell is not refused here, data.check reports it. Result: {path, added: [ids], undo}. Example: data.add {"table":"items","row":{"id":"shield","name":"Wooden shield","price":60}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `row` | object | no | One row: {column: value}. |
| `rows` | array | no | Several rows, in order. |
| `after` | string | no | The id of the row they go after. Default: the end. |

## `data.add_column` (modifies state)

Not released yet (on main after 0.54.0).

Add a column to a table; the rows that exist take its default.

Capabilities: read, writeProject

Adds `column` (an object {name, type, ...settings} as in docs/DATA_TABLES.md, section 3) at the end of the schema, or right after the column `after`. Every existing row takes the column's default (the kind's zero without one); a `required` column with no default is refused, and the refusal lists every row that would lack it. A computed column's expression is checked against the table (unknown names with "did you mean", cycles, a result of the wrong kind). Nothing is written when anything is wrong. Result: {path, column, index, rows, undo}. Example: data.add_column {"table":"items","column":{"name":"weight","type":"number","min":0,"default":1},"after":"price"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `column` | object | yes | The new column: {name, type, ...settings}; the settings of its kind (min, max, values, table, of, expr, default, required, unique, localized, doc). |
| `after` | string | no | The column it goes after. Default: the end. |

## `data.check`

Not released yet (on main after 0.54.0).

Read the tables and list every problem, with file, JSON pointer, row, column, code, message and fix.

Capabilities: read

Checks one table (`table`: file name or path) or, without it, every *.table.json under assets/. Per file: everything parse_table finds (the format, column names and kinds, every cell against its column, duplicate ids, missing required cells, computed expressions: docs/DATA_TABLES.md, "Checks"); against the project: a `row` cell whose row is not in its table, a `row` column that names a missing table, an `asset` cell whose file is missing (error) or of another kind (error; a warning when the engine does not know the file's kind), two files with one name, two tables with one `name`. In a project with languages, a localized column's cell with no translation key (`data.<table>.<id>.<column>`) in a language other than the default one is the warning `missing-localization` (one per cell and language, the first 100 listed; `missingLocalization` counts them all). Result: {ok, files, errors: [{file, pointer, row, column, code, message, hint}], warnings: [...]}; `ok` is true when there are no errors. Read-only. Example: data.check {"table":"items"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | no | One table: its file name without .table.json, or its project path. Without it every table is checked. |

## `data.create` (modifies state)

Not released yet (on main after 0.54.0).

Make a data table file (*.table.json) with its columns and, optionally, its rows.

Capabilities: read, writeProject

Writes `path` (under assets/, ending in .table.json) in the format of docs/DATA_TABLES.md: `columns` is the schema (the first column is the `id` column), `rows` the data. Everything is checked with the game's own parser and nothing is written if it is wrong (errors name the JSON pointer, the row, the column and the fix). It refuses to replace a file unless `overwrite` is true, and a file name that another table already has. Result: {path, name, columns, rows, undo}; `undo` is {command, args} for data.restore that puts the file back (or deletes the new one). Example: data.create {"path":"assets/data/items.table.json","columns":[{"name":"id","type":"id"},{"name":"price","type":"int","min":0}],"rows":[{"id":"sword","price":120}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The new table, under assets/, e.g. "assets/data/items.table.json". Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `columns` | array | yes | The schema: column objects {name, type, ...} (docs/DATA_TABLES.md, section 3); the first is the id column. |
| `rows` | array | no | Rows as objects {column: value}. Default: none. |
| `name` | string | no | The table's name for fa.data.table("name") and `row` columns. Default: the file name without .table.json. |
| `doc` | string | no | What the table holds. |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |

## `data.export_csv` (modifies state)

Not released yet (on main after 0.54.0).

Write a table as a CSV file a spreadsheet opens.

Capabilities: read, writeProject

Writes `file` (a .csv path inside the project): the first row holds the column names, then one row per table row; a list cell is its elements joined by `|`, a bool is true or false, a color its #hex (docs/DATA_TABLES.md, section 7). Computed columns are left out unless `includeComputed` is true (then data.import_csv cannot read the file back). The file, and the one it replaces, are at most 8 MiB (the undo holds the whole text): above it the export is refused and writes nothing. The file is written with a byte-order mark and CRLF line ends, which Excel and LibreOffice expect. The table must be valid. Result: {path, file, rows, columns: [names], undo}. Example: data.export_csv {"table":"items","file":"design/items.csv"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `file` | string | yes | The CSV file to write; its name ends in .csv. An existing file is replaced (undo puts it back). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `includeComputed` | boolean | no | Also write the computed columns. Default false. |

## `data.import_csv` (modifies state)

Not released yet (on main after 0.54.0).

Fill a table from a CSV file (a spreadsheet export), replacing or merging its rows.

Capabilities: read, writeProject

Reads `file` (CSV: the first row holds column names; quotes, line breaks in cells, CRLF, a byte-order mark and the delimiters , ; and tab are understood) with the table's schema deciding every type (docs/DATA_TABLES.md, section 7); a cell that does not fit is an error with the CSV line and field. `mode` "replace" makes the CSV's rows the table's rows; "merge" updates the rows whose id is in the CSV (only the columns the CSV has; the others keep their values) and adds the new ones, keeping the rows the CSV lacks. The result is checked as a whole (unique columns, rows that point at nothing) and nothing is written if it is wrong. Result: {path, mode, added, updated, removed, rows, undo}. Example: data.import_csv {"table":"items","file":"design/items.csv","mode":"merge"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `file` | string | yes | The CSV file to read. Path the command reads. |
| `mode` | string ["replace","merge"] | yes | replace: the CSV's rows become the table's rows. merge: update by id, add new rows, keep the others. |

## `data.move_column` (modifies state)

Not released yet (on main after 0.54.0).

Change the order of the columns.

Capabilities: read, writeProject

Moves the column `column` to the position `to` (0 is the first; the id column stays there, so it is 1 or more) or right after the column `after`: give one of them. Only the order of the schema changes (the columns of the editor, the CSV and the rows of `data.get`); a computed column must stay after the computed columns it reads. Result: {path, column, index, undo}. Example: data.move_column {"table":"items","column":"weight","after":"id"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `column` | string | yes | The column to move. |
| `to` | integer | no | Its new position, counted from 0; at least 1. |
| `after` | string | no | The column it goes after. |

## `data.remove` (modifies state)

Not released yet (on main after 0.54.0).

Remove rows from a table; refused while other tables refer to them, unless forced.

Capabilities: read, writeProject

Removes the row `row` (or the list `rows`) by id. A row that a `row` cell of another table (or of the same table, in a row that stays) points at is not removed: the refusal lists every such cell, so the references can be changed first; `force` removes the rows anyway and leaves those cells pointing at nothing (data.check then lists them). The translations of the removed rows stay in the language files: `orphanKeys` lists them. Result: {path, removed: [ids], dangling: [{file, table, row, column}] (only with force), orphanKeys: [{key, languages}] (only when a language file has some), undo}. Example: data.remove {"table":"items","row":"shield"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `row` | string | no | The id of the row. |
| `rows` | array | no | The ids of several rows. |
| `force` | boolean | no | Remove even when other rows refer to them. Default false. |

## `data.remove_column` (modifies state)

Not released yet (on main after 0.54.0).

Remove a column and its cells; refused while a computed column reads it, unless forced.

Capabilities: read, writeProject

Removes the column `column` from the schema and its cell from every row. A computed column of this table or of another one (through a `row` column) that reads it makes the call refuse: the error's `data` lists them (`uses`, `count`), so they can be changed first. `force` removes it anyway when only OTHER tables read it and returns them in `broken` (data.check then reports each); a computed column of the same table that reads it still refuses, because the table would not be valid. The id column cannot be removed. The translations of a localized column stay in the language files: `orphanKeys` lists them. Result: {path, column, broken: [{file, table, column}] (only with force), orphanKeys: [{key, languages}], undo}. Example: data.remove_column {"table":"items","column":"weight"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `column` | string | yes | The column to remove. |
| `force` | boolean | no | Remove even when computed columns of other tables read it. Default false. |

## `data.rename_column` (modifies state)

Not released yet (on main after 0.54.0).

Rename a column and everything that reads it: rows, expressions and translations.

Capabilities: read, writeProject

Renames the column `column` to `to`: the schema, the cell of every row, the computed columns of this table whose expression names it and the expressions of OTHER tables that reach it through a `row` column (`weapon.damage` where `weapon` points at this table), and, for a localized column, the keys `data.<table>.<id>.<column>` of every language file of the project. All files are checked before the first is written and none is written when one fails (a language file that already has a key at the new name refuses). The id column can be renamed; it stays the id column. Result: {path, from, to, updated: [files], expressions, localizationKeys, localeFiles, undo}. Example: data.rename_column {"table":"items","column":"price","to":"cost"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `column` | string | yes | The current name. |
| `to` | string | yes | The new name: letters, digits and `_`, starting with a letter or `_`; not used by another column. |

## `data.rename_row` (modifies state)

Not released yet (on main after 0.54.0).

Change a row's id and every reference to it in the project's tables.

Capabilities: read, writeProject

Renames the row `row` to `to`: its id cell, and every `row` cell (also inside list cells) of any table that points at it, the table's own included, are rewritten in the same call; all of the files are checked before the first is written, and none is written when one fails. The localization keys `data.<table>.<id>.<column>` of its localized columns move in every locales/<language>.json of the project in the same write (a language file that already has the new key refuses the rename). Scripts that name the id are not changed: project.graph shows what is left. Result: {path, from, to, updated: [files], references, localizationKeys, localeFiles, undo}. Example: data.rename_row {"table":"items","row":"sword","to":"iron_sword"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `row` | string | yes | The current id. |
| `to` | string | yes | The new id: letters, digits, `_` and `-`; not used by another row. |

## `data.restore` (modifies state)

Not released yet (on main after 0.54.0).

Put table and CSV files back to whole texts, or delete them: the undo and redo of the data.* edits.

Capabilities: read, writeProject

Every command that writes a table or a CSV returns `undo` = {command: "data.restore", args: {files: [{path, text}]}}; calling it writes each `text` (the whole previous file, at most 8 MiB; it is not checked, the file may have had errors) or, when `text` is null, deletes the file (the undo of creating one). Only *.table.json, *.csv and the locales/<language>.json of the languages factoria.json lists are accepted. All of the files are written, or none (a failure puts the already written ones back). Its own result carries the `undo` that goes forward again (redo). Example: data.restore {"files":[{"path":"assets/data/items.table.json","text":null}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `files` | array | yes | [{path, text}]: text is the whole file, or null to delete it. Up to 100. |

## `data.set` (modifies state)

Not released yet (on main after 0.54.0).

Set cells of a table: one cell, or a batch of them.

Capabilities: read, writeProject

Gives the cell at (`row` id, `column`) the `value`, or sets many with `cells`: [{row, column, value}, ...] (not together with row/column/value). `value` is in the column's own kind (a number for `int`, a list for `list`...); null clears the cell, so it takes the column's default again. A computed column cannot be written. The table is checked as a whole before it is written and the file stays as it was when anything is wrong. `table` is the table's file name ("items") or its path. A file of another kind in an `asset` cell is not refused here: data.check reports it. Result: {path, changed, undo}. Example: data.set {"table":"items","row":"sword","column":"price","value":150}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `row` | string | no | The row's id. |
| `column` | string | no | The column's name. |
| `value` | any | no | The new value, in the column's kind; null clears the cell. |
| `cells` | array | no | A batch: [{row, column, value}, ...]; up to 5000. |

## `data.set_column` (modifies state)

Not released yet (on main after 0.54.0).

Change a column's settings: type, range, enum values, default, doc, unique, localized...

Capabilities: read, writeProject

`spec` holds the settings to change; the others stay (a null value removes a setting). `name` is not one of them: data.rename_column renames. When `type` changes, only the name, `doc`, `required`, `unique` and `localized` (text only) carry over: write the settings of the new kind in `spec`. It is refused while a cell does not fit the new settings (a value out of the new range, an enum value that is no longer listed, a text in a column that became a number): the error's `data` has `cells`, one {row, pointer, column, why} per cell (up to 100) and `count`. With `convert` true the cells that convert without loss are converted first (a number to text, an int to a number, a number to an int when it is whole, text to an enum when the value is listed) and the rest still refuse. The id column keeps its type. Computed columns of other tables that read this one are not re-evaluated here: data.check does. A localized column that stops being localized (or text) leaves its translations in the language files: `orphanKeys` lists them. Result: {path, column, converted, orphanKeys, undo}. Example: data.set_column {"table":"items","column":"price","spec":{"type":"number","max":9999},"convert":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `column` | string | yes | The column's name. |
| `spec` | object | yes | The settings to change: type, min, max, values, assetType, table, of, expr, result, default, required, unique, localized, doc. null removes one. |
| `convert` | boolean | no | Convert the cells that convert without loss to the new type. Default false. |

