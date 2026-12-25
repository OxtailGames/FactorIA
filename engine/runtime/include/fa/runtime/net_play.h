// Several players of one game in one process (docs/MULTIPLAYER.md, "Playing with several"): a server engine and N client
// engines, headless, joined by memory links, stepped one after the other on a clock they share, with the delay, jitter and
// loss asked for. What `play.auto {clients}` and the `net.testSession` of the tests (net_play_test) run
// on.
//
// The links are the harness's: while a session exists, the game's own net.host takes them instead of opening a socket, a
// room or an announcement (its options and its mode count), and net.join opens nothing.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <set>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/platform/net/transport.h"

namespace fa {
class Engine;
}

namespace fa::net {

inline constexpr int kNetPlayMaxClients = 8;
inline constexpr int kNetPlayMaxMatchClients = 3;  // a rollback or lockstep match has at most 4 players
inline constexpr double kNetPlayMaxDelayMs = 2000.0;
inline constexpr double kNetPlayMaxLoss = 0.9;
inline constexpr std::size_t kNetPlayHistory = 60;  // server values kept per field, to compare a client with

struct NetPlayOptions {
    int clients = 0;         // 1..kNetPlayMaxClients
    std::string mode;        // "replicate", "rollback" or "lockstep", for a game that does not call net.host itself
    double delayMs = 0;      // one way, on every link, in each direction
    double jitterMs = 0;     // the delay varies by up to this
    double loss = 0;         // 0..kNetPlayMaxLoss
    std::uint64_t seed = 1;  // of the delays and losses
};

// What is wrong with the options, with a JSON pointer: before anything is started.
Result<void> net_play_options_error(const NetPlayOptions& options);

// What net.testSession of a game's tests asks for, on the engine that runs the test: {op, ...}. One session per engine.
// op: "start" {clients, mode?, delayMs?, jitterMs?, loss?, seed?}, "hosted", "connect", "step" (the clients take one
// fixed step each, after the server's), "press"/"release" {client, action}, "get" {client, entity}, "status" {client},
// "differences", "close".
Result<Json> net_play_test(Engine& server, const Json& args);

class NetPlaySession {
public:
    // Makes the client engines for `server`, an initialized engine that is in no session: they load its project and the
    // scene it is in, without graphics. Nothing is connected yet.
    static Result<std::unique_ptr<NetPlaySession>> start(Engine& server, const NetPlayOptions& options);
    ~NetPlaySession();  // ends the sessions and shuts the client engines down
    NetPlaySession(const NetPlaySession&) = delete;
    NetPlaySession& operator=(const NetPlaySession&) = delete;

    // Hosts when the game has not (`stepServer`, when given, is called up to kWarmupSteps times first to let it) and joins
    // every client. An error when the game's own net.host failed or the options do not fit its mode.
    Result<void> connect(const std::function<void()>& stepServer);
    static constexpr int kWarmupSteps = 5;

    int clients() const { return static_cast<int>(clients_.size()); }
    Engine& client(int n);  // 1..clients()
    Engine& server() { return server_; }

    // The clock every machine reads; called once per frame with the game time it took.
    void advance(double seconds);
    // Takes the bad network away (the end of a run, before the worlds are compared).
    void clean_network();
    // Records the server's replicated values; a client may be behind by any of the last kNetPlayHistory records.
    void sample();
    // Replicate sessions: what differs between the server's world and each client's: [{client, entity, field,
    // serverValue, clientValue}], or {client, entity, missing|extra: true}. At most `perClient` entries each, in the
    // server's entity order. Entities the server does not send to a client (relevance) are not compared. `totals`, when
    // given, gets how many there were for each client, listed or not.
    Json differences(std::size_t perClient = 20, std::vector<std::size_t>* totals = nullptr) const;

    // Once a frame of a replicate run: what each replicated value did, for traffic().
    void watch();
    // What net.check reads of a finished replicate run: {seconds, clients, entities: [{entity, fields: [{field, bytes,
    // samples, changes, range, step}]}], unseen: [{name, count}]}. `changes` counts the frames a value differed from the
    // frame before, `range` is the widest a number of it went; `unseen` are drawn entities without Networked that the
    // server made during the run and no client has. {} without one.
    Json traffic(double seconds) const;

    // Runs `work` as machine `who` (0 the server, 1.. a client): the warnings and errors logged meanwhile are its own.
    void run_as(int who, const std::function<void()>& work);
    const std::vector<std::string>& logged(int who) const { return logged_[static_cast<std::size_t>(who)]; }

    // "replicate", "rollback" or "lockstep": known after connect().
    std::string mode() const;
    // {clients, mode, delayMs, jitterMs, loss, hostedBy: "game"|"harness", notes: [...]}
    Json describe() const;
    // {client, joined, rttMs?, corrections?, rollbacks?, stalls?, step?, desync?, desyncStep?, disconnected?}; 0 is the
    // server.
    Json status(int who) const;
    // The first desync any machine of a match noticed, "" without one.
    std::string desync() const;

private:
    NetPlaySession(Engine& server, const NetPlayOptions& options);

    struct Sampled {
        std::string entity, field;
        double tolerance = 0;
        std::deque<Json> values;
    };

    struct Watched {
        std::string entity, name, field;
        std::uint64_t bytes = 0, samples = 0, changes = 0;
        double step = 0;
        Json last;
        std::vector<double> low, high;  // of each number of the value
    };

    Engine& server_;
    std::map<std::pair<std::uint32_t, std::size_t>, Watched> watched_;  // by net id and field
    std::set<std::string> loaded_;                                      // drawn entities the server had before the run
    std::vector<Json> played_;  // each client's round trip when the network was made good for the quiet end
    NetPlayOptions options_;
    std::vector<std::unique_ptr<Engine>> clients_;
    std::vector<std::unique_ptr<Transport>> clientEnds_;
    std::shared_ptr<std::uint64_t> clockUs_;
    std::map<std::pair<std::uint32_t, std::size_t>, Sampled> history_;  // by net id and field
    std::vector<std::vector<std::string>> logged_;
    std::vector<std::string> notes_;
    bool hostedByGame_ = false;
    std::string mode_;  // the session's, kept: a match that stops leaves no session to ask
    std::uint64_t logSeq_ = 0;
};

}  // namespace fa::net
