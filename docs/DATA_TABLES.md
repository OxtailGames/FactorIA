# Data tables: typed game data in a file

A data table, `*.table.json`, is a spreadsheet the engine understands: items, enemies, recipes, loot, price lists, level
tuning. Each column has a type, so a `price` that is not a number, a `rarity` that is not one of the listed values or a
`drops` that points at a loot row that does not exist is an error with the row and column, found without running the
game. A script reads it with `data.table("items").get("sword")`.

This page is the format and the reference. The data model is `engine/scene/include/fa/scene/table.h`. Conditions and
computed columns use the expression language of [DIALOGUE.md](DIALOGUE.md), section 4.

The file format, sections 1 to 6, is fixed.

## 1. A first table

`assets/data/items.table.json` (tables live anywhere under `assets/`; `assets/data/` by convention):

```json
{
  "format": 1,
  "name": "items",
  "doc": "Everything the player can carry or sell.",
  "columns": [
    { "name": "id", "type": "id" },
    { "name": "name", "type": "text", "localized": true, "required": true, "doc": "Shown in the inventory." },
    { "name": "price", "type": "int", "min": 0, "max": 9999, "default": 10, "doc": "Gold coins when bought." },
    { "name": "weight", "type": "number", "min": 0, "default": 1 },
    { "name": "rarity", "type": "enum", "values": ["common", "rare", "epic"], "default": "common" },
    { "name": "stackable", "type": "bool", "default": false },
    { "name": "icon", "type": "asset", "assetType": "texture" },
    { "name": "tint", "type": "color", "default": "#ffffff" },
    { "name": "drops", "type": "list", "of": { "type": "row", "table": "loot" } },
    { "name": "sellPrice", "type": "computed", "result": "number", "expr": "round(price * 0.4)",
      "doc": "What a shop pays." }
  ],
  "rows": [
    { "id": "sword", "name": "Iron sword", "price": 120, "weight": 3.5, "rarity": "common",
      "icon": "assets/icons/sword.png" },
    { "id": "potion", "name": "Potion", "price": 25, "stackable": true, "tint": "#ff3344",
      "drops": ["glass"] }
  ]
}
```

## 2. The document

| Key | Meaning |
|---|---|
| `format` | `1`. Required: a file written by a newer engine is an error that says so. |
| `name` | The table's name, the first argument of `data.table("name")`. Default: the file's name without `.table.json`. Letters, digits, `_`; unique in the project. |
| `doc` | What the table holds. Shown by the editor and listed by `data.list`. |
| `columns` | The schema: 1 to 64 columns (section 3). The first column is the `id` column. |
| `rows` | The data: up to 20000 rows, each an object of column name to value (section 4). |

An unknown key anywhere is an error with the JSON pointer and "did you mean", so a typo (`"requierd"`) never
disappears. The canonical form is 2-space JSON in the key order above; tools write that, so a table in a repository
changes one row at a time in the diff.

## 3. Columns and their types

A column is `{"name": ..., "type": ..., ...}`. The name is letters, digits and `_`, starting with a letter or `_`, and
unique in the table (case-sensitive). Every column may have `doc` (what it means; AIs and the editor read it).

