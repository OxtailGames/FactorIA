// Reads C++ sources for the tests that guard the snapshots (test_snapshot_members.cpp of physics and runtime): the data
// members of a struct or class, so a new one fails a test until somebody says what a snapshot does with it. Names, not
// sizeof: a new member that fits in padding keeps the size, and sizes differ between standard libraries.
#pragma once

#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <cstddef>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <set>
#include <sstream>
#include <string>
#include <vector>

namespace fa::test_sources {

// The file without comments, string literals and preprocessor lines.
inline std::string code_of(const std::string& path) {
    // (tests run from the repository root)
    std::ifstream in(std::filesystem::path(path), std::ios::binary);
    REQUIRE_MESSAGE(in.good(), "cannot read " << path << " from the working directory");
    const std::string s{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    std::string out;
    bool lineStart = true;
    for (std::size_t i = 0; i < s.size(); ++i) {
        const char c = s[i];
        const char next = i + 1 < s.size() ? s[i + 1] : '\0';
        if (c == '/' && next == '/') {
            while (i < s.size() && s[i] != '\n') ++i;
            out += '\n';
            lineStart = true;
        } else if (c == '/' && next == '*') {
            const std::size_t end = s.find("*/", i + 2);
            i = end == std::string::npos ? s.size() : end + 1;
        } else if (c == '#' && lineStart) {
            // to the end of the line, or of its continuation lines (CRLF checkouts included)
            for (; i < s.size(); ++i)
                if (s[i] == '\n' && s[s[i - 1] == '\r' ? i - 2 : i - 1] != '\\') break;
            out += '\n';
        } else if (c == '"' || (c == '\'' && (i == 0 || !std::isalnum(static_cast<unsigned char>(s[i - 1]))))) {
            for (++i; i < s.size() && s[i] != c; ++i)
                if (s[i] == '\\') ++i;
            out += "0";
        } else {
            out += c;
            if (c == '\n')
                lineStart = true;
            else if (!std::isspace(static_cast<unsigned char>(c)))
                lineStart = false;
        }
    }
    return out;
}

// The index of the brace that closes the one at `open`.
inline std::size_t closing(const std::string& s, std::size_t open) {
    int depth = 0;
    for (std::size_t i = open; i < s.size(); ++i) {
        if (s[i] == '{') ++depth;
        if (s[i] == '}' && --depth == 0) return i;
    }
    return s.size();
}

inline bool word_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; }

inline std::vector<std::string> words(const std::string& s) {
    std::vector<std::string> out;
    std::string word;
    for (const char c : s + " ") {
        if (word_char(c)) {
            word += c;
        } else if (!word.empty()) {
            out.push_back(word);
            word.clear();
        }
    }
    return out;
}

// What is between the braces of `struct name {...}` or `class name {...}` in `code`.
inline std::string body_of(const std::string& code, const std::string& name) {
    for (std::size_t at = code.find(name); at != std::string::npos; at = code.find(name, at + 1)) {
        if (at + name.size() < code.size() && word_char(code[at + name.size()])) continue;
        const std::vector<std::string> before = words(code.substr(at < 8 ? 0 : at - 8, at < 8 ? at : 8));
        if (before.empty() || (before.back() != "struct" && before.back() != "class")) continue;
        const std::size_t open = code.find_first_of("{;", at);
        if (open == std::string::npos || code[open] == ';') continue;  // a forward declaration
        return code.substr(open + 1, closing(code, open) - open - 1);
    }
    FAIL("no definition of " << name);
    return {};
}

// Whether `statement` declares a function: a '(' outside template arguments and before any initializer.
inline bool is_function(const std::string& statement) {
    int angle = 0;
    for (const char c : statement) {
        if (c == '<') ++angle;
        if (c == '>') --angle;
        if (angle > 0) continue;
        if (c == '(') return true;
        if (c == '=') return false;
    }
    return false;
}

// The data members declared directly in a struct body.
inline std::set<std::string> members_of(const std::string& body) {
    std::set<std::string> names;
    std::string statement;
    auto flush = [&] {
        for (const char* label : {"public:", "private:", "protected:"})
            for (std::size_t at = statement.find(label); at != std::string::npos; at = statement.find(label))
                statement.erase(at, std::string(label).size());
        const std::vector<std::string> w = words(statement);
        const bool skip = w.empty() || w[0] == "using" || w[0] == "friend" || w[0] == "static" || w[0] == "template" ||
                          w[0] == "typedef" ||
                          ((w[0] == "struct" || w[0] == "class" || w[0] == "enum") && w.size() < 3) ||
                          is_function(statement);
        if (!skip) {
            // one declarator per comma outside brackets; its name is the last word before '=', '[' or a brace
            std::string declarator;
            int depth = 0;
            bool initializer = false;
            for (const char c : statement + ",") {
                if (c == '<' && !initializer) ++depth;
                if (c == '>' && !initializer) --depth;
                if (c == '(' || c == '[' || c == '{') ++depth;
                if (c == ')' || c == ']' || c == '}') --depth;
                if (c == ',' && depth == 0) {
                    const std::size_t end = declarator.find_first_of("=[{");
                    const std::vector<std::string> d = words(declarator.substr(0, end));
                    if (!d.empty()) names.insert(d.back());
                    declarator.clear();
                    initializer = false;
                    continue;
                }
                if (c == '=') initializer = true;
                declarator += c;
            }
        }
        statement.clear();
    };
    for (std::size_t i = 0; i < body.size(); ++i) {
        const char c = body[i];
        if (c == ';') {
            flush();
        } else if (c == '{') {
            const std::size_t end = closing(body, i);
            // A brace inside parentheses (`f(Params p = {})`) is part of the statement, not a block.
            if (std::count(statement.begin(), statement.end(), '(') >
                std::count(statement.begin(), statement.end(), ')')) {
                statement += "{}";
                i = end;
                continue;
            }
            std::size_t next = end + 1;
            while (next < body.size() && std::isspace(static_cast<unsigned char>(body[next]))) ++next;
            std::string head = statement;
            for (const char* label : {"public:", "private:", "protected:"})
                if (const std::size_t at = head.find(label); at != std::string::npos) head.erase(0, at);
            const std::vector<std::string> w = words(head);
            const bool type = std::any_of(w.begin(), w.end(), [](const std::string& x) {
                return x == "struct" || x == "class" || x == "enum" || x == "union";
            });
            if (type && head.find('=') == std::string::npos && !is_function(head)) {
                statement.clear();  // `struct X {...} member;` declares what follows the block
            } else if (is_function(head) && next < body.size() && (body[next] == ',' || body[next] == '{')) {
                statement += "{}";  // `: a_{x}, b_{y} {` of a constructor: its body comes later
            } else if (is_function(head)) {
                statement.clear();  // a function body
            } else {
                statement += "{}";  // a braced initializer
            }
            i = end;
        } else {
            statement += c;
        }
    }
    return names;
}

inline std::string joined(const std::set<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "" : " ") + n;
    return out;
}

// Fails when the members of `body` are not exactly the ones listed (space separated) in `expected`. `howTo` says what
// whoever added or removed one has to do.
inline void check_members(const std::string& what, const std::string& body, const std::string& expected,
                          const char* howTo) {
    std::set<std::string> known;
    std::istringstream list(expected);
    for (std::string n; list >> n;) known.insert(n);
    const std::set<std::string> found = members_of(body);
    std::set<std::string> added, removed;
    std::set_difference(found.begin(), found.end(), known.begin(), known.end(), std::inserter(added, added.end()));
    std::set_difference(known.begin(), known.end(), found.begin(), found.end(), std::inserter(removed, removed.end()));
    INFO(what << ": new members [" << joined(added) << "], gone [" << joined(removed) << "].");
    INFO(howTo);
    CHECK(added.empty());
    CHECK(removed.empty());
}

}  // namespace fa::test_sources
