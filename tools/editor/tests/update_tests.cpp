// Engine updates (fa/editor/update.h): release parsing, and the file swap with a real package and a fake download.
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <map>
#include <utility>

#include "doctest.h"
#include "fa/ai/process.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/editor/update.h"
#include "fa/tooling/crypto_sign.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::string slurp(const stdfs::path& p) {
    std::ifstream f(p, std::ios::binary);
    return {std::istreambuf_iterator<char>(f), {}};
}

void put(const stdfs::path& p, const std::string& text) {
    stdfs::create_directories(p.parent_path());
    std::ofstream(p, std::ios::binary) << text;
}

const std::string kBase = "https://github.com/OxtailGames/FactorIA/releases/download/v0.2.0/";

Json release(const std::string& tag, const std::string& body, bool prerelease = false, bool signedList = true) {
    Json assets = Json::array({Json::object(
        {{"name", update_package_name()}, {"browser_download_url", "https://example.test/" + tag}, {"size", 1234}})});
    if (signedList) {
        assets.push_back(Json::object(
            {{"name", "SHA256SUMS"}, {"browser_download_url", "https://example.test/sums/" + tag}, {"size", 300}}));
        assets.push_back(Json::object(
            {{"name", "SHA256SUMS.sig"}, {"browser_download_url", "https://example.test/sig/" + tag}, {"size", 78}}));
        assets.push_back(Json::object({{"name", "RELEASE_VERSION"},
                                       {"browser_download_url", "https://example.test/version/" + tag},
                                       {"size", 8}}));
    }
    return Json::object({{"tag_name", tag},
                         {"name", "FactorIA " + tag},
                         {"body", body},
                         {"draft", false},
                         {"prerelease", prerelease},
                         {"assets", assets}});
}

Ed25519KeyPair test_pair(std::uint8_t fill) {
    crypto::Ed25519Seed seed{};
    seed.fill(fill);
    return ed25519_keypair_from_seed(seed);
}

std::string sig_of(const Ed25519KeyPair& pair, const std::string& sums) {
    const crypto::Ed25519Signature sig = ed25519_sign(pair, crypto::as_bytes(sums));
    const crypto::Bytes file = crypto::encode_signature_file(crypto::key_id_of(pair.publicKey), sig);
    return std::string(file.begin(), file.end());
}

// Every file under `dir`, relative path -> contents, plus the folders: what "nothing was changed" compares.
std::map<std::string, std::string> snapshot(const stdfs::path& dir) {
    std::map<std::string, std::string> out;
    for (const auto& e : stdfs::recursive_directory_iterator(dir)) {
        const std::string rel = stdfs::relative(e.path(), dir).generic_string();
        out[rel] = e.is_regular_file() ? slurp(e.path()) : std::string("<dir>");
    }
    return out;
}

// A package and the signed list that goes with it.
struct Release {
    std::string bytes;                          // the archive
    std::string sums, sig, version;             // SHA256SUMS, its signature and RELEASE_VERSION
    std::map<std::string, std::string> served;  // url -> body
    UpdateInfo info;
    UpdateTrust trust;
    stdfs::path install;
};

#ifdef _WIN32
const std::string kExe = "factoria.exe";
#else
const std::string kExe = "factoria";
#endif

// Builds FactorIA/<files> into an archive with the tools install_update uses.
std::string make_archive(const stdfs::path& root, const std::map<std::string, std::string>& files) {
    stdfs::path pkg = root / "pkg";
    for (const auto& [name, text] : files) put(pkg / "FactorIA" / name, text);
    stdfs::path archive = root / update_package_name();
    ai::ProcessOptions po;
#ifdef _WIN32
    po.argv = {std::string(std::getenv("SystemRoot")) + "\\System32\\tar.exe",
               "-a",
               "-cf",
               fa::fs::path_to_utf8(archive),
               "-C",
               fa::fs::path_to_utf8(pkg),
               "FactorIA"};
#else
    po.argv = {"tar", "-czf", fa::fs::path_to_utf8(archive), "-C", fa::fs::path_to_utf8(pkg), "FactorIA"};
#endif
    auto made = ai::run_process(po);
    REQUIRE(made);
    REQUIRE(made->exitCode == 0);
    return slurp(archive);
}

