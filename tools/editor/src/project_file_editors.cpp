// A project's own file editors (tools/editors/<name>.js): reading what each file says of itself, and the tabs that hold
// a document open in one. A tab is a window of the project (fa/tooling/window_runtime.h) with a document of the editor's.
#include "project_file_editors.h"

#include <algorithm>
#include <cmath>
#include <exception>
#include <filesystem>
#include <format>
#include <set>
#include <system_error>
#include <unordered_map>
#include <utility>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/json_schema.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/script/window_support.h"
#include "fa/toolui/data.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/dock.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/text.h"
#include "project_windows.h"
#include "tool_form_model.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kTreeGroup = 200;              // more children than this are shown in ranges
constexpr std::size_t kSearchedMembers = 64;         // an object of fewer is searched each time
constexpr std::size_t kRememberedMembers = 100'000;  // places of members a tree of fields keeps
constexpr std::size_t kShownDifferences = 20;
constexpr std::size_t kShownErrors = 5;
constexpr std::size_t kRebaseAfter = 64;  // changes kept beside the base before a thread folds them in
constexpr double kBusyNotice = 0.5;       // seconds before a tab says its script is still at it

void sentence(toolui::Ui& ui, std::string_view key, const toolui::Text& text) {
    toolui::LabelProps props;
    props.text = text;
    props.wrap = true;
    toolui::label(ui, key, props);
}

bool press(toolui::Ui& ui, std::string_view key, const toolui::Text& name, std::optional<toolui::Icon> icon = {},
           bool enabled = true, const toolui::Text& reason = {}) {
    toolui::ButtonProps props;
    props.name = name;
    props.icon = icon;
    props.enabled = enabled;
    props.reason = reason;
    return toolui::button(ui, key, props).clicked && enabled;
}

void open_row(toolui::Ui& ui, std::string_view key) {
    toolui::NodeDesc row;
    row.kind = "panel";
    row.layout.direction = toolui::Direction::Row;
    row.layout.align = toolui::Align::Center;
    row.layout.gap = toolui::Space::X4;
    row.layout.wrap = true;
    row.layout.shrink = 0.0f;
    row.input.group = toolui::FocusGroup::Horizontal;
    ui.open(key, row);
}

bool read_only_file(const stdfs::path& file) {
    std::error_code ec;
    const stdfs::perms perms = stdfs::status(file, ec).permissions();
    return !ec && (perms & stdfs::perms::owner_write) == stdfs::perms::none;
}

// ---- JSON pointers --------------------------------------------------------------------------------------------------

std::string token_of(std::string_view escaped) {
    std::string out;
    out.reserve(escaped.size());
    for (std::size_t i = 0; i < escaped.size(); ++i) {
        if (escaped[i] == '~' && i + 1 < escaped.size() && (escaped[i + 1] == '0' || escaped[i + 1] == '1'))
            out += escaped[++i] == '0' ? '~' : '/';
        else
            out += escaped[i];
    }
    return out;
}

