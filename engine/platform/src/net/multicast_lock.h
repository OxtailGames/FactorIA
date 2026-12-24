// Android drops what arrives for a multicast group unless the app holds a Wi-Fi multicast lock.
#pragma once

#include <memory>

namespace fa::net::lan {

// Held until the pointer is dropped. Null everywhere else, and on Android without the permission
// CHANGE_WIFI_MULTICAST_STATE (the export writes it when factoria.json says network.lan).
#if defined(__ANDROID__)
std::shared_ptr<void> multicast_lock();
#else
inline std::shared_ptr<void> multicast_lock() { return nullptr; }
#endif

}  // namespace fa::net::lan
