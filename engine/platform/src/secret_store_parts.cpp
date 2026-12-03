// The plain C++ parts of the Android and web secret stores (secret_store_parts.h).
#include "secret_store_parts.h"

#include <limits>
#include <utility>
#include <vector>

#include "fa/core/crypto.h"

namespace fa::secret_store_detail {

namespace {

constexpr std::string_view kRecordHeader = "factoria-counter 1";

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    return -1;  // upper case is not what counter_record writes: another form
}

// The lines of `text`, each without its "\n" or "\r\n"; nothing when the text does not end with a line end.
std::optional<std::vector<std::string_view>> lines_of(std::string_view text) {
    std::vector<std::string_view> lines;
    while (!text.empty()) {
        const std::size_t end = text.find('\n');
        if (end == std::string_view::npos) return std::nullopt;
        std::string_view line = text.substr(0, end);
        if (!line.empty() && line.back() == '\r') line.remove_suffix(1);
        lines.push_back(line);
        text.remove_prefix(end + 1);
        if (lines.size() > 3) return std::nullopt;
    }
    return lines;
}

std::string pair_key(std::string_view appId, std::string_view name) {
    std::string key(appId);
    key += '\n';
    key += name;
    return key;
}

std::string derived_key(std::string_view appId, std::string_view name, std::span<const std::uint8_t> info) {
    return pair_key(appId, name) + "\n" + crypto::hex_encode(crypto::sha256(info));
}

}  // namespace

std::string counter_mac_message(std::string_view appId, std::string_view name, std::string_view valueText) {
    std::string message("factoria-counter-mac 1");
    message += '\0';
    message += appId;
    message += '\0';
    message += name;
    message += '\0';
    message += valueText;
    return message;
}

std::string counter_record(std::string_view valueText, const SecretBytes& mac) {
    return std::string(kRecordHeader) + "\n" + std::string(valueText) + "\n" + crypto::hex_encode(mac) + "\n";
}

std::optional<CounterRecord> parse_counter_record(std::string_view text) {
    const auto lines = lines_of(text);
    if (!lines || lines->size() != 3 || (*lines)[0] != kRecordHeader) return std::nullopt;
    const std::string_view value = (*lines)[1];
    if (!counter_value(value) || value.find_first_not_of("0123456789") != std::string_view::npos) return std::nullopt;
    const std::string_view hex = (*lines)[2];
    CounterRecord record;
    if (hex.size() != record.mac.size() * 2) return std::nullopt;
    for (std::size_t i = 0; i < record.mac.size(); ++i) {
        const int hi = hex_digit(hex[2 * i]);
        const int lo = hex_digit(hex[2 * i + 1]);
        if (hi < 0 || lo < 0) return std::nullopt;
        record.mac[i] = static_cast<std::uint8_t>(hi * 16 + lo);
    }
    record.valueText = std::string(value);
    return record;
}

std::optional<std::uint64_t> counter_value(std::string_view text) {
    while (!text.empty() && (text.back() == '\n' || text.back() == '\r' || text.back() == ' ')) text.remove_suffix(1);
    if (text.empty() || text.size() > 20) return std::nullopt;
    std::uint64_t value = 0;
    for (char c : text) {
        if (c < '0' || c > '9') return std::nullopt;
        const auto digit = static_cast<std::uint64_t>(c - '0');
        if (value > (std::numeric_limits<std::uint64_t>::max() - digit) / 10) return std::nullopt;
        value = value * 10 + digit;
    }
    return value;
}

// ---- PreparedStore ------------------------------------------------------------------------------------------------------------

std::uint64_t PreparedStore::generation(std::string_view appId, std::string_view name) const {
    std::lock_guard<std::mutex> guard(mutex_);
    const auto it = generations_.find(pair_key(appId, name));
    return it == generations_.end() ? 0 : it->second;
}

std::optional<SecretBytes> PreparedStore::derived(std::string_view appId, std::string_view name,
                                                  std::span<const std::uint8_t> info) const {
    const std::string key = derived_key(appId, name, info);
    std::lock_guard<std::mutex> guard(mutex_);
    const auto it = derived_.find(key);
    if (it == derived_.end()) return std::nullopt;
    return it->second;
}

std::size_t PreparedStore::derived_count() const {
    std::lock_guard<std::mutex> guard(mutex_);
    return derived_.size();
}