std::string child_of(const std::string& pointer, std::string_view name) {
    std::string out = pointer + "/";
    for (const char c : name) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

bool index_of_token(std::string_view token, std::size_t& out) {
    if (token.empty() || token.size() > 9) return false;
    out = 0;
    for (const char c : token) {
        if (c < '0' || c > '9') return false;
        out = out * 10 + static_cast<std::size_t>(c - '0');
    }
    return true;
}

const Json* find_at(const Json& doc, std::string_view pointer) {
    const Json* at = &doc;
    while (!pointer.empty()) {
        if (pointer.front() != '/') return nullptr;
        const std::size_t end = pointer.find('/', 1);
        const std::string token = token_of(pointer.substr(1, end == std::string_view::npos ? end : end - 1));
        pointer = end == std::string_view::npos ? std::string_view() : pointer.substr(end);
        if (at->is_object()) {
            const auto found = at->find(token);
            if (found == at->end()) return nullptr;
            at = &*found;
        } else {
            std::size_t index = 0;
            if (!at->is_array() || !index_of_token(token, index) || index >= at->size()) return nullptr;
            at = &(*at)[index];
        }
    }
    return at;
}

// A value in one line.
std::string preview(const Json& value) {
    if (value.is_object()) {
        for (const char* key : {"name", "id", "title"}) {
            const auto found = value.find(key);
            if (found != value.end() && found->is_string())
                return toolform::cut_text(found->get_ref<const std::string&>(), 60);
        }
        return std::format("{{{}}}", value.size());
    }
    if (value.is_array()) return std::format("[{}]", value.size());
    if (!value.is_string()) return value.dump();
    std::string text = toolform::cut_text(value.get_ref<const std::string&>(), 60);
    for (char& c : text)
        if (c == '\n' || c == '\r' || c == '\t') c = ' ';
    return "\"" + text + "\"";
}

// Where the two differ, and what each holds.
void differences(const Json& mine, const Json& theirs, const std::string& at, std::vector<std::string>& out) {
    if (out.size() >= kMaxDifferences) return;
    const std::string here = at.empty() ? std::string("(document)") : at;
    if (mine.is_object() && theirs.is_object()) {
        std::unordered_map<std::string_view, const Json*> other;
        for (auto it = theirs.begin(); it != theirs.end(); ++it) other.emplace(it.key(), &it.value());
        for (auto it = mine.begin(); it != mine.end() && out.size() < kMaxDifferences; ++it) {
            const auto same = other.find(it.key());
            if (same == other.end()) {
                out.push_back(child_of(at, it.key()) + ": only in yours, " + preview(it.value()));
                continue;
            }
            differences(it.value(), *same->second, child_of(at, it.key()), out);
            other.erase(same);
        }
        for (auto it = theirs.begin(); it != theirs.end() && out.size() < kMaxDifferences; ++it)
            if (other.contains(it.key()))
                out.push_back(child_of(at, it.key()) + ": only in theirs, " + preview(it.value()));
    } else if (mine.is_array() && theirs.is_array()) {
        const std::size_t shared = std::min(mine.size(), theirs.size());
        for (std::size_t i = 0; i < shared && out.size() < kMaxDifferences; ++i)
            differences(mine[i], theirs[i], at + "/" + std::to_string(i), out);
        for (std::size_t i = shared; i < mine.size() && out.size() < kMaxDifferences; ++i)
            out.push_back(at + "/" + std::to_string(i) + ": only in yours, " + preview(mine[i]));
        for (std::size_t i = shared; i < theirs.size() && out.size() < kMaxDifferences; ++i)
            out.push_back(at + "/" + std::to_string(i) + ": only in theirs, " + preview(theirs[i]));
    } else if (mine != theirs) {
        out.push_back(here + ": yours " + preview(mine) + ", theirs " + preview(theirs));
    }
}

// The schema of the value at `pointer`, as far as properties, items and local references say it.
const Json* schema_at(const Json& root, std::string_view pointer) {
    const auto followed = [&root](const Json* node) -> const Json* {
        for (int i = 0; node && node->is_object() && i < 16; ++i) {
            const auto ref = node->find("$ref");
            if (ref == node->end() || !ref->is_string()) break;
            const std::string& to = ref->get_ref<const std::string&>();
            if (!to.starts_with("#/")) break;
            node = find_at(root, std::string_view(to).substr(1));
        }
        return node && node->is_object() ? node : nullptr;
    };
    const Json* node = followed(&root);
    while (node && !pointer.empty()) {
        const std::size_t end = pointer.find('/', 1);
        const std::string token = token_of(pointer.substr(1, end == std::string_view::npos ? end : end - 1));
        pointer = end == std::string_view::npos ? std::string_view() : pointer.substr(end);
        const Json* next = nullptr;
        if (const auto props = node->find("properties"); props != node->end() && props->is_object())
            if (const auto found = props->find(token); found != props->end()) next = &*found;
        std::size_t index = 0;
        if (!next)
            if (const auto items = node->find("items"); items != node->end() && index_of_token(token, index))
                next = &*items;
        if (!next)
            if (const auto more = node->find("additionalProperties"); more != node->end()) next = &*more;
        node = followed(next);
    }
    return node;
}

// ---- The tree of fields ---------------------------------------------------------------------------------------------

// Keys: the JSON pointer of a value; "#" for a document that is one value; "@<first>+<count>:<pointer>" for a range of
// the children of a container that has many.
class DocumentTree final : public toolui::TreeModel {
public:
    explicit DocumentTree(const FileDocument& document) : document_(document) {}

    std::size_t child_count(std::string_view key) const override {
        const Json& doc = document_.doc();
        if (key.empty() && !doc.is_object() && !doc.is_array()) return 1;
        const Node node = node_of(key);
        const std::size_t n = count_of(node);
        if (n <= kTreeGroup) return n;
        const std::size_t chunk = chunk_of(n);
        return (n + chunk - 1) / chunk;
    }

    std::string child(std::string_view key, std::size_t i) const override {
        const Json& doc = document_.doc();
        if (key.empty() && !doc.is_object() && !doc.is_array()) return "#";
        const Node node = node_of(key);
        const std::size_t n = count_of(node), base = node.range ? node.first : 0;
        if (n > kTreeGroup) {
            const std::size_t chunk = chunk_of(n), first = base + i * chunk;
            return range_key(first, std::min(chunk, base + n - first), node.pointer);
        }
        const Json* value = value_of(node.pointer);
        if (!value || !value->is_object() || base + i >= value->size())
            return node.pointer + "/" + std::to_string(base + i);
        const auto& members = value->get_ref<const Json::object_t&>();
        std::string out = child_of(node.pointer, (members.begin() + static_cast<std::ptrdiff_t>(base + i))->first);
        if (members.size() > kSearchedMembers) remember(out, base + i);
        return out;
    }

    std::optional<std::string> parent(std::string_view key) const override {
        if (key == "#") return std::string();
        if (key.empty()) return std::nullopt;
        const Node node = node_of(key);
        std::string container;
        std::size_t at = node.first;
        if (node.range) {
            container = node.pointer;
        } else {
            const std::size_t slash = node.pointer.rfind('/');
            if (slash == std::string::npos) return std::nullopt;
            container = node.pointer.substr(0, slash);
            if (!value_of(node.pointer, &at)) return std::nullopt;
        }
        const Json* holder = value_of(container);
        if (!holder || at >= holder->size()) return std::nullopt;
        std::string current = container;
        std::size_t base = 0, n = holder->size();
        while (n > kTreeGroup) {
            const std::size_t chunk = chunk_of(n), first = base + (at - base) / chunk * chunk;
            const std::size_t span = std::min(chunk, base + n - first);
            if (node.range && first == node.first && span == node.span) break;
            current = range_key(first, span, container);
            base = first;
            n = span;
        }
        return current;
    }

    std::string text(std::string_view key) const override {
        const Node node = node_of(key);
        if (node.range) return std::format("[{} - {}]", node.first, node.first + node.span - 1);
        const Json* value = value_of(node.pointer);
        if (!value) return {};
        if (node.pointer.empty()) return preview(*value);
        const std::string name = token_of(std::string_view(node.pointer).substr(node.pointer.rfind('/') + 1));
        return toolform::cut_text(name, 80) + ": " + preview(*value);
    }

    std::uint64_t revision() const override { return document_.seq() + 1; }

    // find_at() of the document, for what is asked for every row in sight: an object keeps its members in a list, and
    // searching 100,000 of them for each row takes longer than a frame. `index`: the place in what holds it.
    const Json* value_of(std::string_view pointer, std::size_t* index = nullptr) const {
        const Json* at = &document_.doc();
        std::size_t done = 0;
        while (done < pointer.size()) {
            if (pointer[done] != '/') return nullptr;
            const std::size_t end = std::min(pointer.find('/', done + 1), pointer.size());
            const std::string token = token_of(pointer.substr(done + 1, end - done - 1));
            done = end;
            std::size_t i = 0;
            if (at->is_object()) {
                const auto& members = at->get_ref<const Json::object_t&>();
                const std::string here(pointer.substr(0, done));
                const auto known = at_.find(here);
                if (known != at_.end() && known->second < members.size() &&
                    (members.begin() + static_cast<std::ptrdiff_t>(known->second))->first == token) {
                    i = known->second;
                } else {
                    for (auto it = members.begin(); it != members.end() && it->first != token; ++it) ++i;
                    if (i == members.size()) return nullptr;
                    if (members.size() > kSearchedMembers) remember(here, i);
                }
                at = &(members.begin() + static_cast<std::ptrdiff_t>(i))->second;
            } else {
                if (!at->is_array() || !index_of_token(token, i) || i >= at->size()) return nullptr;
                at = &(*at)[i];
            }
            if (index) *index = i;
        }
        return at;
    }

    struct Node {
        std::string pointer;
        std::size_t first = 0, span = 0;
        bool range = false;
    };
    static Node node_of(std::string_view key) {
        Node out;
        if (key == "#") return out;
        if (!key.starts_with("@")) {
            out.pointer = std::string(key);
            return out;
        }
        const std::size_t plus = key.find('+'), colon = key.find(':');
        if (plus == std::string_view::npos || colon == std::string_view::npos || plus > colon) return out;
        index_of_token(key.substr(1, plus - 1), out.first);
        index_of_token(key.substr(plus + 1, colon - plus - 1), out.span);
        out.pointer = std::string(key.substr(colon + 1));
        out.range = true;
        return out;
    }

private:
    static std::string range_key(std::size_t first, std::size_t span, const std::string& pointer) {
        return std::format("@{}+{}:{}", first, span, pointer);
    }
    static std::size_t chunk_of(std::size_t n) {
        std::size_t chunk = kTreeGroup;
        while (n > chunk * kTreeGroup) chunk *= kTreeGroup;
        return chunk;
    }
    std::size_t count_of(const Node& node) const {
        if (node.range) return node.span;
        const Json* value = value_of(node.pointer);
        return value && (value->is_object() || value->is_array()) ? value->size() : 0;
    }

    void remember(const std::string& pointer, std::size_t index) const {
        if (at_.size() >= kRememberedMembers) at_.clear();
        at_.insert_or_assign(pointer, index);
    }

    const FileDocument& document_;
    // Where members were last found in objects of many: checked before it is believed, so a change leaves it as it is.
    mutable std::unordered_map<std::string, std::size_t> at_;
};

// ---- Writing --------------------------------------------------------------------------------------------------------

struct SaveInput {
    stdfs::path root;
    std::string file;
    std::shared_ptr<const Json> base;
    DocumentOps ops;
    DocumentFormat format;
    bool text = false;
    bool force = false;  // over what is there, or where nothing is
    std::string diskHash;
    std::uint64_t state = 0;
};

DocumentSaved write_out(const SaveInput& in) {
    DocumentSaved out;
    const auto failed = [&out](std::string error, std::string hint) {
        out.what = DocumentSaved::What::Failed;
        out.error = std::move(error);
        out.hint = std::move(hint);
        return out;
    };
    try {
        const stdfs::path at = in.root / fs::path_from_utf8(in.file);
        std::error_code ec;
        const bool there = stdfs::exists(at, ec);
        if (!there && !in.force) {
            out.what = DocumentSaved::What::Gone;
            return out;
        }
        if (there) {
            if (!inside_project(at, in.root))
                return failed(in.file + " is a link that leads out of the project",
                              "Put the file itself in the project.");
            if (read_only_file(at))
                return failed(in.file + " is read only",
                              "Allow writing to the file and save again; your changes are kept in the tab.");
            bool tooBig = false;
            std::optional<std::string> bytes = read_bytes_of(at, kMaxDocumentBytes, tooBig);
            if (!bytes) return failed(in.file + " cannot be read", "Close what holds it open and save again.");
            if (!in.force && sha256_hex(*bytes) != in.diskHash) {
                out.what = DocumentSaved::What::Conflict;
                out.theirs = std::make_shared<ReadDocument>(read_document(std::move(*bytes), in.text));
                differences(apply_document_ops(*in.base, in.ops), out.theirs->doc, "", out.differences);
                return out;
            }
        }
        const std::string written = write_document(apply_document_ops(*in.base, in.ops), in.format, in.text);
        if (const Result<void> wrote = fs::write_text(fs::path_to_utf8(at), written); !wrote)
            return failed(wrote.error().message,
                          wrote.error().hint.empty()
                              ? std::string("Free space or allow writing and save again; your changes are kept.")
                              : wrote.error().hint);
        out.what = DocumentSaved::What::Saved;
        out.hash = sha256_hex(written);
        out.state = in.state;
    } catch (const std::exception& e) {
        return failed(in.file + " could not be written: " + e.what(), "Your changes are kept in the tab.");
    }
    return out;
}

bool text_of(const Json& value, std::size_t most, std::string& out) {
    if (!value.is_string()) return false;
    out = value.get<std::string>();
    return !out.empty() && out.size() <= most;
}

}  // namespace

// ---- What a file says of itself -------------------------------------------------------------------------------------

