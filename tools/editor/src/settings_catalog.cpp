// The one table of the Settings window: its pages, every setting (name, what it does, the key that keeps it) and the
// search over them. A page draws its rows from here by id, so what the search finds is what a page shows.
#include <algorithm>

#include "fa/toolui/widgets/menus.h"
#include "settings_window.h"

namespace fa::editor {

using namespace toolui;

namespace {

// Page: id, group, the alias of its entry. Its title and the name of the window it was in are strings
// ("editor.settings.page.<id>", "editor.settings.before.<id>" in strings/<language>/settings.json).
#define FA_PAGES(X)                                                                                                    \
    X("general", Project, "platform:tab:general")                                                                      \
    X("windows", Project, "platform:tab:windows")                                                                      \
    X("macos", Project, "platform:tab:macos")                                                                          \
    X("linux", Project, "platform:tab:linux")                                                                          \
    X("android", Project, "platform:tab:android")                                                                      \
    X("ios", Project, "platform:tab:ios")                                                                              \
    X("graphics", Project, "set:page:graphics")                                                                        \
    X("trust", Project, "set:page:trust")                                                                              \
    X("editorfiles", Project, "set:page:editorfiles")                                                                  \
    X("setup", Computer, "set:page:setup")                                                                             \
    X("interface", Editor, "set:page:interface")                                                                       \
    X("feedback", Editor, "set:page:feedback")                                                                         \
    X("roles", Ai, "aiset:tab:roles")                                                                                  \
    X("assets", Ai, "aiset:tab:assets")                                                                                \
    X("extensions", Ai, "aiset:tab:extensions")                                                                        \
    X("savers", Ai, "aiset:tab:savers")                                                                                \
    X("agents", Ai, "aiset:tab:agents")                                                                                \
    X("memory", Ai, "mem:tab")                                                                                         \
    X("tools", Ai, "aiset:tab:tools")

// Setting: id (its page first) and its key in the file that keeps it. Its name and what it does are strings
// ("editor.settings.row.<id>", "editor.settings.doc.<id>").
#define FA_ROWS(X)                                                                                                     \
    X("general.icon", "icon")                                                                                          \
    X("general.name", "name")                                                                                          \
    X("general.id", "id")                                                                                              \
    X("general.version", "version")                                                                                    \
    X("general.orientation", "display.orientation")                                                                    \
    X("general.resolution", "display.width display.height")                                                            \
    X("general.setup", "")                                                                                             \
    X("windows.icon", "export.windows.icon")                                                                           \
    X("windows.format", "export.windows.format")                                                                       \
    X("windows.identityName", "export.windows.msix.identityName")                                                      \
    X("windows.publisher", "export.windows.msix.publisher")                                                            \
    X("windows.publisherDisplayName", "export.windows.msix.publisherDisplayName")                                      \
    X("windows.displayName", "export.windows.msix.displayName")                                                        \
    X("windows.description", "export.windows.msix.description")                                                        \
    X("windows.backgroundColor", "export.windows.msix.backgroundColor")                                                \
    X("windows.version", "export.windows.msix.version")                                                                \
    X("windows.minVersion", "export.windows.msix.minVersion")                                                          \
    X("macos.icon", "export.macos.icon")                                                                               \
    X("macos.category", "export.macos.category")                                                                       \
    X("macos.minimumSystemVersion", "export.macos.minimumSystemVersion")                                               \
    X("macos.copyright", "export.macos.copyright")                                                                     \
    X("macos.buildNumber", "export.macos.buildNumber")                                                                 \
    X("linux.icon", "export.linux.icon")                                                                               \
    X("linux.categories", "export.linux.categories")                                                                   \
    X("android.format", "export.android.format")                                                                       \
    X("android.headset", "export.android.headset")                                                                     \
    X("android.versionCode", "export.android.versionCode")                                                             \
    X("android.minSdk", "export.android.minSdk")                                                                       \
    X("android.targetSdk", "export.android.targetSdk")                                                                 \
    X("android.permissions", "export.android.permissions")                                                             \
    X("android.icon", "export.android.icon")                                                                           \
    X("android.foreground", "export.android.adaptiveIcon.foreground")                                                  \
    X("android.background", "export.android.adaptiveIcon.background")                                                  \
    X("android.monochrome", "export.android.adaptiveIcon.monochrome")                                                  \
    X("android.keystore", "export.android.signing.keystore")                                                           \
    X("android.alias", "export.android.signing.alias")                                                                 \
    X("android.passwords", "")                                                                                         \
    X("android.jdk", "android.jdk")                                                                                    \
    X("android.sdk", "android.sdk")                                                                                    \
    X("android.found", "")                                                                                             \
    X("android.remember", "android.keystorePassword android.keyPassword")                                              \
    X("android.storePassword", "android.keystorePassword")                                                             \
    X("android.keyPassword", "android.keyPassword")                                                                    \
    X("ios.icon", "export.ios.icon")                                                                                   \
    X("ios.iconBackground", "export.ios.iconBackground")                                                               \
    X("ios.teamId", "export.ios.teamId")                                                                               \
    X("ios.buildNumber", "export.ios.buildNumber")                                                                     \
    X("graphics.preset", "render.graphicsPreset")                                                                      \
    X("graphics.upscalerMode", "render.upscaler.mode")                                                                 \
    X("graphics.upscalerQuality", "render.upscaler.quality")                                                           \
    X("graphics.sharpness", "render.upscaler.sharpness")                                                               \
    X("graphics.dynEnabled", "render.dynamicResolution.enabled")                                                       \
    X("graphics.dynTarget", "render.dynamicResolution.targetMs")                                                       \
    X("graphics.dynMin", "render.dynamicResolution.minScale")                                                          \
    X("graphics.dynMax", "render.dynamicResolution.maxScale")                                                          \
    X("graphics.latMode", "render.latency.mode")                                                                       \
    X("graphics.latBoost", "render.latency.boost")                                                                     \
    X("graphics.fgMode", "render.frameGeneration.mode")                                                                \
    X("graphics.fgMinFps", "render.frameGeneration.minBaseFps")                                                        \
    X("graphics.rtEnabled", "render.rayTracing.enabled")                                                               \
    X("graphics.rtShadows", "render.rayTracing.shadows")                                                               \
    X("graphics.rtAo", "render.rayTracing.ao")                                                                         \
    X("graphics.rtReflections", "render.rayTracing.reflections")                                                       \
    X("graphics.rtTranslucency", "render.rayTracing.translucency")                                                     \
    X("graphics.rtGi", "render.rayTracing.gi")                                                                         \
    X("graphics.rtSurfaces", "render.rayTracing.surfaces")                                                             \
    X("graphics.rtRays", "render.rayTracing.raysPerPixel")                                                             \
    X("graphics.ptEnabled", "render.pathTracer.enabled")                                                               \
    X("graphics.ptSamples", "render.pathTracer.samplesPerFrame")                                                       \
    X("graphics.ptMax", "render.pathTracer.maxSamples")                                                                \
    X("graphics.lrEnabled", "render.lowRes.enabled")                                                                   \
    X("graphics.lrWidth", "render.lowRes.width")                                                                       \
    X("graphics.lrHeight", "render.lowRes.height")                                                                     \
    X("graphics.lrScaling", "render.lowRes.scaling")                                                                   \
    X("graphics.lrFilter", "render.lowRes.filter")                                                                     \
    X("graphics.lrPixelAspect", "render.lowRes.pixelAspect")                                                           \
    X("graphics.lrHud", "render.lowRes.hud")                                                                           \
    X("graphics.scMode", "render.screen.mode")                                                                         \
    X("graphics.crtScanlines", "render.screen.crt.scanlines")                                                          \
    X("graphics.crtMask", "render.screen.crt.mask")                                                                    \
    X("graphics.crtMaskStrength", "render.screen.crt.maskStrength")                                                    \
    X("graphics.crtCurvature", "render.screen.crt.curvature")                                                          \
    X("graphics.crtBloom", "render.screen.crt.bloom")                                                                  \
    X("graphics.crtPersistence", "render.screen.crt.persistence")                                                      \
    X("graphics.crtVignette", "render.screen.crt.vignette")                                                            \
    X("graphics.lcdGrid", "render.screen.lcd.gridStrength")                                                            \
    X("graphics.lcdGhosting", "render.screen.lcd.ghosting")                                                            \
    X("graphics.lcdTint", "render.screen.lcd.tint")                                                                    \
    X("graphics.compStandard", "render.screen.composite.standard")                                                     \
    X("graphics.compArtefacts", "render.screen.composite.artefacts")                                                   \
    X("graphics.vhsTracking", "render.screen.vhs.tracking")                                                            \
    X("graphics.vhsNoise", "render.screen.vhs.noise")                                                                  \
    X("graphics.vhsChroma", "render.screen.vhs.chromaShift")                                                           \
    X("graphics.vhsWobble", "render.screen.vhs.wobble")                                                                \
    X("trust.state", "")                                                                                               \
    X("editorfiles.list", "editor.chosenExtensions")                                                                   \
    X("setup.folder", "")                                                                                              \
    X("setup.android", "")                                                                                             \
    X("setup.players", "")                                                                                             \
    X("setup.webplayer", "")                                                                                           \
    X("setup.cmake", "")                                                                                               \
    X("setup.xcode", "")                                                                                               \
    X("setup.appimage", "")                                                                                            \
    X("setup.shaders", "")                                                                                             \
    X("setup.vscode", "")                                                                                              \
    X("setup.ffmpeg", "")                                                                                              \
    X("setup.launcher", "")                                                                                            \
    X("setup.directstorage", "")                                                                                       \
    X("setup.streamline", "")                                                                                          \
    X("setup.xess", "")                                                                                                \
    X("setup.fidelityfx", "")                                                                                          \
    X("setup.dxc", "")                                                                                                 \
    X("interface.language", "language")                                                                                \
    X("interface.theme", "theme")                                                                                      \
    X("interface.scale", "scale")                                                                                      \
    X("interface.names", "buttonNames")                                                                                \
    X("interface.motion", "reduceMotion")                                                                              \
    X("interface.playFull", "playFullWindow")                                                                          \
    X("interface.onDemand", "drawOnDemand")                                                                            \
    X("interface.trackpad", "trackpad")                                                                                \
    X("interface.logLines", "logLines")                                                                                \
    X("interface.logMemory", "logMemoryMb")                                                                            \
    X("roles.orchestrator", "roles.orchestrator")                                                                      \
    X("roles.worker", "roles.worker")                                                                                  \
    X("roles.fast", "roles.fast")                                                                                      \
    X("roles.artist", "roles.artist")                                                                                  \
    X("roles.audio", "roles.audio")                                                                                    \
    X("roles.artCritic", "roles.artCritic")                                                                            \
    X("roles.reviewer", "roles.reviewer")                                                                              \
    X("assets.image", "assets.image")                                                                                  \
    X("assets.sound", "assets.sound")                                                                                  \
    X("assets.music", "assets.music")                                                                                  \
    X("assets.voice", "assets.voice")                                                                                  \
    X("assets.model3d", "assets.model3d")                                                                              \
    X("assets.keys", "providers.apiKey")                                                                               \
    X("assets.program", "providers.command")                                                                           \
    X("assets.onlyListed", "assetSources.onlyListed")                                                                  \
    X("assets.sites", "assetSources")                                                                                  \
    X("assets.askAbove", "limits.askAboveUsd")                                                                         \
    X("assets.perRun", "limits.maxAssetCostUsd.perRun")                                                                \
    X("assets.perDay", "limits.maxAssetCostUsd.perDay")                                                                \
    X("extensions.list", "extensions.plugins")                                                                         \
    X("extensions.skills", "extensions.skills")                                                                        \
    X("extensions.add", "extensions")                                                                                  \
    X("extensions.hooks", "extensions.hooks")                                                                          \
    X("extensions.inherit", "extensions.inheritUserPlugins")                                                           \
    X("extensions.trust", "trust")                                                                                     \
    X("savers.loopGuard", "savers.loopGuard")                                                                          \
    X("savers.judge", "savers.loopGuardJudge")                                                                         \
    X("savers.groups", "savers.learnedToolGroups")                                                                     \
    X("savers.facts", "savers.projectFacts")                                                                           \
    X("savers.retrospective", "savers.retrospective")                                                                  \
    X("savers.retroSteps", "savers.retrospectiveSteps")                                                                \
    X("savers.retroCost", "savers.retrospectiveCostUsd")                                                               \
    X("savers.proposals", "savers")                                                                                    \
    X("savers.economizer", "tokeneconomizer")                                                                          \
    X("agents.mode", "permissionMode")                                                                                 \
    X("feedback.mode", "")                                                                                             \
    X("feedback.project", "")                                                                                          \
    X("feedback.id", "")                                                                                               \
    X("feedback.github", "")                                                                                           \
    X("feedback.outbox", "")                                                                                           \
    X("memory.tidy", "")                                                                                               \
    X("memory.add", "")                                                                                                \
    X("memory.entries", "")                                                                                            \
    X("tools.servers", "mcpServers")                                                                                   \
    X("tools.paste", "mcpServers")

#define FA_PAGE_ENTRY(id, group, alias)                                                                                \
    SettingsPage{id, SettingsArea::group, "editor.settings.page." id ""_k, "editor.settings.before." id ""_k, alias},
#define FA_ROW_ENTRY(id, json)                                                                                         \
    SettingsRow{id, std::string_view(), "editor.settings.row." id ""_k, "editor.settings.doc." id ""_k, json},

const SettingsPage kPages[] = {FA_PAGES(FA_PAGE_ENTRY)};

const std::vector<SettingsRow>& rows_with_pages() {
    static const std::vector<SettingsRow> rows = [] {
        std::vector<SettingsRow> all = {FA_ROWS(FA_ROW_ENTRY)};
        for (SettingsRow& row : all) row.page = row.id.substr(0, row.id.find('.'));
        return all;
    }();
    return rows;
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

std::vector<const SettingsRow*> settings_search(const Strings& strings, std::string_view query) {
    std::vector<std::string> words;
    std::string word;
    for (const char c : toolui::fold_for_search(query) + " ") {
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
        // Found by what it is called in the language in use and in English, without accents or capitals.
        const auto both = [&strings](const toolui::Text& text) {
            return toolui::fold_for_search(strings.resolve(text)) + " " +
                   toolui::fold_for_search(strings.resolve_english(text));
        };
        const std::string name = both(row.name);
        std::string rest = name + " " + both(row.doc) + " " + toolui::fold_for_search(row.json);
        if (const SettingsPage* page = settings_page(row.page))
            rest += " " + both(page->title) + " " + both(page->before);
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
