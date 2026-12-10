// Checks of a playable ad against the rules of an ad network: see fa/tooling/export_playable_check.h.
#include "fa/tooling/export_playable_check.h"

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <set>
#include <string_view>

#include "fa/tooling/ad_networks.h"

namespace fa {

namespace {

constexpr std::size_t kScanBytes =
    32u * 1024 * 1024;                   // the page outside its data blocks, and each script, is read up to this
constexpr std::size_t kMaxPerKind = 20;  // findings of one kind and one network
constexpr std::size_t kTagChars = 4096;  // a tag longer than this is not read

std::string lower_of(const std::string& s, std::size_t limit) {
    std::string out(s.begin(), s.begin() + static_cast<std::ptrdiff_t>(std::min(s.size(), limit)));
    std::transform(out.begin(), out.end(), out.begin(),
                   [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return out;
}

std::string bytes_text(std::uint64_t b) {
    char buf[48];
    if (b >= 1024ull * 1024)
        std::snprintf(buf, sizeof buf, "%.2f MB", static_cast<double>(b) / 1048576.0);
    else if (b >= 1024)
        std::snprintf(buf, sizeof buf, "%.1f KB", static_cast<double>(b) / 1024.0);
    else
        std::snprintf(buf, sizeof buf, "%llu bytes", static_cast<unsigned long long>(b));
    return buf;
}

// The page without its data blocks, and the size of each block.
struct Parts {
    std::string rest;  // what is left: the wrapper, its options and the network's tags
    std::vector<std::pair<std::string, std::uint64_t>> blocks;  // name, bytes of the blocks cut out
    std::uint64_t cut = 0;
};

Parts split_page(const std::string& html) {
    struct Block {
        const char* id;
        const char* name;
    };
    static const Block kBlocks[] = {{"fa-wasm", "wasm (the engine)"},
                                    {"fa-pak", "game data (game.pak)"},
                                    {"fa-js", "player script"},
                                    {"fa-notices", "licenses"},
                                    {"fa-playable-config", "options"}};
    struct Cut {
        std::size_t begin, end;
        const char* name;
    };
    std::vector<Cut> cuts;
    for (const Block& b : kBlocks) {
        const std::string marker = std::string("id=\"") + b.id + "\">";
        const std::size_t at = html.find(marker);
        if (at == std::string::npos) continue;
        const std::size_t start = at + marker.size();
        std::size_t end = html.find("</script>", start);  // no end tag: the block is the rest of the file
        if (end == std::string::npos) end = html.size();
        cuts.push_back({start, end, b.name});
    }
    std::sort(cuts.begin(), cuts.end(), [](const Cut& a, const Cut& c) { return a.begin < c.begin; });
    Parts parts;
    std::size_t at = 0;
    for (const Cut& c : cuts) {
        if (c.begin < at) continue;  // inside an earlier block: hostile or malformed, counted there
        parts.rest.append(html, at, c.begin - at);
        parts.blocks.emplace_back(c.name, c.end - c.begin);
        parts.cut += c.end - c.begin;
        at = c.end;
    }
    parts.rest.append(html, at, std::string::npos);
    return parts;
}

// The value of attribute `name` (src, href) of the tag that starts at `tagStart`; "" when it has none. Reads at most kTagChars
// characters from the tag's start: a page of many `<script` with no `>` costs a bounded read per tag, not one of the whole page.
std::string attribute_of(const std::string& lower, std::size_t tagStart, const char* name) {
    const std::string_view window = std::string_view(lower).substr(tagStart, kTagChars);
    const std::size_t end = std::min(window.find('>'), window.size());
    const std::string key = std::string(name) + "=";
    for (std::size_t at = window.find(key); at != std::string_view::npos && at < end; at = window.find(key, at + 1)) {
        if (at > 0 && !std::isspace(static_cast<unsigned char>(window[at - 1]))) continue;
        std::size_t v = at + key.size();
        if (v >= end) return "";
        const char quote = window[v] == '"' || window[v] == '\'' ? window[v++] : '\0';
        std::size_t e = v;
        while (e < end && (quote ? window[e] != quote : !std::isspace(static_cast<unsigned char>(window[e])))) ++e;
        return std::string(window.substr(v, e - v));
    }
    return "";
}

struct References {
    std::set<std::pair<std::string, std::string>> urls;  // (host, scheme), sorted
    std::vector<std::string> relative;    // files the page names that are not inside it (script src, link href, url())
    std::vector<std::string> scriptSrcs;  // every <script src=...>
    std::set<std::string> apis;           // fetch, XMLHttpRequest, sendBeacon, WebSocket
};

std::string host_of(const std::string& lower, std::size_t from) {
    std::size_t e = from;
    while (e < lower.size() && std::string("/?#\"'()<>\\,; ]").find(lower[e]) == std::string::npos &&
           !std::isspace(static_cast<unsigned char>(lower[e])))
        ++e;
    std::string host = lower.substr(from, e - from);
    if (const std::size_t at = host.rfind('@'); at != std::string::npos) host.erase(0, at + 1);
    if (const std::size_t colon = host.find(':'); colon != std::string::npos) host.erase(colon);
    return host;
}

References scan_references(const std::string& text) {
    References refs;
    const std::string lower = lower_of(text, kScanBytes);
    for (const char* scheme : {"http://", "https://"}) {
        const std::string s = scheme;
        for (std::size_t at = lower.find(s); at != std::string::npos; at = lower.find(s, at + s.size())) {
            const std::string host = host_of(lower, at + s.size());
            if (host.empty() || host == "www.w3.org") continue;  // an XML namespace names no request
            refs.urls.emplace(host, s.substr(0, s.size() - 3));
        }
    }
    auto relative = [&](const std::string& v) {
        if (v.empty() || v[0] == '#' || v.rfind("data:", 0) == 0 || v.rfind("http", 0) == 0 ||
            v.rfind("blob:", 0) == 0 || v.rfind("javascript:", 0) == 0)
            return;
        if (refs.relative.size() < kMaxPerKind &&
            std::find(refs.relative.begin(), refs.relative.end(), v) == refs.relative.end())
            refs.relative.push_back(v);
    };
    for (std::size_t at = lower.find("<script"); at != std::string::npos; at = lower.find("<script", at + 1)) {
        const std::string src = attribute_of(lower, at, "src");
        if (src.empty()) continue;
        refs.scriptSrcs.push_back(src);
        relative(src);
    }
    for (std::size_t at = lower.find("<link"); at != std::string::npos; at = lower.find("<link", at + 1))
        relative(attribute_of(lower, at, "href"));
    // url() of a style sheet (not the URL( of a script: `new URL(` and `createObjectURL(` are no request of a file).
    // The next search starts after the sheet that was read: a page of many `<style` with no `</style>` is one pass, not one per tag.
    for (std::size_t sheet = lower.find("<style"); sheet != std::string::npos;) {
        const std::size_t end = std::min(lower.find("</style>", sheet), lower.size());
        const std::string_view body =
            std::string_view(lower).substr(sheet, end - sheet);  // the searches stop at the sheet's end
        for (std::size_t at = body.find("url("); at != std::string_view::npos; at = body.find("url(", at + 1)) {
            std::size_t v = at + 4;
            if (v < body.size() && (body[v] == '"' || body[v] == '\'')) ++v;
            std::size_t e = v;
            while (e < body.size() && e < v + 512 && std::string("\"')").find(body[e]) == std::string::npos) ++e;
            relative(std::string(body.substr(v, e - v)));
        }
        sheet = lower.find("<style", end);
    }
    for (const char* api : {"fetch(", "xmlhttprequest", "sendbeacon(", "websocket("})
        if (lower.find(api) != std::string::npos) refs.apis.insert(api);
    return refs;
}

struct SizeInfo {
    std::uint64_t bytes = 0, limit = 0;
    bool over = false;
    std::string measuredOn;
    bool approximate = false;  // measured on a zip, but only the html was measured
};

std::vector<std::string> string_list(const Json& j, const char* key) {
    std::vector<std::string> out;
    if (j.is_object() && j.contains(key) && j[key].is_array())
        for (const Json& v : j[key])
            if (v.is_string()) out.push_back(v.get<std::string>());
    return out;
}

Json check_one(const PlayableArtifact& a, const Json& net, SizeInfo& size) {
    Json findings = Json::array();
    const std::string id = net.value("id", "");
    const Json checks = net.contains("checks") && net["checks"].is_object() ? net["checks"] : Json::object();
    const bool unverified = net.value("unverified", false);
    const std::string policy = checks.value("externalPolicy", "unknown");
    const std::vector<std::string> allowedHosts = string_list(checks, "allowedExternalHosts");
    const std::string sourceHint = "the table's figures and where they come from: tools/common/data/ad_networks.json";
    auto add = [&](const char* kind, const char* severity, std::string message, std::string hint) {
        findings.push_back(Json::object({{"network", id},
                                         {"kind", kind},
                                         {"severity", severity},
                                         {"message", std::move(message)},
                                         {"hint", std::move(hint)}}));
    };

    const Parts parts = split_page(a.html);

    // ---- size ----
    {
        const std::uint64_t htmlBytes = a.html.size();
        size.measuredOn = net.value("measuredOn", "html");
        const bool zipMeasured = size.measuredOn == "zip" && a.hasZip;
        size.approximate = size.measuredOn == "zip" && !a.hasZip;
        size.bytes = zipMeasured ? a.zipBytes : htmlBytes;
        size.limit = net.value("maxBytes", std::uint64_t(0));
        const bool exclusive = net.value("maxBytesExclusive", false);
        size.over = size.limit > 0 && (exclusive ? size.bytes >= size.limit : size.bytes > size.limit);
        if (size.over) {
            std::vector<std::pair<std::string, std::uint64_t>> list = parts.blocks;
            list.erase(std::remove_if(list.begin(), list.end(), [](const auto& p) { return p.first == "options"; }),
                       list.end());
            list.emplace_back(
                "page and wrapper", htmlBytes - std::min(htmlBytes, parts.cut) + [&] {
                    for (const auto& p : parts.blocks)
                        if (p.first == "options") return p.second;
                    return std::uint64_t(0);
                }());
            std::stable_sort(list.begin(), list.end(),
                             [](const auto& x, const auto& y) { return x.second > y.second; });
            std::string biggest;
            for (std::size_t i = 0; i < list.size() && i < 3; ++i)
                biggest += (i ? ", " : "") + list[i].first + " " + bytes_text(list[i].second);
            std::string what = std::string(zipMeasured ? "the zip is " : "the html page is ") + bytes_text(size.bytes) +
                               ", over the limit of " + bytes_text(size.limit) + " by " +
                               bytes_text(size.bytes - size.limit + (exclusive ? 1 : 0)) +
                               "; the biggest parts of the page: " + biggest;
            if (size.approximate)
                what += ". The network measures a zip, which is smaller than the html (the data inside is base64), so "
                        "zip the page to measure it";
            if (unverified) what += ". The limit is not confirmed by the network's own page (unverified)";
            add("size", size.approximate || unverified ? "warning" : "error", what,
                "build the web player for size (preset web-playable, docs/design/BUILDING_RELEASE.md, \"Player size "
                "budgets\") and shrink the game's data: assets.optimize_report says what each texture, model and scene "
                "costs");
        }
        const std::uint64_t htmlMax = net.value("htmlMaxBytes", std::uint64_t(0));
        if (htmlMax > 0 && htmlBytes > htmlMax)
            add("size", "error",
                "the html page is " + bytes_text(htmlBytes) + ", over the network's limit of " + bytes_text(htmlMax) +
                    " for the html file inside the zip",
                "shrink the game: the engine and the game data are inlined in the page; " + sourceHint);
    }

    // ---- external_url ----
    {
        const char* severity = policy == "unknown" ? "warning" : "error";
        const std::string policyText = policy == "none"        ? "does not allow any request to an outside address"
                                       : policy == "allowlist" ? "allows only some outside hosts"
                                       : policy == "https" ? "allows only https addresses"
                                                           : "has no confirmed rule on outside addresses (unverified)";
        auto scan = [&](const std::string& text, const std::string& where) {
            const References refs = scan_references(text);
            std::size_t n = 0;
            for (const auto& [host, scheme] : refs.urls) {
                if (std::find(allowedHosts.begin(), allowedHosts.end(), host) != allowedHosts.end()) continue;
                if (policy == "https" && scheme == "https") continue;
                if (++n > kMaxPerKind) break;
                add(
                    "external_url", severity,
                    where + " refers to " + scheme + "://" + host + ", and the network " + policyText,
                    allowedHosts.empty() ? "remove the address: everything the ad needs travels inside the page"
                                         : "remove the address; the hosts this network allows: " + [&] {
                                               std::string s;
                                               for (const std::string& h : allowedHosts)
                                                   s += (s.empty() ? "" : ", ") + h;
                                               return s;
                                           }());
            }
            for (const std::string& rel : refs.relative)
                if (!(a.hasZip && std::find(a.zipEntries.begin(), a.zipEntries.end(), rel) != a.zipEntries.end()))
                    add("external_url", severity,
                        where + " loads the file '" + rel + "', which is not inside the page" +
                            (a.hasZip ? " or the zip" : ""),
                        "inline it in the page, or load nothing: a one-file ad has no other files");
            if (policy != "https")
                for (const std::string& api : refs.apis)
                    add("external_url", severity, where + " uses " + api + ", and the network " + policyText,
                        "a playable ad makes no requests: the game's data is in the page");
        };
        scan(parts.rest, "the page");
        for (const auto& [name, text] : a.scripts) scan(text, "the script " + name);
    }

    // ---- forbidden_api ----
    for (const std::string& api : string_list(checks, "forbiddenApis")) {
        auto in = [&](const std::string& text) { return text.substr(0, kScanBytes).find(api) != std::string::npos; };
        if (in(parts.rest))
            add("forbidden_api", "error", "the page uses " + api + ", which the network forbids",
                "remove it from the page's template or the game's scripts");
        for (const auto& [name, text] : a.scripts)
            if (in(text))
                add("forbidden_api", "error", "the script " + name + " uses " + api + ", which the network forbids",
                    "keep the state in memory: the page gives the game an in-memory stand-in for storage on Google");
    }

    // ---- missing_cta ----
    {
        const References refs = scan_references(parts.rest);
        const std::string call = net.contains("api") && net["api"].is_object() ? net["api"].value("cta", "") : "";
        for (const std::string& token : string_list(checks, "requiredTokens"))
            if (parts.rest.find(token) == std::string::npos) {
                add("missing_cta", "error", "the install call of the network (" + token + ") is not in the page",
                    "the network wants: " + call + ". Export with the network's id so the page calls it");
                break;
            }
        const std::string script = checks.value("requiredScript", "");
        if (!script.empty() && std::none_of(refs.scriptSrcs.begin(), refs.scriptSrcs.end(),
                                            [&](const std::string& s) { return s.find(script) != std::string::npos; }))
            add("missing_cta", "error", "the page has no <script src> for " + script + ", which the network requires",
                "export with the network's id (" + id + "): the page then includes it");
        const std::string kind = net.contains("api") && net["api"].is_object() ? net["api"].value("kind", "") : "";
        if (!a.hasStoreUrl && (kind == "mraid2" || kind == "mraid3" || id == "moloco"))
            add("missing_cta", "warning", "no store URL was given, so Install has nothing to open on this network",
                "pass storeUrl (or iosUrl and androidUrl), e.g. "
                "https://play.google.com/store/apps/details?id=com.example.game");
    }

    // ---- orientation ----
    if (checks.value("orientationDeclared", false)) {
        bool declared = false;
        if (id == "google")
            declared = lower_of(parts.rest, kScanBytes).find("name=\"ad.orientation\"") != std::string::npos;
        else if (id == "tiktok")
            declared =
                a.hasZip && std::find(a.zipEntries.begin(), a.zipEntries.end(), "config.json") != a.zipEntries.end();
        if (!declared)
            add("orientation", "error",
                std::string("the network needs the orientation declared (") +
                    (id == "google" ? "the ad.orientation meta tag" : "config.json with playable_orientation") +
                    ") and the export has none",
                "export with the network's id (" + id + "): the page then declares it");
        else if (a.orientation == "auto")
            add("orientation", "warning",
                "factoria.json declares no single orientation, so the page tells the network it works in both",
                "set display.orientation to portrait or landscape in factoria.json when the game is made for one; "
                "leave it "
                "when the game works both ways");
    }
    return findings;
}

}  // namespace

Json check_playable(const PlayableArtifact& artifact, const Json& network) {
    SizeInfo size;
    if (!network.is_object()) return Json::array();
    return check_one(artifact, network, size);
}

Json check_playable_networks(const PlayableArtifact& artifact) {
    Json result = Json::object();
    const Json& all = ad_networks();
    result["checkedOn"] = all.value("checkedOn", "");
    Json findings = Json::array(), table = Json::array();
    if (all.contains("networks") && all["networks"].is_array())
        for (const Json& net : all["networks"]) {
            if (!net.is_object()) continue;
            if (!artifact.network.empty() && net.value("id", "") != artifact.network) continue;
            SizeInfo size;
            const Json f = check_one(artifact, net, size);
            int errors = 0, warnings = 0;
            for (const Json& x : f) {
                (x.value("severity", "") == "error" ? errors : warnings)++;
                findings.push_back(x);
            }
            const std::string verdict = size.over ? "over" : errors > 0 ? "issues" : "fits";
            std::string text = std::string(size.over ? "over (" : "fits (") + bytes_text(size.bytes) + " of " +
                               bytes_text(size.limit) + ")";
            if (size.approximate) text += ", html measured: the network measures a zip";
            Json row = Json::object({{"network", net.value("id", "")},
                                     {"name", net.value("name", "")},
                                     {"measuredOn", size.measuredOn},
                                     {"bytes", size.bytes},
                                     {"limit", size.limit},
                                     {"verdict", verdict},
                                     {"text", text},
                                     {"errors", errors},
                                     {"warnings", warnings},
                                     {"unverified", net.value("unverified", false)}});
            if (net.contains("sources") && net["sources"].is_array() && !net["sources"].empty() &&
                net["sources"][0].is_string())
                row["source"] = net["sources"][0];
            table.push_back(std::move(row));
        }
    result["findings"] = std::move(findings);
    result["table"] = std::move(table);
    return result;
}

std::vector<std::string> playable_table_lines(const Json& result) {
    std::vector<std::string> out;
    if (!result.is_object() || !result.contains("table") || !result["table"].is_array() || result["table"].empty())
        return out;
    std::string line = "Playable ad against each network (the table was compared with the networks' own pages on " +
                       result.value("checkedOn", std::string("an unknown date")) + "; networks change their rules):";
    for (const Json& r : result["table"]) {
        const int errors = r.value("errors", 0), warnings = r.value("warnings", 0);
        line += "\n  " + r.value("network", "") + "  " + r.value("measuredOn", "") + " " + r.value("text", "") + "  " +
                std::to_string(errors) + " error(s), " + std::to_string(warnings) + " warning(s)" +
                (r.value("unverified", false) ? "  [limits unverified]" : "");
    }
    out.push_back(line);
    return out;
}

}  // namespace fa
