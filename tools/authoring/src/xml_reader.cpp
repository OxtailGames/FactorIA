#include "xml_reader.h"

#include <algorithm>
#include <format>

namespace fa::maps {

namespace {

bool is_space(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }
bool is_name_char(char c) {
    return !is_space(c) && c != '=' && c != '>' && c != '/' && c != '<' && c != '"' && c != '\'';
}

void append_utf8(std::string& out, std::uint32_t cp) {
    if (cp < 0x80) {
        out += static_cast<char>(cp);
    } else if (cp < 0x800) {
        out += static_cast<char>(0xC0 | (cp >> 6));
        out += static_cast<char>(0x80 | (cp & 0x3F));
    } else if (cp < 0x10000) {
        out += static_cast<char>(0xE0 | (cp >> 12));
        out += static_cast<char>(0x80 | ((cp >> 6) & 0x3F));
        out += static_cast<char>(0x80 | (cp & 0x3F));
    } else {
        out += static_cast<char>(0xF0 | (cp >> 18));
        out += static_cast<char>(0x80 | ((cp >> 12) & 0x3F));
        out += static_cast<char>(0x80 | ((cp >> 6) & 0x3F));
        out += static_cast<char>(0x80 | (cp & 0x3F));
    }
}

class Parser {
public:
    Parser(std::string_view text, std::string_view file, const XmlLimits& limits)
        : s_(text), file_(file), lim_(limits) {}

    Result<std::unique_ptr<XmlNode>> run() {
        if (s_.size() > lim_.maxBytes)
            return Error{
                std::format("{}: the XML text is {} bytes, over the limit of {}", file_, s_.size(), lim_.maxBytes),
                "Split the map, or raise \"importLimits.maxFileBytes\" in factoria.json."};
        if (s_.substr(0, 3) == "\xEF\xBB\xBF") p_ = 3;
        std::unique_ptr<XmlNode> root;
        std::vector<XmlNode*> open;
        while (p_ < s_.size()) {
            if (s_[p_] != '<') {
                const std::size_t end = std::min(s_.find('<', p_), s_.size());
                const std::string_view raw = s_.substr(p_, end - p_);
                if (!open.empty()) {
                    auto dec = decode(raw, p_);
                    if (!dec.ok()) return dec.error();
                    open.back()->text += *dec;
                } else if (!std::all_of(raw.begin(), raw.end(), is_space)) {
                    return fail("text outside the root element", "Put the text inside an element.", p_);
                }
                p_ = end;
                continue;
            }
            if (starts("<!--")) {
                const std::size_t end = s_.find("-->", p_ + 4);
                if (end == std::string_view::npos) return fail("a comment is never closed", "End it with -->.", p_);
                p_ = end + 3;
            } else if (starts("<![CDATA[")) {
                const std::size_t end = s_.find("]]>", p_ + 9);
                if (end == std::string_view::npos)
                    return fail("a CDATA section is never closed", "End it with ]]>.", p_);
                if (!open.empty()) open.back()->text.append(s_.substr(p_ + 9, end - p_ - 9));
                p_ = end + 3;
            } else if (starts("<?")) {
                const std::size_t end = s_.find("?>", p_ + 2);
                if (end == std::string_view::npos)
                    return fail("a processing instruction is never closed", "End it with ?>.", p_);
                p_ = end + 2;
            } else if (starts("<!")) {  // <!DOCTYPE ...>: skipped, never interpreted
                int brackets = 0;
                std::size_t q = p_ + 2;
                for (; q < s_.size(); ++q) {
                    if (s_[q] == '[')
                        ++brackets;
                    else if (s_[q] == ']')
                        --brackets;
                    else if (s_[q] == '>' && brackets <= 0)
                        break;
                }
                if (q >= s_.size()) return fail("a <!...> declaration is never closed", "End it with >.", p_);
                p_ = q + 1;
            } else if (starts("</")) {
                const std::size_t start = p_;
                p_ += 2;
                const std::string name = read_name();
                while (p_ < s_.size() && is_space(s_[p_])) ++p_;
                if (p_ >= s_.size() || s_[p_] != '>')
                    return fail("the closing tag </" + name + " has no >", "Write </" + name + ">.", start);
                ++p_;
                if (open.empty())
                    return fail("</" + name + "> closes an element that is not open", "Remove it.", start);
                if (open.back()->name != name)
                    return fail("</" + name + "> does not match <" + open.back()->name + "> (opened at line " +
                                    std::to_string(open.back()->line) + ")",
                                "Close the elements in the order they were opened.", start);
                open.pop_back();
            } else {
                const std::size_t start = p_;
                if (++nodes_ > lim_.maxNodes)
                    return fail(std::format("more than {} elements", lim_.maxNodes),
                                "A map this large cannot be read as XML: save its tile layers as CSV or Base64 data in "
                                "Tiled (Map > Map Properties > Tile Layer Format), or split it into smaller maps.",
                                start);
                if (open.empty() && root) return fail("a second root element", "Keep one root element.", start);
                if (static_cast<int>(open.size()) >= lim_.maxDepth)
                    return fail(std::format("elements are nested more than {} levels deep", lim_.maxDepth),
                                "A map file nests a dozen levels at most: the file is damaged.", start);
                auto node = std::make_unique<XmlNode>();
                position(start, node->line, node->column);
                ++p_;
                node->name = read_name();
                if (node->name.empty()) return fail("a '<' with no element name", "Write <name ...>.", start);
                bool selfClosing = false;
                if (auto r = read_attributes(*node, selfClosing); !r.ok()) return r.error();
                XmlNode* raw = node.get();
                if (open.empty())
                    root = std::move(node);
                else
                    open.back()->children.push_back(std::move(node));
                if (!selfClosing) open.push_back(raw);
            }
        }
        if (!open.empty())
            return fail("<" + open.back()->name + "> (line " + std::to_string(open.back()->line) + ") is never closed",
                        "Add </" + open.back()->name + ">.", s_.size());
        if (!root) return fail("the file has no element", "A map file starts with <map ...>.", 0);
        return root;
    }

private:
    bool starts(std::string_view t) const { return s_.compare(p_, t.size(), t) == 0; }