EditorHead scan_editor_head(const std::string& source) {
    static constexpr std::string_view kWanted[] = {"title", "kind", "new", "capabilities", "format", "schema"};
    static const std::string kExample = "export default { title: \"Quests\", kind: { endings: [\".quest.json\"], name: "
                                        "\"Quest\" }, view(ctx) { ... } }";
    EditorHead head;
    Json properties = Json::object();
    std::string computed;
    const auto wrong = [&head](std::string problem) {
        head.problem = std::move(problem);
        return head;
    };
    if (!scan_literal_properties(source, kWanted, properties, computed)) return wrong("write it as `" + kExample + "`");
    if (!computed.empty())
        return wrong(computed + " must be written as a literal value: the editor reads it without running the file");
    const auto kind = properties.find("kind");
    if (kind == properties.end() || !kind->is_object())
        return wrong("an editor says which files are its own: kind: { endings: [\".quest.json\"], name: \"Quest\" }");
    static const std::vector<std::string> kKeys{"endings", "name", "icon", "badge"};
    for (auto it = kind->begin(); it != kind->end(); ++it)
        if (std::find(kKeys.begin(), kKeys.end(), it.key()) == kKeys.end()) {
            const std::string meant = did_you_mean(it.key(), kKeys);
            return wrong("kind has no \"" + it.key() +
                         "\": " + (meant.empty() ? std::string("it has endings, name, icon and badge") : meant));
        }
    const auto endings = kind->find("endings");
    if (endings == kind->end() || !endings->is_array() || endings->empty() || endings->size() > kMaxFileEndings)
        return wrong("kind.endings is a list of one to four endings: endings: [\".quest.json\"]");
    for (const Json& value : *endings) {
        std::string ending;
        const bool fine =
            text_of(value, 32, ending) && ending.size() >= 2 && ending.front() == '.' &&
            std::all_of(ending.begin(), ending.end(), [](char c) {
                return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '-';
            });
        if (!fine)
            return wrong("kind.endings: " + value.dump(-1, ' ', false, Json::error_handler_t::replace) +
                         " is not an ending: a dot and lower case letters, such as \".quest.json\"");
        head.endings.push_back(std::move(ending));
    }
    if (const auto name = kind->find("name"); name == kind->end() || !text_of(*name, 64, head.name))
        return wrong("kind.name is what one of its files is called, up to 64 characters: name: \"Quest\"");
    if (const auto badge = kind->find("badge"); badge != kind->end() && !text_of(*badge, 16, head.badge))
        return wrong("kind.badge is a short word of four letters at most: badge: \"QST\"");
    head.badge = toolform::cut_text(head.badge, 4);
    if (const auto icon = kind->find("icon"); icon != kind->end()) {
        std::string name;
        std::optional<toolui::Icon> found;
        if (text_of(*icon, 64, name)) found = toolui::icon_from_name(name);
        if (!found) return wrong("kind.icon is the name of an icon of the toolkit, such as \"file\" or \"script\"");
        head.icon = *found;
    }
    if (const auto title = properties.find("title"); title != properties.end()) {
        std::string plain;
        const bool byLanguage = title->is_object() && title->size() <= 32 && title->contains("en") &&
                                std::all_of(title->begin(), title->end(), [](const Json& t) { return t.is_string(); });
        if (!byLanguage && !text_of(*title, 256, plain))
            return wrong("title is a text or { en: \"...\", es: \"...\" }");
        head.title = *title;
    }
    if (const auto format = properties.find("format"); format != properties.end()) {
        if (*format != "json" && *format != "text") return wrong("format is \"json\" (the default) or \"text\"");
        head.text = *format == "text";
    }
    if (const auto schema = properties.find("schema"); schema != properties.end()) {
        if (!text_of(*schema, 256, head.schema) || head.schema.front() == '/' || head.schema.starts_with("..") ||
            head.schema.find("/..") != std::string::npos || head.schema.find_first_of("\\:") != std::string::npos)
            return wrong("schema is a file of the project, from its folder: schema: \"schemas/quest.schema.json\"");
    }
    if (const auto start = properties.find("new"); start != properties.end() && !start->is_null()) {
        if (head.text && !start->is_string()) return wrong("new of a text editor is a string: new: \"\"");
        head.start = std::make_shared<const Json>(*start);
    }
    return head;
}

std::string editor_ending_refused(std::string_view ending, const FileKinds& kinds, std::string_view own) {
    const std::string e(ending);
    if (e == ".json" || e == ".txt" || e == ".md")
        return "\"" + e + "\" alone is every such file of the project: put a name before it (\".quest" + e + "\")";
    for (const FileKind& kind : kinds)
        if (kind.id != own && std::find(kind.endings.begin(), kind.endings.end(), e) != kind.endings.end())
            return "\"" + e + "\" is the ending of another kind of file (" + kind.name + "): choose another";
    if (const std::string type = asset_type_of("x" + e); type != "other")
        return "\"" + e + "\" files are the engine's own (" + type + "): choose another, such as \".quest.json\"";
    return {};
}

// ---- The definitions ------------------------------------------------------------------------------------------------

void ProjectWindows::remove_editor_kinds() {
    for (const std::string& id : kinds_) remove_file_kind(id);
    kinds_.clear();
    kindsKey_.clear();
}

void ProjectWindows::register_editor_kinds() {
    // Who opens each ending: of two editors that are on, the chosen one, or the first by name.
    std::map<std::string, std::vector<std::string>> claimed;
    std::string key;
    for (const auto& [id, f] : editors_) {
        if (!usable(f)) continue;
        const std::string name = id.substr(id.find('/') + 1);
        std::vector<std::string>& mine = claimed[id];
        for (const std::string& ending : f.editor->endings)
            if (winner("editors", ending, claimants("editors", ending)) == name) mine.push_back(ending);
        key += id + "|" + f.editor->name + "|" + f.editor->badge + "|" + std::to_string(int(f.editor->icon));
        for (const std::string& ending : mine) key += "|" + ending;
        key += "\n";
    }
    // The same table again would make every reader of it read again, this one among them.
    if (key == kindsKey_) return;
    remove_editor_kinds();
    kindsKey_ = std::move(key);
    kindProblems_.clear();
    claimed_.clear();
    for (const auto& [id, endings] : claimed) {
        if (endings.empty()) continue;  // another one opens every ending of it
        const File& f = editors_.find(id)->second;
        const std::string name = id.substr(id.find('/') + 1);
        FileKind kind;
        kind.id = "editor:" + name;
        std::string refused;
        for (const std::string& ending : endings) {
            if (refused.empty()) refused = editor_ending_refused(ending, *file_kinds(), kind.id);
            kind.endings.push_back(ending);
        }
        kind.name = f.editor->name;
        // What its files show and filter as: the editor's name, told apart when one of the editor's types has it.
        const std::vector<std::string> types = file_type_filters(*file_kinds());
        kind.type = std::find(types.begin(), types.end(), name) == types.end() ? name : name + " (project)";
        kind.badge = f.editor->badge;
        kind.icon = f.editor->icon;
        kind.open = [editor = &editor_, name](const std::string& path) {
            return editor->projectWindows_ && editor->projectWindows_->open_file(name, path);
        };
        if (refused.empty())
            if (const Result<void> added = add_file_kind(std::move(kind)); !added) refused = added.error().message;
        if (refused.empty()) {
            kinds_.push_back("editor:" + name);
            claimed_[id] = endings;
        } else {
            FA_WARN("editor", "tools/{}.js: {}", id, refused);
            kindProblems_[id] = std::move(refused);
        }
    }
    editor_.project_files_changed();
}

void ProjectWindows::take_editors(std::vector<File> files) {
    std::map<std::string, File, std::less<>> now;
    for (File& f : files) {
        const auto before = editors_.find(f.id);
        if (!f.problem.empty() && (before == editors_.end() || before->second.problem != f.problem))
            FA_WARN("editor", "tools/{}.js: {}", f.id, f.problem);
        std::string id = f.id;
        now.emplace(std::move(id), std::move(f));
    }
    editors_ = std::move(now);
    ++extensionsRevision_;
    register_editor_kinds();
    for (auto& [id, w] : windows_) {
        if (!w.tab) continue;
        const auto file = editors_.find(w.file);
        if (file == editors_.end() || !file->second.text || !file->second.problem.empty()) {
            close(w);
            w.text.reset();
            w.problem = file == editors_.end() ? std::string() : file->second.problem;
            continue;
        }
        File copy = file->second;
        const EditorHead& head = *copy.editor;
        if (w.tab->schemaPath != head.schema) {
            w.tab->schemaPath = head.schema;
            w.tab->checkedSeq = ~std::uint64_t(0);
            w.tab->errors = Json::array();
            w.tab->schema.reset();
            w.tab->schemaProblem.clear();
        }
        if (w.tab->text != head.text && !w.tab->document.dirty()) {  // read again, the other way
            w.tab->text = head.text;
            w.tab->loaded = false;
            close(w);
        }
        if (apply(w, copy)) reload(w, acting());
    }
    std::set<std::string> names;
    for (const auto& [id, f] : editors_) names.insert(id.substr(id.find('/') + 1));
    for (const toolui::PanelTab* tab : editor_.shell_->layout().tabs())
        if (tab->panel.starts_with(kEditorPanelPrefix)) {
            const std::string name = tab->panel.substr(kEditorPanelPrefix.size());
            if (window_id_ok(name)) names.insert(name);
        }
    for (const std::string& name : names) show_editor(name);
    editor_.shell_->ui().invalidate();
}

void ProjectWindows::show_editor(const std::string& name) {
    const auto found = editors_.find("editors/" + name);
    const EditorHead* head = found == editors_.end() ? nullptr : found->second.editor.get();
    toolui::PanelDef def;
    def.id = std::string(kEditorPanelPrefix) + name;
    const Json title = head ? head->title : Json();
    def.name = title.is_string()   ? toolui::Text::literal(title.get<std::string>())
               : title.is_object() ? toolui::Text::localized(title)
                                   : toolui::Text::literal(head && !head->name.empty() ? head->name : name);
    def.detail = toolui::Text::literal("tools/editors/" + name + ".js");
    def.icon = head ? head->icon : toolui::Icon::File;
    def.group = toolui::PanelGroup::Own;
    def.place = toolui::DockPlace::Centre;
    def.perFile = true;
    def.scrolls = false;
    def.minWidth = 320;
    def.minHeight = 240;
    def.width = 520;
    def.height = 420;
    def.canClose = [this, name](const std::string& file) {
        const Window* w = window_of_tab(name, file);
        return !(w && w->tab->loaded && w->tab->document.dirty());
    };
    editor_.shell_->set_file_panel(std::move(def), [this, name](const std::string& file) { declare_file(name, file); });
}

// ---- The tabs -------------------------------------------------------------------------------------------------------

ProjectWindows::Window* ProjectWindows::window_of_tab(std::string_view name, std::string_view file) {
    for (auto& [id, w] : windows_)
        if (w.tab && w.tab->name == name && w.tab->file == file) return &w;
    return nullptr;
}

const FileTab* ProjectWindows::tab_of(std::string_view file) const {
    for (const auto& [id, w] : windows_)
        if (w.tab && w.tab->file == file) return w.tab.get();
    return nullptr;
}

