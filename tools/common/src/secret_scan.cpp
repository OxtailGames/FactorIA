// The scanner behind `project.export` and `project.validate` for what must not ship (fa/tooling/secret_scan.h).
#include "fa/tooling/secret_scan.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <set>
#include <string_view>
#include <tuple>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kHeadBytes = 8192;  // read of every file: enough for magic bytes and the binary-or-text test

// ---- the rule table ---------------------------------------------------------------------------------

std::vector<SecretScanRule> make_rules() {
    const std::string rotate = "Rotate the key at its provider (it is in every copy of the game once shipped), keep it out of "
                               "the project and read it at run time from the player's machine or your server";
    std::vector<SecretScanRule> r;
    auto secret = [&](const char* id, const char* what, const char* why, const std::string& fix) {
        r.push_back({id, "secret", what, why, fix});
    };
    secret("pem-private-key", "a PEM private key block (-----BEGIN [RSA|EC|DSA|ENCRYPTED] PRIVATE KEY-----)",
           "anyone who unpacks the game can read it and sign or decrypt as you", rotate);
    secret("openssh-private-key", "an OpenSSH private key (-----BEGIN OPENSSH PRIVATE KEY-----)",
           "it logs in to your servers for whoever unpacks the game", rotate);
    secret("aws-access-key-id", "an AWS access key id (AKIA..., ASIA... and the other 20-character ids)",
           "with its secret key it controls your AWS account", rotate);
    secret("aws-secret-access-key", "an aws_secret_access_key assignment with a 40-character value",
           "it is the password of an AWS access key", rotate);
    secret("github-token", "a GitHub token (ghp_, gho_, ghu_, ghs_, ghr_, github_pat_)",
           "it gives access to your repositories", rotate);
    secret("gitlab-token", "a GitLab token (glpat-...)", "it gives access to your repositories", rotate);
    secret("slack-token", "a Slack token (xoxb-, xoxp-, ...) or an incoming webhook URL",
           "anyone can post to or read your workspace", rotate);
    secret("stripe-live-key", "a live Stripe key (sk_live_..., rk_live_...)", "it moves real money", rotate);
    secret("google-api-key", "a Google API key (AIza...), except in google-services.json and GoogleService-Info.plist",
           "it bills your Google Cloud project; the Firebase config files are meant to ship and are not checked for it",
           rotate + ", or restrict the key to your app in the Google Cloud console and allow it here");
    secret("ai-api-key", "an AI provider key (sk-..., sk-proj-..., sk-ant-...)",
           "it spends your account's credit for whoever unpacks the game", rotate);
    secret("secret-assignment",
           "api_key / secret / token / password / private_key assigned a long high-entropy string in a text file",
           "a name that says secret holding a value that looks random is almost always a real credential", rotate);
    secret("high-entropy-string", "a long (40-128 characters) random-looking token in a text file",
           "a string of that shape is a key, a token or a hash of a secret", rotate);
    secret("keystore-file", "a keystore (.jks, .keystore, .p12, .pfx, or a Java keystore by its first bytes)",
           "it holds the keys that sign your app: whoever has it can publish apps as you",
           "Keep the keystore outside the project folder and point export.android.signing.keystore at its absolute path");
    secret("private-key-file", "a private key file (.key, .p8, id_rsa, id_ed25519, ...)",
           "it is a private key for a server, a store or a signing service", rotate);
    secret("provisioning-profile", "an Apple provisioning profile (.mobileprovision)",
           "it lists your signing certificate and the devices of your team",
           "Keep it outside the project folder: the iOS export reads it from export.ios.provisioningProfile");
    secret("env-file", "an environment file (.env, name.env)", "it exists to hold the credentials of the machine",
           "Keep it out of the project folder, or out of the export");
    r.push_back({"source-art", "sourceArt",
                 "the source file of an art, 3D or audio tool (.psd, .aseprite, .blend, .kra, .xcf, .flp, .als, .rpp, "
                 ".logicx, .ptx ...)",
                 "no game reads it (the import produced the file the game loads), so it only makes the game bigger and "
                 "gives away how the art or music was made",
                 "Exclude it: the game needs the PNG, glTF or WAV the import produced"});
    return r;
}

