// The checks of a playable ad against an ad network (fa/tooling/export_playable_check.h): a pure function over the page's text, the
// zip's entries and the network's record, so every case here builds the bytes by hand.
#include <doctest.h>

#include <string>

#include "fa/tooling/ad_networks.h"
#include "fa/tooling/export_playable_check.h"

using namespace fa;

namespace {

// A page like the export's: the wrapper (with every install call the page knows) and the data blocks.
std::string page(std::size_t wasmChars = 100, const std::string& extraHead = "", const std::string& extraBody = "") {
    return "<!doctype html><html><head><meta charset=\"utf-8\">" + extraHead +
           "<link rel=\"icon\" href=\"data:image/png;base64,AAAA\"></head><body>"
           "<script type=\"application/json\" "
           "id=\"fa-playable-config\">{\"storeUrl\":\"https://play.google.com/x\"}</script>"
           "<script type=\"application/octet-stream\" id=\"fa-wasm\">" +
           std::string(wasmChars, 'A') +
           "</script><script type=\"application/octet-stream\" id=\"fa-pak\">BBBB</script>"
           "<script type=\"application/octet-stream\" id=\"fa-js\">fetch('https://cdn.example.com/x.js')</script>"
           "<script type=\"text/plain\" id=\"fa-notices\">see https://example.org/license</script>"
           "<script id=\"fa-playable-core\">ExitApi.exit(); FbPlayableAd.onCTAClick(); window.openAppStore(); "
           "mraid.open(u);"
           " win.install(); parent.postMessage('download','*');" +
           extraBody + "</script></body></html>";
}

PlayableArtifact artifact_for(const std::string& network, const std::string& html) {
    PlayableArtifact a;
    a.network = network;
    a.html = html;
    a.orientation = "portrait";
    return a;
}

std::string with_tags(const std::string& network) {
    if (network == "google")
        return page(100, "<meta name=\"ad.orientation\" content=\"portrait\"><script "
                         "src=\"https://tpc.googlesyndication.com/pagead/gadgets/html5/api/exitapi.js\"></script>");
    if (network == "tiktok")
        return page(
            100,
            "<script "
            "src=\"https://sf16-muse-va.ibytedtos.com/obj/union-fe-nc-i18n/playable/sdk/playable-sdk.js\"></script>");
    return page();
}

Json network_record(const std::string& id) {
    Json n = ad_network(id);
    REQUIRE(n.is_object());
    return n;
}

int count(const Json& findings, const std::string& kind, const std::string& severity = "") {
    int n = 0;
    for (const Json& f : findings)
        if (f.value("kind", "") == kind && (severity.empty() || f.value("severity", "") == severity)) ++n;
    return n;
}

bool mentions(const Json& findings, const std::string& text) {
    for (const Json& f : findings)
        if (f.value("message", "").find(text) != std::string::npos) return true;
    return false;
}

}  // namespace

TEST_CASE("playable check: the table of networks carries the data the checks read") {
    const Json& all = ad_networks();
    REQUIRE(all.contains("networks"));
    for (const Json& n : all["networks"]) {
        CHECK_MESSAGE(n.contains("checks"), n.value("id", ""));
        CHECK_MESSAGE(n["checks"].contains("externalPolicy"), n.value("id", ""));
        CHECK_MESSAGE(n.value("maxBytes", 0) > 0, n.value("id", ""));
        CHECK_MESSAGE(n.contains("sources"), n.value("id", ""));
    }
    CHECK(all.value("checkedOn", "") != "");
}

TEST_CASE("playable check: a page that passes has no findings") {
    for (const char* id : {"google", "tiktok", "applovin", "unity_ads"}) {
        PlayableArtifact a = artifact_for(id, with_tags(id));
        if (std::string(id) == "google") {
            a.hasZip = true;
            a.zipBytes = 1000;
            a.zipEntries = {"index.html"};
        }
        if (std::string(id) == "tiktok") {
            a.hasZip = true;
            a.zipBytes = 1000;
            a.zipEntries = {"index.html", "config.json"};
        }
        const Json f = check_playable(a, network_record(id));
        // The fake page holds a fetch() and an address in its data blocks: the data blocks are never scanned.
        INFO(id << ": " << f.dump());
        CHECK(count(f, "size") == 0);
        CHECK(count(f, "orientation") == 0);
        CHECK(count(f, "missing_cta") == 0);
    }
}

