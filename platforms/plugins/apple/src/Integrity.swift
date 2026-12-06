// App Attest (docs/PLATFORM.md, "Apple"): the `integrity` service. `integrity.token {challenge}` answers a token that says "this is
// the genuine app, on a genuine Apple device", for the game's own server (the validator) to check: the plugin only assembles it.
//
// Apple's protocol has two halves. Once per key, `attestKey` makes an attestation object (a CBOR document with Apple's certificate
// chain) bound to a challenge; after that, `generateAssertion` signs a hash with the key, one assertion per request. The plugin keeps
// the key id, the attestation and the challenge it was made for in the keychain, and sends the three of them with every assertion, so a
// server that has not seen the key yet (the first call never got there) can still attest it.
//
// The token is the base64url of this JSON (docs/platform/PLATFORM_APPLE_GOOGLE.md, "App Attest and ownership"):
//   {"v":1,"kind":"appAttest","keyId":"<base64>","attestation":"<base64>","attestationChallenge":"<the text>","assertion":"<base64>"}
// Both clientDataHash values are SHA-256 of the UTF-8 bytes of the challenge text (not of its decoded bytes).
import CryptoKit
import Foundation
#if canImport(DeviceCheck)
import DeviceCheck
#endif
import Security

// ------------------------------------------------------------------------------------------------------------ seams ----
/// What the integrity service needs from DCAppAttestService, so the logic around it runs without a device (App Attest works only
/// on a real iPhone or iPad and, with the entitlement, on a signed Mac app: the tests use a fake).
protocol AppAttestProvider {
    var isSupported: Bool { get }
    func generateKey() async throws -> String
    func attestKey(_ keyId: String, clientDataHash: Data) async throws -> Data
    func generateAssertion(_ keyId: String, clientDataHash: Data) async throws -> Data
}

#if canImport(DeviceCheck)
extension DCAppAttestService: AppAttestProvider {}
#endif

/// Where the key id, the attestation and the challenge live between runs: the keychain in the app, a dictionary in the tests.
protocol SecretStore {
    /// nil when the item is not there. Throws (`unavailable`) when the store cannot be read now (the keychain before the first unlock
    /// after a restart): that is not "no key yet", and a new key made then would be a second one for the same install.
    func read(_ name: String) throws -> Data?
    /// False when the item could not be stored (the keychain refused it).
    func write(_ name: String, _ value: Data) -> Bool
    func remove(_ name: String)
}

/// The keychain, as generic passwords of one service. `AfterFirstUnlockThisDeviceOnly`: the key id is useless on another device (App
/// Attest keys do not travel in a backup), so it must not travel either; a restore finds nothing and makes a new key.
final class KeychainStore: SecretStore {
    private let service: String

    init(service: String = "factoria.appattest") { self.service = service }

    private func query(_ name: String) -> [String: Any] {
        #if os(macOS)
        var q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: name]
        #else
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: name]
        #endif
        #if os(macOS)
        // The data protection keychain (the one iOS has): without it a Mac app uses the file-based login keychain, which asks the
        // player for a password after a lock and has no AfterFirstUnlock class.
        q[kSecUseDataProtectionKeychain as String] = true
        #endif
        return q
    }

    func read(_ name: String) throws -> Data? {
        var q = query(name)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        let status = SecItemCopyMatching(q as CFDictionary, &out)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw KeychainStore.unreadable(status) }
        return out as? Data
    }

    /// Any other answer than "found" and "not there". Only a keychain that is closed for now (errSecInteractionNotAllowed before the
    /// first unlock, errSecAuthFailed) is `unavailable` with "unlock the device"; any other status (-34018 errSecMissingEntitlement: the
    /// app has no keychain access, ...) is a `failed` that names the status, because unlocking changes nothing for it.
    static func unreadable(_ status: OSStatus) -> Failure {
        if status != errSecInteractionNotAllowed && status != errSecAuthFailed {
            return Failure(.failed, "the keychain cannot be read (error \(status)), so the App Attest key cannot be looked up",
                           hint: "The app needs keychain access (a signed app; on macOS a profile with the keychain-access-groups entitlement when "
                               + "sandboxed). Nothing was changed: making a new key now would be a second key for this install, and Apple limits that.")
        }
        return Failure(.unavailable, "the keychain cannot be read now (error \(status)), so the App Attest key cannot be looked up",
                hint: "Unlock the device once after a restart and try again; the keychain stays closed until then. Nothing was changed: "
                    + "making a new key now would be a second key for this install, and Apple limits that.")
    }

    func write(_ name: String, _ value: Data) -> Bool {
        remove(name)
        var q = query(name)
        q[kSecValueData as String] = value
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(q as CFDictionary, nil) == errSecSuccess
    }

    func remove(_ name: String) { SecItemDelete(query(name) as CFDictionary) }
}

