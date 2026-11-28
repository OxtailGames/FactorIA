#include "fa/tooling/release_keys.h"

#include <array>
#include <cctype>
#include <set>
#include <string>
#include <string_view>
#include <utility>

namespace fa {

namespace {

// The keys. The private half of release-1 is the GitHub secret FA_RELEASE_SIGNING_KEY; the private half of release-2 is
// held offline by the maintainers (docs/design/BUILDING_RELEASE.md, "Signing the release checksums"). The test of
// tools/common/tests/release_keys_test.cpp checks every id against its key and that docs/GETTING_STARTED.md prints the
// current key.
constexpr std::array<ReleaseKeyInfo, 2> kKeys = {{
    {"release-1", "current", "d443b5fd7c2899e51526fcc4d8bc4374186d1517a82feecd04a1fe733d0fe06e", "f2c47a90b888d83f"},
    {"release-2", "next", "43580efeb9f6b532b3abf52a361e2ca81f7513523636f39259d6aae9934be43d", "cd4dd5207c33b706"},
}};

std::array<crypto::Ed25519PublicKey, kKeys.size()> parse_keys() {
    std::array<crypto::Ed25519PublicKey, kKeys.size()> out{};
    for (std::size_t i = 0; i < kKeys.size(); ++i) {
        auto k = crypto::public_key_from_hex(kKeys[i].publicKeyHex);
        if (k.ok()) out[i] = *k;  // an unparsable constant stays all zero: a small-order key, which verifies nothing
    }
    return out;
}

constexpr std::size_t kMaxSumsLines = 4096;
constexpr std::size_t kMaxSumsBytes = std::size_t(1) << 20;

bool is_hex(char c) { return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F'); }

std::string lower_ascii(std::string_view s) {
    std::string out(s);
    for (char& c : out)
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
    return out;
}

// Empty when `name` is fine, else what is wrong with it.
std::string name_problem(std::string_view name) {
    if (name.empty()) return "the file name is empty";
    if (name.front() == ' ' || name.back() == ' ') return "the file name starts or ends with a space";
    if (name == "." || name == ".." || name.find("..") != std::string_view::npos) return "the file name contains '..'";
    for (char c : name) {
        const unsigned char u = static_cast<unsigned char>(c);
        if (c == '/' || c == '\\') return "the file name has a folder in it ('/' or '\\')";
        if (c == ':') return "the file name contains ':'";
        if (u < 0x20 || u == 0x7f) return "the file name contains a control character";
    }
    return {};
}

Error line_error(std::size_t line, const std::string& what) {
    return Error{
        "SHA256SUMS line " + std::to_string(line) + ": " + what + ".",
        "A release's list has one `<64 hex characters>  <file name>` line per file (two spaces, the `sha256sum` "
        "format). Download SHA256SUMS and SHA256SUMS.sig again; if it is still wrong, do not install from this "
        "release."};
}

}  // namespace

std::span<const ReleaseKeyInfo> release_key_infos() { return kKeys; }

std::span<const crypto::Ed25519PublicKey> release_public_keys() {
    static const auto keys = parse_keys();
    return keys;
}

Result<std::map<std::string, std::string>> parse_sha256sums(std::string_view text) {
    if (text.size() > kMaxSumsBytes)
        return Error{"SHA256SUMS is " + std::to_string(text.size()) + " bytes, more than the " +
                         std::to_string(kMaxSumsBytes) + " a list of release files can be.",
                     "Download SHA256SUMS again."};
    std::map<std::string, std::string> out;
    std::set<std::string> seenLower;
    std::size_t line = 0;
    std::size_t pos = 0;
    while (pos < text.size()) {
        std::size_t nl = text.find('\n', pos);
        const bool last = nl == std::string_view::npos;
        if (last) nl = text.size();
        const std::string_view row = text.substr(pos, nl - pos);
        pos = nl + 1;
        ++line;
        if (line > kMaxSumsLines)
            return Error{"SHA256SUMS has more than " + std::to_string(kMaxSumsLines) + " lines.",
                         "Download SHA256SUMS again."};
        if (row.empty()) return line_error(line, "the line is blank");
        if (row.find('\r') != std::string_view::npos)
            return line_error(line, "the line has a carriage return (the file was saved with Windows line ends)");
        if (row.size() < 64 + 2 + 1) return line_error(line, "the line is too short for a SHA-256 and a file name");
        for (std::size_t i = 0; i < 64; ++i)
            if (!is_hex(row[i]))
                return line_error(line, "the first 64 characters are not a SHA-256 in hex (character " +
                                            std::to_string(i + 1) + " is not 0-9 or a-f)");
        if (row[64] != ' ' || row[65] != ' ')
            return line_error(line,
                              "the SHA-256 is not followed by exactly two spaces (a '*' binary mark is not used)");
        const std::string name(row.substr(66));
        if (const std::string problem = name_problem(name); !problem.empty()) return line_error(line, problem);
        if (!seenLower.insert(lower_ascii(name)).second)
            return line_error(line, "'" + name + "' is listed twice (names are compared without regard to case)");
        out.emplace(name, lower_ascii(row.substr(0, 64)));
    }
    if (out.empty()) return Error{"SHA256SUMS is empty.", "Download SHA256SUMS again."};
    return out;
}

Result<ReleaseManifest> verify_release_manifest_with(std::span<const crypto::Ed25519PublicKey> keys,
                                                     crypto::ByteView sumsBytes, crypto::ByteView sigBytes) {
    // The signature first: nothing of a list that is not signed is read.
    auto signer = crypto::verify_detached(keys, sumsBytes, sigBytes);
    if (!signer)
        return Error{
            "The release's checksum list (SHA256SUMS) is not signed by a FactorIA release key: " +
                signer.error().message,
            "Do not install from this download. " + signer.error().hint + (signer.error().hint.empty() ? "" : " ") +
                "If the message says that none of the trusted keys has the signature's id, this FactorIA is older than "
                "the key that signed the release: install the newest FactorIA from the website by hand."};
    auto sums = parse_sha256sums(std::string_view(reinterpret_cast<const char*>(sumsBytes.data()), sumsBytes.size()));
    if (!sums) return Error{sums.error().message, sums.error().hint};
    ReleaseManifest m;
    m.sha256 = std::move(*sums);
    const crypto::KeyId id = crypto::key_id_of(keys[*signer]);
    m.keyId = crypto::hex_encode(id);
    if (keys.data() == release_public_keys().data()) m.keyName = std::string(kKeys[*signer].name);
    return m;
}

Result<ReleaseManifest> verify_release_manifest(crypto::ByteView sumsBytes, crypto::ByteView sigBytes) {
    return verify_release_manifest_with(release_public_keys(), sumsBytes, sigBytes);
}

Result<void> check_release_digest(const ReleaseManifest& manifest, std::string_view name, std::string_view sha256Hex) {
    const auto it = manifest.sha256.find(std::string(name));
    if (it == manifest.sha256.end())
        return Error{"The release's signed list has no entry for '" + std::string(name) + "'.",
                     "A file the release did not sign is never installed. This release may be damaged or incomplete: "
                     "check the Releases page, or install by hand."};
    if (sha256Hex != it->second)
        return Error{"'" + std::string(name) + "' does not match the signed list: its SHA-256 is " +
                         std::string(sha256Hex) + " and the list says " + it->second + ".",
                     "The download is damaged or was replaced. Download it again; do not install this copy."};
    return {};
}

Result<void> check_release_file(const ReleaseManifest& manifest, std::string_view name, crypto::ByteView bytes) {
    return check_release_digest(manifest, name, crypto::hex_encode(crypto::sha256(bytes)));
}

bool parse_release_version(std::string_view text, int out[3]) {
    if (!text.empty() && text.front() == 'v') text.remove_prefix(1);
    std::size_t pos = 0;
    for (int part = 0; part < 3; ++part) {
        if (part > 0) {
            if (pos >= text.size() || text[pos] != '.') return false;
            ++pos;
        }
        const std::size_t start = pos;
        long value = 0;
        while (pos < text.size() && text[pos] >= '0' && text[pos] <= '9' && pos - start < 6) {
            value = value * 10 + (text[pos] - '0');
            ++pos;
        }
        if (pos == start) return false;
        if (pos < text.size() && text[pos] >= '0' && text[pos] <= '9') return false;  // more than 6 digits
        out[part] = static_cast<int>(value);
    }
    return pos == text.size();
}

ReleaseEra release_era(std::string_view tag) {
    int v[3] = {0, 0, 0};
    if (!parse_release_version(tag, v)) return ReleaseEra::Unknown;
    if (v[0] == 0 && v[1] < 40) return ReleaseEra::Unsigned;
    return ReleaseEra::Signed;
}

std::string https_host_of(std::string_view url) {
    constexpr std::string_view kScheme = "https://";
    if (url.size() <= kScheme.size()) return {};
    for (std::size_t i = 0; i < kScheme.size(); ++i)
        if (std::tolower(static_cast<unsigned char>(url[i])) != kScheme[i]) return {};
    std::string_view rest = url.substr(kScheme.size());
    std::string_view authority = rest.substr(0, rest.find_first_of("/?#"));
    if (authority.find('@') != std::string_view::npos || authority.find('\\') != std::string_view::npos) return {};
    if (const std::size_t colon = authority.find(':'); colon != std::string_view::npos) {
        if (authority.substr(colon) != ":443") return {};
        authority = authority.substr(0, colon);
    }
    std::string host(authority);
    for (char& c : host) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return host;
}

bool release_download_host_allowed(std::string_view url) {
    const std::string host = https_host_of(url);
    return host == "github.com" || host == "objects.githubusercontent.com" ||
           host == "release-assets.githubusercontent.com";
}

Result<std::string> check_release_version(const ReleaseManifest& manifest, crypto::ByteView bytes,
                                          std::string_view expectedTag) {
    if (bytes.size() > kMaxReleaseVersionBytes)
        return Error{std::string(kReleaseVersionFile) + " is " + std::to_string(bytes.size()) +
                         " bytes; it holds one tag.",
                     "The release was altered. Do not install from it."};
    if (auto ok = check_release_file(manifest, kReleaseVersionFile, bytes); !ok)
        return Error{ok.error().message, ok.error().hint};
    std::string text(reinterpret_cast<const char*>(bytes.data()), bytes.size());
    while (!text.empty() && (text.back() == '\n' || text.back() == '\r' || text.back() == ' ')) text.pop_back();
    if (text != expectedTag)
        return Error{"The release's signed " + std::string(kReleaseVersionFile) + " says '" + text +
                         "' but the download was asked for '" + std::string(expectedTag) + "'.",
                     "Files of another release were served under this tag (a rollback or a replay). Do not install "
                     "from this download."};
    return text;
}

}  // namespace fa