// Signs a new list for `rel` after the test changed `rel.version` or the package, and serves it.
void resign(Release& rel) {
    rel.sums = fa::sha256_hex(rel.bytes) + "  " + update_package_name() + "\n" + fa::sha256_hex(rel.version) +
               "  RELEASE_VERSION\n";
    rel.sig = sig_of(test_pair(7), rel.sums);
    rel.served[rel.info.manifestUrl] = rel.sums;
    rel.served[rel.info.signatureUrl] = rel.sig;
    rel.served[rel.info.releaseVersionUrl] = rel.version;
}

// A release signed by test key 7 whose package holds `files`, and an install folder with an old factoria and README.
Release make_release(const stdfs::path& root, const std::map<std::string, std::string>& files) {
    Release r;
    r.install = root / "install";
    put(r.install / kExe, "old factoria");
    put(r.install / "README.md", "old readme");
    r.bytes = make_archive(root, files);
    const Ed25519KeyPair pair = test_pair(7);
    r.version = "v0.2.0\n";
    r.sums = fa::sha256_hex(r.bytes) + "  " + update_package_name() + "\n" + fa::sha256_hex(r.version) +
             "  RELEASE_VERSION\n";
    r.sig = sig_of(pair, r.sums);
    r.info.current = "0.1.0";
    r.info.latest = "0.2.0";
    r.info.tag = "v0.2.0";
    r.info.packageUrl = kBase + update_package_name();
    r.info.manifestUrl = kBase + "SHA256SUMS";
    r.info.signatureUrl = kBase + "SHA256SUMS.sig";
    r.info.releaseVersionUrl = kBase + "RELEASE_VERSION";
    r.info.packageSize = r.bytes.size();
    r.info.manifestSize = r.sums.size();
    r.info.signatureSize = r.sig.size();
    r.info.releaseVersionSize = r.version.size();
    r.trust.releaseKeys = {pair.publicKey};
    r.served[r.info.packageUrl] = r.bytes;
    r.served[r.info.manifestUrl] = r.sums;
    r.served[r.info.signatureUrl] = r.sig;
    r.served[r.info.releaseVersionUrl] = r.version;
    return r;
}

// A transport that serves `served` (404 for anything else); `finalUrls` overrides the address a response says it came from.
// `served` must outlive the transport; `finalUrls` is copied (a stored transport would otherwise point at a dead temporary).
ai::HttpTransport serve(const std::map<std::string, std::string>& served, std::vector<std::string>* asked = nullptr,
                        std::map<std::string, std::string> finalUrls = {}) {
    return [&served, asked, finalUrls = std::move(finalUrls)](const ai::HttpRequest& rq) {
        if (asked) asked->push_back(rq.url);
        ai::HttpResponse resp;
        auto it = served.find(rq.url);
        if (it == served.end()) {
            resp.status = 404;
            return resp;
        }
        resp.status = 200;
        if (auto f = finalUrls.find(rq.url); f != finalUrls.end()) resp.finalUrl = f->second;
        if (rq.onData) {
            for (std::size_t i = 0; i < it->second.size(); i += 1000)
                if (!rq.onData(std::string_view(it->second).substr(i, 1000))) break;
        } else {
            resp.body = it->second;
        }
        return resp;
    };
}

// The refusal tests' check: an error naming `what`, the Releases link, and an installation that is exactly as it was.
void check_refused(const Result<void>& r, const Release& rel, const std::map<std::string, std::string>& before,
                   const std::string& what) {
    REQUIRE_FALSE(r);
    CHECK_MESSAGE(r.error().message.find(what) != std::string::npos, r.error().to_string());
    CHECK_MESSAGE(r.error().to_string().find("https://github.com/") != std::string::npos, r.error().to_string());
    CHECK(snapshot(rel.install) == before);  // no file changed, no .old, no .update
    CHECK_FALSE(stdfs::exists(rel.install / ".update"));
}

}  // namespace

TEST_CASE("version_newer compares version numbers") {
    CHECK(version_newer("0.2.0", "0.1.9"));
    CHECK(version_newer("v1.10.0", "1.9.2"));
    CHECK(version_newer("1.0.1", "1.0"));
    CHECK_FALSE(version_newer("1.0.0", "1.0"));
    CHECK_FALSE(version_newer("v0.1.0", "0.1.0"));
    CHECK_FALSE(version_newer("0.9.0", "1.0.0"));
}