    // Line and column of `offset`. Offsets of start tags only grow, so the count continues from the last one (a document
    // of a million elements is not scanned a million times); an earlier offset (an error) counts again from the start.
    void position(std::size_t offset, int& line, int& column) const {
        const std::size_t end = std::min(offset, s_.size());
        if (end < posOffset_) {
            posOffset_ = 0;
            posLine_ = 1;
            posLineStart_ = 0;
        }
        for (std::size_t i = posOffset_; i < end; ++i)
            if (s_[i] == '\n') {
                ++posLine_;
                posLineStart_ = i + 1;
            }
        posOffset_ = end;
        line = posLine_;
        column = static_cast<int>(end - posLineStart_) + 1;
    }

    Error fail(const std::string& what, const std::string& hint, std::size_t offset) const {
        int line = 0, col = 0;
        position(offset, line, col);
        return Error{std::format("{}:{}:{}: {}", file_, line, col, what), hint};
    }

    std::string read_name() {
        const std::size_t b = p_;
        while (p_ < s_.size() && is_name_char(s_[p_])) ++p_;
        return std::string(s_.substr(b, p_ - b));
    }

    Result<std::string> decode(std::string_view raw, std::size_t base) const {
        if (raw.find('&') == std::string_view::npos) return std::string(raw);
        std::string out;
        out.reserve(raw.size());
        for (std::size_t i = 0; i < raw.size(); ++i) {
            if (raw[i] != '&') {
                out += raw[i];
                continue;
            }
            const std::size_t semi = raw.find(';', i);
            if (semi == std::string_view::npos || semi - i > 12)
                return fail("an '&' that starts no entity", "Write &amp; for a literal &.", base + i);
            const std::string_view name = raw.substr(i + 1, semi - i - 1);
            if (name == "lt")
                out += '<';
            else if (name == "gt")
                out += '>';
            else if (name == "amp")
                out += '&';
            else if (name == "quot")
                out += '"';
            else if (name == "apos")
                out += '\'';
            else if (name.size() > 1 && name[0] == '#') {
                std::uint32_t cp = 0;
                const bool hex = name[1] == 'x';
                const std::string_view digits = name.substr(hex ? 2 : 1);
                if (digits.empty()) return fail("an empty character reference", "Write &#65; or &#x41;.", base + i);
                for (char c : digits) {
                    int d = -1;
                    if (c >= '0' && c <= '9')
                        d = c - '0';
                    else if (hex && c >= 'a' && c <= 'f')
                        d = c - 'a' + 10;
                    else if (hex && c >= 'A' && c <= 'F')
                        d = c - 'A' + 10;
                    if (d < 0)
                        return fail("a damaged character reference &" + std::string(name) + ";",
                                    "Write &#65; or &#x41;.", base + i);
                    cp = cp * (hex ? 16u : 10u) + static_cast<std::uint32_t>(d);
                    if (cp > 0x10FFFF) break;
                }
                if (cp == 0 || cp > 0x10FFFF || (cp >= 0xD800 && cp < 0xE000))
                    return fail("character reference &" + std::string(name) + "; is not a valid character",
                                "Use a code point between 1 and 10FFFF.", base + i);
                append_utf8(out, cp);
            } else {
                return fail("unknown entity &" + std::string(name) + ";",
                            "XML defines only &lt; &gt; &amp; &quot; &apos; and numeric references.", base + i);
            }
            i = semi;
        }
        return out;
    }

