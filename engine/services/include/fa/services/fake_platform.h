// The fake platform backend: a deterministic, in-memory store for headless runs, `factoria test` and development
// (docs/platform/PLATFORM_API.md, "The fake store, and testing with it"). It offers every service, keeps everything in memory (nothing reaches a
// real store, nothing is written to disk) and never reads the clock: the same requests always give the same answers.
//
// Test hooks: respond() scripts the next answers of a method (a cancelled purchase, a network error), emit() sends an
// event as the store would, set_signed_in() / set_delay_frames() change how it behaves, state() shows everything it
// holds and every request it got, reset() starts over. The `platform.*` commands and `game.platform` in tests are
// these functions.
#pragma once

#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/services/lobby.h"
#include "fa/services/platform.h"

namespace fa {

class FakeBackend final : public PlatformBackend {
public:
    FakeBackend();
    ~FakeBackend() override;

    std::string name() const override { return none_ ? "none" : "fake"; }
    // The store services (platform_services_all(): ownership.get answers owned, kind "purchased", source "fake") and "http" (http.fetch: answered from what respond() scripted, never from the network).
    std::vector<std::string> services() const override {
        if (none_) return {};
        std::vector<std::string> all = platform_services_all();
        all.push_back("http");
        all.push_back("lobbies");
        return all;
    }
    void attach(const PlatformSink& sink) override { sink_ = sink; }
    void request(std::uint64_t id, const std::string& method, const Json& args, const PlatformSink& sink) override;
    void frame() override;

    // Queues `times` scripted answers for `method` (first in, first out, one per request). `answer` is
    //   {"error": code, "message"?, "hint"?}   reject with that error (code: one of platform_error_codes())
    //   {"result": value}                      resolve with exactly that value
    //   any other object                       shallow-merged into the default result: {"status": "cancelled"}
    // http.fetch has no default answer: a request nobody scripted is rejected "network", so a test never depends on a server. Its
    // default result for a merge is {status: 200, headers: {}, text: ""}, and {"json": value} sets text to the JSON of the value
    // (and a content-type header).
    // A scripted answer changes the fake's state only when it is a success the default would also apply: a cancelled
    // purchase owns nothing.
    Result<void> respond(const std::string& method, const Json& answer, int times = 1);
    // Sends an event to the game as the store would. A "purchase" with status "purchased" also records an unfinished
    // transaction (missing transactionId / receipt are made up).
    Result<void> emit(const std::string& event, const Json& data);
    // Takes a purchase back, as a refund does: the product leaves restore() (and its unfinished transaction is dropped), and
    // the game gets the "purchase" event a real backend sends: {status: "revoked", productId, transactionId, receipt}. A
    // product the player does not own (and no unfinished transaction of it) is an error naming the owned ones.
    Result<void> revoke(const std::string& productId);
    // What the fake shows for ads (docs/PLATFORM.md, "Ads"). `outcome` decides every ads.showRewarded until changed: "watched"
    // (rewarded), "closedEarly" (the player closed the ad: not rewarded), "consentRefused" (also sets gdpr and tracking to
    // "denied") and "noFill" (no ad to show: ads.available is false). `gdpr`: "granted", "denied", "notRequired" or "unknown";
    // `tracking`: "authorized", "denied", "notDetermined", "restricted" or "notRequired". An empty string leaves that one as it
    // is. A refused GDPR consent makes every ad end "consentRefused" and ads.available false, whatever the outcome.
    // `privacyOptions` ("required", "notRequired" or "unknown") is what ads.consent answers for the privacy options form: with
    // "required", ads.privacyOptions "shows" the form (counted in state().ads.privacyShown) and answers {shown: true}.
    Result<void> set_ad(const std::string& outcome, const std::string& gdpr = {}, const std::string& tracking = {},
                        const std::string& privacyOptions = {});
    // A guest joins through Remote Play Together, as Steam would tell: remotePlay.sessions lists it and the game gets the "remotePlay"
    // event {status: "connected", session}. `info` is {guestName?, guestId?, deviceName?, formFactor?, resolution?: {width, height}};
    // what is left out is made up ("Guest 1", "fake-guest-1", "Fake device", "computer", 1920 x 1080). Answers the session, with its
    // id (numbered from 1).
    Result<Json> connect_guest(const Json& info);
    // The guest with this session id leaves: the game gets {status: "disconnected", session} (the session as it was). An id that
    // is not connected is an error naming the connected ones.
    Result<Json> disconnect_guest(long long sessionId);
    // The time the fake gives to the next cloud.save, in Unix seconds, and that cloud.stat then reports as `modified`. It starts at
    // kCloudClockStart (2026-01-01T00:00:00Z) and goes up by one second with every save, so saves are ordered without the wall
    // clock; a test sets it to say that a save happened at another time. Negative values are refused.
    Result<void> set_cloud_clock(long long unixSeconds);
    long long cloud_clock() const { return cloudClock_; }
    static constexpr long long kCloudClockStart = 1767225600;
    // Fresh state: signed in, no delay, nothing scripted, nothing unlocked or bought, an empty request log, no guests; transactions
    // and integrity tokens are numbered from 1 again and the cloud clock starts over.
    void reset();
    // Not signed in: every method but player.signIn answers "notSignedIn". Sends a `player` event when it changes.
    void set_signed_in(bool signedIn);
    bool signed_in() const { return signedIn_; }
    // Behave as the "none" backend (no service, every call rejects `unavailable`, signIn answers signed out) until reset().
    // Call PlatformServices::refresh_backend() afterwards so `has` follows.
    void set_none(bool none) { none_ = none; }
    // Where this fake's lobbies are. Its own unless set: two engines of one process given the same Hub see each other's,
    // as two players of one store do. reset() leaves the lobby this fake is in.
    void set_lobbies(std::shared_ptr<lobby::Hub> hub);
    // Answers are held for this many engine frames (0 = answered inside request, so a promise resolves at once).
    void set_delay_frames(int frames);
    int delay_frames() const { return delay_; }

