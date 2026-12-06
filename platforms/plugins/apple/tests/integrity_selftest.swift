// Self-test of the Apple plugin's pure parts (run by run_selftest.sh, ctest "apple_plugin_selftest" on a Mac): the App Attest
// token's assembly, the key's life cycle with a fake DCAppAttestService and keychain, the error mapping, and the shape of the
// `ownership.get` answer. App Attest itself needs a real device (the Simulator reports it unsupported): what the device does is
// manual (tools/cli/tests/apple_probe.js).
import Foundation

nonisolated(unsafe) private var checks = 0
nonisolated(unsafe) private var failed = 0

private func check(_ ok: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !ok {
        failed += 1
        print("FAIL line \(line): \(what)")
    }
}

private func dcError(_ code: Int) -> NSError { NSError(domain: AppAttestError.domain, code: code, userInfo: [NSLocalizedDescriptionKey: "dc \(code)"]) }

private final class FakeStore: SecretStore {
    var items: [String: Data] = [:]
    var refuse = false
    var locked = false  // the keychain before the first unlock after a restart: every read fails with something that is not "not found"
    func read(_ name: String) throws -> Data? {
        if locked { throw KeychainStore.unreadable(errSecInteractionNotAllowed) }
        return items[name]
    }
    func write(_ name: String, _ value: Data) -> Bool {
        if refuse { return false }
        items[name] = value
        return true
    }
    func remove(_ name: String) { items[name] = nil }
}

private final class FakeProvider: AppAttestProvider, @unchecked Sendable {
    var isSupported = true
    var keys = 0
    var attests: [(String, Data)] = []
    var assertions: [(String, Data)] = []
    var attestError: Error?
    var assertError: Error?
    var invalidKeys: Set<String> = []  // key ids Apple "forgot": attest and assert answer invalidKey for them
    var delay = false
    var attestHangSeconds = 0.0  // attestKey blocks this long and ignores cancellation, like a system call stuck on the network
    var attestBytes = 0  // when set, attestKey answers this many bytes

    func generateKey() async throws -> String {
        if delay { try await Task.sleep(nanoseconds: 20_000_000) }
        keys += 1
        return "key\(keys)=="
    }
    func attestKey(_ keyId: String, clientDataHash: Data) async throws -> Data {
        if invalidKeys.contains(keyId) { throw dcError(AppAttestError.invalidKey) }
        if attestHangSeconds > 0 { usleep(UInt32(attestHangSeconds * 1_000_000)) }
        if let e = attestError { throw e }
        attests.append((keyId, clientDataHash))
        if attestBytes > 0 { return Data(repeating: 7, count: attestBytes) }
        return Data("attestation-of-\(keyId)".utf8)
    }
    func generateAssertion(_ keyId: String, clientDataHash: Data) async throws -> Data {
        if invalidKeys.contains(keyId) { throw dcError(AppAttestError.invalidKey) }
        if let e = assertError { throw e }
        assertions.append((keyId, clientDataHash))
        return Data("assertion-\(assertions.count)".utf8)
    }
}

private func decode(_ token: String) -> JSONObject {
    var text = token.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
    while text.count % 4 != 0 { text += "=" }
    guard let data = Data(base64Encoded: text) else { return [:] }
    return (try? JSONSerialization.jsonObject(with: data) as? JSONObject) ?? [:]
}

private func failure(_ body: () async throws -> Void) async -> Failure? {
    do {
        try await body()
        return nil
    } catch {
        return AppAttestError.failure(error, doing: "x")
    }
}

private let nonceA = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
private let nonceB = "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"