bool PreparedStore::has_room(std::size_t more) const {
    std::lock_guard<std::mutex> guard(mutex_);
    return more <= kSecretStoreMaxPreparedDerivations && derived_.size() <= kSecretStoreMaxPreparedDerivations - more;
}

bool PreparedStore::put_derived(std::string_view appId, std::string_view name, std::span<const std::uint8_t> info,
                                const SecretBytes& bytes, std::uint64_t generation) {
    const std::string key = derived_key(appId, name, info);
    std::lock_guard<std::mutex> guard(mutex_);
    const auto gen = generations_.find(pair_key(appId, name));
    if ((gen == generations_.end() ? 0 : gen->second) != generation) return false;
    const auto it = derived_.find(key);
    if (it != derived_.end()) {
        it->second = bytes;  // the same key and info: the same bytes
        return true;
    }
    if (derived_.size() >= kSecretStoreMaxPreparedDerivations) return false;
    derived_.emplace(key, bytes);
    return true;
}

std::optional<PreparedName> PreparedStore::name(std::string_view appId, std::string_view name) const {
    const std::string key = pair_key(appId, name);
    std::lock_guard<std::mutex> guard(mutex_);
    const auto it = names_.find(key);
    if (it == names_.end()) return std::nullopt;
    return it->second;
}

bool PreparedStore::loaded(std::string_view appId, std::string_view name, PreparedName stored,
                           std::uint64_t generation) {
    const std::string key = pair_key(appId, name);
    std::lock_guard<std::mutex> guard(mutex_);
    const auto gen = generations_.find(key);
    if ((gen == generations_.end() ? 0 : gen->second) != generation) return false;
    const auto it = names_.find(key);
    if (it == names_.end()) {
        names_.emplace(key, std::move(stored));
        return true;
    }
    PreparedName& known = it->second;
    known.key = known.key || stored.key;
    known.keyMark = known.keyMark || stored.keyMark;
    known.counterMark = known.counterMark || stored.counterMark;
    if (!stored.counter) return true;  // nothing stored: what this page knows is as high or higher
    if (!known.counter) {
        known.counter = std::move(stored.counter);
        return true;
    }
    const auto loadedValue = counter_value(*stored.counter);
    if (!loadedValue) return true;  // a damaged text never replaces a known value
    const auto knownValue = counter_value(*known.counter);
    if (!knownValue || *loadedValue > *knownValue) known.counter = std::move(stored.counter);
    return true;
}

void PreparedStore::counter_written(std::string_view appId, std::string_view name, std::string text) {
    const std::string key = pair_key(appId, name);
    std::lock_guard<std::mutex> guard(mutex_);
    names_[key].counter = std::move(text);
}

void PreparedStore::counter_marked(std::string_view appId, std::string_view name) {
    const std::string key = pair_key(appId, name);
    std::lock_guard<std::mutex> guard(mutex_);
    names_[key].counterMark = true;
}

void PreparedStore::erased(std::string_view appId, std::string_view name) {
    const std::string key = pair_key(appId, name);
    const std::string prefix = key + "\n";
    std::lock_guard<std::mutex> guard(mutex_);
    for (auto it = derived_.lower_bound(prefix); it != derived_.end() && it->first.starts_with(prefix);) {
        crypto::secure_zero(it->second);
        it = derived_.erase(it);
    }
    names_[key] = PreparedName{};
    ++generations_[key];
}

void PreparedStore::set_last_failure(std::string_view appId, std::string text) {
    std::lock_guard<std::mutex> guard(mutex_);
    if (text.empty())
        lastFailure_.erase(std::string(appId));
    else
        lastFailure_[std::string(appId)] = std::move(text);
}

std::string PreparedStore::last_failure(std::string_view appId) const {
    std::lock_guard<std::mutex> guard(mutex_);
    const auto it = lastFailure_.find(appId);
    return it == lastFailure_.end() ? std::string() : it->second;
}

void PreparedStore::clear() {
    std::lock_guard<std::mutex> guard(mutex_);
    for (auto& [key, bytes] : derived_) crypto::secure_zero(bytes);
    derived_.clear();
    names_.clear();
    generations_.clear();
    lastFailure_.clear();
}

}  // namespace fa::secret_store_detail
