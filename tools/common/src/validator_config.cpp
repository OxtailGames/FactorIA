#include "fa/tooling/validator_config.h"

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa {

Result<void> parse_validator_config(const std::string& text, const std::string& source, ValidatorCheckers& checkers) {
    Json doc = parse_json_lenient(text);
    if (doc.is_discarded() || !doc.is_object()) {
        auto parsed = parse_json(text, source);
        if (!parsed.ok()) return parsed.error();
        return make_error(source + ": the top level of validator.json must be an object whose keys are store names.",
                          "Write {\"fake\": {\"enabled\": true}} for the fake backend, or the section of your store (" +
                              join(checkers.names(), ", ") + ").");
    }
    const std::vector<std::string> names = checkers.names();
    for (auto it = doc.begin(); it != doc.end(); ++it) {
        const std::string pointer = "/" + it.key();
        if (!checkers.known(it.key()))
            return make_error(source + " " + pointer + ": \"" + it.key() + "\" is not a store this validator knows.",
                              "The sections of validator.json are store names. " + did_you_mean(it.key(), names));
        std::unique_ptr<StoreChecker> checker = checkers.create(it.key());
        if (auto r = checker->configure(it.value(), pointer); !r.ok())
            return make_error(source + " " + r.error().message, r.error().hint);
        checkers.install(std::move(checker));
    }
    return {};
}

Result<void> load_validator_config(const std::string& path, ValidatorCheckers& checkers) {
    const auto text = tooling_detail::read_file(fs::path_from_utf8(path));
    if (!text)
        return make_error("Cannot read the validator configuration '" + path + "'.",
                          "Create it (for example {\"fake\": {\"enabled\": true}}) or fix --config / the config argument.");
    return parse_validator_config(*text, path, checkers);
}

}  // namespace fa