TEST_CASE("playable check: size is measured on what the network measures, and says what is big") {
    const Json google = network_record("google");
    PlayableArtifact a = artifact_for("google", with_tags("google"));
    a.hasZip = true;
    a.zipEntries = {"index.html"};
    a.zipBytes = 5242880;  // exactly the limit: fits
    CHECK(count(check_playable(a, google), "size") == 0);
    a.zipBytes = 5242881;
    Json f = check_playable(a, google);
    REQUIRE(count(f, "size", "error") == 1);
    CHECK(mentions(f, "over the limit of 5.00 MB by 1 bytes"));
    CHECK(mentions(f, "wasm (the engine)"));
    CHECK(f[0]["hint"].get<std::string>().find("web-playable") != std::string::npos);  // the hint names the slim player

    // Unity's limit is exclusive: "smaller than 5 MB".
    PlayableArtifact u = artifact_for("unity_ads", page(5242880));
    f = check_playable(u, network_record("unity_ads"));
    CHECK(count(f, "size", "error") == 1);
    CHECK(mentions(f, "the biggest parts of the page: wasm (the engine) 5.00 MB"));

    // A network that measures a zip, with only the html written: over is a warning (the zip is smaller).
    PlayableArtifact m = artifact_for("vungle", page(6 * 1024 * 1024));
    f = check_playable(m, network_record("vungle"));
    CHECK(count(f, "size", "warning") == 1);
    CHECK(mentions(f, "zip the page to measure it"));

    // Meta also limits the html inside the zip.
    PlayableArtifact meta = artifact_for("meta", page(3 * 1024 * 1024));
    f = check_playable(meta, network_record("meta"));
    CHECK(mentions(f, "for the html file inside the zip"));
}

TEST_CASE("playable check: outside addresses are judged by the network's policy") {
    const std::string body = "x = 'https://evil.example.com/a.js'; y = 'http://other.example.org'; "
                             "var s = document.createElement('script'); fetch(u); new XMLHttpRequest();";
    // none: every address and request is an error, in a fixed order (sorted by host).
    Json f = check_playable(artifact_for("applovin", page(100, "", body)), network_record("applovin"));
    CHECK(count(f, "external_url", "error") == 4);  // two hosts, fetch(, xmlhttprequest
    CHECK(f[0]["message"].get<std::string>().find("evil.example.com") != std::string::npos);
    CHECK(f.dump() == check_playable(artifact_for("applovin", page(100, "", body)), network_record("applovin")).dump());

    // allowlist: Google's own exit API passes, a font host passes, others do not.
    const std::string head = "<script src=\"https://tpc.googlesyndication.com/x/exitapi.js\"></script>"
                             "<link href=\"https://fonts.googleapis.com/css\" rel=\"stylesheet\">";
    f = check_playable(artifact_for("google", page(100, head, "a='https://evil.example.com'")),
                       network_record("google"));
    CHECK(count(f, "external_url") == 1);
    CHECK(mentions(f, "evil.example.com"));
    // TikTok allows its own sdk host only.
    f = check_playable(artifact_for("tiktok", with_tags("tiktok")), network_record("tiktok"));
    CHECK(count(f, "external_url") == 0);
    // https: ironSource takes https addresses and refuses http.
    f = check_playable(
        artifact_for("ironsource", page(100, "", "a='https://ok.example.com'; b='http://no.example.com'")),
        network_record("ironsource"));
    CHECK(count(f, "external_url", "error") == 1);
    CHECK(mentions(f, "http://no.example.com"));
    // unknown rules: a warning, never an error.
    f = check_playable(artifact_for("mintegral", page(100, "", "a='https://x.example.com'")),
                       network_record("mintegral"));
    CHECK(count(f, "external_url", "warning") == 1);
    CHECK(count(f, "external_url", "error") == 0);
    // The game's scripts are scanned too, by name.
    PlayableArtifact a = artifact_for("applovin", page());
    a.scripts = {{"scripts/net.js", "const r = fetch('https://api.example.com/score');"}};
    f = check_playable(a, network_record("applovin"));
    CHECK(mentions(f, "the script scripts/net.js refers to https://api.example.com"));
    // A relative file is not inside a one-file page.
    f = check_playable(artifact_for("applovin", page(100, "<script src=\"game.js\"></script>")),
                       network_record("applovin"));
    CHECK(mentions(f, "loads the file 'game.js'"));
    // url() of a style sheet names a file; the URL( of a script does not.
    f = check_playable(artifact_for("applovin", page(100, "<style>a{background:url(bg.png)}</style>")),
                       network_record("applovin"));
    CHECK(mentions(f, "loads the file 'bg.png'"));
    f = check_playable(artifact_for("applovin", page(100, "", "const u = new URL(x); URL.createObjectURL(b);")),
                       network_record("applovin"));
    CHECK(count(f, "external_url") == 0);
    // The xml namespace of an svg is no request.
    f = check_playable(artifact_for("applovin", page(100, "", "<svg xmlns=\"http://www.w3.org/2000/svg\">")),
                       network_record("applovin"));
    CHECK(count(f, "external_url") == 0);
}

