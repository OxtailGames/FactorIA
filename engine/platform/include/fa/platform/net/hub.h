// The transports a running engine has, by name: what the net.stats and net.simulate commands look at. Whoever makes a
// transport hands it to the hub and goes on using it through the pointer add() gives back, and keeps calling its
// update() itself. One thread: the game's.
#pragma once

#include <map>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/platform/net/transport.h"

namespace fa::net {

class NetHub {
public:
    // Takes the transport; one that cannot simulate a bad network itself is wrapped in a simulator. The pointer lives
    // until remove(), clear() or the end of the hub. An Error when the name is empty or taken.
    Result<Transport*> add(std::string name, std::unique_ptr<Transport> transport);
    bool remove(std::string_view name);
    void clear();
    Transport* find(std::string_view name) const;
    std::vector<std::string> names() const;  // ascending

    // Replaces the simulated conditions of the named transport, or, with an empty name, of every transport, those added
    // later included. False when there is no transport of that name.
    bool simulate(const Conditions& conditions, u64 seed, std::string_view name = {});
    // What the named transport was last given (empty name: what a new one gets).
    Conditions conditions(std::string_view name = {}) const;
    u64 seed(std::string_view name = {}) const;

private:
    struct Entry {
        std::unique_ptr<Transport> transport;
        Conditions conditions;
        u64 seed = 0;
    };
    std::map<std::string, Entry, std::less<>> entries_;
    Conditions conditions_;
    u64 seed_ = 0;
};

}  // namespace fa::net