// ------------------------------------------------------------------------------------------------------------ token ----
/// The pure parts of the token: hashing, encoding and assembling. No device, no keychain.
enum IntegrityToken {
    /// clientDataHash: SHA-256 of the UTF-8 bytes of the challenge text.
    static func clientDataHash(_ challenge: String) -> Data { Data(SHA256.hash(data: Data(challenge.utf8))) }

    /// URL-safe Base64 without padding.
    static func base64url(_ data: Data) -> String {
        data.base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    /// The token the server reads: base64url of the JSON document in this file's header, keys sorted so two runs write the same text.
    /// The most a validator takes for a token (its `integrityToken` and `proof.token` limit): 16 KB. An App Attest token is about 10 KB.
    static let maxBytes = 16 * 1024

    static func assemble(keyId: String, attestation: Data, attestationChallenge: String, assertion: Data) -> String {
        let document: JSONObject = [
            "v": 1, "kind": "appAttest", "keyId": keyId, "attestation": attestation.base64EncodedString(),
            "attestationChallenge": attestationChallenge, "assertion": assertion.base64EncodedString(),
        ]
        let json = (try? JSONSerialization.data(withJSONObject: document, options: [.sortedKeys, .withoutEscapingSlashes])) ?? Data()
        return base64url(json)
    }
}

let appAttestEntitlement = "com.apple.developer.devicecheck.appattest-environment"

/// DCError.Code raw values (the names differ between SDKs, the numbers do not).
enum AppAttestError {
    static let domain = "com.apple.devicecheck.error"
    static let unknownSystemFailure = 0, featureUnsupported = 1, invalidInput = 2, invalidKey = 3, serverUnavailable = 4

    static func isInvalidKey(_ error: Error) -> Bool {
        let ns = error as NSError
        return ns.domain == domain && ns.code == invalidKey
    }

    /// An App Attest error as a failure that teaches. `action` is what was being done ("making the App Attest key").
    static func failure(_ error: Error, doing action: String) -> Failure {
        if let failure = error as? Failure { return failure }
        let ns = error as NSError
        guard ns.domain == domain else { return foundationFailure(error, doing: action) }
        switch ns.code {
        case featureUnsupported:
            return unsupported(doing: action)
        case serverUnavailable:
            return Failure(.network, "\(action) failed: Apple's App Attest service did not answer",
                           hint: "This is temporary: try again in a moment, and check the internet connection. App Attest asks Apple's servers "
                               + "once per key and the player's device must reach them.")
        case invalidKey:
            return Failure(.failed, "\(action) failed: Apple says the App Attest key is not valid, also after making a new one",
                           hint: "Try again. If it keeps failing, delete the app and install it again.")
        case invalidInput:
            return Failure(.failed, "\(action) failed: App Attest refused its input (\(ns.localizedDescription))",
                           hint: "This is a bug in the plugin: report it (platform.add_backend {\"backend\": \"apple\"} updates it).")
        default:
            return Failure(.failed, "\(action) failed: \(ns.localizedDescription) (App Attest error \(ns.code))",
                           hint: "App Attest needs the app signed with the entitlement com.apple.developer.devicecheck.appattest-environment "
                               + "(`factoria export` writes it: development, production with --release), the App Attest capability on the App ID, "
                               + "and an internet connection. Error 0 is also what a missing entitlement answers.")
        }
    }