const ProjectWindows::Window* ProjectWindows::focused_tab() const {
    const std::optional<toolui::PanelTab>& at = editor_.shell_->focused_file();
    if (!at || !at->panel.starts_with(kEditorPanelPrefix)) return nullptr;
    const std::string_view name = std::string_view(at->panel).substr(kEditorPanelPrefix.size());
    for (const auto& [id, w] : windows_)
        if (w.tab && w.tab->name == name && w.tab->file == at->file) return &w;
    return nullptr;
}

ProjectWindows::Window* ProjectWindows::focused_tab() {
    return const_cast<Window*>(std::as_const(*this).focused_tab());
}

ProjectWindows::Window& ProjectWindows::tab_window(const std::string& name, const std::string& file) {
    const std::string editor = "editors/" + name;
    const std::string key = editor + ":" + std::to_string(++tabIds_);
    Window& w = windows_[key];
    w.id = key;
    w.file = editor;
    w.panel = std::string(kEditorPanelPrefix) + name;
    w.path = "tools/editors/" + name + ".js";
    w.kind = SourceKind::Editor;
    w.tab = std::make_unique<FileTab>();
    w.tab->editor = editor;
    w.tab->name = name;
    w.tab->file = file;
    const auto found = editors_.find(editor);
    if (found != editors_.end()) {
        File copy = found->second;
        if (copy.editor) {
            w.tab->text = copy.editor->text;
            w.tab->schemaPath = copy.editor->schema;
        }
        if (copy.problem.empty())
            apply(w, copy);
        else
            w.problem = copy.problem;
    }
    return w;
}

bool ProjectWindows::open_file(const std::string& name, const std::string& path) {
    const auto found = editors_.find("editors/" + name);
    if (found == editors_.end() || !found->second.text || !found->second.problem.empty() || off("editors/" + name))
        return false;
    // One tab per file: choosing another editor leaves the tab of the one before. With unsaved changes that tab is the
    // one shown (a second would be saved over it, or it over the second); with none it gives way.
    std::vector<std::string> before;
    for (const auto& [id, w] : windows_) {
        if (!w.tab || w.tab->file != path || w.tab->name == name) continue;
        if (w.tab->loaded && w.tab->document.dirty()) {
            editor_.notify({"editor.project_file_editors.unsavedTab"_k,
                            Json{{"file", path}, {"name", w.tab->name}, {"other", name}}},
                           1);
            editor_.shell_->open_file_panel(w.panel, path);
            return true;
        }
        before.push_back(id);
    }
    for (const std::string& id : before) close_tab(id);
    show_editor(name);
    if (!window_of_tab(name, path)) {
        const auto open =
            std::count_if(windows_.begin(), windows_.end(), [](const auto& w) { return w.second.tab != nullptr; });
        if (std::size_t(open) >= kMaxDocumentTabs) {
            editor_.notify(toolui::Text("editor.project_file_editors.say.filesAreOpenInThe"_k, Json{{"open", open}}),
                           1);
            return true;
        }
        tab_window(name, path);
    }
    editor_.shell_->open_file_panel(std::string(kEditorPanelPrefix) + name, path);
    return true;
}

std::vector<std::pair<std::string, std::string>> ProjectWindows::new_files() const {
    std::vector<std::pair<std::string, std::string>> out;
    for (const auto& [id, f] : editors_)
        if (usable(f) && f.editor->start && claimed_.contains(id))
            out.emplace_back(id.substr(id.find('/') + 1), f.editor->name);
    return out;
}

// Whether the run of the assistant that pressed may write `path`; returns why not, "": it may.
std::string ProjectWindows::may_write(const Actor& by, const std::string& path) {
    if (!by.caps.has(Capability::WriteProject))
        return "writing " + path + " needs the writeProject capability, which this caller does not have";
    const AiRun* run = editor_.ai_run_of(by.chat);
    if (!run || !run->folderLocks.load()) return {};
    std::vector<std::string> taken;
    if (const std::optional<FolderLockHit> hit = editor_.aiLocks_.acquire(by.chat, {path}, &taken)) {
        const AiChat* holder = editor_.chat_.find(hit->holder);
        return folder_lock_message(holder ? holder->title : std::string(), hit->folder, "save") + ". " +
               folder_lock_hint(hit->folder);
    }
    return {};
}

std::string ProjectWindows::create_file(const std::string& name, const std::string& folder) {
    const auto found = editors_.find("editors/" + name);
    if (found == editors_.end() || !found->second.editor || !found->second.editor->start)
        return "the editor " + name + " makes no new files: give it a `new` value";
    const EditorHead& head = *found->second.editor;
    const auto mine = claimed_.find(found->first);
    if (mine == claimed_.end()) return "another editor opens every file of " + name + ": choose it first";
    const stdfs::path root = fs::path_from_utf8(editor_.projectDir_);
    const stdfs::path into = fs::path_from_utf8(folder);
    if (into.is_absolute() || folder.find("..") != std::string::npos) return folder + " is not a folder of the project";
    std::string path;
    std::error_code ec;
    for (int i = 1; i < 1000 && path.empty(); ++i) {
        const std::string stem = i == 1 ? name : name + "_" + std::to_string(i);
        const std::string candidate = (folder.empty() ? std::string() : folder + "/") + stem + mine->second.front();
        if (!stdfs::exists(root / fs::path_from_utf8(candidate), ec)) path = candidate;
    }
    if (path.empty()) return "there is no free name left for a new file in " + folder;
    if (stdfs::exists(root / into, ec) && !inside_project(root / into, root))
        return folder + " is a link that leads out of the project";
    if (const std::optional<Actor> by = acting()) {
        std::string refused = may_write(*by, path);
        if (!refused.empty()) return refused;
        if (!by->chat.empty()) editor_.ai_note_files(by->chat, {path});
    }
    const std::string text = write_document(*head.start, DocumentFormat{}, head.text);
    if (const Result<void> wrote = fs::write_text(fs::path_to_utf8(root / fs::path_from_utf8(path)), text); !wrote)
        return wrote.error().message;
    editor_.project_files_changed();
    open_file(name, path);
    return {};
}

void ProjectWindows::note_unsaved() {
    std::set<std::string, std::less<>> now;
    for (const auto& [id, w] : windows_)
        if (w.tab && w.tab->loaded && w.tab->document.dirty()) now.insert(w.tab->file);
    if (now == unsaved_) return;
    unsaved_ = std::move(now);
    ++unsavedRevision_;
    editor_.shell_->ui().invalidate();
}

bool ProjectWindows::has_unsaved(std::string_view file) const { return unsaved_.contains(file); }

std::vector<ProjectWindows::DirtyTab> ProjectWindows::dirty_tabs() const {
    std::vector<DirtyTab> out;
    for (const auto& [id, w] : windows_)
        if (w.tab && w.tab->loaded && w.tab->document.dirty()) out.push_back({id, w.tab->file});
    return out;
}

std::shared_ptr<const WindowDocument> ProjectWindows::snapshot(const FileTab& tab) const {
    auto out = std::make_shared<WindowDocument>();
    out->base = tab.document.base();
    out->ops = tab.document.since();
    out->seq = tab.document.seq();
    const std::size_t slash = tab.file.rfind('/');
    out->file = Json{{"path", tab.file},
                     {"name", slash == std::string::npos ? tab.file : tab.file.substr(slash + 1)},
                     {"readOnly", tab.readOnly}};
    out->errors = tab.errors;
    return out;
}

void ProjectWindows::send_document(Window& w, const DocumentOps* ops) {
    if (!w.runtime || !w.tab) return;
    const std::shared_ptr<const WindowDocument> now = snapshot(*w.tab);
    Json value{{"seq", now->seq}, {"file", now->file}, {"errors", now->errors}};
    if (ops) {
        Json list = Json::array();
        for (const std::shared_ptr<const Json>& op : *ops) list.push_back(*op);
        value["ops"] = std::move(list);
    }
    WindowEvent given{"", "doc", std::move(value), false, load_cause(w), nullptr, nullptr, ops ? nullptr : now};
    w.runtime->send(std::move(given));
}

std::string ProjectWindows::change_document(Window& w, const Json& ops, std::uint64_t step,
                                            const std::string& gesture) {
    FileTab& tab = *w.tab;
    DocumentOps applied;
    std::string refused = tab.document.edit(ops, step, gesture, &applied);
    if (!refused.empty()) {
        editor_.notify(toolui::literal_text(tab.file + ": " + refused), 2);
        return refused;
    }
    tab.foreignSeq = tab.document.seq();
    send_document(w, &applied);
    note_unsaved();
    editor_.shell_->ui().invalidate();
    return refused;
}

CommandResult ProjectWindows::edit_command(Window& w, std::uint64_t step, const Json& args) {
    CommandResult r;
    const auto refuse = [&r](const std::string& message, const char* hint) {
        r.error = Json{{"code", "bad_edit"}, {"message", message}, {"hint", hint}};
        return r;
    };
    if (!w.tab || !w.tab->loaded || !w.tab->problem.empty())
        return refuse("there is no document to edit", "The tab says why the file cannot be edited.");
    FileTab& tab = *w.tab;
    const auto seq = args.find("seq");
    // Made from a document that somebody else has changed since: dropped, and the script gets the one there is.
    if (seq != args.end() && seq->is_number_integer() && seq->get<double>() < static_cast<double>(tab.foreignSeq)) {
        send_document(w, nullptr);
        r.ok = true;
        r.result = Json{{"dropped", true}};
        return r;
    }
    const auto ops = args.find("ops");
    const auto gesture = args.find("gesture");
    if (ops == args.end() || !ops->is_array())
        return refuse("ctx.edit needs a path and a value, or a list of operations", "ctx.edit(\"/waves/0/count\", 3)");
    const std::string refused = tab.document.edit(
        *ops, step, gesture != args.end() && gesture->is_string() ? gesture->get<std::string>() : std::string(),
        nullptr, true);
    if (!refused.empty()) return refuse(refused, "Nothing of this edit was made.");
    note_unsaved();
    editor_.shell_->ui().invalidate();
    r.ok = true;
    r.result = Json{{"seq", tab.document.seq()}};
    return r;
}

