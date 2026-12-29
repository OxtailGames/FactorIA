#include "network_model.h"

#include <algorithm>
#include <cmath>
#include <mutex>
#include <tuple>

namespace fa::editor {

namespace {

// A device's answer is data: any type may be where a number or a text belongs.
double number_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    if (it == object.end() || !it->is_number()) return 0.0;
    const double value = it->get<double>();
    return std::isfinite(value) ? std::clamp(value, 0.0, 1e15) : 0.0;
}

std::string text_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

std::uint32_t id_of(const Json& object, const char* key) {
    return static_cast<std::uint32_t>(std::min(number_of(object, key), 4294967295.0));
}

int owner_of(const Json& object) { return static_cast<int>(std::min(number_of(object, "owner"), 1000000.0)); }

// The objects of `object[key]`, at most `most` of them.
std::vector<const Json*> rows_of(const Json& object, const char* key, std::size_t most) {
    std::vector<const Json*> out;
    const auto it = object.find(key);
    if (it == object.end() || !it->is_array()) return out;
    for (const Json& row : *it) {
        if (out.size() >= most) break;
        if (row.is_object()) out.push_back(&row);
    }
    return out;
}

const Json* object_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_object() ? &*it : nullptr;
}

double rate(double now, double before, double seconds) { return std::max(0.0, now - before) / seconds; }

std::uint64_t whole(double value) { return static_cast<std::uint64_t>(value); }

template <class Row>
void order(std::vector<Row>& rows, NetSort sort, std::size_t top) {
    std::stable_sort(rows.begin(), rows.end(), [sort](const Row& a, const Row& b) {
        if (sort == NetSort::Name) return a.entity < b.entity;
        if (sort == NetSort::Total) return a.bytes > b.bytes;
        return std::tie(a.perSecond, a.bytes) > std::tie(b.perSecond, b.bytes);
    });
    if (rows.size() > top) rows.resize(top);
}

}  // namespace

void NetworkModel::clear() { samples_.clear(); }

void NetworkModel::add(double seconds, const Json& info, const Json& stats) {
    if (!info.is_object()) return;
    Sample s;
    s.seconds = seconds;
    s.role = text_of(info, "role");
    s.disconnected = text_of(info, "disconnected");
    s.tick = number_of(info, "tick");
    s.counted = stats.is_object();
    if (!samples_.empty()) {
        const Sample& last = samples_.back();
        // Without net.stats (another tab was open) there is no traffic to compare with: the history starts again.
        if (last.role != s.role || s.tick < last.tick || seconds < last.seconds || (s.counted && !last.counted))
            samples_.clear();
    }

    if (stats.is_object()) {
        for (const Json* transport : rows_of(stats, "transports", kMaxPeers)) {
            const std::string name = text_of(*transport, "name");
            for (const Json* p : rows_of(*transport, "peers", kMaxPeers)) {
                if (s.connections.size() >= kMaxPeers) break;
                Connection c;
                c.path = text_of(*p, "path");
                c.rttMs = number_of(*p, "rttMs");
                c.lossPercent = std::min(number_of(*p, "lossPercent"), 100.0);
                c.received = number_of(*p, "bytesReceived");
                c.sent = number_of(*p, "bytesSent");
                s.connections[{name, id_of(*p, "id")}] = std::move(c);
            }
        }
    }

    if (s.role == "server") {
        for (const Json* p : rows_of(info, "peers", kMaxPeers)) {
            Peer peer;
            peer.id = id_of(*p, "id");
            const auto watching = p->find("spectator");
            peer.watching = watching != p->end() && watching->is_boolean() && watching->get<bool>();
            peer.stateBytes = number_of(*p, "stateBytes");
            peer.ackMs = number_of(*p, "ackMs");
            peer.path = text_of(*p, "path");
            if (p->contains("connection")) {
                const std::pair<std::string, std::uint32_t> key{text_of(*p, "transport"), id_of(*p, "connection")};
                if (s.connections.contains(key)) peer.key = key.first + "#" + std::to_string(key.second);
            }
            s.peers.push_back(std::move(peer));
        }
    }

    for (const Json* e : rows_of(info, "entities", kMaxEntities)) {
        Entity entity;
        entity.id = text_of(*e, "id");
        entity.owner = owner_of(*e);
        entity.bytes = number_of(*e, "bytes");
        for (const Json* f : rows_of(*e, "fields", kMaxFields))
            entity.fields[text_of(*f, "field")] = number_of(*f, "bytes");
        s.entities[id_of(*e, "netId")] = std::move(entity);
    }

    if (const Json* prediction = object_of(info, "prediction"); prediction && prediction->contains("corrections")) {
        s.corrections = number_of(*prediction, "corrections");
        s.hasCorrections = true;
    }
    if (const Json* match = object_of(info, "match")) {
        s.hasRollbacks = match->contains("rollbacks");
        s.rollbacks = number_of(*match, "rollbacks");
        s.stalls = number_of(*match, "stalls");
    }

    samples_.push_back(std::move(s));
    // Keep one reading at or before the start of the window, so that the rate covers all of it.
    while (samples_.size() > 2 && samples_[1].seconds <= seconds - kWindowSeconds) samples_.pop_front();
}