    static func unsupported(doing action: String = "integrity.token") -> Failure {
        Failure(.unavailable, "\(action) is unavailable: App Attest is not supported on this device",
                hint: "App Attest works on a real iPhone or iPad (not the Simulator), and on a Mac from macOS 14 with a signed, sandboxed "
                    + "app; older devices and some managed devices do not offer it. Test on a device, and let the game carry on without a "
                    + "token where integrity is optional (platform.has(\"integrity\") is true, the answer is the rejection).")
    }
}

// ----------------------------------------------------------------------------------------------------------- service ----
/// One App Attest key per install, attested once. Calls run one at a time: an actor lets a second call start while the first awaits
/// Apple, and two at once would make two keys, so `token` queues them itself.
actor Integrity {
    static let keyName = "keyId", attestationName = "attestation", challengeName = "attestationChallenge"

    private let provider: AppAttestProvider
    private let store: SecretStore
    /// Seconds `attestKey` may take. It is the one call that waits on Apple's servers; the engine gives up on the whole request after 30 s
    /// (Plugin.swift), and a call that hangs here would keep every next call queued behind it, so it has a deadline of its own.
    private let attestSeconds: TimeInterval
    private var busy = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    init(provider: AppAttestProvider, store: SecretStore, attestSeconds: TimeInterval = 25) {
        self.provider = provider
        self.store = store
        self.attestSeconds = attestSeconds
    }

    /// `integrity.token`: the token for this challenge (a nonce from the server).
    func token(challenge: String) async throws -> String {
        if busy { await withCheckedContinuation { waiting.append($0) } }  // the one that ends hands its turn on, busy stays true
        else { busy = true }
        defer { handOn() }
        return try await tokenQueued(challenge)
    }

    private func handOn() {
        if waiting.isEmpty { busy = false } else { waiting.removeFirst().resume() }
    }

    private func tokenQueued(_ challenge: String) async throws -> String {
        guard !challenge.isEmpty else {
            throw Failure(.failed, "integrity.token needs a challenge (a nonce from your server)",
                          hint: "Pass {challenge: \"<16 to 500 characters of URL-safe Base64>\"}; the engine sends it from platform.integrity.token(challenge).")
        }
        guard provider.isSupported else { throw AppAttestError.unsupported() }
        try Task.checkCancellation()  // the engine gave up while this call waited for its turn
        do {
            return try await tokenOnce(challenge)
        } catch where AppAttestError.isInvalidKey(error) {
            // The key is gone (the app was reinstalled and the keychain item stayed, or Apple dropped it): forget everything about it
            // and start again with a new key and a new attestation, once.
            Host.shared.log(1, "App Attest: the stored key is no longer valid; making a new one")
            forget()
            do {
                return try await tokenOnce(challenge)
            } catch {
                throw AppAttestError.failure(error, doing: "making an App Attest token")
            }
        } catch {
            throw AppAttestError.failure(error, doing: "making an App Attest token")
        }
    }

    private func forget() {
        for name in [Integrity.keyName, Integrity.attestationName, Integrity.challengeName] { store.remove(name) }
    }

    private func tokenOnce(_ challenge: String) async throws -> String {
        let keyId: String
        if let data = try store.read(Integrity.keyName), let text = String(data: data, encoding: .utf8), !text.isEmpty {
            keyId = text
        } else {
            keyId = try await provider.generateKey()
            // Stored before the cancellation check: Apple limits the keys of an install, so a key that was made is never thrown away.
            forget()  // an attestation or challenge left from an earlier key does not belong to this one
            guard store.write(Integrity.keyName, Data(keyId.utf8)) else { throw keychainFailure() }
            try Task.checkCancellation()
        }

        let attestation: Data
        let attestedFor: String
        if let data = try store.read(Integrity.attestationName),
           let c = try store.read(Integrity.challengeName).flatMap({ String(data: $0, encoding: .utf8) }), !data.isEmpty, !c.isEmpty {
            attestation = data
            attestedFor = c
        } else {
            attestation = try await attest(keyId, challenge)
            try Task.checkCancellation()  // the engine already answered: do not store what nobody waits for
            attestedFor = challenge
            guard store.write(Integrity.attestationName, attestation), store.write(Integrity.challengeName, Data(challenge.utf8)) else {
                store.remove(Integrity.attestationName)
                throw keychainFailure()
            }
        }

        let assertion = try await provider.generateAssertion(keyId, clientDataHash: IntegrityToken.clientDataHash(challenge))
        try Task.checkCancellation()
        let token = IntegrityToken.assemble(keyId: keyId, attestation: attestation, attestationChallenge: attestedFor, assertion: assertion)
        guard token.utf8.count <= IntegrityToken.maxBytes else {
            throw Failure(.failed, "the App Attest token is \(token.utf8.count) bytes, over the \(IntegrityToken.maxBytes / 1024) KB the validator takes",
                          hint: "A token is about 10 KB (the attestation Apple made is most of it). This one is larger than Apple's documents are: "
                              + "report it with the engine's version; the validator would refuse it with HTTP 400.")
        }
        return token
    }

    /// `attestKey` with a deadline: the answer of Apple, or a `network` failure after `attestSeconds`. A call that hangs is left to finish
    /// (it cannot be stopped) and its late answer is dropped; the key stays, and the next call attests it again.
    private func attest(_ keyId: String, _ challenge: String) async throws -> Data {
        let provider = self.provider
        let hash = IntegrityToken.clientDataHash(challenge)
        let seconds = attestSeconds
        return try await withDeadline(
            seconds,
            Failure(.network, "App Attest: Apple's attestation service did not answer within \(Int(seconds)) seconds",
                    hint: "This is temporary: try again in a moment, and check the internet connection. The key is kept, and the next call attests it.")
        ) { try await provider.attestKey(keyId, clientDataHash: hash) }
    }

    private func keychainFailure() -> Failure {
        Failure(.failed, "App Attest made a key but the keychain would not keep it",
                hint: "Without the stored key id every call would make a new key, and Apple limits that. The app needs keychain access "
                    + "(a signed app; on macOS a profile with the keychain-access-groups entitlement when sandboxed) and the device must be unlocked once after a restart.")
    }
}

/// Lets the first of several racing paths win, once.
private final class Once: @unchecked Sendable {
    private let lock = NSLock()
    private var taken = false
    func claim() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        if taken { return false }
        taken = true
        return true
    }
}

/// Whichever comes first: `work`'s result, or `timeout` thrown after `seconds`. Unlike a task group it does not wait for `work` once the
/// deadline passed (a system call that ignores cancellation would hold the caller for as long as it likes).
func withDeadline<T>(_ seconds: TimeInterval, _ timeout: Failure, _ work: @escaping () async throws -> T) async throws -> T {
    return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<T, Error>) in
        let once = Once()
        let task = Task {
            do {
                let value = try await work()
                if once.claim() { continuation.resume(returning: value) }
            } catch {
                if once.claim() { continuation.resume(throwing: error) }
            }
        }
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + seconds) {
            if once.claim() {
                task.cancel()
                continuation.resume(throwing: timeout)
            }
        }
    }
}

#if canImport(DeviceCheck)
extension Integrity {
    /// The service of the running app: the real DCAppAttestService and the keychain.
    static let shared = Integrity(provider: DCAppAttestService.shared, store: KeychainStore())
}
#endif
