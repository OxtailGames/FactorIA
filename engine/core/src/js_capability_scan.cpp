#include "fa/core/js_capability_scan.h"

#include <algorithm>
#include <cctype>

namespace fa {

namespace {

bool ident_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '$'; }

bool ident_before(const std::string& s, std::size_t pos) { return pos > 0 && ident_char(s[pos - 1]); }

std::size_t skip_blanks(const std::string& s, std::size_t i) {
    while (i < s.size() && std::isspace(static_cast<unsigned char>(s[i]))) ++i;
    return i;
}

// A list of string literals starting at s[i] == '[' ; false when anything else is in it.
bool read_string_list(const std::string& s, std::size_t i, std::vector<std::string>& out) {
    if (i >= s.size() || s[i] != '[') return false;
    ++i;
    for (;;) {
        i = skip_blanks(s, i);
        if (i >= s.size()) return false;
        if (s[i] == ']') return true;
        if (s[i] != '"' && s[i] != '\'') return false;
        const char q = s[i];
        const std::size_t end = s.find(q, i + 1);
        if (end == std::string::npos) return false;
        const std::string name = s.substr(i + 1, end - i - 1);
        if (name.find('\\') != std::string::npos || name.find('\n') != std::string::npos) return false;
        out.push_back(name);
        i = skip_blanks(s, end + 1);
        if (i < s.size() && s[i] == ',')
            ++i;
        else if (i < s.size() && s[i] == ']')
            return true;
        else
            return false;
    }
}

}  // namespace

// Strings, templates and comments are told apart; the inside of a template's substitution is code again (so a call to
// fa.call there is found), with nesting. Regex literals are NOT recognised (telling the `/` of a division from a regex needs a
// parser): a quote inside one can start a string that ends at the line (a backtick: later), which can only hide calls.
MaskedJs mask_js_source(const std::string& t) {
    MaskedJs m{t, t};
    // A `//` comment ends at \n, \r, U+2028 and U+2029; an unterminated '...' or "..." string only at \n and \r (ES2019
    // lets U+2028 and U+2029 stand inside a string, and QuickJS follows)
    auto line_end = [&t](std::size_t i) {
        const unsigned char c = static_cast<unsigned char>(t[i]);
        return c == '\n' || c == '\r' ||
               (c == 0xE2 && i + 2 < t.size() && static_cast<unsigned char>(t[i + 1]) == 0x80 &&
                (static_cast<unsigned char>(t[i + 2]) == 0xA8 || static_cast<unsigned char>(t[i + 2]) == 0xA9));
    };
    auto string_end = [&t](std::size_t i) { return t[i] == '\n' || t[i] == '\r'; };
    std::vector<int> subst;  // open substitutions of templates: the brace depth inside each
    enum class S { Code, Line, Block, Single, Double, Template } st = S::Code;
    auto blank = [](std::string& s, std::size_t i) {
        if (s[i] != '\n' && s[i] != '\r') s[i] = ' ';
    };
    for (std::size_t i = 0; i < t.size(); ++i) {
        const char c = t[i];
        const char n = i + 1 < t.size() ? t[i + 1] : '\0';
        switch (st) {
            case S::Code:
                if (!subst.empty() && c == '{')
                    ++subst.back();
                else if (!subst.empty() && c == '}') {
                    if (--subst.back() == 0) {
                        blank(m.bare,
                              i);  // the closing brace is not code either: an orphan `}` would unbalance declared_names
                        subst.pop_back();
                        st = S::Template;
                    }
                } else if (c == '/' && n == '/') {
                    st = S::Line;
                    blank(m.code, i);
                    blank(m.bare, i);
                } else if (c == '/' && n == '*') {
                    st = S::Block;
                    blank(m.code, i);
                    blank(m.bare, i);
                } else if (c == '\'')
                    st = S::Single;
                else if (c == '"')
                    st = S::Double;
                else if (c == '`')
                    st = S::Template;
                break;
            case S::Line:
                if (line_end(i))
                    st = S::Code;
                else {
                    blank(m.code, i);
                    blank(m.bare, i);
                }
                break;
            case S::Block:
                blank(m.code, i);
                blank(m.bare, i);
                if (c == '*' && n == '/') {
                    blank(m.code, i + 1);
                    blank(m.bare, i + 1);
                    ++i;
                    st = S::Code;
                }
                break;
            case S::Single:
            case S::Double:
            case S::Template: {
                const char q = st == S::Single ? '\'' : st == S::Double ? '"' : '`';
                if (c == '\\') {
                    blank(m.bare, i);
                    if (i + 1 < t.size()) blank(m.bare, i + 1);
                    ++i;
                } else if (st == S::Template && c == '$' && n == '{') {
                    blank(m.bare, i);  // the `${` itself is not code; what follows it is
                    blank(m.bare, i + 1);
                    ++i;
                    subst.push_back(1);
                    st = S::Code;
                } else if (c == q) {
                    st = S::Code;
                } else if (st != S::Template && string_end(i)) {
                    st = S::Code;  // an unterminated string ends at the line
                } else {
                    blank(m.bare, i);
                }
                break;
            }
        }
    }
    return m;
}

