#include "fa/core/pack.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <limits>
#include <map>
#include <mutex>
#include <new>
#include <system_error>
#include <unordered_map>
#include <unordered_set>

#include "compress_internal.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fs_internal.h"
#include "direct_storage/pack_direct_storage.h"
#include "pack_file.h"

namespace stdfs = std::filesystem;

namespace fa {
namespace {

constexpr char kHeaderMagic[8] = {'F', 'A', 'P', 'A', 'C', 'K', '\r', '\n'};
constexpr char kFooterMagic[8] = {'F', 'A', 'P', 'K', 'E', 'N', 'D', '!'};
constexpr std::uint64_t kHeaderSize = 16;
constexpr std::uint64_t kFooterSize = 24;
constexpr std::uint32_t kRawBit = 0x80000000u;  // block table: the block is stored as it is
constexpr std::uint32_t kMinBlockSize = 4096, kMaxBlockSize = 64u << 20;

void put_u16(std::vector<std::uint8_t>& out, std::uint16_t v) {
    out.push_back(std::uint8_t(v & 0xff));
    out.push_back(std::uint8_t(v >> 8));
}
void put_u32(std::vector<std::uint8_t>& out, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}
void put_u64(std::vector<std::uint8_t>& out, std::uint64_t v) {
    for (int i = 0; i < 8; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}
std::uint64_t get_le(const std::uint8_t* p, int bytes) {
    std::uint64_t v = 0;
    for (int i = 0; i < bytes; ++i) v |= std::uint64_t(p[i]) << (8 * i);
    return v;
}

// ---- XXH32 (the xxHash 32-bit algorithm, seed 0): the checksum of each block and of the index -----------------------
constexpr std::uint32_t kP1 = 2654435761u, kP2 = 2246822519u, kP3 = 3266489917u, kP4 = 668265263u, kP5 = 374761393u;
inline std::uint32_t rotl32(std::uint32_t x, int r) { return (x << r) | (x >> (32 - r)); }
inline std::uint32_t read32(const std::uint8_t* p) { return std::uint32_t(get_le(p, 4)); }
inline std::uint32_t xxh_round(std::uint32_t acc, std::uint32_t input) { return rotl32(acc + input * kP2, 13) * kP1; }

std::uint32_t xxh32(const std::uint8_t* p, std::size_t len) {
    const std::uint8_t* const end = p + len;
    std::uint32_t h;
    if (len >= 16) {
        const std::uint8_t* const limit = end - 16;
        std::uint32_t v1 = kP1 + kP2, v2 = kP2, v3 = 0, v4 = 0u - kP1;
        do {
            v1 = xxh_round(v1, read32(p));
            v2 = xxh_round(v2, read32(p + 4));
            v3 = xxh_round(v3, read32(p + 8));
            v4 = xxh_round(v4, read32(p + 12));
            p += 16;
        } while (p <= limit);
        h = rotl32(v1, 1) + rotl32(v2, 7) + rotl32(v3, 12) + rotl32(v4, 18);
    } else {
        h = kP5;
    }
    h += std::uint32_t(len);
    for (; end - p >= 4; p += 4) h = rotl32(h + read32(p) * kP3, 17) * kP4;
    for (; p < end; ++p) h = rotl32(h + std::uint32_t(*p) * kP5, 11) * kP1;
    h ^= h >> 15;
    h *= kP2;
    h ^= h >> 13;
    h *= kP3;
    h ^= h >> 16;
    return h;
}

std::string quoted(const stdfs::path& p) { return "'" + fs::path_to_utf8(p) + "'"; }

// FA_PACK_MAP=0 (or false / off / no) makes every pack this process opens read without a mapping.
bool env_allows_map() {
    const char* v = std::getenv("FA_PACK_MAP");
    if (!v || !*v) return true;
    const std::string s = to_lower(v);
    return !(s == "0" || s == "false" || s == "off" || s == "no");
}

std::string hex_flags(std::uint32_t v) {
    char buf[16];
    std::snprintf(buf, sizeof buf, "%x", v);
    return buf;
}
const char* const kAgain = "Export the game again with this FactorIA version (`factoria export --release`).";

// ---- Format 3 (encryption and signature), shared by the writer and the reader ----------------------------------
constexpr std::size_t kSaltSize = 16, kKeyCheckSize = 8, kSaltAt = 16, kKeyCheckAt = 32;
constexpr std::size_t kSealOverhead = crypto::kTagSize;  // a sealed block is this much larger than what it holds
constexpr std::size_t kShaSize = crypto::kDigestSize;
constexpr std::uint8_t kDomainBlock = 0, kDomainIndex = 1;
constexpr const char kSignDomain[] = "FactorIA pack signature v3\n";
const char* const kInstallAgain =
    "Install the game again (or verify its files in the store you got it from). If this comes back, the drive or the "
    "download is damaged.";

struct KeyGuard {  // a key on the stack, wiped when it goes away
    crypto::Key key{};
    KeyGuard() = default;
    KeyGuard(const KeyGuard&) = delete;
    KeyGuard& operator=(const KeyGuard&) = delete;
    ~KeyGuard() { crypto::secure_zero(key); }
};

// The key of one pack: HKDF-SHA256(project key, the header's salt, "FactorIA pack data key v3").
Result<crypto::Key> derive_data_key(const crypto::Key& projectKey, crypto::ByteView salt) {
    auto okm = crypto::hkdf_sha256(projectKey, salt, crypto::as_bytes("FactorIA pack data key v3"), crypto::kKeySize);
    if (!okm.ok()) return okm.error();
    crypto::Key key;
    std::copy(okm.value().begin(), okm.value().end(), key.begin());
    crypto::secure_zero(okm.value().data(), okm.value().size());
    return key;
}

// What the header holds so a wrong key is told from a damaged pack: salt-free, so a changed salt is not "a wrong key".
// A failed derivation is an error for the caller to report (never all zeros: a zero check would match another zero
// check).
Result<std::array<std::uint8_t, kKeyCheckSize>> key_check_of(const crypto::Key& projectKey) {
    auto okm = crypto::hkdf_sha256(projectKey, {}, crypto::as_bytes("FactorIA pack key check"), kKeyCheckSize);
    if (!okm.ok()) return okm.error();
    if (okm.value().size() != kKeyCheckSize)
        return make_error("Cannot derive the pack's key check: the key derivation returned " +
                              std::to_string(okm.value().size()) + " bytes instead of " + std::to_string(kKeyCheckSize),
                          "This is a bug in the engine; report it.");
    std::array<std::uint8_t, kKeyCheckSize> out{};
    std::copy(okm.value().begin(), okm.value().end(), out.begin());
    return out;
}

crypto::Nonce make_nonce(std::uint8_t domain, std::uint64_t counter) {
    crypto::Nonce n{};
    n[0] = domain;
    for (int i = 0; i < 8; ++i) n[4 + std::size_t(i)] = std::uint8_t(counter >> (8 * i));
    return n;
}

std::vector<std::uint8_t> block_aad(std::span<const std::uint8_t> header, std::uint32_t blockIndex, bool raw) {
    std::vector<std::uint8_t> aad(header.begin(), header.end());
    aad.push_back('B');
    put_u32(aad, blockIndex);
    aad.push_back(raw ? 1 : 0);
    return aad;
}

std::vector<std::uint8_t> index_aad(std::span<const std::uint8_t> header) {
    std::vector<std::uint8_t> aad(header.begin(), header.end());
    aad.push_back('I');
    return aad;
}

// What the signature covers: a domain string, the header, the index offset, the index bytes as stored.
std::vector<std::uint8_t> signed_message(std::span<const std::uint8_t> header, std::uint64_t indexOffset,
                                         std::span<const std::uint8_t> indexStored) {
    std::vector<std::uint8_t> m(kSignDomain, kSignDomain + sizeof kSignDomain - 1);
    m.insert(m.end(), header.begin(), header.end());
    put_u64(m, indexOffset);
    m.insert(m.end(), indexStored.begin(), indexStored.end());
    return m;
}

Error pack_problem(const char* text, const std::string& name, const std::string& detail, std::string hint) {
    return make_error(std::string(text) + " (" + name + ": " + detail + ")", std::move(hint));
}
Error tampered_pack(const std::string& name, const std::string& detail) {
    return pack_problem(kPackTamperedText, name, detail, kInstallAgain);
}

}  // namespace

PackErrorKind pack_error_kind(const Error& error) {
    const auto starts = [&](const char* text) { return error.message.rfind(text, 0) == 0; };
    if (starts(kPackTamperedText)) return PackErrorKind::Tampered;
    if (starts(kPackKeyMissingText)) return PackErrorKind::KeyMissing;
    if (starts(kPackWrongKeyText) || starts(kPackNotEncryptedText)) return PackErrorKind::WrongKey;
    if (starts(kPackNotSignedText)) return PackErrorKind::NotSigned;
    if (starts(kPackUntrustedText)) return PackErrorKind::UntrustedSigner;
    return PackErrorKind::Other;
}

std::uint32_t pack_checksum(std::span<const std::uint8_t> data) { return xxh32(data.data(), data.size()); }

Codec pack_default_codec(std::string_view path, std::span<const std::uint8_t> head) {
    const std::string ext = fs::extension(path);
    static const std::unordered_set<std::string> stored = {".png",  ".jpg",   ".jpeg", ".webp",  ".gif",  ".avif",
                                                           ".heic", ".basis", ".ogg",  ".oga",   ".opus", ".mp3",
                                                           ".qoa",  ".flac",  ".m4a",  ".aac",   ".mp4",  ".m4v",
                                                           ".webm", ".mov",   ".woff", ".woff2", ".zip",  ".gz",
                                                           ".zst",  ".lz4",   ".7z",   ".xz",    ".bz2",  ".pak",
                                                           ".hdr",  ".exr"};  // a .hdr is run-length coded, an .exr usually compressed
    static const std::unordered_set<std::string> zstd = {".ttf",   ".otf", ".ttc",  ".txt",  ".md",   ".csv",  ".tsv",
                                                         ".xml",   ".svg", ".html", ".htm",  ".glsl", ".wgsl", ".hlsl",
                                                         ".metal", ".po",  ".pot",  ".yaml", ".yml",  ".ini",  ".fnt"};
    if (ext == ".ktx2") {
        // The header's supercompressionScheme (u32 at byte 44): 0 = the mip levels are raw texels, which compress.
        if (head.size() >= 48 && get_le(head.data() + 44, 4) == 0) return Codec::Lz4;
        return Codec::Store;
    }
    if (stored.count(ext)) return Codec::Store;
    if (zstd.count(ext)) return Codec::Zstd;
    return Codec::Lz4;  // JSON, scenes, scripts and bytecode, meshes, raw images and sounds, anything else
}

// ================================================================== PackWriter

Result<void> PackWriter::check_path(const std::string& path) const {
    auto n = fs::normalize_checked(path);
    if (!n.ok()) return n.error();
    if (path.empty() || n.value() != path || fs::is_absolute(path) || path.size() > 0xffff)
        return make_error(
            "Cannot pack '" + path + "': pack paths are normalized and project-relative",
            "Use forward slashes and no '.', '..' or leading '/', e.g. 'assets/hero.png' (at most 65535 bytes).");
    return {};
}

Result<void> PackWriter::add_bytes(std::string path, std::vector<std::uint8_t> data, std::optional<Codec> codec) {
    if (auto ok = check_path(path); !ok.ok()) return ok;
    Item item;
    item.codec = codec ? *codec : choose_codec(pack_default_codec(path, data));
    item.size = data.size();
    item.path = std::move(path);
    item.bytes = std::move(data);
    items_.push_back(std::move(item));
    return {};
}

Result<void> PackWriter::add_file(std::string path, stdfs::path source, std::optional<Codec> codec) {
    if (auto ok = check_path(path); !ok.ok()) return ok;
    std::error_code ec;
    const auto size = stdfs::file_size(fs::os_path(source), ec);
    if (ec)
        return make_error("Cannot pack '" + path + "': cannot read the size of " + quoted(source) + ": " + ec.message(),
                          "Check that the file exists and can be read.");
    Item item;
    if (codec) {
        item.codec = *codec;
    } else {
        std::vector<std::uint8_t> head(48);
        std::size_t got = 0;
        {
            fs::ReadStream in(fs::os_path(source), std::ios::binary);
            if (in) {
                in.read(reinterpret_cast<char*>(head.data()), std::streamsize(head.size()));
                got = std::size_t(in.gcount());
            }
        }
        head.resize(got);
        item.codec = choose_codec(pack_default_codec(path, head));
    }
    item.size = size;
    item.path = std::move(path);
    item.source = std::move(source);
    items_.push_back(std::move(item));
    return {};
}

void PackWriter::set_order(std::vector<std::string> paths) { order_ = std::move(paths); }

void PackWriter::set_encryption(const crypto::Key& key) {
    clear_encryption();
    key_ = key;
}

void PackWriter::clear_encryption() {
    if (key_) crypto::secure_zero(*key_);
    key_.reset();
}

PackWriter::~PackWriter() { clear_encryption(); }

Result<PackStats> PackWriter::write(const stdfs::path& out) const {
    std::vector<const Item*> sorted;
    sorted.reserve(items_.size());
    for (const Item& item : items_) sorted.push_back(&item);
    std::sort(sorted.begin(), sorted.end(), [](const Item* a, const Item* b) { return a->path < b->path; });
    for (std::size_t i = 1; i < sorted.size(); ++i)
        if (sorted[i]->path == sorted[i - 1]->path)
            return make_error("Cannot write the pack: '" + sorted[i]->path + "' was added twice",
                              "Each path can be in a pack once; add the file under one name.");
    if (sorted.size() > 0xffffffffu)
        return make_error("Cannot write the pack: " + std::to_string(sorted.size()) +
                              " files are more than a pack holds",
                          "A pack holds at most 4294967295 files.");

    // The data order: set_order's paths first, then the rest by path.
    PackStats stats;
    std::vector<const Item*> dataOrder;
    dataOrder.reserve(sorted.size());
    {
        std::unordered_map<std::string_view, const Item*> byPath;
        for (const Item* item : sorted) byPath.emplace(item->path, item);
        std::unordered_set<const Item*> placed;
        for (const std::string& p : order_) {
            auto it = byPath.find(p);
            if (it != byPath.end() && placed.insert(it->second).second) dataOrder.push_back(it->second);
        }
        stats.orderedFiles = dataOrder.size();
        for (const Item* item : sorted)
            if (!placed.count(item)) dataOrder.push_back(item);
    }

    // Format 3 (encryption and/or signature): the header carries the salt and the key check; a plain pack stays
    // format 2.
    const bool encrypted = key_.has_value(), signing = bool(sign_), v3 = encrypted || signing;
    if (flags_ & (kPackFlagEncrypted | kPackFlagSigned))
        return make_error("Cannot write the pack: set_flags was given the encrypted or signed bit",
                          "Call PackWriter::set_encryption(key) and PackWriter::set_signer(sign) instead.");
    const std::uint32_t flags = flags_ | (encrypted ? kPackFlagEncrypted : 0u) | (signing ? kPackFlagSigned : 0u);
    KeyGuard dataKey;  // the key of this pack, wiped when write() returns
    std::vector<std::uint8_t> header(kHeaderMagic, kHeaderMagic + 8);
    put_u32(header, v3 ? kPackFormatVersion3 : kPackFormatVersion);
    put_u32(header, flags);
    if (v3) {
        std::array<std::uint8_t, kSaltSize> salt{};
        std::array<std::uint8_t, kKeyCheckSize> check{};
        if (encrypted) {
            if (auto r = crypto::random_bytes(salt); !r.ok()) return r.error();
            auto derived = derive_data_key(*key_, salt);
            if (!derived.ok()) return derived.error();
            dataKey.key = derived.value();
            crypto::secure_zero(derived.value());
            auto keyCheck = key_check_of(*key_);
            if (!keyCheck.ok()) return keyCheck.error();
            check = keyCheck.value();
        }
        header.insert(header.end(), salt.begin(), salt.end());
        header.insert(header.end(), check.begin(), check.end());
    }
    // The table index of each file's first block (the nonce and the AAD of a sealed block name it): blocks per file are
    // known from its size, so this is the same numbering the index gets below.
    std::unordered_map<const Item*, std::uint64_t> firstBlockOf;
    {
        std::uint64_t next = 0;
        for (const Item* item : sorted) {
            firstBlockOf.emplace(item, next);
            next += item->size / kPackBlockSize + (item->size % kPackBlockSize != 0 ? 1 : 0);
        }
        if (next > 0xffffffffu)
            return make_error("Cannot write the pack: it would have more than 4294967295 blocks",
                              "Split the game's data.");
    }

    stdfs::path tmp = out;
    tmp += ".tmp";
    const stdfs::path osTmp = fs::os_path(tmp);
    std::error_code ec;
    std::ofstream file(osTmp, std::ios::binary | std::ios::trunc);
    if (!file) return make_error("Cannot create " + quoted(tmp), "Check that the folder exists and can be written to.");
    auto fail = [&](std::string message, std::string hint) -> Result<PackStats> {
        file.close();
        std::error_code rec;
        stdfs::remove(osTmp, rec);
        return make_error(std::move(message), std::move(hint));
    };
    std::uint64_t position = 0;
    auto put = [&](const void* data, std::uint64_t size) {
        file.write(static_cast<const char*>(data), std::streamsize(size));
        position += size;
    };

    put(header.data(), header.size());
    stats.encrypted = encrypted;
    stats.isSigned = signing;

    struct Written {
        Codec codec = Codec::Store;
        std::uint64_t offset = 0, stored = 0;
        std::vector<std::uint32_t> blockStored, blockChecksum;  // stored size (with kRawBit), checksum
        std::vector<crypto::Digest> blockSha;                   // signed pack: SHA-256 of the stored bytes
    };
    std::unordered_map<const Item*, Written> written;
    written.reserve(sorted.size());
    std::vector<std::uint8_t> raw(kPackBlockSize);
    const int level = level_;
    for (const Item* item : dataOrder) {
        Written w;
        w.offset = position;
        fs::ReadStream in;
        if (!item->source.empty()) {
            in.open(fs::os_path(item->source), std::ios::binary);
            if (!in)
                return fail("Cannot pack '" + item->path + "': cannot open " + quoted(item->source),
                            "Check that the file can be read.");
        }
        bool anyCompressed = false;
        std::uint64_t done = 0, keptRaw = 0;
        while (done < item->size) {
            const std::size_t want = std::size_t(std::min<std::uint64_t>(kPackBlockSize, item->size - done));
            const std::uint8_t* block = nullptr;
            if (item->source.empty()) {
                block = item->bytes.data() + done;
            } else {
                in.read(reinterpret_cast<char*>(raw.data()), std::streamsize(want));
                if (std::size_t(in.gcount()) != want)
                    return fail("Cannot pack '" + item->path + "': " + quoted(item->source) +
                                    " changed while the pack was written (" + std::to_string(item->size) +
                                    " bytes expected, " + std::to_string(done + std::uint64_t(in.gcount())) + " read)",
                                "Do not edit the game's files during an export; export again.");
                block = raw.data();
            }
            const std::span<const std::uint8_t> rawSpan(block, want);
            std::vector<std::uint8_t> packed;
            bool keep = false;
            if (item->codec != Codec::Store) {
                auto c = compress(rawSpan, CompressOptions{item->codec, level});
                if (!c.ok()) {
                    if (stats.compressErrors++ == 0) stats.firstCompressError = c.error().to_string();
                } else if (c.value().size() + std::max<std::size_t>(1, want / 32) <= want) {
                    packed = std::move(c.value());
                    keep = true;
                } else {
                    keptRaw++;
                }
            }
            std::span<const std::uint8_t> storedSpan = keep ? std::span<const std::uint8_t>(packed) : rawSpan;
            std::vector<std::uint8_t> sealed;
            if (encrypted) {  // compress, then seal: the stored block is the ciphertext and its tag
                const auto tableIndex = std::uint32_t(firstBlockOf[item] + done / kPackBlockSize);
                auto s = crypto::aead_seal(dataKey.key, make_nonce(kDomainBlock, tableIndex),
                                           block_aad(header, tableIndex, !keep), storedSpan);
                if (!s.ok()) return fail("Cannot encrypt '" + item->path + "': " + s.error().message, s.error().hint);
                sealed = std::move(s.value());
                storedSpan = sealed;
            }
            put(storedSpan.data(), storedSpan.size());
            w.blockStored.push_back(std::uint32_t(storedSpan.size()) | (keep ? 0u : kRawBit));
            w.blockChecksum.push_back(signing ? 0u : xxh32(storedSpan.data(), storedSpan.size()));
            if (signing) w.blockSha.push_back(crypto::sha256(storedSpan));
            w.stored += storedSpan.size();
            anyCompressed = anyCompressed || keep;
            done += want;
            if (!file) return fail("Cannot write " + quoted(tmp), "Is the disk full?");
        }
        if (!item->source.empty() && in.peek() != std::char_traits<char>::eof())
            return fail("Cannot pack '" + item->path + "': " + quoted(item->source) +
                            " grew while the pack was written",
                        "Do not edit the game's files during an export; export again.");
        // Not one block saved enough: the file is recorded as stored (a reader then never runs the decoder for it).
        w.codec = anyCompressed ? item->codec : Codec::Store;
        if (anyCompressed) stats.blocksKeptRaw += keptRaw;
        PackCodecStats& cs = stats.codecs[std::size_t(w.codec)];
        cs.files++;
        cs.bytes += item->size;
        cs.storedBytes += w.stored;
        stats.files++;
        stats.bytes += item->size;
        stats.storedBytes += w.stored;
        written.emplace(item, std::move(w));
    }

    // The index: files by path, then the block table in the same order, then the index's own checksum.
    const std::uint64_t indexOffset = position;
    std::vector<std::uint8_t> index;
    std::uint64_t blockCount = 0;
    for (const Item* item : sorted) blockCount += written[item].blockStored.size();
    if (blockCount > 0xffffffffu)
        return fail("Cannot write the pack: it would have more than 4294967295 blocks", "Split the game's data.");
    put_u32(index, std::uint32_t(sorted.size()));
    put_u32(index, kPackBlockSize);
    put_u32(index, std::uint32_t(blockCount));
    std::uint32_t firstBlock = 0;
    for (const Item* item : sorted) {
        const Written& w = written[item];
        put_u16(index, std::uint16_t(item->path.size()));
        index.insert(index.end(), item->path.begin(), item->path.end());
        index.push_back(std::uint8_t(w.codec));
        put_u64(index, item->size);
        put_u64(index, w.offset);
        put_u64(index, w.stored);
        put_u32(index, firstBlock);
        firstBlock += std::uint32_t(w.blockStored.size());
    }
    for (const Item* item : sorted) {
        const Written& w = written[item];
        for (std::size_t b = 0; b < w.blockStored.size(); ++b) {
            put_u32(index, w.blockStored[b]);
            if (signing)
                index.insert(index.end(), w.blockSha[b].begin(), w.blockSha[b].end());
            else
                put_u32(index, w.blockChecksum[b]);
        }
    }
    if (!v3) put_u32(index, xxh32(index.data(), index.size()));  // format 3: the tag or the signature covers the index
    if (encrypted) {
        auto s = crypto::aead_seal(dataKey.key, make_nonce(kDomainIndex, 0), index_aad(header), index);
        if (!s.ok()) return fail("Cannot encrypt the index: " + s.error().message, s.error().hint);
        index = std::move(s.value());
    }
    put(index.data(), index.size());
    if (signing) {
        auto signature = sign_(signed_message(header, indexOffset, index));
        if (!signature.ok()) return fail("Cannot sign the pack: " + signature.error().message, signature.error().hint);
        if (signature.value().size() != crypto::kSignatureFileSize ||
            !crypto::parse_signature_file(signature.value()).ok())
            return fail("Cannot sign the pack: the signer returned " + std::to_string(signature.value().size()) +
                            " bytes that are not a signature file",
                        "A signer returns crypto::encode_signature_file(keyId, signature): 78 bytes.");
        put(signature.value().data(), signature.value().size());
    }
    std::vector<std::uint8_t> footer;
    put_u64(footer, indexOffset);
    put_u64(footer, index.size());
    footer.insert(footer.end(), kFooterMagic, kFooterMagic + 8);
    put(footer.data(), footer.size());
    file.close();
    if (!file) return fail("Cannot write " + quoted(tmp), "Is the disk full?");
    stats.packBytes = position;
    // The readers refuse a file bigger than this pack may hold (pack_max_file_size): never write one.
    for (const Item* item : sorted)
        if (item->size > pack_max_file_size(position))
            return fail(
                "Cannot pack '" + item->path + "': its " + std::to_string(item->size) +
                    " bytes compress to so little that a pack of " + std::to_string(position) +
                    " bytes may not hold it (a file may be at most 64 times its pack's size, or 256 MiB)",
                "Store that file as it is: give its extension the codec \"store\" in factoria.json, export.pack.codecs "
                "(docs/EXPORTING.md).");

    fs::replace_file(osTmp, fs::os_path(out), ec);
    bool held = ec && fs::is_sharing_violation(ec) && ec != std::errc::permission_denied;  // the emulation's code
#ifdef _WIN32
    // MoveFileExW refuses a target another program has open (mapped or not) with ERROR_ACCESS_DENIED, the same code as
    // for a file this process may not write: an exclusive open of the target tells them apart.
    if (ec && !held && ec == std::errc::permission_denied) held = fs::detail::open_elsewhere(fs::os_path(out));
#endif
    if (held)
        return fail("Cannot replace " + quoted(out) + ": it is open in another program (" + ec.message() + ")",
                    "A running copy of the game has its pack open (Windows does not let a program replace a file "
                    "another one has "
                    "open). Close the game, and any program that has " +
                        fs::path_to_utf8(out.filename()) + " open, then export again. The old pack was not changed.");
    if (ec)
        return fail("Cannot move the finished pack to " + quoted(out) + ": " + ec.message(),
                    "Is a file of that name open in another program?");
    return stats;
}

// ================================================================== PackReader

// DirectStorage reads of one pack (pack_direct_storage.h). The file is opened on the first gdeflate read, so a game
// that reads none never loads the runtime.
struct PackReader::Direct {
    std::once_flag opened;
    std::shared_ptr<detail::DirectStorageFile> file;  // null: not used (`off` says so)
    std::atomic<bool> off{false};                     // set once: every read of this pack takes the CPU path
    std::atomic<std::uint64_t> blocks{0};             // blocks it read (Counters::directBlocks)
};

PackReader::~PackReader() {
    crypto::secure_zero(dataKey_);
    direct_.reset();  // DirectStorage's handle of the file goes first, so the registry below is right about it too
    if (!inMemory_) detail::pack_unmap(map_, mapSize_, mapping_);  // open_memory's bytes are not a mapping
    detail::pack_close(native_);
    // After the file is let go, as fs::ReadStream does: the registry never says closed while the file is still open.
    if (!registered_.empty())
        fs::detail::unregister_open_file(registered_, /*sharesDelete=*/map_ == nullptr);  // as registered
}

bool PackReader::read_at(std::uint64_t offset, void* dst, std::uint64_t size) const {
    if (size == 0) return true;
    if (map_) {
        if (offset > mapSize_ || size > mapSize_ - offset) return false;
        std::memcpy(dst, map_ + offset, std::size_t(size));
        return true;
    }
    if (offset > length_ || size > length_ - offset) return false;  // a pack in a region reads nothing past its end
    return detail::pack_read_at(native_, base_ + offset, dst, size);
}

Result<std::shared_ptr<const PackReader>> PackReader::open(const stdfs::path& file, const PackOpenOptions& options) {
    const std::string name = quoted(file);
    std::error_code ec;
    const auto fileSize = stdfs::file_size(fs::os_path(file), ec);
    if (ec)
        return make_error("Cannot open the game pack " + name + ": " + ec.message(),
                          "Keep game.pak next to the game's executable (inside the .app on macOS).");
    std::shared_ptr<PackReader> pack(new PackReader());
    pack->file_ = file;
    pack->native_ = detail::pack_open(file);
    if (pack->native_ == -1) return make_error("Cannot open the game pack " + name, "Check that the file can be read.");
    if (const auto t = stdfs::last_write_time(fs::os_path(file), ec); !ec) pack->mtime_ = fs::file_time_ns(t);
    if (pack->mtime_ < 0) pack->mtime_ = 0;
    return finish_open(std::move(pack), name, fileSize, &file, options);
}

Result<std::shared_ptr<const PackReader>> PackReader::open_descriptor(std::intptr_t native, std::uint64_t offset,
                                                                      std::uint64_t length, std::string name,
                                                                      const PackOpenOptions& options) {
    std::shared_ptr<PackReader> pack(new PackReader());
    pack->native_ = native;  // from here the destructor closes it, whatever happens next
    if (native == -1)
        return make_error("Cannot open the game pack '" + name + "': no file to read it from",
                          "Pass the open file the pack lies in.");
    if (offset > std::numeric_limits<std::uint64_t>::max() - length)
        return make_error("Cannot open the game pack '" + name + "': its place in the file is out of range",
                          "Pass the offset and length of the pack inside the file.");
    pack->file_ = fs::path_from_utf8(name);
    pack->region_ = true;
    pack->base_ = offset;
    pack->length_ = length;
    return finish_open(std::move(pack), "'" + name + "'", length, nullptr, options);
}

Result<std::shared_ptr<const PackReader>> PackReader::open_memory(std::vector<std::uint8_t> bytes, std::string name,
                                                                  const PackOpenOptions& options) {
    std::shared_ptr<PackReader> pack(new PackReader());
    pack->file_ = fs::path_from_utf8(name);
    pack->inMemory_ = true;
    pack->memory_ = std::move(bytes);
    pack->map_ = pack->memory_.data();
    pack->mapSize_ = pack->memory_.size();
    const std::uint64_t size = pack->mapSize_;
    return finish_open(std::move(pack), "'" + name + "'", size, nullptr, options);
}

Result<std::shared_ptr<const PackReader>> PackReader::finish_open(std::shared_ptr<PackReader> pack,
                                                                  const std::string& name, std::uint64_t fileSize,
                                                                  const stdfs::path* file,
                                                                  const PackOpenOptions& options) {
    const std::string again = kAgain;
    std::uint8_t header[kPackHeaderSizeV3];
    if (fileSize < kHeaderSize + kFooterSize || !pack->read_at(0, header, kHeaderSize))
        return make_error("The game pack " + name + " is too small to be a pack (" + std::to_string(fileSize) +
                              " bytes)",
                          "It was probably cut short while it was copied or downloaded. " + again);
    if (std::memcmp(header, kHeaderMagic, 8) != 0)
        return make_error("The file " + name +
                              " is not a FactorIA game pack (it does not start with the pack signature)",
                          "Pass the game.pak that `factoria export --release` wrote, or a game folder.");
    const auto version = std::uint32_t(get_le(header + 8, 4));
    if (version < 1 || version > kPackFormatVersion3)
        return make_error("The game pack " + name + " has format version " + std::to_string(version) +
                              "; this FactorIA reads versions 1, 2 and " + std::to_string(kPackFormatVersion3),
                          again);
    pack->version_ = version;
    const bool v3 = version == kPackFormatVersion3;
    if (v3) {
        if (fileSize < kPackHeaderSizeV3 + kFooterSize ||
            !pack->read_at(kHeaderSize, header + kHeaderSize, kPackHeaderSizeV3 - kHeaderSize))
            return make_error("The game pack " + name + " is too small to be a pack (" + std::to_string(fileSize) +
                                  " bytes)",
                              "It was probably cut short while it was copied or downloaded. " + again);
        std::copy(header, header + kPackHeaderSizeV3, pack->header_.begin());
        pack->headerSize_ = kPackHeaderSizeV3;
    }
    if (version >= 2) {  // format 1 had a reserved word that was never read: it stays 0 for us
        const auto flags = std::uint32_t(get_le(header + 12, 4));
        const std::uint32_t known = v3 ? kPackKnownFlags : std::uint32_t(kPackFlagRelease);
        if (flags & ~known)
            return make_error("The game pack " + name + " uses pack flags this FactorIA does not know (0x" +
                                  hex_flags(flags & ~known) + ")",
                              "It was made by a newer FactorIA. Export the game again with this version, or update the "
                              "player.");
        if (v3 && !(flags & (kPackFlagEncrypted | kPackFlagSigned)))
            return make_error("The game pack " + name +
                                  " is damaged (a format 3 pack is encrypted or signed, and its "
                                  "header says neither)",
                              again);
        pack->flags_ = flags;
    }
    const bool encrypted = (pack->flags_ & kPackFlagEncrypted) != 0, signedPack = (pack->flags_ & kPackFlagSigned) != 0;
    const std::uint64_t headerSize = pack->headerSize_;
    const std::uint64_t tail = kFooterSize + (signedPack ? crypto::kSignatureFileSize : 0);
    std::uint8_t footer[kFooterSize];
    if (!pack->read_at(fileSize - kFooterSize, footer, kFooterSize) || std::memcmp(footer + 16, kFooterMagic, 8) != 0)
        return make_error("The game pack " + name + " is incomplete (its end marker is missing)",
                          "It was probably cut short while it was copied or downloaded. " + again);
    if (encrypted && !options.key)
        return pack_problem(
            kPackKeyMissingText, name, "the pack is encrypted",
            "Install the game again if this copy is incomplete. A developer opens it with the project's "
            "key (PackOpenOptions::key).");
    if (options.requireSignature && !signedPack)
        return pack_problem(kPackNotSignedText, name, "this copy of the game only runs signed files",
                            "Install the game again from where you got it. A developer exports it with signing on.");
    if (options.requireEncryption && !encrypted)
        return pack_problem(kPackNotEncryptedText, name, "this copy of the game only runs encrypted files",
                            "Install the game again from where you got it. A developer exports it with encryption on.");
    const std::uint64_t indexOffset = get_le(footer, 8), indexSize = get_le(footer + 8, 8);
    const std::uint64_t minIndex = version == 1 ? 4 : v3 ? (encrypted ? 12 + kSealOverhead : 12) : 16;
    if (fileSize < headerSize + tail || indexOffset < headerSize || indexSize < minIndex ||
        indexOffset > fileSize - tail || indexSize != fileSize - tail - indexOffset)
        return make_error("The game pack " + name + " is damaged (its index is outside the file)", again);
    if (indexSize > std::uint64_t(SIZE_MAX / 2))
        return make_error("The game pack " + name + " has an index too big for this device (" +
                              std::to_string(indexSize) + " bytes)",
                          again);

    std::vector<std::uint8_t> index;
    index.resize(std::size_t(indexSize));
    if (!pack->read_at(indexOffset, index.data(), indexSize))
        return make_error("Cannot read the index of the game pack " + name, "Check that the file can be read.");
    if (signedPack) {
        // The signature covers the header and the index as stored, before anything of it is decrypted or parsed.
        std::uint8_t sig[crypto::kSignatureFileSize];
        if (!pack->read_at(indexOffset + indexSize, sig, sizeof sig))
            return make_error("Cannot read the signature of the game pack " + name, "Check that the file can be read.");
        auto parsed = crypto::parse_signature_file(crypto::ByteView(sig, sizeof sig));
        if (!parsed.ok()) return tampered_pack(name, "its signature is damaged: " + parsed.error().message);
        pack->signer_ = parsed.value().keyId;
        const std::vector<std::uint8_t> message = signed_message(pack->header_, indexOffset, index);
        bool known = false, good = false;
        for (const crypto::Ed25519PublicKey& key : options.trustedKeys) {
            if (crypto::key_id_of(key) != parsed.value().keyId) continue;
            known = true;
            if (crypto::ed25519_check(key, message, parsed.value().signature) == crypto::VerifyStatus::Ok) {
                good = true;
                break;
            }
        }
        if (known && !good)
            return tampered_pack(name, "its signature (key " + crypto::hex_encode(parsed.value().keyId) +
                                           ") does not match its files");
        if (!known && options.requireSignature)
            return pack_problem(kPackUntrustedText, name,
                                "it was signed with key " + crypto::hex_encode(parsed.value().keyId) +
                                    (options.trustedKeys.empty() ? ", and this copy has no trusted key" : ""),
                                "Install the game again from where you got it, or update the game: this copy only runs "
                                "files signed by its own publisher.");
        pack->verified_ = good;
    }
    if (encrypted) {
        const auto check = key_check_of(*options.key);
        if (!check.ok()) return check.error();
        if (!crypto::constant_time_equal(check.value(),
                                         crypto::ByteView(pack->header_.data() + kKeyCheckAt, kKeyCheckSize))) {
            // A key check that differs is a wrong key, or a header that was changed: told apart by the index. The
            // index's AAD holds the header bytes, so it is opened with the header as it would be with THIS key's check;
            // if it authenticates, the pack was written with this key and only the check bytes were changed (a
            // signature from a trusted signer, when options ask for one or name a trusted key, caught any change of the
            // header before this point; an unsigned pack, or one whose signer is not trusted, has no such guard). The
            // check is not secret and the probe gives a holder of the wrong key nothing: the index does not open under
            // another key.
            KeyGuard probeKey;
            auto probeDerived =
                derive_data_key(*options.key, crypto::ByteView(pack->header_.data() + kSaltAt, kSaltSize));
            if (!probeDerived.ok()) return probeDerived.error();
            probeKey.key = probeDerived.value();
            crypto::secure_zero(probeDerived.value());
            auto expectedHeader = pack->header_;
            std::copy(check.value().begin(), check.value().end(), expectedHeader.begin() + kKeyCheckAt);
            auto probed =
                crypto::aead_open(probeKey.key, make_nonce(kDomainIndex, 0), index_aad(expectedHeader), index);
            const bool probeOk = probed.ok();
            if (probeOk) crypto::secure_zero(probed.value().data(), probed.value().size());
            if (probeOk) return tampered_pack(name, "its key check was changed");
            return pack_problem(kPackWrongKeyText, name, "its key check does not match",
                                "This copy of the game was built with another key than the one its files were exported "
                                "with. Install the game again; a developer exports it again with the project's key.");
        }
        auto derived = derive_data_key(*options.key, crypto::ByteView(pack->header_.data() + kSaltAt, kSaltSize));
        if (!derived.ok()) return derived.error();
        pack->dataKey_ = derived.value();
        crypto::secure_zero(derived.value());
        auto plain = crypto::aead_open(pack->dataKey_, make_nonce(kDomainIndex, 0), index_aad(pack->header_), index);
        if (!plain.ok()) return tampered_pack(name, "its index does not decrypt");
        index = std::move(plain.value());
    }
    const std::uint64_t plainIndexSize = index.size();
    auto cut = [&] { return make_error("The game pack " + name + " is damaged (its index is cut short)", again); };
    std::size_t at = 0;
    std::uint64_t count = 0, blockTotal = 0;
    if (version == 1) {
        count = get_le(index.data(), 4);
        at = 4;
    } else {
        if (version == 2) {
            const std::size_t body = index.size() - 4;
            if (xxh32(index.data(), body) != read32(index.data() + body))
                return make_error("The game pack " + name + " is damaged (its index does not match its checksum)",
                                  "The file changed after it was written (a bad copy, a damaged drive or download). " +
                                      again);
            index.resize(body);
        }
        count = get_le(index.data(), 4);
        pack->blockSize_ = read32(index.data() + 4);
        blockTotal = get_le(index.data() + 8, 4);
        at = 12;
        if (pack->blockSize_ < kMinBlockSize || pack->blockSize_ > kMaxBlockSize)
            return make_error("The game pack " + name + " is damaged (its block size " +
                                  std::to_string(pack->blockSize_) + " is not possible)",
                              again);
    }
    pack->entries_.reserve(std::size_t(std::min<std::uint64_t>(count, plainIndexSize / 18)));
    const std::uint64_t entryTail = version == 1 ? 16 : 29;  // the bytes after the path
    const std::uint64_t tableEntry = signedPack ? 4 + kShaSize : 8;
    const std::uint64_t overhead = encrypted ? kSealOverhead : 0;
    std::uint64_t nextBlock = 0;
    for (std::uint64_t i = 0; i < count; ++i) {
        if (at + 2 > index.size()) return cut();
        const std::size_t length = std::size_t(get_le(&index[at], 2));
        at += 2;
        if (at + length + entryTail > index.size()) return cut();
        Entry e;
        e.path.assign(reinterpret_cast<const char*>(&index[at]), length);
        at += length;
        if (version == 1) {
            e.offset = get_le(&index[at], 8);
            e.size = e.stored = get_le(&index[at + 8], 8);
        } else {
            const std::uint8_t codec = index[at];
            if (codec > std::uint8_t(Codec::GDeflate))
                return make_error("The game pack " + name + " stores '" + e.path + "' with codec " +
                                      std::to_string(codec) + ", which this FactorIA does not know",
                                  again);
            e.codec = Codec(codec);
            e.size = get_le(&index[at + 1], 8);
            e.offset = get_le(&index[at + 9], 8);
            e.stored = get_le(&index[at + 17], 8);
            e.firstBlock = read32(&index[at + 25]);
            // Before anything trusts the size: a hostile index must not make a read allocate gigabytes (pack.h).
            if (e.size > pack_max_file_size(fileSize))
                return make_error("The game pack " + name + " is damaged ('" + e.path + "' claims " +
                                      std::to_string(e.size) + " bytes, more than a pack of " +
                                      std::to_string(fileSize) + " bytes may hold)",
                                  again);
            const std::uint64_t blocks = e.size / pack->blockSize_ + (e.size % pack->blockSize_ != 0 ? 1 : 0);
            if (e.firstBlock != nextBlock || blocks > blockTotal - std::min(blockTotal, nextBlock))
                return make_error("The game pack " + name + " is damaged (the blocks of '" + e.path +
                                      "' are not in its block table)",
                                  again);
            e.blockCount = std::uint32_t(blocks);
            nextBlock += blocks;
        }
        at += std::size_t(entryTail);
        if (e.offset < headerSize || e.offset > indexOffset || e.stored > indexOffset - e.offset)
            return make_error("The game pack " + name + " is damaged ('" + e.path + "' lies outside the file)", again);
        if (!pack->entries_.empty() && !(pack->entries_.back().path < e.path))
            return make_error("The game pack " + name + " is damaged (its index is not sorted at '" + e.path + "')",
                              again);
        pack->entries_.push_back(std::move(e));
    }
    if (version == 1) {
        if (at != index.size())
            return make_error("The game pack " + name + " is damaged (its index has bytes after the last file)", again);
    } else {
        if (nextBlock != blockTotal || index.size() - at != blockTotal * tableEntry)
            return make_error("The game pack " + name + " is damaged (its block table does not match its files)",
                              again);
        pack->blocks_.resize(std::size_t(blockTotal));
        if (signedPack) pack->hashes_.resize(std::size_t(blockTotal));
        for (const Entry& e : pack->entries_) {
            std::uint64_t offset = e.offset, sum = 0;
            for (std::uint32_t k = 0; k < e.blockCount; ++k) {
                Block& b = pack->blocks_[e.firstBlock + k];
                const std::uint32_t word = read32(&index[at]);
                if (signedPack) {
                    std::copy(index.begin() + std::ptrdiff_t(at + 4), index.begin() + std::ptrdiff_t(at + 4 + kShaSize),
                              pack->hashes_[e.firstBlock + k].begin());
                } else {
                    b.checksum = read32(&index[at + 4]);
                }
                at += std::size_t(tableEntry);
                b.raw = (word & kRawBit) != 0;
                b.stored = word & ~kRawBit;
                b.offset = offset;
                const std::uint64_t decoded =
                    std::min<std::uint64_t>(pack->blockSize_, e.size - std::uint64_t(k) * pack->blockSize_);
                // A compressed block must be smaller than what it decodes to, and able to hold it: checked here, so no
                // read allocates or decodes a size the block could never give (a hostile index with a right checksum).
                // A sealed block holds `overhead` more bytes (the tag) than what it carries.
                const bool sealedOk = b.stored >= overhead;
                const std::uint64_t payload = sealedOk ? b.stored - overhead : 0;
                const bool fits =
                    sealedOk && (b.raw ? payload == decoded
                                       : (payload > 0 && payload < decoded &&
                                          decoded <= codec::max_decoded_size(e.codec, std::size_t(payload))));
                if (!fits || (e.codec == Codec::Store && !b.raw))
                    return make_error("The game pack " + name + " is damaged (block " + std::to_string(k + 1) +
                                          " of '" + e.path + "' has an impossible size)",
                                      again);
                offset += b.stored;
                sum += b.stored;
            }
            if (sum != e.stored)
                return make_error("The game pack " + name + " is damaged (the blocks of '" + e.path +
                                      "' do not add up to its size)",
                                  again);
        }
    }

    if (!file && !pack->region_)
        return std::shared_ptr<const PackReader>(std::move(pack));  // in memory: nothing to map
    if (options.map && env_allows_map() &&
        detail::pack_map(pack->native_, pack->base_, fileSize, pack->map_, pack->mapping_))
        pack->mapSize_ = fileSize;
    if (!file)
        return std::shared_ptr<const PackReader>(std::move(pack));  // a region: nothing to register, no DirectStorage
    // Windows refuses to replace a file that is open, mapped or not (MoveFileExW onto it fails even with
    // FILE_SHARE_DELETE), and to delete a mapped one; an unmapped one shares delete (pack_file_win32.cpp), so a delete
    // goes through: the emulation does the same for as long as the reader lives.
    pack->registered_ = fs::detail::register_open_file(*file, /*sharesDelete=*/pack->map_ == nullptr);
    if constexpr (detail::kDirectStorageBuilt) {
        const bool gdeflate = std::any_of(pack->entries_.begin(), pack->entries_.end(), [](const Entry& e) {
            return e.codec == Codec::GDeflate && e.blockCount > 0;
        });
        if (gdeflate && pack->direct_storage_possible()) pack->direct_ = std::make_shared<Direct>();
    }
    return std::shared_ptr<const PackReader>(std::move(pack));
}

const PackReader::Entry* PackReader::find(std::string_view path) const {
    auto it = std::lower_bound(entries_.begin(), entries_.end(), path,
                               [](const Entry& e, std::string_view p) { return e.path < p; });
    return it != entries_.end() && it->path == path ? &*it : nullptr;
}

Result<const PackReader::Entry*> PackReader::find_file(std::string_view path) const {
    if (const Entry* e = find(path)) return e;
    if (is_directory(path))
        return make_error("'" + std::string(path) + "' is a directory, not a file", "Use fs.list to see its contents.");
    return not_found(path, path);
}

bool PackReader::contains(std::string_view path) const { return find(path) != nullptr; }

bool PackReader::is_directory(std::string_view path) const {
    if (path.empty()) return true;
    std::string prefix(path);
    prefix += '/';
    auto it = std::lower_bound(entries_.begin(), entries_.end(), prefix,
                               [](const Entry& e, const std::string& p) { return e.path < p; });
    return it != entries_.end() && it->path.compare(0, prefix.size(), prefix) == 0;
}

std::int64_t PackReader::size_of(std::string_view path) const {
    const Entry* e = find(path);
    return e ? std::int64_t(e->size) : -1;
}

std::int64_t PackReader::stored_size_of(std::string_view path) const {
    const Entry* e = find(path);
    return e ? std::int64_t(e->stored) : -1;
}

Codec PackReader::codec_of(std::string_view path) const {
    const Entry* e = find(path);
    return e ? e->codec : Codec::Store;
}

Error PackReader::damaged(const Entry& e, std::uint32_t block, const std::string& what) const {
    if (version_ ==
        kPackFormatVersion3)  // a player's wording: the files were changed (the path and block are for the log)
        return tampered_pack(quoted(file_), "block " + std::to_string(block + 1) + " of " +
                                                std::to_string(e.blockCount) + " of '" + e.path + "' " + what);
    return make_error("The game pack " + quoted(file_) + " is damaged: block " + std::to_string(block + 1) + " of " +
                          std::to_string(e.blockCount) + " of '" + e.path + "' " + what,
                      std::string("The file changed after it was written (a bad copy, a damaged drive or download). ") +
                          kAgain);
}

bool PackReader::stored_ok(std::size_t blockIndex, const Block& b, const std::uint8_t* bytes) const {
    if (version_ == kPackFormatVersion3 && is_signed()) {
        // Also for an encrypted AND signed pack, where the AEAD tag authenticates the block again: the hash is NOT
        // redundant. The tag proves the block was sealed by someone who holds the pack key, and that key ships inside
        // the game (crypto.h: it stops casual editing, not a determined person), so whoever extracted it can seal
        // other bytes under the same nonce and AAD and the tag still opens. Only this hash, which the signed index
        // carries, ties the block to the publisher's signature. Skipping it would make the signature of such a pack
        // cover the index and nothing of the data. (tests: "a block sealed again with the pack key is refused in a signed
        // pack".)
        hashed_.fetch_add(b.stored, std::memory_order_relaxed);
        const crypto::Digest d = crypto::sha256(crypto::ByteView(bytes, b.stored));
        return crypto::constant_time_equal(d, hashes_[blockIndex]);
    }
    return xxh32(bytes, b.stored) == b.checksum;
}

Result<std::vector<std::uint8_t>> PackReader::open_block(std::size_t blockIndex, const Block& b,
                                                         const std::uint8_t* bytes) const {
    auto plain =
        crypto::aead_open(dataKey_, make_nonce(kDomainBlock, blockIndex),
                          block_aad(header_, std::uint32_t(blockIndex), b.raw), crypto::ByteView(bytes, b.stored));
    if (plain.ok()) decrypted_.fetch_add(plain.value().size(), std::memory_order_relaxed);
    return plain;
}

void PackReader::count(std::uint64_t bytes, std::uint64_t stored) const {
    reads_.fetch_add(1, std::memory_order_relaxed);
    bytesRead_.fetch_add(bytes, std::memory_order_relaxed);
    storedRead_.fetch_add(stored, std::memory_order_relaxed);
}

bool PackReader::direct_range(const Entry& e, std::uint64_t from, std::span<std::uint8_t> out) const {
    if (!direct_storage_possible()) return false;  // encrypted or signed: the CPU path decrypts and verifies
    Direct& d = *direct_;
    if (d.off.load(std::memory_order_acquire)) return false;
    std::call_once(d.opened, [&] {
        std::string why;
        d.file = detail::direct_storage_open(file_, why);
        if (d.file) {
            FA_INFO("fs", "{}: DirectStorage reads and decompresses its gdeflate files", quoted(file_));
        } else {
            d.off.store(true, std::memory_order_release);
            FA_INFO("fs", "{}: gdeflate files are decompressed on the CPU, DirectStorage is not used: {}",
                    quoted(file_), why);
        }
    });
    if (!d.file || d.off.load(std::memory_order_acquire)) return false;
    // The plan covers the blocks that hold the range only: block indices and the range are made relative to the first.
    const std::uint64_t B = blockSize_, firstK = from / B, lastK = (from + out.size() - 1) / B;
    if (lastK >= e.blockCount) return false;
    std::vector<detail::DirectBlock> blocks;
    blocks.reserve(std::size_t(lastK - firstK + 1));
    for (std::uint64_t k = firstK; k <= lastK; ++k) {
        const Block& b = blocks_[std::size_t(e.firstBlock + k)];
        blocks.push_back(detail::DirectBlock{b.offset, b.stored, b.raw});
    }
    const std::uint64_t base = firstK * B;
    const auto requests = detail::plan_direct_requests(blocks, B, e.size - base, from - base, out.size());
    if (requests.empty()) return false;  // nothing DirectStorage could read: the CPU path reads (or reports) it
    const bool verify = detail::direct_storage_verify();
    std::vector<std::uint8_t> stored;  // FA_DIRECTSTORAGE_VERIFY=1: a compressed block's stored bytes
    const auto batches =
        detail::batch_direct_requests(requests, detail::kDirectBatchRequests, detail::kDirectBatchBytes);
    std::vector<std::uint8_t> scratch[2];  // the first and the last block when the range holds only part of them
    std::vector<detail::DirectIo> ios;
    std::string failure;
    std::string failureHint;  // what to do, from direct_storage_read's error (empty for a checksum mismatch)
    for (const detail::DirectBatch& batch : batches) {
        ios.clear();
        for (std::size_t i = batch.first; i < batch.first + batch.count; ++i) {
            const detail::DirectRequest& r = requests[i];
            std::uint8_t* dest = out.data() + r.outOffset;
            if (r.scratch >= 0) {
                scratch[r.scratch].resize(r.decodedSize);
                dest = scratch[r.scratch].data();
            }
            ios.push_back(detail::DirectIo{r.fileOffset, r.storedSize, r.decodedSize, r.compressed, dest});
        }
        if (auto done = detail::direct_storage_read(*d.file, ios); !done.ok()) {
            failure = done.error().message;
            failureHint = done.error().hint;
            break;
        }
        std::size_t io = 0;
        for (std::size_t i = batch.first; i < batch.first + batch.count; ++i, ++io) {
            const detail::DirectRequest& r = requests[i];
            const std::uint32_t k = std::uint32_t(firstK) + r.block;
            // A raw block's bytes are its stored bytes: checked as the CPU path checks them.
            const Block& b = blocks_[std::size_t(e.firstBlock) + k];
            if (!r.compressed && xxh32(ios[io].dest, r.decodedSize) != b.checksum) {
                failure = "block " + std::to_string(k + 1) + " of '" + e.path + "' does not match its checksum";
                break;
            }
            // A compressed block: DirectStorage decompressed it without the checksum, which covers its stored bytes.
            // FA_DIRECTSTORAGE_VERIFY=1 reads them too and checks them (debugging a pack).
            if (r.compressed && verify) {
                stored.resize(b.stored);
                if (!read_at(b.offset, stored.data(), b.stored) || xxh32(stored.data(), b.stored) != b.checksum) {
                    failure = "block " + std::to_string(k + 1) + " of '" + e.path +
                              "' does not match its checksum (FA_DIRECTSTORAGE_VERIFY)";
                    break;
                }
            }
            if (r.scratch >= 0) std::memcpy(out.data() + r.outOffset, ios[io].dest + r.copyFrom, r.copyLength);
        }
        if (!failure.empty()) break;
    }
    if (failure.empty()) {
        d.blocks.fetch_add(requests.size(), std::memory_order_relaxed);
        return true;
    }
    // Not this read only: a pack whose reads fail through DirectStorage is read on the CPU from now on, so the
    // warning comes once per pack, never once per read (a queue whose status slots are all retired fails every read).
    if (!d.off.exchange(true, std::memory_order_acq_rel)) {
        if (failureHint.empty())
            FA_WARN("fs", "{}: DirectStorage failed ({}); its gdeflate files are decompressed on the CPU from now on",
                    quoted(file_), failure);
        else
            FA_WARN("fs",
                    "{}: DirectStorage failed ({}); its gdeflate files are decompressed on the CPU from now on "
                    "(hint: {})",
                    quoted(file_), failure, failureHint);
    }
    return false;
}

Result<void> PackReader::decode_range(const Entry& e, std::uint64_t from, std::span<std::uint8_t> out) const {
    if (out.empty()) return {};
    if (direct_ && e.codec == Codec::GDeflate && e.blockCount > 0 && direct_range(e, from, out)) return {};
    const auto readError = [&] {
        return make_error("Failed while reading '" + e.path + "' from the game pack " + quoted(file_),
                          "The pack may be damaged or on a drive that went away. Export the game again.");
    };
    if (e.blockCount == 0) {  // format 1: the bytes as they are, unchecked
        if (!read_at(e.offset + from, out.data(), out.size())) return readError();
        return {};
    }
    const std::uint64_t B = blockSize_, end = from + out.size();
    const bool sealed = is_encrypted();
    std::vector<std::uint8_t> storedBuf, decodedBuf,
        plainBuf;  // at most one block each, only when the block cannot go to `out` directly
    for (std::uint64_t k = from / B; k * B < end; ++k) {
        const Block& b = blocks_[std::size_t(e.firstBlock + k)];
        const std::uint64_t blockStart = k * B;
        const std::uint64_t blockLen = std::min<std::uint64_t>(B, e.size - blockStart);
        const std::uint64_t partStart = std::max(from, blockStart), partEnd = std::min(end, blockStart + blockLen);
        std::uint8_t* dest = out.data() + (partStart - from);
        const bool whole = partStart == blockStart && partEnd == blockStart + blockLen;
        // The block's stored bytes: in the mapping, or read into `dest` (a whole raw block) or a scratch buffer.
        const std::uint8_t* src = nullptr;
        if (map_) {
            src = map_ + b.offset;
        } else if (b.raw && whole && !sealed) {
            if (!read_at(b.offset, dest, b.stored)) return readError();
            src = dest;
        } else {
            storedBuf.resize(b.stored);
            if (!read_at(b.offset, storedBuf.data(), b.stored)) return readError();
            src = storedBuf.data();
        }
        const std::size_t blockIndex = std::size_t(e.firstBlock + k);
        if (!stored_ok(blockIndex, b, src))
            return damaged(e, std::uint32_t(k),
                           is_signed() ? "does not match its SHA-256" : "does not match its checksum");
        std::size_t payload = b.stored;
        if (sealed) {  // the stored bytes are the ciphertext and its tag: open them, then carry on with the plain bytes
            auto plain = open_block(blockIndex, b, src);
            if (!plain.ok()) return damaged(e, std::uint32_t(k), "does not decrypt (it was changed)");
            plainBuf = std::move(plain.value());
            src = plainBuf.data();
            payload = plainBuf.size();
        }
        if (b.raw) {
            if (src != dest) std::memcpy(dest, src + (partStart - blockStart), std::size_t(partEnd - partStart));
            continue;
        }
        const std::span<const std::uint8_t> block(src, payload);
        if (whole) {
            if (auto d = decompress_into(e.codec, block, std::span<std::uint8_t>(dest, std::size_t(blockLen))); !d.ok())
                return damaged(e, std::uint32_t(k), "cannot be decoded (" + d.error().message + ")");
        } else {
            decodedBuf.resize(std::size_t(blockLen));
            if (auto d = decompress_into(e.codec, block, decodedBuf); !d.ok())
                return damaged(e, std::uint32_t(k), "cannot be decoded (" + d.error().message + ")");
            std::memcpy(dest, decodedBuf.data() + (partStart - blockStart), std::size_t(partEnd - partStart));
        }
    }
    return {};
}

Result<std::vector<std::uint8_t>> PackReader::read(std::string_view path) const {
    auto e = find_file(path);
    if (!e.ok()) return e.error();
    return read_range(path, 0, e.value()->size);
}

Result<std::vector<std::uint8_t>> PackReader::read_range(std::string_view path, std::uint64_t offset,
                                                         std::uint64_t size) const {
    auto found = find_file(path);
    if (!found.ok()) return found.error();
    const Entry& e = *found.value();
    offset = std::min(offset, e.size);
    size = std::min(size, e.size - offset);
    if (size > std::uint64_t(SIZE_MAX / 2))
        return make_error("'" + e.path + "' is too big to read at once on this device (" + std::to_string(size) +
                              " bytes)",
                          "Read it in parts (fs streams, or a smaller range).");
    std::vector<std::uint8_t> data;
    try {
        data.resize(static_cast<std::size_t>(size));
    } catch (const std::bad_alloc&) {
        return make_error("Out of memory reading '" + e.path + "' from the game pack (" + std::to_string(size) +
                              " bytes)",
                          "Close other programs, or read it in parts (fs streams, or a smaller range).");
    }
    if (auto r = decode_range(e, offset, data); !r.ok()) return r.error();
    std::uint64_t stored = size;
    if (e.blockCount > 0 && size > 0) {
        stored = 0;
        for (std::uint64_t k = offset / blockSize_; k * blockSize_ < offset + size; ++k)
            stored += blocks_[std::size_t(e.firstBlock + k)].stored;
    }
    count(size, stored);
    return data;
}

Result<fs::FileView> PackReader::view(std::string_view path) const {
    auto found = find_file(path);
    if (!found.ok()) return found.error();
    const Entry& e = *found.value();
    if (map_ && e.codec == Codec::Store && e.size > 0 && !is_encrypted()) {
        for (std::uint32_t k = 0; k < e.blockCount; ++k) {
            const Block& b = blocks_[std::size_t(e.firstBlock) + k];
            if (!stored_ok(std::size_t(e.firstBlock) + k, b, map_ + b.offset))
                return damaged(e, k, is_signed() ? "does not match its SHA-256" : "does not match its checksum");
        }
        count(e.size, e.stored);
        return fs::FileView(shared_from_this(), map_ + e.offset, std::size_t(e.size), true);
    }
    auto bytes = read(path);
    if (!bytes.ok()) return bytes.error();
    return fs::FileView(std::move(bytes.value()));
}

std::vector<std::string> PackReader::data_order() const {
    std::vector<const Entry*> byOffset;
    byOffset.reserve(entries_.size());
    for (const Entry& e : entries_) byOffset.push_back(&e);
    // Equal offsets (empty files take no bytes): by path, as the writer placed them only relative to their neighbours.
    std::stable_sort(byOffset.begin(), byOffset.end(),
                     [](const Entry* a, const Entry* b) { return a->offset < b->offset; });
    std::vector<std::string> out;
    out.reserve(byOffset.size());
    for (const Entry* e : byOffset) out.push_back(e->path);
    return out;
}

PackReader::Counters PackReader::counters() const {
    return Counters{reads_.load(std::memory_order_relaxed),
                    bytesRead_.load(std::memory_order_relaxed),
                    storedRead_.load(std::memory_order_relaxed),
                    (direct_ ? direct_->blocks.load(std::memory_order_relaxed) : 0) +
                        directExternal_.load(std::memory_order_relaxed),
                    decrypted_.load(std::memory_order_relaxed),
                    hashed_.load(std::memory_order_relaxed)};
}

void PackReader::count_external(std::uint64_t bytes, std::uint64_t stored, std::uint64_t directBlocks) const {
    count(bytes, stored);
    directExternal_.fetch_add(directBlocks, std::memory_order_relaxed);
}

Result<PackReader::RangeLayout> PackReader::range_layout(std::string_view path, std::uint64_t offset,
                                                         std::uint64_t size) const {
    if (!direct_storage_possible())
        return make_error("Not available: the game pack " + quoted(file_) +
                              " is encrypted or signed, so its bytes cannot be read straight into GPU memory",
                          "Read it with PackReader::read or read_range, which decrypt and verify every block.");
    return make_layout(path, offset, size);
}

Result<PackReader::RangeLayout> PackReader::make_layout(std::string_view path, std::uint64_t offset,
                                                        std::uint64_t size) const {
    auto found = find_file(path);
    if (!found.ok()) return found.error();
    const Entry& e = *found.value();
    RangeLayout out;
    if (!inMemory_ && !region_) out.packFile = file_;
    out.codec = e.codec;
    out.fileSize = e.size;
    out.offset = std::min(offset, e.size);
    out.size = std::min(size, e.size - out.offset);
    out.blockSize = blockSize_;
    if (e.blockCount == 0 || out.size == 0) return out;
    const std::uint64_t firstK = out.offset / blockSize_, lastK = (out.offset + out.size - 1) / blockSize_;
    if (lastK >= e.blockCount) return damaged(e, std::uint32_t(lastK), "is missing from the index");
    out.firstBlock = firstK;
    out.blocks.reserve(std::size_t(lastK - firstK + 1));
    for (std::uint64_t k = firstK; k <= lastK; ++k) {
        const Block& b = blocks_[std::size_t(e.firstBlock + k)];
        out.blocks.push_back(RangeLayout::Block{b.offset, b.stored, b.checksum, b.raw});
    }
    return out;
}

Result<void> PackReader::check_stored(std::string_view path, std::uint64_t offset, std::uint64_t size) const {
    auto layout = make_layout(path, offset, size);
    if (!layout.ok()) return layout.error();
    auto found = find_file(path);
    if (!found.ok()) return found.error();
    std::vector<std::uint8_t> stored;
    for (std::size_t i = 0; i < layout.value().blocks.size(); ++i) {
        const RangeLayout::Block& b = layout.value().blocks[i];
        const std::uint32_t k = std::uint32_t(layout.value().firstBlock + i);
        stored.resize(b.stored);
        if (!read_at(b.offset, stored.data(), b.stored))
            return make_error("Failed while reading '" + found.value()->path + "' from the game pack " + quoted(file_),
                              "The pack may be damaged or on a drive that went away. Export the game again.");
        if (!stored_ok(std::size_t(found.value()->firstBlock) + k, blocks_[std::size_t(found.value()->firstBlock) + k],
                       stored.data()))
            return damaged(*found.value(), k,
                           is_signed() ? "does not match its SHA-256" : "does not match its checksum");
    }
    return {};
}

std::vector<std::string> PackReader::list(std::string_view dir, bool recursive) const {
    std::string prefix(dir);
    if (!prefix.empty() && prefix.back() != '/') prefix += '/';
    std::vector<std::string> out;
    auto it = std::lower_bound(entries_.begin(), entries_.end(), prefix,
                               [](const Entry& e, const std::string& p) { return e.path < p; });
    for (; it != entries_.end() && it->path.compare(0, prefix.size(), prefix) == 0; ++it) {
        if (!recursive && it->path.find('/', prefix.size()) != std::string::npos) continue;
        out.push_back(it->path);
    }
    return out;
}

Error PackReader::not_found(std::string_view requested, std::string_view normalized) const {
    std::string hint = "Paths are relative to the project root and, inside " + fs::path_to_utf8(file_.filename()) +
                       ", case-sensitive.";
    const std::string dir = fs::parent(normalized);
    std::vector<std::string> names = list(dir, false);
    std::string match = closest_match(normalized, names);
    if (match.empty()) {
        // Nothing alike in that folder (a wrong folder, a typo in it): look at every path of the pack.
        names.clear();
        for (const Entry& e : entries_) names.push_back(e.path);
        match = closest_match(normalized, names);
    }
    if (!match.empty())
        hint = "Did you mean '" + match + "'? " + hint;
    else if (!dir.empty() && !is_directory(dir))
        hint += " The folder '" + dir + "' is not in the pack.";
    return make_error("File not found: '" + std::string(requested) + "'", hint);
}

}  // namespace fa