TEST_CASE("playable check: forbidden APIs in the page and in the game's scripts") {
    PlayableArtifact a = artifact_for("google", with_tags("google"));
    a.hasZip = true;
    a.zipEntries = {"index.html"};
    CHECK(count(check_playable(a, network_record("google")), "forbidden_api") == 0);
    a.scripts = {{"scripts/save.js", "localStorage.setItem('a', 1);"}};
    Json f = check_playable(a, network_record("google"));
    REQUIRE(count(f, "forbidden_api", "error") == 1);
    CHECK(mentions(f, "the script scripts/save.js uses localStorage"));
    CHECK(count(check_playable(artifact_for("google", page(100, "", "sessionStorage.x = 1")), network_record("google")),
                "forbidden_api") == 1);
    // Another network does not forbid it.
    a = artifact_for("applovin", page());
    a.scripts = {{"scripts/save.js", "localStorage.setItem('a', 1);"}};
    CHECK(count(check_playable(a, network_record("applovin")), "forbidden_api") == 0);
}

TEST_CASE("playable check: the install call must be reachable") {
    // A page for google without its exitapi.js tag, and one for tiktok without the sdk.
    Json f = check_playable(artifact_for("google", page()), network_record("google"));
    CHECK(mentions(f, "no <script src> for exitapi.js"));
    f = check_playable(artifact_for("tiktok", page()), network_record("tiktok"));
    CHECK(mentions(f, "playable-sdk.js"));
    // A page with none of the install calls.
    std::string bare = "<!doctype html><html><body><script>start()</script></body></html>";
    f = check_playable(artifact_for("applovin", bare), network_record("applovin"));
    CHECK(mentions(f, "install call of the network (mraid.open) is not in the page"));
    // No store URL on an mraid network is a warning.
    PlayableArtifact a = artifact_for("applovin", page());
    a.hasStoreUrl = false;
    f = check_playable(a, network_record("applovin"));
    CHECK(count(f, "missing_cta", "warning") == 1);
}

TEST_CASE("playable check: orientation must be declared where the network asks for it") {
    // google: the meta tag; tiktok: config.json in the zip.
    Json f = check_playable(artifact_for("google", page()), network_record("google"));
    CHECK(count(f, "orientation", "error") == 1);
    PlayableArtifact t = artifact_for("tiktok", with_tags("tiktok"));
    f = check_playable(t, network_record("tiktok"));
    CHECK(count(f, "orientation", "error") == 1);  // no zip, no config.json
    t.hasZip = true;
    t.zipEntries = {"index.html", "config.json"};
    f = check_playable(t, network_record("tiktok"));
    CHECK(count(f, "orientation") == 0);
    t.orientation = "auto";  // the project declares none
    f = check_playable(t, network_record("tiktok"));
    CHECK(count(f, "orientation", "warning") == 1);
    // A network that does not ask for one has no orientation finding.
    t = artifact_for("applovin", page());
    t.orientation = "auto";
    CHECK(count(check_playable(t, network_record("applovin")), "orientation") == 0);
}

