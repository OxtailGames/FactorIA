// A network for the WebRTC layer tests: packets between two ends, lost, repeated and reordered by a seed.
#pragma once

#include <cstdint>
#include <cstdio>
#include <map>
#include <random>
#include <string>
#include <utility>
#include <vector>

namespace rtc_test {

using Bytes = std::vector<std::uint8_t>;

class Wire {
public:
    Wire(std::uint32_t seed, int lossPercent, int duplicatePercent, std::uint32_t jitterUs)
        : random_(seed), loss_(lossPercent), duplicate_(duplicatePercent), jitterUs_(jitterUs) {}

    // Queues `packet` for end `to` (0 or 1).
    void send(int to, Bytes packet, std::uint64_t nowUs) {
        if (chance(loss_)) return;
        if (chance(duplicate_)) put(to, packet, nowUs);
        put(to, std::move(packet), nowUs);
    }
    void send_all(int to, std::vector<Bytes>& packets, std::uint64_t nowUs) {
        for (Bytes& p : packets) send(to, std::move(p), nowUs);
        packets.clear();
    }
    // The next packet that has arrived by `nowUs`.
    bool next(std::uint64_t nowUs, int& to, Bytes& packet) {
        if (queue_.empty() || queue_.begin()->first > nowUs) return false;
        to = queue_.begin()->second.first;
        packet = std::move(queue_.begin()->second.second);
        queue_.erase(queue_.begin());
        return true;
    }
    bool chance(int percent) { return percent > 0 && static_cast<int>(random_() % 100) < percent; }
    std::uint32_t number() { return static_cast<std::uint32_t>(random_()); }

private:
    void put(int to, Bytes packet, std::uint64_t nowUs) {
        const std::uint64_t at = nowUs + 1000 + (jitterUs_ ? random_() % jitterUs_ : 0);
        queue_.emplace(at, std::make_pair(to, std::move(packet)));
    }

    std::mt19937 random_;
    int loss_, duplicate_;
    std::uint32_t jitterUs_;
    std::multimap<std::uint64_t, std::pair<int, Bytes>> queue_;
};

inline Bytes hex(const char* text) {
    Bytes out;
    int high = -1;
    for (const char* c = text; *c; ++c) {
        const int v = *c >= '0' && *c <= '9' ? *c - '0' : *c >= 'a' && *c <= 'f' ? *c - 'a' + 10 : -1;
        if (v < 0) continue;
        if (high < 0) {
            high = v;
        } else {
            out.push_back(static_cast<std::uint8_t>(high * 16 + v));
            high = -1;
        }
    }
    return out;
}

}  // namespace rtc_test
