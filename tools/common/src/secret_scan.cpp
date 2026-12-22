// The scanner behind `project.export` and `project.validate` for what must not ship (fa/tooling/secret_scan.h).
#include "fa/tooling/secret_scan.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <map>
#include <set>
#include <string_view>
#include <tuple>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kHeadBytes = 8192;  // read of every file: enough for magic bytes and the binary-or-text test

// ---- the rule table ---------------------------------------------------------------------------------

std::vector<SecretScanRule> make_rules() {
    const std::string rotate =
        "Rotate the key at its provider (it is in every copy of the game once shipped), keep it out of "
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
    secret(
        "keystore-file", "a keystore (.jks, .keystore, .p12, .pfx, or a Java keystore by its first bytes)",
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
                 "Exclude it: the game needs the PNG, glTF or WAV the import produced (or accept it with "
                 "export.secretScan.allow)"});
    return r;
}

SecretScanRule rule_of(const std::string& id) {
    const SecretScanRule* r = find_secret_scan_rule(id);
    return r ? *r : SecretScanRule{id, "secret", "", "", ""};
}

// ---- characters -------------------------------------------------------------------------------------

bool is_alnum(char c) { return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
bool is_digit(char c) { return c >= '0' && c <= '9'; }
bool is_upper(char c) { return c >= 'A' && c <= 'Z'; }
bool is_lower(char c) { return c >= 'a' && c <= 'z'; }
bool is_ident(char c) { return is_alnum(c) || c == '_' || c == '-'; }
bool is_token(char c) { return is_alnum(c) || c == '_' || c == '+' || c == '/' || c == '-'; }
bool is_value(char c) { return is_alnum(c) || c == '_' || c == '+' || c == '/' || c == '-' || c == '=' || c == '.'; }

std::size_t run_length(std::string_view s, std::size_t from, bool (*pred)(char),
                       std::size_t cap = std::string_view::npos) {
    std::size_t k = from;
    while (k < s.size() && k - from < cap && pred(s[k])) ++k;
    return k - from;
}

bool all_hex(std::string_view s) {
    for (char c : s)
        if (!(is_digit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F') || c == '-')) return false;
    return true;
}

bool has_class(std::string_view s, bool (*pred)(char)) { return std::any_of(s.begin(), s.end(), pred); }

char lower_char(char c) { return is_upper(c) ? static_cast<char>(c - 'A' + 'a') : c; }

// `s` holds `needle` (lower case), ignoring case, without copying `s`.
bool contains_ci(std::string_view s, std::string_view needle) {
    if (needle.size() > s.size()) return false;
    for (std::size_t i = 0; i + needle.size() <= s.size(); ++i) {
        std::size_t k = 0;
        while (k < needle.size() && lower_char(s[i + k]) == needle[k]) ++k;
        if (k == needle.size()) return true;
    }
    return false;
}

// `s` ends with `suffix` (lower case), ignoring case.
bool ends_with_ci(std::string_view s, std::string_view suffix) {
    if (suffix.size() > s.size()) return false;
    for (std::size_t k = 0; k < suffix.size(); ++k)
        if (lower_char(s[s.size() - suffix.size() + k]) != suffix[k]) return false;
    return true;
}

bool looks_like_placeholder(std::string_view v) {
    for (const char* p : {"example", "your", "xxxx", "changeme", "placeholder", "dummy", "sample", "<", ">", "${", "{{",
                          "process.env", "0000000"})
        if (contains_ci(v, p)) return true;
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

std::string sha256_hex_of(const std::string& text) {
    return crypto::hex_encode(crypto::sha256(crypto::as_bytes(text)));
}

struct Hit {
    std::string rule;
    int line;
    std::string excerpt;
    std::string valueSha256;  // of the whole value, for a named assignment ("" otherwise)
};

struct TextScan {
    bool firebaseConfig = false;  // google-services.json / GoogleService-Info.plist: meant to ship
    std::vector<Hit> hits;
    std::set<std::pair<int, std::string>> seen;  // one hit per line and rule

    // `value`: the whole text the excerpt masks; a named assignment is told apart by it, not by the masked excerpt (two secrets that
    // share their first four characters and their length are two hits).
    void add(const char* rule, int line, std::string excerpt, const std::string& value = {}) {
        // A named assignment is exact and rare: every distinct value of a line is a hit (a minified factoria.json holds
        // several on one line, and the export forgets the finding of the storage secret only). The shapes that guess (a
        // random-looking token) stay one per line: a minified bundle holds hundreds.
        const std::string key = std::string(rule) == "secret-assignment" ? std::string(rule) + ":" + value : rule;
        if (seen.insert({line, key}).second)
            hits.push_back({rule, line, std::move(excerpt), value.empty() ? std::string() : sha256_hex_of(value)});
    }
};

const std::array<const char*, 13> kSecretSuffixes = {
    "apikey",      "api_key",      "api-key",   "secret",   "secretkey", "secret_key", "token",
    "accesstoken", "access_token", "authtoken", "password", "passwd",    "passphrase"};

// A name that holds a pass phrase, which people write as words (`secretKey` and `secret_key` do not end in `secret`).
bool passphrase_name(std::string_view name) {
    for (const char* s : {"password", "passwd", "passphrase", "secret"})
        if (ends_with_ci(name, s)) return true;
    return false;
}

bool secret_name(std::string_view name) {
    for (const char* s : kSecretSuffixes)
        if (ends_with_ci(name, s)) return true;
    for (const char* s : {"privatekey", "private_key", "private-key", "clientsecret", "client_secret"})
        if (ends_with_ci(name, s)) return true;
    return false;
}

int jwt_kind(std::string_view t);

// `Capital lower-case lower-case*` words in a row (MainMenu, DoorKeyGoldLevel01Cabinet), each with digits only at its
// end, after an optional lower case word; true when there are at least `minWords` of them and nothing else. A word has
// at least two lower case letters: AbCdEf is random-looking, not three words.
bool camel_run(std::string_view v, int minWords) {
    std::size_t m = 0;
    while (m < v.size() && is_lower(v[m])) ++m;
    int words = 0;
    while (m < v.size() && is_upper(v[m])) {
        ++m;
        const std::size_t lower = m;
        while (m < v.size() && is_lower(v[m])) ++m;
        if (m - lower < 2) return false;
        while (m < v.size() && is_digit(v[m])) ++m;
        ++words;
    }
    return m == v.size() && words >= minWords;
}

// One segment of a game identifier: an optional capital, lower case letters, digits at the end, 2 to 12 characters; or
// a CamelCase segment (MainMenu, PlayButton: two or more words, up to 24 characters).
bool word_shaped(std::string_view seg) {
    if (seg.size() >= 2 && seg.size() <= 24 && camel_run(seg, 2)) return true;
    if (seg.size() < 2 || seg.size() > 12) return false;
    std::size_t m = is_upper(seg[0]) ? 1 : 0;
    while (m < seg.size() && is_lower(seg[m])) ++m;
    while (m < seg.size() && is_digit(seg[m])) ++m;
    return m == seg.size();
}

// PascalCase or camelCase words (DoorKeyGoldLevel01Cabinet): an optional lower case word, then three or more words.
bool camel_words(std::string_view v) { return camel_run(v, 3); }

// A value that is a game's identifier, not a random token: at least three segments between '_' or '-', one separator
// per sixteen characters or more (identifiers have one every 6 to 8 characters, a base64url token one every ~32) and
// 60 % of the segments shaped like words; or PascalCase / camelCase words.
bool made_of_words(std::string_view v) {
    if (camel_words(v)) return true;
    std::size_t seps = 0, segs = 0, words = 0, segStart = 0;
    for (std::size_t j = 0; j <= v.size(); ++j) {
        if (j < v.size() && v[j] != '_' && v[j] != '-') continue;
        if (j < v.size()) ++seps;
        ++segs;
        if (word_shaped(v.substr(segStart, j - segStart))) ++words;
        segStart = j + 1;
    }
    return segs >= 3 && seps * 16 >= v.size() && words * 10 >= segs * 6;
}

// The shape of a pass phrase: words, then at most a number. The words are lower case, or all with a capital, between
// '-', '_', '.' or ' ' (correct-horse-battery-staple-9, Correct_Horse_Battery_Staple9), or CamelCase words, the first
// one lower case or not (correctHorseBatteryStaple1). Four words, or three and a number; the number is the last segment
// or glued to the last word, and has no leading zero (Level01 is an identifier's counter, 9 is not). A digit anywhere
// else makes it an identifier (Hidden_Room_Level01_Door).
bool phrase_shaped(std::string_view v) {
    std::size_t end = v.size();
    while (end > 0 && is_digit(v[end - 1])) --end;
    const bool hasNum = end < v.size();
    if (hasNum && v[end] == '0') return false;
    std::string_view body = v.substr(0, end);
    auto is_sep = [](char c) { return c == '-' || c == '_' || c == '.' || c == ' '; };
    if (hasNum && !body.empty() && is_sep(body.back())) body.remove_suffix(1);
    if (body.empty()) return false;
    int words = 0;
    if (std::any_of(body.begin(), body.end(), is_sep)) {
        int style = 0;  // 1: lower case words, 2: Capitalized words
        std::size_t segStart = 0;
        for (std::size_t j = 0; j <= body.size(); ++j) {
            if (j < body.size() && !is_sep(body[j])) continue;
            const std::string_view seg = body.substr(segStart, j - segStart);
            segStart = j + 1;
            const bool cap = !seg.empty() && is_upper(seg[0]);
            const std::string_view rest = cap ? seg.substr(1) : seg;
            if (seg.size() < 2 || rest.empty() || !std::all_of(rest.begin(), rest.end(), is_lower)) return false;
            if (style == 0) style = cap ? 2 : 1;
            if (style != (cap ? 2 : 1)) return false;
            ++words;
        }
    } else {
        std::size_t m = 0;
        while (m < body.size() && is_lower(body[m])) ++m;
        if (m > 0) {
            if (m < 2) return false;
            ++words;
        }
        while (m < body.size() && is_upper(body[m])) {
            const std::size_t lower = ++m;
            while (m < body.size() && is_lower(body[m])) ++m;
            if (m - lower < 2) return false;
            ++words;
        }
        if (m != body.size()) return false;
    }
    return words >= (hasNum ? 3 : 4);
}

// A value that starts like a known kind of secret. The long prefixes are enough; a short one (`key-`, `hf_`, `sq0`,
// `xox`, `AKIA`, `sk-`) counts only when the rest has the length and the characters of that token.
bool known_secret_shape(std::string_view v) {
    for (const char* p :
         {"sk_live_", "sk_test_", "rk_live_", "pk_live_", "ghp_", "gho_", "ghu_", "ghs_", "glpat-", "npm_", "shpat_",
          "shpss_", "dop_v1_", "xapp-", "pypi-", "github_pat_", "sk-proj-", "sk-ant-"})
        if (starts_with_at(v, 0, p)) return true;
    auto plain = [&](std::size_t from, std::size_t minLen, std::size_t maxLen, bool (*cls)(char)) {
        const std::size_t len = v.size() - from;
        return len >= minLen && len <= maxLen && std::all_of(v.begin() + from, v.end(), cls);
    };
    if (starts_with_at(v, 0, "key-")) return plain(4, 32, 32, [](char c) { return is_alnum(c); });
    if (starts_with_at(v, 0, "hf_")) return plain(3, 30, 256, [](char c) { return is_alnum(c); });
    if (starts_with_at(v, 0, "sk-")) return plain(3, 32, 256, [](char c) { return is_alnum(c); });
    if (starts_with_at(v, 0, "AKIA")) return plain(4, 16, 16, [](char c) { return is_upper(c) || is_digit(c); });
    if (starts_with_at(v, 0, "sq0")) return v.size() >= 20 && std::count(v.begin(), v.end(), '-') <= 1;
    if (starts_with_at(v, 0, "xox")) return v.size() >= 20 && is_lower(v[3]) && v[4] == '-';
    return false;
}

// The assignment `<name> [quote] (:|=) [quote] value [quote]` whose name starts at `i` and ends at `end`; adds a hit when
// a rule fires.
void check_assignment(TextScan& scan, std::string_view line, int lineNo, std::size_t i, std::size_t end) {
    const std::string_view name = line.substr(i, end - i);
    if (name.size() < 5) return;
    const bool aws = contains_ci(name, "secret_access_key") || contains_ci(name, "secretaccesskey");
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
    const std::size_t n = run_length(line, k, is_value, 257);
    const std::string_view value = line.substr(k, n);
    if (aws) {
        // Unquoted is how ~/.aws/credentials and .env write it.
        if (n >= 40 && (n == 40 || !is_alnum(line[k + 40])) &&
            run_length(line, k, [](char c) { return is_alnum(c) || c == '/' || c == '+'; }) == 40 &&
            !looks_like_placeholder(value.substr(0, 40)))
            scan.add("aws-secret-access-key", lineNo, secret_scan_mask(std::string(value.substr(0, 40))));
        return;
    }
    if (jwt_kind(value) != 0) return;  // a JWT is judged by check_jwt (an anon key is meant to ship)
    const bool known = known_secret_shape(value);
    const bool phrase = passphrase_name(name) && phrase_shaped(value);  // words, never taken for an identifier
    if (quote) {
        if (k + n >= line.size() || line[k + n] != quote) return;
        if (!known && !phrase && made_of_words(value)) return;
    } else {
        // Unquoted (YAML, .ini, .env, a shell export): the value ends at the end of the line, a space, '#' or ';', and
        // is a token (no '.', which a file name has).
        const std::size_t e = k + n;
        if (e < line.size() && std::string_view(" \t#;\r").find(line[e]) == std::string_view::npos) return;
        if (value.find('.') != std::string_view::npos) return;
        if (!known && !phrase && made_of_words(value)) return;
        // With a '_' or '-': random-looking (upper case, lower case and digits), not a snake_case or kebab-case word.
        if (!known && !phrase && value.find_first_of("_-") != std::string_view::npos &&
            !(has_class(value, is_upper) && has_class(value, is_lower) && has_class(value, is_digit)))
            return;
    }
    if (n < 20 || n > 256 || !has_class(value, is_digit) ||
        !(has_class(value, is_lower) || has_class(value, is_upper)) || looks_like_placeholder(value) ||
        looks_like_path(value) || (n == 36 && all_hex(value)))
        return;
    if (secret_scan_entropy(std::string(value)) < 3.5) return;
    scan.add("secret-assignment", lineNo, secret_scan_mask(std::string(value)), std::string(value));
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
        if (starts_with_at(line, i, "xox") && i + 5 <= line.size() && std::strchr("bpaors", line[i + 3]) &&
            line[i + 4] == '-') {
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

// A line of `min` to `max` base64 characters and nothing else ('=' only as one or two padding characters at the end).
bool is_base64_row(std::string_view line, std::size_t min, std::size_t max) {
    if (line.size() < min || line.size() > max) return false;
    std::size_t n = line.size();
    if (n > 0 && line[n - 1] == '=') --n;
    if (n > 0 && line[n - 1] == '=') --n;
    for (std::size_t i = 0; i < n; ++i)
        if (!is_alnum(line[i]) && line[i] != '+' && line[i] != '/') return false;
    return true;
}

// A line that can be one row of wrapped base64 (a certificate, a data: URI broken into rows): 60 to 80 base64 characters.
bool is_wrap_line(std::string_view line) { return is_base64_row(line, 60, 80); }

// The DER of a private key in base64 (PKCS#8, RSA, EC, ed25519): 0 = no, 1 = a key, 2 = a key that one row of base64
// holds alone (ed25519). A certificate starts like MIIE... too, but has "CC" where a key has "IB".
int der_key_start(std::string_view t) {
    if (t.size() < 9) return 0;
    if (t.compare(0, 8, "MC4CAQAw") == 0) return 2;
    if (t.compare(0, 8, "MHcCAQEE") == 0) return 1;
    if (t.compare(0, 3, "MII") == 0 && t.compare(6, 3, "IBA") == 0) return 1;
    if ((t.compare(0, 3, "MIG") == 0 || t.compare(0, 3, "MIH") == 0) &&
        (t.compare(4, 4, "AgEA") == 0 || t.compare(4, 4, "AgEB") == 0))
        return 1;  // P-256 / P-384 / P-521, PKCS#8 and SEC1
    if (t.compare(0, 3, "MII") == 0 &&
        (t.compare(0, 8, "MIIE6TAb") == 0 || t.substr(0, 28).find("BgkqhkiG9w0BBQ") != std::string_view::npos))
        return 1;                                                // an encrypted PKCS#8
    if (t.compare(0, 19, "b3BlbnNzaC1rZXktdjE") == 0) return 2;  // the body of an OpenSSH private key
    return 0;
}

// An alphabet, not a secret: every character different ("ABC...xyz0123456789+/="), or a run of 8 ascending ones.
bool alphabet_like(std::string_view t) {
    std::array<bool, 256> seen{};
    bool distinct = true;
    int ascending = 1;
    for (std::size_t i = 0; i < t.size(); ++i) {
        const unsigned char c = static_cast<unsigned char>(t[i]);
        if (seen[c]) distinct = false;
        seen[c] = true;
        ascending = i > 0 && c == static_cast<unsigned char>(t[i - 1]) + 1 ? ascending + 1 : 1;
        if (ascending >= 8) return true;
    }
    return distinct;
}

// A JSON Web Token (header.payload.signature, base64url, the header starts with eyJ): 0 = not one, 1 = a public one
// (role "anon": the anon keys of Supabase and Firebase are meant to ship), 2 = role "service_role", 3 = any other
// (a session token, an Apple MusicKit or App Store Connect token).
int jwt_kind(std::string_view t) {
    if (t.size() < 20 || t.compare(0, 3, "eyJ") != 0) return 0;
    const std::size_t d1 = t.find('.');
    const std::size_t d2 = d1 == std::string_view::npos ? d1 : t.find('.', d1 + 1);
    if (d2 == std::string_view::npos || t.find('.', d2 + 1) != std::string_view::npos || d2 + 1 >= t.size()) return 0;
    for (const char c : t)
        if (!is_alnum(c) && c != '-' && c != '_' && c != '.') return 0;
    const std::vector<unsigned char> bytes = base64_decode(t.substr(d1 + 1, d2 - d1 - 1));
    const Json payload =
        parse_json_lenient(std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()));
    if (payload.is_discarded() || !payload.is_object()) return 0;
    const auto role = payload.find("role");
    if (role != payload.end() && role->is_string()) {
        const std::string r = role->get<std::string>();
        if (r == "service_role") return 2;
        if (r == "anon") return 1;
        return 3;
    }
    return 3;
}

// The key of a value is a hash, a digest or a checksum when the LAST word of its name says so (contentHash,
// thumbnailBase64, integrity, h1) and no word of it says what is hashed or encoded is a credential (apiKeyBase64,
// secret_hash, keyHash). Words are split on camelCase, '_', '-' and '.'.
bool digest_key(std::string_view key) {
    std::vector<std::string> words;
    std::string cur;
    auto flush = [&] {
        if (!cur.empty()) words.push_back(std::move(cur));
        cur.clear();
    };
    for (std::size_t i = 0; i < key.size(); ++i) {
        const char c = key[i];
        if (c == '_' || c == '-' || c == '.') {
            flush();
            continue;
        }
        // camelCase: keyHash, sha256Hash, APIKey (an upper case letter before a lower case one starts a word).
        if (is_upper(c) && i > 0 &&
            (is_lower(key[i - 1]) || (key[i - 1] >= '0' && key[i - 1] <= '9') ||
             (is_upper(key[i - 1]) && i + 1 < key.size() && is_lower(key[i + 1]))))
            flush();
        cur += lower_char(c);
    }
    flush();
    if (words.empty()) return false;
    for (const std::string& w : words)
        for (const char* credential :
             {"key", "secret", "token", "password", "passwd", "private", "auth", "credential", "credentials"})
            if (w == credential) return false;
    const std::string& last = words.back();
    return last == "hash" || last == "digest" || last == "checksum" || last == "integrity" || last == "base64" ||
           last == "h1";
}

// The word before `end` (letters only), lower case.
std::string word_before(std::string_view line, std::size_t end) {
    std::size_t b = end;
    while (b > 0 && (is_upper(line[b - 1]) || is_lower(line[b - 1]))) --b;
    return to_lower(std::string(line.substr(b, end - b)));
}

// The net under the other rules: a long random-looking token in quotes, after `=` / `:` / `- ` or after Bearer, Basic
// or Token. A digest ("sha512-..."), the value of a key named integrity, checksum or digest, the base64 of a data: URI
// are not credentials (a run of wrapped base64 rows is judged as a whole by scan_text). The context is the 48 bytes
// before the token: the rest of the line says nothing about it (a minified file is one line).
void check_entropy(TextScan& scan, std::string_view line, int lineNo, std::size_t i) {
    const std::size_t n = run_length(line, i, is_token);
    if (n < 40 || n > 128) return;
    const std::string_view t = line.substr(i, n);
    if (all_hex(t)) return;
    // zlib, gzip and zstd data in base64 (the layers of a Tiled map) and alphabets are not secrets.
    for (const char* packed : {"eJw", "eJx", "eJy", "eJz", "eNp", "eNr", "eAE", "eNo", "eNq", "eF4", "eF5", "eF6",
                               "eF7", "eAF", "eAG", "eAH", "H4sI", "KLUv"})
        if (starts_with_at(t, 0, packed)) return;
    if (alphabet_like(t)) return;
    for (const char* digest : {"sha1-", "sha256-", "sha384-", "sha512-", "md5-"})
        if (starts_with_at(t, 0, digest)) return;
    std::size_t before = i;  // the first character before the token that is not a space
    while (before > 0 && (line[before - 1] == ' ' || line[before - 1] == '\t')) --before;
    // The key this value belongs to: the name before the ':' or '=' that precedes the token (not any word of the line).
    {
        std::string_view near = line.substr(i >= 48 ? i - 48 : 0, i >= 48 ? 48 : i);
        while (!near.empty() && (near.back() == ' ' || near.back() == '"' || near.back() == '\'' || near.back() == '`'))
            near.remove_suffix(1);
        if (ends_with_ci(near, "base64,")) return;
        if (!near.empty() && (near.back() == ':' || near.back() == '=')) {
            near.remove_suffix(1);
            while (!near.empty() &&
                   (near.back() == ' ' || near.back() == '"' || near.back() == '\'' || near.back() == '`'))
                near.remove_suffix(1);
            std::size_t k = near.size();
            while (k > 0 && (is_ident(near[k - 1]) || near[k - 1] == '.')) --k;
            const std::string_view key = near.substr(k);
            if (digest_key(key)) return;  // "h1:" is go.sum
        }
    }
    if (before != 0) {
        const char c = line[before - 1];
        bool delimited = c == '"' || c == '\'' || c == '`' || c == '=' || c == ':';
        if (c == '-' && (before == 1 || line[before - 2] == ' ' || line[before - 2] == '\t'))
            delimited = true;  // "- x"
        if (!delimited && before < i) {
            const std::string w = word_before(line, before);
            delimited = w == "bearer" || w == "basic" || w == "token";
        }
        if (!delimited) return;
    }
    if (!has_class(t, is_lower) || !has_class(t, is_upper) || !has_class(t, is_digit)) return;
    if (std::count(t.begin(), t.end(), '/') > 1) return;
    if (secret_scan_entropy(std::string(t)) < 4.5) return;
    scan.add("high-entropy-string", lineNo, secret_scan_mask(std::string(t)));
}

// A private key in DER, in base64, at the start of a token of any length (a key on one line of a JSON file).
void check_der(TextScan& scan, std::string_view line, int lineNo, std::size_t i, std::size_t& measuredEnd) {
    if (i < measuredEnd) return;
    if (der_key_start(line.substr(i, 32)) == 0) return;
    const std::size_t n = run_length(line, i, [](char c) { return is_alnum(c) || c == '+' || c == '/' || c == '='; });
    measuredEnd = i + n;
    if (n >= 40) scan.add("pem-private-key", lineNo, secret_scan_mask(std::string(line.substr(i, n))));
}

// A JWT: always when its role is service_role, and when it follows `Bearer` or is the value of a secret's name; a
// token with role anon, or with no role and no sub, is public.
void check_jwt(TextScan& scan, std::string_view line, int lineNo, std::size_t i) {
    if (line.compare(i, 3, "eyJ") != 0 || (i > 0 && line[i - 1] == '.')) return;
    const std::size_t n = run_length(line, i, [](char c) { return is_alnum(c) || c == '-' || c == '_' || c == '.'; });
    if (n > 8192) return;
    const std::string_view t = line.substr(i, n);
    const int kind = jwt_kind(t);
    if (kind < 2) return;
    bool context = kind == 2;
    if (!context) {
        std::size_t before = i;
        while (before > 0 && (line[before - 1] == ' ' || line[before - 1] == '\t')) --before;
        const std::string w = before < i ? word_before(line, before) : std::string();
        context = w == "bearer" || w == "token";
        if (!context) {
            std::string_view near = line.substr(i >= 48 ? i - 48 : 0, i >= 48 ? 48 : i);
            while (!near.empty() &&
                   (near.back() == ' ' || near.back() == '"' || near.back() == '\'' || near.back() == '`'))
                near.remove_suffix(1);
            if (!near.empty() && (near.back() == ':' || near.back() == '=')) {
                near.remove_suffix(1);
                while (!near.empty() &&
                       (near.back() == ' ' || near.back() == '"' || near.back() == '\'' || near.back() == '`'))
                    near.remove_suffix(1);
                std::size_t k = near.size();
                while (k > 0 && (is_ident(near[k - 1]) || near[k - 1] == '.')) --k;
                context = secret_name(near.substr(k));
            }
        }
    }
    if (context) scan.add("high-entropy-string", lineNo, secret_scan_mask(std::string(t)));
}

void scan_line(TextScan& scan, std::string_view line, int lineNo, bool entropy) {
    if (line.size() < 8) return;
    // The few rules that are not token-shaped.
    if (const std::size_t d = line.find("-----BEGIN "); d != std::string_view::npos) {
        const std::size_t e = line.find("PRIVATE KEY", d);  // also "PRIVATE KEY BLOCK" (PGP)
        const std::size_t close = e == std::string_view::npos ? e : line.find("-----", e);
        if (close != std::string_view::npos) {
            const std::string header(line.substr(d, close + 5 - d));
            scan.add(header.find("OPENSSH") != std::string::npos ? "openssh-private-key" : "pem-private-key", lineNo,
                     header);
        }
    }
    if (const std::size_t h = line.find("hooks.slack.com/services/"); h != std::string_view::npos) {
        const std::size_t k = h + 25;
        if (k < line.size() && line[k] == 'T' &&
            run_length(line, k, [](char c) { return is_alnum(c) || c == '/'; }) >= 30)
            scan.add("slack-token", lineNo, "hooks.slack.com/services/T... (webhook)");
    }
    std::size_t derEnd =
        0;  // the end of the base64 run check_der measured: a later start inside it is not measured again
    for (std::size_t i = 0; i < line.size(); ++i) {
        const bool tokenStart = is_token(line[i]) && (i == 0 || !is_token(line[i - 1]));
        if (tokenStart && entropy) {
            check_der(scan, line, lineNo, i, derEnd);
            check_jwt(scan, line, lineNo, i);
            check_entropy(scan, line, lineNo, i);
        }
        if (!is_ident(line[i]) || (i > 0 && is_ident(line[i - 1]))) continue;  // only at the start of a word
        const std::size_t end = i + run_length(line, i, is_ident);
        check_assignment(scan, line, lineNo, i, end);
        if (is_alnum(line[i])) check_prefixes(scan, line, lineNo, i);
    }
}

// A run of bare rows of base64 of one width (one row per line, nothing else on it). Wrapped base64 (a certificate body
// pasted without its BEGIN line, a data: URI broken into rows) looks like that, and so does a list of keys made with
// `openssl rand -base64 48`: the run is judged as a whole, when it ends.
struct Run {
    std::size_t width = 0;  // 0 = no run
    int rows = 0;
    int firstLine = 0;
    int keyKind = 0;  // the first row starts like a DER private key: 1 = with one more row, 2 = alone is enough
    bool afterBase64 = false;  // the line before the first row ends with "base64,": a data: URI broken into rows
    struct Row {
        int line;
        std::string excerpt;
    };
    std::vector<Row> hits;  // the rows whose token would be a finding if the run were not wrapped base64 (at most 1000)
};

// What a scan keeps from one chunk of a file to the next.
struct TextState {
    int lineNo = 1;
    int publicLines = 0;       // > 0 inside -----BEGIN CERTIFICATE----- ...: wrapped base64, not a token
    bool privateBody = false;  // inside -----BEGIN ... PRIVATE KEY-----: the header is the finding, not its body
    bool armor = false;        // the block is PGP armor: blank lines, headers and the =CRC line belong to it
    bool prevBase64 = false;   // the previous line ends with "base64,"
    Run run;
};

// The run ends. A real wrapped block has at least 3 rows of one width and ends with a shorter base64 row or a row with
// '=' padding: it is not a finding. Anything else (a list of keys) is scanned row by row. A run that starts like a DER
// private key body is a private key either way.
void finish_run(TextScan& scan, TextState& state, bool endsLikeWrapped, int endRows) {
    Run& r = state.run;
    if (r.width == 0) return;
    if (r.keyKind == 2 || (r.keyKind == 1 && r.rows + endRows >= 2)) {
        scan.add("pem-private-key", r.firstLine, "private key body without BEGIN and END lines");
    } else if (!((endsLikeWrapped || r.afterBase64) && r.rows >= 3)) {
        for (const Run::Row& h : r.hits) scan.add("high-entropy-string", h.line, h.excerpt);
    }
    r = Run();
}

// A row of a run: the entropy finding its token would give, kept until the run is judged.
void add_run_row(Run& run, std::string_view line, int lineNo) {
    TextScan probe;
    check_entropy(probe, line, lineNo, 0);
    if (!probe.hits.empty() && run.hits.size() < 1000) run.hits.push_back({lineNo, probe.hits[0].excerpt});
}

// Whether a line belongs to the PEM or PGP block that is open: a row of base64 (indentation, quotes and a trailing comma
// around it are fine: a certificate inside a source file), and in PGP armor a blank line, a header (`Version: x`) and
// the `=AbCd` checksum, which is its last line. 0 = no, 1 = yes, 2 = yes and it is the last one.
int block_line(std::string_view line, bool armor, bool privateBody) {
    std::string_view row = line;
    const std::size_t f = row.find_first_not_of(" \t\"',`");
    row = f == std::string_view::npos ? std::string_view() : row.substr(f);
    constexpr std::string_view kTrail = " \t\"',`;+";
    while (!row.empty() && kTrail.find(row.back()) != std::string_view::npos) row.remove_suffix(1);
    if (row.empty()) return armor ? 1 : 0;
    if (armor) {
        const std::size_t colon = row.find(": ");
        if (colon != std::string_view::npos && colon > 0 &&
            row.substr(0, colon).find_first_not_of("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-") ==
                std::string_view::npos)
            return 1;
        if (row[0] == '=' && row.size() <= 5) return 2;
    }
    const bool base64 = row.size() <= (privateBody ? (1u << 20) : 100u) &&
                        row.find_first_not_of("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
                                              "0123456789+/=") == std::string_view::npos;
    return base64 ? 1 : 0;
}

// Scans `text`; a last line without '\n' is scanned but does not count as a line (the next chunk goes on with it).
void scan_text(TextScan& scan, TextState& state, std::string_view text) {
    std::size_t start = 0;
    while (start < text.size()) {
        std::size_t nl = text.find('\n', start);
        const bool terminated = nl != std::string_view::npos;
        const std::size_t next = terminated ? nl + 1 : text.size() + 1;
        if (!terminated) nl = text.size();
        std::string_view line = text.substr(start, nl - start);
        if (!line.empty() && line.back() == '\r') line.remove_suffix(1);
        const std::size_t firstChar = line.find_first_not_of(" \t");
        const bool begins = firstChar != std::string_view::npos && line.compare(firstChar, 11, "-----BEGIN ") == 0;
        const bool ends = line.find("-----END ") != std::string_view::npos;
        const bool isPrivate = line.find("PRIVATE KEY") != std::string_view::npos;
        // Public material between BEGIN and END: only a line that starts with the dashes opens it, a line with both ends is
        // closed at once, a private key never opens it, and the first line that is not a row of base64 ends it.
        const bool endsAtStart = firstChar != std::string_view::npos && line.compare(firstChar, 9, "-----END ") == 0;
        const bool inBlock = state.publicLines > 0 || state.privateBody;
        bool entropy = !inBlock;
        if (begins && ends) {
            entropy = false;  // a whole certificate on one line
            state.publicLines = 0;
            state.privateBody = false;
        } else if (begins) {
            // A private key: the header is the finding and its body is ignored up to the END line. Public material
            // (a certificate, a public key): rows of base64 up to the END line are not tokens.
            state.armor = line.find("PGP") != std::string_view::npos;
            state.privateBody = isPrivate;
            state.publicLines = isPrivate ? 0 : 1;
            entropy = false;
        } else if (ends) {
            if (inBlock || endsAtStart) entropy = false;
            state.publicLines = 0;
            state.privateBody = false;
        } else if (inBlock) {
            const int b = block_line(line, state.armor, state.privateBody);
            if (b == 0) {
                state.publicLines = 0;  // the first line that is not part of it ends the block
                state.privateBody = false;
                entropy = true;
            } else {
                entropy = false;
                if (b == 2) {
                    state.publicLines = 0;
                    state.privateBody = false;
                }
            }
        }
        if (scan.firebaseConfig) {
            // Only the private-key shapes matter in a Firebase config (a service account pasted into it).
            if (isPrivate) scan_line(scan, line, state.lineNo, false);
        } else {
            // Rows of base64 are judged as a run (the other rules still read the line).
            Run& run = state.run;
            const bool isRow = entropy && is_wrap_line(line);
            bool consumed = false;  // the row closed a wrapped run: it does not open another
            if (run.width != 0 && isRow && line.size() == run.width) {
                ++run.rows;
                add_run_row(run, line, state.lineNo);
                if (line.back() == '=') finish_run(scan, state, true, 0);  // the padding ends the block
                entropy = false;
            } else {
                if (run.width != 0) {
                    // A shorter row of base64 ends a wrapped block, and is part of it.
                    const bool shortEnd = entropy && is_base64_row(line, 1, run.width - 1);
                    const bool wrapped = shortEnd && run.rows >= 3;
                    finish_run(scan, state, shortEnd || ends, shortEnd ? 1 : 0);
                    if (wrapped) {
                        entropy = false;
                        consumed = true;
                    }
                }
                if (isRow && !consumed && run.width == 0) {
                    run.width = line.size();
                    run.rows = 1;
                    run.firstLine = state.lineNo;
                    run.afterBase64 = state.prevBase64;
                    run.keyKind = der_key_start(line);
                    add_run_row(run, line, state.lineNo);
                    if (line.back() == '=') finish_run(scan, state, true, 0);
                    entropy = false;
                }
            }
            scan_line(scan, line, state.lineNo, entropy);
        }
        {
            std::string_view tail = line;
            while (!tail.empty() && (tail.back() == ' ' || tail.back() == '\t')) tail.remove_suffix(1);
            state.prevBase64 = ends_with_ci(tail, "base64,");
        }
        if (terminated) ++state.lineNo;
        start = next;
    }
}

// The end of the file: a run that is still open has no end of a wrapped block.
void scan_text_end(TextScan& scan, TextState& state) { finish_run(scan, state, false, 0); }

// The entropy rule is the net under the others: a token another rule already named is reported once, by that rule.
void drop_named_entropy_hits(TextScan& scan) {
    std::set<int> named;
    for (const Hit& h : scan.hits)
        if (h.rule != "high-entropy-string") named.insert(h.line);
    scan.hits.erase(
        std::remove_if(scan.hits.begin(), scan.hits.end(),
                       [&](const Hit& h) { return h.rule == "high-entropy-string" && named.count(h.line); }),
        scan.hits.end());
}

// ---- files ------------------------------------------------------------------------------------------

// Extensions only the tools of art, 3D and music use. A name a game may use for its own files (.ai, .ase, .song, .band,
// .max, .ma, .key, .clip ...) is not here: source_art_by_magic names those by what the file holds.
const std::set<std::string>& source_art_extensions() {
    static const std::set<std::string> e = {// image and animation
                                            ".psd", ".psb", ".aseprite", ".kra", ".xcf", ".sketch", ".afdesign",
                                            ".afphoto", ".procreate", ".pdn", ".ora", ".spp", ".fig",
                                            // 3D
                                            ".blend", ".blend1", ".fbx", ".mb", ".c4d", ".ztl", ".zpr", ".hipnc",
                                            ".skp", ".3dm", ".abc", ".usd", ".usda", ".usdc", ".usdz",
                                            // audio and music projects
                                            ".flp", ".als", ".rpp", ".logicx", ".ptx", ".ptf", ".cpr", ".npr", ".mmpz",
                                            ".reapeaks"};
    return e;
}

// A file whose extension is ambiguous is source art when its first bytes say so.
bool source_art_by_magic(const std::string& ext, const std::string& head) {
    if (ext == ".ai") return head.compare(0, 4, "%PDF") == 0;  // Illustrator
    if (ext == ".ase")
        return head.size() >= 6 && head.compare(4, 2, "\xE0\xA5") == 0;  // Aseprite header magic 0xA5E0, little-endian
    if (ext == ".max") return head.compare(0, 4, "\xD0\xCF\x11\xE0") == 0;  // 3ds Max (OLE file)
    if (ext == ".ma") return head.compare(0, 12, "//Maya ASCII") == 0;      // Maya ASCII
    if (ext == ".mdp") return head.compare(0, 7, "mdipack") == 0;           // FireAlpaca
    return false;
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
    if (ext == ".p8") return "private-key-file";  // a .key file is found by the key it holds, not by its name
    for (const char* p : {"id_rsa", "id_dsa", "id_ecdsa", "id_ed25519"})
        if ((base == p || base.rfind(std::string(p) + ".", 0) == 0) && ext != ".pub") return "private-key-file";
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
    std::string m = file + (line > 0 ? ":" + std::to_string(line) : std::string()) + ": " + rule + " (" + excerpt +
                    "): " + why + ". To fix it, add " + json_text(exclude) + " to export.exclude in factoria.json";
    m += is_secret() ? "; if it is not a secret, accept it with an entry of export.secretScan.allow: " + allow
                     : "; to ship it anyway, accept it with an entry of export.secretScan.allow: " + allow;
    return m;
}

Json SecretFinding::to_json() const {
    Json j = Json::object(
        {{"file", file}, {"rule", rule}, {"kind", kind}, {"excerpt", excerpt}, {"why", why}, {"exclude", exclude}});
    if (line > 0) j["line"] = line;
    if (!allow.empty()) j["allow"] = allow;
    return j;
}

std::size_t SecretScanResult::secrets() const {
    return static_cast<std::size_t>(
        std::count_if(findings.begin(), findings.end(), [](const SecretFinding& f) { return f.is_secret(); }));
}
std::size_t SecretScanResult::sourceArt() const { return findings.size() - secrets(); }

Json SecretScanResult::to_json() const {
    Json a = Json::array();
    for (const SecretFinding& f : findings) a.push_back(f.to_json());
    return Json::object({{"findings", a},
                         {"filesScanned", filesScanned},
                         {"bytesScanned", bytesScanned},
                         {"notFullyScanned", notFullyScanned},
                         {"unreadable", unreadable},
                         {"earlierExports", earlierExports},
                         {"truncated", truncated}});
}

SecretScanResult scan_for_secrets(const stdfs::path& root, const std::vector<std::string>& files,
                                  const std::vector<SecretScanAllow>& allow, const SecretScanLimits& limits) {
    SecretScanResult out;
    std::size_t secrets = 0, art = 0;
    auto add = [&](const std::string& file, int line, const std::string& rule, std::string excerpt,
                   std::string valueSha256 = {}) {
        if (allowed(allow, file, rule)) return;
        const SecretScanRule r = rule_of(rule);
        std::size_t& kept = r.kind == "secret" ? secrets : art;
        if (kept >= limits.maxFindings) {  // each kind has its own room: source art never hides a secret
            out.truncated = true;
            return;
        }
        ++kept;
        SecretFinding f;
        f.file = file;
        f.line = line;
        f.rule = rule;
        f.kind = r.kind;
        f.excerpt = std::move(excerpt);
        f.valueSha256 = std::move(valueSha256);
        f.why = r.why;
        f.exclude = file;
        f.allow = "{\"path\": " + json_text(file) + ", \"rule\": " + json_text(rule) + "}";
        out.findings.push_back(std::move(f));
    };

    // The total cap is spent in this order: script sources first (anything under scripts/ or plugins/ too), then config
    // and small text files, big files last, so that what is left unread is a big data file and never scripts/. The rank
    // is worked out once per file.
    std::vector<std::pair<int, std::string>> ranked;
    ranked.reserve(files.size());
    {
        static const std::set<std::string> scriptExt = {".js",  ".mjs", ".cjs", ".jsx", ".ts",
                                                        ".tsx", ".mts", ".lua", ".py",  ".cs"};
        for (const std::string& f : files) {
            std::error_code ec;
            const std::uintmax_t n = stdfs::file_size(fs::os_path(root / fs::path_from_utf8(f)), ec);
            const bool big = !ec && n > limits.maxTextFileBytes;
            const std::string folder = to_lower(f.substr(0, 8));
            const bool script = scriptExt.count(lower_ext(f)) > 0 || folder.rfind("scripts/", 0) == 0 ||
                                folder.rfind("plugins/", 0) == 0;
            ranked.emplace_back(script ? 0 : big ? 2 : 1, f);
        }
        std::stable_sort(ranked.begin(), ranked.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    }
    std::vector<std::string> ordered;
    ordered.reserve(ranked.size());
    for (auto& r : ranked) ordered.push_back(std::move(r.second));
    for (const std::string& rel : ordered) {
        if (secrets >= limits.maxFindings && art >= limits.maxFindings) {
            out.truncated = true;  // both kinds are full: the rest of the files is not looked at
            break;
        }
        const std::string byName = rule_by_name(rel);
        if (byName == "source-art") {
            add(rel, 0, byName, lower_ext(rel) + " file");
            continue;
        }
        const stdfs::path path = fs::os_path(root / fs::path_from_utf8(rel));
        fs::ReadStream in(path, std::ios::binary);
        if (!in) {
            out.unreadable.push_back(rel);  // a file that cannot be opened is a file that was not looked at
            continue;
        }
        std::string head(kHeadBytes, '\0');
        in.read(head.data(), static_cast<std::streamsize>(head.size()));
        head.resize(static_cast<std::size_t>(std::max<std::streamsize>(in.gcount(), 0)));
        const std::string ext = lower_ext(rel);
        if (!byName.empty()) {
            add(rel, 0, byName, "file by its name");
            continue;
        }
        if (source_art_by_magic(ext, head)) {
            add(rel, 0, "source-art", ext + " file");
            continue;
        }
        if (head.size() >= 4 &&
            (head.compare(0, 4, "\xFE\xED\xFE\xED") == 0 || head.compare(0, 4, "\xCE\xCE\xCE\xCE") == 0)) {
            add(rel, 0, "keystore-file", "Java keystore by its first bytes");
            continue;
        }
        // A .key file is found by what it holds: PEM text by the rules above, a DER private key (PKCS#8 or RSA: SEQUENCE,
        // then INTEGER 0 or 1) here. Other binary .key files (a Keynote presentation is a zip) are not keys.
        if (ext == ".key" && head.size() >= 7 && head[0] == '\x30') {
            const unsigned char len = static_cast<unsigned char>(head[1]);  // short form, or 0x81 / 0x82 + length bytes
            const std::size_t k = len < 0x80 ? 2 : len == 0x81 ? 3 : len == 0x82 ? 4 : head.size();
            if (head.size() >= k + 3 && head[k] == '\x02' && head[k + 1] == '\x01' &&
                (head[k + 2] == '\0' || head[k + 2] == '\x01')) {
                add(rel, 0, "private-key-file", "DER private key by its first bytes");
                continue;
            }
        }
        // UTF-16 text (a BOM): the zero bytes between its letters are dropped, and the rules read the letters.
        const bool utf16 =
            head.size() >= 2 && ((head[0] == '\xFF' && head[1] == '\xFE') || (head[0] == '\xFE' && head[1] == '\xFF'));
        if (!utf16 && head.find('\0') != std::string::npos) continue;  // binary: only its name and magic count

        // Text is read in chunks up to the total cap. Each chunk ends at a line end, and the rest of the line is carried to
        // the next chunk, so a line that spans two chunks is seen whole (a line longer than a chunk is cut, with an
        // overlap of 256 bytes so that a token on the cut is still seen).
        in.clear();
        in.seekg(0);
        const std::string base = lower_base(rel);
        TextScan scan;
        scan.firebaseConfig = base == "google-services.json" || base == "googleservice-info.plist";
        TextState state;
        std::string carry;
        bool cut = false, first = true;
        const std::uint64_t chunkBytes = std::max<std::uint64_t>(limits.maxTextFileBytes, 4096);
        ++out.filesScanned;
        for (;;) {
            const std::uint64_t room =
                limits.maxTotalBytes > out.bytesScanned ? limits.maxTotalBytes - out.bytesScanned : 0;
            const std::uint64_t want = std::min(chunkBytes, room);
            std::string chunk(static_cast<std::size_t>(want), '\0');
            if (want > 0) in.read(chunk.data(), static_cast<std::streamsize>(want));
            chunk.resize(static_cast<std::size_t>(want > 0 ? std::max<std::streamsize>(in.gcount(), 0) : 0));
            out.bytesScanned += chunk.size();
            const bool atEnd = in.fail() || in.peek() == std::char_traits<char>::eof();
            cut = !atEnd && want == room;  // the total cap is spent and the file goes on
            if (utf16) {
                chunk.erase(std::remove(chunk.begin(), chunk.end(), '\0'), chunk.end());
                if (first && chunk.size() >= 2) chunk.erase(0, 2);  // the BOM
            }
            first = false;
            std::string text = carry + chunk;
            carry.clear();
            const bool last = atEnd || cut;
            if (!last) {
                if (const std::size_t nl = text.rfind('\n'); nl != std::string::npos) {
                    carry = text.substr(nl + 1);
                    text.resize(nl + 1);
                } else if (text.size() > 256) {
                    carry = text.substr(text.size() - 256);
                }
            }
            scan_text(scan, state, text);
            if (last) {
                if (cut && !atEnd) {
                    // Cut by the total cap: the end of the run was not read, so its rows are not judged as tokens, but a
                    // run that starts like a private key is still one.
                    state.run.hits.clear();
                    finish_run(scan, state, false, 0);
                } else
                    scan_text_end(scan, state);
                break;
            }
        }
        if (cut) {
            out.truncated = true;
            out.notFullyScanned.push_back(rel);
        }
        drop_named_entropy_hits(scan);
        for (const Hit& h : scan.hits) add(rel, h.line, h.rule, h.excerpt, h.valueSha256);
    }
    std::sort(out.findings.begin(), out.findings.end(), [](const SecretFinding& a, const SecretFinding& b) {
        return std::tie(a.file, a.line, a.rule) < std::tie(b.file, b.line, b.rule);
    });
    return out;
}

std::string secret_scan_release_error(const SecretScanResult& r) {
    if (r.secrets() == 0) return {};
    std::string message = "export: --release stops because the export would ship " + std::to_string(r.secrets()) +
                          " secret" + (r.secrets() == 1 ? "" : "s") + " (nothing was written):";
    std::size_t shown = 0;
    for (const SecretFinding& f : r.findings) {
        if (!f.is_secret()) continue;
        if (++shown > 10) {
            message += "\n  ... and " + std::to_string(r.secrets() - 10) + " more (project.validate lists them all)";
            break;
        }
        message += "\n  " + f.message();
    }
    return message;
}

std::vector<std::string> secret_scan_warnings(const SecretScanResult& r) {
    std::vector<std::string> out;
    for (const std::string& dir : r.earlierExports)
        out.push_back("The folder '" + dir +
                      "' holds an earlier export (it has a .factoria-export file), so it is not packed into this one. "
                      "Delete it, or move it out of the project, to silence this warning.");
    std::size_t shown = 0;
    for (const SecretFinding& f : r.findings) {
        if (++shown > 20) {
            out.push_back("... and " + std::to_string(r.findings.size() - 20) +
                          " more findings of the scan for secrets and source art (the report lists all)");
            break;
        }
        out.push_back((f.is_secret() ? "Secret in the export: " : "Source file in the export: ") + f.message());
    }
    if (!r.unreadable.empty()) {
        std::string m = "These files could not be opened: not scanned for secrets:";
        for (std::size_t i = 0; i < r.unreadable.size() && i < 5; ++i) m += " " + r.unreadable[i];
        if (r.unreadable.size() > 5) m += " and " + std::to_string(r.unreadable.size() - 5) + " more";
        out.push_back(m + ". Check that they are readable, or leave them out with export.exclude");
    }
    if (r.truncated) {
        std::string m = "The scan for secrets stopped at a cap (32 MiB of text in all, 200 findings of a kind)";
        if (!r.notFullyScanned.empty()) {
            m += ": these files were not read to the end:";
            for (std::size_t i = 0; i < r.notFullyScanned.size() && i < 5; ++i) m += " " + r.notFullyScanned[i];
            if (r.notFullyScanned.size() > 5) m += " and " + std::to_string(r.notFullyScanned.size() - 5) + " more";
        }
        out.push_back(m + ". A secret in them would not be found: leave large text files out with export.exclude");
    }
    return out;
}

}  // namespace fa