TEST_CASE("parse_releases offers the newest release with the notes of every newer one") {
    Json list = Json::array({release("v0.1.0", "old"), release("v0.3.0", "three"), release("v0.4.0", "beta", true),
                             release("v0.2.0", "two")});
    list.push_back(Json::object({{"tag_name", "v0.9.0"}, {"draft", true}}));
    auto r = parse_releases(list, "0.1.0");
    REQUIRE(r);
    CHECK(r->available());
    CHECK(r->latest == "0.3.0");
    CHECK(r->packageUrl == "https://example.test/v0.3.0");
    CHECK(r->packageSize == 1234);
    CHECK(r->manifestUrl == "https://example.test/sums/v0.3.0");
    CHECK(r->signatureUrl == "https://example.test/sig/v0.3.0");
    CHECK(r->releaseVersionUrl == "https://example.test/version/v0.3.0");
    CHECK(r->manifestSize == 300);
    CHECK(r->signatureSize == 78);
    CHECK(r->releaseVersionSize == 8);
    CHECK(r->tag == "v0.3.0");
    CHECK(r->verifiable());
    CHECK(r->releasesUrl.find("/releases") != std::string::npos);
    CHECK(r->notes.find("three") < r->notes.find("two"));  // newest first
    CHECK(r->notes.find("old") == std::string::npos);
    CHECK(r->notes.find("beta") == std::string::npos);  // pre-releases and drafts are not offered

    auto upToDate = parse_releases(list, "0.3.0");
    REQUIRE(upToDate);
    CHECK_FALSE(upToDate->available());

    // A release without its signed list (older than 0.40.0) is offered but cannot be verified: install_update refuses it.
    auto old = parse_releases(Json::array({release("v0.3.0", "old", false, false)}), "0.1.0");
    REQUIRE(old);
    CHECK(old->available());
    CHECK_FALSE(old->verifiable());
    // Neither can one that has the list and its signature but no RELEASE_VERSION.
    Json half = release("v0.3.0", "half");
    Json kept = Json::array();
    for (const Json& a : half["assets"])
        if (a["name"] != "RELEASE_VERSION") kept.push_back(a);
    half["assets"] = kept;
    auto noVersion = parse_releases(Json::array({half}), "0.1.0");
    REQUIRE(noVersion);
    CHECK_FALSE(noVersion->verifiable());

    Json noPackage = Json::array({Json::object({{"tag_name", "v2.0.0"},
                                                {"name", nullptr},
                                                {"body", nullptr},
                                                {"draft", false},
                                                {"prerelease", false},
                                                {"assets", Json::array()}})});
    auto missing = parse_releases(noPackage, "0.1.0");
    REQUIRE_FALSE(missing);
    CHECK(missing.error().message.find(update_package_name()) != std::string::npos);
}

TEST_CASE("install_update replaces the files and keeps the old ones until the next start") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_test").value();
    const std::string exe = kExe;
    // mobile/ (the prebuilt Android and iOS players) is swapped whole: the old x86_64 library must not survive next to
    // the new arm64 one, since players of two versions must never mix.
    Release rel = make_release(root, {{exe, "new factoria"},
                                      {"README.md", "new readme"},
                                      {"factoria_player", "new player"},
                                      {"mobile/android/jniLibs/arm64-v8a/libfactoria_player.so", "new arm64"}});
    stdfs::path install = rel.install;
    put(install / "notes.txt", "mine");            // not in the package: left alone
    put(install / "unins000.exe", "uninstaller");  // the Windows installer's uninstaller and its log (FactorIA.iss)
    put(install / "unins000.dat", "log");
    put(install / "mobile" / "android" / "jniLibs" / "arm64-v8a" / "libfactoria_player.so", "old arm64");
    put(install / "mobile" / "android" / "jniLibs" / "x86_64" / "libfactoria_player.so", "old x86_64");

    std::vector<std::string> asked;
    double progress = 0;
    auto r = install_update(rel.info, install, [&](double p) { progress = p; }, serve(rel.served, &asked), rel.trust);
    REQUIRE_MESSAGE(bool(r), (r ? std::string() : r.error().to_string()));
    // The signed list first, then the package.
    REQUIRE(asked.size() == 4);
    CHECK(asked[0] == rel.info.manifestUrl);
    CHECK(asked[1] == rel.info.signatureUrl);
    CHECK(asked[2] == rel.info.releaseVersionUrl);
    CHECK(asked[3] == rel.info.packageUrl);
    CHECK(progress == doctest::Approx(1.0));
    CHECK(slurp(install / exe) == "new factoria");
    CHECK(slurp(install / "README.md") == "new readme");
    CHECK(slurp(install / "factoria_player") == "new player");
    CHECK(slurp(install / "notes.txt") == "mine");
    CHECK(slurp(install / "unins000.exe") == "uninstaller");  // an update keeps the uninstaller working...
    CHECK(slurp(install / "unins000.dat") == "log");
    CHECK_FALSE(stdfs::exists(install / "unins000.exe.old"));
    CHECK(slurp(install / (exe + ".old")) == "old factoria");
    CHECK(slurp(install / "mobile" / "android" / "jniLibs" / "arm64-v8a" / "libfactoria_player.so") == "new arm64");
    CHECK_FALSE(stdfs::exists(install / "mobile" / "android" / "jniLibs" / "x86_64"));
    CHECK(slurp(install / "mobile.old" / "android" / "jniLibs" / "x86_64" / "libfactoria_player.so") == "old x86_64");
    CHECK_FALSE(stdfs::exists(install / ".update"));

    remove_update_leftovers(install);
    CHECK_FALSE(stdfs::exists(install / (exe + ".old")));
    CHECK_FALSE(stdfs::exists(install / "mobile.old"));
    CHECK(stdfs::exists(install / "mobile"));
    CHECK_FALSE(stdfs::exists(install / "README.md.old"));
    CHECK(stdfs::exists(install / "notes.txt"));

    // A failed download changes nothing.
    const auto before = snapshot(install);
    std::map<std::string, std::string> none;
    auto failed = install_update(rel.info, install, {}, serve(none), rel.trust);
    CHECK_FALSE(failed);
    CHECK(snapshot(install) == before);
    stdfs::remove_all(root);
}

