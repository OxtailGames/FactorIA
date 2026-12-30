// What the Profiler's Network tab shows (docs/editor/EDITOR_REVIEW.md, "Network"): rates made from what
// `net.info` and `net.stats` answer, of this editor's game or of a linked device's, so that an agent that calls the
// two commands reads the same numbers. No window.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/tooling/live_host.h"

namespace fa::editor {

enum class NetSort { Name, Rate, Total };

// One machine the session talks to: the server's peers, or a client's server.
struct NetPeerRow {
    std::string who;   // "peer 1", "peer 2 (watching)", "server", else the transport's name and the connection
    std::string path;  // how its datagrams travel
    double rttMs = 0, lossPercent = 0;
    double inPerSecond = 0, outPerSecond = 0;  // bytes on the wire
    double statePerSecond = 0;                 // server: bytes of values sent to this peer
    bool connection = false;                   // net.stats has a row for it: the four wire numbers are measured
};

struct NetEntityRow {
    std::uint32_t netId = 0;
    std::string entity;
    int owner = 0;
    double perSecond = 0;     // bytes of values, sent (server) or received (client)
    std::uint64_t bytes = 0;  // since the session started
};

struct NetFieldRow {
    std::uint32_t netId = 0;
    std::string entity, field;
    double perSecond = 0;
    std::uint64_t bytes = 0;
};

struct NetTotals {
    double inPerSecond = 0, outPerSecond = 0;
    double correctionsPerSecond = 0, rollbacksPerSecond = 0, stallsPerSecond = 0;
    bool corrections = false, rollbacks = false;  // the session counts them (prediction; a match)
};

class NetworkModel {
public:
    static constexpr double kWindowSeconds = 2.0;  // a rate is the average over about this long
    static constexpr std::size_t kMaxEntities = 4096, kMaxFields = 64, kMaxPeers = 128;  // read of an answer

    // One reading, `seconds` from any clock that only goes forward. `info` is net.info's answer and `stats` net.stats'
    // (either may be anything: a device's words). A role that changes or a tick that goes back starts over.
    void add(double seconds, const Json& info, const Json& stats);
    void clear();

    // "off", "server" or "client"; "" before the first reading.
    std::string role() const;
    // Why there is no session, from net.info ("" when there is one, or nothing was said).
    std::string disconnected() const;

    NetTotals totals() const;
    std::vector<NetPeerRow> peers() const;
    // The `top` entities (fields) that cost the most, or first by name; ties in the order of their net ids.
    std::vector<NetEntityRow> entities(NetSort sort, std::size_t top) const;
    std::vector<NetFieldRow> fields(NetSort sort, std::size_t top) const;

private:
    struct Connection {
        std::string path;
        double rttMs = 0, lossPercent = 0, received = 0, sent = 0;
    };
    struct Peer {
        std::uint32_t id = 0;
        bool watching = false;
        double stateBytes = 0, ackMs = 0;
        std::string path, key;  // key: of its Connection, "" without one
    };
    struct Entity {
        std::string id;
        int owner = 0;
        double bytes = 0;
        std::map<std::string, double> fields;
    };
    struct Sample {
        double seconds = 0, tick = 0;
        std::string role, disconnected;
        std::map<std::pair<std::string, std::uint32_t>, Connection> connections;  // by transport and id
        std::vector<Peer> peers;
        std::map<std::uint32_t, Entity> entities;  // by net id
        double corrections = 0, rollbacks = 0, stalls = 0;
        bool hasCorrections = false, hasRollbacks = false;
        bool counted = false;  // net.stats was asked too: the sample has the connections' traffic
    };

    // The oldest reading of the window and the newest one; nullptr, nullptr without two.
    std::pair<const Sample*, const Sample*> window() const;

    std::deque<Sample> samples_;
};

// Asks one machine for net.info and net.stats every kEvery seconds and feeds a model. It never waits: a linked device's
// answer is taken on a later tick.
class NetworkFeed {
public:
    static constexpr double kEvery = 0.5;
    static constexpr double kTimeout = 15.0;    // then the call is cancelled and asked again
    static constexpr double kAnswerPoll = 0.1;  // how soon an answer that is waited for is looked for

    // Sends one command without arguments; the call may be done already (this editor's own engine).
    using Ask = std::function<std::shared_ptr<DeviceCall>(const std::string& command)>;

    // `seconds` as in NetworkModel::add. Without `stats` only net.info is asked (whether there is a session); the first
    // tick that wants net.stats after one that did not asks at once.
    void tick(double seconds, const Ask& ask, NetworkModel& model, bool stats = true);
    // Seconds from `seconds` until tick() has something to do: the next look for an answer, or the next question.
    double until_next(double seconds) const;
    // Forgets a call that is waited for (another source is chosen).
    void reset();
    // Why the last reading failed ("" when it did not).
    const std::string& error() const { return error_; }

private:
    std::shared_ptr<DeviceCall> info_, stats_;
    double asked_ = 0, next_ = 0;
    bool stats_wanted_ = false;  // by the last question
    std::string error_;
};

}  // namespace fa::editor
