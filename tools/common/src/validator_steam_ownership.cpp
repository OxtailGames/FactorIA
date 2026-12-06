// The steamTicket judge of POST /v1/ownership (docs/platform/PLATFORM_VALIDATOR.md, "Ownership proofs";
// docs/platform/PLATFORM_VALIDATOR_STORES.md, "Steam"): the Steam plugin's platform.ownership() sends a web API session ticket that
// it asked Steam for with the request's nonce as its identity, and this judge asks Steam two things with the publisher key:
//
//   1. ISteamUserAuth/AuthenticateUserTicket (steam_resolve_ticket, identity = the nonce): whose ticket is it? Steam only accepts
//      the ticket for the identity it was made for, so a ticket made for another request (or by a game that did not use this nonce)
//      is refused: that binds the proof to this request.
//   2. ISteamUser/CheckAppOwnership/v2 for that SteamID and the "steam" section's appId: does the account have a licence?
//
// The ticket is a bearer credential until it expires and is never logged or journaled (the route keeps its SHA-256).
#include <algorithm>
#include <chrono>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_integrity.h"
#include "validator_steam_api.h"

namespace fa {

namespace {

constexpr long long kDlcBudgetMs =
    8000;  // all the DLC lookups of one proof together (the game's validator.timeoutMs defaults to 10 s)
constexpr std::size_t kMaxDlcApps = 64;  // one CheckAppOwnership call each: a bound on the work of one request

std::string clip(const std::string& text, std::size_t most) {
    return text.size() <= most ? text : text.substr(0, most) + "...";
}

bool is_app_id(const std::string& text) {
    return !text.empty() && text.size() <= 12 && text.find_first_not_of("0123456789") == std::string::npos;
}

class SteamTicketJudge final : public IntegrityJudge {
public:
    std::string kind() const override { return "steamTicket"; }
    // store() stays "": a Steam purchase is confirmed by Steam's own order, so this judge is for ownership proofs only. A ticket is the
    // same text until Steam expires it, and it was made for one request: one use.
    bool single_use() const override { return true; }

    Result<void> configure(const Json& section, const std::string& pointer,
                           const IntegrityConfigContext& context) override {
        static const std::vector<std::string> keys = {"dlcAppIds"};
        if (!section.is_object())
            return make_error(pointer + ": the steamTicket section must be an object, got " + clip(section.dump(), 40) +
                                  ".",
                              "Write \"steamTicket\": {} or \"steamTicket\": {\"dlcAppIds\": [\"1234560\"]}.");
        for (auto it = section.begin(); it != section.end(); ++it)
            if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
                return make_error(pointer + "/" + it.key() + ": unknown key of the steamTicket judge.",
                                  did_you_mean(it.key(), keys) +
                                      " The only key is dlcAppIds (the app ids of the DLC to look up).");
        if (const auto it = section.find("dlcAppIds"); it != section.end()) {
            if (!it->is_array())
                return make_error(
                    pointer + "/dlcAppIds: must be a list of Steam app ids, got " + clip(it->dump(), 40) + ".",
                    "Write [\"1234560\", \"1234561\"]: the app id of each DLC, as text or as a whole number.");
            if (it->size() > kMaxDlcApps)
                return make_error(
                    pointer + "/dlcAppIds: " + std::to_string(it->size()) + " app ids; at most " +
                        std::to_string(kMaxDlcApps) + " are looked up.",
                    "Each DLC costs one request to Steam for every ownership proof: list only the DLC the game "
                    "checks.");
            for (std::size_t i = 0; i < it->size(); ++i) {
                const Json& e = (*it)[i];
                std::string id;
                if (e.is_string())
                    id = e.get<std::string>();
                else if (e.is_number_integer() && e.get<long long>() > 0)
                    id = std::to_string(e.get<long long>());
                if (!is_app_id(id))
                    return make_error(
                        pointer + "/dlcAppIds/" + std::to_string(i) + ": " + clip(e.dump(), 40) +
                            " is not a Steam app id.",
                        "An app id is the digits of the DLC's store page address (store.steampowered.com/app/"
                        "<digits>), for example \"1234560\".");
                if (std::find(dlcAppIds_.begin(), dlcAppIds_.end(), id) != dlcAppIds_.end())
                    return make_error(pointer + "/dlcAppIds/" + std::to_string(i) + ": the app id " + id +
                                          " is listed twice.",
                                      "Remove one of them.");
                dlcAppIds_.push_back(std::move(id));
            }
        }
        const SteamService* service = context.checkers ? steam_service(*context.checkers) : nullptr;
        if (!service)
            return make_error(
                pointer + ": the steamTicket judge needs an enabled \"steam\" section, and there is none.",
                "Add {\"steam\": {\"appId\": \"480\", \"publisherKeyEnv\": \"STEAM_PUBLISHER_KEY\"}} to validator.json "
                "(the publisher key is what asks Steam who owns the app), or remove \"steamTicket\".");
        if (dlcAppIds_.empty())
            FA_WARN("validator", "integrity.steamTicket lists no dlcAppIds: every ownership answer says dlc [] and "
                                 "replaces the device's own "
                                 "DLC list, so DLC the game checks with platform.ownership() will read as not owned");
        checkers_ = context.checkers;
        return {};
    }

    std::string describe() const override {
        return "Steam session tickets (made for the request's nonce) are resolved with AuthenticateUserTicket, then "
               "CheckAppOwnership says whether the account has the app" +
               (dlcAppIds_.empty() ? std::string() : " and which of " + std::to_string(dlcAppIds_.size()) + " DLC");
    }

