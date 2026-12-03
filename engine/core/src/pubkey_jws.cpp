// JWS compact serialization (RFC 7515) for fa/core/pubkey.h: parse and verify ES256, ES384, RS256.
#include "fa/core/json.h"
#include "pubkey_internal.h"

namespace fa::crypto {

namespace {

constexpr std::size_t kMaxJwsSize = 1u << 20;

std::string_view slice(std::string_view s, std::size_t from, std::size_t to) { return s.substr(from, to - from); }

}  // namespace

Result<Jws> jws_parse(std::string_view compact) {
    if (compact.size() > kMaxJwsSize)
        return make_error("the JWS token is " + std::to_string(compact.size()) + " bytes, more than the 1 MiB accepted",
                          "A signed transaction is a few KB; the text is not a JWS.");
    const std::size_t dot1 = compact.find('.');
    const std::size_t dot2 = dot1 == std::string_view::npos ? dot1 : compact.find('.', dot1 + 1);
    if (dot1 == std::string_view::npos || dot2 == std::string_view::npos ||
        compact.find('.', dot2 + 1) != std::string_view::npos)
        return make_error(
            "the JWS token does not have exactly three parts separated by two dots (header.payload.signature)",
            "A compact JWS is base64url(header).base64url(payload).base64url(signature); this may be a JWE or another "
            "format.");
    Jws jws;
    auto header = base64url_decode(slice(compact, 0, dot1));
    if (!header)
        return make_error("the JWS header is not valid base64url: " + header.error().message, header.error().hint);
    auto payload = base64url_decode(slice(compact, dot1 + 1, dot2));
    if (!payload)
        return make_error("the JWS payload is not valid base64url: " + payload.error().message, payload.error().hint);
    auto signature = base64url_decode(slice(compact, dot2 + 1, compact.size()));
    if (!signature)
        return make_error("the JWS signature is not valid base64url: " + signature.error().message,
                          signature.error().hint);
    jws.header.assign(header->begin(), header->end());
    jws.payload = std::move(*payload);
    jws.signature = std::move(*signature);
    jws.signingInput = std::string(compact.substr(0, dot2));

    auto json = parse_json(jws.header, "JWS header");
    if (!json) return make_error("the JWS header is not valid JSON: " + json.error().message, json.error().hint);
    if (!json->is_object())
        return make_error("the JWS header is not a JSON object", "A JWS header looks like {\"alg\":\"ES256\"}.");
    if (!json->contains("alg") || !(*json)["alg"].is_string())
        return make_error("the JWS header has no \"alg\" string",
                          "Add the signature algorithm, ES256, ES384 or RS256.");
    jws.alg = (*json)["alg"].get<std::string>();
    if (jws.alg != "ES256" && jws.alg != "ES384" && jws.alg != "RS256")
        return make_error("the JWS algorithm \"" + jws.alg + "\" is not accepted",
                          "Only ES256, ES384 and RS256 are accepted; \"none\" and the HMAC algorithms (HS256...) are "
                          "refused on purpose, "
                          "because a token must be checked with a public key the verifier chose.");
    if (json->contains("crit"))
        return make_error(
            "the JWS header has a \"crit\" parameter, which lists extensions this code does not understand",
            "Remove \"crit\" from the header, or do not accept the token.");
    if (json->contains("kid") && (*json)["kid"].is_string()) jws.kid = (*json)["kid"].get<std::string>();
    if (json->contains("x5c")) {
        const Json& arr = (*json)["x5c"];
        if (!arr.is_array() || arr.empty() || arr.size() > 8)
            return make_error("the JWS header's \"x5c\" is not an array of 1 to 8 certificates",
                              "x5c is [leaf, intermediate, ...], each base64 DER.");
        for (std::size_t i = 0; i < arr.size(); ++i) {
            if (!arr[i].is_string())
                return make_error("the JWS header's \"x5c\"[" + std::to_string(i) + "] is not a string",
                                  "Each x5c entry is a base64 DER certificate.");
            auto der = base64_decode_strict(arr[i].get<std::string>());
            if (!der)
                return make_error("the JWS header's \"x5c\"[" + std::to_string(i) +
                                      "] is not valid base64: " + der.error().message,
                                  der.error().hint);
            jws.x5c.push_back(std::move(*der));
        }
    }
    return jws;
}

Result<void> jws_verify(const Jws& jws, const PublicKey& key) {
    const ByteView input = as_bytes(jws.signingInput);
    if (jws.alg == "ES256" || jws.alg == "ES384") {
        const KeyKind want = jws.alg == "ES256" ? KeyKind::EcP256 : KeyKind::EcP384;
        if (key.kind != want)
            return make_error("the token says " + jws.alg + " but the key is not a " +
                                  (want == KeyKind::EcP256 ? "P-256" : "P-384") + " EC key",
                              "The key decides the algorithm: use a key of the curve the token's algorithm needs, or "
                              "refuse the token.");
        return ecdsa_verify(key, jws.alg == "ES256" ? HashAlg::Sha256 : HashAlg::Sha384, input, jws.signature,
                            EcdsaFormat::Raw);
    }
    if (jws.alg == "RS256") {
        if (key.kind != KeyKind::Rsa)
            return make_error("the token says RS256 but the key is not an RSA key",
                              "The key decides the algorithm; refuse the token.");
        return rsa_pkcs1_verify(key, HashAlg::Sha256, input, jws.signature);
    }
    return make_error("the JWS algorithm \"" + jws.alg + "\" is not accepted",
                      "Only ES256, ES384 and RS256 are accepted.");
}

Result<std::vector<Certificate>> jws_verify_x5c(const Jws& jws, ByteView pinnedRootDer, std::int64_t now) {
    if (jws.x5c.empty())
        return make_error("the token's header has no \"x5c\" certificate chain",
                          "Use jws_verify with the key you trust, or reject the token.");
    auto chain = verify_chain(jws.x5c, pinnedRootDer, now);
    if (!chain) return chain.error();
    if (auto r = jws_verify(jws, chain->front().key); !r) return r.error();
    return chain;
}

}  // namespace fa::crypto
