// The flow graph of the Dialogue panel with no window (dialogue_graph.h).
#include "dialogue_graph.h"

#include <cctype>
#include <algorithm>
#include <cmath>
#include <deque>
#include <set>
#include <unordered_map>

namespace fa::editor {

namespace {

using NodeIndex = std::unordered_map<std::string, int>;

NodeIndex index_nodes(const DialogueDoc& doc) {
    NodeIndex index;
    for (std::size_t i = 0; i < doc.nodes.size(); ++i)
        index.emplace(doc.nodes[i].name, int(i));  // the first of two equal names
    return index;
}

void collect_links(const NodeIndex& index, int from, const std::vector<DialogueStmt>& block, DialogueLinkKind kind,
                   const std::string& label, std::vector<DialogueLink>& out) {
    for (const DialogueStmt& s : block) {
        switch (s.kind) {
            case DialogueStmtKind::Jump: {
                DialogueLink l;
                l.from = from;
                l.target = s.target;
                l.kind = kind;
                l.label = label;
                l.line = s.line;
                l.column = std::max(1, s.targetColumn);
                if (auto it = index.find(s.target); it != index.end()) {
                    l.to = it->second;
                } else {
                    l.dangling = true;
                }
                out.push_back(std::move(l));
                break;
            }
            case DialogueStmtKind::Choices:
                for (const DialogueChoice& c : s.choices)
                    collect_links(index, from, c.body, DialogueLinkKind::Choice, c.text.text, out);
                break;
            case DialogueStmtKind::If:
                for (std::size_t b = 0; b < s.branches.size(); ++b) {
                    const DialogueBranch& br = s.branches[b];
                    const std::string text =
                        br.isElse ? std::string("else") : std::string(b == 0 ? "if " : "elif ") + br.cond.source;
                    collect_links(index, from, br.body, DialogueLinkKind::Branch, text, out);
                }
                break;
            default: break;
        }
    }
}

void summarize(const std::vector<DialogueStmt>& block, DialogueNodeSummary& out,
               std::vector<std::string>& choiceTexts) {
    for (const DialogueStmt& s : block) {
        switch (s.kind) {
            case DialogueStmtKind::Line:
                ++out.lines;
                if (int(out.preview.size()) < kDialoguePreviewLines)
                    out.preview.push_back(s.speaker.empty() ? s.text.text : s.speaker + ": " + s.text.text);
                break;
            case DialogueStmtKind::Choices:
                for (const DialogueChoice& c : s.choices) {
                    ++out.choices;
                    if (int(choiceTexts.size()) < kDialoguePreviewLines) choiceTexts.push_back("* " + c.text.text);
                    summarize(c.body, out, choiceTexts);
                }
                break;
            case DialogueStmtKind::If:
                for (const DialogueBranch& b : s.branches) summarize(b.body, out, choiceTexts);
                break;
            case DialogueStmtKind::End: out.ends = true; break;
            case DialogueStmtKind::Jump:
                if (s.target == kDialogueEndTarget) out.ends = true;
                break;
            default: break;
        }
    }
}

int round_cell(float v, float step) { return int(std::lround(v / step)); }

}  // namespace

std::vector<DialogueLink> dialogue_links(const DialogueDoc& doc) {
    const NodeIndex index = index_nodes(doc);
    std::vector<DialogueLink> out;
    for (std::size_t i = 0; i < doc.nodes.size(); ++i)
        collect_links(index, int(i), doc.nodes[i].body, DialogueLinkKind::Jump, std::string(), out);
    return out;
}

std::string dialogue_clip(std::string_view text, int maxChars) {
    std::string out;
    int chars = 0;
    std::size_t i = 0;
    bool cut = false;
    while (i < text.size()) {
        std::size_t j = i + 1;
        while (j < text.size() && (static_cast<unsigned char>(text[j]) & 0xC0) == 0x80) ++j;
        if (chars >= maxChars) {
            cut = true;
            break;
        }
        const std::string_view ch = text.substr(i, j - i);
        out += (ch == "\n" || ch == "\r" || ch == "\t") ? std::string_view(" ") : ch;
        ++chars;
        i = j;
    }
    if (cut) out += "...";
    return out;
}

DialogueNodeSummary dialogue_node_summary(const DialogueNode& node) {
    DialogueNodeSummary s;
    std::vector<std::string> choiceTexts;
    summarize(node.body, s, choiceTexts);
    if (s.preview.empty()) s.preview = choiceTexts;
    for (std::string& line : s.preview) line = dialogue_clip(line, 60);
    return s;
}

// ------------------------------------------------------------------------------------------------------------------- layout --
void DialogueLayout::clear() { *this = DialogueLayout{}; }

void DialogueLayout::set_pins(const std::map<std::string, DialoguePoint>& pins) {
    pins_ = pins;
    for (auto& [key, e] : entries_) {
        const auto it = pins_.find(key);
        if (it != pins_.end()) e.pos = it->second;
    }
    for (std::size_t i = 0; i < keys_.size(); ++i) {
        const auto it = pins_.find(keys_[i]);
        pinned_[i] = it != pins_.end();
        if (it != pins_.end()) pos_[i] = it->second;
    }
}

void DialogueLayout::update(const DialogueDoc& doc, const std::vector<DialogueLink>& links) {
    const int n = int(doc.nodes.size());
    // The key of a node is its name; a second node with the same name (an error of the file) gets "#2".
    std::vector<std::string> keys;
    keys.resize(std::size_t(n));
    {
        std::map<std::string, int> count;
        for (int i = 0; i < n; ++i) {
            const std::string& name = doc.nodes[std::size_t(i)].name;
            const int c = ++count[name];
            keys[std::size_t(i)] = c == 1 ? name : name + "#" + std::to_string(c);
        }
    }
    const std::set<std::string> now(keys.begin(), keys.end());
    // A node that vanished and one that appeared on the same header line are one node that was renamed: it keeps its place.
    std::map<int, std::string> vanishedByLine;
    for (const auto& [key, e] : entries_)
        if (now.count(key) == 0) vanishedByLine[e.line] = key;
    for (int i = 0; i < n; ++i) {
        const std::string& key = keys[std::size_t(i)];
        if (entries_.count(key) != 0 || pins_.count(key) != 0) continue;
        const auto v = vanishedByLine.find(doc.nodes[std::size_t(i)].line);
        if (v == vanishedByLine.end()) continue;
        entries_[key] = entries_[v->second];
        if (const auto p = pins_.find(v->second); p != pins_.end()) {
            pins_[key] = p->second;
            pins_.erase(p);
            pinsChanged_ = true;
        }
        vanishedByLine.erase(v);
    }
    for (auto it = entries_.begin(); it != entries_.end();) {
        if (now.count(it->first) == 0)
            it = entries_.erase(it);
        else
            ++it;
    }

    // The cells the nodes that have a place stand on.
    std::set<std::pair<int, int>> occupied;
    for (int i = 0; i < n; ++i) {
        const auto e = entries_.find(keys[std::size_t(i)]);
        if (e == entries_.end()) continue;
        if (const auto p = pins_.find(keys[std::size_t(i)]); p != pins_.end()) e->second.pos = p->second;
        e->second.layer = std::max(0, round_cell(e->second.pos.x, kColW));
        e->second.row = round_cell(e->second.pos.y, kRowH);
        occupied.insert({e->second.layer, e->second.row});
    }

    // Order of the new nodes: breadth first from the start node, then from every node that is still unplaced in file order.
    std::vector<std::vector<int>> out;
    out.resize(std::size_t(n));
    for (const DialogueLink& l : links)
        if (l.to >= 0 && l.from >= 0 && l.from < n && l.to < n) out[std::size_t(l.from)].push_back(l.to);
    std::vector<int> parent(std::size_t(n), -1), order;
    std::vector<char> reached(std::size_t(n), 0);
    auto walk = [&](int root) {
        std::deque<int> queue{root};
        reached[std::size_t(root)] = 1;
        while (!queue.empty()) {
            const int at = queue.front();
            queue.pop_front();
            order.push_back(at);
            for (int to : out[std::size_t(at)]) {
                if (reached[std::size_t(to)]) continue;
                reached[std::size_t(to)] = 1;
                parent[std::size_t(to)] = at;
                queue.push_back(to);
            }
        }
    };
    const std::string startName = doc.start_node();
    for (int i = 0; i < n; ++i)
        if (doc.nodes[std::size_t(i)].name == startName) {
            walk(i);
            break;
        }
    for (int i = 0; i < n; ++i)
        if (!reached[std::size_t(i)]) walk(i);

    for (int i : order) {
        const std::string& key = keys[std::size_t(i)];
        if (entries_.count(key) != 0) continue;
        Entry e;
        e.line = doc.nodes[std::size_t(i)].line;
        if (const auto p = pins_.find(key); p != pins_.end()) {
            e.pos = p->second;
            e.layer = std::max(0, round_cell(e.pos.x, kColW));
            e.row = round_cell(e.pos.y, kRowH);
        } else {
            int layer = 0, row = 0;
            if (parent[std::size_t(i)] >= 0) {
                const Entry& pe = entries_[keys[std::size_t(parent[std::size_t(i)])]];
                layer = pe.layer + 1;
                row = pe.row;
            }
            while (occupied.count({layer, row}) != 0) ++row;
            e.layer = layer;
            e.row = row;
            e.pos = DialoguePoint{float(layer) * kColW, float(row) * kRowH};
        }
        occupied.insert({e.layer, e.row});
        entries_[key] = e;
    }

    keys_ = std::move(keys);
    pos_.assign(std::size_t(n), DialoguePoint{});
    pinned_.assign(std::size_t(n), 0);
    for (int i = 0; i < n; ++i) {
        Entry& e = entries_[keys_[std::size_t(i)]];
        e.line = doc.nodes[std::size_t(i)].line;
        pos_[std::size_t(i)] = e.pos;
        pinned_[std::size_t(i)] = pins_.count(keys_[std::size_t(i)]) != 0;
    }
}

void DialogueLayout::move(int node, DialoguePoint to) {
    if (node < 0 || node >= node_count()) return;
    to.x = std::round(to.x);
    to.y = std::round(to.y);
    const std::string& key = keys_[std::size_t(node)];
    pins_[key] = to;
    pos_[std::size_t(node)] = to;
    pinned_[std::size_t(node)] = 1;
    Entry& e = entries_[key];
    e.pos = to;
    e.layer = std::max(0, round_cell(to.x, kColW));
    e.row = round_cell(to.y, kRowH);
    pinsChanged_ = true;
}

void DialogueLayout::unpin(int node) {
    if (node < 0 || node >= node_count() || !pinned_[std::size_t(node)]) return;
    pins_.erase(keys_[std::size_t(node)]);
    entries_.erase(keys_[std::size_t(node)]);  // update() places it again
    pinned_[std::size_t(node)] = 0;
    pinsChanged_ = true;
}

std::map<std::string, DialoguePoint> DialogueLayout::pins() const { return pins_; }

bool DialogueLayout::take_pins_changed() {
    const bool changed = pinsChanged_;
    pinsChanged_ = false;
    return changed;
}

int DialogueLayout::node_at(DialoguePoint p) const {
    for (int i = node_count() - 1; i >= 0; --i) {
        const DialoguePoint& b = pos_[std::size_t(i)];
        if (p.x >= b.x && p.x <= b.x + kBoxW && p.y >= b.y && p.y <= b.y + kBoxH) return i;
    }
    return -1;
}

void DialogueLayout::bounds(float* x0, float* y0, float* x1, float* y1) const {
    float a = 0, b = 0, c = 0, d = 0;
    for (int i = 0; i < node_count(); ++i) {
        const DialoguePoint& p = pos_[std::size_t(i)];
        if (i == 0) {
            a = p.x;
            b = p.y;
            c = p.x + kBoxW;
            d = p.y + kBoxH;
        } else {
            a = std::min(a, p.x);
            b = std::min(b, p.y);
            c = std::max(c, p.x + kBoxW);
            d = std::max(d, p.y + kBoxH);
        }
    }
    if (x0) *x0 = a;
    if (y0) *y0 = b;
    if (x1) *x1 = c;
    if (y1) *y1 = d;
}

// ------------------------------------------------------------------------------------------------------------------ sidecar --
std::string dialogue_layout_path(const std::string& dialoguePath) {
    // Injective: every '_' of the path is "_u", a separator "__", and a character a file name may not hold on Windows (or a
    // control character) "_" and two hex digits; so no two paths share a file.
    std::string name;
    for (char c : dialoguePath) {
        const unsigned char u = static_cast<unsigned char>(c);
        if (c == '/' || c == '\\')
            name += "__";
        else if (c == '_')
            name += "_u";
        else if (u < 0x20 || u == 0x7f || std::string_view(":*?\"<>|").find(c) != std::string_view::npos) {
            static const char* hex = "0123456789abcdef";
            name += '_';
            name += hex[u >> 4];
            name += hex[u & 15];
        } else
            name += c;
    }
    // Windows reserves the names of devices whatever follows them ("con.dialogue.json" is the console): a name whose part before
    // the first '.' is one gets "_r" in front. No other name starts with "_r" ('_' is always followed by 'u' or a hex digit).
    std::string stem = name.substr(0, name.find('.'));
    for (char& c : stem) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    const bool numbered = stem.size() == 4 && (stem.compare(0, 3, "com") == 0 || stem.compare(0, 3, "lpt") == 0) &&
                          stem[3] >= '1' && stem[3] <= '9';
    if (stem == "con" || stem == "prn" || stem == "aux" || stem == "nul" || numbered) name.insert(0, "_r");
    return std::string(".factoria/dialogue-layout/") + name + ".json";
}

Json dialogue_layout_to_json(const std::string& dialoguePath, const std::map<std::string, DialoguePoint>& pins) {
    Json nodes = Json::object();
    for (const auto& [name, p] : pins) nodes[name] = Json::object({{"x", std::lround(p.x)}, {"y", std::lround(p.y)}});
    return Json::object({{"format", kDialogueLayoutFormat}, {"file", dialoguePath}, {"nodes", nodes}});
}

Result<std::map<std::string, DialoguePoint>> dialogue_layout_from_json(const Json& json) {
    if (!json.is_object())
        return make_error("the layout file is not a JSON object.",
                          "Delete it (.factoria/dialogue-layout/...): the panel lays the nodes out again.");
    if (!json.contains("format") || !json["format"].is_string() ||
        json["format"].get_ref<const std::string&>() != kDialogueLayoutFormat)
        return make_error("/format must be \"" + std::string(kDialogueLayoutFormat) + "\".",
                          "Delete the file: the panel lays the nodes out again and writes a new one.");
    std::map<std::string, DialoguePoint> out;
    if (!json.contains("nodes")) return out;
    const Json& nodes = json["nodes"];
    if (!nodes.is_object()) return make_error("/nodes must be an object {node: {x, y}}.");
    for (auto it = nodes.begin(); it != nodes.end(); ++it) {
        const Json& p = it.value();
        const std::string at = "/nodes/" + it.key();
        if (!p.is_object() || !p.contains("x") || !p.contains("y"))
            return make_error(at + " must be an object {x, y}.");
        if (!p["x"].is_number()) return make_error(at + "/x must be a number.");
        if (!p["y"].is_number()) return make_error(at + "/y must be a number.");
        auto clamp = [](double v) { return float(std::round(std::clamp(v, -100000.0, 100000.0))); };
        out[it.key()] = DialoguePoint{clamp(p["x"].get<double>()), clamp(p["y"].get<double>())};
    }
    return out;
}

// ----------------------------------------------------------------------------------------------------------- runner errors --
int dialogue_error_line(const std::string& message) {
    const std::string mark = ": line ";
    for (std::size_t at = message.find(mark); at != std::string::npos; at = message.find(mark, at + 1)) {
        std::size_t i = at + mark.size();
        int line = 0, digits = 0;
        while (i < message.size() && message[i] >= '0' && message[i] <= '9' && digits < 7) {
            line = line * 10 + (message[i] - '0');
            ++i;
            ++digits;
        }
        if (digits > 0 && i < message.size() && message[i] == ':') return line;
    }
    return 0;
}

int dialogue_error_column(const std::string& message, std::string_view lineText) {
    const std::size_t from = message.find(": line ");
    std::size_t at = message.find('`', from == std::string::npos ? 0 : from);
    while (at != std::string::npos) {
        const std::size_t end = message.find('`', at + 1);
        if (end == std::string::npos) break;
        const std::string_view quoted = std::string_view(message).substr(at + 1, end - at - 1);
        if (!quoted.empty()) {
            const std::size_t found = lineText.find(quoted);
            if (found != std::string_view::npos) {
                int column = 1;
                for (std::size_t i = 0; i < found; ++i)
                    if ((static_cast<unsigned char>(lineText[i]) & 0xC0) != 0x80) ++column;
                return column;
            }
        }
        at = message.find('`', end + 1);
    }
    return 1;
}

}  // namespace fa::editor
