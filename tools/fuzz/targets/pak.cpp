// fa::PackReader::open_memory on any bytes (the reader of game.pak): every byte string is a pack or an error. What opens is
// read the ways the engine reads a pack: whole files, ranges, views, listings. Format 3 (encrypted, signed) is read with a
// fixed test key and its public key (the seeds of corpus/pak/v3_* were written with them: FA_WRITE_PACK_SEEDS in
// engine/core/tests/test_pack_v3.cpp's recipe, key bytes 1 + 3i, signer seed bytes 1 + 7i); an input that is not accepted
// with the trusted key is tried again without it, so a signed index (which a mutation cannot re-sign) still reaches the
// parser behind the signature check.
//
// An encrypted index cannot be mutated usefully: a changed byte fails the AEAD tag before the parser sees anything. So every
// input is ALSO used as the plain index of a pack the target seals (and signs) itself with the same keys, which is how the
// index parser of format 3 is fuzzed: byte 0 picks the mode (encrypted, signed or both), byte 1 the size of the data region
// in 16-byte units, then the data region, then the index body as the writer lays it out (engine/core/src/pack.cpp,
// PackWriter::write). The same forger is in engine/core/tests/test_pack_v3.cpp (forge_pack).
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/core/pack.h"
#include "fuzz_support.h"