    IntegrityOutcome judge(const IntegrityRequest& request) const override {
        if (request.token.empty())
            return IntegrityOutcome::refused(CheckRefusal{
                "invalid_proof", "The proof has no token.",
                "Send the ticket the steam plugin's platform.ownership() returns as its proof (hex).", false, 400});
        const SteamService* service = checkers_ ? steam_service(*checkers_) : nullptr;
        if (!service)
            return IntegrityOutcome::refused(CheckRefusal{"store_not_configured",
                                                          "The \"steam\" section of this validator is switched off.",
                                                          "Enable it in validator.json.", false, 403});
        IntegrityVerdict v;
        v.kind = kind();
        v.ownershipKind = "unknown";
        if (request.expectedNonce.empty()) {
            // A ticket is bound to its request by the identity it was made for: with no nonce there is nothing to check it against.
            v.problem = "nonce_missing";
            v.fields = Json::object({{"checks", Json::object({{"identity", false}})}});
            return IntegrityOutcome::judged(std::move(v));
        }
        const SteamTicketResult who = service->resolve_ticket(request.token, request.expectedNonce);
        if (!who.ok()) {
            if (who.refusal.code != "invalid_ticket") return IntegrityOutcome::refused(who.refusal);
            // Steam says no without saying why a ticket for another identity is no: the two look the same, so the hint teaches both.
            std::string message = "Steam does not accept this proof's ticket";
            message += who.steamReason.empty() ? "." : ": " + who.steamReason + ".";
            return IntegrityOutcome::refused(CheckRefusal{"invalid_proof", std::move(message),
                                                          "The ticket must be fresh and made for THIS request: the "
                                                          "steam plugin asks Steam for it with the nonce of "
                                                          "platform.ownership() as its identity, so a ticket made for "
                                                          "another nonce, or by a plugin that did not get one, "
                                                          "is refused. Ask platform.ownership() again.",
                                                          false, 403});
        }
        const SteamOwnershipResult found = service->check_app_ownership(who.steamId, service->app_id());
        if (!found.ok()) return IntegrityOutcome::refused(found.refusal);
        const SteamAppOwnership& own = *found.ownership;
        Json dlc = Json::array();
        // One Steam call per DLC, one after the other: all of them share one budget, checked before each call, so a slow Steam
        // fails the proof (retryable) instead of making every DLC call. A call already started can still take its own time-out,
        // so a game with many DLC raises validator.timeoutMs (PLATFORM_VALIDATOR_STORES.md, Steam).
        const SteamHooks hooks = steam_hooks();
        const auto now_ms = [&hooks]() -> long long {
            return hooks.clockMs ? hooks.clockMs()
                                 : std::chrono::duration_cast<std::chrono::milliseconds>(
                                       std::chrono::steady_clock::now().time_since_epoch())
                                       .count();
        };
        const long long budgetMs = hooks.ownershipBudgetMs > 0 ? hooks.ownershipBudgetMs : kDlcBudgetMs;
        const long long startedMs = now_ms();
        for (const std::string& id : dlcAppIds_) {
            if (now_ms() - startedMs > budgetMs) {
                FA_WARN("validator",
                        "Steam checker: the DLC lookups of one ownership proof took more than {} ms (stopped before "
                        "app {})",
                        budgetMs, id);
                return IntegrityOutcome::refused(CheckRefusal{
                    "store_unavailable", "Steam answered too slowly to look up every DLC.",
                    "Nothing was accepted: ask platform.ownership() again. If it keeps happening, list fewer DLC in "
                    "integrity.steamTicket.dlcAppIds of validator.json (each one is a call to Steam).",
                    true, 503});
            }
            // The device's list is replaced by this one: a DLC that could not be asked about must not read as "not owned".
            const SteamOwnershipResult extra = service->check_app_ownership(who.steamId, id);
            if (!extra.ok()) return IntegrityOutcome::refused(extra.refusal);
            dlc.push_back(Json::object({{"id", id}, {"owned", extra.ownership->ownsApp}}));
        }
        v.valid = true;
        v.trusted = true;
        v.owned = own.ownsApp;
        const bool lent = !own.ownerSteamId.empty() && own.ownerSteamId != who.steamId;
        if (!own.ownsApp)
            v.ownershipKind = "unknown";
        else if (lent)
            v.ownershipKind = "familyShared";
        else
            v.ownershipKind = own.permanent ? "purchased" : "free";  // a free weekend, a timed trial, a free licence
        v.dlc = std::move(dlc);
        Json f = Json::object();
        f["steamId"] = who.steamId;
        f["appId"] = service->app_id();
        f["permanent"] = own.permanent;
        f["siteLicense"] = own.siteLicense;
        f["timedTrial"] = own.timedTrial;
        if (lent) f["ownerSteamId"] = own.ownerSteamId;
        if (!own.timestamp.empty()) f["licenseSince"] = own.timestamp;
        f["checks"] = Json::object({{"ticket", true}, {"identity", true}, {"ownsApp", own.ownsApp}});
        v.fields = std::move(f);
        return IntegrityOutcome::judged(std::move(v));
    }

private:
    const ValidatorCheckers* checkers_ = nullptr;
    std::vector<std::string> dlcAppIds_;
};

}  // namespace

void register_steam_ticket_judge(ValidatorJudges& judges) {
    judges.add_factory("steamTicket", [] { return std::make_unique<SteamTicketJudge>(); });
}

}  // namespace fa
