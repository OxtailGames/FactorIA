Part of [EDITOR.md](../EDITOR.md): The Console: the log and its command line, the audio plays and the validation report.

# Editor: the Console

The Console panel (Panels > Console) has three tabs: **Log**, **Audio** and **Validation**. The tab in front is the only one
that does work.

## Log

A row per line: an icon and a word for the level, the computer's local time (`HH:MM:SS.mmm`), the category and the first
line of the message. The tooltip has the date, the frame and the seconds since start, then the whole message.

- **Level** shows that level and above (Info to begin with), **Category** one category, and the search field the lines whose
  message or category holds the text (ASCII case aside).
- Equal lines are one row with their count (`x3`): the ones that follow one another (the default), all of them wherever they
  are, or none.
- The list follows its end. It stops while you are further up or have a line selected, and a button says how many new
  lines there are and goes to them.
- Select one line or several (click, Shift, Ctrl or Cmd); **Ctrl+C** (**Cmd+C**) copies them as the terminal writes them.
- **Clear** empties the log, the one `log.recent` reads too.

A selected line shows whole below the list, with what its message points at:

- The first `file.ext:line[:column]` or `file.json#/pointer` in it: the code of that file of the project at that line (read
  only, files up to 1 MB). **Open** opens a scene (the editor has no window for other kinds) and **Show in folder** reveals
  the file.
- `entity 'id'`: **Select entity**, also Enter or a double click on the row.
- A "Did you mean ...?" is on a line of its own.
- On an error or a warning, **Fix with AI** puts the message in the AI Assistant's input. Nothing is sent until you press
  Enter there.

The row's context menu has the same actions.

### The command line

`name {json}` runs a command, `> code` runs JavaScript, `help` lists the commands and `clear` empties the log. While a
command is typed, its name and then its arguments are offered with their docs; a click takes one, and **Tab** completes as
far as they all agree, then goes through them. **Up** and **Down** bring back the lines run before. The command line is for
a person: `editor.ui.*` cannot type or press in it ([The interface for agents](EDITOR_AGENT_INTERFACE.md)).

### How much is kept

The log keeps the newest 200,000 lines in at most 64 MB while the editor runs. Your user folder's `editor_interface.json`
changes it: `"logLines"` (1000 to 2000000) and `"logMemoryMb"` (4 to 1024).

## Audio

What `audio.log` has: a row per play with its number, the frame, the clip's path (and `music`, `loop`), the bus, the volume,
the entity that played it and whether the clip loaded. The tooltip has the time, the pitch and the pan. A clip that failed
to load is in red with the word, because a wrong path is silent in the game itself.

The plays are read ten times a second at most, asking only for the ones after the last seen, and only while the tab is in
front. **Filter by path**, **Failed only** and **Clear** keep the list readable. The line below counts the plays shown, the
failed loads, the sounds playing now and the plays dropped from the engine's list.

## Validation

The report of `project.validate`. **File > Validate Project** opens this tab and runs it; so does the button at the top.
It runs in a second `factoria` process (the one next to the editor, or `FA_FACTORIA_EXE`), so the editor keeps answering,
and what it checks is what the files on disk have: save first. **Stop** ends a check that runs; the report before it stays.

Errors, warnings and notes are listed under their file. A selected one shows its whole message and hint with the code at the
line the message names, or else at the value its JSON pointer names; **Open**, **Show in folder** and **Select entity** work
as in the log. Enter or a double click goes to the entity it names, else opens the scene.
