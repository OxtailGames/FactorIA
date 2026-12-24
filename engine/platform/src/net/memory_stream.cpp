#include <algorithm>
#include <deque>
#include <map>

#include "fa/platform/net/stream.h"

namespace fa::net {
namespace {

struct Pipe {
    std::deque<u8> toServer, toClient;
    bool serverGone = false, clientGone = false;
};

}  // namespace

struct MemoryStreamNetwork::State {
    struct Waiting {
        std::shared_ptr<Pipe> pipe;
        Address from;
    };
    std::map<Address, std::deque<Waiting>> listeners;
    std::size_t window = 1u << 20;
    u16 nextPort = 40000;
};

namespace {

class MemoryStream final : public StreamSocket {
public:
    MemoryStream(std::shared_ptr<MemoryStreamNetwork::State> state, std::shared_ptr<Pipe> pipe, const Address& remote,
                 bool server)
        : state_(std::move(state)), pipe_(std::move(pipe)), remote_(remote), server_(server) {}
    ~MemoryStream() override { (server_ ? pipe_->serverGone : pipe_->clientGone) = true; }
    MemoryStream(const MemoryStream&) = delete;
    MemoryStream& operator=(const MemoryStream&) = delete;

    Address remote_address() const override { return remote_; }

    std::ptrdiff_t write(std::span<const u8> data) override {
        if (server_ ? pipe_->clientGone : pipe_->serverGone) return -1;
        std::deque<u8>& out = server_ ? pipe_->toClient : pipe_->toServer;
        const std::size_t room = state_->window > out.size() ? state_->window - out.size() : 0;
        const std::size_t n = std::min(room, data.size());
        out.insert(out.end(), data.begin(), data.begin() + std::ptrdiff_t(n));
        return std::ptrdiff_t(n);
    }

    bool read(std::vector<u8>& data, std::size_t maxBytes) override {
        std::deque<u8>& in = server_ ? pipe_->toServer : pipe_->toClient;
        const std::size_t n = std::min(maxBytes, in.size());
        data.insert(data.end(), in.begin(), in.begin() + std::ptrdiff_t(n));
        in.erase(in.begin(), in.begin() + std::ptrdiff_t(n));
        return !in.empty() || !(server_ ? pipe_->clientGone : pipe_->serverGone);
    }

private:
    std::shared_ptr<MemoryStreamNetwork::State> state_;
    std::shared_ptr<Pipe> pipe_;
    Address remote_;
    bool server_;
};

class MemoryListener final : public StreamListener {
public:
    MemoryListener(std::shared_ptr<MemoryStreamNetwork::State> state, const Address& local)
        : state_(std::move(state)), local_(local) {}
    ~MemoryListener() override {
        for (auto& w : state_->listeners[local_]) w.pipe->serverGone = true;
        state_->listeners.erase(local_);
    }
    MemoryListener(const MemoryListener&) = delete;
    MemoryListener& operator=(const MemoryListener&) = delete;

    Address local_address() const override { return local_; }

    std::unique_ptr<StreamSocket> accept() override {
        auto& queue = state_->listeners[local_];
        if (queue.empty()) return nullptr;
        auto waiting = std::move(queue.front());
        queue.pop_front();
        return std::make_unique<MemoryStream>(state_, std::move(waiting.pipe), waiting.from, true);
    }

private:
    std::shared_ptr<MemoryStreamNetwork::State> state_;
    Address local_;
};

}  // namespace

MemoryStreamNetwork::MemoryStreamNetwork() : state_(std::make_shared<State>()) {}

std::unique_ptr<StreamListener> MemoryStreamNetwork::listen(const Address& bind) {
    Address at = bind;
    while (at.port == 0 || (bind.port == 0 && state_->listeners.count(at) != 0)) at.port = state_->nextPort++;
    if (state_->listeners.count(at) != 0) return nullptr;
    state_->listeners[at];
    return std::make_unique<MemoryListener>(state_, at);
}

std::unique_ptr<StreamSocket> MemoryStreamNetwork::connect(const Address& from, const Address& to) {
    const auto it = state_->listeners.find(to);
    if (it == state_->listeners.end()) return nullptr;
    Address source = from;
    if (source.port == 0) source.port = state_->nextPort++;
    auto pipe = std::make_shared<Pipe>();
    it->second.push_back({pipe, source});
    return std::make_unique<MemoryStream>(state_, std::move(pipe), to, false);
}

void MemoryStreamNetwork::set_window(std::size_t bytes) { state_->window = bytes; }

}  // namespace fa::net
