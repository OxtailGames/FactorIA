// What discovery needs from Android: it drops what arrives for a multicast group unless the app holds a Wi-Fi multicast
// lock, and from Android 17 it blocks the local network of an app that targets it until the player allows it.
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

// Shows Android's dialog for ACCESS_LOCAL_NETWORK when the device has it (Android 17) and it is not granted yet. It does
// not wait for the answer. An app that does not declare the permission (targetSdk below 37) sees no dialog and needs none.
#if defined(__ANDROID__)
void ask_local_network_permission();
#else
inline void ask_local_network_permission() {}
#endif

}  // namespace fa::net::lan