    Result<void> read_attributes(XmlNode& node, bool& selfClosing) {
        for (;;) {
            while (p_ < s_.size() && is_space(s_[p_])) ++p_;
            if (p_ >= s_.size())
                return fail("the tag <" + node.name + " is never finished", "End it with > or />.", p_);
            if (s_[p_] == '>') {
                ++p_;
                return {};
            }
            if (s_[p_] == '/') {
                if (p_ + 1 >= s_.size() || s_[p_ + 1] != '>')
                    return fail("a '/' inside <" + node.name + "> that is not />", "Write />.", p_);
                p_ += 2;
                selfClosing = true;
                return {};
            }
            const std::size_t nameAt = p_;
            const std::string key = read_name();
            if (key.empty())
                return fail("an attribute with no name in <" + node.name + ">", "Write name=\"value\".", p_);
            while (p_ < s_.size() && is_space(s_[p_])) ++p_;
            if (p_ >= s_.size() || s_[p_] != '=')
                return fail("attribute '" + key + "' has no value", "Write " + key + "=\"value\".", nameAt);
            ++p_;
            while (p_ < s_.size() && is_space(s_[p_])) ++p_;
            if (p_ >= s_.size() || (s_[p_] != '"' && s_[p_] != '\''))
                return fail("the value of '" + key + "' is not quoted", "Write " + key + "=\"value\".", p_);
            const char quote = s_[p_++];
            const std::size_t end = s_.find(quote, p_);
            if (end == std::string_view::npos)
                return fail("the value of '" + key + "' is never closed", "Close it with a quote.", p_);
            if (node.attrs.size() >= lim_.maxAttributes)
                return fail(std::format("<{}> has more than {} attributes", node.name, lim_.maxAttributes),
                            "A map element has a dozen attributes: the file is damaged or hostile.", nameAt);
            for (const auto& a : node.attrs)
                if (a.first == key)
                    return fail("attribute '" + key + "' appears twice in <" + node.name + ">", "Remove one.", nameAt);
            auto value = decode(s_.substr(p_, end - p_), p_);
            if (!value.ok()) return value.error();
            node.attrs.emplace_back(key, std::move(*value));
            p_ = end + 1;
        }
    }

    std::string_view s_;
    std::string_view file_;
    XmlLimits lim_;
    std::size_t p_ = 0;
    std::size_t nodes_ = 0;
    mutable std::size_t posOffset_ = 0, posLineStart_ = 0;
    mutable int posLine_ = 1;
};

}  // namespace

Result<std::unique_ptr<XmlNode>> parse_xml(std::string_view text, std::string_view file, const XmlLimits& limits) {
    return Parser(text, file, limits).run();
}

}  // namespace fa::maps