// ---- Saving, Undo, closing ------------------------------------------------------------------------------------------

void ProjectWindows::finish_save(Window& w, DocumentSaved done) {
    FileTab& tab = *w.tab;
    ++tab.diskGeneration;
    switch (done.what) {
        case DocumentSaved::What::Saved:
            tab.document.saved(done.state);
            tab.diskHash = done.hash;
            tab.outside = FileTab::Outside::None;
            tab.theirs.reset();
            tab.differences.clear();
            editor_.project_files_changed();
            break;
        case DocumentSaved::What::Conflict:
            tab.outside = FileTab::Outside::Changed;
            tab.theirs = std::move(done.theirs);
            tab.differences = std::move(done.differences);
            editor_.notify(
                toolui::Text("editor.project_file_editors.say.wasChangedOutsideChooseKeep"_k, Json{{"file", tab.file}}),
                1);
            break;
        case DocumentSaved::What::Gone:
            tab.outside = FileTab::Outside::Gone;
            editor_.notify(
                toolui::Text("editor.project_file_editors.say.isNoLongerThereNothing"_k, Json{{"file", tab.file}}), 1);
            break;
        case DocumentSaved::What::Failed: editor_.notify(toolui::literal_text(done.error + ". " + done.hint), 2); break;
    }
    note_unsaved();
    editor_.shell_->ui().invalidate();
}

bool ProjectWindows::save(Window& w, bool force, bool wait) {
    FileTab& tab = *w.tab;
    if (tab.saving.valid()) {
        if (!wait) return true;
        tab.saving.wait();
        finish_save(w, tab.saving.take());
    }
    if (!tab.loaded) return false;
    if (!tab.problem.empty() && !(force && tab.outside == FileTab::Outside::Gone)) {
        editor_.notify(toolui::Text("editor.project_file_editors.say.cannotBeSaved"_k,
                                    Json{{"file", tab.file}, {"problem", tab.problem}}),
                       2);
        return false;
    }
    if (!force && tab.outside != FileTab::Outside::None) {
        editor_.notify(toolui::Text(tab.outside == FileTab::Outside::Gone ? "editor.files.say.savedTabGone"_k
                                                                          : "editor.files.say.savedTabChangedOutside"_k,
                                    Json{{"file", tab.file}}),
                       1);
        return false;
    }
    if (!force && !tab.document.dirty()) return true;
    if (const std::optional<Actor> by = acting()) {
        if (const std::string refused = may_write(*by, tab.file); !refused.empty()) {
            editor_.notify(toolui::literal_text(refused), 2);
            return false;
        }
        if (!by->chat.empty()) editor_.ai_note_files(by->chat, {tab.file});
        wait = true;  // the agent reads the file next
    }
    SaveInput in;
    in.root = fs::path_from_utf8(editor_.projectDir_);
    in.file = tab.file;
    in.base = tab.document.base();
    in.ops = tab.document.since();
    in.format = tab.document.format();
    in.text = tab.text;
    in.force = force;
    in.diskHash = tab.diskHash;
    in.state = tab.document.state();
    tab.document.seal();
    if (!wait) {
        tab.saving.start("project file save", [in = std::move(in)](const std::atomic<bool>&) { return write_out(in); });
        return true;
    }
    const std::uint64_t written = in.state;
    finish_save(w, write_out(in));
    return tab.document.state() == written && !tab.document.dirty();
}

bool ProjectWindows::save_tab(const std::string& id) {
    const auto found = windows_.find(id);
    if (found == windows_.end() || !found->second.tab) return false;
    return save(found->second, false, true) && !found->second.tab->document.dirty();
}

void ProjectWindows::finish_saves() {
    for (auto& [id, w] : windows_)
        if (w.tab && w.tab->saving.valid()) {
            w.tab->saving.wait();
            finish_save(w, w.tab->saving.take());
        }
}

void ProjectWindows::close_tab(const std::string& id) {
    const auto found = windows_.find(id);
    if (found == windows_.end() || !found->second.tab) return;
    Window& w = found->second;
    if (w.tab->saving.valid()) {
        w.tab->saving.wait();
        finish_save(w, w.tab->saving.take());
    }
    const std::string panel = w.panel, file = w.tab->file;
    close(w);
    windows_.erase(found);
    editor_.shell_->layout().close(editor_.shell_->panels(), panel, file, true);
    note_unsaved();
    editor_.shell_->ui().invalidate();
}

void ProjectWindows::discard_tab(const std::string& id) { close_tab(id); }

bool ProjectWindows::save_focused() {
    Window* w = focused_tab();
    if (!w) return false;
    save(*w, false, false);
    return true;
}

void ProjectWindows::undo_tab(Window& w, bool redo) {
    FileTab& tab = *w.tab;
    DocumentOps applied;
    if (!(redo ? tab.document.redo(&applied) : tab.document.undo(&applied))) return;
    tab.foreignSeq = tab.document.seq();
    send_document(w, &applied);
    note_unsaved();
    editor_.shell_->ui().invalidate();
}

bool ProjectWindows::undo_focused(bool redo) {
    Window* w = focused_tab();
    if (!w) return false;
    undo_tab(*w, redo);
    return true;
}

std::optional<bool> ProjectWindows::focused_can_undo(bool redo) const {
    const Window* w = focused_tab();
    if (!w) return std::nullopt;
    return redo ? w->tab->document.can_redo() : w->tab->document.can_undo();
}

void ProjectWindows::follow_moved(const std::function<std::string(const std::string&)>& to) {
    std::vector<std::pair<std::string, std::pair<std::string, std::string>>> moved;  // id -> {editor, new path}
    for (const auto& [id, w] : windows_)
        if (w.tab && !w.tab->document.dirty())
            if (std::string now = to(w.tab->file); !now.empty()) moved.push_back({id, {w.tab->name, std::move(now)}});
    for (const auto& [id, next] : moved) {
        close_tab(id);
        const auto found = editors_.find("editors/" + next.first);
        if (found == editors_.end() || !found->second.editor) continue;
        const std::vector<std::string>& endings = found->second.editor->endings;
        if (std::any_of(endings.begin(), endings.end(),
                        [&next](const std::string& e) { return to_lower(next.second).ends_with(e); }))
            open_file(next.first, next.second);
    }
}

bool ProjectWindows::declare_close_ask() {
    toolui::Ui& ui = editor_.shell_->ui();
    if (const std::optional<toolui::PanelTab> refused = editor_.shell_->take_refused_close())
        if (refused->panel.starts_with(kEditorPanelPrefix))
            if (const Window* w =
                    window_of_tab(std::string_view(refused->panel).substr(kEditorPanelPrefix.size()), refused->file))
                askClose_ = w->id;
    if (askClose_.empty()) return false;
    const auto found = windows_.find(askClose_);
    if (found == windows_.end() || !found->second.tab || !found->second.tab->document.dirty()) {
        askClose_.clear();
        return false;
    }
    const std::string file = found->second.tab->file;
    toolui::DialogProps ask;
    ask.title = toolui::Text("editor.project_file_editors.say.unsavedChanges"_k);
    ask.message = toolui::Text("editor.project_file_editors.say.hasChangesThatAreNot"_k, Json{{"file", file}});
    ask.buttons = {
        {.key = "cancel", .name = toolui::Text("editor.project_file_editors.say.cancel"_k), .cancel = true},
        {.key = "discard", .name = toolui::Text("editor.project_file_editors.say.donTSave"_k), .danger = true},
        {.key = "save", .name = toolui::Text("editor.project_file_editors.say.save"_k), .primary = true}};
    ask.layout.width = 460.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/file-close", ask);
    toolui::dialog_end(ui, ask, answer);
    editor_.name_buttons(answer, {{"file:save", "save"}, {"file:discard", "discard"}, {"file:cancel", "cancel"}});
    if (answer.chosen.empty()) return true;
    const std::string id = askClose_;
    askClose_.clear();
    if (answer.chosen == "save") {
        if (save_tab(id)) close_tab(id);
    } else if (answer.chosen == "discard") {
        discard_tab(id);
    }
    ui.invalidate();
    return true;
}

// ---- Each frame -----------------------------------------------------------------------------------------------------

