# Exporting a game, page 2 of 6

Part of [Exporting a game](../EXPORTING.md) (the entry page lists every page).

## Setting up this computer

An export needs things that are not part of FactorIA: a JDK and the Android SDK for an APK or AAB, the `factoria_player`
of the other operating systems, CMake and Xcode for iOS. FactorIA installs what it can instead of only telling you what to
install:

```bash
factoria setup                                     # what this computer has and what is missing (writes and downloads nothing)
factoria setup android                             # JDK 21 + Android SDK; shows the Android SDK license and asks first
factoria setup android --accept-licenses           # you have read the license and accept it (scripts)
factoria setup players                             # the players of the other desktop OSes + the Android/iOS libraries, for this version
factoria setup players --platforms windows,linux   # only these (windows, linux, macos, mobile, web)
factoria setup webplayer                           # a development build: builds the web player from the engine checkout (Emscripten, preset web-release)
factoria setup webplayer --platforms playable      # the small player of playable ads (preset web-playable, build/web-playable/player)
factoria setup cmake                               # CMake 3.31 for the iOS export, unless a CMake 3.24+ is found
factoria setup xcode                               # macOS: checks Xcode, opens its App Store page when it is missing
factoria setup appimage                            # Linux x86_64 (and WSL): appimagetool + the AppImage runtime, for --format appimage
factoria setup shaders                             # sokol-shdc, the shader compiler of custom materials (the factoria downloads already have it next to factoria)
factoria setup ffmpeg                              # ffmpeg, so --record-video trailer.mp4 works without installing it by hand
factoria setup launcher                            # macOS/Linux: an app that opens the editor with the FactorIA icon (Dock, Launchpad, app menu)
factoria setup directstorage                       # the DirectStorage DLLs a Windows export with export.pack.directStorage ships with the game
factoria setup streamline                          # NVIDIA Streamline (DLSS, Frame Generation, Reflex) DLLs; shows NVIDIA's license first
factoria setup xess                                # Intel XeSS (upscaling, frame generation, XeLL) DLLs; shows Intel's license first
factoria setup fidelityfx                          # AMD FidelityFX SDK (FSR) DLLs; shows AMD's license first
factoria setup dxc                                 # DXC, the DirectX Shader Compiler, for editing the engine's ray tracing kernels (Windows and Linux x86_64; not needed to make games)
factoria setup streamline --accept-licenses        # you have read the license and accept it (scripts)
```