| `type` | Holds | Settings |
|---|---|---|
| `id` | Text: the row's name. Exactly one column, the first. Unique. Letters, digits, `_` and `-` (no `.`: it separates the parts of a localization key, so `a` + column `name` can never collide with an id `a.name`). | none |
| `text` | Any text, up to 4000 bytes. | `localized` (true: read through the locale, section 6) |
| `int` | A whole number (a JSON number with no fraction) from -9007199254740992 to 9007199254740992 (2^53: expressions and scripts read numbers as doubles, so beyond it a value would change). `min`, `max` and `default` obey the same limit. | `min`, `max` |
| `number` | A finite number. | `min`, `max` |
| `bool` | `true` or `false`. | |
| `enum` | One of `values` (1 to 64 texts), stored as that text. | `values` |
| `color` | `"#rrggbb"` or `"#rrggbbaa"`, stored in lower case. | |
| `asset` | The project path of a file of kind `assetType` (`texture`, `audio`, `mesh`, `scene`, `prefab`, `material`, `font`, `script`, `dialogue`, `table`, or `any`). Checked to exist by the project check. | `assetType` |
| `row` | The id of a row of another table: `row of table X`. | `table` (the other table's name; the same table is allowed) |
| `list` | An array of 0 to 256 values of one kind. | `of`: a column kind (`{"type": "text"}`, `{"type": "row", "table": "loot"}`, an enum with its `values`, ...), never a `list` or a `computed` |
| `computed` | Not stored: the value of an expression over the row, evaluated when read. | `expr`, `result` (`number`, `text` or `bool`) |

Settings every stored column has:

- `required`: true means a row must give a value, and a missing cell is an error. Default false.
- `default`: the value of a missing cell. Without one, a missing cell is the kind's zero: `0`, `""`, `false`, the first
  enum value, `[]`, `"#ffffff"`, `""` for an `asset`. A `row` column has no zero: it is required or its default is
  `""`, which means "no row" and is accepted; a row column with neither is a schema error. Only the `id` column cannot have a default.
- `unique`: no two rows have the same value in this column (the `id` column always is).

A cell of the wrong type is never converted: `"10"` in an `int` column is an error that says `expected a whole number`
and gives the pointer (`/rows/3/price`), the row id and the column.

### Computed columns

```json
{ "name": "sellPrice", "type": "computed", "result": "number", "expr": "round(price * 0.4)" },
{ "name": "label", "type": "computed", "result": "text", "expr": "name + \" (\" + str(price) + \")\"" },
{ "name": "affordable", "type": "computed", "result": "bool", "expr": "price <= 100" },
{ "name": "ammoDamage", "type": "computed", "result": "number", "expr": "weapon.ammo.damage * 2" }
```

An expression reads the other columns of its row by name (`price`), including other computed columns that are declared
before it (a column that refers to itself or to a later one is an error that names the cycle). The result must be of the
kind `result` says. No column can be named `and`, `or`, `not`, `true` or `false` (they are words of the language, so an expression could not read it). A dotted name follows `row` columns: `weapon.damage` is the `damage` of the row of the table that
the `weapon` column points to (up to 8 levels). A `list` column is not readable in an expression. The functions are
those of the expression language (`round`, `min`, `clamp`, `contains`, ...); there is no random and no clock, so a table
gives the same numbers everywhere. A failure at read time (a division by zero, a `row` that points nowhere) is an error
that names the table, the row and the column.

## 4. Rows

```json
{ "id": "sword", "name": "Iron sword", "price": 120, "drops": ["glass"] }
```

A row is an object of column name to value. It must have the `id`. Keys that are not columns are errors ("did you
mean"); a computed column cannot be written. Missing cells take the default (section 3). Row ids are unique in the
table (an error names both rows). The order of the rows is kept and is the order of `ids()` and `rows()`.

## 5. Reading a table in the game

A script reads a table with the `data` API of `"factoria"`, and everything else (the CLI, MCP, the editor console) with the
commands `data.list`, `data.get` and `data.query`, which the script API calls. The player has them: a shipped game reads
its tables the same way. They only read; tables are written with the authoring commands (section 9).

```js
import { data } from "factoria";

const items = data.table("items");          // a handle; throws, listing the tables, when the name is wrong
items.get("sword");                          // { id: "sword", name: "Iron sword", price: 120, sellPrice: 48, ... } or null
items.has("sword");                          // true
items.ids();                                 // ["sword", "potion"]
items.rows();                                // every row, in file order
items.count;                                 // 2
items.find("rarity", "rare");                // the first row whose column equals the value, or null
items.where("price > 50 and rarity != 'common'");  // rows matching an expression over the columns
items.query({ where: "price > 50", sort: "-price", limit: 3 });  // filter, sort (a column, a list; "-" = descending), cut
items.column("price");                       // every value of one column, in row order
data.get("items", "sword", "price");         // one cell: 120 (without the column: the row)
data.tables();                               // [{ name, path, doc, rows, columns: [{ name, type }] }, ...]
```

Rows are plain objects `{column: value}` in column order, computed columns already evaluated. A `row` column holds the
referenced row's id: `data.table("loot").get(item.drops[0])` follows it. A `list` column is an array, a `color` a text like
`"#ff3344"`. In the typings a row is `DataRow` (an object with any column) until the project has the table: you write no types yourself.
`factoria api --dts --project .` (and `factoria validate --fix-types`,
and a new project) appends a `DataTableRows` entry for every table of the project to `types/factoria.d.ts`: a column is
`string`, `number`, `boolean`, the union of an enum's values (`"common" | "rare"`) or an array for a list, and a computed column has its
result type; the table's and the columns' `doc` become JSDoc. Tables are sorted by name; a file that does not parse, or a second
table with a name that is taken, is left out with a `// skipped:` comment. Regenerate after a table's columns change. Declaring the same
table again in a `.d.ts` of your own (`declare module "factoria" { interface DataTableRows { items: ... } }`, what a game had to write before) is an error
(TS2717, two types for one name): delete that declaration. `get` answers `null` for a row that does not exist; a table, column or row that is named wrongly anywhere else
throws with the names that exist and a "did you mean". Every call reads the table as it is now, so keep ids, not rows,
across frames. `rows()`, `find`, `where`, `column` and `count` send the whole table (or every match) through the command: in
code that runs every frame use `get(id)` or `query({ where, limit })`, which send only what they ask for. `find` compares
the text of the file (like `where` and `sort`), so a localized cell is matched in the default language. The commands, for the same reads:

| Command | Arguments | Answer |
|---|---|---|
| `data.list` | `table?` | without `table`: `{tables: [{name, path, doc, rows, columns}], count}` (a table that cannot be read has an `error` instead of rows); with it: `{table, ids, count}` |
| `data.get` | `table`, `row`, `column?`, `raw?`, `orNull?` | `{table, row: {...}}`, or with `column` `{table, row, column, value}` |
| `data.query` | `table`, `where?`, `sort?`, `limit?`, `raw?` | `{table, rows: [...], count, matched}`: `matched` counts the rows before `limit` |

The tables are named by their file: `items` is `assets/**/items.table.json` (anywhere under `assets/`), or by the `name` inside
the file. Two files with the same name are an error that names both paths. `where` is an expression over the row's columns
(the language of [DIALOGUE.md](DIALOGUE.md), section 4): computed columns and `weapon.damage` through a `row` column
work, a list column does not. A column name that is wrong in `where` or `sort` is an error with "did you mean" before any
row is read. `sort` orders numbers by value, text alphabetically (of the file's text, not a translation) and an `enum` column
in the order its values are declared; several columns break ties in the order given, and rows that tie keep the file's order.

A table that does not read (a bad cell, a wrong `format`) answers every command with its file, JSON pointer, row and
column, and the game log has the same lines.

### Hot reload

While the game runs with hot reload on (`factoria run`, the editor's Play), a `*.table.json` that changes on disk, appears
or goes away is read again as soon as the save has settled (a fraction of a second), and the game event `data.reloaded` `{table, path}` goes to the
scripts (`world.on("data.reloaded", (e) => ...)`), so a shop can redraw its list. A version with an error keeps the old
rows, logs the problems (file, pointer, row, column) and sends no event; the fixed file is read as soon as it is saved.
Without hot reload a command also reads the file again when its time or size changed. It looks at a table file when the
frame is another one since the last look or when about 200 ms of real time passed (a cache guard, nothing of the simulation
reads it), so a call many times in one frame costs one look, a table edited under a running game is seen by a call in the
next frame, and an engine that does not tick (a headless `factoria call` or an MCP session with no `game_step`) still sees
an edit within about 200 ms. Listing `assets/` for a new table follows the same rule. A command that reads a table also
looks at the tables its `row` columns point to (the direct ones, not theirs in turn), because a computed column such as
`drop.chance` reads them. Code that writes a table file itself calls `Engine::invalidate_data_tables()` afterwards: the next
read looks at every table file again, with no wait. A packaged game reads its tables from the pack or the APK, which never
change: there is no reload there. On Android, once a table was read the file system is not asked about it again (no time,
size or existence check); in a desktop pack those checks are lookups in the pack's index, with no file access.
`data.check` and `data.export_csv` read a table from the command line (section 9).

## 6. Localization

A `text` column (or a list of text) with `"localized": true` is a text a player reads. Its text in the file is the
default language's, and a translation lives in the string tables of [LOCALIZATION.md](LOCALIZATION.md) under

```
data.<table>.<id>.<column>        e.g. data.items.sword.name
```

so `locales/es.json` holds `{"data": {"items": {"sword": {"name": "Espada de hierro"}}}}`. A script that reads the cell
gets the current language's text, with the language fallback of LOCALIZATION.md, section 2 (`data.get` and `data.query`
take `raw: true` to read the text of the file instead; `where` and `sort` always see the text of the file). A list of text (`list` of `text`, with `localized` on the list column) uses the key
`data.<table>.<id>.<column>.<n>` with `n` from 1; `localized` on a list of anything else is refused. `data.check` lists a localized cell with no key in a language of the project
(section 8), and `data.rename_row` and `data.rename_column` move the keys of the cells they rename (section 9).

A language file may write a key flat (`"data.items.sword.name": "..."`), nested, or half and half: the commands read the names
the way the engine flattens them, and a moved key is written again in the form it had, in the same place of the file. A rewritten
language file keeps its byte-order mark and its line ends (CRLF stays CRLF). A command that writes refuses, before it writes
anything, when a file of its `undo` would be over the 8 MiB or the 100 files `data.restore` takes. The commands that move keys
report `localizationKeys`: the number of leaf keys (one text of one language file each) they moved, not the number of cells.

## 7. CSV import and export

Designers keep tables in a spreadsheet. A table converts to and from CSV (`engine/core/include/fa/core/csv.h`: quotes,
embedded line breaks, CRLF, a byte-order mark, with the line and column of a mistake): the first row holds the column
names, then one row per table row. A list cell is its elements joined by `|` (inside a text element a `|` is written `\|` and a backslash `\\`, so `a\|b` is the one element `a|b`); a bool is `true` or `false`; a color its `#hex`. An empty cell of a text, id, `row` or `asset` column is the empty text (an error when a `row` or `asset` column is `required`), so an explicit `""` survives a column whose default is not empty; an empty cell of a `list` column is `[]`, and a list of exactly one empty text is written `\e`; an empty cell of any other kind is a missing cell (its default, or an error when the column is `required`). A whole number in a `number` column is stored as an integer (`3`, not `3.0`). A schema column that the CSV lacks takes its default (an error for the id column and for a `required` column). Computed columns are left out of an export and cannot be in an
import. The schema (the file's `columns`) decides every type: a CSV with a column the schema lacks is an error with
"did you mean", and so is a cell that does not fit its column, with the CSV line and the field number.

`data.export_csv {table, file, includeComputed?}` writes the CSV (`file` ends in `.csv`; a byte-order mark and CRLF line ends, which
Excel and LibreOffice expect). `data.import_csv {table, file, mode}` reads one; `mode` is required, so a call never replaces by
accident:

- `replace`: the CSV's rows become the table's rows (rows the CSV lacks are gone).
- `merge`: a CSV row whose id is in the table updates that row, **only the columns the CSV has** (the others keep their values; an
  empty cell of a column the CSV has gives the cell its default); a new id adds a row at the end; rows the CSV lacks stay.

`table_from_csv` checks every cell against its column and the `unique` columns: two rows with one value in a `unique` column are
refused, with the CSV line of both ("line 5, column 'tag': x is also the value on line 3"), before anything is written. A CSV or a
table file over 8 MiB is refused (the undo of a write holds the old file, and `data.restore` takes 8 MiB per file): `data.export_csv`
refuses a result over the limit, and an existing CSV that is over it or is not UTF-8 text (a spreadsheet's Windows code page), because
its undo could not be kept; both ask for another file name, and nothing is written.

## 8. Checks

Reading a table lists every problem at once, with the file, the JSON pointer, the row id and column, what is wrong and
how to fix it: the shape of the document and the `format`, column names and types, every cell against its column,
duplicate ids, missing required cells, list length, computed expressions (the column inside the expression, unknown
columns with "did you mean", cycles between the columns of one table, a result of the wrong kind). A loop through computed columns of different tables cannot be seen from one file: it is reported when a cell is read, as an error that names the table, row and column. The check that needs other tables (a `row` cell whose
row is not there, a `row` column that names a missing table, an `asset` that does not exist) runs when the project is
checked:

- `data.check {table?}` (read-only) lists every problem of one table or of all the `*.table.json` under `assets/`:
  `{ok, files, errors: [{file, pointer, row, column, code, message, hint}], warnings}`. On top of the checks above it finds a `row`
  cell whose row is not in its table (with "did you mean" over the ids), a `row` column that names a table that does not exist, an
  `asset` cell whose file is missing (`asset-not-found`) or of another kind than the column's `assetType` (`asset-kind`: an error
  when the file is of a kind the engine knows, a warning when it is not; a `prefab` column needs a `*.prefab.json`), two files with
  one name (`stem-collision`, any case: a table is found by its file name) and two tables with one `name` (`duplicate-name`).
- `factoria validate` (`project.validate`) runs the same check on every table, with the file and JSON pointer of each problem.
- An export (`factoria export`, `project.export`) stops with the first of those errors and says how many there are, so a game never
  ships a table with a row that points at nothing. A dry run (`project.export {dryRun: true}`) runs it too, so it
  reports what the export would; the editor's Export panel does not (it repeats every few seconds).
- `project.graph` shows a table as kind `table`: the assets and prefabs its cells name are what it uses, and so are the tables its
  `row` columns point at.

In a project with `localization.languages` (LOCALIZATION.md), `data.check` adds the warning `missing-localization` for a cell of a
`localized` column that has text and no key `data.<table>.<id>.<column>` in `locales/<tag>.json`, once per cell and language other
than the default one (the file's text is the default language's). It lists the first 100 and a last warning counts the rest; the
result's `missingLocalization` is the total. A language file that cannot be read or is not valid JSON is a warning `locale-unreadable` (its translations were not checked).
`factoria validate` (`project.validate`) reports the same two warnings, from the same code, with the file and JSON pointer of the cell.
Two tables with one `name` are reported whichever of the two files `data.check {table}` is asked for.

## 9. Commands and the editor panel

The reading commands `data.list`, `data.get` and `data.query` are described in section 5. These commands write
project files, so a game's player does not have them (the editor, the CLI and the MCP server do). `table` is the
table's file name without `.table.json` (`"items"`, found under `assets/`) or its project path; two files with one name are an error
that names both. Every writing command works like this:

1. it reads the file and refuses a table that is not valid (`data.check` lists why);
2. it makes the edit in the JSON and parses the result with the game's own parser: any problem is listed (JSON pointer, row,
   column, fix) and **nothing is written**;
3. it checks the result against the other tables of the project (a `row` cell that points at nothing, a missing `asset`): a
   problem the edit adds refuses it; a problem the table already had does not, so a table can be repaired step by step;
4. it writes the canonical text (the same as `print_table`: 2-space JSON, keys in the order of section 2) atomically, and returns
   `undo`: `{command: "data.restore", args: {files: [{path, text}]}}` with the whole previous text of every file it changed (`text`
   is null for a file that did not exist). Run it to undo; its own result has the `undo` that redoes.

| Command | What it does |
|---|---|
| `data.create {path, columns, rows?, name?, doc?, overwrite?}` | Makes a table under `assets/`. Refuses an existing file unless `overwrite`, and a file name or a `name` another table has. |
| `data.set {table, row, column, value}` or `{table, cells: [{row, column, value}]}` | Sets one cell or a batch (up to 5000, all or none). `value: null` clears the cell: it takes the default again. A computed column cannot be written. |
| `data.add {table, row \| rows, after?}` | Adds rows (objects) at the end or after the row `after`. Missing cells take the defaults. |
| `data.remove {table, row \| rows, force?}` | Removes rows by id; the result lists the translation keys the rows leave behind as `orphanKeys` (`{key, languages}`). Refused while a `row` cell of another table, or of a row that stays, points at one of them: the error lists the cells (in the error's `data`: `references`, `count`). `force` removes them anyway; the result lists the `dangling` cells and `data.check` reports them. |
| `data.rename_row {table, row, to}` | Renames a row and rewrites every reference to it (`row` cells and list cells, in every table, the same one too) in one all-or-nothing write of all the files. The localization keys `data.<table>.<id>.<column>` of its localized cells move in every `locales/<tag>.json` of the project in the same write (a file that already has the new key refuses the rename); scripts that name the id are not changed. |
| `data.add_column {table, column: {name, type, ...}, after?}` | Adds a column; every row takes its default. A `required` column with no default is refused, listing the rows; a computed column's expression is checked against the table. |
| `data.set_column {table, column, spec, convert?}` | Changes settings of a column (`spec`: type, min, max, values, default, doc, unique, localized...; null removes one; a new `type` keeps only name, doc, required, unique and localized). Refused while a cell does not fit: the error's `data.cells` lists `{row, pointer, column, why}`. `convert: true` first converts what converts without loss (number to text, int to number, a whole number to int, text to enum when listed) and still refuses the rest. The id column keeps its type. |
| `data.rename_column {table, column, to}` | Renames a column in the schema, in every row, in the expressions of this table that name it, in the expressions of other tables that reach it through a `row` column (`weapon.damage`) and, for a localized column, in the keys of every language file: one all-or-nothing write. The id column can be renamed. |
| `data.remove_column {table, column, force?}` | Removes a column and its cells. Refused while a computed column reads it (the error's `data.uses` lists them). `force` removes it anyway when only other tables read it and returns them in `broken` (`data.check` reports them); a computed column of the same table always refuses. The id column cannot be removed. Its translations stay: `orphanKeys`. |
| `data.move_column {table, column, to \| after}` | Changes the order of the columns only (`to`: a position from 1; the id column stays first). |
| `data.import_csv {table, file, mode}` / `data.export_csv {table, file, includeComputed?}` | Section 7. |
| `data.check {table?}` | Section 8. Read-only. |
| `data.restore {files}` | Writes whole texts back (or deletes a file with `text: null`): `*.table.json`, `*.csv` and the `locales/<tag>.json` of the project's languages only. All or none. |

Every write (and `data.restore`) makes the running engine read the tables again at once, so `data.get` and `data.query` in the same session see the new values with no frame in between.

```text
data.create {"path":"assets/data/items.table.json","columns":[{"name":"id","type":"id"},{"name":"price","type":"int","min":0}]}
data.add {"table":"items","row":{"id":"sword","price":120}}
data.set {"table":"items","row":"sword","column":"price","value":150}
data.rename_row {"table":"items","row":"sword","to":"iron_sword"}
```

The editor shows a table as a grid with a column per field, errors at the cell, sort, filters and the files that use it: Panels > Table,
or a double click on a `*.table.json` in the Project panel ([Table panel](editor/EDITOR_PANELS.md#table-panel)). Every edit it makes is
one of the commands above, so it has the same checks and one Undo step.

In a project whose tables are over 32 KB together, a cell (or a paste of cells) typed in the panel is checked and written on a thread, one
edit after another, so the window never waits: a refused value is told a moment later and the file is left as it was, and whatever must
see the file (Undo, Play, Save, a command from the Console or an AI, closing) waits for the write first. Adding, removing and renaming
rows and columns still write in the press.

## 10. Limits

8 MiB per file, 64 columns, 20000 rows, 256 entries per list, 4000 bytes per text, 64 enum values, 8 levels of `row`
navigation in an expression, and 2000 rows and 16 tables deep for one read of a computed cell that follows `row` columns (a loop between tables ends in an error). A table over a limit is an error that names the limit; the limits count things, never time.