void ProjectWindows::take_tab_jobs(Window& w) {
    FileTab& tab = *w.tab;
    toolui::Ui& ui = editor_.shell_->ui();
    if (tab.loading.ready()) {
        DocumentLoaded done = tab.loading.take();
        tab.loaded = true;
        tab.readOnly = done.readOnly;
        tab.outside = FileTab::Outside::None;
        if (done.gone) {
            tab.problem = tab.file + " is not there";
            tab.diskHash.clear();
            tab.outside = FileTab::Outside::Gone;
        } else {
            tab.problem = done.read.problem;
            tab.diskHash = done.read.hash;
            tab.document.reset(std::move(done.read));
        }
        tab.foreignSeq = tab.document.seq();
        tab.checkedSeq = ~std::uint64_t(0);
        send_document(w, nullptr);
        note_unsaved();
        ui.invalidate();
    }
    if (tab.saving.ready()) finish_save(w, tab.saving.take());
    if (tab.looking.ready()) {
        DocumentLooked seen = tab.looking.take();
        if (seen.generation == tab.diskGeneration) {
            if (tab.readOnly != seen.readOnly) {
                tab.readOnly = seen.readOnly;
                ui.invalidate();
            }
            if (seen.what == DocumentLooked::What::Same) {
                if (tab.outside != FileTab::Outside::None) {
                    tab.outside = FileTab::Outside::None;
                    tab.theirs.reset();
                    tab.differences.clear();
                    ui.invalidate();
                }
            } else if (seen.what == DocumentLooked::What::Gone) {
                if (tab.outside != FileTab::Outside::Gone) {
                    tab.outside = FileTab::Outside::Gone;
                    tab.theirs.reset();
                    ui.invalidate();
                }
            } else if (seen.read) {
                if (!tab.document.dirty()) {  // nothing of the person's to lose: the file is what it says now
                    tab.problem = seen.read->problem;
                    tab.diskHash = seen.read->hash;
                    if (tab.problem.empty()) tab.document.reset(std::move(*seen.read));
                    tab.outside = FileTab::Outside::None;
                    tab.foreignSeq = tab.document.seq();
                    send_document(w, nullptr);
                } else {
                    tab.outside = FileTab::Outside::Changed;
                    tab.theirs = std::move(seen.read);
                    tab.differences = std::move(seen.differences);
                }
                ui.invalidate();
            }
        }
    }
    if (tab.checking.ready()) {
        DocumentChecked done = tab.checking.take();
        tab.checkedSeq = done.seq;
        tab.schema = std::move(done.schema);
        const bool changed = tab.errors != done.errors || tab.schemaProblem != done.problem;
        tab.errors = std::move(done.errors);
        tab.schemaProblem = std::move(done.problem);
        if (changed) {
            const DocumentOps none;
            send_document(w, &none);
            ui.invalidate();
        }
    }
    if (tab.rebasing.ready()) {
        DocumentRebased done = tab.rebasing.take();
        if (done.base && done.generation == tab.document.generation())
            tab.document.rebase(std::move(done.base), done.ops);
    }
}

void ProjectWindows::tabs_frame() {
    for (const std::string& id : std::exchange(closing_, {})) close_tab(id);
    toolui::Ui& ui = editor_.shell_->ui();
    std::vector<std::string> gone;
    for (auto& [id, w] : windows_) {
        if (!w.tab) continue;
        FileTab& tab = *w.tab;
        take_tab_jobs(w);
        if (!editor_.shell_->layout().contains(w.panel, tab.file)) {
            // A layout that was reset does not drop what is not saved.
            if (tab.loaded && tab.document.dirty())
                editor_.shell_->open_file_panel(w.panel, tab.file);
            else if (!tab.saving.valid())
                gone.push_back(id);
            continue;
        }
        const bool inSight = std::exchange(tab.inSight, false);
        if (!tab.loaded) continue;
        const stdfs::path root = fs::path_from_utf8(editor_.projectDir_);
        if (inSight && !tab.looking.valid() && !tab.saving.valid() &&
            editor_.files_due(tab.lookedAt, tab.filesSeen, 1.0)) {
            const bool dirty = tab.document.dirty();
            tab.looking.start_quiet(
                "project file",
                [root, file = tab.file, hash = tab.diskHash, text = tab.text, generation = tab.diskGeneration,
                 base = dirty ? tab.document.base() : nullptr, ops = dirty ? tab.document.since() : DocumentOps{},
                 wasReadOnly = tab.readOnly](const std::atomic<bool>&) {
                    DocumentLooked out;
                    out.generation = generation;
                    out.readOnly = wasReadOnly;
                    try {
                        const stdfs::path at = root / fs::path_from_utf8(file);
                        std::error_code ec;
                        if (!stdfs::is_regular_file(at, ec)) {
                            out.what = DocumentLooked::What::Gone;
                            return out;
                        }
                        out.readOnly = read_only_file(at);
                        bool tooBig = false;
                        std::optional<std::string> bytes = read_bytes_of(at, kMaxDocumentBytes, tooBig);
                        if (!bytes || !inside_project(at, root) || sha256_hex(*bytes) == hash) return out;
                        out.what = DocumentLooked::What::Changed;
                        out.read = std::make_shared<ReadDocument>(read_document(std::move(*bytes), text));
                        if (base) differences(apply_document_ops(*base, ops), out.read->doc, "", out.differences);
                    } catch (const std::exception&) {  // no memory, a file that went: looked at again later
                        out.what = DocumentLooked::What::Same;
                    }
                    return out;
                },
                [wasReadOnly = tab.readOnly, wasOutside = tab.outside](const DocumentLooked& seen) {
                    return seen.what != DocumentLooked::What::Same || seen.readOnly != wasReadOnly ||
                           wasOutside != FileTab::Outside::None;
                });
        }
        const std::uint64_t files = editor_.files_revision();
        if (inSight && !tab.schemaPath.empty() && tab.problem.empty() && !tab.checking.valid() &&
            (tab.checkedSeq != tab.document.seq() || tab.checkedFiles != files)) {
            tab.checkedFiles = files;
            tab.checking.start("project file check", [root, path = tab.schemaPath, base = tab.document.base(),
                                                      ops = tab.document.since(),
                                                      seq = tab.document.seq()](const std::atomic<bool>&) {
                DocumentChecked out;
                out.seq = seq;
                try {
                    const stdfs::path at = root / fs::path_from_utf8(path);
                    bool tooBig = false;
                    const std::optional<std::string> bytes = read_bytes_of(at, kMaxProjectScript, tooBig);
                    if (!bytes || !inside_project(at, root)) {
                        out.problem = path + (tooBig ? " is larger than 1 MB" : " is not in the project");
                        return out;
                    }
                    Json schema = Json::parse(window_module_text(*bytes), nullptr, false, true);
                    if (!schema.is_object()) {
                        out.problem = path + " is not a JSON Schema: it does not parse as an object";
                        return out;
                    }
                    out.schema = std::make_shared<const Json>(std::move(schema));
                    for (const SchemaError& e : validate_json(*out.schema, apply_document_ops(*base, ops))) {
                        if (out.errors.size() >= kMaxSchemaErrors) break;
                        out.errors.push_back(Json{{"pointer", e.pointer}, {"message", e.message}, {"hint", e.hint}});
                    }
                } catch (const std::exception& e) {
                    out.problem = path + ": " + e.what();
                }
                return out;
            });
        }
        if (tab.document.since().size() > kRebaseAfter && !tab.rebasing.valid())
            tab.rebasing.start_quiet(
                "project file",
                [base = tab.document.base(), ops = tab.document.since(),
                 generation = tab.document.generation()](const std::atomic<bool>&) {
                    DocumentRebased out;
                    out.generation = generation;
                    out.ops = ops.size();
                    try {
                        out.base = std::make_shared<const Json>(apply_document_ops(*base, ops));
                    } catch (const std::exception&) {  // no memory: the changes stay beside the base
                    }
                    return out;
                },
                [](const DocumentRebased&) { return false; });
        if (!ui.pointer_down() && (!w.runtime || w.runtime->idle())) tab.document.seal();
    }
    for (const std::string& id : gone) close_tab(id);
    note_unsaved();
}

// ---- What a tab shows -----------------------------------------------------------------------------------------------

void ProjectWindows::declare_file(const std::string& name, const std::string& file) {
    toolui::Ui& ui = editor_.shell_->ui();
    Window* w = window_of_tab(name, file);
    if (!w) {
        const auto open =
            std::count_if(windows_.begin(), windows_.end(), [](const auto& o) { return o.second.tab != nullptr; });
        if (std::size_t(open) >= kMaxDocumentTabs) {
            sentence(ui, "many", toolui::Text("editor.project_file_editors.say.tooManyFilesAreOpen"_k));
            return;
        }
        w = &tab_window(name, file);
        ui.invalidate();
    }
    FileTab& tab = *w->tab;
    tab.inSight = true;
    if (off(w->file) && !(tab.loaded && tab.document.dirty())) {
        sentence(ui, "off", {"editor.project_file_editors.turnedOff"_k, Json{{"path", w->path}}});
        toolui::ButtonProps on;
        on.name = "editor.project_file_editors.turnOn"_k;
        if (toolui::button(ui, "turnOn", on).clicked)
            if (const toolui::Text why = set_off(w->file, false); !why.empty()) editor_.notify(why, 1);
        editor_.at_track_node("turnOn:" + w->file, ui.child_id("turnOn"));
        return;
    }
    toolui::NodeDesc body;
    body.kind = "panel";
    body.role = toolui::Role::Group;
    body.name = toolui::Text::literal(tab.file);
    // A press anywhere in the tab gives it the keyboard: Ctrl/Cmd+S, Undo and Redo are then its document's.
    body.input.focus = true;
    body.input.keepsKeyboard = true;
    body.layout.grow = 1.0f;
    body.layout.minHeight = 0.0f;
    body.layout.paddingX = body.layout.paddingY = toolui::Space::X8;
    body.layout.gap = toolui::Space::X4;
    ui.open("doc", body);
    w->node.clear();
    if (!tab.loaded) {
        if (!tab.loading.valid()) {
            tab.loading.start("project file", [root = fs::path_from_utf8(editor_.projectDir_), path = tab.file,
                                               text = tab.text](const std::atomic<bool>&) {
                DocumentLoaded out;
                try {
                    const stdfs::path at = root / fs::path_from_utf8(path);
                    std::error_code ec;
                    if (!stdfs::is_regular_file(at, ec)) {
                        out.gone = true;
                        return out;
                    }
                    out.readOnly = read_only_file(at);
                    bool tooBig = false;
                    std::optional<std::string> bytes = read_bytes_of(at, kMaxDocumentBytes, tooBig);
                    if (!inside_project(at, root))
                        out.read.problem = path + " is a link that leads out of the project";
                    else if (!bytes)
                        out.read.problem =
                            path + (tooBig ? " is larger than 16 MB: split it into smaller files" : " cannot be read");
                    else
                        out.read = read_document(std::move(*bytes), text);
                } catch (const std::exception& e) {
                    out.read.problem = path + ": " + e.what();
                }
                return out;
            });
        }
        sentence(ui, "reading", toolui::Text("editor.project_file_editors.say.readingTheFile"_k));
        ui.close();
        return;
    }
    if (!w->runtime && w->text) start(*w);
    declare_strips(*w);

    const bool hasView = w->state.tree && !w->state.fault;
    const bool loadingView = w->runtime && !w->state.fault && w->state.ran == 0;
    const bool fields = tab.fields || (!hasView && !loadingView);
    toolui::NodeDesc content;
    content.kind = "panel";
    content.layout.grow = 1.0f;
    content.layout.minHeight = 0.0f;
    content.layout.gap = toolui::Space::X8;
    if (!fields) content.layout.scroll = toolui::ScrollAxis::Y;
    ui.open("content", content);
    if (fields) {
        declare_fields(*w);
    } else if (hasView) {
        w->node = ui.child_id("win");
        toolui::NodeDesc view;
        view.kind = "panel";
        view.layout.gap = toolui::Space::X8;
        ui.open("win", view);
        toolui::build_from_data(ui, *w->state.tree, toolui::KindTable::standard(),
                                (w->generation << 40) + w->state.revision + 1);
        ui.close();
    } else {
        sentence(ui, "loading", toolui::Text("editor.project_file_editors.say.loadingTheEditor"_k));
    }
    ui.close();
    ui.close();
}

