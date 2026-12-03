#include "fa/tooling/rsa_sign.h"

#include <memory>
#include <span>

#include "fa/core/detail/bignum.h"
#include "fa/core/json.h"

namespace fa {

using crypto::Bytes;
using crypto::ByteView;
using namespace crypto::detail;

namespace {

void wipe_bytes(Bytes& b) {
    if (!b.empty()) crypto::secure_zero(b.data(), b.size());
    b.clear();
}

Error key_error(std::string message, std::string hint) { return Error{std::move(message), std::move(hint)}; }

// Everything the signing computes with, on the heap and overwritten by the destructor. The numbers are `Num`s (kMaxLimbs limbs
// each, zero above their value); `L` is the length of the modulus in limbs and `H` the length of each prime.
struct Work {
    Num n{}, p{}, q{}, dp{}, dq{}, qinv{}, e{}, m{}, r{}, rinv{}, c{}, s{}, pm2{}, qm2{}, t1{}, t2{}, t3{}, t4{};
    Mont mn, mp, mq;
    std::size_t L = 0, H = 0, k = 0, nBits = 0, pBits = 0, qBits = 0, eBits = 0;

    Work() = default;
    Work(const Work&) = delete;
    Work& operator=(const Work&) = delete;
    ~Work() { crypto::secure_zero(this, sizeof(*this)); }

