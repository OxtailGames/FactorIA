#include <deque>
#include <map>
#include <utility>

#include "fa/platform/net/datagram.h"

namespace fa::net {

struct MemoryNetwork::State {
    struct Datagram {
        Address from;
        std::vector<u8> data;
    };
    std::map<Address, std::deque<Datagram>> queues;  // one per bound socket
    Intercept intercept;
    u16 nextPort = 40000;

    bool deliver(const Address& from, const Address& to, std::span<const u8> data) {
        std::vector<u8> bytes(data.begin(), data.end());
        if (intercept && !intercept(from, to, bytes)) return true;  // lost on the way
        const auto it = queues.find(to);
        if (it == queues.end() || it->second.size() >= 65536) return true;  // nobody there, or full
        it->second.push_back(Datagram{from, std::move(bytes)});
        return true;
    }
};

namespace {

class MemorySocket final : public DatagramSocket {
public:
    MemorySocket(std::shared_ptr<MemoryNetwork::State> state, const Address& local)
        : state_(std::move(state)), local_(local) {}
    ~MemorySocket() override { state_->queues.erase(local_); }

    Address local_address() const override { return local_; }
    bool send(const Address& to, std::span<const u8> data) override {
        if (data.size() > kMaxDatagramBytes) return false;
        return state_->deliver(local_, to, data);
    }
    bool receive(Address& from, std::vector<u8>& data) override {
        const auto it = state_->queues.find(local_);
        if (it == state_->queues.end() || it->second.empty()) return false;
        from = it->second.front().from;
        data = std::move(it->second.front().data);
        it->second.pop_front();
        return true;
    }

private:
    std::shared_ptr<MemoryNetwork::State> state_;
    Address local_;
};

}  // namespace

MemoryNetwork::MemoryNetwork() : state_(std::make_shared<State>()) {}

std::unique_ptr<DatagramSocket> MemoryNetwork::open(const Address& bind) {
    Address local = bind;
    if (local.port == 0) {
        do {
            local.port = state_->nextPort++;
        } while (local.port == 0 || state_->queues.count(local) != 0);
    }
    if (!state_->queues.emplace(local, std::deque<State::Datagram>{}).second) return nullptr;
    return std::make_unique<MemorySocket>(state_, local);
}

void MemoryNetwork::inject(const Address& from, const Address& to, std::span<const u8> data) {
    state_->deliver(from, to, data);
}

void MemoryNetwork::set_intercept(Intercept intercept) { state_->intercept = std::move(intercept); }

}  // namespace fa::net
