// Public-key code of fa/core/pubkey.h on bytes that somebody else wrote: the strict DER reader and its caps, X.509
// certificates, SubjectPublicKeyInfo, PEM and base64, certificate chains against a pinned root, and the signature checks
// (ECDSA raw and DER, RSA PKCS#1 v1.5) with fixed keys. Almost every random input is refused early; the seeds are real
// certificates and keys, so the mutations reach the extension, name and signature code.
//
// Input: byte 0 picks the reader (0 DER walk and base64/PEM text, 1 certificate and chain, 2 public key and signature
// checks, any other value the DER walk), the rest is the data.
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/pubkey.h"
#include "fuzz_support.h"

namespace {

using namespace fa::crypto;

Bytes unhex(std::string_view hexText) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2) {
        auto nib = [](char c) { return c <= '9' ? c - '0' : c - 'a' + 10; };
        out.push_back(std::uint8_t((nib(hexText[i]) << 4) | nib(hexText[i + 1])));
    }
    return out;
}

// The root certificate and the two public keys of the test PKI of engine/core/tests/pubkey_vectors.h.
const char* const kRootEc =
    "308201e230820169a003020102020101300a06082a8648ce3d0403033039310b30090603550406130255533110300e06"
    "0355040a0c07464120546573743118301606035504030c0f4641205465737420526f6f74204543301e170d3236313130"
    "313030303030305a170d3436313130313030303030305a3039310b30090603550406130255533110300e060355040a0c"
    "07464120546573743118301606035504030c0f4641205465737420526f6f742045433076301006072a8648ce3d020106"
    "052b81040022036200045129fa429032333c2cb050562d091032da1529959315c70fdbe3e72ce9f70128448823d28360"
    "ffdb5b68a1260f3b0396fd49d872c6093717c4567d555928efc0fe55d2a896bd08f17f0eb93e0dfd1680841cf5388836"
    "a400fe366e25021be8dca345304330120603551d130101ff040830060101ff020101300e0603551d0f0101ff04040302"
    "0106301d0603551d0e04160414f82028f93900897607beb09ed78296d133a295e2300a06082a8648ce3d040303036700"
    "306402300b195700ff753fdfced7476d893b25834116b52ed3d7bbe480b75cbe49df974c61f0c058a979658a73419585"
    "43640c15023070aa1904f0de273bfad88caf10b3b879989137e9e2f404f6f44c802bcebfae0b7ab10f1b52154b8ffde3"
    "c7b8b1557887";
const char* const kSpkiEc =
    "3059301306072a8648ce3d020106082a8648ce3d030107034200045603722cadc70f0c4efe3451e68a5235b666d791af"
    "dc59142df3c4a5d0f021681f9cd0982ccdc1bd83981be984293def357f9259761e4a0bdcd538dba67f93c9";
const char* const kSpkiRsa =
    "30820122300d06092a864886f70d01010105000382010f003082010a0282010100af0c9ce90ac4cc6819d2c04a7ac80e"
    "a3dea9e20e639e4a96269c178314335956a89045bd8c491dbcb8e6b8d54ceb628c22f413a0a5796893b6a735a5c1f538"
    "f9f3fbf651264b7f241a173f9bb77e8c8eb1adeee745e8bd5413fddd6e16c23a2538208aa075836d6bcbb68888b09984"
    "e104a2097161f6a61d4d41adbb754d1930072193500562d0927be79af368118bd8e6e2b18438fb529833bc180d06a948"
    "0b44ea44ec2417b23028726ff6047645ae7ff6d3086dc2e3ff831b32b4a4add7996a394300d04e76df86d84138c5c934"
    "3787b997b9ad09607bfdc6f12356afea7e0c77d7394b5026818380e7c3a8559937069bf3c437ee9c790f736b1e5a9abd"
    "230203010001";

void walk(ByteView der, int depth) {
    auto parts = der_children(DerElement{0x30, der, der});
    if (!parts || depth > 6) return;
    for (const DerElement& e : *parts) {
        (void)der_oid_text(e);
        (void)der_unsigned_integer(e);
        if (e.tag & 0x20) walk(e.content, depth + 1);
    }
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    static const Bytes root = unhex(kRootEc);
    static const auto ecKey = public_key_from_spki(unhex(kSpkiEc));
    static const auto rsaKey = public_key_from_spki(unhex(kSpkiRsa));
    static const std::int64_t now = unix_time_utc(2027, 1, 15, 12, 0, 0);
    if (size == 0 || !ecKey || !rsaKey) return 0;
    const ByteView body(data + 1, size - 1);
    const std::string_view text = fa::fuzz::as_text(data + 1, size - 1);

    switch (data[0]) {
        case 1: {
            auto cert = parse_certificate(body);
            if (cert) (void)verify_certificate_signature(*cert, *ecKey);
            // The input as the leaf under the test root, and as a chain of its own bytes cut in two.
            const std::vector<Bytes> chain{Bytes(body.begin(), body.end())};
            (void)verify_chain(chain, root, now);
            const std::size_t half = body.size() / 2;
            const std::vector<Bytes> two{Bytes(body.begin(), body.begin() + half),
                                         Bytes(body.begin() + half, body.end())};
            (void)verify_chain(two, root, now);
            break;
        }
        case 2: {
            (void)public_key_from_spki(body);
            const std::size_t half = body.size() / 2;
            const ByteView message = body.subspan(0, half), sig = body.subspan(half);
            (void)ecdsa_verify(*ecKey, HashAlg::Sha256, message, sig, EcdsaFormat::Raw);
            (void)ecdsa_verify(*ecKey, HashAlg::Sha256, message, sig, EcdsaFormat::Der);
            (void)ecdsa_verify_digest(*ecKey, message, sig, EcdsaFormat::Der);
            (void)rsa_pkcs1_verify(*rsaKey, HashAlg::Sha256, message, sig);
            (void)rsa_pkcs1_verify(*rsaKey, HashAlg::Sha1, message, sig);
            break;
        }
        default: {
            (void)der_validate(body);
            auto one = der_read(body);
            if (one) walk(one->content, 0);
            (void)base64url_decode(text);
            (void)base64_decode_strict(text);
            (void)pem_decode(text, "CERTIFICATE");
            (void)public_key_from_pem(text);
            break;
        }
    }
    return 0;
}
