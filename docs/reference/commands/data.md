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

## `data.check`

Not released yet (on main after 0.54.0).

Read the tables and list every problem, with file, JSON pointer, row, column, code, message and fix.

Capabilities: read

Checks one table (`table`: file name or path) or, without it, every *.table.json under assets/. Per file: everything parse_table finds (the format, column names and kinds, every cell against its column, duplicate ids, missing required cells, computed expressions: docs/DATA_TABLES.md, "Checks"); against the project: a `row` cell whose row is not in its table, a `row` column that names a missing table, an `asset` cell whose file is missing (error) or of another kind (error; a warning when the engine does not know the file's kind), two files with one name, two tables with one `name`. Result: {ok, files, errors: [{file, pointer, row, column, code, message, hint}], warnings: [...]}; `ok` is true when there are no errors. Read-only. Example: data.check {"table":"items"}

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

Writes `file` (a .csv path inside the project): the first row holds the column names, then one row per table row; a list cell is its elements joined by `|`, a bool is true or false, a color its #hex (docs/DATA_TABLES.md, section 7). Computed columns are left out unless `includeComputed` is true (then data.import_csv cannot read the file back). The file is written with a byte-order mark and CRLF line ends, which Excel and LibreOffice expect. The table must be valid. Result: {path, file, rows, columns: [names], undo}. Example: data.export_csv {"table":"items","file":"design/items.csv"}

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

## `data.remove` (modifies state)

Not released yet (on main after 0.54.0).

Remove rows from a table; refused while other tables refer to them, unless forced.

Capabilities: read, writeProject

Removes the row `row` (or the list `rows`) by id. A row that a `row` cell of another table (or of the same table, in a row that stays) points at is not removed: the refusal lists every such cell, so the references can be changed first; `force` removes the rows anyway and leaves those cells pointing at nothing (data.check then lists them). Result: {path, removed: [ids], dangling: [{file, table, row, column}] (only with force), undo}. Example: data.remove {"table":"items","row":"shield"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `row` | string | no | The id of the row. |
| `rows` | array | no | The ids of several rows. |
| `force` | boolean | no | Remove even when other rows refer to them. Default false. |

## `data.rename_row` (modifies state)

Not released yet (on main after 0.54.0).

Change a row's id and every reference to it in the project's tables.

Capabilities: read, writeProject

Renames the row `row` to `to`: its id cell, and every `row` cell (also inside list cells) of any table that points at it, the table's own included, are rewritten in the same call; all of the files are checked before the first is written, and none is written when one fails. Localization keys `data.<table>.<id>.<column>` in locales/ and scripts that name the id are not changed: data.check and project.graph show what is left. Result: {path, from, to, updated: [files], references, undo}. Example: data.rename_row {"table":"items","row":"sword","to":"iron_sword"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `table` | string | yes | The table: its file name without .table.json ("items"), or its project path. |
| `row` | string | yes | The current id. |
| `to` | string | yes | The new id: letters, digits, `_` and `-`; not used by another row. |

## `data.restore` (modifies state)

Not released yet (on main after 0.54.0).

Put table and CSV files back to whole texts, or delete them: the undo and redo of the data.* edits.

Capabilities: read, writeProject

Every command that writes a table or a CSV returns `undo` = {command: "data.restore", args: {files: [{path, text}]}}; calling it writes each `text` (the whole previous file, at most 8 MiB; it is not checked, the file may have had errors) or, when `text` is null, deletes the file (the undo of creating one). Only *.table.json and *.csv files are accepted. All of the files are written, or none (a failure puts the already written ones back). Its own result carries the `undo` that goes forward again (redo). Example: data.restore {"files":[{"path":"assets/data/items.table.json","text":null}]}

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