TEST_CASE("playable check: with no network every network is checked, in the table's order") {
    PlayableArtifact a = artifact_for("", page());
    const Json r = check_playable_networks(a);
    REQUIRE(r["table"].size() == ad_networks()["networks"].size());
    CHECK(r["table"][0]["network"] == "google");
    // The generic page has no exitapi.js tag and no config.json: google and tiktok have issues, applovin fits.
    for (const Json& row : r["table"]) {
        if (row["network"] == "google" || row["network"] == "tiktok") CHECK(row["verdict"] == "issues");
        if (row["network"] == "applovin") CHECK(row["verdict"] == "fits");
        CHECK(row["limit"].get<std::uint64_t>() > 0);
    }
    const std::vector<std::string> lines = playable_table_lines(r);
    REQUIRE(lines.size() == 1);
    CHECK(lines[0].find("google") != std::string::npos);
    CHECK(lines[0].find("moloco") != std::string::npos);
    CHECK(lines[0].find("[limits unverified]") != std::string::npos);
    // The same input gives the same output.
    CHECK(r.dump() == check_playable_networks(a).dump());
    // Named: one row.
    a.network = "unity_ads";
    CHECK(check_playable_networks(a)["table"].size() == 1);
    // An unknown network name gives an empty table, not a crash.
    a.network = "nope";
    CHECK(check_playable_networks(a)["table"].empty());
    CHECK(playable_table_lines(check_playable_networks(a)).empty());
}

TEST_CASE("playable check: hostile input never reads out of bounds") {
    const Json applovin = network_record("applovin");
    // No </script> after a data block: the block is the rest of the file.
    std::string open = "<script type=\"application/octet-stream\" id=\"fa-wasm\">" + std::string(1000, 'A');
    Json f = check_playable(artifact_for("applovin", open), applovin);
    CHECK(count(f, "size") == 0);
    CHECK(count(f, "external_url") == 0);
    // Empty page, only a tag start, a quote that never closes, url( at the very end, a host with no end.
    for (const char* text : {"", "<script", "<script src=\"abc", "<link href=", "url(", "url('", "http://", "https://a",
                             "<script src=", "<link href='x", "fetch("}) {
        INFO(text);
        const Json r = check_playable(artifact_for("applovin", text), applovin);
        CHECK(r.is_array());
    }
    // Binary junk and an enormous number of addresses: findings stay capped.
    std::string junk;
    for (int i = 0; i < 5000; ++i) junk += "http://h" + std::to_string(i) + ".example.com/ ";
    f = check_playable(artifact_for("applovin", "<html>" + junk + "</html>"), applovin);
    CHECK(count(f, "external_url") <= 20);
    std::string bin(10000, '\0');
    for (std::size_t i = 0; i < bin.size(); ++i) bin[i] = static_cast<char>(i * 31);
    CHECK(check_playable(artifact_for("google", bin), network_record("google")).is_array());
    // Not an object as the network: nothing.
    CHECK(check_playable(artifact_for("x", page()), Json()).empty());
    CHECK(check_playable(artifact_for("x", page()), Json::object()).is_array());
    // A script of a huge size is cut at the cap, not read out of bounds.
    PlayableArtifact a = artifact_for("applovin", page());
    a.scripts = {{"big.js", std::string(40u * 1024 * 1024, 'x') + "http://late.example.com"}};
    CHECK(count(check_playable(a, applovin), "external_url") == 0);
}

TEST_CASE("playable check: many tags with no end are read in one pass, and a long tag only up to its cap") {
    const Json applovin = network_record("applovin");
    // Each of these cost a read of the rest of the page per tag (quadratic: minutes on a few MB).
    std::string manyScripts, manyLinks, manyStyles, manySheets;
    for (int i = 0; i < 100000; ++i) {
        manyScripts += "<script src=x ";
        manyLinks += "<link href=y ";
        manyStyles += "<style a ";
        manySheets += "<style></style>";
    }
    for (const std::string* text : {&manyScripts, &manyLinks, &manyStyles, &manySheets}) {
        const Json r = check_playable(artifact_for("applovin", *text), applovin);
        CHECK(r.is_array());
        CHECK(count(r, "external_url") <= 20);  // the files it names are capped like the addresses
    }
    // An attribute past the cap of a tag is not read; one inside it still is.
    const std::string filler(5000, ' ');
    CHECK(count(check_playable(artifact_for("applovin", "<script" + filler + "src=\"far.js\"></script>"), applovin),
                "external_url") == 0);
    CHECK(count(check_playable(artifact_for("applovin", "<script src=\"near.js\"></script>"), applovin),
                "external_url") == 1);
}