void ProjectWindows::declare_strips(Window& w) {
    toolui::Ui& ui = editor_.shell_->ui();
    FileTab& tab = *w.tab;
    const bool editable = tab.problem.empty();

    open_row(ui, "bar");
    {
        toolui::ButtonProps saving;
        saving.name = toolui::Text("editor.project_file_editors.say.save"_k);
        saving.icon = toolui::Icon::Save;
        saving.tooltip = toolui::Text("editor.project_file_editors.say.saveThisFileCtrlCmd"_k);
        saving.enabled = editable && tab.document.dirty();
        saving.reason = toolui::Text("editor.project_file_editors.say.nothingToSave"_k);
        if (toolui::button(ui, "save", saving).clicked && saving.enabled) save(w, false, false);
        if (press(ui, "undo", toolui::Text("editor.project_file_editors.say.undo"_k), toolui::Icon::Undo,
                  tab.document.can_undo(), toolui::Text("editor.project_file_editors.say.nothingToUndoInThis"_k)))
            undo_tab(w, false);
        if (press(ui, "redo", toolui::Text("editor.project_file_editors.say.redo"_k), toolui::Icon::Redo,
                  tab.document.can_redo(), toolui::Text("editor.project_file_editors.say.nothingToRedoInThis"_k)))
            undo_tab(w, true);
        if (w.state.tree && !w.state.fault) {
            toolui::ChoiceProps view;
            view.name = toolui::Text("editor.project_file_editors.say.view"_k);
            view.choices = {{.key = "editor", .name = toolui::Text("editor.project_file_editors.say.editor"_k)},
                            {.key = "fields", .name = toolui::Text("editor.project_file_editors.say.fields"_k)}};
            view.value = tab.fields ? "fields" : "editor";
            view.reportsEdits = false;
            const toolui::ChoiceResult chosen = toolui::segmented(ui, "view", view);
            if (chosen.value != view.value && !chosen.value.empty()) {
                tab.fields = chosen.value == "fields";
                ui.invalidate();
            }
        }
    }
    ui.close();

    if (!tab.problem.empty()) sentence(ui, "problem", toolui::Text::literal(tab.problem));
    if (w.text && needs_allow(w) && verified() && editor_.declare_file_allow_bar(ui, w.path, w.asks)) allow(w);
    if (tab.readOnly) sentence(ui, "readonly", toolui::Text("editor.project_file_editors.say.thisFileIsReadOnly"_k));
    if (tab.outside == FileTab::Outside::Changed && tab.theirs) {
        sentence(ui, "changed",
                 toolui::Text("editor.project_file_editors.say.wasChangedOutsideAndYou"_k, Json{{"file", tab.file}}));
        open_row(ui, "conflict");
        const bool mine = press(ui, "mine", toolui::Text("editor.project_file_editors.say.keepMine"_k));
        const bool theirs = press(ui, "theirs", toolui::Text("editor.project_file_editors.say.takeTheirs"_k), {},
                                  tab.theirs->problem.empty(), toolui::Text::literal(tab.theirs->problem));
        const bool compare = press(ui, "compare", toolui::Text("editor.project_file_editors.say.compare"_k));
        ui.close();
        if (compare) {
            tab.compare = !tab.compare;
            ui.invalidate();
        }
        if (tab.compare) {
            for (std::size_t i = 0; i < std::min(tab.differences.size(), kShownDifferences); ++i)
                sentence(ui, "difference" + std::to_string(i), toolui::Text::literal(tab.differences[i]));
            if (tab.differences.size() > kShownDifferences)
                sentence(ui, "differences",
                         toolui::Text("editor.project_file_editors.say.andMore"_k,
                                      Json{{"number", tab.differences.size() - kShownDifferences}}));
        }
        if (mine) {  // the next save writes over what is there, knowingly
            tab.diskHash = tab.theirs->hash;
            ++tab.diskGeneration;
            tab.outside = FileTab::Outside::None;
            tab.theirs.reset();
            tab.differences.clear();
            ui.invalidate();
        } else if (theirs) {  // one step of Undo, which brings back what there was
            const std::shared_ptr<ReadDocument> read = std::move(tab.theirs);
            Json op{{"op", "replace"}, {"path", ""}};
            op["value"] = std::move(read->doc);
            tab.document.seal();
            if (change_document(w, Json::array({std::move(op)}), ++steps_, {}).empty()) {
                tab.document.take_format(read->format);
                tab.document.saved(tab.document.state());
                tab.diskHash = read->hash;
            }
            ++tab.diskGeneration;
            tab.outside = FileTab::Outside::None;
            tab.differences.clear();
            note_unsaved();
        }
    }
    if (tab.outside == FileTab::Outside::Gone) {
        sentence(ui, "gone",
                 toolui::Text("editor.project_file_editors.say.isNoLongerThereDeleted"_k, Json{{"file", tab.file}}));
        open_row(ui, "lost");
        const bool back =
            press(ui, "back", toolui::Text("editor.project_file_editors.say.writeItBack"_k), toolui::Icon::Save,
                  tab.document.seq() > 0, toolui::Text("editor.project_file_editors.say.itWasNeverRead"_k));
        const bool shut =
            press(ui, "close", toolui::Text("editor.project_file_editors.say.close"_k), toolui::Icon::Close);
        ui.close();
        if (back) save(w, true, false);
        if (shut) {
            if (tab.document.dirty())
                askClose_ = w.id;
            else
                closing_.push_back(w.id);  // this tab is being declared: it goes at the next frame
            ui.invalidate();
        }
    }
    // Another editor claims an ending of this file: which opens it, and the others to take instead.
    const auto& contested = contested_endings();
    if (const auto f = editors_.find(w.file);
        !contested.empty() && f != editors_.end() && f->second.editor) {  // else nothing is built
        const std::string lowered = to_lower(w.tab->file);
        for (const std::string& ending : f->second.editor->endings) {
            const auto rivals = contested.find(ending);
            if (rivals == contested.end() || !lowered.ends_with(ending)) continue;
            const std::vector<std::string>& names = rivals->second;
            std::string list;
            for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n + ".js";
            const std::string used = winner("editors", ending, names);
            declare_choice(
                "editors", ending, names,
                {"editor.project_file_editors.twoEditors"_k, Json{{"ending", ending}, {"list", list}, {"used", used}}});
        }
    }
    if (!w.problem.empty())
        sentence(ui, "editorProblem", toolui::Text::literal(w.path + ": " + w.problem));
    else if (!w.text)
        sentence(ui, "editorGone",
                 toolui::Text("editor.project_file_editors.say.isNotThereTheFile"_k, Json{{"path", w.path}}));
    else if (const auto refused = kindProblems_.find(w.file); refused != kindProblems_.end())
        sentence(ui, "kind", toolui::Text::literal(w.path + ": " + refused->second));
    if (w.busySince >= 0.0 && editor_.time_ - w.busySince >= kBusyNotice && w.runtime) {
        open_row(ui, "busy");
        sentence(ui, "working", toolui::Text("editor.project_file_editors.say.stillWorking"_k));
        if (press(ui, "stop", toolui::Text("editor.project_file_editors.say.stop"_k), toolui::Icon::Stop))
            w.runtime->stop();
        ui.close();
    }
    if (w.state.fault && w.runtime) {
        sentence(ui, "fault", toolui::Text::literal(w.state.fault->text()));
        if (press(ui, "restart", toolui::Text("editor.project_file_editors.say.startAgain"_k), toolui::Icon::Refresh))
            w.runtime->reload(source(w), load_cause(w));
    }
    if (!tab.schemaProblem.empty()) sentence(ui, "schema", toolui::Text::literal(tab.schemaProblem));
    if (!tab.errors.empty()) {
        const std::string count = std::to_string(tab.errors.size());
        sentence(ui, "errors",
                 toolui::Text("editor.project_file_editors.say.placesDoNotFitIt"_k,
                              Json{{"number", count}, {"schemaPath", tab.schemaPath}}));
        for (std::size_t i = 0; i < std::min(tab.errors.size(), kShownErrors); ++i) {
            const Json& e = tab.errors[i];
            const std::string pointer = e.value("pointer", std::string());
            const std::string text =
                (pointer.empty() ? std::string("(document)") : pointer) + ": " + e.value("message", std::string());
            if (press(ui, "error" + std::to_string(i), toolui::Text::literal(toolform::cut_text(text, 200)),
                      toolui::Icon::Warning)) {
                tab.fields = true;
                tab.selection.select(pointer.empty() && !tab.document.doc().is_structured() ? std::string("#")
                                                                                            : pointer);
                tab.reveal = tab.selection.cursor;
                ui.invalidate();
            }
        }
    }
}