namespace {

std::uint64_t get_le(const std::uint8_t* p, int n) {
    std::uint64_t v = 0;
    for (int i = n - 1; i >= 0; --i) v = (v << 8) | p[i];
    return v;
}

// A format 2 index ends with the checksum of the bytes before it, so a mutated index would be refused at once and the
// parser behind the checksum would never see it. When the footer points at an index in the file, write the right checksum.
void fix_index_checksum(std::vector<std::uint8_t>& pack) {
    constexpr std::size_t kHeader = 16, kFooter = 24;
    if (pack.size() < kHeader + kFooter + 4 || get_le(&pack[8], 4) != fa::kPackFormatVersion) return;
    const std::uint64_t offset = get_le(&pack[pack.size() - kFooter], 8),
                        length = get_le(&pack[pack.size() - kFooter + 8], 8);
    if (length < 4 || offset < kHeader || offset > pack.size() - kFooter || length != pack.size() - kFooter - offset)
        return;
    const std::uint32_t sum =
        fa::pack_checksum(std::span<const std::uint8_t>(&pack[std::size_t(offset)], std::size_t(length) - 4));
    for (int i = 0; i < 4; ++i) pack[std::size_t(offset + length) - 4 + std::size_t(i)] = std::uint8_t(sum >> (8 * i));
}

// The key the v3 seeds were written with (byte i = 1 + 3 i) and the public half of their signer (the Ed25519 seed whose byte
// i is 1 + 7 i).
fa::PackOpenOptions test_options(bool trusted) {
    fa::PackOpenOptions o;
    fa::crypto::Key key;
    for (std::size_t i = 0; i < key.size(); ++i) key[i] = std::uint8_t(1 + 3 * i);
    o.key = key;
    if (trusted) {
        auto pub = fa::crypto::public_key_from_hex("e4030998cfd5ad1723c169f956aa0b9eb8619b5992bd612c2af428ebc79f8df0");
        if (pub) o.trustedKeys.push_back(pub.value());
    }
    return o;
}

void put_le(std::vector<std::uint8_t>& out, std::uint64_t v, int n) {
    for (int i = 0; i < n; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}

fa::crypto::Key test_key() {
    fa::crypto::Key key;
    for (std::size_t i = 0; i < key.size(); ++i) key[i] = std::uint8_t(1 + 3 * i);
    return key;
}

fa::crypto::Nonce index_nonce() {
    fa::crypto::Nonce n{};
    n[0] = 1;  // the index's domain byte, counter 0
    return n;
}

// KEEP IN SYNC with forge_pack in engine/core/tests/test_pack_v3.cpp (the test opens the v3_forged_*.bin seeds through it).
// A format 3 pack around `index` (the plain index body) and `data` (the bytes between the header and the index), sealed
// and/or signed with the test keys; `mode` 0 = encrypted, 1 = signed, 2 = both. Empty when a primitive fails.
std::vector<std::uint8_t> forge_v3(int mode, const std::uint8_t* data, std::size_t dataSize, const std::uint8_t* index,
                                   std::size_t indexSize) {
    const bool encrypted = mode != 1, signing = mode != 0;
    std::vector<std::uint8_t> header = {'F', 'A', 'P', 'A', 'C', 'K', '\r', '\n'};
    put_le(header, 3, 4);
    put_le(header, (encrypted ? 2u : 0u) | (signing ? 4u : 0u), 4);
    header.insert(header.end(), 16, std::uint8_t(encrypted ? 0x5a : 0x00));
    std::vector<std::uint8_t> check(8, 0);
    if (encrypted) {
        auto c = fa::crypto::hkdf_sha256(test_key(), {}, fa::crypto::as_bytes("FactorIA pack key check"), 8);
        if (!c) return {};
        check = c.value();
    }
    header.insert(header.end(), check.begin(), check.end());
    std::vector<std::uint8_t> stored(index, index + indexSize);
    if (encrypted) {
        auto okm = fa::crypto::hkdf_sha256(test_key(), fa::crypto::ByteView(header.data() + 16, 16),
                                           fa::crypto::as_bytes("FactorIA pack data key v3"), fa::crypto::kKeySize);
        if (!okm) return {};
        fa::crypto::Key key;
        std::copy(okm.value().begin(), okm.value().end(), key.begin());
        std::vector<std::uint8_t> aad = header;
        aad.push_back('I');
        auto sealed = fa::crypto::aead_seal(key, index_nonce(), aad, fa::crypto::ByteView(index, indexSize));
        if (!sealed) return {};
        stored = std::move(sealed.value());
    }
    std::vector<std::uint8_t> pack = header;
    pack.insert(pack.end(), data, data + dataSize);
    const std::uint64_t indexOffset = pack.size();
    pack.insert(pack.end(), stored.begin(), stored.end());
    if (signing) {
        const char domain[] = "FactorIA pack signature v3\n";
        std::vector<std::uint8_t> message(domain, domain + sizeof domain - 1);
        message.insert(message.end(), header.begin(), header.end());
        put_le(message, indexOffset, 8);
        message.insert(message.end(), stored.begin(), stored.end());
        fa::crypto::Ed25519Seed seed;
        for (std::size_t i = 0; i < seed.size(); ++i) seed[i] = std::uint8_t(1 + 7 * i);
        const auto sig = fa::crypto::detail::ed25519_sign_with_seed(seed, message);
        const auto file = fa::crypto::encode_signature_file(
            fa::crypto::key_id_of(fa::crypto::detail::ed25519_public_from_seed(seed)), sig);
        pack.insert(pack.end(), file.begin(), file.end());
    }
    put_le(pack, indexOffset, 8);
    put_le(pack, stored.size(), 8);
    pack.insert(pack.end(), {'F', 'A', 'P', 'K', 'E', 'N', 'D', '!'});
    return pack;
}

// Reads every way the engine reads a pack.
void exercise(const fa::PackReader& pack) {
    constexpr std::int64_t kReadCap = 16 << 20;  // a pack may claim far more than the input holds
    std::size_t visited = 0;
    for (const std::string& path : pack.list("", true)) {
        if (++visited > 64) break;
        if (!pack.contains(path)) fa::fuzz::fail("list() names a file contains() denies");
        const std::int64_t decoded = pack.size_of(path);
        (void)pack.stored_size_of(path);
        (void)pack.codec_of(path);
        (void)pack.is_directory(path);
        if (decoded < 0 || decoded > kReadCap) continue;
        auto whole = pack.read(path);
        if (whole && std::int64_t(whole.value().size()) != decoded)
            fa::fuzz::fail("read() returned another size than size_of()");
        (void)pack.read_range(path, 0, 100);
        (void)pack.read_range(path, std::uint64_t(decoded) / 2, 4096);
        (void)pack.read_range(path, std::uint64_t(decoded) + 5, 10);
        (void)pack.view(path);
    }
    (void)pack.list("", false);
    (void)pack.list("a", true);
    (void)pack.data_order();
    (void)pack.read("no/such/file.txt");
    (void)pack.counters();
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    static const fa::PackOpenOptions strict = test_options(true), lax = test_options(false);
    if (size >= 2) {  // the input as the index of a format 3 pack the target seals itself (see the top of this file)
        const int mode = data[0] % 3;
        const std::size_t dataSize = std::min<std::size_t>(std::size_t(data[1]) * 16, size - 2);
        const auto forged = forge_v3(mode, data + 2, dataSize, data + 2 + dataSize, size - 2 - dataSize);
        if (!forged.empty())
            if (auto opened = fa::PackReader::open_memory(forged, "forged.pak", strict); opened)
                exercise(*opened.value());
    }
    std::vector<std::uint8_t> bytes(data, data + size);
    fix_index_checksum(bytes);
    auto opened = fa::PackReader::open_memory(bytes, "fuzz.pak", strict);
    if (!opened) opened = fa::PackReader::open_memory(std::move(bytes), "fuzz.pak", lax);
    if (!opened) return 0;
    exercise(*opened.value());
    return 0;
}
