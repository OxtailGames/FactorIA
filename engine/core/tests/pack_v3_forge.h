// The one forger of format 3 packs, shared by the pack v3 tests (engine/core/tests/test_pack_v3.cpp) and the pak fuzz
// target (tools/fuzz/targets/pak.cpp, which gets this folder as an include directory, tools/fuzz/CMakeLists.txt): both
// build the pack the same way, so a change to the layout is made once and a seed of corpus/pak/v3_forged_*.bin reaches
// the same parser in both. It writes a pack byte by byte, the way to reach the index parser with an index the writer
// (engine/core/src/pack.cpp, PackWriter::write) would never write.
#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"

namespace fa::pack_v3_forge {

inline void put_le(std::vector<std::uint8_t>& out, std::uint64_t v, int n) {
    for (int i = 0; i < n; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}

// The pack key of the seeds (byte i = 1 + 3 i) and the Ed25519 seed of their signer (byte i = 1 + 7 i).
inline fa::crypto::Key key() {
    fa::crypto::Key k;
    for (std::size_t i = 0; i < k.size(); ++i) k[i] = std::uint8_t(1 + 3 * i);
    return k;
}

// A format 3 pack around `index` (the plain index body) and `data` (the bytes between the header and the index), sealed
// with key() when `encrypted` and signed with the seed above when `signing`. Empty when a primitive fails.
inline std::vector<std::uint8_t> forge(bool encrypted, bool signing, const std::uint8_t* data, std::size_t dataSize,
                                       const std::uint8_t* index, std::size_t indexSize) {
    std::vector<std::uint8_t> header = {'F', 'A', 'P', 'A', 'C', 'K', '\r', '\n'};
    put_le(header, 3, 4);
    put_le(header, (encrypted ? 2u : 0u) | (signing ? 4u : 0u), 4);
    header.insert(header.end(), 16, std::uint8_t(encrypted ? 0x5a : 0x00));
    std::vector<std::uint8_t> check(8, 0);
    if (encrypted) {
        auto c = fa::crypto::hkdf_sha256(key(), {}, fa::crypto::as_bytes("FactorIA pack key check"), 8);
        if (!c) return {};
        check = c.value();
    }
    header.insert(header.end(), check.begin(), check.end());
    std::vector<std::uint8_t> stored(index, index + indexSize);
    if (encrypted) {
        auto okm = fa::crypto::hkdf_sha256(key(), fa::crypto::ByteView(header.data() + 16, 16),
                                           fa::crypto::as_bytes("FactorIA pack data key v3"), fa::crypto::kKeySize);
        if (!okm) return {};
        fa::crypto::Key dataKey;
        std::copy(okm.value().begin(), okm.value().end(), dataKey.begin());
        std::vector<std::uint8_t> aad = header;
        aad.push_back('I');
        fa::crypto::Nonce nonce{};
        nonce[0] = 1;  // the index's domain byte, counter 0
        auto sealed = fa::crypto::aead_seal(dataKey, nonce, aad, fa::crypto::ByteView(index, indexSize));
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

}  // namespace fa::pack_v3_forge
