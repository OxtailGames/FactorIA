// setup: check this computer and install what an export needs (fa/tooling/setup.h)
#include <algorithm>
#include <iostream>
#include <memory>
#include <sstream>

#include "common.h"
#include "fa/core/strings.h"
#include "fa/tooling/setup.h"

#if defined(_WIN32)
#include <io.h>
#else
#include <unistd.h>
#endif

namespace fa::cli {

namespace {

const std::vector<std::string>& components() {
    static const std::vector<std::string> ids = {"android",       "players",    "cmake",  "xcode",      "appimage",
                                                 "shaders",       "vscode",     "ffmpeg", "webplayer",  "launcher",
                                                 "directstorage", "streamline", "xess",   "fidelityfx", "dxc"};
    return ids;
}

// A person can answer the license question when stdin is a terminal (or when the embedder gave its own stream).
bool can_prompt(const Context& ctx) {
    if (&ctx.in != &std::cin) return true;
#if defined(_WIN32)
    return _isatty(_fileno(stdin)) != 0;
#else
    return isatty(fileno(stdin)) != 0;
#endif
}

std::string duration_text(double seconds) {
    std::ostringstream o;
    if (seconds >= 60)
        o << int(seconds) / 60 << "m " << int(seconds) % 60 << "s";
    else
        o.precision(1), o << std::fixed << seconds << "s";
    return o.str();
}

std::string size_text(std::uint64_t bytes) {
    std::ostringstream o;
    o.precision(bytes >= (1ull << 30) ? 1 : 0);
    o << std::fixed;
    if (bytes >= (1ull << 30))
        o << double(bytes) / double(1ull << 30) << " GB";
    else if (bytes >= (1ull << 20))
        o << double(bytes) / double(1ull << 20) << " MB";
    else
        o << double(bytes) / 1024.0 << " KB";
    return o.str();
}

void print_status_table(std::ostream& out, const SetupStatus& st) {
    out << "This computer: " << st.host << "   FactorIA home: " << st.home << "\n\n";
    std::size_t w = 0;
    for (const auto& c : st.components) w = std::max(w, c.id.size());
    for (const SetupComponent& c : st.components) {
        out << "  " << c.id << std::string(w - c.id.size() + 2, ' ') << c.state
            << std::string(c.state.size() < 11 ? 11 - c.state.size() : 1, ' ') << c.title;
        if (c.installSizeMb > 0 && c.state != "installed") out << "  (about " << c.installSizeMb << " MB to download)";
        out << "\n";
        const std::string pad(w + 4, ' ');
        if (!c.details.empty()) out << pad << c.details << "\n";
        for (const std::string& p : c.problems) out << pad << "- " << p << "\n";
    }
    std::vector<std::string> todo;
    for (const SetupComponent& c : st.components)
        if (c.canInstall && c.state != "installed" && c.state != "unsupported") todo.push_back(c.id);
    if (!todo.empty()) {
        out << "\nInstall what is missing: ";
        for (std::size_t i = 0; i < todo.size(); ++i) out << (i ? ", " : "") << "factoria setup " << todo[i];
        out << "\n";
    } else {
        out << "\nNothing to install here.\n";
    }
}

void print_report(std::ostream& out, const SetupResult& r) {
    const SetupReport& rep = r.report;
    out << rep.component << ": " << (rep.changed ? "done" : "nothing to do") << " in " << duration_text(rep.seconds)
        << "\n";
    for (const SetupStep& s : rep.steps) {
        out << "  " << s.outcome << "  " << s.title;
        if (!s.detail.empty()) out << ": " << s.detail;
        if (s.downloadedBytes) out << " (downloaded " << size_text(s.downloadedBytes) << ")";
        if (!s.path.empty() && s.detail.find(s.path) == std::string::npos) out << "\n      " << s.path;
        out << "\n";
    }
    for (const std::string& w : rep.warnings) out << "warning: " << w << "\n";
    if (!rep.nextSteps.empty()) out << "Next steps:\n";
    for (std::size_t i = 0; i < rep.nextSteps.size(); ++i) out << "  " << (i + 1) << ". " << rep.nextSteps[i] << "\n";
}

// What the license question names: "the Android SDK", "NVIDIA Streamline"...
std::string license_subject(const std::string& component) {
    if (const VendorSdk* sdk = find_vendor_sdk(component)) {
        std::string title = sdk->title;
        if (const std::size_t paren = title.find(" ("); paren != std::string::npos) title.resize(paren);
        return title;
    }
    return "the Android SDK";
}

int run_install(Context& ctx, const std::string& component) {
    SetupInstallOptions o;
    o.component = component;
    o.acceptLicenses = ctx.args.has("accept-licenses");
    o.force = ctx.args.has("force");
    if (ctx.args.has("platforms")) o.platforms = split(ctx.args.str("platforms"), ',');
    const bool json = ctx.args.has("json");

    SetupContext sc;
    sc.cache = std::make_shared<SetupCache>();
    sc.progress = [&ctx](const std::string& line) { ctx.err << line << std::endl; };  // stdout carries the result only

    SetupResult r = setup_install(o, sc);
    if (!r.ok && r.code == "license_required" && !o.acceptLicenses && !json && can_prompt(ctx)) {
        const SetupStatus st = setup_status(sc, component, true);
        const SetupComponent* c = st.find(component);
        if (c && !c->licenses.empty()) {
            for (const SetupLicense& l : c->licenses)
                ctx.err << "\n" << l.title << " (" << l.id << ")\n\n" << l.text << "\n\n";
            ctx.err << "Installing " << license_subject(component)
                    << " means agreeing to the license above. Do you accept it? [y/N] " << std::flush;
            std::string answer;
            std::getline(ctx.in, answer);
            const std::string a = to_lower(trim(answer));
            if (a != "y" && a != "yes")
                return report_failure(
                    ctx, "The " + license_subject(component) + " license was not accepted, so nothing was installed.",
                    "Run 'factoria setup " + component + "' again when you want to install it.");
            o.acceptLicenses = true;
            r = setup_install(o, sc);
        }
    }
    if (!r.ok) {
        if (json) {
            Json err = Json::object({{"code", r.code},
                                     {"message", r.error.message},
                                     {"hint", r.error.hint},
                                     {"steps", r.report.to_json()["steps"]}});
            print_json(ctx.out, Json::object({{"ok", false}, {"error", err}}));
            return 1;
        }
        if (r.code == "invalid_argument") throw UsageError(r.error.message, r.error.hint);
        for (const SetupStep& s : r.report.steps)
            ctx.err << "  " << s.outcome << "  " << s.title << (s.detail.empty() ? "" : ": " + s.detail) << "\n";
        std::string hint = r.error.hint;
        if (r.code == "license_required") {
            // A vendor SDK's --force installs again, which is an install like the first: the license is asked again.
            const bool again = o.force && find_vendor_sdk(component) != nullptr;
            hint = std::string(again ? "--force installs it again, so it needs the license accepted again, also "
                                       "when it was accepted before. "
                                     : "") +
                   "Run it in a terminal to read and accept the license, or pass --accept-licenses" +
                   (again ? " (together with --force)" : "") +
                   " after reading it ('factoria call setup.status \"{\\\"component\\\":\\\"" + component +
                   "\\\"}\"' prints the text).";
        }
        return report_failure(ctx, r.error.message, hint);
    }
    if (json) {
        print_json(ctx.out, r.report.to_json());
        return 0;
    }
    print_report(ctx.out, r);
    return 0;
}

}  // namespace

Command make_setup_command() {
    Command g;
    g.name = "setup";
    g.summary = "Check this computer for exporting and install what is missing (Android JDK + SDK, players, CMake, "
                "AppImage tools, the shader compiler, the app launcher, the DirectStorage DLLs).";
    g.usage = "";
    g.details =
        "'factoria setup' shows what an export needs and whether this computer has it. 'factoria setup <component>' "
        "installs it into\n"
        "~/.factoria ($FACTORIA_HOME) - nothing else on the computer changes except the machine settings "
        "(~/.factoria/export.json)\n"
        "that learn where the JDK and SDK are. Every download is checked against the checksum its publisher lists.\n"
        "  android  JDK 21 (Eclipse Temurin) + the Android SDK, so 'factoria export --platform android' builds an "
        "APK/AAB.\n"
        "           The SDK license is shown first and installed only after you accept it (or pass "
        "--accept-licenses).\n"
        "  players  the factoria_player of the other desktop OSes and the Android/iOS libraries, for this version of "
        "factoria.\n"
        "  webplayer builds the web player from the engine checkout factoria was built from (Emscripten, preset "
        "web-release) into\n"
        "           build/web-release/player (--platforms playable: the small player of playable ads, preset "
        "web-playable, into\n"
        "           build/web-playable/player), for a development build with no release: fetches Emscripten 6.0.10 "
        "into "
        ".cache/ when none is found.\n"
        "  cmake    CMake 3.24+ for the iOS export (macOS), unless one is found.\n"
        "  xcode    macOS: checks Xcode; 'setup xcode' opens its App Store page and says what to do next.\n"
        "  appimage Linux x86_64 (and WSL): appimagetool and the AppImage runtime, so 'factoria export --platform "
        "linux --format appimage'\n"
        "           also builds the game as one AppImage file.\n"
        "  shaders  sokol-shdc, the shader compiler of custom materials (*.material.json): the pinned build for this "
        "computer, checked\n"
        "           against a SHA-256. Not needed when $SOKOL_SHDC or a sokol-shdc next to factoria is found "
        "(downloads carry one).\n"
        "  vscode   the script debugger for VS Code (and Insiders, VSCodium, Cursor): copies the extension built into "
        "factoria to\n"
        "           ~/.vscode/extensions, so F5 in a project debugs its scripts (docs/DEBUGGING.md). Nothing is "
        "downloaded.\n"
        "  ffmpeg   the static ffmpeg 6.0 build (github.com/eugeneware/ffmpeg-static, SHA-256 checked) that turns "
        "'factoria run\n"
        "           --record-video trailer.mp4' into H.264 + AAC, so it works without installing ffmpeg by hand.\n"
        "  launcher macOS: ~/Applications/FactorIA.app, Linux: a .desktop entry - opens this factoria's editor with "
        "the FactorIA\n"
        "           icon, for the Dock, Launchpad or the application menu. Nothing is downloaded.\n"
        "  directstorage the x64 dstorage.dll and dstoragecore.dll of Microsoft's DirectStorage (NuGet package 1.3.0, "
        "SHA-256 checked):\n"
        "           a Windows release export with export.pack.directStorage puts them next to the game. Any computer "
        "can install them.\n"
        "  dxc      Windows and Linux x86_64: Microsoft's DirectX Shader Compiler (1.9.2609, SHA-256 checked), only "
        "for "
        "editing the engine's ray\n"
        "           tracing kernels (engine/render/shaders/rt/*.hlsl; tools/shaders/compile_rt_shaders.sh). Never part "
        "of "
        "a game.";
    g.maxPositional = 1;
    g.flags = {{"json", "", "Machine-readable output."}};
    g.examples = {"factoria setup", "factoria setup android", "factoria setup android --accept-licenses",
                  "factoria setup players", "factoria setup --json"};
    g.run = [](Context& ctx) {
        if (!ctx.args.positional().empty())
            throw UsageError("Unknown setup component '" + ctx.args.pos(0) + "'.",
                             fa::did_you_mean(ctx.args.pos(0), components()));
        SetupContext sc;
        sc.cache = std::make_shared<SetupCache>();
        const bool json = ctx.args.has("json");
        const SetupStatus st =
            setup_status(sc, {}, json);  // the license text is only worth a request for the machine-readable form
        if (json) {
            print_json(ctx.out, st.to_json());
            return 0;
        }
        print_status_table(ctx.out, st);
        return 0;
    };

    auto sub = [](const std::string& name, const std::string& summary, std::vector<FlagSpec> flags,
                  std::vector<std::string> examples) {
        Command c;
        c.name = name;
        c.summary = summary;
        c.usage = "";
        c.flags = std::move(flags);
        c.flags.push_back({"json", "", "Machine-readable report."});
        c.examples = std::move(examples);
        c.run = [name](Context& ctx) { return run_install(ctx, name); };
        return c;
    };
    g.subs.push_back(sub(
        "android", "Install the JDK and the Android SDK that APK/AAB exports build with.",
        {{"accept-licenses", "",
          "You have read the Android SDK license and accept it (without it a terminal asks, anything else refuses)."},
         {"force", "", "Install the JDK and the command-line tools again even when they are found."}},
        {"factoria setup android", "factoria setup android --accept-licenses"}));
    g.subs.push_back(sub(
        "players", "Download the factoria_player of the other desktop OSes and the mobile libraries for this version.",
        {{"platforms", "LIST",
          "Comma-separated: windows, linux, macos, mobile, web (default: every desktop OS but this one, plus mobile "
          "when missing; web, the web export's player (and web-playable, the small player of playable ads, when the "
          "release has it), only when asked for: every download has them next to factoria)."},
         {"force", "", "Download again even when installed."}},
        {"factoria setup players", "factoria setup players --platforms windows,linux"}));
    g.subs.push_back(sub("webplayer",
                         "Build the web player from this engine checkout (development builds, which have no release), "
                         "fetching Emscripten when it is missing.",
                         {{"platforms", "LIST",
                           "Comma-separated: web (the full player, preset web-release; the default) and/or playable "
                           "(the small player of playable ads, preset web-playable)."},
                          {"force", "",
                           "Build again even when build/web-release/player (build/web-playable/player for playable) is "
                           "of this factoria's build."}},
                         {"factoria setup webplayer", "factoria setup webplayer --platforms playable"}));
    g.subs.push_back(
        sub("cmake", "Install CMake 3.24+ (for the iOS export) unless one is found.",
            {{"force", "", "Install it into ~/.factoria even when a CMake is found (or this is not a Mac)."}},
            {"factoria setup cmake"}));
    g.subs.push_back(sub("xcode", "macOS: check Xcode and open its App Store page when it is missing.", {},
                         {"factoria setup xcode"}));
    g.subs.push_back(
        sub("appimage",
            "Linux x86_64: install appimagetool and the AppImage runtime that --format appimage exports build with.",
            {{"force", "", "Download them again even when installed."}}, {"factoria setup appimage"}));
    g.subs.push_back(sub("shaders",
                         "Install the pinned sokol-shdc that custom materials are compiled with (not needed when a "
                         "download of factoria carries it).",
                         {{"force", "", "Download it again even when one is found."}}, {"factoria setup shaders"}));
    g.subs.push_back(
        sub("ffmpeg",
            "Install the pinned static ffmpeg that `factoria run --record-video x.mp4` converts its recording with.",
            {{"force", "", "Download it again even when an ffmpeg is found."}}, {"factoria setup ffmpeg"}));
    g.subs.push_back(
        sub("vscode", "Install the FactorIA debugger extension into VS Code (and Insiders, VSCodium, Cursor).",
            {{"force", "", "Copy it again even when this version is installed."}}, {"factoria setup vscode"}));
    g.subs.push_back(sub("launcher",
                         "macOS, Linux: write the app that opens this factoria's editor with the FactorIA icon (Dock, "
                         "Launchpad, application menu).",
                         {{"force", "", "Write it again even when it is up to date."}}, {"factoria setup launcher"}));
    g.subs.push_back(sub("directstorage",
                         "Download the DirectStorage DLLs a Windows release export with export.pack.directStorage "
                         "puts next to the game.",
                         {{"force", "", "Download them again even when installed."}},
                         {"factoria setup directstorage"}));
    g.subs.push_back(sub("dxc",
                         "Windows, Linux x86_64: download DXC, the compiler of the engine's ray tracing kernels (only "
                         "for editing them; macOS has none: CI generates the DXIL).",
                         {{"force", "", "Download it again even when installed."}}, {"factoria setup dxc"}));
    const char* sdkAccept =
        "You have read the license of this SDK and accept it (without it a terminal asks, anything else "
        "refuses).";
    const char* sdkForce =
        "Download it again even when installed (the license is asked for again: --force --accept-licenses after "
        "reading it).";
    g.subs.push_back(
        sub("streamline",
            "Windows x64: download NVIDIA Streamline (DLSS, DLSS Frame Generation, Reflex) a Windows export "
            "ships next to the game; shows NVIDIA's license first.",
            {{"accept-licenses", "", sdkAccept}, {"force", "", sdkForce}},
            {"factoria setup streamline", "factoria setup streamline --accept-licenses"}));
    g.subs.push_back(sub("xess",
                         "Windows x64: download Intel XeSS (upscaling, frame generation, XeLL) a Windows export ships "
                         "next to the game; shows Intel's license first.",
                         {{"accept-licenses", "", sdkAccept}, {"force", "", sdkForce}},
                         {"factoria setup xess", "factoria setup xess --accept-licenses"}));
    g.subs.push_back(sub("fidelityfx",
                         "Windows x64: download the AMD FidelityFX SDK (FSR upscaling and frame generation) a Windows "
                         "export ships next to the game; shows AMD's license first.",
                         {{"accept-licenses", "", sdkAccept}, {"force", "", sdkForce}},
                         {"factoria setup fidelityfx", "factoria setup fidelityfx --accept-licenses"}));
    return g;
}

}  // namespace fa::cli
