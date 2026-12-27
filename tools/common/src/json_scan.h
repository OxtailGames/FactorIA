// A JSON text read as tokens (shared by project.graph, which reads a data dump this way, and assets.move, which rewrites
// strings in place so the rest of a file keeps its bytes).
#pragma once

#include <atomic>
#include <string>
#include <vector>

#include "fa/core/json.h"

namespace fa::tooling_detail {

inline constexpr int kMaxJsonDepth = 128;

// A key as a JSON pointer spells it.
inline std::string pointer_escape(const std::string& key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

// A JSON text read as tokens, no document tree: every string with its JSON pointer, keys included (`isKey`), and where it is:
// text[begin, end) is the string with its quotes. `on` returning false stops the scan. Nesting deeper than kMaxJsonDepth ends it. Not a validator: it reads what a valid document says and skips what it cannot make sense of.
template <class F>
void scan_json_text(const std::string& t, const std::atomic<bool>* cancel, F&& on) {
    struct Frame {
        bool array = false;
        int index = 0;
        std::string key;
    };
    std::vector<Frame> stack;
    auto pointer = [&] {
        std::string p;
        for (const Frame& f : stack) p += "/" + (f.array ? std::to_string(f.index) : pointer_escape(f.key));
        return p;
    };
    for (std::size_t i = 0; i < t.size(); ++i) {
        if ((i & 0xFFFFF) == 0 && cancel && cancel->load()) return;
        const char c = t[i];
        if (c == '{' || c == '[') {
            if (int(stack.size()) >= kMaxJsonDepth) return;
            Frame f;
            f.array = c == '[';
            stack.push_back(std::move(f));
            // An object's first string is a key; a key is set when it is read.
            if (c == '{') stack.back().key.clear();
        } else if (c == '}' || c == ']') {
            if (!stack.empty()) stack.pop_back();
        } else if (c == ',') {
            if (!stack.empty() && stack.back().array) ++stack.back().index;
        } else if (c == '"') {
            std::size_t j = i + 1;
            bool escaped = false;
            while (j < t.size() && t[j] != '"') j += t[j] == '\\' ? (escaped = true, 2) : 1;
            if (j >= t.size()) return;  // unterminated
            std::string value = t.substr(i + 1, j - i - 1);
            if (escaped) {
                auto parsed = Json::parse(t.substr(i, j - i + 1), nullptr, false);
                if (!parsed.is_string()) {
                    i = j;
                    continue;
                }
                value = parsed.get<std::string>();
            }
            std::size_t k = j + 1;
            while (k < t.size() && (t[k] == ' ' || t[k] == '\t' || t[k] == '\r' || t[k] == '\n')) ++k;
            const bool isKey = k < t.size() && t[k] == ':' && !stack.empty() && !stack.back().array;
            if (isKey) stack.back().key = value;
            if (!on(value, isKey, pointer, i, j + 1)) return;
            i = j;
        }
    }
}

}  // namespace fa::tooling_detail
