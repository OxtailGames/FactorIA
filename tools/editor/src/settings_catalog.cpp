// The one table of the Settings window: its pages, every setting (name, what it does, the key that keeps it) and the
// search over them. A page draws its rows from here by id, so what the search finds is what a page shows.
#include <algorithm>
#include <cctype>

#include "settings_window.h"

namespace fa::editor {

using namespace toolui;

namespace {

// Page: id, group, title, the window it was in, the alias of its entry.
#define FA_PAGES(X)                                                                                                    \
    X("general", Project, "General", "Platform Settings General", "platform:tab:general")                              \
    X("windows", Project, "Windows", "Platform Settings Windows Export", "platform:tab:windows")                       \
    X("macos", Project, "macOS", "Platform Settings macOS Export", "platform:tab:macos")                               \
    X("linux", Project, "Linux", "Platform Settings Linux Export", "platform:tab:linux")                               \
    X("android", Project, "Android", "Platform Settings Android Export Signing", "platform:tab:android")               \
    X("ios", Project, "iOS", "Platform Settings iOS Export", "platform:tab:ios")                                       \
    X("graphics", Project, "Graphics", "Graphics window", "set:page:graphics")                                         \
    X("trust", Project, "Project trust", "Project Trust", "set:page:trust")                                            \
    X("editorfiles", Project, "Editor extensions", "Project windows inspector actions drawings editors",               \
      "set:page:editorfiles")                                                                                          \
    X("setup", Computer, "Set up this computer", "Set Up This Computer", "set:page:setup")                             \
    X("interface", Editor, "Interface", "Editor settings Preferences", "set:page:interface")                           \
    X("feedback", Editor, "Feedback", "Feedback Settings sharing GitHub engine developers", "set:page:feedback")       \
    X("roles", Ai, "Roles", "AI Settings Roles provider model effort context", "aiset:tab:roles")                      \
    X("assets", Ai, "Assets", "AI Settings Assets image provider keys sites spending limits", "aiset:tab:assets")      \
    X("extensions", Ai, "Extensions", "AI Settings Extensions plugins skills hooks MCP trust", "aiset:tab:extensions") \
    X("savers", Ai, "Token savers", "AI Settings Extensions loop guard TokenEconomizer retrospective",                 \
      "aiset:tab:savers")                                                                                              \
    X("agents", Ai, "Agent permissions", "AI Settings Agents Permission mode", "aiset:tab:agents")                     \
    X("memory", Ai, "Memory", "AI Memory window project facts decisions preferences", "mem:tab")                       \
    X("tools", Ai, "Tool servers", "AI Settings External tools MCP servers Scenario", "aiset:tab:tools")

// Setting: id (its page first), name, what it does, its key in the file that keeps it.
#define FA_ROWS(X)                                                                                                     \
    X("general.icon", "Icon",                                                                                          \
      "A square PNG or JPG (1024x1024 recommended, at least 512x512) that becomes the icon of every platform. A "      \
      "platform's own page can use another picture.",                                                                  \
      "icon")                                                                                                          \
    X("general.name", "Name", "factoria.json: name. The name of the app on every platform.", "name")                   \
    X("general.id", "Id",                                                                                              \
      "factoria.json: id. The reverse-DNS identifier (com.example.mygame): Android's applicationId and iOS's bundle "  \
      "id.",                                                                                                           \
      "id")                                                                                                            \
    X("general.version", "Version",                                                                                    \
      "factoria.json: version. Android's versionName and, unless you set one, the numbers behind its versionCode.",    \
      "version")                                                                                                       \
    X("general.orientation", "Orientation",                                                                            \
      "factoria.json: display.orientation. landscape, portrait or any (phones).", "display.orientation")               \
    X("general.resolution", "Design resolution", "factoria.json: display.width and display.height.",                   \
      "display.width display.height")                                                                                  \
    X("general.setup", "This computer",                                                                                \
      "Exporting needs a few things that are not part of the game: the Android build tools, the players of the other " \
      "platforms, CMake and Xcode. FactorIA can install them for you.",                                                \
      "")                                                                                                              \
    X("windows.icon", "Icon",                                                                                          \
      "factoria.json: export.windows.icon. The icon of the .exe and of the game window. Empty: the game icon.",        \
      "export.windows.icon")                                                                                           \
    X("windows.format", "Format",                                                                                      \
      "factoria.json: export.windows.format. folder: only the folder. msix: also <name>-windows.msix next to it. "     \
      "The Export window's format menu changes this same setting.",                                                    \
      "export.windows.format")                                                                                         \
    X("windows.identityName", "Identity name",                                                                         \
      "factoria.json: export.windows.msix.identityName. Package/Identity/Name of Partner Center (Product identity), "  \
      "e.g. 12345MyStudio.MyGame.",                                                                                    \
      "export.windows.msix.identityName")                                                                              \
    X("windows.publisher", "Publisher",                                                                                \
      "factoria.json: export.windows.msix.publisher. Package/Identity/Publisher of Partner Center, copied exactly "    \
      "(CN=...).",                                                                                                     \
      "export.windows.msix.publisher")                                                                                 \
    X("windows.publisherDisplayName", "Publisher name",                                                                \
      "factoria.json: export.windows.msix.publisherDisplayName. The publisher name players see "                       \
      "(Package/Properties/PublisherDisplayName).",                                                                    \
      "export.windows.msix.publisherDisplayName")                                                                      \
    X("windows.displayName", "Display name",                                                                           \
      "factoria.json: export.windows.msix.displayName. The name of the app in the Start menu. Empty: the game's "      \
      "name.",                                                                                                         \
      "export.windows.msix.displayName")                                                                               \
    X("windows.description", "Description",                                                                            \
      "factoria.json: export.windows.msix.description. The short description Windows shows. Empty: the display name.", \
      "export.windows.msix.description")                                                                               \
    X("windows.backgroundColor", "Tile color",                                                                         \
      "factoria.json: export.windows.msix.backgroundColor. #RRGGBB or transparent.",                                   \
      "export.windows.msix.backgroundColor")                                                                           \
    X("windows.version", "Package version",                                                                            \
      "factoria.json: export.windows.msix.version. Four numbers (1.2.3.0); the Store needs the fourth to be 0. "       \
      "Empty: the game's version with .0 added.",                                                                      \
      "export.windows.msix.version")                                                                                   \
    X("windows.minVersion", "Minimum Windows",                                                                         \
      "factoria.json: export.windows.msix.minVersion. The oldest Windows 10 build (10.0.17763.0 = version 1809).",     \
      "export.windows.msix.minVersion")                                                                                \
    X("macos.icon", "Icon",                                                                                            \
      "factoria.json: export.macos.icon. The icon of the .app (an .icns with 16 to 1024 px and the @2x sizes). "       \
      "Empty: the game icon.",                                                                                         \
      "export.macos.icon")                                                                                             \
    X("macos.category", "Category",                                                                                    \
      "factoria.json: export.macos.category (LSApplicationCategoryType in Info.plist). The Mac App Store category of " \
      "the app; pick one of Apple's game categories or type another one.",                                             \
      "export.macos.category")                                                                                         \
    X("macos.minimumSystemVersion", "Minimum macOS",                                                                   \
      "factoria.json: export.macos.minimumSystemVersion. The oldest macOS the app runs on, as major.minor. 11.0 is "   \
      "the lowest: the player needs macOS 11.",                                                                        \
      "export.macos.minimumSystemVersion")                                                                             \
    X("macos.copyright", "Copyright",                                                                                  \
      "factoria.json: export.macos.copyright. The notice shown in the app's About information. Empty: none.",          \
      "export.macos.copyright")                                                                                        \
    X("macos.buildNumber", "Build number",                                                                             \
      "factoria.json: export.macos.buildNumber (CFBundleVersion). Up to three whole numbers separated by dots, e.g. "  \
      "42 or 1.2.3; the Mac App Store needs it to grow with every upload of the same version. Empty: the game's "      \
      "version. The sandbox capabilities (export.macos.entitlements) are edited in factoria.json.",                    \
      "export.macos.buildNumber")                                                                                      \
    X("linux.icon", "Icon",                                                                                            \
      "factoria.json: export.linux.icon. The PNG of the build (256 px) and the window icon. Empty: the game icon.",    \
      "export.linux.icon")                                                                                             \
    X("linux.categories", "Categories",                                                                                \
      "factoria.json: export.linux.categories. The menu categories of the .desktop file (its Categories= line; the "   \
      "entries are joined with ';'). Default: Game.",                                                                  \
      "export.linux.categories")                                                                                       \
    X("android.format", "Format",                                                                                      \
      "factoria.json: export.android.format. What the export produces: an APK, an AAB (Google Play bundle) or only "   \
      "the Gradle project. The Export window's format menu changes this same setting.",                                \
      "export.android.format")                                                                                         \
    X("android.headset", "Headset",                                                                                    \
      "factoria.json: export.android.headset. The headset the app is made for: its manifest, processors, SDK levels "  \
      "and the checks of its shop (docs/EXPORTING.md, Android headsets). For the game to start in the headset, "       \
      "factoria.json needs \"xr\": {\"start\": \"auto\"}.",                                                            \
      "export.android.headset")                                                                                        \
    X("android.versionCode", "Version code",                                                                           \
      "factoria.json: export.android.versionCode. A whole number that must grow with every upload to Google Play. 0: " \
      "derived from the game's version (1.2.3 becomes 10203).",                                                        \
      "export.android.versionCode")                                                                                    \
    X("android.minSdk", "Minimum Android",                                                                             \
      "factoria.json: export.android.minSdk. The lowest Android API level the app installs on. 26 (Android 8.0) is "   \
      "the lowest; it must not be above the target.",                                                                  \
      "export.android.minSdk")                                                                                         \
    X("android.targetSdk", "Target Android",                                                                           \
      "factoria.json: export.android.targetSdk (also the compileSdk). The Android API level the app is built and "     \
      "tested against. Default 36; Google Play asks for a recent one for new apps and updates.",                       \
      "export.android.targetSdk")                                                                                      \
    X("android.permissions", "Permissions",                                                                            \
      "factoria.json: export.android.permissions. Extra <uses-permission> entries for what the game's scripts or "     \
      "features need (the engine itself needs none).",                                                                 \
      "export.android.permissions")                                                                                    \
    X("android.icon", "Icon",                                                                                          \
      "factoria.json: export.android.icon. The launcher icons (48 to 192 px, round and square) are generated from "    \
      "it unless the adaptive icon says otherwise. Empty: the game icon.",                                             \
      "export.android.icon")                                                                                           \
    X("android.foreground", "Adaptive foreground",                                                                     \
      "factoria.json: export.android.adaptiveIcon.foreground. The 108dp foreground layer of the adaptive icon "        \
      "(Android 8+): a square PNG of the whole layer (432x432 recommended) on a transparent background; only its "     \
      "inner 66dp circle is sure to stay visible. Empty: the icon scaled into that safe zone.",                        \
      "export.android.adaptiveIcon.foreground")                                                                        \
    X("android.background", "Adaptive background",                                                                     \
      "factoria.json: export.android.adaptiveIcon.background. The layer behind the foreground: a colour, or an image " \
      "(432x432 recommended) that fills it. Default: white.",                                                          \
      "export.android.adaptiveIcon.background")                                                                        \
    X("android.monochrome", "Monochrome icon",                                                                         \
      "factoria.json: export.android.adaptiveIcon.monochrome. Optional single-colour PNG with transparency (432x432 "  \
      "recommended) that Android 13+ tints for themed icons. Empty: the icon is not themed.",                          \
      "export.android.adaptiveIcon.monochrome")                                                                        \
    X("android.keystore", "Keystore",                                                                                  \
      "factoria.json: export.android.signing.keystore. The keystore file (.keystore or .jks) that signs release "      \
      "builds: project-relative, or absolute (keystores are better kept outside the repository).",                     \
      "export.android.signing.keystore")                                                                               \
    X("android.alias", "Key alias",                                                                                    \
      "factoria.json: export.android.signing.alias. The alias of the signing key inside the keystore (the -alias "     \
      "given to keytool), e.g. upload.",                                                                               \
      "export.android.signing.alias")                                                                                  \
    X("android.passwords", "Passwords",                                                                                \
      "Never stored in the project. They come from the FACTORIA_ANDROID_KEYSTORE_PASSWORD and "                        \
      "FACTORIA_ANDROID_KEY_PASSWORD environment variables, or from this computer's settings.",                        \
      "")                                                                                                              \
    X("android.jdk", "JDK folder",                                                                                     \
      "~/.factoria/export.json: android.jdk. The folder of a JDK 17 or newer (it holds bin/java). Empty: FactorIA "    \
      "looks at JAVA_HOME, Android Studio's bundled JDK and Unity Hub's.",                                             \
      "android.jdk")                                                                                                   \
    X("android.sdk", "Android SDK folder",                                                                             \
      "~/.factoria/export.json: android.sdk. The folder of the Android SDK. Empty: FactorIA looks at ANDROID_HOME, "   \
      "the usual Android Studio folder and Unity Hub's.",                                                              \
      "android.sdk")                                                                                                   \
    X("android.found", "Found",                                                                                        \
      "What an Android export would use now, with this computer's settings (searching folders only: nothing is "       \
      "started).",                                                                                                     \
      "")                                                                                                              \
    X("android.remember", "Remember passwords",                                                                        \
      "Keeps the signing passwords on this computer, in plain text, readable only by you. Untick it to remove them "   \
      "from the file (the environment variables still work). Never put them in the project.",                          \
      "android.keystorePassword android.keyPassword")                                                                  \
    X("android.storePassword", "Keystore password",                                                                    \
      "~/.factoria/export.json: android.keystorePassword. The FACTORIA_ANDROID_KEYSTORE_PASSWORD environment "         \
      "variable wins over it.",                                                                                        \
      "android.keystorePassword")                                                                                      \
    X("android.keyPassword", "Key password",                                                                           \
      "~/.factoria/export.json: android.keyPassword (optional). The FACTORIA_ANDROID_KEY_PASSWORD environment "        \
      "variable wins over it. Without one the keystore password is used.",                                             \
      "android.keyPassword")                                                                                           \
    X("ios.icon", "Icon",                                                                                              \
      "factoria.json: export.ios.icon. The App Store icon (1024x1024, no transparency) is made from it. Empty: the "   \
      "game icon.",                                                                                                    \
      "export.ios.icon")                                                                                               \
    X("ios.iconBackground", "Icon background",                                                                         \
      "factoria.json: export.ios.iconBackground. The App Store rejects icons with transparency, so transparent "       \
      "pixels of the icon take this colour. Default: white.",                                                          \
      "export.ios.iconBackground")                                                                                     \
    X("ios.teamId", "Team ID",                                                                                         \
      "factoria.json: export.ios.teamId. Your Apple developer Team ID (10 capital letters and digits, at "             \
      "developer.apple.com/account under Membership details), used to sign device builds. Default: the "               \
      "FA_IOS_DEVELOPMENT_TEAM environment variable, which wins when it is set.",                                      \
      "export.ios.teamId")                                                                                             \
    X("ios.buildNumber", "Build number",                                                                               \
      "factoria.json: export.ios.buildNumber (CFBundleVersion). Up to three whole numbers separated by dots, e.g. "    \
      "42 or 1.2.3; it must grow with every App Store upload of the same version. Empty: the game's version.",         \
      "export.ios.buildNumber")                                                                                        \
    X("graphics.preset", "Preset",                                                                                     \
      "render.graphicsPreset. low, medium, high and ultra lower what the scenes ask for (shadows, ambient "            \
      "occlusion, reflections, level-of-detail distances...), never raise it; custom, the default, is no layer: "      \
      "the game looks as its author made it.",                                                                         \
      "render.graphicsPreset")                                                                                         \
    X("graphics.upscalerMode", "Upscaler",                                                                             \
      "render.upscaler.mode. stretch is the plain blit (the default); spatial is our edge-adaptive upscale plus "      \
      "sharpen; temporal accumulates jittered frames; metalfx is Apple's MetalFX (Metal only); dlss, xess and fsr "    \
      "are NVIDIA DLSS, Intel XeSS and AMD FSR 3.1 (Windows, each needs its SDK: `factoria setup streamline`, "        \
      "`xess` or `fidelityfx`); auto takes the GPU maker's own SDK when it is installed, else the best this GPU "      \
      "draws. A mode the GPU cannot draw draws as the next best one; read window.upscaler.effectiveMode in a "         \
      "script for what draws.",                                                                                        \
      "render.upscaler.mode")                                                                                          \
    X("graphics.upscalerQuality", "Upscaler quality",                                                                  \
      "render.upscaler.quality. How much smaller than the window the frame is drawn: native 1, quality 1/1.5, "        \
      "balanced 1/1.7, performance 1/2, ultraPerformance 1/3 of its width and height.",                                \
      "render.upscaler.quality")                                                                                       \
    X("graphics.sharpness", "Sharpness",                                                                               \
      "render.upscaler.sharpness, 0 to 1. The contrast-adaptive sharpen of the spatial and temporal modes; the "       \
      "plain stretch has none.",                                                                                       \
      "render.upscaler.sharpness")                                                                                     \
    X("graphics.dynEnabled", "Dynamic resolution",                                                                     \
      "render.dynamicResolution.enabled. The render scale follows the frame time so the game holds the target: it "    \
      "multiplies into the render scale and the upscaler's quality, between the two scales below, in steps and at "    \
      "most twice a second. Off (the default) draws at the fixed render scale. It runs in the player, not in the "     \
      "editor's own viewport.",                                                                                        \
      "render.dynamicResolution.enabled")                                                                              \
    X("graphics.dynTarget", "Target frame time",                                                                       \
      "render.dynamicResolution.targetMs. The frame time to hold: 33.3 is 30 fps, 16.7 is 60 fps, 8.3 is 120 fps "     \
      "(4 to 100). 0, the default, follows one refresh of the display (the OS's rate, else an estimate from the "      \
      "frame times, else 60 Hz).",                                                                                     \
      "render.dynamicResolution.targetMs")                                                                             \
    X("graphics.dynMin", "Minimum scale",                                                                              \
      "render.dynamicResolution.minScale, 0.25 to 1. The smallest share of the render size's width and height the "    \
      "controller may use; 0.5 is a quarter of the pixels.",                                                           \
      "render.dynamicResolution.minScale")                                                                             \
    X("graphics.dynMax", "Maximum scale",                                                                              \
      "render.dynamicResolution.maxScale, 0.25 to 1. The largest share, and where the controller starts.",             \
      "render.dynamicResolution.maxScale")                                                                             \
    X("graphics.latMode", "Latency mode",                                                                              \
      "render.latency.mode. off (the default) paces nothing. auto takes the SDK of the GPU's maker when it can "       \
      "run (AMD Anti-Lag 2, Intel XeLL, NVIDIA Reflex), else the engine's own pacing. reflex, antilag2 and xell "      \
      "name one SDK; a mode this machine cannot run is greyed out with the reason, and a run falls back to the "       \
      "engine's own pacing. Only a run of the game paces: the editor's own viewport never does.",                      \
      "render.latency.mode")                                                                                           \
    X("graphics.latBoost", "Latency boost",                                                                            \
      "render.latency.boost. Keeps the GPU clocks up while the game waits, for less latency at more power (Reflex "    \
      "and XeLL). Anti-Lag 2, the engine's own pacing and off have no such switch.",                                   \
      "render.latency.boost")                                                                                          \
    X("graphics.fgMode", "Frame generation",                                                                           \
      "render.frameGeneration.mode. off (the default) loads no SDK. auto takes the SDK of the GPU's maker when it "    \
      "can run (NVIDIA DLSS, AMD FSR 3, Intel XeSS). dlss, fsr and xess name one SDK; a mode this machine cannot "     \
      "run is greyed out with the reason, and a run shows the rendered frames only. A generated frame sits "           \
      "between two rendered ones, so the display shows more frames than the game renders. It runs only in a game "     \
      "window on Direct3D 12 or Vulkan with the temporal upscaler (a render scale below 1), and a provider takes "     \
      "part in making the window, so it is chosen when the game starts. The editor's own viewport never generates.",   \
      "render.frameGeneration.mode")                                                                                   \
    X("graphics.fgMinFps", "Minimum base fps",                                                                         \
      "render.frameGeneration.minBaseFps (0 to 1000). The frame rate the game renders at, generated frames not "       \
      "counted, below which generation switches off: a generated frame between two slow ones adds delay and shows "    \
      "artefacts. It comes back at 10% above. 0 never switches off.",                                                  \
      "render.frameGeneration.minBaseFps")                                                                             \
    X("graphics.rtEnabled", "Ray tracing",                                                                             \
      "render.rayTracing.enabled. Traced shadows, ambient occlusion, reflections and global illumination, where "      \
      "the machine can trace rays.",                                                                                   \
      "render.rayTracing.enabled")                                                                                     \
    X("graphics.rtShadows", "Ray-traced shadows", "render.rayTracing.shadows. Which lights cast traced shadows.",      \
      "render.rayTracing.shadows")                                                                                     \
    X("graphics.rtAo", "Ray-traced ambient occlusion", "render.rayTracing.ao. Ambient occlusion by tracing.",          \
      "render.rayTracing.ao")                                                                                          \
    X("graphics.rtReflections", "Ray-traced reflections", "render.rayTracing.reflections. Reflections by tracing.",    \
      "render.rayTracing.reflections")                                                                                 \
    X("graphics.rtTranslucency", "Ray-traced translucency",                                                            \
      "render.rayTracing.translucency. Glass and water by tracing.", "render.rayTracing.translucency")                 \
    X("graphics.rtGi", "Ray-traced global illumination", "render.rayTracing.gi. Bounced light by tracing.",            \
      "render.rayTracing.gi")                                                                                          \
    X("graphics.rtRays", "Rays per pixel", "render.rayTracing.raysPerPixel. More rays, less noise and more cost.",     \
      "render.rayTracing.raysPerPixel")                                                                                \
    X("graphics.ptEnabled", "Path tracer", "render.pathTracer.enabled. A reference picture, not a game mode.",         \
      "render.pathTracer.enabled")                                                                                     \
    X("graphics.ptSamples", "Samples per frame", "render.pathTracer.samplesPerFrame.",                                 \
      "render.pathTracer.samplesPerFrame")                                                                             \
    X("graphics.ptMax", "Samples to accumulate", "render.pathTracer.maxSamples. 0: it never stops.",                   \
      "render.pathTracer.maxSamples")                                                                                  \
    X("graphics.lrEnabled", "Low resolution",                                                                          \
      "render.lowRes.enabled. Draws the game at the fixed size below (a console-like 320x240, say) whatever the "      \
      "window is, then scales it to the window. Off (the default) draws at the window's size.",                        \
      "render.lowRes.enabled")                                                                                         \
    X("graphics.lrWidth", "Low resolution width", "render.lowRes.width, 8 to 4096. The picture's width in pixels.",    \
      "render.lowRes.width")                                                                                           \
    X("graphics.lrHeight", "Low resolution height",                                                                    \
      "render.lowRes.height, 8 to 4096. The picture's height in pixels.", "render.lowRes.height")                      \
    X("graphics.lrScaling", "Low resolution scaling",                                                                  \
      "render.lowRes.scaling. integer scales by whole multiples (every pixel the same size, the rest black), fit "     \
      "as large as fits with the right aspect (uneven pixels), stretch fills the window.",                             \
      "render.lowRes.scaling")                                                                                         \
    X("graphics.lrFilter", "Low resolution filter",                                                                    \
      "render.lowRes.filter. How a pixel is sampled when scaled up: nearest (hard edges), sharpBilinear (hard "        \
      "with a smooth one-pixel edge, no shimmer at a fractional scale) or linear (soft).",                             \
      "render.lowRes.filter")                                                                                          \
    X("graphics.lrPixelAspect", "Pixel aspect",                                                                        \
      "render.lowRes.pixelAspect, 0 or 0.25 to 4. The shape of one pixel on the screen, width over height: 0 is "      \
      "square; 1.1428 shows 256x224 as the nearly 4:3 picture a TV made of it.",                                       \
      "render.lowRes.pixelAspect")                                                                                     \
    X("graphics.lrHud", "HUD",                                                                                         \
      "render.lowRes.hud. low draws the HUD and the UI into the low picture (as pixelated as the game); native "       \
      "draws them at the design size over it (sharp text).",                                                           \
      "render.lowRes.hud")                                                                                             \
    X("graphics.scMode", "Display screen",                                                                             \
      "render.screen.mode. The way the finished picture is shown: none (no pass, the default), crt (scanlines, "       \
      "phosphor mask, curvature, glow), lcd (pixel grid, ghosting, tint), composite (NTSC or PAL colour bleed) or "    \
      "vhs (tracking, noise, chroma shift). It covers the HUD and the UI too. With render.lowRes on, a scanline "      \
      "is one row of the low picture.",                                                                                \
      "render.screen.mode")                                                                                            \
    X("graphics.crtScanlines", "Scanlines",                                                                            \
      "render.screen.crt.scanlines, 0 to 1. How dark the gap between two scanlines is.",                               \
      "render.screen.crt.scanlines")                                                                                   \
    X("graphics.crtMask", "Phosphor mask",                                                                             \
      "render.screen.crt.mask. The phosphor mask: aperture (vertical RGB stripes), slot (stripes broken into "         \
      "slots) or shadow (RGB dots); none draws no mask.",                                                              \
      "render.screen.crt.mask")                                                                                        \
    X("graphics.crtMaskStrength", "Mask strength",                                                                     \
      "render.screen.crt.maskStrength, 0 to 1. How much the mask tints the pixels.", "render.screen.crt.maskStrength") \
    X("graphics.crtCurvature", "Curvature",                                                                            \
      "render.screen.crt.curvature, 0 to 1. How much the tube bulges (black outside it).",                             \
      "render.screen.crt.curvature")                                                                                   \
    X("graphics.crtBloom", "Bloom", "render.screen.crt.bloom, 0 to 1. The glow of bright pixels.",                     \
      "render.screen.crt.bloom")                                                                                       \
    X("graphics.crtPersistence", "Persistence",                                                                        \
      "render.screen.crt.persistence, 0 to 1. How much of the last frame's light is still there (phosphor "            \
      "afterglow).",                                                                                                   \
      "render.screen.crt.persistence")                                                                                 \
    X("graphics.crtVignette", "Vignette", "render.screen.crt.vignette, 0 to 1. Darkening of the corners.",             \
      "render.screen.crt.vignette")                                                                                    \
    X("graphics.lcdGrid", "Grid strength",                                                                             \
      "render.screen.lcd.gridStrength, 0 to 1. How dark the gaps between the pixels are.",                             \
      "render.screen.lcd.gridStrength")                                                                                \
    X("graphics.lcdGhosting", "Ghosting",                                                                              \
      "render.screen.lcd.ghosting, 0 to 1. How much of the last frame's picture is still there (a slow pixel "         \
      "response).",                                                                                                    \
      "render.screen.lcd.ghosting")                                                                                    \
    X("graphics.lcdTint", "Tint",                                                                                      \
      "render.screen.lcd.tint, [r, g, b] each 0 to 1. The colour of the backlight (a green-grey for a handheld).",     \
      "render.screen.lcd.tint")                                                                                        \
    X("graphics.compStandard", "Video standard",                                                                       \
      "render.screen.composite.standard. ntsc: the colour carrier's phase moves every frame (dot crawl); pal: it "     \
      "flips on every line, which cancels most of the crawl and averages the colour of two lines.",                    \
      "render.screen.composite.standard")                                                                              \
    X("graphics.compArtefacts", "Artefacts",                                                                           \
      "render.screen.composite.artefacts, 0 to 1. Chroma bleed, dot crawl and colour fringing.",                       \
      "render.screen.composite.artefacts")                                                                             \
    X("graphics.vhsTracking", "Tracking",                                                                              \
      "render.screen.vhs.tracking, 0 to 1. The tracking bands that roll up the picture.",                              \
      "render.screen.vhs.tracking")                                                                                    \
    X("graphics.vhsNoise", "Noise", "render.screen.vhs.noise, 0 to 1. Tape noise.", "render.screen.vhs.noise")         \
    X("graphics.vhsChroma", "Chroma shift",                                                                            \
      "render.screen.vhs.chromaShift, 0 to 1. How far the colour is shifted off the picture.",                         \
      "render.screen.vhs.chromaShift")                                                                                 \
    X("graphics.vhsWobble", "Wobble", "render.screen.vhs.wobble, 0 to 1. The horizontal jitter of the lines.",         \
      "render.screen.vhs.wobble")                                                                                      \
    X("trust.state", "Trust",                                                                                          \
      "Whether this computer lets the project run the code it carries (scripts, tools, plugins and extensions), and "  \
      "what that code is.",                                                                                            \
      "")                                                                                                              \
    X("editorfiles.list", "Editor extensions of this project",                                                         \
      "The windows, Inspector controls, actions, scene drawings and file editors the project adds to the "             \
      "editor (tools/): how each one is, and which of two is used.",                                                   \
      "editor.chosenExtensions")                                                                                       \
    X("setup.folder", "Installed into",                                                                                \
      "The folder of this computer where FactorIA installs the tools it needs to export.", "")                         \
    X("setup.android", "Android build tools", "The JDK and the Android SDK, to build APK and AAB files.", "")          \
    X("setup.players", "Players of other platforms", "What exports for the other desktops are built from.", "")        \
    X("setup.webplayer", "Web player", "What a web export is built from.", "")                                         \
    X("setup.cmake", "CMake", "Builds native code of plugins.", "")                                                    \
    X("setup.xcode", "Xcode", "Apple's tools, to build for macOS and iOS.", "")                                        \
    X("setup.appimage", "AppImage tool", "Packs a Linux export into one file.", "")                                    \
    X("setup.shaders", "Shader compiler", "Compiles the shaders of a project.", "")                                    \
    X("setup.vscode", "VS Code", "The editor extension for scripts and debugging.", "")                                \
    X("setup.ffmpeg", "FFmpeg", "Reads and writes video.", "")                                                         \
    X("setup.launcher", "Launcher", "The factoria command and shortcuts of this computer.", "")                        \
    X("setup.directstorage", "DirectStorage", "Faster loading on Windows.", "")                                        \
    X("setup.streamline", "NVIDIA Streamline", "DLSS and Reflex.", "")                                                 \
    X("setup.xess", "Intel XeSS", "Intel's upscaler and low latency.", "")                                             \
    X("setup.fidelityfx", "AMD FidelityFX", "AMD's upscaler and frame generation.", "")                                \
    X("setup.dxc", "DirectX shader compiler", "Compiles shaders for Direct3D.", "")                                    \
    X("interface.theme", "Theme",                                                                                      \
      "The colours of the toolbar, the tabs, the menus and the fields of the frame: the system's, dark or light.",     \
      "theme")                                                                                                         \
    X("interface.scale", "Scale", "How big the editor's interface is drawn.", "scale")                                 \
    X("interface.names", "Names beside icons",                                                                         \
      "Off: Select, Move, Turn, Size, Export, Panels and the tabs behind show only an icon.", "buttonNames")           \
    X("interface.motion", "Reduce motion",                                                                             \
      "Nothing slides or fades in the interface. The system's own setting counts too.", "reduceMotion")                \
    X("interface.playFull", "Play takes the whole window", "Play shows the game alone, with Pause and Stop over it.",  \
      "playFullWindow")                                                                                                \
    X("interface.onDemand", "Draw only when needed",                                                                   \
      "The editor draws a frame when something changes: your input, a command of the AI, a running game, an "          \
      "animation. The rest of the time it sleeps, which saves battery. Off: a frame on every refresh of the display.", \
      "drawOnDemand")                                                                                                  \
    X("interface.trackpad", "Trackpad",                                                                                \
      "The viewport camera is moved as a trackpad does it: two fingers pan and pinch zooms, instead of the wheel.",    \
      "trackpad")                                                                                                      \
    X("interface.logLines", "Log history (lines)", "How many lines of the log are kept in memory, 1000 to 2000000.",   \
      "logLines")                                                                                                      \
    X("interface.logMemory", "Log history (MB)", "The most memory the log history takes, 4 to 1024 MB.",               \
      "logMemoryMb")                                                                                                   \
    X("roles.orchestrator", "Orchestrator", "Plans, reviews and delegates to the other roles.", "roles.orchestrator")  \
    X("roles.worker", "Worker", "Implements features and fixes.", "roles.worker")                                      \
    X("roles.fast", "Fast", "Small mechanical edits, quickly.", "roles.fast")                                          \
    X("roles.artist", "Artist", "Makes the game's art: images, textures, sprites, models, UI skins, the look.",        \
      "roles.artist")                                                                                                  \
    X("roles.audio", "Audio", "Makes the game's audio: sound effects, music, voice, mixing.", "roles.audio")           \
    X("roles.artCritic", "Art critic", "Looks at the game and judges its art. Read only, and only when you ask.",      \
      "roles.artCritic")                                                                                               \
    X("roles.reviewer", "Reviewer", "Plays the game, reviews it and scores it. Read only, and only when you ask.",     \
      "roles.reviewer")                                                                                                \
    X("assets.image", "Images", "Which service makes the images the AI asks for, and with which model.",               \
      "assets.image")                                                                                                  \
    X("assets.sound", "Sound effects", "Which service makes the sound effects the AI asks for, and with which model.", \
      "assets.sound")                                                                                                  \
    X("assets.music", "Music", "Which service makes the music the AI asks for, and with which model.", "assets.music") \
    X("assets.voice", "Voice", "Which service makes the speech the AI asks for, with which model and voice.",          \
      "assets.voice")                                                                                                  \
    X("assets.model3d", "3D models", "Which service makes the 3D models the AI asks for, and with which model.",       \
      "assets.model3d")                                                                                                \
    X("assets.keys", "API keys", "The keys of the providers in use: from an environment variable or pasted here.",     \
      "providers.apiKey")                                                                                              \
    X("assets.program", "Your own program", "A command of yours that makes an asset: its program and arguments.",      \
      "providers.command")                                                                                             \
    X("assets.onlyListed", "Use only these sites",                                                                     \
      "On: the AI searches and fetches only the listed sites, never the open internet. Off: it looks there first.",    \
      "assetSources.onlyListed")                                                                                       \
    X("assets.sites", "Asset sources", "Websites the AI looks at for images, models, sounds and fonts.",               \
      "assetSources")                                                                                                  \
    X("assets.askAbove", "Ask above",                                                                                  \
      "A paid call whose estimate is above this waits for your yes in the AI chat. 0 asks before every paid call.",    \
      "limits.askAboveUsd")                                                                                            \
    X("assets.perRun", "Most per run",                                                                                 \
      "A paid call that would take one AI run past this is refused before the provider is called. 0: no limit.",       \
      "limits.maxAssetCostUsd.perRun")                                                                                 \
    X("assets.perDay", "Most per day",                                                                                 \
      "The same for all of today's paid calls of this project, in every editor and terminal. 0: no limit.",            \
      "limits.maxAssetCostUsd.perDay")                                                                                 \
    X("extensions.list", "Plugins and hooks", "The plugin folders, skill folders and hooks the AI agents load.",       \
      "extensions.plugins")                                                                                            \
    X("extensions.skills", "Skills", "Topic guides the AI reads when the work needs them, on or off per role.",        \
      "extensions.skills")                                                                                             \
    X("extensions.add", "Add a folder", "A plugin folder or .zip, a skill folder or an installed Claude Code plugin.", \
      "extensions")                                                                                                    \
    X("extensions.hooks", "Hooks", "Programs that run when something happens: paste them, and see what ran.",          \
      "extensions.hooks")                                                                                              \
    X("extensions.inherit", "Claude Code also loads my own",                                                           \
      "On: what you installed in Claude Code keeps working in FactorIA's runs. Off: runs get only the list here.",     \
      "extensions.inheritUserPlugins")                                                                                 \
    X("extensions.trust", "This project",                                                                              \
      "A project's plugins, hooks and Claude Code settings load only after you trust it.", "trust")                    \
    X("savers.loopGuard", "Loop guard",                                                                                \
      "The same command failing the same way three times in a run gets one short redirect to another way.",            \
      "savers.loopGuard")                                                                                              \
    X("savers.judge", "Loop guard judge",                                                                              \
      "A role whose model reads the stuck run and writes the redirect: one short model call each time.",               \
      "savers.loopGuardJudge")                                                                                         \
    X("savers.groups", "Learned tool groups",                                                                          \
      "Proposes loading up front the tools a project's runs keep asking the catalog for. Nothing applies alone.",      \
      "savers.learnedToolGroups")                                                                                      \
    X("savers.facts", "Project facts",                                                                                 \
      "Proposes a line for the project's AGENTS.md when runs keep failing the same way. Written when you accept.",     \
      "savers.projectFacts")                                                                                           \
    X("savers.retrospective", "Retrospective",                                                                         \
      "After a long run, one short call of the fast role looks for waste and notes it in ENGINE_FEEDBACK.json.",       \
      "savers.retrospective")                                                                                          \
    X("savers.retroSteps", "Retrospective after calls", "A run of this many model calls is looked at.",                \
      "savers.retrospectiveSteps")                                                                                     \
    X("savers.retroCost", "Retrospective after cost", "A run that cost this many US dollars is looked at.",            \
      "savers.retrospectiveCostUsd")                                                                                   \
    X("savers.proposals", "What the runs learned", "Proposals that wait for your answer.", "savers")                   \
    X("savers.economizer", "TokenEconomizer",                                                                          \
      "Microsoft's plugin for Claude Code that cuts the tokens a coding agent spends.", "tokeneconomizer")             \
    X("agents.mode", "Permission mode",                                                                                \
      "How much a command-line agent may do without asking you: the permissionMode of its provider in your ai.json.",  \
      "permissionMode")                                                                                                \
    X("feedback.mode", "Send feedback",                                                                                \
      "Whether what the engine lacked is sent to its developers: always, ask each time, or never.", "")                \
    X("feedback.project", "This project",                                                                              \
      "This project's own choice, kept in your settings file and not in the project.", "")                             \
    X("feedback.id", "Installation id", "A random number that lets the developers count reports once. Reset it here.", \
      "")                                                                                                              \
    X("feedback.github", "GitHub", "Optional sign-in: reports then carry your GitHub login.", "")                      \
    X("feedback.outbox", "Outbox", "What waits to be sent, what failed and why, and Send now.", "")                    \
    X("memory.tidy", "Tidy the memory", "Merge duplicates and drop stale entries: a preview first, then Apply.", "")   \
    X("memory.add", "Add an entry", "A fact, a decision or a preference the assistant keeps about this project.", "")  \
    X("memory.entries", "What is remembered",                                                                          \
      "The entries of .factoria/ai/memory.json by kind, and what was removed: edit, delete, restore.", "")             \
    X("tools.servers", "Servers",                                                                                      \
      "The MCP servers the AI may use: address or program, headers, environment variables, API key, note, the roles "  \
      "that get each one, timeout. Add, edit, test, switch off, remove.",                                              \
      "mcpServers")                                                                                                    \
    X("tools.paste", "Paste JSON", "Add what a service's documentation gives for Claude Code or another AI tool.",     \
      "mcpServers")

struct PageWords {
    std::string_view id;
    const char *title, *before;
};
struct RowWords {
    std::string_view id;
    const char *name, *doc;
};

#define FA_PAGE_ENTRY(id, group, title, before, alias)                                                                 \
    SettingsPage{id, SettingsArea::group, "editor.settings.page." id ""_k, "editor.settings.before." id ""_k, alias},
#define FA_PAGE_WORDS(id, group, title, before, alias) PageWords{id, title, before},
#define FA_ROW_ENTRY(id, name, doc, json)                                                                              \
    SettingsRow{id, std::string_view(), "editor.settings.row." id ""_k, "editor.settings.doc." id ""_k, json},
#define FA_ROW_WORDS(id, name, doc, json) RowWords{id, name, doc},

const SettingsPage kPages[] = {FA_PAGES(FA_PAGE_ENTRY)};
const PageWords kPageWords[] = {FA_PAGES(FA_PAGE_WORDS)};
const RowWords kRowWords[] = {FA_ROWS(FA_ROW_WORDS)};

const std::vector<SettingsRow>& rows_with_pages() {
    static const std::vector<SettingsRow> rows = [] {
        std::vector<SettingsRow> all = {FA_ROWS(FA_ROW_ENTRY)};
        for (SettingsRow& row : all) row.page = row.id.substr(0, row.id.find('.'));
        return all;
    }();
    return rows;
}

// The words of the window itself, which the pages' code asks for.
void add_words(Json& words) {
    words["ai"] = {
        {"unreadable", "ai.json could not be read:"},
        {"reading", "Looking at ai.json..."},
        {"fixFile", "Fix the file first (or delete it); saving here would not be able to keep what is in it."}};
    words["feedback"] = {
        {"intro", "Tell the engine developers what the engine lacked. You send feedback with Send feedback in "
                  "Help > Engine Feedback; only a short text in engine terms leaves this computer, after a program cut "
                  "the names of your game out of it."},
        {"unavailable", "Sharing is not available in this build."},
        {"mode", "When to send"},
        {"always", "Always"},
        {"ask", "Ask me each time"},
        {"never", "Never"},
        {"unset", "not chosen"},
        {"follow", "Follow default"},
        {"alwaysTip", "Entries that carry a share text (an AI writes one when it reports) go to the engine developers "
                      "in the background. Send feedback sends the others, after you read them."},
        {"askTip", "Nothing leaves until you press Send in Send feedback (a notification opens it), where you read "
                   "each text and choose what goes."},
        {"neverTip", "Nothing leaves this computer, and Send feedback is off. What waits in the outbox of the projects "
                     "that follow this default is dropped."},
        {"unsetNote", "Not chosen yet: nothing is sent."},
        {"noProject", "Open a project: the choice belongs to a project."},
        {"projectNote",
         "{0} can have its own choice (never for a game under NDA). It is kept in your own settings file, not in the "
         "project, and belongs to this folder: moving the folder drops it back to the default."},
        {"applies", "Applies now: {0} ({1})."},
        {"ownChoice", "this project's choice"},
        {"defaultChoice", "your default"},
        {"idNote", "A random number that lets the developers count reports once. It is tied to no game and no name."},
        {"noId", "(made with the first report)"},
        {"resetId", "Reset id"},
        {"resetIdTip", "Make a new random id: the developers cannot link new reports to the old ones."},
        {"authorize", "Open the address below, enter this code and authorize FactorIA. This page finishes by itself."},
        {"code", "Code: {0}"},
        {"address", "Address: {0}"},
        {"openBrowser", "Open in browser"},
        {"asking", "Asking GitHub for a code..."},
        {"cancel", "Cancel"},
        {"signedIn", "Signed in as {0}. Your reports carry your GitHub login."},
        {"signOut", "Sign out"},
        {"anonymous",
         "Not signed in: reports are anonymous. Signing in lets the developers thank you and ask what you meant."},
        {"signIn", "Sign in with GitHub"},
        {"noClient", "This build has no GitHub sign-in."},
        {"outbox", "{0} to send, {1} waiting for your answer (Send feedback)"},
        {"blocked", "{0} not sent: their project's sharing is never (or not chosen yet)."},
        {"review", "Review"},
        {"failed", "{0} failed {1} time(s); next try in {2} s. {3}"},
        {"lastSend", "Last attempt: {0}. {1}"},
        {"sendNow", "Send now"},
        {"sendTip", "Sends what waits in the outbox, now, without waiting for a retry time."},
        {"sendConfirmedTip", "Sends what you confirmed, now, without waiting for a retry time."},
        {"sending", "Sending..."},
        {"off", "Sharing is off or not chosen."},
        {"nothing", "Nothing waits to be sent."}};
    words["memory"] = {
        {"intro", "What the assistant remembers about this project, kept in .factoria/ai/memory.json. It goes into its "
                  "prompt; text between <private> and </private> is cut out before it is stored."},
        {"noProject", "Open a project: the memory belongs to a project."},
        {"busy", "A Tidy is running."},
        {"fact", "Fact"},
        {"decision", "Decision"},
        {"preference", "Preference"},
        {"facts", "Facts"},
        {"decisions", "Decisions"},
        {"preferences", "Preferences"},
        {"factTip", "Something true about the project."},
        {"decisionTip", "Something you chose."},
        {"preferenceTip", "How you like things done."},
        {"kind", "Kind"},
        {"text", "Text of the entry"},
        {"addText", "Something to remember"},
        {"add", "Add"},
        {"typeFirst", "Type something first."},
        {"private", "The <private> part is cut out; the rest is stored."},
        {"search", "Search the memory"},
        {"refresh", "Refresh"},
        {"undo", "Undo"},
        {"undoTip", "Undo the {0}"},
        {"nothingUndo", "Nothing to undo here yet."},
        {"entries", "Entries"},
        {"empty", "Nothing is remembered yet. Add something above, or ask the assistant to remember it."},
        {"noMatch", "No entry has that text."},
        {"reading", "Reading the memory..."},
        {"unreadable", "The memory file cannot be read (the message is above), so no entry is shown. The first change "
                       "moves the file aside as memory.json.broken (and says so), then the memory starts empty."},
        {"sourceUser", "user: you wrote it (here or through a command you ran)."},
        {"sourceSavers", "savers: a project fact the token savers found and you accepted."},
        {"sourceAi", "ai: the assistant kept it. Check it: an AI can be wrong. Edit it and it becomes yours."},
        {"created", "Created {0}."},
        {"lastSeen", "Last seen {0}."},
        {"seen", "seen {0}"},
        {"linkCount", "links: {0}"},
        {"edit", "Edit"},
        {"delete", "Delete"},
        {"save", "Save"},
        {"cancel", "Cancel"},
        {"restore", "Restore"},
        {"editOwn", "Saving makes the entry yours (source \"user\")."},
        {"editChanged", "This entry was changed by the assistant or another program while you were editing it. It now "
                        "says: {0} -- Saving now replaces that."},
        {"editGone",
         "The entry you were editing was removed by another program. What you typed is in the box to add it again."},
        {"confirm", "Delete {0}? It stays under Recently removed."},
        {"confirmLinks", "{0} entries link to it."},
        {"deleteIt", "Delete it"},
        {"keepIt", "Keep it"},
        {"removed", "Recently removed"},
        {"removedNote", "Deleted or merged entries, kept so they can be restored."},
        {"tidy", "Tidy"},
        {"tidyTip",
         "Look for duplicates and stale entries. It shows what it would do; nothing changes until you press Apply."},
        {"askModel", "Ask the AI model too"},
        {"askModelTip", "A text model also proposes merges: it costs tokens."},
        {"tidying", "Tidying..."},
        {"tidyFailed", "Tidy failed: {0}"},
        {"preview", "Tidy preview (nothing is changed yet):"},
        {"tidied", "Tidied:"},
        {"stale", "The memory changed since this preview (the assistant or another program wrote it). Press Tidy again "
                  "to see what it would do now."},
        {"nothing", "Nothing to tidy."},
        {"answerDiffers", "A model can answer differently now."},
        {"apply", "Apply"},
        {"applyTip", "Make these changes. The old file is kept as memory.json.bak; what a merge replaces is under "
                     "Recently removed."},
        {"dismiss", "Dismiss"},
        {"backup", "The old file: {0}"},
    };
    words["tools"] = {
        {"intro",
         "External tools let the AI do things FactorIA cannot: generate art with a service such as Scenario, or use a "
         "tool of your own. Its tools are offered to the roles you choose next to the engine's own, and their results "
         "go into the model's context. They can cost money on their own service and they run outside the project: add "
         "only servers you trust. The AI cannot switch this on by itself."},
        {"where",
         "Saved in {0}, your own file outside any project, the same in every project (a project's file can only "
         "switch a server on or off by name). Only the tool servers are rewritten; the rest of that file is not "
         "touched."},
        {"outside",
         "ai.json changed outside while you had changes here. Save anyway writes your list over the file's; read the "
         "file again to drop your changes."},
        {"saveOver", "Save anyway"},
        {"reread", "Read the file again"},
        {"none", "No tool server yet."},
        {"add", "Add server"},
        {"addTip", "A server you connect to: a web address, or a program that runs on this computer."},
        {"paste", "Paste JSON..."},
        {"pasteTip", "Paste what a service's documentation gives for Claude Code or other AI tools."},
        {"json", "JSON"},
        {"jsonHint", "Paste {\"mcpServers\": {{...}}}}, or one server such as {\"url\": \"https://...\"}"},
        {"jsonHeld", "A document is in the box (not shown): Import reads it"},
        {"jsonTip", "It may hold keys, so it is never shown. It is dropped once imported."},
        {"pasteFirst", "Paste the JSON first."},
        {"import", "Import"},
        {"singleName", "only for a single server"},
        {"singleNameTip",
         "A block with \"mcpServers\" brings its own names. For a single server, the name it is saved under (empty: "
         "taken from its address)."},
        {"newServer", "New server"},
        {"editing", "Edit {0}"},
        {"name", "Name"},
        {"nameTip", "What the AI sees: its tools are called <name>_<tool>. Letters, digits, '_' or '-'."},
        {"kind", "Kind"},
        {"web", "Web address"},
        {"program", "Program on this computer"},
        {"kindWeb", "web"},
        {"kindProgram", "program"},
        {"address", "Address"},
        {"addressTip", "The https address the service's documentation gives for its MCP server."},
        {"headers", "Headers"},
        {"addHeader", "Add header"},
        {"programName", "Program"},
        {"programTip", "The program to run, found on PATH or given as a full path, e.g. npx."},
        {"args", "Arguments"},
        {"argsTip", "Separated by spaces; use quotes around one that has spaces. {{key}} is replaced by the key below, "
                    "but what is "
                    "on a command line can be seen in the list of processes: prefer an environment variable."},
        {"env", "Environment"},
        {"addVariable", "Add variable"},
        {"value", "Value"},
        {"kept", "Saved. Type to replace it"},
        {"valueTip",
         "A value is never shown once typed, except {{key}} and ${{NAME}}, which stand for the key below and for a "
         "variable of this computer."},
        {"remove", "Remove"},
        {"removeTip", "Takes it out of this list; the file changes when you press Save."},
        {"key", "API key"},
        {"keyHint", "Paste a key here (optional)"},
        {"forgetKey", "Remove key"},
        {"keyTip", "Written to {0}, readable only by you (mode 600 on Linux and macOS). It fills {{key}} in the "
                   "headers, arguments "
                   "and variables."},
        {"keyEnv", "Or from the variable"},
        {"keyEnvTip",
         "The name of an environment variable that holds the key, so the key itself is never written to a file."},
        {"betterEnv",
         "Better than typing the key: set the environment variable {0} on your computer and put its name above."},
        {"note", "Note"},
        {"noteTip",
         "Told to the roles that get these tools: what they are for, e.g. \"sprites in the style of the game\"."},
        {"roles", "Which roles get it"},
        {"reviewTip",
         "A review role only reads the project, but this server's tools run outside the sandbox and may spend money or "
         "change things there."},
        {"rolesWord", "roles"},
        {"defaultRoles", "default roles"},
        {"timeout", "Answer within"},
        {"timeoutTip", "Longest wait for one of its tool calls (image generation can take minutes)."},
        {"apply", "Apply"},
        {"applyTip", "Keeps it in the list; the file changes when you press Save."},
        {"cancel", "Cancel"},
        {"test", "Test"},
        {"testThese", "Test these settings"},
        {"testTip",
         "Connects now and lists its tools: a web address is asked over the network, a program is started. No tool is "
         "called."},
        {"testing", "A test is running."},
        {"cancelTest", "Stop the test"},
        {"edit", "Edit"},
        {"whoGets", "Given to: {0}"},
        {"offTip", "Off: saved, but not connected and not given to any role."},
        {"off", "Off"},
        {"ready", "Ready"},
        {"keyFrom", "key: {0}"},
        {"unsaved", "Unsaved changes"},
        {"saved", "Nothing to save: the next message to the AI uses these servers."},
        {"save", "Save"},
        {"revert", "Revert"},
        {"revertTip", "Drops the changes here and reads the file again."}};
    words["banner"] = {
        {"closeTitle", "Unsaved AI settings"},
        {"closeAsk", "Changes, or something typed, that is not saved on: {0}."},
        {"reading", "Reading ai.json..."},
        {"unreadable",
         "ai.json could not be read: {0}\nFix the file first (or delete it); saving here would not be able "
         "to keep what is in it."},
        {"noProject", "No project is open: these are your defaults ({0}). Every project starts from them."},
        {"editing", "You are editing the AI settings of this project. A row says whether its value is set by the "
                    "project or comes from your defaults ({0})."},
        {"cannotUse", "This project's AI settings file cannot be used: {0}"},
        {"meanwhile", "Until it is fixed the project runs, and this page shows, your defaults. {0}"},
        {"delete", "Delete the project's file..."},
        {"deleteTip", "Removes {0}. Your defaults (ai.json) are not touched."},
        {"deleteAsk", "This removes .factoria/ai/settings.json from the project and forgets that you accepted it. Your "
                      "defaults (ai.json) are not touched. There is no copy of the file."},
        {"deleteYes", "Delete the file"},
        {"cancel", "Cancel"},
        {"waiting", "This project's AI settings file is waiting for your approval."},
        {"came", "{0} came with the project, or changed since you last accepted it. Until you accept it the project "
                 "uses your own settings; it changes nothing."},
        {"cannotAccept", "It cannot be accepted: {0}"},
        {"nothing", "It sets nothing that differs from your defaults."},
        {"lets", "Accepting lets it change:"},
        {"moreChanges", "... and {0} more."},
        {"accept", "Accept"},
        {"acceptTip",
         "Trust this file as it is: its values apply from the next message. A file that changes afterwards "
         "waits for you again."},
        {"ignore", "Ignore"},
        {"ignoreTip", "Leave the file as it is and keep working with your own settings. Saving here replaces it with "
                      "what you choose."},
        {"ignored", "This project's AI settings file is not accepted and has no effect."},
        {"review", "Review it"},
        {"reviewTip", "Show what the file would change, with Accept."},
        {"set",
         {{"one", "{count} value set by this project ({0})."}, {"other", "{count} values set by this project ({0})."}}},
        {"noFile",
         "This project has no AI settings file yet: everything comes from your defaults. Save writes it ({0})."},
        {"moreWarnings", "... and {0} more warnings: factoria ai doctor lists them."},
        {"outside",
         "ai.json changed outside while you had changes here. Save anyway writes yours over the file's; read the file "
         "again to drop your changes."},
        {"saveOver", "Save anyway"},
        {"defaultsOver", "Save as my defaults anyway"},
        {"reread", "Read the file again"},
        {"rereadTip", "Take what the file says now; your changes on this page are dropped."},
        {"replaceAsk",
         "Save replaces the AI settings file that came with this project (.factoria/ai/settings.json), which "
         "you did not accept. A copy is kept as .factoria/ai/settings.replaced.json."},
        {"replaceYes", "Replace it"},
        {"locked", "Accept or ignore the project's settings file at the top of this page first."},
        {"broken", "Fix ai.json first."},
        {"unsaved", "Unsaved changes."}};
    words["roles"] = {
        {"intro", "Your messages go to the Orchestrator. It answers and plans, and hands implementation work to the "
                  "Worker, small mechanical edits to Fast, art to the Artist and sound to Audio by itself. A role you "
                  "turn off is not used: the Orchestrator does that work itself. The Art critic and the Reviewer only "
                  "run when you press Art critique or Game review; they cannot change the project."},
        {"enabled", "Enabled"},
        {"alwaysOn", "The Orchestrator is always on: it talks to you and does the work of every role that is off."},
        {"offReview", "Off: the {0} button still works, but the review runs on the Orchestrator's provider, model and "
                      "effort, still read only."},
        {"off", "Off: the Orchestrator does the work of the {0} role itself and nothing is delegated to it."},
        {"disabled", "This role is off."},
        {"providerOf", "{0}: provider"},
        {"unavailable", "{0} (not available)"},
        {"modelOf", "{0}: model"},
        {"notAvailable", "Provider not available"},
        {"default", "default"},
        {"defaultTip", "The default of the role (Anthropic API) or of the program itself."},
        {"other", "Other..."},
        {"noList", "Its models could not be listed, so these are the names it always accepts. {0}"},
        {"typeTip", "A model name for this provider, for example opus, sonnet or haiku (Claude Code). Empty: the "
                    "default."},
        {"effortOf", "{0}: effort"},
        {"defaultEffort", "default effort"},
        {"effortTip", "How hard the model thinks (API providers). Command-line agents use their own setting."},
        {"contextOf", "{0}: context"},
        {"contextTip", "The most context a session of this role keeps. When it gets there the earlier part of the "
                       "conversation is replaced by a summary, so each message costs less. full: the model's whole "
                       "window. Claude Code and the Anthropic API; other providers ignore it."},
        {"from", "From: {0}"},
        {"follows", "From: {0}. The file does not name this role: it follows the Worker or the Orchestrator, so reset "
                    "that one."},
        {"reset", "Reset"},
        {"resetTip", "Back to what your ai.json gives it: {0}."},
        {"savedProject", "Saved in {0}, this project's own file, not part of the game. Only what differs from your "
                         "defaults is written."},
        {"savedUser", "Saved in {0}"},
        {"save", "Save"},
        {"saveTip", "Saves these roles in your ai.json. The next message uses them."},
        {"saveProjectTip", "Saves these roles for this project only. The next message uses them."},
        {"revert", "Revert"},
        {"revertTip", "Throws away the changes made here since the last Save."},
        {"resetAll", "Reset all to my defaults"},
        {"resetAllTip", "Removes every role override of this project: all seven roles use your ai.json again."},
        {"resetAllNone", "This project sets no role."},
        {"defaults", "Save as my defaults"},
        {"defaultsTip",
         "Writes every role you see here into your ai.json ({0}), so every new project starts from them. "
         "Artist, Audio, Art critic and Reviewer are not written while they still follow the "
         "Orchestrator and the Worker."},
        {"refresh", "Refresh models"},
        {"refreshTip", "Asks each provider again which models it offers."},
        {"checking", "Checking models..."}};
    words["assets"] = {
        {"intro", "Which service makes each kind of asset the AI asks for. With None, the AI makes it procedurally "
                  "(generated textures, SVG, synthesised sound) and tells you so."},
        {"none", "None (made procedurally)"},
        {"providerOf", "{0}: provider"},
        {"notSetUp", "{0} (not set up)"},
        {"commandTip", "A program of yours makes the file (ComfyUI, Stable Diffusion, a script of Blender...). Set it "
                       "below."},
        {"model", "Model"},
        {"providerDefault", "provider default"},
        {"modelTip", "The model to use. Empty: the provider's default."},
        {"voice", "Voice"},
        {"voiceId", "voice id"},
        {"voiceTip", "ElevenLabs needs a voice id from your voice library on elevenlabs.io. OpenAI uses a voice name "
                     "(alloy, nova...), alloy when empty."},
        {"procedural", "Made procedurally."},
        {"setProgram", "Set the program below."},
        {"runs", "Runs {0}"},
        {"keyTyped", "Key typed: Save stores it."},
        {"ready", "Ready. {0}"},
        {"from", "From: {0}"},
        {"reset", "Reset"},
        {"resetTip", "Back to what your ai.json says."},
        {"keySafest", "An environment variable is the safest place for a key. If you cannot set one, paste it here."},
        {"keyOf", "{0}: API key"},
        {"keyHeld", "a key is typed: Save stores it"},
        {"keyStored", "a key is stored (paste a new one to replace it)"},
        {"keyPaste", "paste an API key"},
        {"keyTip",
         "Stored as providers.{0}.apiKey in {1}, your own file outside any project, not shared with the games "
         "you make. It is never written into a project, a log or a command result, and it is used before the "
         "environment variable ({2})."},
        {"keyForget", "Forget what I typed"},
        {"keyRemove", "Remove stored key"},
        {"keyRemoveTip", "Deletes the key from ai.json on Save. The environment variable, if set, is used again."},
        {"keyKeep", "Keep stored key"},
        {"keyRemoving", "Save removes the stored key."},
        {"keyInFile", "Key stored in ai.json."},
        {"keyInEnv", "Key found in {0}."},
        {"noKey", "No key."},
        {"noKeySet", "No key: set {0} or paste one."},
        {"noKeys", "No chosen provider needs a key."},
        {"programWhat",
         "A command that writes the file. In the arguments, {{prompt}} is the prompt and {{output}} the file "
         "to write (also {{width}} {{height}} {{seconds}} {{kind}} {{model}} {{seed}}). docs/AI_PROVIDERS.md, "
         "\"asset-command\"."},
        {"program", "Program"},
        {"programOf", "{0}: program"},
        {"programTip", "The program to run: a name on the PATH or a full path, without its arguments."},
        {"arguments", "Arguments"},
        {"argumentsOf", "{0}: arguments"},
        {"argumentsTip",
         "Separated by spaces; put double quotes around one that has spaces. The program must write the "
         "result to {{output}}."},
        {"noProgram", "Shown when a kind uses a program of your own."},
        {"noSites", "No site yet: the AI searches the internet as it wishes."},
        {"onlyThese", "Only the sites below are used for assets."},
        {"theseFirst", "The sites below come first; the AI may search the internet as well."},
        {"sitesWhat", "The AI takes assets from these pages when it searches, and writes down each asset's source and "
                      "license."},
        {"category", "{0} ({1})"},
        {"address", "Address"},
        {"notAddress", "'{0}' is not a web address. Write a domain (opengameart.org) or an address "
                       "(https://kenney.nl/assets)."},
        {"note", "note (optional)"},
        {"noteTip", "What the site is good for, or its license. The AI reads it."},
        {"remove", "Remove"},
        {"newAddress", "{0}: new site"},
        {"addSite", "add a site: opengameart.org"},
        {"add", "Add"},
        {"estimate", "What the AI's paid assets (images, voices, sounds, 3D models) may cost. The money is an estimate "
                     "from each provider's price list (docs/AI_COSTS.md), not an invoice. Free providers never count "
                     "and never ask."},
        {"projectLimits",
         "A project can set its own in .factoria/ai/settings.json; in this project now: ask above {0}, "
         "per run {1}, per day {2}."},
        {"saveLimits", "Save limits"},
        {"saveLimitsTip", "Writes only these three limits into your ai.json ({0}). 0 for a limit removes it."},
        {"whereProject", "Save writes the routes and sites of this project into {0}. An API key or the program of your "
                         "own provider always goes to your ai.json ({1}), as does Save as my defaults."},
        {"whereUser", "Saved in {0}, your own file outside any project. Only the asset parts are rewritten."},
        {"save", "Save"},
        {"saveTip", "Saves these routes and sites in your ai.json. The next asset the AI makes uses them."},
        {"saveProjectTip",
         "Saves these routes and sites for this project only. The next asset the AI makes uses them."},
        {"resetAll", "Reset all to my defaults"},
        {"resetAllTip", "Removes every asset route and site of this project: they come from your ai.json again."},
        {"resetAllNone", "This project sets no route or site."},
        {"defaults", "Save as my defaults"},
        {"defaultsTip", "Writes every route and site you see here into your ai.json ({0}), so every new project starts "
                        "from them. The keys and programs you typed are saved too."}};
    words["extensions"] = {
        {"intro", "Plugins, skills and hooks the AI agents load besides FactorIA's own tools. Skills reach every "
                  "provider. Plugins are for Claude Code; the API providers run the hooks, and so does the engine "
                  "around its own commands; Codex takes no plugins or hooks, and the run says so."},
        {"noneYet", "None yet. Add a plugin or skill folder, or paste hooks."},
        {"onTip", "Off: no agent loads it; its settings stay."},
        {"entry", "{0}, {1}"},
        {"fromYou", "yours"},
        {"fromProject", "the project's"},
        {"fromEngine", "FactorIA's"},
        {"off", "Off"},
        {"looking", "Looking..."},
        {"ready", "Ready"},
        {"notTrusted", "Not trusted"},
        {"cannotLoad", "Cannot load"},
        {"remove", "Remove"},
        {"reviewRole", "Reviewers only look at the game: load an extension for them only on purpose."},
        {"skillsWhat", "Topic guides the AI reads when the work needs them. Save keeps what you switch here."},
        {"noSkills", "No skills found."},
        {"skillOnTip", "Off: no role is offered this skill; its files stay."},
        {"replaced", "Replaced: another skill with this name ({0}) is used instead."},
        {"more", "Roles"},
        {"less", "Hide roles"},
        {"kind", "What to add"},
        {"kindPlugin", "Plugin folder or .zip"},
        {"kindSkill", "Skill folder"},
        {"kindInstalled", "Installed Claude Code plugin"},
        {"kindTip", "A plugin is a folder with .claude-plugin/plugin.json, or its .zip. A skill folder holds a "
                    "SKILL.md, or folders that do. An installed plugin is one Claude Code put on this computer."},
        {"path", "Folder or plugin"},
        {"pathTip", "The folder or .zip. ~ is your home folder. In a project's file the path is relative to the "
                    "project."},
        {"installedTip", "name@marketplace, as `claude plugin list` shows it."},
        {"browse", "Browse..."},
        {"name", "Name"},
        {"nameHint", "from the folder"},
        {"nameTip", "What it is called in this list: letters, digits, '_' and '-'. Empty: taken from the folder."},
        {"onlyProject", "Only for this project"},
        {"onlyProjectTip", "Kept in this project's .factoria/extensions.json instead of your ai.json. A project's "
                           "plugin runs only after you trust the project."},
        {"add", "Add"},
        {"addTip", "Puts it in the list. Save keeps the list."},
        {"pasteHooks", "Paste hooks..."},
        {"hideHooks", "Hide the paste box"},
        {"hooksTip", "Hooks run a program when something happens (before a tool, when the agent stops...). Paste the "
                     "hooks of a Claude Code settings.json."},
        {"hooksText", "Hooks JSON"},
        {"importHooks", "Import hooks"},
        {"asSaved", "As saved, with the runs of this editor since it started. Claude Code's own runs are in its "
                    "transcript, not here."},
        {"runsEngine", "FactorIA, all callers"},
        {"runsAll", "every provider"},
        {"runsClaude", "Claude Code only"},
        {"noHooks", "No hooks yet. Paste them here, or write them in .factoria/extensions.json (docs/HOOKS.md)."},
        {"fileIgnored", "The project's extensions file is ignored: {0}"},
        {"runs", "Recent runs: {0}, failed: {1}"},
        {"clearRuns", "Forget the runs"},
        {"noRuns", "No hook has run in this editor yet."},
        {"noFile", "The project has no extensions file. \"Only for this project\" above makes one."},
        {"textOnly", "This project's extensions are skills (text only): nothing to trust."},
        {"trusted", "You trust this project's plugins, hooks and Claude Code settings. The trust ends when its "
                    "extensions file or either settings file changes."},
        {"untrust", "Stop trusting this project"},
        {"asks", "This project has plugins, hooks or Claude Code settings that run programs or widen what the AI may "
                 "do. They do not load until you trust it."},
        {"review", "Review what would run..."},
        {"hideReview", "Hide what would run"},
        {"trust", "Trust this project"},
        {"trustTip", "Remembered for this folder and these exact files (the extensions file and "
                     ".claude/settings*.json), in {0}. If one changes, the trust ends."},
        {"saveFirst", "Save your changes first: the trust applies to the saved file."},
        {"whereUser", "Saved in {0}, your own file outside any project. Only extensions and savers are rewritten."},
        {"whereProject", "Saved in {0} and in this project's .factoria/extensions.json. Only extensions and savers are "
                         "rewritten."},
        {"save", "Save"},
        {"saveTip", "Saves the extensions and the token savers. The next message to the AI uses them."},
        {"revert", "Revert"},
        {"revertTip", "Drops what is not saved and reads the files again."},
        {"nothing", "Nothing to take back."}};
    words["savers"] = {
        {"intro", "The engine's own savers for the built-in AI (API providers; Claude Code and Codex run their own "
                  "loops). Their cost counts in the run's costs and limits."},
        {"noJudge", "None (fixed text)"},
        {"guardOff", "The loop guard is off."},
        {"retroOff", "The retrospective is off."},
        {"noProject", "Open a project to see what its runs learned."},
        {"nothing", "Nothing to propose yet for this project. Proposals appear after {0} runs that needed the same "
                    "tool group, or hit and fixed the same failure."},
        {"group", "Load the '{0}' tools up front for {1}? {2} runs needed {3}. About {4} tokens more on every step of "
                  "that role."},
        {"loadUpFront", "Load up front"},
        {"loadTip", "From the next run, in this project only. Your ai.json is not changed."},
        {"noThanks", "No thanks"},
        {"fact", "Add to AGENTS.md (runs that hit this: {0}):"},
        {"addFact", "Add to AGENTS.md"},
        {"addFactTip", "Appends the line under \"## Project facts\" in this project's AGENTS.md."},
        {"ecoWhat", "Microsoft's plugin for Claude Code that cuts the tokens a coding agent spends. One click installs "
                    "it with Claude Code's own plugin commands and adds it to your extensions."},
        {"installing", "Installing..."},
        {"stop", "Stop"},
        {"stopTip", "Stops the Claude Code command that is running. What it already installed stays."},
        {"asking", "Asking Claude Code what is installed..."},
        {"notAsked", "Claude Code is not asked here."},
        {"checkAgain", "Check again"},
        {"installed", "Installed in Claude Code and listed in your extensions."},
        {"notListed", "Installed in Claude Code, but it is not in your extensions, so FactorIA's runs do not load it."},
        {"addEntry", "Add the entry"},
        {"addEntryTip", "Adds only the entry {0} to {1}; nothing is installed. Your other unsaved changes stay."},
        {"addEco", "Add TokenEconomizer..."},
        {"addEcoTip", "Shows what will be installed. Nothing runs until you confirm."},
        {"hide", "Hide"},
        {"python", "Needs Python {0} or newer: {1}."},
        {"noPython", "Needs Python {0} or newer: {1}. Install it first, then press Check again."},
        {"ecoDoes", "It learns small skills per repository, so the agent stops reading again what it had worked out; "
                    "trims the tools the agent is offered; and guards against the same failing call over and over."},
        {"thirdParty", "It is a third-party plugin: its hooks run on this computer whenever Claude Code runs for you."},
        {"install", "Install"},
        {"needsPython", "It needs Python."},
        {"cancel", "Cancel"},
        {"kept", "It is in ai.json already; Save keeps any other change you made here."}};
    words["agents"] = {
        {"intro",
         "How much each command-line agent may do without asking you. It applies to the roles that run on that "
         "agent; a role that only reads (a reviewer) is always held to read-only, whatever is chosen here. Saved in "
         "your own ai.json, the same in every project: a project's file cannot change it."},
        {"none", "No Claude Code or Codex provider in ai.json."},
        {"dangerous", "(dangerous)"},
        {"default", "(default)"},
        {"ownArgv",
         "This provider has its own command line (argv): the flag below is added only when a mode is saved here, "
         "unless that line already has one."},
        {"guard",
         "lifts the guard rails: the agent can run any command and change any file it can reach without asking. Use "
         "it only in a folder you can lose."},
        {"noChange", "Choose another mode first."},
        {"allow", "Yes, allow it"},
        {"cancel", "Cancel"},
        {"save", "Save"},
        {"saveAsk", "Save..."},
        {"saveTip", "Writes this mode into your ai.json. The next message to the AI uses it."},
        {"useDefault", "Use the default"},
        {"useDefaultTip", "Takes the permission mode out of ai.json: the default of the agent applies"}};
    words["group"] = {{"project", "Project"}, {"computer", "This computer"}, {"editor", "Editor"}, {"ai", "AI"}};
    words["title"] = "Settings";
    words["search"] = "Search settings";
    words["pages"] = "Pages";
    words["openFirst"] = "Open a project first.";
    words["back"] = "Back to the start screen";
    words["results"] = "Settings found";
    words["noResults"] = "No setting has these words.";
    words["themeSystem"] = "As the system";
    words["themeDark"] = "Dark";
    words["themeLight"] = "Light";
    words["themeNote"] = "The panels that are not redrawn yet stay dark.";
    words["platform"] = {
        {"addCategory", "Add a category..."},
        {"addPermission", "Add a permission..."},
        {"android", "The Android export builds an APK or an Android App Bundle from a Gradle project it writes."},
        {"another", "Another..."},
        {"autoDetect", "auto-detect"},
        {"backgroundKind", "Background kind"},
        {"build", "Build"},
        {"category", "App Store category"},
        {"categoryId", "Category identifier"},
        {"checkAgain", "Check again"},
        {"checkAgainTip", "Looks at the folders again (after installing a JDK or the Android SDK)."},
        {"choose", "Choose..."},
        {"chooseTip", "Picks a PNG or JPG. A file outside the project is copied into its assets folder (icons must be "
                      "inside the project; nothing is overwritten)."},
        {"clear", "Clear"},
        {"clearFolderTip", "Clear: look for it by itself."},
        {"close", "Close"},
        {"color", "Color"},
        {"createKeystore", "Create keystore..."},
        {"createKeystoreTip",
         "Makes a new signing key with the JDK's keytool (Java must be found: see This computer, below)."},
        {"disk", "factoria.json changed on disk while you have unsaved edits here."},
        {"fixFile",
         "The fields below show what could be read; fix the file (or ask the AI) and this window reloads it:"},
        {"game", "The game"},
        {"gameIconBad", "The game icon cannot be used:"},
        {"general",
         "One square image (1024x1024 recommended, at least 512x512) becomes the icon of every platform: the .icns of "
         "a macOS app, the icon of the Windows exe and its window, the launcher icons of Android, the App Store icon "
         "of iOS and the PNG of a Linux build. A platform's own page can use another picture."},
        {"hasProblems", "factoria.json has problems in icon / export"},
        {"icons", "Icons"},
        {"identity", "The identity is not complete: the package gets a placeholder identity, which installs on your "
                     "own PC but the Microsoft Store rejects."},
        {"image", "Image"},
        {"ios", "The iOS export is an Xcode project and a build_ios.sh script; build it on a Mac with Xcode."},
        {"jdkNeeded", "Building needs a JDK 17+ and the Android SDK (see This computer, below). Release builds use the "
                      "signing key below."},
        {"keep", "Keep my edits"},
        {"keystore", "Keystore file"},
        {"linux", "The Linux export is a folder with the game's executable, a PNG icon and a .desktop file for the "
                  "application menu."},
        {"looking", "Looking for the JDK and the Android SDK..."},
        {"macos", "The macOS export is an .app. These fields end up in its Info.plist."},
        {"noBackground", "Choose an image, or switch to Color (the default is white)."},
        {"noForeground", "Empty: the icon above, scaled into the safe zone of the layer."},
        {"noIcon", "No icon: each platform uses its default icon and the export warns."},
        {"noIconAndroid", "No icon: the app has the default Android icon and the export warns."},
        {"noIconApp", "No icon: the app has the generic icon and the export warns."},
        {"noIconBuild", "No icon: the build has none and the export warns."},
        {"noIconExe", "No icon: the .exe keeps the engine's default icon and the export warns."},
        {"noIconIos", "No icon: the app has the blank default icon and the export warns."},
        {"noImage", "No image"},
        {"noJdkNeeded", "No JDK or Android SDK needed: nothing is built."},
        {"noMonochrome", "Optional: without it the icon keeps its own colours with themed icons on."},
        {"noProject", "Open a project to set how it is exported."},
        {"notSet", "Not set"},
        {"notSetOptional", "Not set (optional)"},
        {"openSetup", "Set Up This Computer..."},
        {"setupBusy", "A setup is already running (Set Up This Computer shows it)."},
        {"openSetupTip", "Shows what this computer has and what is missing, with a button that installs each part "
                         "(File > Set Up This Computer...)."},
        {"other", "Other"},
        {"ownIcons", "Platforms with an icon of their own:"},
        {"path", "Path in the project"},
        {"readOnly", "These come from factoria.json and are not edited here: ask the AI Assistant (\"set the game "
                     "version to 1.2.0\") or edit the file."},
        {"reading", "Reading the picture..."},
        {"ready", "Ready to build."},
        {"release",
         "A release build without a keystore is signed with the debug key: fine for trying it on a phone, but Google "
         "Play rejects it. Debug builds always use the debug key. Keep the keystore and its password safe (losing them "
         "means you can never update the app on Google Play) and never commit the keystore to a public repository."},
        {"reload", "Reload"},
        {"rememberFirst", "Tick Remember passwords to type one here."},
        {"remove", "Remove"},
        {"revert", "Revert"},
        {"revertTip", "Forgets what you changed here and reads the settings from disk again."},
        {"save", "Save"},
        {"saveTip",
         "Writes the icon and export keys of factoria.json (nothing else in it changes) and this computer's settings."},
        {"saved", "Saved (type to replace it)"},
        {"saved_all", "Everything is saved."},
        {"showError", "Show it"},
        {"readingSettings", "Reading the settings..."},
        {"signing", "Signing (release builds)"},
        {"store", "Microsoft Store (MSIX)"},
        {"storeNote",
         "An MSIX is the package of the Microsoft Store (and of Add-AppxPackage on a PC). It is built on any computer, "
         "unsigned: the Store signs it. Copy the identity from Partner Center > your app > Product identity."},
        {"toFix", "field(s) need fixing before you can save (marked in red)."},
        {"unsaved", "Unsaved changes"},
        {"usesGame", "Uses the game icon"},
        {"windows", "The Windows export is a folder with the game's .exe. Its icon is baked into the .exe (16 to 256 "
                    "px) and also shows on the game window."},
        {"unsavedTitle", "Unsaved platform settings"},
        {"unsavedAsk", "The platform settings have changes that are not saved."},
        {"saveClose", "Save and close"},
        {"discard", "Discard"},
        {"keepEditing", "Keep editing"},
    };
    words["keystore"] = {
        {"title", "Create keystore"},
        {"intro", "Makes a new signing key with the JDK's keytool: one keystore file with one key, valid for about 27 "
                  "years. Google Play wants the same key for every update of the app."},
        {"create", "Create"},
        {"cancel", "Cancel"},
        {"creating", "Creating the keystore..."},
        {"file", "Keystore file"},
        {"fileTip", "Where to create it: project-relative (keys/upload.keystore) or absolute. Keystores are better "
                    "kept outside the repository."},
        {"folder", "Folder..."},
        {"alias", "Alias"},
        {"aliasTip", "The name of the key inside the keystore. You give it to the build as signing.alias."},
        {"password", "Password"},
        {"passwordTip", "At least 6 characters. It protects the keystore and the key (one password for both). Write it "
                        "down: nobody can recover it."},
        {"repeat", "Repeat password"},
        {"repeatTip", "The same password again."},
        {"name", "Your name or studio"},
        {"nameTip", "The name of the certificate (CN). Anyone can see it in the signed app."},
        {"namePlaceholder", "Jane Doe or My Studio"},
        {"organization", "Organization"},
        {"organizationTip", "Optional: the O of the certificate."},
        {"country", "Country"},
        {"countryTip", "Optional: two letters, the C of the certificate (ES, US...)."},
        {"optional", "optional"},
        {"remember", "Remember the password on this computer"},
        {"rememberTip", "Fills in the signing passwords of This computer (saved in export.json when you press Save on "
                        "the Android page)."},
        {"gitignore", "Keep the keystore out of git (add it to .gitignore)"},
        {"gitignoreTip", "Adds the keystore's path to the project's .gitignore when the project uses git."},
        {"keep", "Keep the keystore file and its password safe. If you lose them you can never publish an update of "
                 "the app on Google Play. Never commit the keystore to a public repository."},
    };
    words["setup"] = {
        {"intro", "An export needs a few things that are not part of FactorIA: the Android build tools, the players of "
                  "the other platforms, CMake and Xcode. Each button installs one of them. Everything goes into one "
                  "folder of yours (no administrator password, no PATH, no registry), each download is checked against "
                  "its publisher's checksum, and nothing is downloaded until you press a button."},
        {"checking", "Checking this computer..."},
        {"nothingInstalled", "Nothing is installed yet: the first install creates it."},
        {"showTip", "Opens the folder in the file manager."},
        {"checkAgain", "Check again"},
        {"checkAgainTip", "Looks at this computer again (nothing is downloaded or changed)."},
        {"download", "Download:"},
        {"settingUp", "Setting up"},
        {"cancelling", "Cancelling the setup of"},
        {"working", "working..."},
        {"cancel", "Cancel"},
        {"cancelTip",
         "Stops the download and leaves nothing half-installed: a setup that does not finish installs nothing."},
        {"log", "Log"},
        {"idle",
         "Press a button above to install it. Its report (what was installed, warnings, next steps) shows here."},
        {"nextSteps", "Next steps"},
        {"copy", "Copy report"},
        {"accept", "I accept"},
        {"decline", "Decline"},
        {"tickFirst", "Tick the box once you have read the license."},
        {"androidLicense", "Installing the Android build tools downloads Google's Android SDK, which comes with a "
                           "license agreement between you and Google. Read it, and accept it to continue. FactorIA "
                           "never accepts it for you, and nothing is downloaded before you do."},
        {"tryAgain", "Try again"},
        {"loading", "Loading license..."},
        {"haveRead", "I have read the license above and I accept it"},
        {"nothingIfDecline", "Nothing is installed if you decline."}};
    words["editorfiles"] = {{"noProject", "Open a project to see what it adds to the editor."},
                            {"none",
                             "This project adds nothing to the editor yet. A file in tools/ can add a window, a "
                             "control of the Inspector, an action, a drawing in the scene or a file editor "
                             "(docs/EXTENDING_EDITOR.md)."},
                            {"open", "Open file"},
                            {"reload", "Reload"},
                            {"turnOff", "Turn off"},
                            {"turnOn", "Turn on"}};
    words["trust"] = {
        {"title", "Project trust"},
        {"askRecord", "Do you trust this project?"},
        {"askRun", "This project wants to run code on your computer"},
        {"checking", "Checking the project's code..."},
        {"noProject", "Open a project to see what it runs on this computer."},
        {"filesChanged",
         "The files this project runs changed since you trusted it, so it is no longer in your trust record. Until you "
         "trust it again, the AI treats the project's AGENTS.md, CLAUDE.md and skills as data, not as instructions."},
        {"idChanged",
         "The id of this project's factoria.json changed since you trusted the folder (or it had none then), so the "
         "folder is no longer in your trust record: nothing would tell another project put in its place. Until you "
         "trust it again, the AI treats the project's AGENTS.md, CLAUDE.md and skills as data, not as instructions."},
        {"notInRecord", "This project is not in your trust record. Until it is, the AI treats the project's AGENTS.md, "
                        "CLAUDE.md and skills as data, not as instructions."},
        {"onlyIf", "Trust it only if you wrote it or read it, or you got it from somebody you trust."},
        {"environment", "Trusted through FACTORIA_TRUSTED_PROJECTS (this computer's setting)."},
        {"asFolder", "Trusted as this folder (whatever changes in it)"},
        {"asVersion", "Trusted as this version (exactly the files below)"},
        {"since", "since"},
        {"runsUnread", "What follows runs with your rights, and nobody has read it yet. Trust it only if you wrote it "
                       "or read it, or you got this project from somebody you trust."},
        {"alsoInstructions",
         "Trusting it also lets the AI follow its AGENTS.md, CLAUDE.md and skills as instructions."},
        {"notTrusted", "This project is not trusted: what it runs on this computer stays off."},
        {"listName", "What this project runs"},
        {"listFailed", "The trust check failed, so nothing is known about this project:"},
        {"folderOnly", "Only a folder trust is possible: what this project runs cannot all be listed and hashed."},
        {"changedSince", "Changed since you trusted it:"},
        {"outside", "outside the project folder"},
        {"library", "a native library, loaded into the editor:"},
        {"pluginsSection", "the plugins section of factoria.json"},
        {"module", "a module, imported by"},
        {"more", "more"},
        {"asksFor", "asks for:"},
        {"nothing", "Nothing asks for more than reading the project and the game's state."},
        {"folderNote", "Trust this project: the folder, whatever changes in it from now on (factoria.json has an id)."},
        {"failedNote", "Trust this project is off: the trust check failed"},
        {"noReason", "no reason given"},
        {"reopenToCheck", "Reopen it to check again, since nothing is known about the project."},
        {"needIdNote",
         "Trust this project is off: what this project runs cannot all be listed and hashed, so only its folder can be "
         "trusted, and that needs an id. Add an \"id\" to factoria.json, reopen the project and trust the folder."},
        {"versionOnlyNote", "Trust this project: this version of it. factoria.json has no id; add one and you can "
                            "trust the folder instead, whatever changes in it."},
        {"laterData", "Not now: the AI keeps treating those files as data"},
        {"noMoreAsk",
         ", and this question does not come back for this project (File > Project Trust... opens it again)"},
        {"folderOnlyNote", "Trust this folder: whatever changes in it, for your own project (a version cannot be "
                           "trusted: what it runs cannot all be listed, see above). Not now: opens it with its native "
                           "plugins not loaded and its tools and tests that ask for more than read and state skipped."},
        {"bothNote", "Trust this version: only these files; a new or changed one asks again.\nTrust this folder: "
                     "whatever changes in it, for your own project. Not now: opens it with its native plugins not "
                     "loaded and its tools and tests that ask for more than read and state skipped."},
        {"trustProject", "Trust this project"},
        {"trustVersion", "Trust this version"},
        {"trustFolder", "Trust this folder (my own project)"},
        {"forget", "Stop trusting this project"},
        {"notNow", "Not now"}};
    words["graphics"] = {
        {"intro",
         "The preset, the upscaler, the dynamic resolution, the low-latency mode, the frame generation, the ray "
         "tracing, the path tracer, the low resolution and the display screen a run of this game starts with "
         "(factoria.json: render.graphicsPreset, render.upscaler, render.dynamicResolution, render.latency, "
         "render.frameGeneration, render.rayTracing, render.pathTracer, render.lowRes and render.screen). A game can "
         "let the player change them at run time (the menu kit's Graphics tab)."},
        {"noProject", "Open a project to edit its graphics settings."},
        {"playing", "Game running: edits change the running game and are lost on Stop."},
        {"preset", "Graphics preset"},
        {"upscaler", "Upscaler"},
        {"dynamic", "Dynamic resolution"},
        {"latency", "Low latency"},
        {"frameGen", "Frame generation"},
        {"rayTracing", "Ray tracing"},
        {"pathTracer", "Path tracer"},
        {"lowRes", "Low resolution"},
        {"screen", "Display screen"},
        {"refresh", "0: follows one refresh of the display."},
        {"never", "0: never switches off."},
        {"square", "0: square pixels."},
        {"ptNote", "A reference picture, not a game mode. 0 samples to accumulate: it never stops."},
        {"canTrace", "This machine can trace rays (render.supports raytracing)."},
        {"cannotShow",
         "This window cannot show the effect, but the settings below are saved in factoria.json: a run on a machine "
         "that traces uses them."},
        {"nowNote", "The engine's own readout (the Performance panel shows the same line): base frame rate, presented "
                    "frame rate and generated frames while a provider runs, or why none does. The editor's own loop "
                    "never generates, so a game window (factoria run, an export) is where it shows numbers."},
        {"save", "Save"},
        {"revert", "Revert"},
        {"saveTip",
         "Writes render.graphicsPreset, render.upscaler, render.dynamicResolution, render.latency, "
         "render.frameGeneration, render.rayTracing, render.pathTracer, render.lowRes and render.screen of "
         "factoria.json; nothing else in the file changes. Settings at their default are removed from the file."},
        {"revertTip", "Forgets what you changed here and reads factoria.json again."},
        {"unsaved", "Unsaved changes"},
        {"saved", "Everything is saved."},
        {"noSharpness", "Not used by stretch."},
        {"dynOff", "Turn Dynamic resolution on first."},
        {"noBoost", "This latency mode has no boost."},
        {"fgOff", "Frame generation is off."},
        {"rtOff", "Turn Ray tracing on first."},
        {"ptOff", "Turn the path tracer on first."},
        {"lrOff", "Turn Low resolution on first."}};
}

void put(Json& into, std::string_view dotted, const char* value) {
    const std::size_t dot = dotted.find('.');
    if (dot == std::string_view::npos) {
        into[std::string(dotted)] = value;
        return;
    }
    put(into[std::string(dotted.substr(0, dot))], dotted.substr(dot + 1), value);
}

std::string lower(std::string text) {
    for (char& c : text) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return text;
}

}  // namespace

std::span<const SettingsPage> settings_pages() { return kPages; }

std::span<const SettingsRow> settings_rows() { return rows_with_pages(); }

const SettingsPage* settings_page(std::string_view id) {
    for (const SettingsPage& page : kPages)
        if (page.id == id) return &page;
    return nullptr;
}

std::string_view settings_shown_by(std::string_view row) {
    // The knobs of a display screen are there for the screen that is chosen.
    for (const std::string_view screen : {"graphics.crt", "graphics.lcd", "graphics.comp", "graphics.vhs"})
        if (row.starts_with(screen)) return "graphics.scMode";
    return {};
}

const SettingsRow* settings_row(std::string_view id) {
    for (const SettingsRow& row : rows_with_pages())
        if (row.id == id) return &row;
    return nullptr;
}

Json settings_strings() {
    Json words = Json::object();
    add_words(words);
    for (const PageWords& page : kPageWords) {
        put(words["page"], page.id, page.title);
        put(words["before"], page.id, page.before);
    }
    for (const RowWords& row : kRowWords) {
        put(words["row"], row.id, row.name);
        put(words["doc"], row.id, row.doc);
    }
    return Json{{"editor", {{"settings", std::move(words)}}}};
}

std::vector<const SettingsRow*> settings_search(const Strings& strings, std::string_view query) {
    std::vector<std::string> words;
    std::string word;
    for (const char c : lower(std::string(query)) + " ") {
        if (c != ' ') {
            word += c;
        } else if (!word.empty()) {
            words.push_back(std::move(word));
            word.clear();
        }
    }
    std::vector<const SettingsRow*> byName, byRest;
    if (words.empty()) return byName;
    for (const SettingsRow& row : rows_with_pages()) {
        const std::string name = lower(std::string(strings.resolve(row.name)));
        std::string rest =
            name + " " + lower(std::string(strings.resolve(row.doc))) + " " + lower(std::string(row.json));
        if (const SettingsPage* page = settings_page(row.page)) {
            rest += " " + lower(std::string(strings.resolve(page->title)));
            rest += " " + lower(std::string(strings.resolve(page->before)));
        }
        const auto all_in = [&](const std::string& text) {
            return std::all_of(words.begin(), words.end(),
                               [&](const std::string& each) { return text.find(each) != std::string::npos; });
        };
        if (all_in(name))
            byName.push_back(&row);
        else if (all_in(rest))
            byRest.push_back(&row);
    }
    byName.insert(byName.end(), byRest.begin(), byRest.end());
    return byName;
}

}  // namespace fa::editor