TEST_CASE("install_update refuses what it cannot verify and changes nothing") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_refuse").value();
    Release rel = make_release(root, {{kExe, "new factoria"}, {"README.md", "new readme"}});
    const auto before = snapshot(rel.install);
    const std::string pkg = update_package_name();

    SUBCASE("a release without its signed list (older than 0.40.0)") {
        rel.info.manifestUrl.clear();
        rel.info.signatureUrl.clear();
        std::vector<std::string> asked;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, &asked), rel.trust);
        check_refused(r, rel, before, "has no signed SHA256SUMS");
        CHECK(r.error().message.find("Releases before 0.40.0 do not have one") != std::string::npos);
        CHECK(r.error().message.find("incomplete or was altered") != std::string::npos);
        CHECK(asked.empty());  // not even the package is downloaded
    }
    SUBCASE("a release with a signed list but no RELEASE_VERSION") {
        rel.info.releaseVersionUrl.clear();
        std::vector<std::string> asked;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, &asked), rel.trust);
        check_refused(r, rel, before, "RELEASE_VERSION");
        CHECK(asked.empty());
    }
    SUBCASE("a RELEASE_VERSION that names another release (its signed files served under a newer tag)") {
        rel.version = "v0.1.5\n";
        resign(rel);
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "v0.1.5");
        CHECK(r.error().message.find("v0.2.0") != std::string::npos);
    }
    SUBCASE("a RELEASE_VERSION that was changed after the list was signed") {
        rel.served[rel.info.releaseVersionUrl] = "v0.9.0\n";
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "does not match the signed list");
    }
    SUBCASE("a release that is not newer than the running version") {
        rel.info.current = "0.2.0";
        std::vector<std::string> asked;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, &asked), rel.trust);
        check_refused(r, rel, before, "not newer");
        CHECK(asked.empty());
        rel.info.current = "0.3.0";  // a rollback
        auto back = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(back, rel, before, "not newer");
    }
    SUBCASE("a network error is not reported as a refusal") {
        const ai::HttpTransport down = [](const ai::HttpRequest&) {
            ai::HttpResponse resp;
            resp.error = "Could not resolve host: github.com";
            return resp;
        };
        auto r = install_update(rel.info, rel.install, {}, down, rel.trust);
        REQUIRE_FALSE(r);
        CHECK(r.error().message.find("Could not resolve host") != std::string::npos);
        CHECK(r.error().message.find("SHA256SUMS") != std::string::npos);
        CHECK(r.error().message.find("was refused") == std::string::npos);
        CHECK(r.error().to_string().find("To install this version anyway") == std::string::npos);
        CHECK(r.error().hint.find("try again") != std::string::npos);
        CHECK(snapshot(rel.install) == before);
        CHECK_FALSE(stdfs::exists(rel.install / ".update"));
    }
    SUBCASE("a small file that GitHub lists as huge is not downloaded") {
        rel.info.manifestSize = 5u << 20;
        std::vector<std::string> asked;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, &asked), rel.trust);
        check_refused(r, rel, before, "SHA256SUMS");
        CHECK(asked.empty());
    }
    SUBCASE("a small file that arrives bigger than its limit is cut off, not buffered") {
        rel.served[rel.info.manifestUrl] = std::string(3u << 20, 'a');  // GitHub's listing said nothing
        rel.info.manifestSize = 0;
        std::uint64_t delivered = 0;
        const ai::HttpTransport inner = serve(rel.served);
        const ai::HttpTransport counting = [&](const ai::HttpRequest& rq) {
            ai::HttpRequest c = rq;
            if (rq.onData)
                c.onData = [&](std::string_view chunk) {
                    delivered += chunk.size();
                    return rq.onData(chunk);
                };
            return inner(c);
        };
        auto r = install_update(rel.info, rel.install, {}, counting, rel.trust);
        check_refused(r, rel, before, "bigger than");
        CHECK(delivered <= (1u << 20) + 2000);  // it stopped at the limit (plus the chunk that crossed it)
    }
    SUBCASE("a package address on another host") {
        rel.info.packageUrl = "https://evil.test/" + pkg;
        rel.served[rel.info.packageUrl] = rel.bytes;
        std::vector<std::string> asked;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, &asked), rel.trust);
        check_refused(r, rel, before, "evil.test");
        CHECK(asked.empty());
    }
    SUBCASE("addresses that are not a release file of this repository") {
        const std::string repo = "https://github.com/OxtailGames/FactorIA/releases/download/v0.2.0/";
        for (const std::string& url : std::vector<std::string>{
                 "http://github.com/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg,
                 "https://github.com@evil.test/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg,
                 "https://github.com:8443/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg,
                 "https://notgithub.com/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg,
                 "https://githubusercontent.com/x/" + pkg, "https://objects.githubusercontent.com/x?y=1",
                 "https://release-assets.githubusercontent.com/x", "https://evil.githubusercontent.com/x",
                 "https://github.com/evil/FactorIA/releases/download/v0.2.0/" + pkg,  // another repository
                 "https://github.com/OxtailGames/FactorIA/raw/main/" + pkg,           // not a release asset
                 "https://github.com/OxtailGames/FactorIA/releases/download/",        // nothing after it
                 repo + "../../../../evil/x/releases/download/v1/" + pkg,             // walks out of the folder
                 repo + "%2e%2e/%2e%2e/x", repo + "a%2Fb", repo + "a\\b",
                 // A "?" or "#" ends the authority: there is no path, whatever follows it looks like.
                 "https://github.com?x=1/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg,
                 "https://github.com#/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg,
                 "https://github.com?/OxtailGames/FactorIA/releases/download/v0.2.0/" + pkg, "https://github.com"}) {
            CAPTURE(url);
            CHECK_FALSE(update_url_allowed(url));
        }
        for (const std::string& url : std::vector<std::string>{
                 repo + pkg, "https://GitHub.com:443/oxtailgames/factoria/releases/download/v1/x"}) {
            CAPTURE(url);
            CHECK(update_url_allowed(url));
        }
        // Where a download may end after GitHub's redirects.
        for (const std::string& url : std::vector<std::string>{
                 "https://github.com/x", "https://objects.githubusercontent.com/x?y=1",
                 "https://release-assets.githubusercontent.com/github-production-release-asset/1?sig=2"}) {
            CAPTURE(url);
            CHECK(update_download_host_allowed(url));
        }
        for (const std::string& url :
             std::vector<std::string>{"https://evil.githubusercontent.com/x", "https://githubusercontent.com/x",
                                      "https://raw.githubusercontent.com/x", "http://objects.githubusercontent.com/x",
                                      "https://objects.githubusercontent.com.evil.test/x",
                                      "https://github.com@evil.test/x", "https://api.github.com/x"}) {
            CAPTURE(url);
            CHECK_FALSE(update_download_host_allowed(url));
        }
        rel.info.manifestUrl = "http://github.com/OxtailGames/FactorIA/releases/download/v0.2.0/SHA256SUMS";
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "SHA256SUMS");
    }
    SUBCASE("a download that was redirected to another host") {
        const std::map<std::string, std::string> redirected = {{rel.info.packageUrl, "https://evil.test/file"}};
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, nullptr, redirected), rel.trust);
        check_refused(r, rel, before, "evil.test");
        const std::map<std::string, std::string> sibling = {
            {rel.info.packageUrl, "https://evil.githubusercontent.com/f"}};
        auto other = install_update(rel.info, rel.install, {}, serve(rel.served, nullptr, sibling), rel.trust);
        check_refused(other, rel, before, "evil.githubusercontent.com");
        // GitHub's own redirect target is fine.
        const std::map<std::string, std::string> fine = {
            {rel.info.packageUrl, "https://release-assets.githubusercontent.com/github-production-release-asset/1"}};
        auto ok = install_update(rel.info, rel.install, {}, serve(rel.served, nullptr, fine), rel.trust);
        CHECK_MESSAGE(bool(ok), (ok ? std::string() : ok.error().to_string()));
    }
    SUBCASE("a size that is not the one GitHub lists") {
        rel.info.packageSize = rel.bytes.size() + 7;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before,
                      std::to_string(rel.bytes.size()) + " bytes but GitHub lists " +
                          std::to_string(rel.bytes.size() + 7));
        rel.info.packageSize = rel.bytes.size() - 1;  // a download bigger than listed stops early
        auto big = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(big, rel, before, "bigger than");
    }
    SUBCASE("a hash that is not the one of the signed list") {
        std::string tampered = rel.bytes;
        tampered[tampered.size() / 2] ^= 1;  // the same size, one bit changed
        rel.served[rel.info.packageUrl] = tampered;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "does not match the signed list");
        CHECK(r.error().message.find(fa::sha256_hex(rel.bytes)) != std::string::npos);  // the expected hash
        CHECK(r.error().message.find(fa::sha256_hex(tampered)) != std::string::npos);   // the one found
    }
    SUBCASE("a signed list without an entry for the package") {
        rel.sums = std::string(64, 'a') + "  other.zip\n" + fa::sha256_hex(rel.version) + "  RELEASE_VERSION\n";
        rel.sig = sig_of(test_pair(7), rel.sums);
        rel.served[rel.info.manifestUrl] = rel.sums;
        rel.served[rel.info.signatureUrl] = rel.sig;
        std::vector<std::string> asked;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served, &asked), rel.trust);
        check_refused(r, rel, before, "no entry for " + pkg);
        CHECK(asked.size() == 3);  // the list, its signature and RELEASE_VERSION; the package itself was not downloaded
    }
    SUBCASE("a signature that does not match the list") {
        rel.served[rel.info.manifestUrl] =
            std::string(64, 'b') + "  " + pkg + "\n";  // the list was changed after signing
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "failed its check");
    }
    SUBCASE("a list signed by a key this build does not know") {
        rel.sig = sig_of(test_pair(9), rel.sums);
        rel.served[rel.info.signatureUrl] = rel.sig;
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "failed its check");
        CHECK(r.error().message.find("key") != std::string::npos);
    }
    SUBCASE("the compiled-in keys do not accept a test key") {
        UpdateTrust real;  // no keys: the release keys
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), real);
        check_refused(r, rel, before, "failed its check");
    }
    SUBCASE("the signed list or its signature is missing") {
        rel.served.erase(rel.info.manifestUrl);
        auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r, rel, before, "SHA256SUMS");
        rel.served[rel.info.manifestUrl] = rel.sums;
        rel.served.erase(rel.info.signatureUrl);
        auto r2 = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
        check_refused(r2, rel, before, "SHA256SUMS.sig");
    }
    stdfs::remove_all(root);
}