    // {player, signedIn, delayFrames, frame, achievements: {id: {unlocked, progress}}, stats: {id: value},
    //  leaderboards: {id: best}, cloud: {key: text}, cloudModified: {key: unixSeconds}, cloudClock, remotePlay: [session], owned: [productId], unfinished: [{transactionId, productId, receipt}],
    //  presence: {text, data}, ads: {outcome, gdpr, tracking, privacyOptions, privacyShown, shown, rewarded}, scripted: {method: queued}, held: n, calls: [{seq, frame, method, args, answered, ok?,
    //  result? | error?, scripted?}], callsDropped}. `frame` counts frames since the fake was made or reset.
    Json state() const;

private:
    void leave_lobbies();

    std::shared_ptr<lobby::Hub> lobbies_;
    std::uint64_t lobbyConnection_ = 0;  // 0: not connected

    struct Outcome {
        bool ok = true;
        Json result;
        PlatformError error;
        std::function<void(const Json& finalResult)> commit;  // applies the state change, given the answer that is sent
    };
    struct Scripted {
        Json answer;
        int times = 1;
    };
    struct Held {
        std::uint64_t id, seq, due;
        std::string method;
        Json args;
    };
    struct Achievement {
        bool unlocked = false;
        double progress = 0.0;
    };
    struct Transaction {
        std::string transactionId, productId, receipt;
    };

    void answer(std::uint64_t id, std::uint64_t seq, const std::string& method, const Json& args);
    Outcome compute(const std::string& method, const Json& args);
    Json* log_entry(std::uint64_t seq);

    PlatformSink sink_;
    bool signedIn_ = true;
    bool none_ = false;
    int delay_ = 0;
    std::uint64_t frames_ = 0, seq_ = 0, nextTx_ = 1, nextIntegrity_ = 1, callsDropped_ = 0;
    std::map<std::string, std::deque<Scripted>> scripted_;
    std::vector<Held> held_;
    std::map<std::string, Achievement> achievements_;
    std::map<std::string, double> stats_;
    std::map<std::string, long long>
        bests_;  // by board: the id, then "@" and the period's key for a daily or weekly board
    std::string adOutcome_ = "watched", gdpr_ = "granted", tracking_ = "authorized", privacyOptions_ = "notRequired";
    long long adsShown_ = 0, adsRewarded_ = 0, adsPrivacyShown_ = 0;
    std::map<std::string, std::string> cloud_;
    std::map<std::string, long long> cloudModified_;  // key -> Unix seconds of its last save
    long long cloudClock_ = kCloudClockStart;
    std::vector<Json> guests_;  // the sessions connected through Remote Play Together
    long long nextGuest_ = 1;
    std::map<std::string, Transaction> owned_;  // by product id: non-consumables and subscriptions
    std::vector<Transaction> unfinished_;
    Json presence_;
    std::deque<Json> log_;
};

}  // namespace fa
