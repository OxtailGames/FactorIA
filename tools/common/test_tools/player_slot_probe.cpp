// A stand-in for a player that only reads its own player slot (engine/core/include/fa/core/player_slot.h) and prints what it
// found, one `name=value` line each. tools/common/tests/player_slot_patch_test.cpp copies this program, patches the copy with
// fa::patch_player_slot and runs it: the proof that the bytes the patcher writes into a REAL linked binary are the values the
// accessors read, in the Debug and in the Release build (the optimiser must neither fold the unpatched slot into the code nor
// drop it). It links engine/core only, as a player does; the secret key is never printed, only the SHA-256 of it.
#include <cstdio>
#include <string>

#include "fa/core/crypto.h"
#include "fa/core/player_slot.h"

int main() {
    const auto fields = fa::player_slot_fields();
    std::printf("slot=%s\n", fields ? "ok" : "damaged");
    if (!fields) return 1;
    std::printf("version=%u\n", fields->version);
    std::printf("flags=%u\n", fields->flags);
    if (auto key = fa::player_slot_pack_key()) {
        std::printf("packKeySha256=%s\n", fa::crypto::hex_encode(fa::crypto::sha256(*key)).c_str());
        fa::crypto::secure_zero(*key);
    } else {
        std::printf("packKeySha256=none\n");
    }
    if (auto secret = fa::player_slot_storage_secret()) {
        std::printf("storageSecretSha256=%s\n",
                    fa::crypto::hex_encode(fa::crypto::sha256(fa::crypto::as_bytes(*secret))).c_str());
        std::printf("storageSecretLength=%zu\n", secret->size());
        fa::crypto::secure_zero(secret->data(), secret->size());
    } else {
        std::printf("storageSecretSha256=none\n");
    }
    if (auto pub = fa::player_slot_public_key()) {
        std::printf("publicKey=%s\n", fa::crypto::hex_encode(*pub).c_str());
        std::printf("keyId=%s\n", fa::crypto::hex_encode(fa::crypto::key_id_of(*pub)).c_str());
    } else {
        std::printf("publicKey=none\n");
    }
    return 0;
}