    Result<void> load(const RsaPrivateKey& key);
    // out (L limbs) = the number that is `sp` mod p and `sq` mod q (Garner's formula).
    void garner(Limb* out, const Limb* sp, const Limb* sq);
    // out = `base`^(p - 2) mod p for a number below p (plain, not Montgomery): the inverse by Fermat's little theorem.
    void invert_mod_p(Limb* out, const Limb* base, bool useQ);
};

Result<void> Work::load(const RsaPrivateKey& key) {
    const std::string hintKey =
        "Use a PKCS#8 or PKCS#1 RSA key of 2048 to 4096 bits made by `openssl genpkey -algorithm RSA`.";
    L = num_from_be(n, key.modulus);
    if (L == 0) return key_error("the RSA modulus is larger than 4096 bits", hintKey);
    nBits = num_bits(n.data(), L);
    if (nBits < 2048 || nBits > 4096)
        return key_error("the RSA key has " + std::to_string(nBits) + " bits",
                         "Only keys of 2048 to 4096 bits are supported.");
    if (!(n[0] & 1)) return key_error("the RSA modulus is even", "The key is damaged.");
    k = (nBits + 7) / 8;
    if (key.exponent.size() > 4 || key.exponent.empty())
        return key_error("the RSA public exponent is not a number of up to 32 bits",
                         "The key is damaged or unusual; make a new one.");
    num_from_be(e, key.exponent);
    eBits = num_bits(e.data(), 1);
    if (!(e[0] & 1) || e[0] < 3)
        return key_error("the RSA public exponent is not an odd number of 3 or more", "The key is damaged.");

    H = num_from_be(p, key.p);
    const std::size_t hq = num_from_be(q, key.q);
    if (H == 0 || hq == 0 || H != hq || 2 * H > kMaxLimbs)
        return key_error("the RSA key's two primes do not have the same size",
                         "A normal RSA key has two primes of the same length.");
    // Mont::init rejects even numbers and 1; p and q are then odd and above 1.
    if (!mp.init(p.data(), H) || !mq.init(q.data(), H))
        return key_error("an RSA prime is even or too small", "The key is damaged.");
    if (num_cmp_vartime(p.data(), q.data(), H) == 0)
        return key_error("the RSA key's two primes are equal", "The key is damaged.");
    pBits = num_bits(p.data(), H);
    qBits = num_bits(q.data(), H);

    const std::size_t hdp = num_from_be(dp, key.dp), hdq = num_from_be(dq, key.dq), hqi = num_from_be(qinv, key.qinv);
    if (hdp == 0 || hdq == 0 || hqi == 0 || hdp > H || hdq > H || hqi > H ||
        num_cmp_vartime(dp.data(), p.data(), H) >= 0 || num_cmp_vartime(dq.data(), q.data(), H) >= 0 ||
        num_cmp_vartime(qinv.data(), p.data(), H) >= 0)
        return key_error("the RSA key's CRT numbers do not fit its primes", "The key is damaged.");
    // n must be p * q
    Num prod{};
    num_mul_full(prod.data(), p.data(), H, q.data(), H);
    if (num_cmp_vartime(prod.data(), n.data(), 2 * H) != 0)
        return key_error("the RSA key's modulus is not the product of its primes", "The key is damaged.");
    if (!mn.init(n.data(), L)) return key_error("the RSA modulus cannot be used", "The key is damaged.");
    mn.mark_secret();
    mp.mark_secret();
    mq.mark_secret();
    pm2 = p;
    num_sub_small(pm2.data(), H, 2);
    qm2 = q;
    num_sub_small(qm2.data(), H, 2);
    return {};
}

void Work::garner(Limb* out, const Limb* sp, const Limb* sq) {
    // h = qinv * (sp - sq mod p) mod p; out = sq + h * q
    mp.to_mont(t1.data(), sq);  // sq < 2^(32 H): the Montgomery product reduces it mod p
    mp.from_mont(t1.data(), t1.data());
    mp.sub(t2.data(), sp, t1.data());
    mp.to_mont(t2.data(), t2.data());
    mp.to_mont(t3.data(), qinv.data());
    mp.mul(t2.data(), t2.data(), t3.data());
    mp.from_mont(t2.data(), t2.data());
    Num prod{};
    num_mul_full(prod.data(), t2.data(), H, q.data(), H);
    Num sqExt{};
    for (std::size_t i = 0; i < H; ++i) sqExt[i] = sq[i];
    num_add(prod.data(), prod.data(), sqExt.data(), 2 * H);
    for (std::size_t i = 0; i < L; ++i) out[i] = prod[i];
    crypto::secure_zero(&prod, sizeof prod);
    crypto::secure_zero(&sqExt, sizeof sqExt);
}

void Work::invert_mod_p(Limb* out, const Limb* base, bool useQ) {
    const Mont& mont = useQ ? mq : mp;
    const Num& exp = useQ ? qm2 : pm2;
    const std::size_t bits = useQ ? qBits : pBits;
    Num b{};
    mont.reduce(b.data(), base, L);  // `base` is the blinding number r, fresh for each signature
    mont.to_mont(b.data(), b.data());
    mont.pow(out, b.data(), exp.data(), H, bits);
    mont.from_mont(out, out);
    crypto::secure_zero(&b, sizeof b);
}

constexpr std::uint8_t kSha256DigestInfo[] = {0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01,
                                              0x65, 0x03, 0x04, 0x02, 0x01, 0x05, 0x00, 0x04, 0x20};

constexpr std::uint8_t kSha1DigestInfo[] = {0x30, 0x21, 0x30, 0x09, 0x06, 0x05, 0x2b, 0x0e,
                                            0x03, 0x02, 0x1a, 0x05, 0x00, 0x04, 0x14};

// Reads the nine numbers of an RSAPrivateKey (PKCS#1) from the SEQUENCE `seq`.
Result<RsaPrivateKey> from_pkcs1(const crypto::DerElement& seq) {
    auto kids = crypto::der_children(seq);
    if (!kids) return key_error("the RSA private key is not valid DER: " + kids.error().message, kids.error().hint);
    if (kids->size() < 9)
        return key_error("the RSA private key has " + std::to_string(kids->size()) + " numbers where 9 are needed",
                         "The data is not a PKCS#1 RSAPrivateKey.");
    std::vector<Bytes> nums;
    struct Wipe {
        std::vector<Bytes>& v;
        ~Wipe() {
            for (Bytes& b : v) wipe_bytes(b);
        }
    } wipe{nums};
    for (std::size_t i = 0; i < 9; ++i) {
        auto v = crypto::der_unsigned_integer((*kids)[i]);
        if (!v)
            return key_error("the RSA private key's number " + std::to_string(i) +
                                 " is not valid: " + v.error().message,
                             v.error().hint);
        nums.push_back(std::move(*v));
    }
    if (kids->size() > 9 || nums[0] != Bytes{0})
        return key_error(
            "the RSA private key is a multi-prime key or has an unknown version",
            "Only two-prime keys (version 0) are supported; make one with `openssl genpkey -algorithm RSA`.");
    RsaPrivateKey key;
    key.modulus = std::move(nums[1]);
    key.exponent = std::move(nums[2]);
    // nums[3] is the private exponent d: not needed with the CRT numbers
    key.p = std::move(nums[4]);
    key.q = std::move(nums[5]);
    key.dp = std::move(nums[6]);
    key.dq = std::move(nums[7]);
    key.qinv = std::move(nums[8]);
    auto w = std::make_unique<Work>();
    if (auto r = w->load(key); !r) return r.error();
    return key;
}

}  // namespace

RsaPrivateKey::RsaPrivateKey(RsaPrivateKey&& other) noexcept
    : modulus(std::move(other.modulus)), exponent(std::move(other.exponent)), p(std::move(other.p)),
      q(std::move(other.q)), dp(std::move(other.dp)), dq(std::move(other.dq)), qinv(std::move(other.qinv)) {
    other.modulus.clear();
    other.exponent.clear();
}

RsaPrivateKey& RsaPrivateKey::operator=(RsaPrivateKey&& other) noexcept {
    if (this != &other) {
        wipe_bytes(p);
        wipe_bytes(q);
        wipe_bytes(dp);
        wipe_bytes(dq);
        wipe_bytes(qinv);
        modulus = std::move(other.modulus);
        exponent = std::move(other.exponent);
        p = std::move(other.p);
        q = std::move(other.q);
        dp = std::move(other.dp);
        dq = std::move(other.dq);
        qinv = std::move(other.qinv);
        other.modulus.clear();
        other.exponent.clear();
    }
    return *this;
}

RsaPrivateKey::~RsaPrivateKey() {
    wipe_bytes(p);
    wipe_bytes(q);
    wipe_bytes(dp);
    wipe_bytes(dq);
    wipe_bytes(qinv);
}

crypto::PublicKey RsaPrivateKey::public_key() const {
    crypto::PublicKey pub;
    pub.kind = crypto::KeyKind::Rsa;
    pub.rsaModulus = modulus;
    pub.rsaExponent = exponent;
    return pub;
}

Result<RsaPrivateKey> rsa_private_key_from_der(ByteView der) {
    auto top = crypto::der_read_one(der);
    if (!top) return key_error("the RSA private key is not valid DER: " + top.error().message, top.error().hint);
    if (top->tag != crypto::kDerSequence)
        return key_error("the RSA private key is not a DER SEQUENCE",
                         "Expected a PKCS#8 or PKCS#1 private key in DER.");
    auto kids = crypto::der_children(*top);
    if (!kids) return key_error("the RSA private key is not valid DER: " + kids.error().message, kids.error().hint);
    // PKCS#8: SEQUENCE { INTEGER 0, SEQUENCE { OID, params }, OCTET STRING { RSAPrivateKey } }
    if (kids->size() >= 3 && (*kids)[1].tag == crypto::kDerSequence && (*kids)[2].tag == crypto::kDerOctetString) {
        auto algKids = crypto::der_children((*kids)[1]);
        if (!algKids || algKids->empty())
            return key_error("the private key's algorithm identifier is not valid", "The data is damaged.");
        auto oid = crypto::der_oid_text((*algKids)[0]);
        if (!oid)
            return key_error("the private key's algorithm identifier is not valid: " + oid.error().message,
                             oid.error().hint);
        if (*oid != "1.2.840.113549.1.1.1")
            return key_error("the private key is for the algorithm " + *oid + ", not RSA (1.2.840.113549.1.1.1)",
                             "Only RSA keys are supported here; an EC key cannot sign an RS256 token.");
        auto inner = crypto::der_read_one((*kids)[2].content);
        if (!inner)
            return key_error("the RSA private key inside the PKCS#8 wrapper is not valid DER: " + inner.error().message,
                             inner.error().hint);
        if (inner->tag != crypto::kDerSequence)
            return key_error("the RSA private key inside the PKCS#8 wrapper is not a SEQUENCE", "The data is damaged.");
        return from_pkcs1(*inner);
    }
    return from_pkcs1(*top);
}

Result<RsaPrivateKey> rsa_private_key_from_pem(std::string_view pem) {
    for (const char* label : {"PRIVATE KEY", "RSA PRIVATE KEY"}) {
        if (pem.find(std::string("-----BEGIN ") + label + "-----") == std::string_view::npos) continue;
        auto der = crypto::pem_decode(pem, label);
        if (!der) return key_error("the PEM private key is not valid: " + der.error().message, der.error().hint);
        struct Wipe {
            Bytes& b;
            ~Wipe() { wipe_bytes(b); }
        } wipe{*der};
        return rsa_private_key_from_der(*der);
    }
    if (pem.find("-----BEGIN ENCRYPTED PRIVATE KEY-----") != std::string_view::npos)
        return key_error(
            "the PEM private key is encrypted",
            "Decrypt it first: `openssl pkcs8 -in key.pem -out key.plain.pem` (it asks for the password).");
    auto none = crypto::pem_decode(pem, "PRIVATE KEY");  // its error names the blocks that are there
    return key_error("no RSA private key found in the PEM text: " + none.error().message,
                     "A key file starts with '-----BEGIN PRIVATE KEY-----'.");
}

namespace {

// The signature of RSASSA-PKCS1-v1_5 (RFC 8017, 8.2.1) over a digest that the caller computed, with the DigestInfo prefix of
// its hash. Everything below the encoding is the same for every hash.
Result<Bytes> sign_pkcs1_digest(const RsaPrivateKey& key, ByteView digestInfoPrefix, ByteView digest) {
    auto w = std::make_unique<Work>();
    if (auto r = w->load(key); !r) return r.error();
    const std::size_t L = w->L, H = w->H, k = w->k;

    // The encoded message: 00 01 FF..FF 00 DigestInfo (public: it comes from the message)
    Bytes em(k, 0xff);
    const std::size_t tLen = digestInfoPrefix.size() + digest.size();
    em[0] = 0x00;
    em[1] = 0x01;
    em[k - tLen - 1] = 0x00;
    std::copy(digestInfoPrefix.begin(), digestInfoPrefix.end(), em.begin() + std::ptrdiff_t(k - tLen));
    std::copy(digest.begin(), digest.end(), em.end() - std::ptrdiff_t(digest.size()));
    num_from_be(w->m, em);

    // Blinding number r and its inverse mod n: r^-1 mod p and mod q by Fermat, joined by Garner. r is below 2^(8 (k - 1)), so
    // below n.
    bool blinded = false;
    for (int attempt = 0; attempt < 8 && !blinded; ++attempt) {
        Bytes rnd(k, 0);
        if (auto rr = crypto::random_bytes(std::span<std::uint8_t>(rnd.data() + 1, k - 1)); !rr) {
            wipe_bytes(rnd);
            return key_error("the operating system gave no random bytes for the signature's blinding: " +
                                 rr.error().message,
                             rr.error().hint);
        }
        w->r.fill(0);
        num_from_be(w->r, rnd);
        wipe_bytes(rnd);
        if (num_is_zero(w->r.data(), L)) continue;
        Num ip{}, iq{};
        w->invert_mod_p(ip.data(), w->r.data(), false);
        w->invert_mod_p(iq.data(), w->r.data(), true);
        w->rinv.fill(0);
        w->garner(w->rinv.data(), ip.data(), iq.data());
        crypto::secure_zero(&ip, sizeof ip);
        crypto::secure_zero(&iq, sizeof iq);
        // r * r^-1 must be 1 (it is not when r shares a factor with n, which has no practical chance)
        w->mn.to_mont(w->t1.data(), w->r.data());
        w->mn.to_mont(w->t2.data(), w->rinv.data());
        w->mn.mul(w->t1.data(), w->t1.data(), w->t2.data());
        w->mn.from_mont(w->t1.data(), w->t1.data());
        Limb diff = w->t1[0] ^ 1;
        for (std::size_t i = 1; i < L; ++i) diff |= w->t1[i];
        blinded = diff == 0;
    }
    if (!blinded)
        return key_error("no usable blinding number was found", "This should never happen; the key may be damaged.");

    // c = m * r^e mod n
    w->mn.to_mont(w->t1.data(), w->r.data());
    w->mn.pow(w->t2.data(), w->t1.data(), w->e.data(), 1, w->eBits);
    w->mn.to_mont(w->t3.data(), w->m.data());
    w->mn.mul(w->t3.data(), w->t3.data(), w->t2.data());
    w->mn.from_mont(w->c.data(), w->t3.data());

    // sp = c^dp mod p, sq = c^dq mod q
    Num sp{}, sq{}, work{};
    w->mp.reduce(work.data(), w->c.data(), L);
    w->mp.to_mont(work.data(), work.data());
    w->mp.pow(sp.data(), work.data(), w->dp.data(), H, w->pBits);
    w->mp.from_mont(sp.data(), sp.data());
    w->mq.reduce(work.data(), w->c.data(), L);
    w->mq.to_mont(work.data(), work.data());
    w->mq.pow(sq.data(), work.data(), w->dq.data(), H, w->qBits);
    w->mq.from_mont(sq.data(), sq.data());
    crypto::secure_zero(&work, sizeof work);

    // s = Garner(sp, sq) * r^-1 mod n
    w->s.fill(0);
    w->garner(w->s.data(), sp.data(), sq.data());
    crypto::secure_zero(&sp, sizeof sp);
    crypto::secure_zero(&sq, sizeof sq);
    w->mn.to_mont(w->t1.data(), w->s.data());
    w->mn.to_mont(w->t2.data(), w->rinv.data());
    w->mn.mul(w->t1.data(), w->t1.data(), w->t2.data());
    w->mn.from_mont(w->s.data(), w->t1.data());

    // Check with the public exponent before anything leaves
    w->mn.to_mont(w->t1.data(), w->s.data());
    w->mn.pow(w->t2.data(), w->t1.data(), w->e.data(), 1, w->eBits);
    w->mn.from_mont(w->t2.data(), w->t2.data());
    if (num_cmp_vartime(w->t2.data(), w->m.data(), L) != 0)
        return key_error("the signature did not verify with the key's own public exponent, so it was discarded",
                         "The key's CRT numbers (p, q, dp, dq, qinv) do not belong to its modulus, or the computation "
                         "was disturbed; "
                         "use an unmodified key.");
    Bytes out(k);
    if (!num_to_be(w->s.data(), L, out.data(), k))
        return key_error("internal error: the signature does not fit the modulus", "Report this.");
    return out;
}

}  // namespace

Result<Bytes> rsa_sign_pkcs1_sha256(const RsaPrivateKey& key, ByteView message) {
    const crypto::Digest digest = crypto::sha256(message);
    return sign_pkcs1_digest(key, ByteView(kSha256DigestInfo, sizeof kSha256DigestInfo),
                             ByteView(digest.data(), digest.size()));
}

Result<Bytes> rsa_sign_pkcs1_sha1(const RsaPrivateKey& key, ByteView message) {
    const crypto::Digest1 digest = crypto::sha1(message);
    return sign_pkcs1_digest(key, ByteView(kSha1DigestInfo, sizeof kSha1DigestInfo),
                             ByteView(digest.data(), digest.size()));
}

Result<std::string> jwt_sign_rs256(const RsaPrivateKey& key, std::string_view claimsJson, std::string_view kid) {
    auto claims = parse_json(claimsJson, "JWT claims");
    if (!claims) return key_error("the JWT claims are not valid JSON: " + claims.error().message, claims.error().hint);
    if (!claims->is_object())
        return key_error(
            "the JWT claims are not a JSON object",
            "Give an object such as {\"iss\":\"...\",\"scope\":\"...\",\"aud\":\"...\",\"iat\":0,\"exp\":0}.");
    Json header = Json::object();
    header["alg"] = "RS256";
    header["typ"] = "JWT";
    if (!kid.empty()) header["kid"] = std::string(kid);
    const std::string headerText = header.dump();  // compact, keys in the order they were added
    const auto asBytes = [](std::string_view s) { return Bytes(s.begin(), s.end()); };
    const std::string signingInput =
        crypto::base64url_encode(asBytes(headerText)) + "." + crypto::base64url_encode(asBytes(claimsJson));
    auto sig = rsa_sign_pkcs1_sha256(key, asBytes(signingInput));
    if (!sig) return sig.error();
    return signingInput + "." + crypto::base64url_encode(*sig);
}

}  // namespace fa
