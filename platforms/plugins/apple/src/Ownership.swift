// `ownership.get` (docs/platform/PLATFORM_API.md, "Ownership"): whether the player owns this app and which DLC, from StoreKit 2's
// AppTransaction (the App Store's signed record that this Apple Account got this app) and the non-consumable entitlements.
//
// What AppTransaction says and what it does not: it exists for every app the App Store delivered, free or paid, and carries no
// family-sharing flag (that exists on a Transaction of an in-app purchase, not on the app), so a verified one answers kind "purchased"
// and the game's validator, which reads the JWS, can refine it. It carries no nonce: the server's answer carries the game's.
import Foundation
import StoreKit

enum Ownership {
    /// What `ownership.get` answers, from the parts StoreKit gave. Pure, so the answer's shape is tested without a store.
    static func answer(_ record: AppRecord, jws: String?, dlc: [String]) -> JSONObject {
        var out: JSONObject = ["source": "appstore"]
        // A revoked record (refunded, or the family-sharing licence taken away) is a clear "no"; one that did not verify on the device
        // is "cannot tell" (a modified device says that too): the proof still goes to the server, which checks the JWS itself.
        if record.verified {
            out["owned"] = !record.revoked
            out["kind"] = record.revoked ? "unknown" : "purchased"
        } else {
            out["owned"] = NSNull()
            out["kind"] = "unknown"
        }
        out["dlc"] = dlc.sorted().map { ["id": $0, "owned": true] as JSONObject }
        if let jws = jws, !jws.isEmpty { out["proof"] = ["kind": "appTransaction", "token": jws] as JSONObject }
        return out
    }

    /// The facts of an AppTransaction the answer depends on.
    struct AppRecord {
        let verified: Bool
        let revoked: Bool
    }

    static func get() async throws -> JSONObject {
        guard #available(iOS 16.0, macOS 13.0, *) else {
            throw Failure(.unavailable, "ownership.get is unavailable: AppTransaction needs iOS 16 or macOS 13",
                          hint: "Older systems have no signed record of the app in StoreKit; the game carries on without an ownership answer.")
        }
        return try await read()
    }

    @available(iOS 16.0, macOS 13.0, *)
    private static func read() async throws -> JSONObject {
        let result: VerificationResult<AppTransaction>
        do {
            result = try await AppTransaction.shared
        } catch {
            throw storeKitFailure(error, doing: "reading the app's AppTransaction")
        }
        let record: AppRecord
        switch result {
        case .verified(let transaction):
            record = AppRecord(verified: true, revoked: appRevoked(transaction, jws: result.jwsRepresentation))
        case .unverified(_, let error):
            Host.shared.log(2, "the AppTransaction of this app did not verify on the device (\(error)): ownership is unknown, the proof goes to the validator")
            record = AppRecord(verified: false, revoked: false)
        }

        // The DLC the player owns: verified, not revoked non-consumables. The ids are the App Store's product ids.
        var dlc: [String] = []
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement, transaction.productType == .nonConsumable,
                  transaction.revocationDate == nil else { continue }
            if !dlc.contains(transaction.productID) { dlc.append(transaction.productID) }
            if dlc.count >= maxDlc { break }
        }
        return answer(record, jws: result.jwsRepresentation, dlc: dlc)
    }

    /// Whether the App Store revoked the app (a refund or a family-sharing change). `AppTransaction.revocationDate` is
    /// only in the SDK of Xcode 27 and later (back-deployed to iOS 16); built with an older Xcode, the same field is read
    /// from the verified JWS payload (`appRevocationDate`, milliseconds).
    @available(iOS 16.0, macOS 13.0, *)
    static func appRevoked(_ transaction: AppTransaction, jws: String) -> Bool {
        #if compiler(>=6.4)
        return transaction.revocationDate != nil
        #else
        return jwsPayloadHas(jws, key: "appRevocationDate")
        #endif
    }

    /// Whether the payload (the middle part) of a compact JWS holds a non-null `key`.
    static func jwsPayloadHas(_ jws: String, key: String) -> Bool {
        let parts = jws.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3 else { return false }
        var b64 = parts[1].replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while b64.count % 4 != 0 { b64.append("=") }
        guard let data = Data(base64Encoded: b64),
              let payload = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let value = payload[key] else { return false }
        return !(value is NSNull)
    }

    /// The engine accepts 1024 DLC entries; the answer stops there.
    static let maxDlc = 1024
}
