# Data tables: typed game data in a file

A data table, `*.table.json`, is a spreadsheet the engine understands: items, enemies, recipes, loot, price lists, level
tuning. Each column has a type, so a `price` that is not a number, a `rarity` that is not one of the listed values or a
`drops` that points at a loot row that does not exist is an error with the row and column, found without running the
game. A script reads it with `fa.data.table("items").get("sword")`.

This page is the format and the reference. The data model is `engine/scene/include/fa/scene/table.h`. Conditions and
computed columns use the expression language of [DIALOGUE.md](DIALOGUE.md), section 4.

Parts of this page are marked **Not available yet**: they say what a later part of the feature fills in (reading from
scripts, the commands, the editor panel). The file format, sections 1 to 6, is fixed.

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
| `name` | The table's name, the first argument of `fa.data.table("name")`. Default: the file's name without `.table.json`. Letters, digits, `_`; unique in the project. |
| `doc` | What the table holds. Shown by the editor and listed by `data.tables`. |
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

## 5. Reading a table from a script

**Not available yet** (tables are read at run time by a later part of the feature). The shape is fixed:

```text
const items = fa.data.table("items");        // a handle; an error that lists the tables when the name is wrong
items.get("sword");                          // { id: "sword", name: "Iron sword", price: 120, sellPrice: 48, ... } or null
items.has("sword");                          // true
items.ids();                                 // ["sword", "potion"]
items.rows();                                // every row, in file order
items.count;                                 // 2
items.find("rarity", "rare");                // the first row whose column equals the value, or null
items.where("price > 50 and rarity != 'common'");  // rows matching an expression over the columns
items.column("price");                       // every value of one column, in row order
fa.data.get("items", "sword", "price");      // one cell: 120
```

Rows are plain objects `{column: value}` in column order, computed columns already evaluated. A `row` column holds the
referenced row's id: `fa.data.table("loot").get(item.drops[0])` follows it. A `list` column is an array, a `color` a
text like `"#ff3344"`. The same reads are the commands `data.tables`, `data.get`, `data.rows` and `data.check`.

## 6. Localization

A `text` column (or a list of text) with `"localized": true` is a text a player reads. Its text in the file is the
default language's, and a translation lives in the string tables of [LOCALIZATION.md](LOCALIZATION.md) under

```
data.<table>.<id>.<column>        e.g. data.items.sword.name
```

so `locales/es.json` holds `{"data": {"items": {"sword": {"name": "Espada de hierro"}}}}`. A script that reads the cell
gets the current language's text, with the language fallback of LOCALIZATION.md, section 2. A list of text uses the key
`data.<table>.<id>.<column>.<n>` with `n` from 1. **Not available yet:** the project check that lists missing keys.

## 7. CSV import and export

Designers keep tables in a spreadsheet. A table converts to and from CSV (`engine/core/include/fa/core/csv.h`: quotes,
embedded line breaks, CRLF, a byte-order mark, with the line and column of a mistake): the first row holds the column
names, then one row per table row. A list cell is its elements joined by `|` (inside a text element a `|` is written `\|` and a backslash `\\`, so `a\|b` is the one element `a|b`); a bool is `true` or `false`; a color its `#hex`. An empty cell of a text, id, `row` or `asset` column is the empty text (an error when a `row` or `asset` column is `required`), so an explicit `""` survives a column whose default is not empty; an empty cell of a `list` column is `[]`, and a list of exactly one empty text is written `\e`; an empty cell of any other kind is a missing cell (its default, or an error when the column is `required`). A whole number in a `number` column is stored as an integer (`3`, not `3.0`). A schema column that the CSV lacks takes its default (an error for the id column and for a `required` column). Computed columns are left out of an export and cannot be in an
import. The schema (the file's `columns`) decides every type: a CSV with a column the schema lacks is an error with
"did you mean", and so is a cell that does not fit its column, with the CSV line and the field number. **Not available yet:** the
commands `data.import_csv` and `data.export_csv`.

## 8. Checks

Reading a table lists every problem at once, with the file, the JSON pointer, the row id and column, what is wrong and
how to fix it: the shape of the document and the `format`, column names and types, every cell against its column,
duplicate ids, missing required cells, list length, computed expressions (the column inside the expression, unknown
columns with "did you mean", cycles between the columns of one table, a result of the wrong kind). A loop through computed columns of different tables cannot be seen from one file: it is reported when a cell is read, as an error that names the table, row and column. The check that needs other tables (a `row` cell whose
row is not there, a `row` column that names a missing table, an `asset` that does not exist) runs when the project is
checked. **Not available yet:** `data.check` and `project.validate`.

## 9. Commands and the editor panel

**Not available yet.** The authoring commands (`data.create`, `data.add_column`, `data.set_column`, `data.remove_column`,
`data.rename_column`, `data.add_row`, `data.set_cell`, `data.remove_row`, `data.move_row`, `data.import_csv`,
`data.export_csv`) and the editor's table panel (a grid with a column per field, errors under the cell, filters) are
added after the reading side. Until they exist a table is a JSON file you edit with any editor.

## 10. Limits

8 MiB per file, 64 columns, 20000 rows, 256 entries per list, 4000 bytes per text, 64 enum values, 8 levels of `row`
navigation in an expression, and 2000 rows and 16 tables deep for one read of a computed cell that follows `row` columns (a loop between tables ends in an error). A table over a limit is an error that names the limit; the limits count things, never time.
