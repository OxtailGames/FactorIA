// A browser cannot listen.
#if defined(__EMSCRIPTEN__)

#include "fa/platform/net/stream.h"

namespace fa::net {

Result<std::unique_ptr<StreamListener>> listen_tcp(const Address&) {
    return make_error("net: a web build cannot listen for connections", "Run the server on a desktop build.");
}

}  // namespace fa::net

#endif