namespace {

std::string be32s(std::uint32_t v) { return std::string{char(v >> 24), char(v >> 16), char(v >> 8), char(v)}; }
std::string le32s(std::uint32_t v) { return std::string{char(v), char(v >> 8), char(v >> 16), char(v >> 24)}; }

// A thin 64-bit little-endian Mach-O header (arm64) of the given file type, then padding: 2 = executable, 6 = dynamic
// library, 8 = bundle, 1 = object file, 10 = debug symbols.
std::string thin_macho(std::uint32_t fileType) {
    return le32s(0xFEEDFACFu) + le32s(0x0100000Cu) + le32s(0) + le32s(fileType) + std::string(48, '\0');
}

// A static library, the way `ar` writes it (the first bytes of a `.a`).
std::string archive_file() { return "!<arch>\n" + std::string(40, '#') + std::string(60, ' '); }

// A universal file (0xCAFEBABE, big endian) made of `slices`, each the content of one architecture.
std::string fat_file(const std::vector<std::string>& slices) {
    std::string head = be32s(0xCAFEBABEu) + be32s(std::uint32_t(slices.size()));
    std::uint32_t offset = 8 + 20 * std::uint32_t(slices.size());
    std::string body;
    for (std::size_t i = 0; i < slices.size(); ++i) {
        head += be32s(i == 0 ? 0x0100000Cu : 0x01000007u) + be32s(0) + be32s(offset) +
                be32s(std::uint32_t(slices[i].size())) + be32s(0);
        body += slices[i];
        offset += std::uint32_t(slices[i].size());
    }
    return head + body;
}

std::vector<std::string> names_of(const std::vector<stdfs::path>& found) {
    std::vector<std::string> names;
    for (const auto& f : found) names.push_back(f.generic_string());
    return names;
}

}  // namespace