| Component | What it installs | Download | The export that needs it |
|---|---|---|---|
| `android` | Eclipse Temurin JDK 21, the Android command-line tools (revision 22.0, the classic Java `sdkmanager`), `platform-tools`, `platforms;android-36`, `build-tools;35.0.0`, the Android SDK license | about 500 MB (0.9 GB on disk) | `--platform android` (APK/AAB through Gradle) |
| `players` | `factoria_player` of every desktop OS but this one, and `mobile/` (the Android and iOS libraries, from the macOS package, on any OS), from the GitHub release of this factoria's version | about 60 MB | `--platform windows\|linux\|macos` for another OS; Android and iOS without the engine source |
| `players` with `--platforms web` | `web/` (`factoria_player.js` + `factoria_player.wasm`) and, when the release has it, `web-playable/` (the small player of playable ads), from the download of this machine's own OS. Every download has them next to `factoria`, so this is only for a factoria without them. A package of an older release has no `web-playable/`: the folder of an earlier install is then removed | about 15-33 MB | `--platform web` ([Web](EXPORTING_WEB.md#web)), `--platform playable` ([Playable ads](EXPORTING_PLAYABLE.md#which-player-the-page-carries)) |
| `webplayer` | the web player built from the engine checkout this factoria was built from (`cmake --preset web-release`), into `build/web-release/player/` (`--platforms playable`: the preset `web-playable`, the small player of playable ads, into `build/web-playable/player/`; both can be given), with the Emscripten SDK it finds or the pinned 6.0.10 fetched into the checkout's `.cache/emsdk`. `unsupported` for a factoria without its checkout (a download) | about 1 GB for Emscripten when none is found, then several minutes of build | `--platform web` of a development build ([A development build](EXPORTING_DESKTOP.md#a-development-build-players-from-the-checkout)) |
| `cmake` | CMake 3.31 from Kitware, only when no CMake 3.24+ is found (`--force` installs it anyway) | about 75 MB | `--platform ios` (`build_ios.sh`) |
| `xcode` | nothing: Xcode comes from the App Store and needs your Apple ID and password, so this only checks it, opens its page and lists the steps | - | `--platform ios` |
| `shaders` | sokol-shdc, the shader compiler of custom materials, at a pinned commit of `github.com/floooh/sokol-tools-bin`: the one file for this computer (Windows, Linux or macOS, x64 or arm64), checked against a SHA-256 compiled into FactorIA. The factoria downloads carry the same file next to `factoria`, so this is for a factoria built from source, or when that copy is gone | about 8-12 MB | compiling `*.material.json` (`factoria validate`, `run`, `export`); see below |
| `ffmpeg` | ffmpeg 6.0, the static GPL build of `github.com/eugeneware/ffmpeg-static` (release `b6.0`, with libx264 and AAC): the one gzip file for this computer (Windows x64, Linux and macOS x64 or arm64), checked against a SHA-256 compiled into FactorIA and unpacked to `$FACTORIA_HOME/tools/ffmpeg/b6.0/`. Skipped when an ffmpeg is already found | about 19-28 MB | `factoria run --record-video trailer.mp4` ([Recording a replay as a video](EXPORTING_STORES.md#gameplay-video-from-a-replay)) |
| `appimage` | appimagetool 1.9.1 and the type 2 AppImage runtime 20251108 from `github.com/AppImage`, each checked against a SHA-256 compiled into FactorIA. Only on Linux x86_64 (`unsupported` elsewhere) | about 16 MB | `--platform linux --format appimage` ([Linux: AppImage](EXPORTING_DESKTOP.md#linux-appimage)) |
| `launcher` | nothing is downloaded: an app that opens this factoria's editor with the FactorIA icon. macOS: `~/Applications/FactorIA.app` (for the Dock, Launchpad and Spotlight; the editor's output goes to `~/Library/Logs/FactorIA/editor.log`), registered with Launch Services so the Dock shows the new icon. Linux: `factoria.desktop` and its 256 px icon under `~/.local/share` (or `$XDG_DATA_HOME`). `partial` when it opens another factoria, was not written by FactorIA, or carries an older version or icon; the editor rewrites, at start, one that opens it but is out of date (after an update or a reinstall). `unsupported` on Windows, where the installer adds the Start menu entry | - | none: it is how a person opens the editor |
| `directstorage` | the NuGet package Microsoft.Direct3D.DirectStorage 1.3.0 (a zip), checked against a SHA-256 compiled into FactorIA; only its x64 `dstorage.dll` and `dstoragecore.dll` (redistributable) and its `LICENSE.txt` are kept, in `$FACTORIA_HOME/tools/directstorage/1.3.0/`. Any computer can install it: the DLLs are copied, never run here | about 3 MB | `--release --platform windows` with `export.pack.directStorage` ([Compression and pack order](EXPORTING_DESKTOP.md#compression-and-pack-order)); without it that export warns and the game decodes on the CPU |
| `dxc` | DXC 1.9.2609, Microsoft's DirectX Shader Compiler, from the release asset of `github.com/microsoft/DirectXShaderCompiler` for this computer (Windows x64 or arm64: `dxc_2026_09_29.zip`; Linux x86_64: `linux_dxc_2026_09_28.x86_x64.tar.gz`), checked against a SHA-256 compiled into FactorIA: `bin/` (`dxc`, `dxv` and, on Windows, the DLLs beside them), on Linux `lib/` (`libdxcompiler.so` and `libdxil.so`, which signs the DXIL), and the LLVM and Microsoft licence files of the release, in `$FACTORIA_HOME/tools/dxc/1.9.2609/` (older versions are removed). `$FA_DXC_DIR` names a DXC folder of your own instead. **Not for making games**: only a contributor who edits the engine's ray tracing kernels (`engine/render/shaders/rt/*.hlsl`) needs it; the generated DXIL and SPIR-V are committed and a game never ships DXC. macOS and Linux Arm are `unsupported` (Microsoft publishes no build): the install says where the DXIL comes from instead (the Linux CI job regenerates it) | about 13 MB (Linux), 31 MB (Windows) | `tools/shaders/compile_rt_shaders.sh` (docs/design/ARCHITECTURE_RENDERING_RAYTRACING_SHADERS.md, repository only, not in the binary); no export |
| `streamline` | NVIDIA Streamline 2.14.16 (DLSS super resolution, DLSS Ray Reconstruction, DLSS Frame Generation, Reflex), from the release zip of `github.com/NVIDIA-RTX/Streamline`, checked against a SHA-256 compiled into FactorIA (the zip, and each file that is kept): only the signed x64 `sl.interposer.dll`, `sl.common.dll`, `sl.dlss.dll`, `sl.dlss_d.dll`, `sl.dlss_g.dll`, `sl.reflex.dll`, `sl.pcl.dll`, the `nvngx_dlss*.dll` runtimes (`nvngx_dlssg.dll` is Frame Generation's), `NvLowLatencyVk.dll` (Reflex on Vulkan) and NVIDIA's license texts are kept, in `$FACTORIA_HOME/tools/streamline/2.14.16/` (the profiling DLLs `sl.nvperf` and `sl_nvperf`, the development builds, headers and libraries never are). Shows NVIDIA's license first; it must be accepted ([Vendor SDK licences](#vendor-sdk-licences)). Any computer can install it: the DLLs are copied, never run here | about 276 MB | `--platform windows` of a game whose `render.upscaler`, `render.frameGeneration` or `render.latency` can use DLSS or Reflex (`export.pack.vendorSdks`) |
| `xess` | Intel XeSS 3.0.2 (super resolution, frame generation, XeLL low latency) from the release zip of `github.com/intel/xess`, checked against a SHA-256 compiled into FactorIA (the zip, and each file that is kept): the x64 `libxess.dll`, `libxess_dx11.dll`, `libxess_fg.dll`, `libxell.dll`, `LICENSE.txt` and `third-party-programs.txt`, in `$FACTORIA_HOME/tools/xess/3.0.2/`. Shows Intel's license first; it must be accepted | about 77 MB | `--platform windows` of a game that can use XeSS or XeLL |
| `fidelityfx` | AMD FidelityFX SDK 2.4.0: the signed x64 `amd_fidelityfx_loader`, `upscaler` and `framegeneration` DLLs for DirectX 12 and Vulkan (FSR upscaling and frame generation; not the denoiser or the radiance cache) and `docs/license.md` and `3rdpartynotice.md` at the release's tag, each file checked against its own SHA-256 compiled into FactorIA, in `$FACTORIA_HOME/tools/fidelityfx/2.4.0/`. Shows AMD's license first; it must be accepted. AMD Anti-Lag 2 needs nothing installed | about 160 MB | `--platform windows` of a game that can use FSR |

Everything lands under `$FACTORIA_HOME` (default `~/.factoria`, `%USERPROFILE%\.factoria` on Windows):

```
~/.factoria/
  android/jdk/          Eclipse Temurin 21
  android/sdk/          cmdline-tools/22.0, platform-tools, platforms/android-36, build-tools/35.0.0, licenses/
  android/user/         what Google's tools keep for themselves ($ANDROID_USER_HOME): about 4 MB (sdkmanager's package-list cache) with the pinned tools, about 250 MB if the fallback below applies
  players/<version>/    windows/factoria_player.exe, linux/factoria_player, macos/factoria_player, mobile/, web/ and web-playable/ (only when asked for)
  tools/cmake/          CMake (CMake.app on macOS)
  (the checkout)        build/web-release/player/ and .cache/emsdk/: what `setup webplayer` builds and fetches, inside the engine checkout, not here
  tools/appimage/       appimagetool-<version>-x86_64.AppImage and runtime-<version>-x86_64 (Linux x86_64 only)
  tools/sokol-shdc/     <commit>/sokol-shdc[.exe] (folders of older commits are removed by the next install)
  tools/dxc/            <version>/ bin/ (dxc, dxv; the DLLs on Windows), lib/ (Linux), the LLVM and Microsoft licence files (older versions are removed by the next install)
  tools/streamline/     <version>/ the DLLs flat, with NVIDIA's license texts (the same for xess/ and fidelityfx/; older versions are removed by the next install)
  export.json           machine settings: learns where the JDK and the SDK are (below)
```

Nothing else on the computer changes: no `sudo`, no `PATH`, no registry. A JDK or SDK that is found already (`android.jdk`,
`JAVA_HOME`, `ANDROID_HOME`, Android Studio's) is used and only completed with what is missing, never replaced; Unity Hub's
belongs to Unity and is never touched (FactorIA sets up its own next to it). Only what was installed here is written to
`export.json`. Running a setup again is safe: it skips what is there and says so.

**From the editor.** File > Set Up This Computer... opens a window with the components, their state, what is missing
and an **Install** button each, with a progress bar, **Cancel** and a log while it runs and the report (steps, warnings, next
steps) when it finishes. The Export window and the Platform settings tabs show the button that fixes what their row
lacks, in plain words (**Install Android build tools**, **Download Windows player**, **Download mobile libraries**, **Install CMake**,
**Open App Store (Xcode)**). A button calls `fa::setup_install`, the function behind `factoria setup` and `setup.install`, on a
worker thread: nothing is installed any other way. See [the editor](../editor/EDITOR_SETUP.md#setting-up-this-computer).

**The Android SDK license** is a legal agreement between you and Google. In a terminal `factoria setup android` prints the
text and asks `[y/N]`; without a terminal it refuses (code `license_required`) until `--accept-licenses` says you have read
it (`factoria setup --json` prints the text). In the editor, **Install Android build tools** shows the full text in a dialog
whose **I accept** button stays disabled until you tick that you have read it and accept. The refusal comes before anything
is downloaded. After you agree, the install
records exactly that license (`android/sdk/licenses/android-sdk-license`, the line Google's tools write for it) and nothing
else: it does not run `sdkmanager --licenses`, which would also accept every other license Google lists (previews, Google TV,
system images...).

**The shader compiler.** Custom materials are compiled with sokol-shdc. The factoria downloads (zip, installer, tar.gz,
AppImage) carry it next to `factoria` (`sokol-shdc.exe` on Windows), so a downloaded FactorIA needs no setup for it.
FactorIA looks for it in this order: the file named by `$SOKOL_SHDC`, a `sokol-shdc` next to the `factoria` program (the
downloads), then `$FACTORIA_HOME/tools/sokol-shdc/<commit>/` (what `factoria setup shaders` installs; `<commit>` is the pinned
sokol-tools-bin commit, and the file is checked against its SHA-256 before it is kept). `setup.status` shows which one was
found (`found next to factoria` for the one of the download); a `$SOKOL_SHDC` that names nothing is reported as a problem rather
than ignored. The release checks the file it bundles against the same pin: on Windows and Linux it is the pinned file byte for
byte (unsigned, so its SHA-256 is the one below); on macOS the pinned x86_64 and arm64 files are joined into one universal file
and signed with `factoria`, so only its two halves match the pin. `tools/shaders/compile_shaders.sh` (engine developers) uses the
same pin and the same folder. **Windows Defender may remove `sokol-shdc.exe`.** It has flagged the pinned file as a threat by
mistake (a false positive, `Trojan:Win32/Bearfoos.B!ml`, a guess of Defender's machine-learning model; the file is an unsigned
command-line compiler, and the SHA-256 of the pinned Windows build is
`43d42c2e477bcc5012420f8d9ff641fedc41d552d165397fff4f2e60ba0d2ebb`, so you can check that a file is the one FactorIA pins:
`certutil -hashfile sokol-shdc.exe SHA256` or PowerShell's `Get-FileHash`). If the file vanishes or cannot be read,
`setup.status` says `missing` and the install says why. Restore it from Windows Security > Virus & threat protection > Protection
history (or allow it there), run `factoria setup shaders` to download the pinned file again into `~/.factoria`, or point
`SOKOL_SHDC` at a copy you trust; FactorIA never changes your antivirus settings. A false positive can be reported to Microsoft at
microsoft.com/wdsi/filesubmission. Games never contain sokol-shdc, only the developer's computer needs it: exported games hold
the compiled shaders, and its licences (and those of what it links) are in `factoria docs licenses` and in the
`THIRD_PARTY_NOTICES.txt` of the downloads.

**Which command-line tools.** The install pins revision 22.0 (`kSetupAndroidCmdlineTools` in `fa/tooling/setup.h`), the
newest whose `sdkmanager` is still the classic Java program: `bin/sdkmanager` starts `SdkManagerCli` from `lib/*.jar`, it
fetches only the packages it is asked for and keeps nothing but its package-list cache (about 4 MB) in `android/user`. The
newest revision (23, which Google's list calls `cmdline-tools;latest`) turned `sdkmanager` into a shell script in front of
Google's "Android CLI": it unpacks itself into `android/user` (about 250 MB) on first use, shows Google's terms and sends
Google usage statistics under Google's privacy policy, and `sdkmanager` has no switch for that (the `android` program next to
it has `--no-metrics`). Only when Google's list no longer offers the pinned revision (missing or marked obsolete) does the
install fall back to `cmdline-tools;latest`; it then says so in the `warnings` of its report, and that note, the 250 MB and
the statistics apply. Update FactorIA to get a build that pins a revision that still exists. An SDK you already have (Android
Studio's, `ANDROID_HOME`) keeps the tools it has (`--force` adds the pinned revision next to them, and that one is used);
Google's tools always run with `ANDROID_USER_HOME` inside the FactorIA folder.

**What is trusted.** Downloads come only from `api.adoptium.net` and `github.com/adoptium` (JDK), `dl.google.com` (SDK),
`api.github.com` and `github.com/OxtailGames/FactorIA/releases` (players), `github.com/Kitware/CMake` (CMake) and
`github.com/AppImage` (appimagetool and the runtime; two pinned releases) and `raw.githubusercontent.com/floooh/sokol-tools-bin` (sokol-shdc; one pinned commit); a listing
that points anywhere else is refused. The players' files are also checked where they end up: a download of `players` that
GitHub redirects somewhere other than `https` on `github.com`, `objects.githubusercontent.com` or
`release-assets.githubusercontent.com` is thrown away and fails, and the three small files of the signed list
(`SHA256SUMS`, `SHA256SUMS.sig`, `RELEASE_VERSION`) are refused when they are bigger than they can be, whatever size the
release announces. Every file is checked against the checksum its publisher lists (SHA-256 from Adoptium,
Kitware and, for the players, FactorIA's own signed `SHA256SUMS` of the release, SHA-1 from Google's package list, a SHA-256 compiled into FactorIA for the two AppImage files and for sokol-shdc) before it is unpacked, and a mismatch (code `checksum_mismatch`)
installs nothing (a signature that does not verify too). Archives are unpacked next to their destination and moved into place only when complete, so an
interrupted install never looks installed. The programs used are `curl` (macOS, Windows 10+ and most Linux have it;
`HTTPS_PROXY` is honored), `tar` (macOS, Windows) and `tar` or `unzip` (Linux).

**`players` needs a release.** It downloads the packages of release `v<version>` of `OxtailGames/FactorIA`, the version that
`factoria version` prints. A development build ahead of the last release (no release `v<version>` exists) takes the players of the
newest release instead and says in its `warnings` that their build fingerprint does not match (an export needs `--allow-player-mismatch`);
GitHub's answer for "the newest release" is not signed, so a build of 0.40.0 or newer refuses one older than 0.40.0 (code
`checksum_mismatch`: it has no signed list), and with no release at all it fails with code `no_release`. In both cases build the player on the other OS (docs/design/BUILDING.md, repository only, not in the binary) and pass it with `--player`, or use a downloaded factoria. A
player has to match the factoria that copies it into a game, which is why the folder carries the version.

**The export uses what was installed.** `--player` and `--mobile-dir` still win; then the `mobile/` folder next to
`factoria`; then `players/<version>/` of the FactorIA home (`fa::installed_player`, `fa::installed_mobile_dir`). The Android
toolchain is read from `export.json` (below) and CMake is `fa::find_cmake`: `PATH`, Homebrew, `/Applications/CMake.app`, then
`tools/cmake` (`build_ios.sh` runs `FACTORIA_CMAKE` when it is set, else the CMake the export found, else `cmake` from `PATH`).

**From an AI.** An AI checks, the user installs. `setup.status {"component":"android"}` (MCP tool `setup_status`; it runs
the tools it probes and may fetch the Android license text, so it is not a pure read) returns each component's `state`
(`installed`, `missing`, `partial`, `unsupported`), `problems[]`, `installSizeMb` and, while the Android license is not
accepted, `licenses[]` with its full text. An AI reads that and tells the user what to do: press the editor's **File > Set Up
This Computer...** button for the component or run `factoria setup <component>`. `setup.install` installs software outside the
project and accepts licenses, which is the user's call: it needs `writeAnywhere`, so an MCP client or an AI agent gets
`capability_denied`; only the command line (`factoria setup`, `factoria call setup.install`) and the editor's buttons run it. Its
result is the `steps[]` (each `installed`, `skipped` or `guidance`), `paths`, `nextSteps` and `warnings`; errors carry a `code`
(`license_required`, `checksum_mismatch`, `network`, `no_release`, `cancelled`, `unsupported`, `invalid_argument`, `failed`) and the
steps done before the failure. An install downloads hundreds of megabytes, and `acceptLicenses` is set only by the user who has
read the license text. C++: `fa/tooling/setup.h` (`fa::setup_status`, `fa::setup_install`); the editor's Export window builds its
buttons on it.

Tests: `FACTORIA_SETUP_ONLINE_TESTS=1 ctest -R tooling` also reads the real Google, Adoptium and GitHub listings (a few
hundred KB, nothing is installed) to catch a changed format, or Google dropping the pinned command-line tools revision.

## Platform settings

What an export needs besides the game itself (an icon, the Android version code, a Mac app category, a signing key...)
is set in two places:

- **`factoria.json`** (committed with the game): a top-level `icon` and an `export` object with one object per
  platform. Everything is optional and every field has a default; the file is documented field by field in
  `schemas/project.schema.json` (`factoria api --schema project` prints it; its descriptions are the reference for AIs).
  The editor's [platform pages of the Settings window](../editor/EDITOR_SETUP.md#platform-settings) edits exactly these keys.
- **`~/.factoria/export.json`** (this computer only, never in a project): where the Android SDK and JDK are, and the
  keystore passwords.

The desktop and iOS exports read every field that concerns them (the Desktop and iOS sections below say where each one
goes). Until another platform's export reads a field, setting it changes nothing in that export. `factoria validate`
checks all of them, and the C++ API (`fa/tooling/export_settings.h`, `fa/tooling/icons.h`) reads, writes and applies them.

### Icon

One square image, `"icon": "assets/icon.png"` (project-relative path, forward slashes, inside the project; PNG or JPG;
1024x1024 recommended, at least 512x512). Each platform's export generates what that platform needs from it: the `.icns`
of a macOS app (16 to 1024 px and the @2x sizes), the icon resource of the Windows exe (16 to 256 px), the launcher icons
of Android (mipmaps from 48 to 192 px, a round variant and the adaptive icon), the App Store icon of iOS (1024x1024 with
no transparency) and the PNG of a Linux build. `export.<platform>.icon` replaces it for one platform. No icon at all
means the platform's default icon (and a warning from the export).

No image tool or provider? `assets.draw_icon` draws the icon and the Android foreground from shapes and text
([ASSETS.md](../assets/ASSETS_REVIEW.md#the-game-icon-without-a-provider-assetsdraw_icon)).

The same image is the window icon of the running game on Windows and Linux (title bar and taskbar, also when the game
is started from `factoria run`): the player reads `icon`, or `export.<this platform>.icon`, from `factoria.json` and hands
it to the window in 16 to 256 px. On macOS the Dock icon comes from the `.app`; mobile has no window. A missing or
unreadable icon is a warning in the log, never an error at run time (the export and `factoria validate` do report it).

A smaller or non-square image is accepted with a warning (`factoria validate` shows it); a non-square one is centered on a
transparent square of its longer side. Scaling averages the pixels (premultiplied by alpha, so transparent edges do not
darken) when it shrinks the image, and is bilinear when it enlarges it.

### `export.<platform>`

```json
{
  "icon": "assets/icon.png",
  "export": {
    "macos":   { "category": "public.app-category.games", "minimumSystemVersion": "11.0", "copyright": "Copyright 2026 My Studio",
                 "buildNumber": "7", "entitlements": { "com.apple.security.network.client": true } },
    "linux":   { "categories": ["Game", "ArcadeGame"] },
    "android": { "format": "aab", "minSdk": 26, "targetSdk": 36, "versionCode": 10203,
                 "adaptiveIcon": { "foreground": "assets/icon_fg.png", "background": "#202020" },
                 "permissions": ["android.permission.VIBRATE"],
                 "signing": { "keystore": "keys/upload.keystore", "alias": "upload" } },
    "ios":     { "iconBackground": "#FFFFFF", "teamId": "ABCDE12345", "buildNumber": "7" }
  }
}
```

| Platform | Field | Default | Meaning |
|---|---|---|---|
| all | `icon` | the project's `icon` | Icon of this platform only. |
| macOS | `category` | `public.app-category.games` | `LSApplicationCategoryType` of `Info.plist`. |
| macOS | `minimumSystemVersion` | `11.0` | `LSMinimumSystemVersion`; `major.minor`, 11.0 or newer (the player needs it). |
| macOS | `copyright` | none | `NSHumanReadableCopyright`. |
| macOS | `buildNumber` | the project's `version` | `CFBundleVersion` (`version` stays `CFBundleShortVersionString`): up to three whole numbers separated by dots. App Store Connect wants it to grow with every upload of the Mac App Store package. |
| macOS | `usesNonExemptEncryption` | `false` | `ITSAppUsesNonExemptEncryption` in `Info.plist` (always written, so App Store Connect does not ask about export compliance on every upload). `true` only when the game uses encryption beyond what macOS provides. |
| macOS | `entitlements` | none | Extra entitlements of the Mac App Store signature (`{"com.apple.security.network.client": true}`), merged into the sandbox, plugin and profile entitlements by `sign.macos` with `distribution: "appStore"` ([Mac App Store](EXPORTING_DESKTOP.md#mac-app-store)). Reverse-DNS keys with boolean, string or array values; the sandbox and the identifiers (`com.apple.application-identifier`, `com.apple.developer.team-identifier`, `com.apple.security.inherit`) are not yours to set (the profile gives them). A misspelt well-known key is a warning with a "did you mean". |
| Linux | `categories` | `["Game"]` | `Categories=` of the `.desktop` file (the entries are joined with `;`). |
| Linux | `vulkanPlayer` | `true` | Ship the Vulkan player as the game's executable and the OpenGL player as `<exe>-gl` next to it, which takes over where Vulkan cannot start ([Two players on Linux and Android](../RENDERING.md#two-players-on-linux-and-android)). `false` ships only the OpenGL player. A player found without `factoria_player_vulkan` next to it ships alone. |
| Android | `format` | `apk` | `apk`, `aab` (Google Play bundle) or `gradle` (only the Gradle project). |
| Android | `adaptiveIcon.foreground` | the icon scaled into the safe zone | A 108dp layer (432x432 px recommended): only the inner 66dp circle always stays visible. The default shrinks the icon to 66/108 of the layer over transparency. |
| Android | `adaptiveIcon.background` | `#FFFFFF` | `"#RRGGBB"`, or the path of an image that fills the layer. |
| Android | `adaptiveIcon.monochrome` | none | Single-colour PNG with transparency; Android 13 tints it for themed icons. |
| Android | `versionCode` | from `version`: `1.2.3` is `10203` | Whole number that grows with every Google Play upload. |
| Android | `minSdk` / `targetSdk` | `26` / `36` | API levels; `26 <= minSdk <= targetSdk`. |
| Android | `vulkanPlayer` | `true` | Ship `libfactoria_player_vulkan.so` as the launcher activity and `libfactoria_player.so` in `factoria.engine.GlActivity` (process `:gl`), which takes over where Vulkan cannot start ([Two players on Linux and Android](../RENDERING.md#two-players-on-linux-and-android)). `false` ships only the OpenGL player, which the launcher activity then loads. Prebuilt libraries without the Vulkan one ship the OpenGL player only, with a warning. |
| Android | `headset` | none | `quest`, `pico` or `androidxr`: the app is made for that headset, not for phones ([Android headsets](../EXPORTING.md#android-headsets)). The editor's **Headset** menu; `--headset` wins over it. |
| Android | `permissions` | none | Extra `<uses-permission>` names such as `android.permission.INTERNET`. `android.permission.VIBRATE` (for `input.vibrate`) is always in the manifest. |
| Android | `signing.keystore` / `signing.alias` | none | Release signing key: the keystore file (project-relative or absolute; keystores are better kept outside the repository) and the key's alias. The passwords are never in the project (below). |
| visionOS | `immersion` | `full` | `full` or `mixed`: whether the immersive space of a headset game shows the room. Everything else of the app comes from `export.ios` ([Apple Vision Pro](../EXPORTING.md#apple-vision-pro)). |
| visionOS | `handsPurpose`, `roomPurpose`, `controllersPurpose` | a sentence in English | what the system's sheets tell the player when a headset game asks for their hands, their room (the project's `"xr": {"room", "anchors", "light"}`) or their spatial controllers |
| iOS | `iconBackground` | `#FFFFFF` | The App Store icon cannot be transparent: transparent pixels take this colour, and the PNG is written without an alpha channel. |
| iOS | `teamId` | none | 10-character Apple Team ID for device builds. It is the default of `FA_IOS_DEVELOPMENT_TEAM`: that environment variable, when set, wins. |
| iOS | `buildNumber` | the project's `version` | `CFBundleVersion` (`version` stays `CFBundleShortVersionString`): up to three whole numbers separated by dots. App Store Connect wants it to grow with every upload. |
| iOS | `usesNonExemptEncryption` | `false` | `ITSAppUsesNonExemptEncryption` in `Info.plist`. `true` only when the game uses encryption beyond what iOS provides (HTTPS and other system encryption are exempt). |
| iOS | `privacy` | the engine's entries only | What the game adds to `PrivacyInfo.xcprivacy`: `tracking`, `trackingDomains`, `accessedApis` (`[{"category": "DiskSpace", "reasons": ["E174.1"]}]`), `collectedData` (`[{"type": "PurchaseHistory", "linked": true, "purposes": ["AppFunctionality"]}]`). The categories, reason codes, data types and purposes are in [MOBILE.md](../mobile/MOBILE_PRIVACY.md#store-privacy-forms). Edited in `factoria.json` only (the editor's window leaves it as it is). |
| Windows | `format` | `folder` | `folder`: only `<slug>-windows/`. `msix`: also `<slug>-windows.msix` next to it, the package of the Microsoft Store (`--format msix` wins over it). See [Microsoft Store](EXPORTING_STORES.md#microsoft-store). |
| Windows | `msix.identityName`, `msix.publisher`, `msix.publisherDisplayName` | empty (a placeholder identity) | The package identity, copied from Partner Center > Product identity: `Package/Identity/Name` (like `12345Studio.MyGame`), `Package/Identity/Publisher` (`CN=...`) and the publisher name players see. Without them the package installs on your PC but the Store rejects it. |
| Windows | `msix.displayName`, `msix.description` | the game's name | The name and short description Windows shows. |
| Windows | `msix.backgroundColor` | `transparent` | Tile background: `#RRGGBB` or `transparent`. |
| Windows | `msix.version` | the project's `version` plus `.0` | Four numbers (`1.2.3.0`); the Store needs the fourth to be 0. |
| Windows | `msix.minVersion` | `10.0.17763.0` | Oldest Windows 10 build (version 1809). |
| Windows | `msix.languages` | the project's `localization.languages`, else `["en-us"]` | Language tags the Store lists for the app. |
| All | `export.exclude` (directly in `export`) | `[]` | Project-relative globs no export ships, see [What is shipped](EXPORTING_CONTENTS.md#what-is-shipped-and-what-is-not). |
| Desktop | `export.scriptBytecode` (directly in `export`, not per platform) | `true` | A `--release` export of Linux, Windows or macOS compiles the scripts to bytecode inside `game.pak`; `false` packs them as plain source. See [Scripts as bytecode](EXPORTING_DESKTOP.md#scripts-as-bytecode). |
| Desktop, Web | `export.scriptDebugInfo` (directly in `export`, not per platform) | unset: `false` in a release export (and in the web export), `true` otherwise | Whether the compiled scripts keep their per-function file names and line tables. `false` strips them and the export writes `<slug>-<platform>.scriptmap.json` beside the export for `script.symbolicate`; module names and import specifiers stay in the bytecode. See [Scripts without their map](EXPORTING_DESKTOP.md#scripts-without-their-map). |
| Desktop, Web | `export.pack.codecs` (directly in `export`) | `{}` (each type's default) | The codec of an extension inside `game.pak`: `{".json": "zstd", ".bin": "store"}`. Edited in `factoria.json` only. See [Compression and pack order](EXPORTING_DESKTOP.md#compression-and-pack-order). |
| Desktop, Web | `export.pack.codec` | `"auto"` | `"auto"`, `"lz4"`, `"zstd"` or `"gdeflate"`: the codec of every file `game.pak` would compress (a type stored by default, and an extension in `export.pack.codecs`, keep theirs). `"auto"` keeps each type's default, and packs `gdeflate` for a Windows export with `export.pack.directStorage` on. |
| Windows | `export.pack.directStorage` | `false` | With `export.pack.codec` `"auto"` a Windows export packs its compressed files as `gdeflate`, and a `--release` export copies the DirectStorage DLLs of `factoria setup directstorage` next to the game, which reads those files through DirectStorage (a warning when they are not installed: the game then decodes them on the CPU). See [Compression and pack order](EXPORTING_DESKTOP.md#compression-and-pack-order). |
| Windows | `export.pack.vendorSdks` | `"auto"` | Which vendor SDKs (`setup streamline`, `setup xess`, `setup fidelityfx`) a Windows export copies next to the game, with their license texts in `licenses/<id>/`. `"auto"` ships each installed SDK the project can use (`render.upscaler.mode`, `render.frameGeneration.mode` and `render.latency.mode` in `factoria.json`: `auto`, or `dlss`/`reflex` for Streamline, `xess`/`xell` for XeSS, `fsr` for FidelityFX) and lists the others that are not installed in the next steps; `"none"` ships none; an array such as `["streamline", "xess"]` ships exactly those and fails, naming `factoria setup <id>`, when one is not installed. Other platforms ship nothing. See [Vendor SDK licences](#vendor-sdk-licences). |
| All | `export.keepAssetSource` | `false` | An export strips the embedded source (author, licence, recipe) from the asset files it ships; `true` keeps it. See [Asset source and licence check](../EXPORTING.md#asset-source-and-licence-check). |
| All | `export.licenseCheck` | `"error"` | What an export does about an asset with no licence recorded or a licence that forbids the export: `"error"` stops, `"warn"` reports and goes on, `"off"` does not check. |
| Desktop, Web | `export.pack.useLoadOrder` | `true` | Writes `game.pak` in the order play sessions first read the files (`.factoria/cache/load-order.json`); `false` packs by path. |

Wrong types or values are errors that name the JSON pointer and the fix
(`factoria.json#/export/android/minSdk: minSdk (34) is higher than targetSdk (30) ...`). An unknown key inside
`export` or a platform object is only a warning, with a "did you mean" (`categroy` -> `category`), because a newer engine
may know keys an older one does not. `fa::save_export_settings` patches the text of `icon` and `export` in
`factoria.json` and nothing else: every other key, the key order, the indentation, the array style and the line
endings stay as they are, fields equal to their default are removed, and a save with no change does not touch the file.

### What setup downloads

Every file `factoria setup` downloads itself is listed in one table of the engine (`tools/common/src/setup_pins.cpp`), with
its version, its address and the hash the file is checked against before anything is unpacked; the installers hold no
address of their own, and a test fails when one does. Two downloads are not in the table, and say so here: the toolchain
`emsdk install` fetches (emsdk's own checks) and the Android packages `sdkmanager` fetches (platform-tools, build-tools and
platforms, from `dl.google.com`, checked by `sdkmanager` against Google's repository listing). Only these hosts are used: `github.com`, `raw.githubusercontent.com`,
`api.nuget.org`, `api.adoptium.net` and `dl.google.com`. `setup.status` says, for each installed component, which entries it
came from (`origin`: the entry, its version, the host, and whether the install checked the hash; `unknown` when the
component was installed by an older factoria or by hand). For `players` it also says the release the packages came from
(`release`, `v0.40.0`) and which check was used (`check`: `signed manifest` or `GitHub digest`, see below). The JDK and the Android command-line tools say in `check` the kind of hash their vendor's listing gave (SHA-256, SHA-1), and `version` is the revision that was installed (the newest one when Google no longer lists the pinned 22.0). A JDK or SDK you already had is not listed: only what setup installed is.

| Entry | Component | Version | Host | Checked against | Licence |
|---|---|---|---|---|---|
| `cmake` | `cmake` | 3.31.6 | github.com (Kitware's release) | a SHA-256 in the table, copied once from Kitware's `cmake-3.31.6-SHA-256.txt` (one per OS and CPU) | BSD-3-Clause |
| `emsdk` | `webplayer` | 6.0.10 | github.com (the archive of the commit that tag 6.0.10 of `emscripten-core/emsdk` points at) | a SHA-256 in the table of the tarball GitHub generates for that commit. The commit fixes the files, not the bytes of the tarball: they depend on how GitHub builds archives, so if GitHub changes that, setup stops with `checksum_mismatch` (it never installs an unchecked file) until FactorIA's table takes the new hash. `emsdk install` then downloads the toolchain (clang, node, python...) with emsdk's own checks: that part is not pinned by FactorIA | MIT |
| `appimagetool` | `appimage` | 1.9.1 | github.com | a SHA-256 in the table | MIT |
| `appimage-runtime` | `appimage` | 20251108 | github.com | a SHA-256 in the table | MIT |
| `sokol-shdc` | `shaders` | commit b975d5642093d62e76a1e088bdae945d6d8b8ff2 | raw.githubusercontent.com | a SHA-256 in the table (one per OS and CPU) | that of `floooh/sokol-tools-bin` |
| `ffmpeg` | `ffmpeg` | b6.0 | github.com | a SHA-256 in the table (one per OS and CPU) | GPL-2.0-or-later |
| `directstorage` | `directstorage` | 1.3.0 | api.nuget.org | a SHA-256 in the table | Microsoft's, in the package |
| `dxc` | `dxc` | 1.9.2609 | github.com | a SHA-256 in the table (one per OS and CPU) | LLVM Apache-2.0 with exceptions / NCSA, and Microsoft's |
| `streamline` | `streamline` | 2.14.16 | github.com | a SHA-256 of the zip and of each kept file | NVIDIA's |
| `xess` | `xess` | 3.0.2 | github.com | a SHA-256 of the zip and of each kept file | Intel's |
| `players` | `players` | this factoria's release | github.com (`OxtailGames/FactorIA` releases) | **the release's signed `SHA256SUMS`**: the signature is checked against FactorIA's release keys, then each package against its entry; only a release below 0.40.0, which has no signed list, is checked against GitHub's SHA-256 of the asset | MIT |
| `fidelityfx` | `fidelityfx` | 2.4.0 | raw.githubusercontent.com | a SHA-256 of each file (no archive) | AMD's |
| `jdk` | `android` | 21 (newest) | github.com (the link Adoptium's listing gives; `api.adoptium.net` for the listing) | **the vendor's checksum**: Adoptium's listing gives the SHA-256 of the build, over HTTPS. Not pinned, on purpose: a pinned build would stay on one JDK patch release and miss its security fixes | GPL-2.0 with the Classpath Exception |
| `android-cmdline-tools` | `android` | 22.0 | dl.google.com | **the vendor's checksum**: Google's repository listing gives the SHA-1 (the only hash it publishes) of the pinned revision. A table hash would have to be changed with every re-upload of Google's. When Google no longer lists revision 22.0, setup takes the newest revision the listing has, checked the same way | Android SDK License Agreement |

The `players` component downloads the release assets of FactorIA itself (`github.com/OxtailGames/FactorIA`). Every release
from 0.40.0 on carries `SHA256SUMS` (the SHA-256 of each package and of `RELEASE_VERSION`), `SHA256SUMS.sig` (its signature, made
with a FactorIA release key) and `RELEASE_VERSION` (the tag, a few bytes; its hash is in the signed list, so the tag is signed
too); the public keys are compiled into factoria, [GETTING_STARTED.md](../GETTING_STARTED.md#check-your-download)).
Setup downloads the three first, checks the signature, checks that `RELEASE_VERSION` equals the release it asked for (a signed
list of another release, replayed under this tag, is refused), and compares the SHA-256 of each package it downloads with the
entry of its own name; the size the release lists must match too. A package the list does not name, a list or signature that does not verify
(a release signed with a key this factoria does not know too), a size or hash that differs (a file bigger than its limit too, and so is any JSON listing or licence text setup reads that is over 4 MB, or Google's Android SDK package list over 16 MB): code `checksum_mismatch`, an
error that names the file, the hash the list has and the hash that arrived, and a link to the release's page; nothing is
installed. (A listing over its size says the address it came from and to try again later: the server may be sending an error page or a list that changed.) A release below 0.40.0 has no such list: setup then compares the SHA-256 GitHub shows for the package (the
install says so in its warnings), and when GitHub shows none the install is refused before anything is downloaded; a size is
never the only check. The list is never optional from 0.40.0 on: a release of 0.40.0 or newer (or a tag that is not a version)
whose list, signature or `RELEASE_VERSION` is missing is refused with `checksum_mismatch`, so deleting the files cannot lower
the check. The first address must be `https` on a release folder of this repository on `github.com`, and GitHub's
redirects may only lead to `https` addresses; the signed list, not the host, is what proves the bytes are the release's.
`setup.status` says which check an install used (`origin[].check`: `signed manifest` or
`GitHub digest`) and the release it came from (`origin[].release`).

### Vendor SDK licences

The DLLs of `setup streamline`, `setup xess` and `setup fidelityfx` are not part of FactorIA: they are the vendors' own
redistributable files, downloaded when you ask and checked against a SHA-256 FactorIA's maintainers pinned (no vendor
publishes checksums). Each comes with a license between you and the vendor. The install shows its text first (the same text
`setup.status` lists under `components[].licenses`), in a terminal asks `[y/N]` (the editor's Set up this computer page opens
a dialog with an "I accept" checkbox), and refuses with the code `license_required` until you pass `--accept-licenses`
(`setup.install` `acceptLicenses: true`) after reading it. An AI must ask you before it does. Nothing is downloaded before
you accept. `--force` installs again, so it asks again too: `factoria setup streamline --force` in a terminal shows the license
and asks `[y/N]`, and without a terminal it refuses with `license_required` until you pass `--force --accept-licenses`
(`setup.install` `{"force": true, "acceptLicenses": true}`), also when you accepted before; the install that is there stays
until the new one is complete.

What an install does with the disk: it unpacks only the files of the table from the vendor's archive (the Streamline zip holds
500 files and 500 MB, some nested deep enough to pass Windows' 260-character path limit under a long user folder), checks each one
against its own pinned SHA-256, and keeps them in `<home>/tools/<id>/<version>/`. It needs free space in `<home>/staging` while it
runs: about 550 MB for Streamline (a 276 MB download, 116 MB unpacked, and the copy it keeps), 300 MB for XeSS and 200 MB for
FidelityFX; `setup.status` says so, and a failed download, unpack or copy repeats it. The folders of older pinned versions (a
folder named like a version, lower than the current one) are removed once the new one is in place. A replaced install that
Windows could not delete (a program had a file open) stays as `<version>.old-<pid>-<n>`; the next install removes it when its
version is not newer than the current one and the process `<pid>` is this one or no longer runs. A newer version's folder (a
newer factoria that shares the home) and any other folder under `tools/<id>/` are left alone. An export checks the installed files
against the pinned SHA-256 before it does anything else (about 120 MB are read for Streamline): a file that is missing, cut
short or changed fails the export naming the file, and `factoria setup <id> --force` installs it again.

- **NVIDIA Streamline (DLSS, Frame Generation, Reflex)**: the NVIDIA RTX SDKs license lets a game redistribute the DLLs only
  as part of the game. Before the game's commercial release you must notify NVIDIA
  (<https://developer.nvidia.com/sw-notification>); the game must credit NVIDIA and show its marks (in its credits, and on a
  splash screen or about box for DLSS); DLSS runs on systems with NVIDIA GPUs only. A Windows export that ships Streamline
  repeats this in its next steps and copies NVIDIA's license texts to `licenses/streamline/`.
- **Intel XeSS (XeSS, XeSS-FG, XeLL)**: keep Intel's copyright notice and license terms (`LICENSE.txt`,
  `third-party-programs.txt`) with the game, which the export does in `licenses/xess/`.
- **AMD FidelityFX SDK (FSR)**: binary redistribution with AMD's copyright notice and conditions (`license.md`,
  `3rdpartynotice.md`), copied to `licenses/fidelityfx/`. AMD Anti-Lag 2 needs nothing installed.

`export.pack.vendorSdks` (default `"auto"`) decides what a Windows export ships; the DLLs go next to the game's executable,
the license texts under `licenses/<id>/` (ship that folder with the game). Whether a game can use an SDK is read from
`factoria.json` (`render.upscaler.mode`, `render.frameGeneration.mode`, `render.latency.mode`; a missing key means no; the
frame generation settings are the frame generation package's: until it is in, the key is read but nothing sets it); when the
project can use one that is not installed, the export says so in its next steps and the game runs with what it has.

### Machine settings: `~/.factoria/export.json`

`%USERPROFILE%\.factoria\export.json` on Windows; `FACTORIA_HOME` moves it into that folder (`$FACTORIA_HOME/export.json`,
where `factoria setup` installs too) and `FACTORIA_EXPORT_CONFIG` names another file, winning over both. Keys this version
does not know are kept when the file is saved. `factoria setup android` fills in `android.jdk` and `android.sdk` for what it installs.

```json
{
  "format": "factoria.export-config/1",
  "android": { "sdk": "/Users/me/Library/Android/sdk", "jdk": "/path/to/jdk", "keystorePassword": "...", "keyPassword": "..." },
  "sign": { "macos": { "identity": "Developer ID Application: Ada Lovelace (ABCDE12345)", "notaryProfile": "factoria-notary" } }
}
```

| Key | Meaning |
|---|---|
| `android.sdk` | Folder of the Android SDK. Empty = look for it (below). `~/` is the home folder. |
| `android.jdk` | Folder of a JDK 17 or newer (the one that contains `bin/java` and `release`). Empty = look for it. |
| `android.keystorePassword` | Password of the keystore. `FACTORIA_ANDROID_KEYSTORE_PASSWORD` wins over it. |
| `android.keyPassword` | Password of the signing key. `FACTORIA_ANDROID_KEY_PASSWORD` wins over it; when neither is set the keystore password is used. |
| `sign.macos.identity` | The certificate `sign.macos` signs with (`Developer ID Application: Your Name (TEAMID)`). The `identity` argument and `FACTORIA_MACOS_SIGN_IDENTITY` win over it. Not a secret. |
| `sign.windows.pfx` | The code-signing certificate (`.pfx`) `sign.windows` signs with. The `pfx` argument and `FACTORIA_WINDOWS_PFX` win over it. The password is only read from `FACTORIA_WINDOWS_PFX_PASSWORD`. |
| `sign.macos.keychain` | A keychain file that holds the certificate. `FACTORIA_MACOS_KEYCHAIN` and the `keychain` argument win over it. |
| `sign.macos.notaryProfile` | The notarytool keychain profile (`xcrun notarytool store-credentials <name>`). `FACTORIA_NOTARY_PROFILE` and the `keychainProfile` argument win over it. |
| `sign.macos.appStoreIdentity` | The certificate of `distribution: "appStore"` (`Apple Distribution: ...` or `3rd Party Mac Developer Application: ...`). The `identity` argument and `FACTORIA_MACOS_APPSTORE_IDENTITY` win over it. |
| `sign.macos.installerIdentity` | The certificate that signs the `.pkg` (`3rd Party Mac Developer Installer: ...` or `Mac Installer Distribution: ...`). The `installerIdentity` argument and `FACTORIA_MACOS_INSTALLER_IDENTITY` win over it. |

The file is written with owner-only permissions on macOS and Linux because it can hold passwords (loading it warns when
other users can read it). Passwords never go in `factoria.json` or in the files of an export. The Apple ID password of
notarization is the one secret `sign.macos` takes, and only from the environment (`FACTORIA_APPLE_APP_PASSWORD`), never from this file. A secret is also never an
argument of a program FactorIA starts (the process list shows those): see [Secrets and the process list](EXPORTING_STORES.md#secrets-and-the-process-list).

### Finding the Android toolchain

`fa::find_android_toolchain` (it only looks at folders; it starts no process) picks, in order, the first folder that
qualifies:

| | Order | A folder qualifies when |
|---|---|---|
| JDK | `android.jdk`, `JAVA_HOME`, the JDK of `factoria setup android` (`<FactorIA home>/android/jdk`), Android Studio's bundled JDK (macOS `/Applications/Android Studio.app/Contents/jbr/Contents/Home`, Windows `%ProgramFiles%\Android\Android Studio\jbr`, Linux `/opt/android-studio/jbr`, `~/android-studio/jbr`), then Unity Hub's Android JDK (`.../Unity/Hub/Editor/<newest version first>/.../AndroidPlayer/OpenJDK`) | it has `bin/java` and `bin/javac`, and its `release` file says Java 17 or newer (`JAVA_VERSION="17.0.9"`) |
| SDK | `android.sdk`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`, the SDK of `factoria setup android` (`<FactorIA home>/android/sdk`), the usual folder (macOS `~/Library/Android/sdk`, Windows `%LOCALAPPDATA%\Android\Sdk`, Linux `~/Android/Sdk`), then Unity Hub's `AndroidPlayer/SDK` | it has `platform-tools/`, `platforms/` or `licenses/` |

A folder you named (in the file or an environment variable) that does not qualify is skipped with a warning when a later
one does, and is reported as the problem when none does. A missing JDK or SDK is a *problem* that says what to run
(`factoria setup android` installs both; otherwise Android Studio, or a JDK 17+ from adoptium.net, or the command-line tools) and where to set the folder (Platform settings >
Android in the editor, `~/.factoria/export.json`, or the environment variable). An SDK without accepted licenses
(`licenses/android-sdk-license`) only gets a warning: Gradle cannot download a missing SDK platform until you run
`sdkmanager --licenses`.

### Release keys

A release export of a desktop game, a web page, an Android app or an iOS app signs the game's pack (`export.protect.sign`, on by default) and encrypts it when
`export.protect.encrypt` is true ([Protecting the game files](EXPORTING_DESKTOP.md#protecting-the-game-files) says what that stops
and what it costs). Two keys do that, one pair per project, and they live OUTSIDE the project so that they never reach version
control or a shipped file (the exported player carries a copy of what it needs to open the pack):

| Key | File | What it is |
| --- | --- | --- |
| Pack key | `pack.key` | 32 random bytes (64 hex characters): the key `game.pak` is encrypted with |
| Signing key | `signing.key` | the Ed25519 seed (64 hex characters) that signs the pack; the player carries the public half |

The folder is `~/.factoria/keys/projects/<name>/` (`%USERPROFILE%\.factoria\...` on Windows; `FACTORIA_HOME` moves the whole
`.factoria` folder). `<name>` is the project's `id` from `factoria.json` with every character other than letters, digits, `.`, `_`
and `-` turned into `_`, a hash of the exact id added when that changed anything or when the id has an upper-case letter (so two
ids never share a folder, not even on macOS and Windows, whose file systems ignore case), and `_` in
front of a name Windows reserves. A project with no `id` has no key store: set one first (unless every key the export needs comes from the environment, below). On macOS and Linux the key folder is
readable by its owner only (0700) and the files are 0600; on Windows the folder lives in your user profile, whose permissions
(ACL) already keep other accounts out, and FactorIA does not change them.
A key store inside the project folder is refused (a `FACTORIA_HOME` pointing into the repository would commit the keys). A path that cannot be resolved (for example a loop of symbolic links) counts as inside the project and is refused as well.

```bash
factoria call project.keys '{"action":"status"}'      # paths, whether each key exists, where it comes from, the public key and its id
factoria call project.keys '{"action":"create"}'      # makes the missing keys; never replaces one
```

`status` never prints a secret (the public key and its id are public). A key is also made the first time a release export needs it,
and that export's next steps say so: back the folder up.

**Back the folder up.** A key is never replaced, because every copy of the game already out was made with it. Lose the signing key
and the next version needs a new one, which the installs already out there do not trust. Lose the pack key and the packs you shipped
cannot be rebuilt identically (the games installed keep running: each carries its own copy of the key).

**CI has no key store**: the environment wins over the files, one key at a time.

| Variable | Value |
| --- | --- |
| `FACTORIA_PACK_KEY` | the pack key, 64 hex characters |
| `FACTORIA_PACK_SIGNING_SEED` | the signing seed, 64 hex characters |

A variable that is set but is not 64 hex characters is an error that says its length and where the first wrong character is (never
the value), and does not fall back to the file: a CI with a broken secret must not sign with another key. To move the keys to a CI
secret store, write both lines to a file with `factoria call project.keys '{"action":"exportEnv","file":"<a path outside the project>"}'`
(the file is readable by its owner only, and the command is for the CLI: an AI over MCP cannot ask for it), paste the lines into
the secret store and delete the file.