bool capability_name_is_narrow(std::string_view name) { return name == "read" || name == "state"; }

std::vector<std::string> wide_capability_names(const std::vector<std::string>& names) {
    std::vector<std::string> out;
    for (const std::string& n : names)
        if (!capability_name_is_narrow(n)) out.push_back(n);
    return out;
}

DeclaredCapabilities scan_declared_capabilities(const std::string& source, bool isTool) {
    DeclaredCapabilities out;
    const MaskedJs m = mask_js_source(source);
    const std::string key = "capabilities";
    bool unknown = false, found = false;
    std::vector<std::string> names;
    auto add = [&](const std::string& n) {
        if (std::find(names.begin(), names.end(), n) == names.end()) names.push_back(n);
    };
    for (std::size_t pos = m.code.find(key); pos != std::string::npos; pos = m.code.find(key, pos + key.size())) {
        const std::size_t after = pos + key.size();
        if (ident_before(m.code, pos)) continue;
        const bool bareKey = m.bare.compare(pos, key.size(), key) == 0;  // code, not inside a string
        const bool quotedKey = pos > 0 && after < m.code.size() &&
                               (m.code[pos - 1] == '"' || m.code[pos - 1] == '\'') &&
                               m.code[after] == m.code[pos - 1] && m.bare[pos - 1] == m.code[pos - 1];
        if (!bareKey && !quotedKey) continue;
        if (bareKey && after < m.code.size() && ident_char(m.code[after])) continue;  // capabilitiesX
        found = true;
        std::size_t i = skip_blanks(m.code, quotedKey ? after + 1 : after);
        if (i >= m.code.size() || m.code[i] != ':') {  // {capabilities}, options.capabilities, a spread...
            unknown = true;
            continue;
        }
        i = skip_blanks(m.code, i + 1);
        std::vector<std::string> list;
        if (read_string_list(m.code, i, list)) {
            for (const std::string& n : list) add(n);
        } else if (i < m.code.size() && (m.code[i] == '"' || m.code[i] == '\'')) {
            const std::size_t end = m.code.find(m.code[i], i + 1);
            if (end == std::string::npos)
                unknown = true;
            else
                add(m.code.substr(i + 1, end - i - 1));
        } else {
            unknown = true;
        }
    }
    if (unknown) {
        out.names = {"unknown"};
        out.source = "unknown";
        out.wide = true;
        return out;
    }
    if (found) {
        out.names = names;
        out.source = "declared";
        out.wide = !wide_capability_names(names).empty();
        return out;
    }
    // Nothing declared.
    out.source = "default";
    if (!isTool) {
        out.names = {"read", "state"};
        return out;
    }
    // A tool follows readOnly: ["read"] when it is true, else the wide default.
    bool readOnlyTrue = false;
    const std::string ro = "readOnly";
    for (std::size_t pos = m.bare.find(ro); pos != std::string::npos; pos = m.bare.find(ro, pos + ro.size())) {
        if (ident_before(m.bare, pos)) continue;
        std::size_t i = skip_blanks(m.bare, pos + ro.size());
        if (i >= m.bare.size() || m.bare[i] != ':') continue;
        i = skip_blanks(m.bare, i + 1);
        if (m.bare.compare(i, 4, "true") == 0 && (i + 4 >= m.bare.size() || !ident_char(m.bare[i + 4])))
            readOnlyTrue = true;
    }
    if (readOnlyTrue) {
        out.names = {"read"};
    } else {
        out.names = {"read", "state", "writeProject"};
        out.wide = true;
    }
    return out;
}

std::string scan_tool_name(const std::string& source) {
    const MaskedJs m = mask_js_source(source);
    const std::size_t start = m.bare.find("export default");
    if (start == std::string::npos) return "";
    const std::string key = "name";
    for (std::size_t pos = m.bare.find(key, start); pos != std::string::npos;
         pos = m.bare.find(key, pos + key.size())) {
        if (ident_before(m.bare, pos)) continue;
        const std::size_t after = pos + key.size();
        if (after < m.bare.size() && ident_char(m.bare[after])) continue;
        std::size_t i = skip_blanks(m.bare, after);
        if (i >= m.bare.size() || m.bare[i] != ':') continue;
        i = skip_blanks(m.code, i + 1);
        if (i >= m.code.size() || (m.code[i] != '"' && m.code[i] != '\'')) continue;
        const std::size_t end = m.code.find(m.code[i], i + 1);
        if (end == std::string::npos) return "";
        std::string name = source.substr(i + 1, end - i - 1);
        for (char& c : name)
            if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '_')) c = '_';
        return name;
    }
    return "";
}

}  // namespace fa