TEST_CASE("find_macho_files finds the Mach-O programs, libraries and bundles that carry a signature") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_macho").value();
    put(root / "arm64", thin_macho(2));               // MH_EXECUTE, little endian
    put(root / "sub" / "libx.dylib", thin_macho(6));  // MH_DYLIB
    put(root / "plugin.bundle", thin_macho(8));       // MH_BUNDLE
    put(root / "big-endian", be32s(0xFEEDFACEu) + be32s(7) + be32s(3) + be32s(2) + std::string(40, '\0'));  // MH_MAGIC
    put(root / "universal", fat_file({thin_macho(2), thin_macho(2)}));
    // Not code that runs: object files, debug symbols, static libraries (also the universal ones of mobile/ios),
    // scripts.
    put(root / "thing.o", thin_macho(1));
    put(root / "thing.dSYM", thin_macho(10));
    put(root / "libplayer.a", archive_file());
    put(root / "mobile" / "ios" / "iphonesimulator" / "libfactoria_player_main.a",
        fat_file({archive_file(), archive_file()}));
    put(root / "Thing.class",
        std::string("\xca\xfe\xba\xbe\0\0\0\x3d", 8));  // a Java class: same magic, not a slice count
    put(root / "script.sh", "#!/bin/sh\necho hi\n");
    put(root / "libx.so", std::string("\x7f"
                                      "ELF",
                                      4) +
                              std::string(60, 'x'));
    put(root / "tiny", "ab");
    CHECK(names_of(find_macho_files(root)) ==
          std::vector<std::string>{"arm64", "big-endian", "plugin.bundle", "sub/libx.dylib", "universal"});
    stdfs::remove_all(root);
}

