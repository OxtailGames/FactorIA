#include "log_command.h"

#include <algorithm>
#include <set>

namespace fa::editor {

namespace {

std::string type_of(const Json& schema) {
    if (!schema.is_object()) return {};
    const auto type = schema.find("type");
    if (type != schema.end() && type->is_string()) return type->get<std::string>();
    if (schema.contains("enum")) return "string";
    return "any";
}

std::string doc_of(const LogArg& arg) {
    std::string out = arg.type;
    if (arg.required) out += out.empty() ? "required" : ", required";
    if (!arg.doc.empty()) out += (out.empty() ? "" : ": ") + arg.doc;
    return out;
}

// Where the typing stands inside the JSON after a command's name.
struct JsonPlace {
    enum class At { Elsewhere, Key, Value } at = At::Elsewhere;
    std::size_t from = 0;         // of a Key: where the partial key begins (its quote, when it has one)
    std::string partial;          // of a Key: what is typed of it
    std::string key;              // of a Value: the key it belongs to
    std::set<std::string> taken;  // the keys the object already has
};

bool blank(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }

// Reads an object as far as it is typed. Only its own keys count (depth 1).
JsonPlace place_in(std::string_view text) {
    JsonPlace out;
    int depth = 0;
    bool inString = false, escaped = false, expectKey = false;
    std::size_t start = 0;  // of the string being read, or of the bare word
    std::string word, lastKey;
    bool bare = false;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (inString) {
            if (escaped)
                escaped = false;
            else if (c == '\\')
                escaped = true;
            else if (c == '"') {
                inString = false;
                if (depth == 1 && expectKey) lastKey = word;
            }
            if (inString) word += c;
            continue;
        }
        if (c == '"') {
            inString = true;
            word.clear();
            start = i;
            bare = false;
        } else if (c == '{' || c == '[') {
            ++depth;
            expectKey = c == '{' && depth == 1;
            bare = false;
        } else if (c == '}' || c == ']') {
            --depth;
            bare = false;
        } else if (c == ':' && depth == 1) {
            if (bare) lastKey = word;
            out.taken.insert(lastKey);
            expectKey = false;
            bare = false;
        } else if (c == ',' && depth == 1) {
            expectKey = true;
            bare = false;
        } else if (depth == 1 && expectKey && !blank(c)) {
            if (!bare) {
                bare = true;
                start = i;
                word.clear();
            }
            word += c;
        }
    }
    if (depth < 1) return out;
    if (expectKey && depth == 1) {
        // A key that is closed and waits for its colon is not offered again.
        const bool closed = !inString && !bare && !lastKey.empty() && !out.taken.count(lastKey) &&
                            text.find_last_not_of(" \t") != std::string_view::npos &&
                            text[text.find_last_not_of(" \t")] == '"';
        if (closed) return out;
        out.at = JsonPlace::At::Key;
        out.from = inString || bare ? start : text.size();
        out.partial = inString || bare ? word : std::string();
        return out;
    }
    out.at = JsonPlace::At::Value;
    out.key = lastKey;
    return out;
}

}  // namespace

std::vector<LogCommand> log_commands(const CommandRegistry& registry) {
    std::vector<LogCommand> out;
    for (const CommandInfo* info : registry.list()) {
        LogCommand command{info->name, info->summary, {}};
        const Json& schema = info->inputSchema;
        if (schema.is_object()) {
            std::set<std::string> required;
            if (const auto list = schema.find("required"); list != schema.end() && list->is_array())
                for (const Json& name : *list)
                    if (name.is_string()) required.insert(name.get<std::string>());
            if (const auto all = schema.find("properties"); all != schema.end() && all->is_object())
                for (const auto& [name, property] : all->items()) {
                    LogArg arg{name, type_of(property), {}, required.count(name) > 0};
                    if (property.is_object())
                        if (const auto doc = property.find("description"); doc != property.end() && doc->is_string())
                            arg.doc = doc->get<std::string>();
                    command.args.push_back(std::move(arg));
                }
        }
        std::stable_sort(command.args.begin(), command.args.end(),
                         [](const LogArg& a, const LogArg& b) { return a.required && !b.required; });
        out.push_back(std::move(command));
    }
    out.push_back({"help", "Lists the commands", {}});
    out.push_back({"clear", "Empties the log", {}});
    std::sort(out.begin(), out.end(), [](const LogCommand& a, const LogCommand& b) { return a.name < b.name; });
    return out;
}

std::vector<LogCompletion> log_completions(std::string_view line, const std::vector<LogCommand>& commands,
                                           std::size_t max) {
    std::vector<LogCompletion> out;
    const std::size_t begin = line.find_first_not_of(" \t");
    if (begin == std::string_view::npos || line[begin] == '>') return out;
    const std::size_t end = std::min(line.find_first_of(" \t{", begin), line.size());
    const std::string_view name = line.substr(begin, end - begin);

    if (end == line.size()) {  // the name is being typed
        const auto offer = [&](const LogCommand& c) {
            if (out.size() < max) out.push_back({c.name, c.summary, c.name + " "});
        };
        for (const LogCommand& c : commands)
            if (std::string_view(c.name).starts_with(name)) offer(c);
        for (const LogCommand& c : commands)
            if (!std::string_view(c.name).starts_with(name) && c.name.find(name) != std::string::npos) offer(c);
        return out;
    }

    const auto found =
        std::find_if(commands.begin(), commands.end(), [&](const LogCommand& c) { return c.name == name; });
    if (found == commands.end()) return out;
    const std::size_t open = line.find_first_not_of(" \t", end);
    if (open == std::string_view::npos) {
        const std::string head = std::string(name) + " {\"";
        for (const LogArg& arg : found->args)
            if (out.size() < max) out.push_back({arg.name, doc_of(arg), head + arg.name + "\": "});
        if (out.empty()) out.push_back({found->name, found->summary, {}});
        return out;
    }
    if (line[open] != '{') return out;
    const JsonPlace place = place_in(line.substr(open));
    if (place.at == JsonPlace::At::Key) {
        std::string head(line.substr(0, open + place.from));
        for (const LogArg& arg : found->args)
            if (out.size() < max && !place.taken.count(arg.name) && arg.name.starts_with(place.partial))
                out.push_back({arg.name, doc_of(arg), head + "\"" + arg.name + "\": "});
    } else if (place.at == JsonPlace::At::Value) {
        for (const LogArg& arg : found->args)
            if (arg.name == place.key) out.push_back({arg.name, doc_of(arg), {}});
    }
    return out;
}

}  // namespace fa::editor
