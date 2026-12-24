#include "fa/platform/net/hub.h"

namespace fa::net {

Result<Transport*> NetHub::add(std::string name, std::unique_ptr<Transport> transport) {
    if (name.empty() || !transport) return make_error("net: a transport needs a name and to exist");
    if (entries_.count(name) != 0)
        return make_error("net: there is already a transport named '" + name + "'",
                          "Remove it first, or take another name.");
    if (!transport->can_simulate()) transport = make_simulated_transport(std::move(transport));
    Entry entry{std::move(transport), conditions_, seed_};
    if (conditions_.any()) entry.transport->simulate(conditions_, seed_);
    return entries_.emplace(std::move(name), std::move(entry)).first->second.transport.get();
}

bool NetHub::remove(std::string_view name) {
    const auto it = entries_.find(name);
    if (it == entries_.end()) return false;
    entries_.erase(it);
    return true;
}

void NetHub::clear() { entries_.clear(); }

Transport* NetHub::find(std::string_view name) const {
    const auto it = entries_.find(name);
    return it == entries_.end() ? nullptr : it->second.transport.get();
}

std::vector<std::string> NetHub::names() const {
    std::vector<std::string> out;
    for (const auto& entry : entries_) out.push_back(entry.first);
    return out;
}

bool NetHub::simulate(const Conditions& conditions, u64 seed, std::string_view name) {
    const auto apply = [&](Entry& e) {
        e.conditions = conditions;
        e.seed = seed;
        e.transport->simulate(conditions, seed);
    };
    if (!name.empty()) {
        const auto it = entries_.find(name);
        if (it == entries_.end()) return false;
        apply(it->second);
        return true;
    }
    conditions_ = conditions;
    seed_ = seed;
    for (auto& entry : entries_) apply(entry.second);
    return true;
}

Conditions NetHub::conditions(std::string_view name) const {
    const auto it = entries_.find(name);
    return it == entries_.end() ? conditions_ : it->second.conditions;
}

u64 NetHub::seed(std::string_view name) const {
    const auto it = entries_.find(name);
    return it == entries_.end() ? seed_ : it->second.seed;
}

}  // namespace fa::net
