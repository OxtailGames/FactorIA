// Playable ad exports (docs/exporting/EXPORTING_PLAYABLE.md): `factoria export --platform playable` writes the web single-file page
// with the ad wrapper of platforms/web/playable.html around the game. This file validates the playable options, makes the page
// (the network's meta tags, the options as JSON, the player, wasm and pack inlined), and, for the networks that take a zip, the zip.
#include <algorithm>
#include <cstdint>
#include <fstream>
#include <map>
#include <optional>
#include <set>

#include "export_internal.h"
#include "export_zip.h"
#include "fa/core/pack.h"
#include "fa/core/strings.h"
#include "fa/tooling/ad_networks.h"
#include "fa/tooling/ai_disclosure.h"
#include "fa/tooling/export_playable_check.h"
#include "fa/tooling/notices.h"

namespace fa::export_detail {

namespace {

// The one script a playable page loads from outside: Google's own exit API, which its network requires in the page (docs of Google
// Ads, "HTML5 for App campaigns"). TikTok's js-sdk below is the only other address a page holds.
constexpr const char* kExitApiUrl = "https://tpc.googlesyndication.com/pagead/gadgets/html5/api/exitapi.js";

// TikTok's js-sdk, from its network page ("How to create TikTok playable ads"): it says the sdk must be reachable, because the
// network handles the store jump itself through window.openAppStore().
constexpr const char* kTiktokSdkUrl =
    "https://sf16-muse-va.ibytedtos.com/obj/union-fe-nc-i18n/playable/sdk/playable-sdk.js";

constexpr const char* kConfigFile = "config.json";
constexpr std::size_t kMaxUrlChars = 2048;
constexpr int kMaxSeconds = 600;

// What the page does for each network of the table. The ids are the ones of tools/common/data/ad_networks.json; the table says
// where each rule comes from.
struct NetworkRule {
    const char* id;
    bool zip;                        // the network takes a zip (index.html at its root), else one html file
    const char* installCall;         // what Install calls
    std::vector<const char*> rules;  // what else the page follows for this network
};

const std::vector<NetworkRule>& network_rules() {
    static const std::vector<NetworkRule> rules = {
        {"google",
         true,
         "ExitApi.exit()",
         {"index.html in a zip, with the exitapi.js script tag in <head> and the ad.orientation meta tag",
          "loads one script from outside, Google's exitapi.js, which its network requires; the page has no other "
          "address",
          "no use of local or session storage (the page gives the game an in-memory stand-in)"}},
        {"meta", false, "FbPlayableAd.onCTAClick()", {"Install calls FbPlayableAd.onCTAClick() from a click handler"}},
        {"applovin",
         false,
         "mraid.open(url)",
         {"waits for the MRAID ready event and isViewable() before starting the game",
          "pauses on viewableChange(false); its size comes from mraid.getMaxSize()",
          "never calls mraid.expand, mraid.resize or mraid.close",
          "the maxSeconds timer starts at the first touch, never before"}},
        {"unity_ads",
         false,
         "mraid.open(url)",
         {"waits for the MRAID ready event and isViewable() before starting the game",
          "pauses on viewableChange(false); its size comes from mraid.getMaxSize()",
          "never calls mraid.expand, mraid.resize or mraid.close",
          "the end card has an Install button, and the first touch never opens the store"}},
        {"ironsource",
         false,
         "mraid.open(url)",
         {"waits for the MRAID ready event and isViewable() before starting the game",
          "pauses on viewableChange(false); its size comes from mraid.getMaxSize()",
          "never calls mraid.expand, mraid.resize or mraid.close", "no timer ends the ad: maxSeconds is not used"}},
        {"mintegral",
         false,
         "install()",
         {"calls gameReady() when the game has started and gameEnd() when it ends (names not confirmed by the "
          "network's own page)",
          "the network's table asks for a zip with the layout name.zip > name > name.html (same names, letters, digits "
          "and "
          "underscore); this export writes one html page, so zip it by hand"}},
        {"vungle",
         false,
         "parent.postMessage('download', '*')",
         {"posts 'complete' to the parent when the game ends, never together with 'download'"}},
        {"tiktok",
         true,
         "window.openAppStore()",
         {"index.html and config.json (playable_orientation) in a zip",
          "loads one script from outside, the network's js-sdk (playable-sdk.js), before the game's own script, as the "
          "network's page asks; the page has no other address"}},
        {"moloco",
         false,
         "none known: window.open(storeUrl) unless the network's API is present",
         {"the network's own rules are not in the table"}},
    };
    return rules;
}

const NetworkRule* rule_of(const std::string& id) {
    for (const NetworkRule& r : network_rules())
        if (id == r.id) return &r;
    return nullptr;
}

std::vector<std::string> network_ids() {
    std::vector<std::string> ids;
    const Json& all = ad_networks();
    if (all.contains("networks") && all["networks"].is_array())
        for (const Json& n : all["networks"])
            if (n.is_object() && n.contains("id") && n["id"].is_string()) ids.push_back(n["id"].get<std::string>());
    return ids;
}

bool has_control_or_space(const std::string& s) {
    return std::any_of(s.begin(), s.end(), [](unsigned char c) { return c <= 0x20 || c == 0x7F; });
}

// "" when the URL is fine, else what is wrong with it.
std::string url_problem(const std::string& url) {
    if (url.empty()) return "";
    if (url.size() > kMaxUrlChars) return "is over " + std::to_string(kMaxUrlChars) + " characters";
    if (has_control_or_space(url)) return "has a space or a control character";
    if (!is_valid_utf8(url)) return "is not valid UTF-8";
    const std::string lower = to_lower(url);
    for (const char* scheme : {"https://", "http://", "market://", "market:", "itms-apps://", "itms-appss://"})
        if (lower.rfind(scheme, 0) == 0) return "";
    return "must start with https://, http://, market:, itms-apps:// or itms-appss:// (a page that opens javascript: "
           "or data: "
           "links is what ad networks refuse)";
}

std::string text_problem(const std::string& s, std::size_t maxChars) {
    if (!is_valid_utf8(s)) return "is not valid UTF-8";
    std::size_t chars = 0;
    for (unsigned char c : s) chars += (c & 0xC0) != 0x80;
    if (chars > maxChars) return "is over " + std::to_string(maxChars) + " characters";
    return "";
}

Error option_error(const std::string& pointer, const std::string& what, const std::string& hint) {
    return Error{"export: " + pointer + " " + what, hint};
}

std::string orientation_of(const Project& p) {
    if (p.orientation == "portrait" || p.orientation == "landscape") return p.orientation;
    return "auto";
}

// The <meta> tags (and Google's script tag) a network wants in <head>.
std::string network_meta(const std::string& network, const std::string& orientation) {
    if (network != "google") return "";
    // Google accepts portrait, landscape or portrait,landscape (no "auto"): a game that turns either way says both.
    const std::string content = orientation == "auto" ? "portrait,landscape" : orientation;
    return "<meta name=\"ad.orientation\" content=\"" + content + "\">\n<script src=\"" + kExitApiUrl + "\"></script>";
}

std::string json_for_script(const Json& j) {
    // Compact, invalid UTF-8 replaced, and every "<" escaped, so that nothing in a name or a URL can end the script element.
    return replace_all(j.dump(-1, ' ', false, Json::error_handler_t::replace), "<", "\\u003c");
}

std::string strip_template_comment(const std::string& page) {
    const std::size_t doctype = page.find("<!doctype");
    const std::size_t open = page.find("<!--", doctype == std::string::npos ? 0 : doctype);
    const std::size_t head = page.find("<html");
    if (open == std::string::npos || (head != std::string::npos && open > head)) return page;
    const std::size_t close = page.find("-->", open);
    if (close == std::string::npos) return page;
    std::size_t end = close + 3;
    if (end < page.size() && page[end] == '\n') ++end;
    return page.substr(0, open) + page.substr(end);
}

}  // namespace

Result<PlayableTarget> plan_playable(const ExportOptions& o, bool isPlayable) {
    PlayableTarget target;
    const ExportOptions defaults;
    if (!isPlayable) {
        std::vector<std::string> given;
        auto add = [&](bool set, const char* pointer) {
            if (set) given.push_back(pointer);
        };
        add(!o.network.empty(), "/network");
        add(!o.storeUrl.empty(), "/storeUrl");
        add(!o.iosUrl.empty(), "/iosUrl");
        add(!o.androidUrl.empty(), "/androidUrl");
        add(!o.endCardTitle.empty() || !o.endCardText.empty() || !o.endCardButton.empty() || !o.endCardIcon,
            "/endCard");
        add(o.maxSeconds != defaults.maxSeconds, "/maxSeconds");
        add(o.hintHand != defaults.hintHand, "/hintHand");
        add(o.hintX != defaults.hintX || o.hintY != defaults.hintY, "/hintPosition");
        add(o.installButton != defaults.installButton, "/installButton");
        add(o.strict, "/strict");
        if (!given.empty())
            return Error{"export: " + join(given, ", ") + (given.size() == 1 ? " applies" : " apply") +
                             " only to platform \"playable\" (this export is for " +
                             (o.platform.empty() ? std::string("this computer") : o.platform) + ")",
                         std::string("pass platform \"playable\", or remove ") + (given.size() == 1 ? "it" : "them")};
        return target;
    }

    if (!o.network.empty()) {
        const std::string id = to_lower(o.network);
        const Json entry = ad_network(id);
        const std::vector<std::string> ids = network_ids();
        if (!entry.is_object() || rule_of(entry.value("id", "")) == nullptr)
            return option_error("/network", "'" + o.network + "' is not an ad network of the table",
                                did_you_mean(id, ids) + " Leave /network out for one page that detects the network.");
        target.network = entry.value("id", "");
        target.zip = rule_of(target.network)->zip;
    }
    const std::pair<const std::string*, const char*> urls[] = {
        {&o.storeUrl, "/storeUrl"}, {&o.iosUrl, "/iosUrl"}, {&o.androidUrl, "/androidUrl"}};
    for (const auto& [url, pointer] : urls)
        if (const std::string why = url_problem(*url); !why.empty())
            return option_error(
                pointer, why,
                "pass the store page of the game, e.g. https://play.google.com/store/apps/details?id=...");
    const std::pair<const std::string*, std::pair<const char*, std::size_t>> texts[] = {
        {&o.endCardTitle, {"/endCard/title", 80}},
        {&o.endCardText, {"/endCard/text", 300}},
        {&o.endCardButton, {"/endCard/buttonText", 40}}};
    for (const auto& [text, rule] : texts)
        if (const std::string why = text_problem(*text, rule.second); !why.empty())
            return option_error(rule.first, why, "shorten it: an end card is read in a glance");
    if (o.maxSeconds < 0 || o.maxSeconds > kMaxSeconds)
        return option_error(
            "/maxSeconds",
            "must be from 0 to " + std::to_string(kMaxSeconds) + " (it is " + std::to_string(o.maxSeconds) + ")",
            "0 shows the end card only when the game ends; ad networks end a playable after 30 s or less");
    if (!(o.hintX >= 0.0 && o.hintX <= 1.0) || !(o.hintY >= 0.0 && o.hintY <= 1.0))
        return option_error("/hintPosition", "x and y are fractions of the page, from 0 to 1",
                            "{\"x\":0.5,\"y\":0.65} points at the middle, a little below the center");
    return target;
}

std::string playable_page_name(const Project& p, const PlayableTarget& target) {
    return target.zip ? std::string("index.html") : web_single_file_name(p);
}

Result<void> write_playable_page(const ExportOptions& options, const PlayableTarget& target, const Project& p,
                                 const WebPlayer& player, const stdfs::path& outRoot, const std::string& shellText,
                                 const std::string& faviconDataUrl, const std::string& endCardIconDataUrl,
                                 ExportReport& report) {
    const stdfs::path packFile = outRoot / kPackFileName;
    const std::uint64_t packBytes = web_file_size_of(packFile);
    // The same size rules as a single-file web page, before anything big is read.
    if (auto r = check_web_single_file(options, player, packBytes, true); !r.ok()) return r;

    const std::string shell = strip_template_comment(shellText);
    static const std::string kSlot = "{{inlineData}}";
    const std::size_t slot = shell.find(kSlot);
    if (slot == std::string::npos || shell.find(kSlot, slot + kSlot.size()) != std::string::npos)
        return err("export: the page template platforms/web/playable.html has no single {{inlineData}} placeholder",
                   "update factoria, or restore the placeholder in platforms/web/playable.html");

    const std::string orientation = orientation_of(p);
    Json config = Json::object();
    config["network"] = target.network;
    config["orientation"] = orientation;
    config["storeUrl"] = options.storeUrl;
    config["iosUrl"] = options.iosUrl;
    config["androidUrl"] = options.androidUrl;
    config["installButton"] = options.installButton;
    config["maxSeconds"] = options.maxSeconds;
    config["hint"] = Json::object({{"enabled", options.hintHand}, {"x", options.hintX}, {"y", options.hintY}});
    Json endCard = Json::object();
    if (!options.endCardTitle.empty()) endCard["title"] = options.endCardTitle;
    if (!options.endCardText.empty()) endCard["text"] = options.endCardText;
    if (!options.endCardButton.empty()) endCard["buttonText"] = options.endCardButton;
    if (!endCardIconDataUrl.empty()) endCard["icon"] = endCardIconDataUrl;
    config["endCard"] = endCard;

    std::vector<std::string> unknown;
    const std::map<std::string, std::string> values = {{"title", xml_escape(p.name)},
                                                       {"favicon", faviconDataUrl},
                                                       {"networkMeta", network_meta(target.network, orientation)},
                                                       {"playableConfig", json_for_script(config)},
                                                       {"wasmBytes", std::to_string(web_file_size_of(player.wasm))},
                                                       {"pakBytes", std::to_string(packBytes)}};
    std::string head = web_fill_page(shell.substr(0, slot), values, unknown);
    if (target.network == "tiktok") head += std::string("<script src=\"") + kTiktokSdkUrl + "\"></script>\n";
    const std::string tail = web_fill_page(shell.substr(slot + kSlot.size()), values, unknown);
    if (!unknown.empty())
        report.warnings.push_back("The page template has placeholders this factoria does not fill in ({{" +
                                  join(unknown, "}}, {{") +
                                  "}}), so the page shows them as they are. Update factoria, or the template "
                                  "platforms/web/playable.html");

    const std::string pageName = playable_page_name(p, target);
    const stdfs::path page = outRoot / pageName;
    std::ofstream out(os_path(page), std::ios::binary | std::ios::trunc);
    if (!out) return err("export: cannot write " + generic(page));
    out.write(head.data(), static_cast<std::streamsize>(head.size()));
    if (!web_write_wasm_block(out, player.wasm) || !(out << "</script>\n"))  // deflated, like the single-file page
        return err("export: cannot read " + generic(player.wasm) + " to inline it, or cannot write " + generic(page));
    const std::pair<const char*, const stdfs::path*> parts[] = {{"fa-pak", &packFile}, {"fa-js", &player.js}};
    for (const auto& [id, file] : parts) {
        out << "<script type=\"application/octet-stream\" id=\"" << id << "\">";  // never run: the page decodes it
        if (!web_write_base64_of(out, *file))
            return err("export: cannot read " + generic(*file) + " to inline it, or cannot write " + generic(page));
        out << "</script>\n";
    }
    // The licenses of the engine code in the player travel inside the file (the folder's FACTORIA_NOTICES.txt is not in a zip).
    out << "<script type=\"text/plain\" id=\"fa-notices\">"
        << web_script_safe(third_party_notices(
               NoticeScope::Game, std::set<std::string>(report.builtinFonts.begin(), report.builtinFonts.end())))
        << "</script>\n";
    out.write(tail.data(), static_cast<std::streamsize>(tail.size()));
    out.flush();
    if (!out) return err("export: cannot write " + generic(page) + " (is the disk full?)");
    out.close();
    std::error_code ec;
    stdfs::remove(os_path(packFile), ec);  // inlined: the page does not use it
    if (ec)
        report.warnings.push_back("Could not delete " + generic(packFile) + " after inlining it (" + ec.message() +
                                  "); the page does not need it");

    std::vector<std::string> written = {pageName};
    if (target.network == "tiktok") {
        // playable_orientation as the network table says: 0 either, 1 portrait only, 2 landscape only.
        const int code = orientation == "portrait" ? 1 : orientation == "landscape" ? 2 : 0;
        if (auto r =
                write_text(outRoot / kConfigFile, "{\n  \"playable_orientation\": " + std::to_string(code) + "\n}\n");
            !r.ok())
            return r;
        written.push_back(kConfigFile);
    }

    const NetworkRule* rule = target.network.empty() ? nullptr : rule_of(target.network);
    Json rules = Json::array();
    for (const char* shared : {"no fetch and no request of the page's own (the notices block holds license texts only)",
                               "audio starts after the first touch", "the first touch never opens the store",
                               "the page fits any size and both orientations"})
        rules.push_back(shared);
    if (rule) {
        for (const char* r : rule->rules) rules.push_back(r);
    } else {
        rules.push_back(
            "with no network named, Install calls the first API the page finds, in this order: ExitApi.exit(), "
            "FbPlayableAd.onCTAClick(), window.openAppStore(), mraid.open(url); else window.open(url)");
        rules.push_back(
            "if mraid is present: waits for ready and isViewable(), pauses on viewableChange(false), never expands, "
            "resizes or closes");
    }
    Json playable = Json::object();
    playable["network"] = target.network;
    playable["package"] = target.zip ? "zip" : "html";
    playable["page"] = pageName;
    playable["player"] =
        player.profile.empty() ? "full" : player.profile;  // "playable": the small player; "full": the page is larger
    playable["files"] = written;
    playable["installCall"] = rule ? rule->installCall
                                   : "the first of ExitApi.exit(), FbPlayableAd.onCTAClick(), window.openAppStore(), "
                                     "mraid.open(url), window.open(url)";
    playable["orientation"] = orientation;
    playable["externalScripts"] = target.network == "google"   ? Json::array({kExitApiUrl})
                                  : target.network == "tiktok" ? Json::array({kTiktokSdkUrl})
                                                               : Json::array();
    playable["storeUrls"] = Json::object({{"storeUrl", !options.storeUrl.empty()},
                                          {"iosUrl", !options.iosUrl.empty()},
                                          {"androidUrl", !options.androidUrl.empty()}});
    playable["endCard"] =
        Json::object({{"title", options.endCardTitle.empty() ? p.name : options.endCardTitle},
                      {"text", options.endCardText},
                      {"buttonText", options.endCardButton.empty() ? std::string("Install") : options.endCardButton},
                      {"icon", !endCardIconDataUrl.empty()}});
    playable["maxSeconds"] = options.maxSeconds;
    playable["hintHand"] = options.hintHand;
    playable["installButton"] = options.installButton;
    playable["rules"] = rules;
    playable["checks"] = Json::array();  // filled by finish_playable, once the zip is made
    report.playable = playable;

    if (target.network == "mintegral")
        report.warnings.push_back("playable: Mintegral asks for a zip laid out as name.zip > name > name.html (the "
                                  "same name, letters, digits and "
                                  "underscore). This export writes one html page: zip it by hand.");
    const bool needsUrl = target.network.empty() || target.network == "applovin" || target.network == "unity_ads" ||
                          target.network == "ironsource" || target.network == "moloco";
    if (needsUrl && options.storeUrl.empty() && options.iosUrl.empty() && options.androidUrl.empty())
        report.warnings.push_back(
            "playable: no store URL (storeUrl, iosUrl or androidUrl), so Install has nothing to open" +
            std::string(target.network.empty() ? " outside a network that opens its own" : " on this network") +
            ". Pass storeUrl, e.g. https://play.google.com/store/apps/details?id=com.example.game");

    report.format = "html";
    report.artifact = generic(page);
    report.mode = player.from;
    report.nextSteps.push_back(
        "Open " + generic(page) +
        " in a browser to try the ad: the first touch starts the sound and shows the Install button, "
        "and Install opens the store URL in a new tab when no ad network is there. " +
        std::to_string(stdfs::file_size(os_path(page), ec) / 1024) + " KB.");
    return {};
}

Result<void> zip_playable(const stdfs::path& outRoot, const stdfs::path& zipFile, ExportReport& report) {
    std::vector<std::string> names;
    if (report.playable.is_object() && report.playable.contains("files") && report.playable["files"].is_array())
        for (const Json& n : report.playable["files"])
            if (n.is_string()) names.push_back(n.get<std::string>());
    if (names.empty() || names.front() != "index.html")
        return err("export: the playable export has no index.html to zip", "this is a bug in factoria; report it");
    ZipWriter zip(zipFile);
    for (const std::string& name : names) {
        const stdfs::path file = outRoot / name;
        auto data = read_file(file);
        if (!data) return err("export: cannot read " + generic(file) + " to zip it");
        if (data->size() >= 0xFFFFFFFFull)
            return err("export: the playable page is over 4 GB, more than a zip made here can hold",
                       "no ad network takes such a page: make the game smaller");
        if (auto r = zip.add(name, *data, true); !r.ok()) return r;
    }
    if (auto r = zip.finish(); !r.ok()) return r;
    std::error_code ec;
    const std::uint64_t bytes = stdfs::file_size(os_path(zipFile), ec);
    report.format = "zip";
    report.artifact = generic(zipFile);
    report.playable["zipBytes"] = ec ? 0 : bytes;
    report.nextSteps.push_back("Upload " + generic(zipFile) + " to the ad network: " + join(names, " and ") +
                               " at the zip's root. The folder " + generic(outRoot) +
                               " holds the same files unzipped.");
    return {};
}

Result<void> finish_playable(const ExportOptions& options, const PlayableTarget& target, const Project& p,
                             const stdfs::path& outRoot, ExportReport& report) {
    if (!report.playable.is_object()) return {};
    constexpr std::uintmax_t kMaxScriptBytes = 1u << 20;  // a script bigger than this is not read
    constexpr std::size_t kMaxScripts = 200;

    PlayableArtifact artifact;
    artifact.network = target.network;
    artifact.orientation = orientation_of(p);
    artifact.hasStoreUrl = !options.storeUrl.empty() || !options.iosUrl.empty() || !options.androidUrl.empty();
    const std::string pageName = playable_page_name(p, target);
    auto html = read_file(outRoot / pageName);
    if (!html)
        return err("export: cannot read " + generic(outRoot / pageName) + " to check it against the ad networks");
    artifact.html = std::move(*html);
    if (target.zip) {
        artifact.hasZip = true;
        artifact.zipBytes = report.playable.value("zipBytes", std::uint64_t(0));
        if (report.playable.contains("files") && report.playable["files"].is_array())
            for (const Json& n : report.playable["files"])
                if (n.is_string()) artifact.zipEntries.push_back(n.get<std::string>());
    }
    // The game's own scripts (not the engine's) that ship: the list an export packs (export.exclude, autoplay.js, tools/, tests/ and
    // dot names are not in the page, so they are not scanned), sorted, so the findings come in the same order on every machine.
    std::error_code ec;
    std::vector<std::string> skipped;  // not read: said in a warning
    std::size_t scripts = 0;
    for (const std::string& rel : shipped_files(p, outRoot)) {  // sorted
        if (rel.rfind("scripts/", 0) != 0 || to_lower(fs::extension(rel)) != ".js") continue;
        if (++scripts > kMaxScripts) {
            skipped.push_back(rel);
            continue;
        }
        const stdfs::path file = p.dir / fs::path_from_utf8(rel);
        const std::uintmax_t size = stdfs::file_size(os_path(file), ec);
        if (ec || size > kMaxScriptBytes) {
            skipped.push_back(rel);
            continue;
        }
        if (auto text = read_file(file))
            artifact.scripts.emplace_back(rel, std::move(*text));
        else
            skipped.push_back(rel);
    }
    if (!skipped.empty()) {
        std::string list;
        for (std::size_t i = 0; i < skipped.size() && i < 5; ++i) list += (i ? ", " : "") + skipped[i];
        if (skipped.size() > 5) list += ", and " + std::to_string(skipped.size() - 5) + " more";
        report.warnings.push_back(
            "playable: " + std::to_string(skipped.size()) + " script(s) were not checked against the ad network (" +
            list + "): the check reads the first " + std::to_string(kMaxScripts) + " scripts of the game, each up to " +
            std::to_string(kMaxScriptBytes >> 20) + " MB, so an outside address in them is not reported");
    }

    const Json result = check_playable_networks(artifact);
    report.playable["checks"] = result["findings"];
    report.playable["networkTable"] = result["table"];
    report.playable["checkedOn"] = result.value("checkedOn", "");
    if (!target.zip) {
        // An earlier export of this game for google or tiktok left its zip next to the folder: this export is one html page.
        stdfs::path oldZip = outRoot;
        oldZip += ".zip";
        std::error_code rc;
        if (stdfs::is_regular_file(os_path(oldZip), rc)) {
            stdfs::remove(os_path(oldZip), rc);
            if (rc)
                report.warnings.push_back("Could not delete " + generic(oldZip) + " from an earlier export (" +
                                          rc.message() + "): it is not part of this one, do not upload it");
        }
    }
    return {};
}

std::optional<Error> playable_strict_error(const ExportOptions& options, const ExportReport& report) {
    if (!options.strict || options.network.empty() || !report.playable.is_object() ||
        !report.playable.contains("checks"))
        return std::nullopt;
    std::vector<std::string> errors;
    for (const Json& f : report.playable["checks"])
        if (f.value("severity", "") == "error")
            errors.push_back("  [" + f.value("kind", "") + "] " + f.value("message", "") + " (" + f.value("hint", "") +
                             ")");
    if (errors.empty()) return std::nullopt;
    const Json shown = Json::object(
        {{"checkedOn", report.playable.value("checkedOn", "")}, {"table", report.playable["networkTable"]}});
    std::string message = "export: the playable ad written to " + report.outputDir +
                          " does not pass the checks of network '" + options.network + "' (strict is on):\n" +
                          join(errors, "\n");
    for (const std::string& line : playable_table_lines(shown)) message += "\n" + line;
    return Error{message,
                 "the files were written and can be opened; fix what the findings say and export again, or leave "
                 "strict off to get them as warnings"};
}

}  // namespace fa::export_detail