void ProjectWindows::declare_fields(Window& w) {
    toolui::Ui& ui = editor_.shell_->ui();
    FileTab& tab = *w.tab;
    if (!tab.problem.empty()) return;
    const Json& doc = tab.document.doc();

    if (tab.text) {
        if (!doc.is_string() || doc.get_ref<const std::string&>().size() > kMaxTypedTextBytes) {
            sentence(ui, "large", toolui::Text("editor.project_file_editors.say.tooLargeToTypeHere"_k));
            return;
        }
        toolui::TextAreaProps area;
        area.name = toolui::Text("editor.project_file_editors.say.text"_k);
        area.value = doc.get<std::string>();
        area.maxLength = kMaxTypedTextBytes;
        area.maxRows = 0;
        area.layout.grow = 1.0f;
        const toolui::TextAreaResult typed = toolui::text_area(ui, "text", area);
        if ((typed.committed || typed.submitted) && typed.value != area.value)
            change_document(w, Json::array({Json{{"op", "replace"}, {"path", ""}, {"value", typed.value}}}), ++steps_,
                            {});
        return;
    }

    // What is selected is edited above the tree: its fields are declared before a press on another row changes it.
    const std::string selected = tab.selection.cursor;
    if (!tab.tree) tab.tree = std::make_unique<DocumentTree>(tab.document);
    const DocumentTree::Node node = DocumentTree::node_of(selected);
    const Json* value =
        selected.empty() || node.range ? nullptr : static_cast<const DocumentTree&>(*tab.tree).value_of(node.pointer);
    Json change;  // the operation the form asked for
    std::string gesture, next;
    bool moves = false;
    if (value) {
        const std::string& pointer = node.pointer;
        const Json* rule = tab.schema ? schema_at(*tab.schema, pointer) : nullptr;
        ui.edit_target(tab.file + "#" + pointer);
        toolui::NodeDesc form;
        form.kind = "panel";
        form.layout.gap = toolui::Space::X4;
        form.layout.shrink = 0.0f;
        ui.open("form:" + sha256_hex(pointer).substr(0, 12), form);
        sentence(ui, "at",
                 pointer.empty() ? toolui::Text("editor.project_file_editors.say.wholeDocument"_k)
                                 : toolui::Text::literal(pointer));
        const auto set = [&change, &pointer](Json to) {
            change = Json{{"op", "replace"}, {"path", pointer}};
            change["value"] = std::move(to);
        };
        const Json* choices = nullptr;
        if (rule)
            if (const auto found = rule->find("enum"); found != rule->end() && found->is_array()) choices = &*found;
        if (choices && !value->is_structured() && choices->size() <= 200) {
            std::vector<toolui::DropOption> options;
            for (std::size_t i = 0; i < choices->size(); ++i) {
                const Json& c = (*choices)[i];
                options.push_back({.key = std::to_string(i),
                                   .name = toolui::Text::literal(c.is_string() ? c.get<std::string>() : c.dump())});
            }
            toolui::DropDownProps list;
            list.name = toolui::Text("editor.project_file_editors.say.value"_k);
            list.options = options;
            for (std::size_t i = 0; i < choices->size(); ++i)
                if ((*choices)[i] == *value) list.value = std::to_string(i);
            const toolui::DropDownResult picked = toolui::drop_down(ui, "choice", list);
            std::size_t at = 0;
            if (picked.value != list.value && index_of_token(picked.value, at) && at < choices->size())
                set((*choices)[at]);
        } else if (value->is_string()) {
            const std::string& now = value->get_ref<const std::string&>();
            toolui::TextFieldProps field;
            field.name = toolui::Text("editor.project_file_editors.say.value"_k);
            field.value = now;
            field.maxLength = std::max<std::size_t>(4096, now.size() + 4096);
            const toolui::TextFieldResult typed = toolui::text_field(ui, "string", field);
            if ((typed.committed || typed.submitted) && typed.value != now) set(typed.value);
        } else if (value->is_number()) {
            const bool whole = value->is_number_integer();
            toolui::NumberFieldProps field;
            field.name = toolui::Text("editor.project_file_editors.say.value"_k);
            field.value = value->get<double>();
            field.decimals = whole ? 0 : -1;
            field.step = whole ? 1.0 : 0.0;
            if (rule) {
                if (const auto lo = rule->find("minimum"); lo != rule->end() && lo->is_number())
                    field.min = lo->get<double>();
                if (const auto hi = rule->find("maximum"); hi != rule->end() && hi->is_number())
                    field.max = hi->get<double>();
            }
            field.limitsTyped = false;  // the schema says what is wrong
            const toolui::NumberFieldResult typed = toolui::number_field(ui, "number", field);
            if ((typed.changed || typed.committed) && typed.value != field.value && std::isfinite(typed.value)) {
                if (whole && typed.value >= -9.0e15 && typed.value <= 9.0e15 && typed.value == std::floor(typed.value))
                    set(static_cast<std::int64_t>(typed.value));
                else
                    set(typed.value);
                gesture = "field:" + pointer;
            }
        } else if (value->is_boolean()) {
            toolui::CheckboxProps box;
            box.name = toolui::Text("editor.project_file_editors.say.value"_k);
            box.value = value->get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
            const toolui::CheckResult ticked = toolui::checkbox(ui, "bool", box);
            if (ticked.changed) set(ticked.checked);
        } else if (value->is_null()) {
            sentence(ui, "null", toolui::Text::literal("null"));
        } else if (value->is_object()) {
            open_row(ui, "member");
            toolui::TextFieldProps field;
            field.name = toolui::Text("editor.project_file_editors.say.newField"_k);
            field.value = tab.newKey;
            field.placeholder = field.name;
            field.maxLength = 256;
            const toolui::TextFieldResult typed = toolui::text_field(ui, "name", field);
            tab.newKey = typed.value;
            const bool unused = !tab.newKey.empty() && !value->contains(tab.newKey);
            if (press(ui, "add", toolui::Text("editor.project_file_editors.say.addField"_k), toolui::Icon::Add, unused,
                      toolui::Text("editor.project_file_editors.say.typeANameTheObject"_k)) ||
                (typed.submitted && unused)) {
                const Json* of = tab.schema ? schema_at(*tab.schema, child_of(pointer, tab.newKey)) : nullptr;
                next = child_of(pointer, tab.newKey);
                change = Json{{"op", "add"}, {"path", next}};
                change["value"] = of ? toolform::new_item(toolform::make_form(*of)) : Json("");
                moves = true;
                tab.newKey.clear();
            }
            ui.close();
        } else if (value->is_array()) {
            if (press(ui, "append", toolui::Text("editor.project_file_editors.say.addItem"_k), toolui::Icon::Add)) {
                next = pointer + "/" + std::to_string(value->size());
                const Json* of = tab.schema ? schema_at(*tab.schema, next) : nullptr;
                change = Json{{"op", "add"}, {"path", next}};
                change["value"] = !value->empty() ? value->back()
                                  : of            ? toolform::new_item(toolform::make_form(*of))
                                                  : Json("");
                moves = true;
            }
        }
        if (!pointer.empty() &&
            press(ui, "remove", toolui::Text("editor.project_file_editors.say.remove"_k), toolui::Icon::Delete)) {
            change = Json{{"op", "remove"}, {"path", pointer}};
            next.clear();
            moves = true;
        }
        ui.close();
        ui.edit_target({});
    }

    toolui::TreeProps tree;
    tree.name = toolui::Text("editor.project_file_editors.say.fields"_k);
    tree.model = tab.tree.get();
    tree.selection = &tab.selection;
    tree.open = &tab.open;
    tree.multiple = false;
    tree.layout.grow = 1.0f;
    tree.layout.minHeight = 80.0f;
    const std::string id = ui.child_id("tree");
    const toolui::ListResult rows = toolui::tree(ui, "tree", tree);
    if (rows.clicked) ui.set_focus(id);  // a press gives the keyboard to the tree: the arrows move in it
    if (!tab.reveal.empty()) ui.reveal(id, std::exchange(tab.reveal, {}));

    if (!change.is_null()) {
        if (change_document(w, Json::array({std::move(change)}), ++steps_, gesture).empty() && moves) {
            if (next.empty()) {
                tab.selection.clear();
            } else {
                tab.selection.select(next);
                tab.reveal = next;
            }
        }
    }
}

}  // namespace fa::editor