std::pair<const NetworkModel::Sample*, const NetworkModel::Sample*> NetworkModel::window() const {
    if (samples_.size() < 2 || samples_.back().seconds - samples_.front().seconds <= 0.0) return {nullptr, nullptr};
    return {&samples_.front(), &samples_.back()};
}

std::string NetworkModel::role() const { return samples_.empty() ? std::string() : samples_.back().role; }

std::string NetworkModel::disconnected() const {
    return samples_.empty() ? std::string() : samples_.back().disconnected;
}

std::vector<NetPeerRow> NetworkModel::peers() const {
    std::vector<NetPeerRow> out;
    if (samples_.empty()) return out;
    const Sample& now = samples_.back();
    const auto [before, after] = window();
    const double dt = before ? after->seconds - before->seconds : 0.0;

    const auto wire = [&](NetPeerRow& row, const std::pair<std::string, std::uint32_t>& key, const Connection& c) {
        row.connection = true;
        row.path = c.path;
        row.rttMs = c.rttMs;
        row.lossPercent = c.lossPercent;
        if (!before) return;
        const auto old = before->connections.find(key);
        const bool known = old != before->connections.end();
        row.inPerSecond = rate(c.received, known ? old->second.received : 0.0, dt);
        row.outPerSecond = rate(c.sent, known ? old->second.sent : 0.0, dt);
    };

    std::map<std::string, std::pair<std::pair<std::string, std::uint32_t>, const Connection*>> free;
    for (const auto& [key, c] : now.connections) free[key.first + "#" + std::to_string(key.second)] = {key, &c};
    for (const Peer& p : now.peers) {
        NetPeerRow row;
        row.who = "peer " + std::to_string(p.id) + (p.watching ? " (watching)" : "");
        row.path = p.path;
        row.rttMs = p.ackMs;
        if (const auto it = free.find(p.key); it != free.end()) {
            wire(row, it->second.first, *it->second.second);
            free.erase(it);
        }
        if (before) {
            for (const Peer& old : before->peers)
                if (old.id == p.id) row.statePerSecond = rate(p.stateBytes, old.stateBytes, dt);
        }
        out.push_back(std::move(row));
    }
    for (const auto& [name, entry] : free) {
        NetPeerRow row;
        row.who = now.role == "client" && now.connections.size() == 1
                      ? std::string("server")
                      : entry.first.first + " #" + std::to_string(entry.first.second);
        wire(row, entry.first, *entry.second);
        out.push_back(std::move(row));
    }
    return out;
}

