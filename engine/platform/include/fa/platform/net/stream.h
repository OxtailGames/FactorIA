// Byte streams that never block: TCP as the system gives it, and pipes in memory (tests). What a WebSocket server is
// built on (fa/platform/net/websocket_transport.h).
//
// Threads: a socket or a listener is used from one thread. Nothing here blocks.
#pragma once

#include <memory>
#include <span>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/net/address.h"

namespace fa::net {

class StreamSocket {
public:
    virtual ~StreamSocket() = default;
    virtual Address remote_address() const = 0;
    // Writes what the system takes now: the number of bytes, 0 when it takes none, -1 when the stream ended.
    virtual std::ptrdiff_t write(std::span<const u8> data) = 0;
    // Appends what arrived, up to `maxBytes`. False when the stream ended (nothing more will arrive).
    virtual bool read(std::vector<u8>& data, std::size_t maxBytes) = 0;
};

class StreamListener {
public:
    virtual ~StreamListener() = default;
    virtual Address local_address() const = 0;
    // The next connection that waits, or null.
    virtual std::unique_ptr<StreamSocket> accept() = 0;
};

// A TCP listener (port 0 takes a free one; an IPv6 one is IPv6 only). An Error on the web.
Result<std::unique_ptr<StreamListener>> listen_tcp(const Address& bind);

// Streams in memory. Listeners and sockets keep the network alive, so they may outlive it.
class MemoryStreamNetwork {
public:
    MemoryStreamNetwork();
    // Null when the address is in use. Port 0 takes the next free one.
    std::unique_ptr<StreamListener> listen(const Address& bind);
    // A connection from `from` to the listener at `to`; null when nobody listens there.
    std::unique_ptr<StreamSocket> connect(const Address& from, const Address& to);
    // The unread bytes one direction holds before write() takes no more (the system's buffers). Default 1 MiB.
    void set_window(std::size_t bytes);

    struct State;

private:
    std::shared_ptr<State> state_;
};

}  // namespace fa::net