const SecretScanRule& rule_of(const std::string& id) {
    static const SecretScanRule unknown{id, "secret", "", "", ""};
    const SecretScanRule* r = find_secret_scan_rule(id);
    return r ? *r : unknown;
}

// ---- characters -------------------------------------------------------------------------------------

bool is_alnum(char c) { return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
bool is_digit(char c) { return c >= '0' && c <= '9'; }
bool is_upper(char c) { return c >= 'A' && c <= 'Z'; }
bool is_lower(char c) { return c >= 'a' && c <= 'z'; }
bool is_ident(char c) { return is_alnum(c) || c == '_' || c == '-'; }
bool is_token(char c) { return is_alnum(c) || c == '_' || c == '+' || c == '/' || c == '-'; }
bool is_value(char c) { return is_alnum(c) || c == '_' || c == '+' || c == '/' || c == '-' || c == '=' || c == '.'; }

std::size_t run_length(std::string_view s, std::size_t from, bool (*pred)(char)) {
    std::size_t k = from;
    while (k < s.size() && pred(s[k])) ++k;
    return k - from;
}

bool all_hex(std::string_view s) {
    for (char c : s)
        if (!(is_digit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F') || c == '-')) return false;
    return true;
}

bool has_class(std::string_view s, bool (*pred)(char)) { return std::any_of(s.begin(), s.end(), pred); }

bool looks_like_placeholder(std::string_view v) {
    const std::string l = to_lower(std::string(v));
    for (const char* p : {"example", "your", "xxxx", "changeme", "placeholder", "dummy", "sample", "<", ">", "${", "{{",
                          "process.env", "0000000"})
        if (l.find(p) != std::string::npos) return true;
    return false;
}

// "assets/music/theme_01.ogg": a file name is not a credential.
bool looks_like_path(std::string_view v) {
    const std::size_t dot = v.rfind('.');
    if (dot == std::string_view::npos || v.size() - dot > 6 || v.size() - dot < 2) return false;
    return v.find('/') != std::string_view::npos || v.find('_') != std::string_view::npos;
}

bool starts_with_at(std::string_view s, std::size_t i, std::string_view prefix) {
    return s.size() - i >= prefix.size() && s.compare(i, prefix.size(), prefix) == 0;
}

// ---- the scan of one text ---------------------------------------------------------------------------

struct Hit {
    std::string rule;
    int line;
    std::string excerpt;
};

struct TextScan {
    bool firebaseConfig = false;  // google-services.json / GoogleService-Info.plist: meant to ship
    std::vector<Hit> hits;
    std::set<std::pair<int, std::string>> seen;  // one hit per line and rule

    void add(const char* rule, int line, std::string excerpt) {
        if (seen.insert({line, rule}).second) hits.push_back({rule, line, std::move(excerpt)});
    }
};

const std::array<const char*, 12> kSecretSuffixes = {"apikey",   "api_key", "api-key",    "secret",   "secretkey",
                                                     "secret_key", "token",   "accesstoken", "access_token", "authtoken",
                                                     "password",  "passwd"};

bool secret_name(const std::string& lower) {
    for (const char* s : kSecretSuffixes) {
        const std::size_t n = std::strlen(s);
        if (lower.size() >= n && lower.compare(lower.size() - n, n, s) == 0) return true;
    }
    for (const char* s : {"privatekey", "private_key", "private-key", "clientsecret", "client_secret"}) {
        const std::size_t n = std::strlen(s);
        if (lower.size() >= n && lower.compare(lower.size() - n, n, s) == 0) return true;
    }
    return false;
}

// The assignment `<name> [quote] (:|=) [quote] value [quote]` whose name starts at `i` and ends at `end`. Returns true when
// a rule fired.
void check_assignment(TextScan& scan, std::string_view line, int lineNo, std::size_t i, std::size_t end) {
    const std::string name = to_lower(std::string(line.substr(i, end - i)));
    const bool aws = name.find("secret_access_key") != std::string::npos || name.find("secretaccesskey") != std::string::npos;
    if (!aws && !secret_name(name)) return;
    std::size_t k = end;
    if (k < line.size() && (line[k] == '"' || line[k] == '\'')) ++k;
    while (k < line.size() && (line[k] == ' ' || line[k] == '\t')) ++k;
    if (k >= line.size() || (line[k] != ':' && line[k] != '=')) return;
    ++k;
    if (k < line.size() && (line[k] == '=' || line[k] == '>')) ++k;
    while (k < line.size() && (line[k] == ' ' || line[k] == '\t')) ++k;
    char quote = 0;
    if (k < line.size() && (line[k] == '"' || line[k] == '\'' || line[k] == '`')) quote = line[k++];
    const std::size_t n = run_length(line, k, is_value);
    const std::string_view value = line.substr(k, n);
    if (aws) {
        // Unquoted is how ~/.aws/credentials and .env write it.
        if (n >= 40 && (n == 40 || !is_alnum(line[k + 40])) && run_length(line, k, [](char c) {
                return is_alnum(c) || c == '/' || c == '+';
            }) == 40 &&
            !looks_like_placeholder(value.substr(0, 40)))
            scan.add("aws-secret-access-key", lineNo, secret_scan_mask(std::string(value.substr(0, 40))));
        return;
    }
    if (!quote || k + n >= line.size() || line[k + n] != quote) return;
    if (n < 20 || n > 256 || !has_class(value, is_digit) ||
        !(has_class(value, is_lower) || has_class(value, is_upper)) || looks_like_placeholder(value) ||
        looks_like_path(value) || (n == 36 && all_hex(value)))
        return;
    if (secret_scan_entropy(std::string(value)) < 3.5) return;
    scan.add("secret-assignment", lineNo, secret_scan_mask(std::string(value)));
}

// The token-shaped prefixes; `i` is a word start.
void check_prefixes(TextScan& scan, std::string_view line, int lineNo, std::size_t i) {
    const char c = line[i];
    auto fire = [&](const char* rule, std::size_t length) {
        scan.add(rule, lineNo, secret_scan_mask(std::string(line.substr(i, length))));
    };
    if (c == 'A') {
        for (const char* p : {"AKIA", "ASIA", "ABIA", "ACCA", "AGPA", "AIDA", "AIPA", "ANPA", "ANVA", "AROA"})
            if (starts_with_at(line, i, p)) {
                const std::size_t n = run_length(line, i, [](char ch) { return is_upper(ch) || is_digit(ch); });
                if (n == 20 && !looks_like_placeholder(line.substr(i, 20)) && has_class(line.substr(i, 20), is_digit))
                    fire("aws-access-key-id", 20);
                return;
            }
        if (starts_with_at(line, i, "AIza") && !scan.firebaseConfig) {
            const std::size_t n = run_length(line, i, is_ident);
            if (n == 39) fire("google-api-key", 39);
        }
    } else if (c == 'g') {
        for (const char* p : {"ghp_", "gho_", "ghu_", "ghs_", "ghr_"})
            if (starts_with_at(line, i, p)) {
                const std::size_t n = run_length(line, i + 4, is_alnum);
                if (n >= 36) fire("github-token", 4 + n);
                return;
            }
        if (starts_with_at(line, i, "github_pat_")) {
            const std::size_t n = run_length(line, i + 11, is_ident);
            if (n >= 22) fire("github-token", 11 + n);
        } else if (starts_with_at(line, i, "glpat-")) {
            const std::size_t n = run_length(line, i + 6, is_ident);
            if (n >= 20) fire("gitlab-token", 6 + n);
        }
    } else if (c == 'x') {
        if (starts_with_at(line, i, "xox") && i + 5 <= line.size() && std::strchr("bpaors", line[i + 3]) && line[i + 4] == '-') {
            const std::size_t n = run_length(line, i + 5, is_ident);
            if (n >= 10 && has_class(line.substr(i + 5, n), is_digit)) fire("slack-token", 5 + n);
        }
    } else if (c == 's' || c == 'r') {
        if (starts_with_at(line, i, "sk_live_") || starts_with_at(line, i, "rk_live_")) {
            const std::size_t n = run_length(line, i + 8, is_alnum);
            if (n >= 16) fire("stripe-live-key", 8 + n);
        } else if (starts_with_at(line, i, "sk-")) {
            const std::size_t n = run_length(line, i + 3, is_ident);
            const std::string_view rest = line.substr(i + 3, n);
            if (n >= 32 && has_class(rest, is_digit) && secret_scan_entropy(std::string(rest)) >= 3.5)
                fire("ai-api-key", 3 + n);
        }
    }
}

void check_entropy(TextScan& scan, std::string_view line, int lineNo, std::size_t i) {
    const std::size_t n = run_length(line, i, is_token);
    if (n < 40 || n > 128) return;
    const std::string_view t = line.substr(i, n);
    if (all_hex(t)) return;
    if (!has_class(t, is_lower) || !has_class(t, is_upper) || !has_class(t, is_digit)) return;
    if (std::count(t.begin(), t.end(), '/') > 1) return;
    if (secret_scan_entropy(std::string(t)) < 4.5) return;
    scan.add("high-entropy-string", lineNo, secret_scan_mask(std::string(t)));
}

void scan_line(TextScan& scan, std::string_view line, int lineNo) {
    if (line.size() < 8) return;
    // The few rules that are not token-shaped.
    if (const std::size_t d = line.find("-----BEGIN "); d != std::string_view::npos) {
        const std::size_t e = line.find("PRIVATE KEY-----", d);
        if (e != std::string_view::npos) {
            const std::string header(line.substr(d, e + 16 - d));
            scan.add(header.find("OPENSSH") != std::string::npos ? "openssh-private-key" : "pem-private-key", lineNo,
                     header);
        }
    }
    if (const std::size_t h = line.find("hooks.slack.com/services/"); h != std::string_view::npos) {
        const std::size_t k = h + 25;
        if (k < line.size() && line[k] == 'T' && run_length(line, k, [](char c) { return is_alnum(c) || c == '/'; }) >= 30)
            scan.add("slack-token", lineNo, "hooks.slack.com/services/T... (webhook)");
    }
    for (std::size_t i = 0; i < line.size(); ++i) {
        const bool tokenStart = is_token(line[i]) && (i == 0 || !is_token(line[i - 1]));
        if (tokenStart) check_entropy(scan, line, lineNo, i);
        if (!is_ident(line[i]) || (i > 0 && is_ident(line[i - 1]))) continue;  // only at the start of a word
        const std::size_t end = i + run_length(line, i, is_ident);
        check_assignment(scan, line, lineNo, i, end);
        if (is_alnum(line[i])) check_prefixes(scan, line, lineNo, i);
    }
}

TextScan scan_text(std::string_view text, bool firebaseConfig) {
    TextScan scan;
    scan.firebaseConfig = firebaseConfig;
    int lineNo = 1;
    std::size_t start = 0;
    while (start <= text.size()) {
        std::size_t nl = text.find('\n', start);
        if (nl == std::string_view::npos) nl = text.size();
        std::string_view line = text.substr(start, nl - start);
        if (!line.empty() && line.back() == '\r') line.remove_suffix(1);
        if (firebaseConfig) {
            // Only the private-key shapes matter in a Firebase config (a service account pasted into it).
            if (line.find("PRIVATE KEY-----") != std::string_view::npos) scan_line(scan, line, lineNo);
        } else {
            scan_line(scan, line, lineNo);
        }
        start = nl + 1;
        ++lineNo;
    }
    // The entropy rule is the net under the others: a token another rule already named is reported once, by that rule.
    std::set<int> named;
    for (const Hit& h : scan.hits)
        if (h.rule != "high-entropy-string") named.insert(h.line);
    scan.hits.erase(std::remove_if(scan.hits.begin(), scan.hits.end(),
                                   [&](const Hit& h) { return h.rule == "high-entropy-string" && named.count(h.line); }),
                    scan.hits.end());
    return scan;
}

// ---- files ------------------------------------------------------------------------------------------

const std::set<std::string>& source_art_extensions() {
    static const std::set<std::string> e = {
        // image and animation
        ".psd", ".psb", ".aseprite", ".ase", ".kra", ".xcf", ".sketch", ".afdesign", ".afphoto", ".clip", ".procreate",
        ".pdn", ".mdp", ".ora", ".spp", ".sbs", ".ai", ".fig",
        // 3D
        ".blend", ".blend1", ".max", ".ma", ".mb", ".c4d", ".ztl", ".zpr", ".hip", ".hipnc", ".skp", ".3dm",
        // audio and music projects
        ".flp", ".als", ".rpp", ".logicx", ".ptx", ".ptf", ".cpr", ".npr", ".song", ".rns", ".band", ".mmpz", ".reapeaks"};
    return e;
}

std::string lower_ext(const std::string& rel) {
    const std::string base = rel.substr(rel.rfind('/') == std::string::npos ? 0 : rel.rfind('/') + 1);
    const std::size_t dot = base.rfind('.');
    return dot == std::string::npos ? std::string() : to_lower(base.substr(dot));
}

std::string lower_base(const std::string& rel) {
    return to_lower(rel.substr(rel.rfind('/') == std::string::npos ? 0 : rel.rfind('/') + 1));
}

// The rule a file earns by its name alone ("" = none).
std::string rule_by_name(const std::string& rel) {
    const std::string ext = lower_ext(rel), base = lower_base(rel);
    if (source_art_extensions().count(ext)) return "source-art";
    if (ext == ".jks" || ext == ".keystore" || ext == ".p12" || ext == ".pfx") return "keystore-file";
    if (ext == ".key" || ext == ".p8") return "private-key-file";
    for (const char* p : {"id_rsa", "id_dsa", "id_ecdsa", "id_ed25519"})
        if (base.rfind(p, 0) == 0 && ext != ".pub") return "private-key-file";
    if (ext == ".mobileprovision") return "provisioning-profile";
    if (ext == ".env" || base.rfind(".env.", 0) == 0) return "env-file";
    return {};
}

bool allowed(const std::vector<SecretScanAllow>& allow, const std::string& file, const std::string& rule) {
    for (const SecretScanAllow& a : allow) {
        if (!a.rule.empty() && a.rule != rule) continue;
        if (tooling_detail::export_excluded(std::vector<std::string>{a.path}, file)) return true;
    }
    return false;
}

std::string json_text(const std::string& s) { return dump_json(Json(s)); }

}  // namespace

// ---- public -----------------------------------------------------------------------------------------

const std::vector<SecretScanRule>& secret_scan_rules() {
    static const std::vector<SecretScanRule> rules = make_rules();
    return rules;
}

const SecretScanRule* find_secret_scan_rule(const std::string& id) {
    for (const SecretScanRule& r : secret_scan_rules())
        if (r.id == id) return &r;
    return nullptr;
}

double secret_scan_entropy(const std::string& text) {
    if (text.empty()) return 0;
    std::array<std::size_t, 256> count{};
    for (unsigned char c : text) ++count[c];
    double e = 0;
    for (std::size_t n : count)
        if (n) {
            const double p = static_cast<double>(n) / static_cast<double>(text.size());
            e -= p * std::log2(p);
        }
    return e;
}

std::string secret_scan_mask(const std::string& value) {
    return value.substr(0, std::min<std::size_t>(4, value.size())) + "... (" + std::to_string(value.size()) +
           " characters)";
}

std::string SecretFinding::message() const {
    std::string m = file + (line > 0 ? ":" + std::to_string(line) : std::string()) + ": " + rule + " (" + excerpt + "): " +
                    why + ". To fix it, add " + json_text(exclude) + " to export.exclude in factoria.json";
    if (is_secret())
        m += "; if it is not a secret, accept it with an entry of export.secretScan.allow: " + allow;
    return m;
}

Json SecretFinding::to_json() const {
    Json j = Json::object({{"file", file}, {"rule", rule}, {"kind", kind}, {"excerpt", excerpt}, {"why", why},
                           {"exclude", exclude}});
    if (line > 0) j["line"] = line;
    if (!allow.empty()) j["allow"] = allow;
    return j;
}

std::size_t SecretScanResult::secrets() const {
    return static_cast<std::size_t>(std::count_if(findings.begin(), findings.end(), [](const SecretFinding& f) { return f.is_secret(); }));
}
std::size_t SecretScanResult::sourceArt() const { return findings.size() - secrets(); }

Json SecretScanResult::to_json() const {
    Json a = Json::array();
    for (const SecretFinding& f : findings) a.push_back(f.to_json());
    return Json::object({{"findings", a},
                         {"filesScanned", filesScanned},
                         {"bytesScanned", bytesScanned},
                         {"filesTooBig", filesTooBig},
                         {"truncated", truncated}});
}

SecretScanResult scan_for_secrets(const stdfs::path& root, const std::vector<std::string>& files,
                                  const std::vector<SecretScanAllow>& allow, const SecretScanLimits& limits) {
    SecretScanResult out;
    auto add = [&](const std::string& file, int line, const std::string& rule, std::string excerpt) {
        if (allowed(allow, file, rule)) return;
        if (out.findings.size() >= limits.maxFindings) {
            out.truncated = true;
            return;
        }
        const SecretScanRule& r = rule_of(rule);
        SecretFinding f;
        f.file = file;
        f.line = line;
        f.rule = rule;
        f.kind = r.kind;
        f.excerpt = std::move(excerpt);
        f.why = r.why;
        f.exclude = file;
        if (r.kind == "secret")
            f.allow = "{\"path\": " + json_text(file) + ", \"rule\": " + json_text(rule) + "}";
        out.findings.push_back(std::move(f));
    };

    for (const std::string& rel : files) {
        if (out.truncated && out.findings.size() >= limits.maxFindings) break;
        const std::string byName = rule_by_name(rel);
        if (byName == "source-art") {
            add(rel, 0, byName, lower_ext(rel) + " file");
            continue;
        }
        const stdfs::path path = fs::os_path(root / fs::path_from_utf8(rel));
        fs::ReadStream in(path, std::ios::binary);
        if (!in) continue;
        std::string head(kHeadBytes, '\0');
        in.read(head.data(), static_cast<std::streamsize>(head.size()));
        head.resize(static_cast<std::size_t>(std::max<std::streamsize>(in.gcount(), 0)));
        const bool pem = lower_ext(rel) == ".pem";
        if (!byName.empty() && !pem) {
            add(rel, 0, byName, "file by its name");
            continue;
        }
        if (head.size() >= 4 && ((head.compare(0, 4, "\xFE\xED\xFE\xED") == 0) || head.compare(0, 4, "\xCE\xCE\xCE\xCE") == 0)) {
            add(rel, 0, "keystore-file", "Java keystore by its first bytes");
            continue;
        }
        if (head.find('\0') != std::string::npos) continue;  // binary: only its name and magic count
        in.clear();
        in.seekg(0, std::ios::end);
        const std::uint64_t size = static_cast<std::uint64_t>(std::max<std::streamoff>(in.tellg(), 0));
        if (size > limits.maxTextFileBytes) {
            ++out.filesTooBig;
            continue;
        }
        if (out.bytesScanned + size > limits.maxTotalBytes) {
            out.truncated = true;
            continue;
        }
        std::string text(static_cast<std::size_t>(size), '\0');
        in.seekg(0);
        in.read(text.data(), static_cast<std::streamsize>(text.size()));
        text.resize(static_cast<std::size_t>(std::max<std::streamsize>(in.gcount(), 0)));
        ++out.filesScanned;
        out.bytesScanned += text.size();
        const std::string base = lower_base(rel);
        const TextScan scan = scan_text(text, base == "google-services.json" || base == "googleservice-info.plist");
        for (const Hit& h : scan.hits) add(rel, h.line, h.rule, h.excerpt);
    }
    std::sort(out.findings.begin(), out.findings.end(), [](const SecretFinding& a, const SecretFinding& b) {
        return std::tie(a.file, a.line, a.rule) < std::tie(b.file, b.line, b.rule);
    });
    return out;
}

}  // namespace fa
