// Seams that only tests use to run `setup` against fake downloads. Kept out of fa/tooling/setup.h so that no caller
// of the public API sees a field that weakens a check: a real SetupContext has `testSeams` null.
#pragma once

#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/tooling/setup.h"

namespace fa {

struct SetupTestSeams {
    // Pin id -> the SHA-256 the test's fake download has (CMake, emsdk): used instead of the table's.
    std::map<std::string, std::string> pinSha256;
    // `setup players` checks the release's signed SHA256SUMS against these public keys; empty = the keys compiled into
    // factoria (fa::release_public_keys()). Tests sign with their own pair, never the release keys.
    std::vector<crypto::Ed25519PublicKey> releaseKeys;
};

// The seams of `ctx`, created when it has none (the context's pointer is replaced by a private copy first).
inline SetupTestSeams& setup_test_seams(SetupContext& ctx) {
    auto copy = ctx.testSeams ? std::make_shared<SetupTestSeams>(*ctx.testSeams) : std::make_shared<SetupTestSeams>();
    SetupTestSeams& ref = *copy;
    ctx.testSeams = std::move(copy);
    return ref;
}

}  // namespace fa