NetTotals NetworkModel::totals() const {
    NetTotals t;
    if (samples_.empty()) return t;
    t.corrections = samples_.back().hasCorrections;
    t.rollbacks = samples_.back().hasRollbacks;
    for (const NetPeerRow& p : peers()) {
        t.inPerSecond += p.inPerSecond;
        t.outPerSecond += p.outPerSecond;
    }
    const auto [before, after] = window();
    if (!before) return t;
    const double dt = after->seconds - before->seconds;
    t.correctionsPerSecond = rate(after->corrections, before->corrections, dt);
    t.rollbacksPerSecond = rate(after->rollbacks, before->rollbacks, dt);
    t.stallsPerSecond = rate(after->stalls, before->stalls, dt);
    return t;
}

std::vector<NetEntityRow> NetworkModel::entities(NetSort sort, std::size_t top) const {
    std::vector<NetEntityRow> out;
    if (samples_.empty()) return out;
    const auto [before, after] = window();
    const double dt = before ? after->seconds - before->seconds : 0.0;
    for (const auto& [netId, e] : samples_.back().entities) {
        NetEntityRow row{netId, e.id, e.owner, 0.0, whole(e.bytes)};
        if (before) {
            const auto old = before->entities.find(netId);
            row.perSecond = rate(e.bytes, old != before->entities.end() ? old->second.bytes : 0.0, dt);
        }
        out.push_back(std::move(row));
    }
    order(out, sort, top);
    return out;
}

std::vector<NetFieldRow> NetworkModel::fields(NetSort sort, std::size_t top) const {
    std::vector<NetFieldRow> out;
    if (samples_.empty()) return out;
    const auto [before, after] = window();
    const double dt = before ? after->seconds - before->seconds : 0.0;
    for (const auto& [netId, e] : samples_.back().entities) {
        const Entity* old = nullptr;
        if (before) {
            const auto it = before->entities.find(netId);
            if (it != before->entities.end()) old = &it->second;
        }
        for (const auto& [field, bytes] : e.fields) {
            NetFieldRow row{netId, e.id, field, 0.0, whole(bytes)};
            if (before) {
                double was = 0.0;
                if (old) {
                    if (const auto f = old->fields.find(field); f != old->fields.end()) was = f->second;
                }
                row.perSecond = rate(bytes, was, dt);
            }
            out.push_back(std::move(row));
        }
    }
    order(out, sort, top);
    return out;
}

void NetworkFeed::reset() {
    for (const auto& call : {info_, stats_})
        if (call) call->cancelled = true;
    info_.reset();
    stats_.reset();
    next_ = 0;
    error_.clear();
}

double NetworkFeed::until_next(double seconds) const { return info_ ? kAnswerPoll : std::max(0.0, next_ - seconds); }

void NetworkFeed::tick(double seconds, const Ask& ask, NetworkModel& model, bool stats) {
    if (!info_) {
        if (seconds < next_ && (!stats || stats_wanted_)) return;
        next_ = seconds + kEvery;
        asked_ = seconds;
        stats_wanted_ = stats;
        info_ = ask("net.info");
        if (stats) stats_ = ask("net.stats");
    }
    Json info, counted;
    {
        const std::unique_lock<std::mutex> first(info_->mutex, std::try_to_lock);
        if (!first.owns_lock()) return;  // being written: the next tick
        std::unique_lock<std::mutex> second;
        if (stats_) {
            second = std::unique_lock<std::mutex>(stats_->mutex, std::try_to_lock);
            if (!second.owns_lock()) return;
        }
        if (!info_->done || (stats_ && !stats_->done)) {
            if (seconds - asked_ < kTimeout) return;
            info_->cancelled = true;
            if (stats_) stats_->cancelled = true;
            error_ = "The game did not answer.";
        } else if (!info_->ok || (stats_ && !stats_->ok)) {
            const Json& why = info_->ok ? stats_->error : info_->error;
            error_ = why.is_object() ? text_of(why, "message") : std::string();
            if (error_.empty()) error_ = "The game could not answer.";
        } else {
            error_.clear();
            info = info_->result;
            if (stats_) counted = stats_->result;
        }
    }
    info_.reset();
    stats_.reset();
    if (error_.empty()) model.add(seconds, info, counted);
}

}  // namespace fa::editor
