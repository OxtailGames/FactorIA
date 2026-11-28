// Ed25519 verification (RFC 8032, 5.1.7), key ids, hex text and the detached signature file. See fa/core/crypto.h.
// No secret is read here: everything is public, so nothing needs to run in constant time.
#include <algorithm>
#include <cstring>
#include <string>

#include "ed25519_math.h"
#include "fa/core/crypto.h"

namespace fa::crypto {

namespace {

constexpr std::string_view kSigMagic = "FASG";

std::string key_id_text(const KeyId& id) { return hex_encode(ByteView(id.data(), id.size())); }

int hex_value(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool is_space(char c) { return c == ' ' || c == '\t' || c == '\r' || c == '\n'; }

// Exactly `out.size()` bytes of hex, white space around ignored. `what` names the thing in the error.
Result<void> hex_decode_exact(std::string_view text, std::span<std::uint8_t> out, std::string_view what) {
    while (!text.empty() && is_space(text.front())) text.remove_prefix(1);
    while (!text.empty() && is_space(text.back())) text.remove_suffix(1);
    if (text.size() != out.size() * 2)
        return make_error(std::string(what) + " must be " + std::to_string(out.size() * 2) + " hexadecimal characters (" +
                              std::to_string(out.size()) + " bytes), got " + std::to_string(text.size()) + ".",
                          "Copy the whole text printed by `crypto.keygen` (digits 0-9 and letters a-f, no spaces or prefix).");
    for (std::size_t i = 0; i < out.size(); ++i) {
        const int hi = hex_value(text[2 * i]), lo = hex_value(text[2 * i + 1]);
        if (hi < 0 || lo < 0)
            return make_error(std::string(what) + " has a character that is not hexadecimal at position " +
                                  std::to_string(hi < 0 ? 2 * i : 2 * i + 1) + ".",
                              "Use only the digits 0-9 and the letters a-f.");
        out[i] = std::uint8_t(hi * 16 + lo);
    }
    return {};
}

}  // namespace

const char* verify_status_text(VerifyStatus status) {
    switch (status) {
        case VerifyStatus::Ok: return "the signature is valid";
        case VerifyStatus::SignatureScalarTooBig:
            return "the signature is not canonical (its second half S is not below the group order): it is damaged or was "
                   "made by something that is not a normal Ed25519 signer";
        case VerifyStatus::PublicKeyInvalid:
            return "the public key is not a valid Ed25519 key (not a canonical encoding of a point): check that all 64 "
                   "hexadecimal characters were copied";
        case VerifyStatus::PublicKeySmallOrder:
            return "the public key is a weak point of the curve (of order 1, 2, 4 or 8) that would accept forged "
                   "signatures: it cannot be a key made by `crypto.keygen`";
        case VerifyStatus::SignatureRInvalid:
            return "the signature is damaged (its first half R is not a valid point of the curve)";
        case VerifyStatus::SignatureRSmallOrder:
            return "the signature is not one a normal signer makes (its first half R is a weak point of the curve)";
        case VerifyStatus::Mismatch:
            return "the signature does not match this key and this message: the signed file was changed after it was "
                   "signed, the signature file belongs to another file, or it was signed with another key";
    }
    return "unknown verification status";
}

VerifyStatus ed25519_check(const Ed25519PublicKey& publicKey, ByteView message, const Ed25519Signature& signature) {
    using namespace detail::ed;
    const std::uint8_t* R = signature.data();
    const std::uint8_t* S = signature.data() + 32;
    if (!sc_is_canonical(S)) return VerifyStatus::SignatureScalarTooBig;
    Ge A, Rp;
    if (!ge_decode(A, publicKey.data())) return VerifyStatus::PublicKeyInvalid;
    if (ge_is_small_order(A)) return VerifyStatus::PublicKeySmallOrder;
    if (!ge_decode(Rp, R)) return VerifyStatus::SignatureRInvalid;
    if (ge_is_small_order(Rp)) return VerifyStatus::SignatureRSmallOrder;

    Sha512 hash;
    hash.update(ByteView(R, 32));
    hash.update(ByteView(publicKey.data(), publicKey.size()));
    hash.update(message);
    const Digest512 digest = hash.finish();
    std::uint8_t k[32];
    sc_reduce(k, digest.data());

    // [S]B = R + [k]A  <=>  R = [S]B - [k]A. Compared as encodings: R is canonical (decoded above), so they are equal
    // exactly when the points are.
    Ge negA, kA, sB, sum;
    ge_neg(negA, A);
    ge_scalarmult(kA, k, negA);
    ge_scalarmult(sB, S, ge_base());
    ge_add(sum, sB, kA);
    std::uint8_t encoded[32];
    ge_encode(encoded, sum);
    return std::memcmp(encoded, R, 32) == 0 ? VerifyStatus::Ok : VerifyStatus::Mismatch;
}

bool ed25519_verify(const Ed25519PublicKey& publicKey, ByteView message, const Ed25519Signature& signature) {
    return ed25519_check(publicKey, message, signature) == VerifyStatus::Ok;
}

KeyId key_id_of(const Ed25519PublicKey& publicKey) {
    const Digest d = sha256(ByteView(publicKey.data(), publicKey.size()));
    KeyId id;
    std::copy_n(d.begin(), id.size(), id.begin());
    return id;
}

std::string hex_encode(ByteView bytes) {
    static const char* digits = "0123456789abcdef";
    std::string s;
    s.reserve(bytes.size() * 2);
    for (const std::uint8_t b : bytes) s += digits[b >> 4], s += digits[b & 15];
    return s;
}

Result<Ed25519PublicKey> public_key_from_hex(std::string_view text) {
    Ed25519PublicKey key;
    auto r = hex_decode_exact(text, key, "A public key");
    if (!r.ok()) return r.error();
    return key;
}

Result<KeyId> key_id_from_hex(std::string_view text) {
    KeyId id;
    auto r = hex_decode_exact(text, id, "A key id");
    if (!r.ok()) return r.error();
    return id;
}

Bytes encode_signature_file(const KeyId& keyId, const Ed25519Signature& signature) {
    Bytes out;
    out.reserve(kSignatureFileSize);
    out.insert(out.end(), kSigMagic.begin(), kSigMagic.end());
    out.push_back(kSignatureFileVersion);
    out.push_back(kSignatureAlgorithmEd25519);
    out.insert(out.end(), keyId.begin(), keyId.end());
    out.insert(out.end(), signature.begin(), signature.end());
    return out;
}

bool is_signature_file(ByteView bytes) {
    return bytes.size() >= kSigMagic.size() && std::memcmp(bytes.data(), kSigMagic.data(), kSigMagic.size()) == 0;
}

Result<SignatureFile> parse_signature_file(ByteView bytes) {
    if (!is_signature_file(bytes))
        return make_error("Not a signature file: it does not start with the magic \"FASG\".",
                          "A signature file is what `crypto.sign_file` writes next to the signed file (<file>.sig). "
                          "Check that the path is the .sig file and not the signed file itself.");
    if (bytes.size() < kSignatureFileSize)
        return make_error("The signature file is truncated: " + std::to_string(bytes.size()) + " bytes, a signature file has " +
                              std::to_string(kSignatureFileSize) + ".",
                          "It was cut off while it was copied or downloaded. Fetch it again, or sign the file again.");
    if (bytes.size() > kSignatureFileSize)
        return make_error("The signature file has " + std::to_string(bytes.size() - kSignatureFileSize) +
                              " bytes after its end (a signature file has " + std::to_string(kSignatureFileSize) + ").",
                          "It was changed or something was appended (a text editor, a download that added a page). Fetch "
                          "it again, or sign the file again.");
    SignatureFile f;
    f.version = bytes[4];
    f.algorithm = bytes[5];
    if (f.version != kSignatureFileVersion)
        return make_error("The signature file has format version " + std::to_string(f.version) +
                              ", and this engine reads version " + std::to_string(kSignatureFileVersion) + ".",
                          "It was made by a newer FactorIA. Update FactorIA to check it.");
    if (f.algorithm != kSignatureAlgorithmEd25519)
        return make_error("The signature file uses signature algorithm " + std::to_string(f.algorithm) +
                              ", and this engine knows only 1 (Ed25519).",
                          "It was made by a newer FactorIA. Update FactorIA to check it.");
    std::copy_n(bytes.begin() + 6, f.keyId.size(), f.keyId.begin());
    std::copy_n(bytes.begin() + 14, f.signature.size(), f.signature.begin());
    return f;
}

Result<std::size_t> verify_detached(std::span<const Ed25519PublicKey> publicKeys, ByteView message, ByteView fileBytes) {
    auto parsed = parse_signature_file(fileBytes);
    if (!parsed.ok()) return parsed.error();
    const SignatureFile& file = *parsed;
    bool anyMatch = false;
    VerifyStatus lastStatus = VerifyStatus::Mismatch;
    for (std::size_t i = 0; i < publicKeys.size(); ++i) {
        if (key_id_of(publicKeys[i]) != file.keyId) continue;
        anyMatch = true;
        const VerifyStatus status = ed25519_check(publicKeys[i], message, file.signature);
        if (status == VerifyStatus::Ok) return i;
        lastStatus = status;
    }
    if (!anyMatch) {
        std::string have;
        for (const Ed25519PublicKey& k : publicKeys) have += (have.empty() ? "" : ", ") + key_id_text(key_id_of(k));
        return make_error("The signature was made by key " + key_id_text(file.keyId) + ", and none of the " +
                              std::to_string(publicKeys.size()) + " trusted keys has that id" +
                              (have.empty() ? "." : " (they are " + have + ")."),
                          "The file was signed by a key this program does not trust: it may be a newer release signed with a "
                          "key this version does not know (update FactorIA), or not an official file.");
    }
    return make_error(std::string("The signature of key ") + key_id_text(file.keyId) + " does not verify: " +
                          verify_status_text(lastStatus) + ".",
                      "Do not use the file. Download it and its signature again; if it fails again, it was changed.");
}

}  // namespace fa::crypto
