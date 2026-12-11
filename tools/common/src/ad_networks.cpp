#include "fa/tooling/ad_networks.h"

#include <algorithm>
#include <cctype>

#include "fa/tooling/bundle.h"

namespace fa {

const Json& ad_networks() {
    static const Json data = [] {
        auto text = bundled_read(kAdNetworksPath);
        Json j = text ? Json::parse(*text, nullptr, false) : Json();
        return j.is_object() ? j : Json::object();
    }();
    return data;
}

Json ad_network(const std::string& id) {
    auto lower = [](std::string s) {
        std::transform(s.begin(), s.end(), s.begin(),
                       [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        return s;
    };
    const Json& all = ad_networks();
    if (!all.contains("networks") || !all["networks"].is_array()) return Json();
    const std::string want = lower(id);
    for (const Json& n : all["networks"])
        if (n.is_object() && lower(n.value("id", "")) == want) return n;
    return Json();
}

}  // namespace fa
