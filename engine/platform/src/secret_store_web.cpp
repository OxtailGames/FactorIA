// The secret store on the web (secret_store_impl.h): NOT WRITTEN YET. the WebCrypto and IndexedDB backend comes next, behind the same header; until then
// there is no store and every call fails with SecretStoreFailure::Unavailable (secret_store_info() says so). There is
// no file fallback here on purpose: a key made in a file now would be a different key from the one the real backend makes
// later, and whatever was sealed with it would be lost.
#include "secret_store_impl.h"

namespace fa::secret_store_detail {

namespace {
Error not_yet(SecretStoreFailure& why) {
    why = SecretStoreFailure::Unavailable;
    return make_error("The secret store is not available on the web yet",
                      "Keep sealed saves and rollback counters off on the web for now.");
}
}  // namespace

const SystemStatus& system_status() {
    static const SystemStatus status{
        SecretStoreKind::None, false, false,
        "the secret store is not written for the web yet (the WebCrypto and IndexedDB backend comes next)"};
    return status;
}

std::filesystem::path system_app_data_base() { return {}; }

Result<std::optional<std::string>> system_read(const Call&, Item, std::string_view, SecretStoreFailure& why) {
    return not_yet(why);
}

Result<void> system_write(const Call&, Item, std::string_view, std::string_view, SecretStoreFailure& why) {
    return not_yet(why);
}

Result<void> system_erase(const Call&, Item, std::string_view, SecretStoreFailure& why) { return not_yet(why); }

}  // namespace fa::secret_store_detail