@main
struct SelfTest {
    static func main() async {
        // ---- the pure parts
        let abc = IntegrityToken.clientDataHash("abc").map { String(format: "%02x", $0) }.joined()
        check(abc == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", "SHA-256 of the text's UTF-8 bytes")
        check(IntegrityToken.base64url(Data([0xfb, 0xff, 0xfe])) == "-__-", "base64url uses - and _ and no padding")
        check(IntegrityToken.base64url(Data([1])) == "AQ", "no padding")
        let manual = IntegrityToken.assemble(keyId: "k==", attestation: Data([1, 2, 3]), attestationChallenge: "c", assertion: Data([4, 5]))
        check(!manual.contains("=") && !manual.contains("+") && !manual.contains("/"), "the token is URL-safe base64 without padding")
        let doc = decode(manual)
        check(doc["v"] as? Int == 1 && doc["kind"] as? String == "appAttest", "v and kind")
        check(doc["keyId"] as? String == "k==" && doc["attestation"] as? String == "AQID" && doc["assertion"] as? String == "BAU=", "fields")
        check(doc["attestationChallenge"] as? String == "c", "the challenge the attestation was made for")
        check(Set(doc.keys) == ["v", "kind", "keyId", "attestation", "attestationChallenge", "assertion"], "no other field")
        check(IntegrityToken.assemble(keyId: "k", attestation: Data([1]), attestationChallenge: "c", assertion: Data([2]))
            == IntegrityToken.assemble(keyId: "k", attestation: Data([1]), attestationChallenge: "c", assertion: Data([2])), "stable text")

        // ---- the first call: a key, an attestation for this challenge, an assertion for it
        do {
            let p = FakeProvider(), s = FakeStore()
            let integrity = Integrity(provider: p, store: s)
            let token = try! await integrity.token(challenge: nonceA)
            let d = decode(token)
            check(p.keys == 1 && p.attests.count == 1 && p.assertions.count == 1, "one key, one attestation, one assertion")
            check(p.attests[0].1 == IntegrityToken.clientDataHash(nonceA), "attestation hash is SHA-256(challenge)")
            check(p.assertions[0].1 == IntegrityToken.clientDataHash(nonceA), "assertion hash is SHA-256(challenge)")
            check(d["keyId"] as? String == "key1==" && d["attestationChallenge"] as? String == nonceA, "token names the key and the first challenge")
            check(Data(base64Encoded: d["attestation"] as? String ?? "") == Data("attestation-of-key1==".utf8), "attestation bytes")
            check(s.items[Integrity.keyName] != nil && s.items[Integrity.attestationName] != nil && s.items[Integrity.challengeName] != nil, "all three stored")

            // ---- the second call: the same key and attestation, a new assertion for the new challenge
            let second = decode(try! await integrity.token(challenge: nonceB))
            check(p.keys == 1 && p.attests.count == 1 && p.assertions.count == 2, "no second key, no second attestation")
            check(p.assertions[1].1 == IntegrityToken.clientDataHash(nonceB), "assertion for the new challenge")
            check(second["attestationChallenge"] as? String == nonceA && second["attestation"] as? String == d["attestation"] as? String,
                  "the cached attestation goes again with the challenge it was made for")
            check(second["assertion"] as? String != d["assertion"] as? String, "a new assertion")

            // ---- a new run of the app finds the key in the store
            let again = Integrity(provider: p, store: s)
            _ = try! await again.token(challenge: nonceB)
            check(p.keys == 1 && p.attests.count == 1, "the key survives a restart")
        }

        // ---- a key Apple forgot (reinstall): a new key, a new attestation, one retry
        do {
            let p = FakeProvider(), s = FakeStore()
            let integrity = Integrity(provider: p, store: s)
            _ = try! await integrity.token(challenge: nonceA)
            p.invalidKeys = ["key1=="]
            let d = decode(try! await integrity.token(challenge: nonceB))
            check(p.keys == 2 && d["keyId"] as? String == "key2==", "a new key after invalidKey")
            check(d["attestationChallenge"] as? String == nonceB, "attested again, for the new challenge")
            check(p.attests.count == 2 && p.attests[1].0 == "key2==", "the new key is attested")
            check(String(data: s.items[Integrity.keyName] ?? Data(), encoding: .utf8) == "key2==", "the new key is stored")
        }
        // ---- invalidKey that persists is reported, once retried
        do {
            let p = FakeProvider(), s = FakeStore()
            p.attestError = dcError(AppAttestError.invalidKey)
            let f = await failure { _ = try await Integrity(provider: p, store: s).token(challenge: nonceA) }
            check(f?.code == .failed && p.keys == 2, "invalidKey twice is `failed` after one retry (keys: \(p.keys))")
        }
        // ---- the server of Apple is down: retryable, the key stays
        do {
            let p = FakeProvider(), s = FakeStore()
            p.attestError = dcError(AppAttestError.serverUnavailable)
            let integrity = Integrity(provider: p, store: s)
            let f = await failure { _ = try await integrity.token(challenge: nonceA) }
            check(f?.code == .network && f?.hint?.contains("try again") == true, "serverUnavailable is `network` with a hint")
            check(s.items[Integrity.keyName] != nil && s.items[Integrity.attestationName] == nil, "the key is kept, nothing is half-stored")
            p.attestError = nil
            _ = try! await integrity.token(challenge: nonceB)
            check(p.keys == 1 && p.attests.count == 1, "the retry attests the same key")
        }
        // ---- unsupported device, bad input, other errors, keychain refusal
        do {
            let p = FakeProvider(), s = FakeStore()
            p.isSupported = false
            let f = await failure { _ = try await Integrity(provider: p, store: s).token(challenge: nonceA) }
            check(f?.code == .unavailable && f?.hint?.contains("Simulator") == true, "unsupported is `unavailable` and says Simulator")
            check(p.keys == 0, "no key is made on an unsupported device")
            p.isSupported = true
            let e = await failure { _ = try await Integrity(provider: p, store: s).token(challenge: "") }
            check(e?.code == .failed && e?.message.contains("challenge") == true, "an empty challenge is refused")
            p.attestError = dcError(AppAttestError.featureUnsupported)
            let u = await failure { _ = try await Integrity(provider: p, store: FakeStore()).token(challenge: nonceA) }
            check(u?.code == .unavailable, "featureUnsupported is `unavailable`")
            p.attestError = dcError(AppAttestError.unknownSystemFailure)
            let k = await failure { _ = try await Integrity(provider: p, store: FakeStore()).token(challenge: nonceA) }
            check(k?.code == .failed && k?.hint?.contains("entitlement") == true, "error 0 says to check the entitlement")
            p.attestError = dcError(AppAttestError.invalidInput)
            let i = await failure { _ = try await Integrity(provider: p, store: FakeStore()).token(challenge: nonceA) }
            check(i?.code == .failed, "invalidInput is `failed`")
            let missing = KeychainStore.unreadable(-34018)
            check(missing.code == .failed && missing.hint?.contains("keychain access") == true,
                  "a keychain error other than a locked device is `failed` with the entitlement hint")
            check(KeychainStore.unreadable(errSecInteractionNotAllowed).code == .unavailable, "a locked keychain is `unavailable`")
            let refusing = FakeStore()
            refusing.refuse = true
            p.attestError = nil
            let r = await failure { _ = try await Integrity(provider: p, store: refusing).token(challenge: nonceA) }
            check(r?.code == .failed && r?.message.contains("keychain") == true, "a keychain that refuses is reported")
            check(AppAttestError.isInvalidKey(dcError(AppAttestError.invalidKey)) && !AppAttestError.isInvalidKey(dcError(4)), "isInvalidKey")
            check(!AppAttestError.isInvalidKey(NSError(domain: "other", code: 3)), "another domain with code 3 is not invalidKey")
        }
        // ---- a keychain that cannot be read now (locked before the first unlock) is not "no key yet": no new key, a clear failure
        do {
            let p = FakeProvider(), s = FakeStore()
            let integrity = Integrity(provider: p, store: s)
            _ = try! await integrity.token(challenge: nonceA)
            s.locked = true
            let f = await failure { _ = try await integrity.token(challenge: nonceB) }
            check(f?.code == .unavailable && f?.message.contains("keychain") == true && f?.hint?.contains("Unlock the device once") == true,
                  "a locked keychain is `unavailable` and says to unlock the device once")
            check(p.keys == 1 && p.attests.count == 1 && p.assertions.count == 1, "nothing is made or asked of Apple while the keychain is locked")
            s.locked = false
            _ = try! await integrity.token(challenge: nonceB)
            check(p.keys == 1 && p.attests.count == 1, "once unlocked the same key and attestation are found")
        }
        // ---- a slow attestKey has a deadline of its own, and the call behind it is not stuck
        do {
            let p = FakeProvider(), s = FakeStore()
            p.attestHangSeconds = 3.0  // far above the deadline, so a loaded machine cannot make the two meet
            let integrity = Integrity(provider: p, store: s, attestSeconds: 0.3)
            let started = Date()
            let f = await failure { _ = try await integrity.token(challenge: nonceA) }
            let took = Date().timeIntervalSince(started)
            check(f?.code == .network && f?.message.contains("did not answer") == true, "a slow attestKey is `network`")
            check(took < 2.0, "the caller is not held until the slow call ends (took \(took))")
            check(s.items[Integrity.keyName] != nil && s.items[Integrity.attestationName] == nil, "the key is kept, nothing is half-stored")
            p.attestHangSeconds = 0
            let d = decode(try! await integrity.token(challenge: nonceB))
            check(d["keyId"] as? String == "key1==" && p.keys == 1, "the next call attests the same key")
            try? await Task.sleep(nanoseconds: 3_300_000_000)  // the slow call ends and its answer is dropped
            check(String(data: s.items[Integrity.challengeName] ?? Data(), encoding: .utf8) == nonceB, "the late answer changed nothing")
        }
        // ---- a call the engine gave up on (its task was cancelled) stops before it makes a key
        do {
            let p = FakeProvider(), s = FakeStore()
            p.delay = true
            let integrity = Integrity(provider: p, store: s)
            let task = Task { try await integrity.token(challenge: nonceA) }
            task.cancel()
            let f = await failure { _ = try await task.value }
            check(f != nil && p.keys == 0 && s.items.isEmpty, "a cancelled call makes and stores nothing")
        }
        // ---- a token over the 16 KB a validator takes is refused here, with a message, not by the server with a 400
        do {
            let p = FakeProvider(), s = FakeStore()
            p.attestBytes = 20_000
            let f = await failure { _ = try await Integrity(provider: p, store: s).token(challenge: nonceA) }
            check(f?.code == .failed && f?.message.contains("16 KB") == true, "a token over 16 KB is `failed` and says so")
            p.attestBytes = 7_000  // a real attestation is about 5 KB: its token is about 10 KB
            let token = try! await Integrity(provider: p, store: FakeStore()).token(challenge: nonceA)
            check(token.utf8.count > 9_000 && token.utf8.count <= IntegrityToken.maxBytes, "a token of the usual size goes out (\(token.utf8.count) bytes)")
        }
        // ---- two calls at once make one key
        do {
            let p = FakeProvider(), s = FakeStore()
            p.delay = true
            let integrity = Integrity(provider: p, store: s)
            async let a = integrity.token(challenge: nonceA)
            async let b = integrity.token(challenge: nonceB)
            _ = try! await (a, b)
            check(p.keys == 1 && p.attests.count == 1, "concurrent calls share one key (keys: \(p.keys))")
        }

        // ---- the ownership answer
        let ok = Ownership.answer(Ownership.AppRecord(verified: true, revoked: false), jws: "a.b.c", dlc: ["z", "a"])
        check(ok["owned"] as? Bool == true && ok["kind"] as? String == "purchased" && ok["source"] as? String == "appstore", "verified: owned, purchased, appstore")
        let proof = ok["proof"] as? JSONObject
        check(proof?["kind"] as? String == "appTransaction" && proof?["token"] as? String == "a.b.c", "the proof is the JWS")
        let dlc = ok["dlc"] as? [JSONObject] ?? []
        check(dlc.count == 2 && dlc[0]["id"] as? String == "a" && dlc[0]["owned"] as? Bool == true, "dlc sorted, owned")
        check(ok["verified"] == nil, "the plugin never says verified")
        let revoked = Ownership.answer(Ownership.AppRecord(verified: true, revoked: true), jws: "a.b.c", dlc: [])
        check(revoked["owned"] as? Bool == false && revoked["kind"] as? String == "unknown", "revoked: not owned")
        let unverified = Ownership.answer(Ownership.AppRecord(verified: false, revoked: false), jws: "a.b.c", dlc: [])
        check(unverified["owned"] is NSNull && unverified["proof"] != nil, "unverified on the device: unknown, proof still sent")
        check(Ownership.answer(Ownership.AppRecord(verified: true, revoked: false), jws: nil, dlc: [])["proof"] == nil, "no JWS, no proof")
        // The revocation read from the JWS payload, as an app built with an Xcode older than 27 does.
        func jws(_ payload: String) -> String {
            let b64 = Data(payload.utf8).base64EncodedString().replacingOccurrences(of: "+", with: "-")
                .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
            return "h.\(b64).s"
        }
        check(Ownership.jwsPayloadHas(jws("{\"appRevocationDate\":1700000000000,\"x\":\"?>\"}"), key: "appRevocationDate"),
              "revocation date in the payload: revoked")
        check(!Ownership.jwsPayloadHas(jws("{\"bundleId\":\"a.b\"}"), key: "appRevocationDate"), "no revocation date: not revoked")
        check(!Ownership.jwsPayloadHas(jws("{\"appRevocationDate\":null}"), key: "appRevocationDate"), "null: not revoked")
        check(!Ownership.jwsPayloadHas("not a jws", key: "appRevocationDate"), "not a JWS: not revoked")
        let text = Json.text(ok)
        check(text.contains("\"owned\":true") && text.contains("appTransaction"), "serialises")

        print("\(checks - failed)/\(checks) checks passed")
        exit(failed == 0 ? 0 : 1)
    }
}
