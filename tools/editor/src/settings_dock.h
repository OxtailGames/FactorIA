// What the editor keeps for its Settings panel (Editor::settings_dock(), settings_editor.cpp): the window, and what its
// pages show that is read aside.
#pragma once

#include <chrono>
#include <cstdint>
#include <map>
#include <optional>
#include <string>
#include <vector>

#include "background_job.h"
#include "platform_settings.h"
#include "settings_ai_pages.h"
#include "settings_memory_page.h"
#include "export_job.h"
#include "fa/ai/skills.h"
#include "fa/toolui/text_editor.h"
#include "settings_icons.h"
#include "settings_platform_dialogs.h"
#include "settings_platform_page.h"
#include "settings_tools_page.h"
#include "settings_trust_page.h"
#include "settings_window.h"

namespace fa::editor {

// What says whether the extensions and skills of the draft load, read from disk aside (settings_extensions_editor.cpp).
struct AiExtensionsLook {
    std::string project;                        // the one it was read for
    std::map<std::string, std::string> status;  // by "kind:source:name": why it cannot load, "": it loads
    std::vector<ai::SkillInfo> skills;
    Json hooks;                       // ai::hooks_report as saved, with the runs of this process
    bool trusted = false;             // the project's files are still the ones that were trusted
    std::uint64_t trustGen = 0;       // Editor::aiTrustGen_ when it was asked: an older answer about trust is dropped
    std::vector<std::string> denied;  // the project's Claude Code settings take FactorIA's tools away
};

struct SettingsDock {
    SettingsWindow window;
    std::string project;  // the one the window was last declared for

    // ---- The platform pages ----
    IconViews icons;
    PlatformView platform;
    std::string platformPage;      // the platform page declared in the last build, "": none
    bool platformWasSeen = false;  // one was in the build before this one
    bool wasOpen = false;          // the panel was declared since it was last closed
    std::string lastPlatformPage = "general";

    // What a page or a footer asked for, done after the build (file dialogs block).
    PlatformAct act = PlatformAct::None;
    std::string actArg;
    KeystoreChoice keystoreChoice = KeystoreChoice::None;
    UnsavedPlatformChoice unsavedChoice = UnsavedPlatformChoice::None;
    UnsavedPlatformChoice aiChoice = UnsavedPlatformChoice::None;  // of the AI pages' question
    std::optional<SetupAction> setupAsked;
    DialogNodes dialogNodes;
    std::string keystoreDialog;  // its node, until what its password fields remember is dropped

    // The JDK and SDK the machine settings find: a folder search, run aside.
    BackgroundJob<AndroidToolchain> toolchainJob;
    std::optional<AndroidToolchain> toolchain;
    std::string toolchainKey, toolchainWanted;
    // factoria.json and this computer's settings, being read for `platformReadFor`; dropped when the working copy was
    // read or cleared meanwhile (`platformReadSeen`: its reads() at the start) or holds edits.
    BackgroundJob<PlatformSettings> platformRead;
    std::string platformReadFor;
    std::uint64_t platformReadSeen = 0;
    std::chrono::steady_clock::time_point platformReadSince;

    // What each export target lacks (the "Set up" buttons of a platform page), checked aside.
    BackgroundJob<std::vector<ExportStatus>> rowsJob;
    std::vector<ExportStatus> rows;
    bool rowsStale = true;

    // ---- Set up this computer ----
    std::string setupHome;  // the folder `setupHomeExists` was looked at for, "": look again
    bool setupHomeExists = false;
    std::uint64_t setupLogSeen = 0;  // SetupJob::line_count() when the log last followed the newest
    toolui::TextEditor license;      // the license dialog's read-only view of the text
    std::string licenseShown;        // the text `license` holds
    int setupAnswer = 0;             // the license dialog: 1 accepted, -1 declined

    // ---- The AI pages ----
    MemoryPageState memory;
    ToolsState tools;
    AgentsState agents;
    std::vector<AgentProvider> agentProviders;
    std::uint64_t agentsRevision = ~std::uint64_t{0};  // the ai.json they were read from
    std::string aiConfigError;

    BackgroundJob<AiExtensionsLook> extLook;
    AiExtensionsLook extSeen;
    bool extHave = false;           // `extSeen` was read
    std::uint64_t extRevision = 0;  // files_revision() when it was asked for
    double extAt = 0.0;             // and the time

    // ---- Project trust ----
    TrustAct trustAct = TrustAct::None;  // what the page or the question asked for, done after the build
};

}  // namespace fa::editor
