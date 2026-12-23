#include "fa/live/pairing.h"

#include <iterator>

#include "fa/core/fs.h"

namespace fa::live {

Result<Pairing> parse_pairing(std::string_view text) {
    auto wrong = [](const std::string& pointer, const std::string& what) {
        return make_error("Pairing file, " + pointer + ": " + what,
                          "Use the file project.live wrote (its result gives the path).");
    };
    const Json j = Json::parse(text.begin(), text.end(), nullptr, false);
    if (!j.is_object()) return wrong("/", "not a JSON object");
    if (string_field(j, "format") != kPairingFormat)
        return wrong("/format", "expected \"" + std::string(kPairingFormat) + "\"");
    Pairing p;
    p.project = string_field(j, "project");
    if (!hex_decode(string_field(j, "token"), p.token.data(), p.token.size()))
        return wrong("/token", "expected 64 hex digits");
    const auto urls = j.find("urls");
    if (urls == j.end() || !urls->is_array() || urls->empty() || urls->size() > 16)
        return wrong("/urls", "expected 1 to 16 addresses");
    for (std::size_t i = 0; i < urls->size(); ++i) {
        const Json& u = (*urls)[i];
        if (!u.is_string() || u.get_ref<const std::string&>().rfind("ws://", 0) != 0 ||
            u.get_ref<const std::string&>().size() > 256)
            return wrong("/urls/" + std::to_string(i), "expected a \"ws://host:port/live\" address");
        p.urls.push_back(u.get<std::string>());
    }
    if (const auto device = j.find("device"); device != j.end()) {
        if (!device->is_string() || device->get_ref<const std::string&>().size() > 128)
            return wrong("/device", "expected a short text");
        p.device = device->get<std::string>();
    }
    return p;
}

Result<Pairing> read_pairing_file(const std::filesystem::path& file) {
    fs::ReadStream in(fs::os_path(file), std::ios::binary);
    if (!in)
        return make_error("Cannot open the pairing file '" + fs::path_to_utf8(file) + "'",
                          "Run project.live on the computer; its result gives the path.");
    std::string text(64 * 1024, '\0');
    in.read(text.data(), std::streamsize(text.size()));
    text.resize(std::size_t(in.gcount()));
    return parse_pairing(text);
}

Json pairing_json(const Pairing& pairing) {
    Json urls = Json::array();
    for (const std::string& u : pairing.urls) urls.push_back(u);
    Json j = Json::object({{"format", std::string(kPairingFormat)},
                           {"project", pairing.project},
                           {"urls", std::move(urls)},
                           {"token", crypto::hex_encode(pairing.token)}});
    if (!pairing.device.empty()) j["device"] = pairing.device;
    return j;
}

}  // namespace fa::live
