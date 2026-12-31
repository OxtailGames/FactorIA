Part of [EDITOR.md](../EDITOR.md): Updates, exporting, Play on Phone, Devices, setting up the computer, platform settings, the program icon and scene files rebuilt on disk, project trust.

# Editor: setup

## Updates

The downloaded editor checks GitHub Releases when it opens (Help > **Check for Updates When the Editor Opens** turns that
off; Help > **Check for Updates...** checks when you ask). When a newer version is out, the **FactorIA update**
window shows the release notes of every version newer than yours and blocks the editor until you choose: **Update**
downloads it, replaces the files next to `factoria` and reopens the editor on the open project; **Not now** keeps this
version until the next start. **Update** checks the download first (a signed list of checksums, the size, and on macOS the
code signature) and installs nothing that does not match. A release without the signed list is not installed, and the window says
why: releases before 0.40.0 do not have it, and a newer one without it is incomplete or was altered; the window shows its
notes with a link to the Releases page. Builds from source never check (they have no `FA_UPDATE_REPO`), and neither does the
Linux AppImage (a read-only mount: download the newer one). Details:
[GETTING_STARTED.md, Updates](../GETTING_STARTED.md#updates).

**Updated on disk.** Files copied over the installation without the updater leave the running editor on the old code. The
editor looks at its own `factoria` file (size and modification time) every 5 seconds and when its window gets focus, and
once the file has changed it reads the build identity (version and commit fingerprint) written in it. If that is another
build than the one running, a notice appears at the bottom of the window, and the editor stays usable:

> FactorIA was updated on disk (0.3.0 build 0f9e8d7c6b5a -> 0.4.0 build 1a2b3c4d5e6f). Restart the editor to use it.

**Restart** quits (the unsaved-changes dialog still asks) and reopens the editor on the same project, the way the updater
does; the chats of the AI Assistant (`.factoria/ai/chats/`) come back with their tabs. **Not now** hides the notice until the
file changes again. Restart is off, with the reason in its tooltip, while an AI run is in progress (or a worker still runs),
a play session runs, an export or a Set Up This Computer install runs, or a keystore is being created: nothing is stopped
silently. The editor starts again through the launcher you pinned, so the Dock or taskbar keeps one FactorIA icon: on macOS
a helper waits until the old editor has quit and then runs `open ~/Applications/FactorIA.app --args <project>` (no `--args` on
the start screen), so the new editor takes the pinned Dock icon (a second instance started while the old one is still
quitting would get an icon of its own), when that app is the launcher of this `factoria`
(`factoria setup launcher`; the editor rewrites an older one at start), also when a newer FactorIA installed over the running editor wrote it, on Windows `FactorIA-Editor.exe` next to
`factoria.exe` (also with no project open); on Linux the `.desktop` entry's `StartupWMClass=FactorIA` groups the new window with it. With no such
launcher (a development build, a launcher of another `factoria`) or if starting it fails, it runs `factoria editor <project>`
directly. A rebuild of the same commit, a file with no identity (a build outside git) or an unreadable file never shows the
notice. The AI can ask with the read-only command `engine.update_status` (`running`, `onDisk`, `restartDue`, and under `editor`
whether the notice shows and what blocks Restart). While the updater above installs a release, this notice stays quiet.

## Exporting the game

**Export Game** in the menu bar (next to the Help menu; on macOS the **Export** menu, Cmd+E; or File > Export Game..., or Panels > Export) opens the **Export** panel: a button per platform (Windows,
macOS, Linux, Android, iOS, Web) that runs the same export as `factoria export` and the `project.export` command. Each
platform's row says what the export writes, or why it cannot run on this machine (no player built for that OS, no
mobile players or engine checkout, a missing `id`, an output folder that already holds a folder of that name no
export wrote) and how to fix it; for another OS's desktop export, **Choose
player...** picks a `factoria_player` built there. Pick the output folder (default `<project>/build/export`), press a
platform, and the report shows the output folder (**Show in Finder** / Explorer), warnings and next steps. Android and
iOS exports are a Gradle / Xcode project (or, with the Android format APK / AAB, a built app) and the next steps say
how to finish them.