TEST_CASE("find_macho_files: a universal file is checked when any slice runs, and when a slice cannot be read") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_fat").value();
    put(root / "mixed", fat_file({archive_file(), thin_macho(2)}));   // one slice is a program
    put(root / "objects", fat_file({thin_macho(1), thin_macho(1)}));  // only object files
    put(root / "unknown-slice",
        fat_file({archive_file(), std::string(64, 'x')}));  // not an archive, not a Mach-O: not trusted
    // A slice table that points past the end of the file: codesign decides, so the file is listed.
    std::string broken = fat_file({archive_file()});
    broken.replace(16, 4, be32s(0x7fffffffu));
    put(root / "broken", broken);
    put(root / "fat-archives", fat_file({archive_file(), archive_file()}));
    CHECK(names_of(find_macho_files(root)) == std::vector<std::string>{"broken", "mixed", "unknown-slice"});
    stdfs::remove_all(root);
}

#ifdef __APPLE__
TEST_CASE("check_code_signatures refuses an unsigned Mach-O before any file is swapped (macOS)") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_codesign").value();
    const std::string macho = thin_macho(2);
    put(root / "unpacked" / "factoria", macho);
    // The unsigned static libraries of mobile/ios are not code that runs: they are not what codesign is asked about.
    put(root / "unpacked" / "mobile" / "ios" / "libfactoria_player_main.a", fat_file({archive_file(), archive_file()}));
    auto direct = check_code_signatures(root / "unpacked", "ABCDE12345");
    REQUIRE_FALSE(direct);
    CHECK(direct.error().message.find("factoria") != std::string::npos);
    CHECK(direct.error().message.find("codesign --verify --strict") != std::string::npos);

    // Through install_update: the package is genuine (signed list and hash fine) but its program is not signed.
    Release rel = make_release(root, {{kExe, macho}, {"README.md", "new readme"}});
    const auto before = snapshot(rel.install);
    rel.trust.teamId = "ABCDE12345";
    auto r = install_update(rel.info, rel.install, {}, serve(rel.served), rel.trust);
    check_refused(r, rel, before, "codesign --verify --strict");
    stdfs::remove_all(root);
}
#else
TEST_CASE("check_code_signatures has nothing to check off macOS") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_codesign").value();
    put(root / "factoria", thin_macho(2));
    CHECK(bool(check_code_signatures(root, "ABCDE12345")));  // Authenticode is future work (M8's certificate)
    stdfs::remove_all(root);
}
#endif

TEST_CASE("the update check can be turned off, and a broken settings file leaves it on") {
    stdfs::path root = fa::fs::make_temp_dir_until_exit("fa_update_settings").value();
    const std::string file = fa::fs::path_to_utf8(root / "cfg" / "update.json");
    CHECK(update_check_enabled(file));  // no file: on
    REQUIRE(bool(set_update_check_enabled(file, false)));
    CHECK_FALSE(update_check_enabled(file));
    REQUIRE(bool(set_update_check_enabled(file, true)));
    CHECK(update_check_enabled(file));
    put(file, "{ not json");
    CHECK(update_check_enabled(file));
    put(file, "{\"checkAtStart\": \"no\"}");
    CHECK(update_check_enabled(file));  // only a JSON false turns it off
    put(file, "{\"checkAtStart\": false}");
    CHECK_FALSE(update_check_enabled(file));
    stdfs::remove_all(root);
}

// Opt-in, needs the network: FA_UPDATE_LIVE=1 (or =<owner/repo>, default OxtailGames/FactorIA; macOS also needs FA_UPDATE_LIVE_TEAM_ID=<the Team ID of the release>) installs the newest
// published release over a fake old install, as the editor's Update button does, and runs the new factoria. It checks
// what the unit test above cannot: the real package of this OS, the download from GitHub and the unpacking (executable
// bits, macOS code signatures).
TEST_CASE("install_update installs the newest published release (FA_UPDATE_LIVE=1, network)" *
          doctest::skip(std::getenv("FA_UPDATE_LIVE") == nullptr)) {
    std::string repo = std::getenv("FA_UPDATE_LIVE");
    if (repo.find('/') == std::string::npos) repo = "OxtailGames/FactorIA";
    ai::HttpRequest rq;
    rq.method = "GET";
    rq.url = "https://api.github.com/repos/" + repo + "/releases?per_page=30";
    rq.headers = {{"Accept", "application/vnd.github+json"}};
    ai::HttpResponse resp = ai::http_request(rq);
    REQUIRE_MESSAGE(resp.ok(), (std::to_string(resp.status) + " " + resp.error + " " + resp.body.substr(0, 200)));
    auto list = parse_json(resp.body, rq.url);
    REQUIRE(list);
    auto info = parse_releases(*list, "0.0.1");
    REQUIRE_MESSAGE(bool(info), (info ? std::string() : info.error().to_string()));
    REQUIRE(info->available());

    stdfs::path install = fa::fs::make_temp_dir_until_exit("fa_update_live_test").value();
#ifdef _WIN32
    const std::string exe = "factoria.exe";
#else
    const std::string exe = "factoria";
#endif
    put(install / exe, "old factoria");
    UpdateTrust trust;
    // macOS: the package's programs must carry the Team ID of the running factoria, and this test binary has none.
    if (const char* team = std::getenv("FA_UPDATE_LIVE_TEAM_ID")) trust.teamId = team;
    auto r = install_update(*info, install, {}, ai::http_request, trust);
    REQUIRE_MESSAGE(bool(r), (r ? std::string() : r.error().to_string()));
    CHECK(stdfs::exists(install / (exe + ".old")));
    CHECK(stdfs::is_directory(install / "mobile"));  // every package carries the prebuilt Android player
    ai::ProcessOptions po;
    po.argv = {fa::fs::path_to_utf8(install / exe), "--version"};
    po.captureStdout = true;
    auto ran = ai::run_process(po);
    REQUIRE(ran);
    CHECK(ran->exitCode == 0);
    CHECK_MESSAGE(ran->stdoutText.find(info->latest) != std::string::npos, (ran->stdoutText + ran->stderrText));
    remove_update_leftovers(install);
    CHECK_FALSE(stdfs::exists(install / (exe + ".old")));
    stdfs::remove_all(install);
}