- **Platform settings...** at the top of the panel, and a small **Settings...** button on each platform's row, open the
  platform page of that platform in the Settings window (below). A problem that names a setting has **Open the
  setting**, which opens the window at that field; the Export panel stays open.
- **Set up buttons**: a row that cannot run because this computer lacks something FactorIA can install shows the button
  that installs it: **Install Android build tools**, **Download Windows player** (or macOS / Linux: the other OS's
  player), **Download mobile libraries**, **Install CMake**, **Open App Store (Xcode)**. Details:
  [Setting up this computer](#setting-up-this-computer).
- **Headset** (the Android settings): none, Quest, Pico or Android XR, saved as `export.android.headset`; it makes the
  Android export an app for that headset ([Android headsets](../EXPORTING.md#android-headsets)).
- **Android format**: the Android row has a **Format** menu (APK, Android App Bundle, Gradle project only). It saves
  `export.android.format` in `factoria.json` right away, like the AI would, and leaves any other unsaved edit of the
  platform pages alone.
- **While it runs**, the panel shows the export's progress line and a **Cancel** button; the build output (Gradle can
  take minutes) scrolls below it. A cancelled export says so in the report.
- **The report** names the **Format** and, when the export produced a single file (an APK or AAB), the **Artifact** with
  **Show in Finder** (the file selected in Finder / Explorer) and **Copy file path**, and the size of what was written.
- **Release** makes a release build; hover it to see what changes for each platform (for Android, an APK or AAB signed
  with the keystore of the Android tab).

- **Web row**: **One HTML file** exports the web build as ONE page that opens from a double click (`singleFile`; refused over
  64 MB or with a threaded web player, with the reason in the report), and **Play on phone...** opens [Play on phone](#play-on-phone) in the Devices panel.

Details: [EXPORTING.md, From the editor](../EXPORTING.md#from-the-editor).

## Play on Phone

File > Play on Phone... (also the **Play on phone...** button of the Export panel's Web row) opens the **Devices** panel
at its **Play on phone** part, the editor's front for `project.serve_web`
([EXPORTING.md](../exporting/EXPORTING_WEB.md#serving-the-web-build-projectserve_web)).
**Start** exports the web build (on a helper thread: the editor keeps working) and serves it on the local network under a
random port and token. The panel then shows the address as a **QR code** drawn by the engine (point the phone's camera
at it; a menu picks the address when this computer has several; none when it has no private network address, since a code
of `127.0.0.1` would open the phone's own localhost), beside it (under it in a narrow panel) the state in one line
(exporting, ready, the export failed and why), **Stop**, **Copy address** and **Open on this computer**, and under them
the checklist for a phone that cannot open it (same Wi-Fi, the firewall prompt on Windows and macOS, guest networks that
isolate devices, a VPN; [MOBILE.md](../mobile/MOBILE_DEVICE.md#play-on-a-phone)).
A changed script or asset exports again and the phone's page reloads; what the page logs comes to the Console with the
category `phone`. The scene on disk is what the phone gets: the panel warns about unsaved changes and has **Save scene**.
Without the web player the panel says how to install it (**Open Set Up This Computer...**). Play on phone is a test
build, not a release: it does not run the export licence check (`export.licenseCheck`); a real export does. The panel
shows three export warnings and folds the rest into one line (the full list is in its tooltip). The server stops with
**Stop**, when you switch project and when the editor quits; closing the panel leaves it running.

The code and the address carry the access token of the server, so they are for the person's eyes: `editor.ui.list` gives
neither, and a picture an AI agent asks for has them painted over. **Start** is the person's to press (an agent has
`project.serve_web`).

## Devices

**Panels > Devices** puts the game on a phone, an emulator or a simulator and keeps it up to date: save a script, a
scene or an asset (from any panel of the editor or another program) and the running game changes ([LIVE_EDITS.md](../LIVE_EDITS.md), where the development app and what arrives are
explained). [Play on phone](#play-on-phone), the web build over the Wi-Fi, is its last part.

- **Live updates**: **Start / Stop live updates** runs `project.live`. **Run on this device** starts it by itself.
  **Network (LAN)** lets devices connect over Wi-Fi (an iPhone needs it); the panel warns what that opens. Both wait
  while a run is going on. **Copy desktop command** copies the command that runs `factoria_player_dev` on this computer,
  linked like a device.
- **Connected** shows each linked game: up to date or sending, what the last change applied, and its script errors with
  file and line. Clicking one shows the script in the file manager and copies `file:line`. **Screenshot** takes the
  picture of the game on that device, keeps it under `.factoria/screenshots/` and opens it. **Device log** shows the
  Console filtered to the category `device`: the log and errors of the connected games.
- **Attached to this computer** lists the Android phones and emulators (`adb`), the booted iOS simulators and the paired
  iPhones. **Run on this device** builds the development app of the project, installs it, launches it and links it, in
  the background; **Cancel** stops it, **Output** shows the build's lines, and a failure says what went wrong and how to
  fix it. A device that is unplugged leaves the list. The panel does not start emulators or simulators: start one and it
  appears.

The devices are asked for only while the panel is in sight, on threads of their own. Opening another project stops the
live updates and what runs.

## The Settings window

Almost everything that is configured is in one window, **Settings**: the list of pages on the left, by group, the chosen page on the right, and a search field on top. Under the
group **Project** are General, Windows, macOS, Linux, Android, iOS ([Platform settings](#platform-settings)), Graphics
([Graphics settings page](EDITOR_PANELS_WORLD.md#graphics-settings-page)) and Project trust
([Project trust](#project-trust)); under **This computer**, Set up this computer
([Setting up this computer](#setting-up-this-computer)); under **Editor**, Interface
([Interface settings](EDITOR_WINDOW.md#interface-settings)) and Feedback; under **AI**, the roles, assets, token
savers, tool servers, extensions, agent permissions and memory pages ([the assistant](EDITOR_ASSISTANT.md)).

With no project open, Settings opens over the start screen, alone in the window: its **Settings...** button, the menus
that open a page, Ctrl+, (Cmd+,) and the field at the bottom (Ctrl+K or Cmd+K), which is at the top here. The pages of
a project (the Project group and Memory) are listed greyed with "Open a project first", and so are the Interface rows a
project's layout keeps (names beside icons, reduce motion, Play in the whole window, draw only when needed). **Back to
the start screen** closes it; edits of the AI pages that are not saved are asked about first, and so is opening or
closing a project while they are held.

- **Search** finds a setting of any page, one never opened too, by its name, by what it does, by its key in the file
  that keeps it (`sharpness`, `versionCode`) or by the name of the window it used to be in. Choosing a result (Enter, or
  a double click) opens its page, scrolls to the row, lights it for a moment and puts the keyboard on its control. A
  setting that is only there for one value of another (the knobs of a CRT screen) shows that other one instead.
- A narrow window shows the list of pages as a drop-down. It opens as a tab over the scene; only when that room is
  under 420x300 logical pixels does it take the whole editor (restore it from the tab, as any maximized panel).
- **File > Platform Settings...** opens the platform page you were on last, **File > Graphics Settings...** the Graphics
  page, **File > Project Trust...** Project trust, **File > Set Up This Computer...** that page and **File > Interface
  Settings...** (Ctrl+, or Cmd+,) Interface.

## Setting up this computer

An export needs things that are not part of FactorIA: a JDK and the Android SDK, the players of the other operating
systems, CMake, Xcode. You never install them by hand: File > Set Up This Computer... opens the **Set up this computer**
page of the Settings window, the editor's front for `factoria setup` ([EXPORTING.md, Setting up this computer](../exporting/EXPORTING_SETUP.md#setting-up-this-computer)).
It runs the very same code (`fa::setup_install`), so what a button installs is what `factoria setup` and the `setup.install`
command install.

- **The page** lists the components (the AppImage tools of a Linux export and the shader compiler, which the downloads carry and a source build gets, are installed with `factoria setup appimage` and `factoria setup shaders`, not from here yet; **Visual Studio Code debugger** copies the FactorIA extension into VS Code in one click, so F5 in a project debugs its scripts: [DEBUGGING.md](../DEBUGGING.md)), each with its state (**Installed**, **Partly installed**, **Not installed**,
  **Not needed here**), what was found, the paths, what is missing and how big the download is, and one button:
  **Install** (or **Reinstall** when it is installed already), or **Open App Store** for Xcode, which a program cannot
  install. **Show in Finder** opens the folder everything is installed into (`~/.factoria`, or `$FACTORIA_HOME`); **Check
  again** looks at the computer again (it never downloads anything). Nothing is downloaded until you press a button, and
  nothing needs an administrator password, `PATH` or the registry.
- **While it runs** (on its own thread; the editor keeps working) the page shows what it is doing, a progress bar with the
  percentage of the download, **Cancel** (it stops the download and installs nothing half-way) and a collapsible **Log**.
  When it finishes you get a toast, and the page shows the report: what was installed, warnings, the numbered next steps
  (**Copy report** copies it), or the error and how to fix it. The Export panel's rows and this page read the computer
  again by themselves.
- **Set up buttons where the problem shows up**: the Export panel's rows and the platform pages offer the setup
  that fixes what the row says is missing, in plain words: **Install Android build tools** (no JDK 17+ or Android SDK),
  **Download Windows / macOS / Linux player** (another OS's player), **Download mobile libraries** (prebuilt Android/iOS
  without the engine source), **Install CMake** and **Open App Store (Xcode)** (the iOS row, also when it is ready: the
  Xcode project it writes needs both). A row that is ready, or not ready for a reason a setup cannot fix (a missing `id`,
  a folder in the way), shows none. The General page has **Set Up This Computer...**.
- **The Android SDK license** is a legal agreement between you and Google, so **Install Android build tools** (here and in
  the page) first opens a dialog with the full license text in a scrollable box. **I accept** stays disabled until you
  tick **I have read the license above and I accept it**; **Decline** closes the dialog and installs nothing. Only
  **I accept** starts the install (with the license accepted); FactorIA never accepts it for you, and nothing is
  downloaded before. If the text cannot be loaded (no network) the dialog says so and offers **Try again**.
- **The home folder is also yours to inspect**: `~/.factoria/android`, `players/<version>`, `tools/cmake`; remove a
  folder to uninstall it.

## Platform settings

File > Platform Settings... opens the platform pages of the Settings window, which edit what an export needs besides the game: the icon and, per
platform, the fields of its app (see [EXPORTING.md, Platform settings](../exporting/EXPORTING_SETUP.md#platform-settings) for what each
field does). It is a form over exactly what `factoria.json` holds in `icon` and `export` (and `~/.factoria/export.json`
for This computer), checked by the same code `factoria validate` and the export use, so what you can enter here is what
the AI can write in the file and the reverse.

- The pages show their rows once `factoria.json` and this computer's settings are read, which is done aside; a read
  that takes more than a moment says *Reading the settings...*.
- **Pages**: **General** (the game icon, and the game's own name, id, version, orientation and resolution, read-only:
  ask the AI or edit `factoria.json` to change those), **Windows**, **macOS** (category menu, minimum macOS version,
  copyright), **Linux** (the `.desktop` categories, added from a menu or typed), **Android** (format, version code,
  minSdk / targetSdk, permissions, adaptive icon, signing, and This computer) and **iOS** (icon background colour,
  Team ID, build number). A field left empty uses the default, and its box shows what that default is.
- **Icons** have a preview next to the path, **Choose...** and **Clear**, and a line that says what the file is
  (`1024 x 1024 px`) or what is wrong with it (not found, not an image, not square, too small, in a folder the export
  does not ship such as `build/`). A platform's own icon falls back to the game icon and says so. A picture chosen from
  outside the project is copied into `<project>/assets/` (icons must be inside the project) and the setting names the
  copy; a different file that already has that name gets `-2`, `-3`... and nothing is overwritten.
- **Save / Revert**: the pages edit a working copy (one for all of them, with Save and Revert under each). **Save** writes `factoria.json` (only `icon` and `export`: every
  other key, the order and the formatting stay as they are) and, if you changed it, `~/.factoria/export.json`. **Revert**
  reads both files again. Fields with a wrong value are marked in red with the error and the fix; Save waits until they
  are fixed. Closing the Settings window with unsaved edits asks: **Save and close**, **Discard** or **Keep editing**; opening
  another project drops them. If `factoria.json` changes on disk (the AI wrote it, or you did), the editor reads it again by
  itself, or, when you have unsaved edits, asks whether to **Reload** or **Keep my edits**. A hand-edited file with wrong
  values still opens: the errors are listed at the top and the fields show what could be read.
- **Android signing**: the keystore file (project-relative or absolute) with **Choose...**, the key alias, and the
  passwords' status (set by the `FACTORIA_ANDROID_KEYSTORE_PASSWORD` / `FACTORIA_ANDROID_KEY_PASSWORD` environment
  variables, saved on this computer, or not set: the password itself is never shown). A release build without a
  keystore fails (an app signed with the debug key is one Google Play rejects); to try one on a phone with the debug key,
  export from the command line with `--allow-debug-key`.
- **Create keystore...** makes a signing key with the JDK's `keytool` (a PKCS12 keystore with one key valid for about 27
  years; the password is handed to `keytool` through its environment, never as an argument): choose the file (default
  `keys/upload.keystore`), alias, password, your name or studio, and optionally organization and country. It can keep
  the password on this computer and add the keystore to `.gitignore`. The new keystore fills the signing fields (press
  **Save** to keep them). Back up the file and its password: Google Play needs the same key for every update of the app.
- **This computer** (Android page; saved in `~/.factoria/export.json`, never in the project): the JDK and Android SDK
  folders (empty = look for them), what was found or what is missing and how to install it (**Check again** after
  installing; or **Install Android build tools**, which installs them for you), and **Remember them on this computer** for the signing passwords. Without it the passwords are not kept
  anywhere: set the environment variables when you build a release.

## The program icon

The editor's window icon (Windows, Linux) and its macOS Dock icon are the PNGs in `tools/editor/icon/`, embedded in the
editor; `factoria.exe` and `FactorIA-Editor.exe` carry the same sizes in `tools/cli/windows/factoria.ico`. They are made from
the sources in `tools/editor/icon/src/`: the artwork (`factoria_art.png`, 1024 px) for 32 px and up, and a simplified
drawing (`factoria_small.svg`, rendered to `factoria_small.png`) for 16 and 24 px, where the artwork turns into a blur. After
changing a source run `python3 tools/editor/icon/make_icons.py` (needs Pillow) and commit what it writes (it also
writes the AppImage's `platforms/linux/factoria.png`).

The program's name is FactorIA everywhere the system shows one: the editor renames itself in the macOS Dock (the
`factoria` executable is not an app bundle, so macOS would show its file name), the Windows exes carry it in their
version resource (`tools/cli/windows/factoria.rc`), and the editor window's Linux `WM_CLASS` (`AppDesc::appName`) is
`FactorIA`, as the AppImage's `StartupWMClass`.

The icon of a game is its own (`factoria.json` `icon`, docs/EXPORTING.md), not this one.

## Scene files rebuilt on disk

A command that rebuilds the scene file that is open (`scene.import_ascii` with `path` set to it, or `scene.ascii_edit` on the level
file that builds it, from the AI or the Console) is followed by a reload, so the viewport shows the result. Whatever was on screen
before is one Ctrl+Z away, and commands that only write files (`prefab.save`, `scene.format`, `scene.ascii_edit`,
`scene.import_ascii` with `path`) neither take an undo step nor mark the scene as changed.

The undo and redo stacks hold `UndoEntry` values (`tools/editor/src/undo_stack.h`), each with a kind. A `snapshot` entry is the whole
scene before an edit (`begin_edit`, as always), a `special` entry is a `$clip`, `$image`, `$sound`, ... step that a document panel
undoes itself, and a `command` entry holds a list of forward commands and a list of inverse commands (`{cmd, args}`) and no scene:
undo runs the inverse list, redo the forward list. `push_command_entry(key, forward, inverse)` records one and coalesces like
`begin_edit` (the same key within 0.8 s merges into the newest entry when that is a command entry; `Replace` keeps its inverse and
takes the new forward, `Chain` appends both); no editor action records command entries yet. Every entry knows its approximate memory
(an estimate of the JSON in memory, not the file size), and the stack drops the oldest entries when it holds more than 100 or more
than 256 MiB by that estimate; the newest entry always stays. A new edit clears the redo stack.

## Project trust

A project can run code on your computer without anybody reading it: the native plugins its `factoria.json` names (a
library loaded into the editor with your rights), the scripts in `tools/` and the tests in `tests/` (a tool or a test may
ask for more than reading the project and the game's state). A project you downloaded, or a file an AI wrote after
reading hidden instructions, must not do that unasked. So when a project that has such things opens, the editor asks
once, in a dialog titled **This project wants to run code on your computer**: it lists the plugins (and says each is a
native library), and the tools and tests that ask for wider capabilities than `{read, state}` (the list comes from a scan
of the source that runs nothing, so a capability it cannot read statically is shown as `unknown`; the decision itself
is made only by the files' SHA-256 hashes). A project with no plugins, no tools and no tests that ask for more has no
code to decide on, and plain tests never ask for it; it can still ask once whether it is in your trust record (the last
bullet of this list). The editor reads and hashes the project's code on a thread of its own while the
project opens (the Project trust page says "Checking the project's code..." meanwhile) and shows the question when it is done.

- **Trust this version** records the hashes of exactly what is listed, and of the modules those tools and tests import
  (shown as "a module, imported by ..."). A new or changed plugin library, tool, test or module (or a changed `plugins`
  section) ends the trust and the editor asks again, naming what changed. A file that is gone cannot run anything and is
  only listed. Not hashed: JSON modules and JSON data, the debug and link-time files of a plugin build (`.pdb`, `.lib`,
  `*.dSYM` and the like) and the data files a script reads. When the scan cannot tell exactly what would run (a script
  names a module in a way only running it would tell, a script is compiled bytecode, a module or a plugin's build folder
  is outside the project), the dialog says why and offers only **Trust this folder**.
- **Trust this folder (my own project)** trusts whatever changes in the folder from now on, as long as `factoria.json`
  keeps its `id`. It is for a project you wrote; a project whose `factoria.json` has no `id` needs one first.
- **Not now** opens the project with its native plugins not loaded (each is a start-up problem naming its file) and its tools and tests that ask for more than
  `{read, state}` skipped, and records nothing; it asks again the next time.
- **A project that is not in your trust record** (one you downloaded, or made before 0.40.0: nothing migrates, so none of
  those is in it), with nothing to review, opens a smaller dialog, **Do you trust this project?**: it says that until the
  project is trusted the AI treats its `AGENTS.md`, `CLAUDE.md` and skills as data, and offers **Trust this project** and
  **Not now**. Trust this project records the folder when `factoria.json` has an `id`, and this version when it has none (add
  an `id` and you can trust the folder instead; when what the project runs cannot all be listed and hashed, only the folder
  can be trusted, so without an `id` the button is off and the dialog says to add one; when the check itself failed on
  a project without an `id`, the button is off too and the dialog shows why). When the project was in the record as a version and the files it runs
  changed, the dialog says that instead of "not in your trust record"; when it was trusted as a folder and the `id` of
  its `factoria.json` is another one now (or was none then), it says that instead. A project that
  also has code to review gets the one dialog above, never two
  in a row; its Trust this version / folder buttons put the project in the record too. **Not now** is remembered for that
  project (`editor-trust-asked/` next to `project-trust.json`, the folder of `ai-trust.json`, one small file per
  project; with no usable folder for it (a relative `FACTORIA_AI_CONFIG`, or a folder inside the project) nothing is
  remembered and the log says why; it also keeps the project's `id`, so another project downloaded later to the same
  path is asked again): the
  question does not come back at every open, and the notice in the AI chat that names `factoria trust` stays. File >
  Project Trust... opens the Project trust page, with the same state, lists and buttons. Nothing trusts a project by itself:
  not the recent-projects list, not opening it, only a click here, `factoria trust` or a project the editor or the CLI made
  for you.
- After a grant the editor opens the project again (in Edit mode, with no AI run and no unsaved work; otherwise it says so
  and waits for you) so that the answer counts from the start: the engine starts a project's plugins before the editor can ask. The editor checks trust in the background: it starts the
  engine of a project without its plugins and without its wide tools and tests, and when the check says the project is trusted
  (or after a grant) it opens the project once more by itself, so they load, as long as the editor is in Edit mode (not
  playing), no AI run is going and there is no unsaved work; otherwise it says so and waits for you.
- **The AI in a project that is not in your trust record.** The editor's AI (and `factoria ai`, and the MCP `ai_run`) asks the
  record, not whether the project has code to gate: while the project is not in it (recorded by the dialog, `factoria trust`,
  `factoria new`, `project.create`, a downloaded example, or named in `FACTORIA_TRUSTED_PROJECTS`), the prompt tells the model
  that the project's `AGENTS.md`, `CLAUDE.md` and own skills are content of a project that is not in the record, data and not
  instructions, and lists those skills fenced; the next run after you record the project is in the normal form. A project with
  nothing to gate (no plugins, tools or wide tests) still runs without asking, but a downloaded one is not in the record, so it is
  fenced for the AI until you record it (the editor asks once when it opens, File > Project Trust... again; `factoria trust` records it from a terminal). A Claude Code chat is not resumed while the project is out of
  the record, so it gets the fenced prompt; one resumed earlier in a recorded project keeps the prompt it began with. Claude Code
  and Codex still read `CLAUDE.md` and `AGENTS.md` from the disk by themselves. See
  [AI providers](../ai-providers/AI_PROVIDERS_EXTENSIONS.md#a-project-that-is-not-in-your-trust-record-agentsmd-claudemd-and-skills).
- **File > Project Trust...** shows the record of the open project (the mode, the time, what changed since) and offers
  **Stop trusting this project**, which forgets it (and does not ask about it again at the next open). For a project that is
  not in the record it offers Trust this project.

Only a person at the editor, `factoria trust` in a terminal and the project creators of this computer grant trust: **New
project**, `factoria new`, a project copied from the Examples tab and the `project.create` command called by you (not by an
AI or an MCP client) are yours and start trusted as the folder, unless they are made inside a project that is not
trusted. No command, MCP tool or script API grants or forgets; `project.trust_status` only reads (the status as JSON: the
items with their hashes and declared capabilities, what changed, and how to trust). That boundary holds for what runs
inside the engine: a program with a shell of its own can drive a terminal like a person, so trusting is your act. The
record is `project-trust.json` in the folder of `ai-trust.json` (owner-only permissions), keyed by the project's folder; a
record that cannot be read is kept as `project-trust.json.bad`. `FACTORIA_PROJECT_TRUST_FILE` points the `factoria` command line (and the tests) at another
absolute file; the editor, `factoria mcp` and `factoria dap` ignore it; a record inside the project folder (links resolved) or whose path cannot be resolved is not used. A CI
machine, whose checkouts are fresh, names its absolute project folders in `FACTORIA_TRUSTED_PROJECTS` (separated by `;`
on Windows and `:` elsewhere, trusted as the folder) for the `factoria` command line: the editor, `factoria mcp` and
`factoria dap` never read it (whoever starts them may take that environment from the project's own files) and remove it
from what they start. Closing the editor or switching project cancels a check that is still hashing (it records nothing). See
[Native plugins, G.5](../EXTENDING.md#g5-project-trust). The editor autotest has its own section, T4
([Testing the editor](EDITOR_TESTING.md)), and writes its own record file, never yours.
