// The dialogue runner (fa/scene/dialogue_runner.h, docs/DIALOGUE.md): steps a parsed `*.dialogue` document on a DialogueRunner
// component. Pure: no clock, no random numbers, no files except the document itself (through the host).
#include "fa/scene/dialogue_runner.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/i18n.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

using Path = std::vector<int>;

constexpr const char* kStateNames[] = {"idle", "line", "choices", "ended"};
const char* state_name(DialogueRunState s) {
    const int i = static_cast<int>(s);
    return i >= 0 && i < 4 ? kStateNames[i] : "idle";
}
bool state_from_name(std::string_view n, DialogueRunState& out) {
    for (int i = 0; i < 4; ++i)
        if (n == kStateNames[i]) {
            out = static_cast<DialogueRunState>(i);
            return true;
        }
    return false;
}

// ------------------------------------------------------------------------------------------------------------- cursor --
Path path_of(const Json& cursor) {
    Path p;
    if (!cursor.is_array()) return p;
    for (const Json& v : cursor) {
        if (!v.is_number_integer()) return {};
        const long long n = v.get<long long>();
        if (n < 0 || n > 1000000) return {};
        p.push_back(static_cast<int>(n));
    }
    return p;
}

Json json_of(const Path& p) {
    Json a = Json::array();
    for (int i : p) a.push_back(i);
    return a;
}

// The block that holds the statement the path ends at: follows the (statement, option or branch) pairs of the path.
const std::vector<DialogueStmt>* block_at(const DialogueNode& node, const Path& p, std::size_t elems) {
    const std::vector<DialogueStmt>* block = &node.body;
    for (std::size_t k = 0; k + 1 < elems; k += 2) {
        if (std::size_t(p[k]) >= block->size()) return nullptr;
        const DialogueStmt& s = (*block)[std::size_t(p[k])];
        const std::size_t sub = std::size_t(p[k + 1]);
        if (s.kind == DialogueStmtKind::Choices && sub < s.choices.size())
            block = &s.choices[sub].body;
        else if (s.kind == DialogueStmtKind::If && sub < s.branches.size())
            block = &s.branches[sub].body;
        else
            return nullptr;
    }
    return block;
}

const DialogueStmt* resolve(const DialogueNode& node, const Path& p) {
    if (p.empty() || p.size() % 2 == 0) return nullptr;
    const std::vector<DialogueStmt>* block = block_at(node, p, p.size() - 1);
    if (!block || std::size_t(p.back()) >= block->size()) return nullptr;
    return &(*block)[std::size_t(p.back())];
}

// Moves the path to the statement that runs after the one it points at: the next one of its block, else the one after the block's
// owner (a choice list or an `if`), and so on. False when the node is over.
bool advance_path(const DialogueNode& node, Path& p) {
    while (!p.empty()) {
        const std::vector<DialogueStmt>* block = block_at(node, p, p.size() - 1);
        if (!block) return false;
        if (std::size_t(p.back()) + 1 < block->size()) {
            ++p.back();
            return true;
        }
        if (p.size() == 1) return false;
        p.pop_back();
        p.pop_back();
    }
    return false;
}

// ------------------------------------------------------------------------------------------------------------- the run --
struct Run {
    World& world;
    Entity e;
    DialogueRunner& rn;
    const DialogueHost& host;
    std::shared_ptr<const DialogueDoc> doc;
    std::vector<std::pair<std::string, Json>> events;
    int steps = 0;
    std::size_t keep =
        0;  // the first `keep` events are never dropped by fail(): the "stopped" of the conversation a start replaced
};

void emit(Run& r, const char* name, Json data) {
    data["entity"] = r.world.id_of(r.e);
    data["file"] = r.rn.file;
    r.events.emplace_back(name, std::move(data));
}

void flush(Run& r) {
    for (auto& ev : r.events) {
        if (r.host.send_event)
            r.host.send_event(ev.first, ev.second, r.e);
        else
            r.world.events().game.push_back(GameEvent{ev.first, std::move(ev.second), r.e});
    }
    r.events.clear();
}

std::string where(const Run& r, int line) {
    return (r.doc->file.empty() ? r.rn.file : r.doc->file) + ": line " + std::to_string(line) + ": ";
}

ExprEnv make_env(const Run& r) {
    ExprEnv env;
    env.variable = [&r](std::string_view name) -> std::optional<ExprValue> {
        if (!r.rn.variables.is_object()) return std::nullopt;
        auto it = r.rn.variables.find(std::string(name));
        if (it == r.rn.variables.end()) return std::nullopt;
        return ExprValue::from_json(*it);
    };
    env.variableNames = [&r]() {
        std::vector<std::string> out;
        for (const DialogueVar& v : r.doc->vars) out.push_back(v.name);
        return out;
    };
    env.call = [&r](std::string_view name, std::span<const ExprValue> args) -> Result<ExprValue> {
        if (name != kDialogueVisitsFunction) return make_error("unknown function " + std::string(name) + "()");
        if (args.size() != 1 || args[0].kind != ExprValue::Kind::Text)
            return make_error("visits() takes the name of a node as text", "Example: visits(\"greeting\").");
        const std::string& node = args[0].text;
        if (!r.doc->find_node(node)) {
            std::vector<std::string> names;
            for (const DialogueNode& n : r.doc->nodes) names.push_back(n.name);
            return make_error("visits(\"" + node + "\"): the document has no node '" + node + "'.",
                              did_you_mean(node, names));
        }
        double count = 0;
        if (r.rn.visits.is_object()) {
            auto it = r.rn.visits.find(node);
            if (it != r.rn.visits.end() && it->is_number()) count = it->get<double>();
        }
        return ExprValue::from_number(count);
    };
    return env;
}

Error expr_error(const Run& r, int line, const std::string& what, const ExprIssue& issue, const Error& fallback) {
    const std::string why = issue.message.empty() ? fallback.message : expr_issue_text(issue);
    const std::string hint = issue.message.empty() ? fallback.hint : std::string();
    return make_error(where(r, line) + what + ": " + why, hint);
}

Result<bool> eval_cond(const Run& r, const Expr& x, int line, const char* kind) {
    ExprIssue issue;
    auto v = eval_condition(x, make_env(r), &issue);
    if (v.ok()) return *v;
    return expr_error(r, line, std::string(kind) + " `" + x.source + "`", issue, v.error());
}

Result<ExprValue> eval_value(const Run& r, const Expr& x, int line, const char* kind) {
    ExprIssue issue;
    auto v = eval_expr(x, make_env(r), &issue);
    if (v.ok()) return *v;
    return expr_error(r, line, std::string(kind) + " `" + x.source + "`", issue, v.error());
}

// ------------------------------------------------------------------------------------------------------ presentation --
std::string localize(const Run& r, const std::string& key, const std::string& text) {
    const Json args = r.rn.variables.is_object() ? r.rn.variables : Json::object();
    if (r.host.localize) return r.host.localize(key, text, args);
    return format_message(text, args);
}

Json tags_json(const std::vector<DialogueTag>& tags) {
    Json o = Json::object();
    for (const DialogueTag& t : tags)
        if (t.name != "id" && t.name != "voice") o[t.name] = t.value;
    return o;
}

std::string voice_tag(const DialogueText& t) {
    for (const DialogueTag& tag : t.tags)
        if (tag.name == "voice") return tag.value;
    return {};
}

Json line_json(const Run& r, const DialogueNode& node, const DialogueStmt& s) {
    Json j = Json::object();
    j["id"] = s.text.id;
    j["key"] = dialogue_text_key(r.doc->stem, s.text.id);
    j["speakerId"] = s.speaker;
    j["speaker"] = s.speaker.empty() ? std::string() : localize(r, "speaker." + s.speaker, s.speaker);
    j["text"] = localize(r, j["key"].get<std::string>(), s.text.text);
    j["tags"] = tags_json(s.text.tags);
    j["node"] = node.name;
    j["voice"] = r.host.voice ? r.host.voice(r.doc->stem, s.text.id, voice_tag(s.text)) : std::string();
    return j;
}

Json choices_json(const Run& r, const DialogueNode& node, const DialogueStmt& s,
                  const std::vector<DialogueListedChoice>& listed) {
    Json arr = Json::array();
    int index = 0;
    for (const DialogueListedChoice& lc : listed) {
        const DialogueChoice& c = s.choices[std::size_t(lc.choice)];
        Json j = Json::object();
        j["index"] = index++;
        j["id"] = c.text.id;
        j["key"] = dialogue_text_key(r.doc->stem, c.text.id);
        j["text"] = localize(r, j["key"].get<std::string>(), c.text.text);
        j["enabled"] = lc.enabled;
        std::string reason;
        if (!lc.enabled && !c.disabledReason.text.empty())
            reason = localize(r, dialogue_text_key(r.doc->stem, dialogue_reason_id(c.text.id)), c.disabledReason.text);
        j["reason"] = reason;
        j["tags"] = tags_json(c.text.tags);
        arr.push_back(std::move(j));
    }
    return Json::object({{"node", node.name}, {"choices", arr}});
}

Result<std::vector<DialogueListedChoice>> list_choices(const Run& r, const DialogueStmt& s) {
    std::vector<DialogueListedChoice> out;
    for (std::size_t i = 0; i < s.choices.size(); ++i) {
        const DialogueChoice& c = s.choices[i];
        if (c.once && r.rn.chosen.is_array()) {
            bool taken = false;
            for (const Json& id : r.rn.chosen)
                if (id.is_string() && id.get<std::string>() == c.text.id) taken = true;
            if (taken) continue;
        }
        if (!c.showIf.empty()) {
            auto v = eval_cond(r, c.showIf, c.line, "[if] condition");
            if (!v) return v.error();
            if (!*v) continue;
        }
        bool enabled = true;
        if (!c.enableIf.empty()) {
            auto v = eval_cond(r, c.enableIf, c.line, "[enable] condition");
            if (!v) return v.error();
            enabled = *v;
        }
        out.push_back({int(i), enabled});
    }
    return out;
}

void show_line(Run& r, const DialogueNode& node, const DialogueStmt& s, const Path& path, bool resumed) {
    r.rn.state = DialogueRunState::Line;
    r.rn.node = node.name;
    r.rn.lineId = s.text.id;
    r.rn.cursor = json_of(path);
    r.rn.rt.listed.clear();
    r.rn.rt.listedValid = false;
    Json j = line_json(r, node, s);
    if (resumed) j["resumed"] = true;
    emit(r, "dialogue.line", j);
    for (const DialogueTag& t : s.text.tags)
        if (t.name != "id" && t.name != "voice")
            emit(r, "dialogue.tag", Json::object({{"name", t.name}, {"value", t.value}, {"lineId", s.text.id}}));
    if (r.host.seen) r.host.seen(r.rn.file, s.text.id);
}

void show_choices(Run& r, const DialogueNode& node, const DialogueStmt& s, const Path& path,
                  std::vector<DialogueListedChoice> listed, bool resumed) {
    r.rn.state = DialogueRunState::Choices;
    r.rn.node = node.name;
    r.rn.lineId = s.choices.empty() ? std::string() : s.choices.front().text.id;
    r.rn.cursor = json_of(path);
    r.rn.rt.listed = listed;
    r.rn.rt.listedValid = true;
    Json j = choices_json(r, node, s, listed);
    if (resumed) j["resumed"] = true;
    emit(r, "dialogue.choices", j);
    if (r.host.seen)
        for (const DialogueListedChoice& lc : listed) {
            const DialogueChoice& c = s.choices[std::size_t(lc.choice)];
            r.host.seen(r.rn.file, c.text.id);
            if (!lc.enabled && !c.disabledReason.text.empty()) r.host.seen(r.rn.file, dialogue_reason_id(c.text.id));
        }
}

// Ends the conversation. `message` is the error text of reason "error" (also logged).
Result<void> finish(Run& r, const char* reason, const std::string& message = {}) {
    r.rn.state = DialogueRunState::Ended;
    r.rn.lineId.clear();
    r.rn.cursor = Json::array();
    r.rn.rt.listed.clear();
    r.rn.rt.listedValid = false;
    Json j = Json::object({{"reason", reason}});
    if (!message.empty()) j["message"] = message;
    emit(r, "dialogue.ended", j);
    return {};
}

Result<void> fail(Run& r, Error err, bool dropEvents = false) {
    if (dropEvents && r.events.size() > r.keep)
        r.events.erase(r.events.begin() + static_cast<std::ptrdiff_t>(r.keep), r.events.end());
    FA_ERROR("dialogue", "{}: the conversation ended with an error: {}", r.rn.file, err.to_string());
    (void)finish(r, "error", err.message);
    return err;
}

void enter_node(Run& r, const DialogueNode& node) {
    if (!r.rn.visits.is_object()) r.rn.visits = Json::object();
    double count = 0;
    auto it = r.rn.visits.find(node.name);
    if (it != r.rn.visits.end() && it->is_number()) count = it->get<double>();
    r.rn.visits[node.name] = static_cast<long long>(count) + 1;
    r.rn.node = node.name;
    emit(r, "dialogue.node",
         Json::object({{"node", node.name}, {"visits", r.rn.visits[node.name]}, {"tags", tags_json(node.tags)}}));
}

Result<void> apply_set(Run& r, const DialogueStmt& s) {
    auto value = eval_value(r, s.value, s.line, "value");
    if (!value) return value.error();
    const std::string statement = "set $" + s.variable;
    if (!r.rn.variables.is_object() || !r.rn.variables.contains(s.variable))
        return make_error(where(r, s.line) + statement + ": the variable is not declared with @var.");
    auto old = ExprValue::from_json(r.rn.variables[s.variable]);
    if (!old) return make_error(where(r, s.line) + statement + ": the stored value is not a number, text or bool.");
    ExprValue result = *value;
    if (s.compound != ExprOp::None) {
        if (old->kind != value->kind)
            return make_error(where(r, s.line) + statement + ": cannot combine " + expr_kind_name(old->kind) +
                              " with " + expr_kind_name(value->kind) + ".");
        if (old->kind == ExprValue::Kind::Text && s.compound == ExprOp::Add) {
            result = ExprValue::from_text(old->text + value->text);
        } else if (old->kind == ExprValue::Kind::Number && (s.compound == ExprOp::Add || s.compound == ExprOp::Sub ||
                                                            s.compound == ExprOp::Mul || s.compound == ExprOp::Div)) {
            double n = 0;
            switch (s.compound) {
                case ExprOp::Add: n = old->number + value->number; break;
                case ExprOp::Sub: n = old->number - value->number; break;
                case ExprOp::Mul: n = old->number * value->number; break;
                default:
                    if (value->number == 0)
                        return make_error(where(r, s.line) + statement + " /= `" + s.value.source +
                                              "`: division by zero.",
                                          "Check the divisor first: if $x != 0.");
                    n = old->number / value->number;
                    break;
            }
            if (!std::isfinite(n))
                return make_error(where(r, s.line) + statement + ": the result is not a finite number.");
            result = ExprValue::from_number(n);
        } else {
            return make_error(where(r, s.line) + statement + ": this operator does not work on " +
                              expr_kind_name(old->kind) + " (a text only takes `+=`).");
        }
    } else if (old->kind != result.kind) {
        return make_error(where(r, s.line) + statement + " = `" + s.value.source + "`: $" + s.variable + " is a " +
                              expr_kind_name(old->kind) + " and the value is a " + expr_kind_name(result.kind) + ".",
                          "A variable keeps its kind (number, text or bool).");
    }
    r.rn.variables[s.variable] = result.to_json();
    return {};
}

// Runs from the statement `path` points at, in node `nodeName`, until the conversation stops (a line, a list, the end).
Result<void> run(Run& r, std::string nodeName, Path path) {
    const DialogueNode* node = r.doc->find_node(nodeName);
    if (!node) return fail(r, make_error("the document has no node '" + nodeName + "'."));
    while (true) {
        if (++r.steps > kDialogueMaxRunSteps)
            return fail(r,
                        make_error(where(r, node->line) + "the conversation ran " +
                                       std::to_string(kDialogueMaxRunSteps) +
                                       " statements without showing a line or a choice list (a loop of jumps?).",
                                   "Every loop in a dialogue needs a line or a choice list inside it."),
                        true);
        const DialogueStmt* s = resolve(*node, path);
        if (!s) {
            if (node->body.empty() && path == Path{0}) return finish(r, "end");  // an empty node
            return fail(r, make_error(where(r, node->line) + "the position " + json_of(path).dump() +
                                      " does not point at a statement of node '" + node->name + "'."));
        }
        bool next = false;  // go on with the statement after this one
        switch (s->kind) {
            case DialogueStmtKind::Line: show_line(r, *node, *s, path, false); return {};
            case DialogueStmtKind::Choices: {
                auto listed = list_choices(r, *s);
                if (!listed) return fail(r, listed.error());
                if (listed->empty()) {
                    FA_WARN("dialogue",
                            "{}: line {}: no option of the choice list can be listed, so the conversation goes on",
                            r.rn.file, s->line);
                    next = true;
                    break;
                }
                show_choices(r, *node, *s, path, std::move(*listed), false);
                return {};
            }
            case DialogueStmtKind::If: {
                bool taken = false;
                for (std::size_t b = 0; b < s->branches.size() && !taken; ++b) {
                    const DialogueBranch& br = s->branches[b];
                    if (!br.isElse) {
                        auto c = eval_cond(r, br.cond, br.line, "condition");
                        if (!c) return fail(r, c.error());
                        if (!*c) continue;
                    }
                    taken = true;
                    if (br.body.empty()) {
                        next = true;
                    } else {
                        path.push_back(int(b));
                        path.push_back(0);
                    }
                }
                if (!taken) next = true;
                break;
            }
            case DialogueStmtKind::Set: {
                auto ok = apply_set(r, *s);
                if (!ok) return fail(r, ok.error());
                next = true;
                break;
            }
            case DialogueStmtKind::Jump: {
                if (s->target == kDialogueEndTarget) return finish(r, "end");
                const DialogueNode* target = r.doc->find_node(s->target);
                if (!target) {
                    std::vector<std::string> names;
                    for (const DialogueNode& n : r.doc->nodes) names.push_back(n.name);
                    return fail(r, make_error(where(r, s->line) + "`-> " + s->target + "`: the document has no node '" +
                                                  s->target + "'.",
                                              did_you_mean(s->target, names)));
                }
                node = target;
                enter_node(r, *node);
                path = {0};
                break;
            }
            case DialogueStmtKind::Call: {
                Json args = Json::array();
                for (const Expr& a : s->callArgs) {
                    auto v = eval_value(r, a, s->line, "argument");
                    if (!v) return fail(r, v.error());
                    args.push_back(v->to_json());
                }
                emit(r, "dialogue.call", Json::object({{"name", s->callName}, {"args", args}}));
                next = true;
                break;
            }
            case DialogueStmtKind::End: return finish(r, "end");
        }
        if (next && !advance_path(*node, path)) return finish(r, "end");
    }
}

// ---------------------------------------------------------------------------------------------------------- documents --
Result<std::shared_ptr<const DialogueDoc>> load_doc(const DialogueHost& host, const std::string& file) {
    if (file.empty())
        return make_error("the DialogueRunner has no `file`.",
                          "Set DialogueRunner.file to a *.dialogue document, e.g. \"assets/dialogue/elder.dialogue\".");
    return host.load ? host.load(file) : load_dialogue(file);
}

Result<DialogueRunner*> runner_of(World& world, Entity e) {
    if (e.is_null() || !world.alive(e)) return make_error("the entity does not exist.");
    DialogueRunner* rn = world.get<DialogueRunner>(e);
    if (!rn)
        return make_error("'" + world.id_of(e) + "' has no DialogueRunner component.",
                          "Add one: scene.add_component {\"id\": \"" + world.id_of(e) +
                              "\", \"component\": \"DialogueRunner\"} and set its `file`.");
    return rn;
}

// The document the conversation of `rn` plays: the one it started with, or (`reload`, or none yet) the file as it is now.
Result<std::shared_ptr<const DialogueDoc>> doc_of(DialogueRunner& rn, const DialogueHost& host, bool reload) {
    if (!reload && rn.rt.doc && rn.rt.loadedFile == rn.file) return rn.rt.doc;
    auto doc = load_doc(host, rn.file);
    if (!doc) return doc;
    rn.rt.doc = *doc;
    rn.rt.loadedFile = rn.file;
    return *doc;
}

// The same document, for a read-only call: nothing of the component is stored.
Result<std::shared_ptr<const DialogueDoc>> peek_doc(const DialogueRunner& rn, const DialogueHost& host) {
    if (rn.rt.doc && rn.rt.loadedFile == rn.file) return rn.rt.doc;
    return load_doc(host, rn.file);
}

std::vector<std::string> node_names(const DialogueDoc& doc) {
    std::vector<std::string> names;
    for (const DialogueNode& n : doc.nodes) names.push_back(n.name);
    return names;
}

// A snapshot value of variable `name`: declared, and of the kind of its `@var`.
Result<ExprValue> check_variable(const DialogueDoc& doc, const std::string& name, const Json& value, const char* what) {
    const DialogueVar* decl = nullptr;
    for (const DialogueVar& v : doc.vars)
        if (v.name == name) decl = &v;
    if (!decl) {
        std::vector<std::string> names;
        for (const DialogueVar& v : doc.vars) names.push_back(v.name);
        return make_error(std::string(what) + ": '" + name + "' is not a variable of " + doc.file + ".",
                          names.empty() ? "The file declares no variables (@var name = value)."
                                        : did_you_mean(name, names) + " Declared: " + join(names, ", ") + ".");
    }
    auto v = ExprValue::from_json(value);
    if (!v)
        return make_error(std::string(what) + ": the value of '" + name + "' must be a number, a text or a bool, got " +
                          value.dump() + ".");
    if (v->kind != decl->initial.kind)
        return make_error(std::string(what) + ": '" + name + "' is a " + expr_kind_name(decl->initial.kind) +
                              " (@var " + name + " = " + decl->initial.display() + "), not a " +
                              expr_kind_name(v->kind) + ".",
                          "A variable keeps its kind.");
    return *v;
}

void present_current(Run& r, bool resumed) {
    const DialogueNode* node = r.doc->find_node(r.rn.node);
    const Path path = path_of(r.rn.cursor);
    const DialogueStmt* s = node ? resolve(*node, path) : nullptr;
    if (!s) return;
    if (s->kind == DialogueStmtKind::Line) {
        show_line(r, *node, *s, path, resumed);
    } else if (s->kind == DialogueStmtKind::Choices) {
        auto listed = list_choices(r, *s);
        if (listed) show_choices(r, *node, *s, path, std::move(*listed), resumed);
    }
}

// Does the saved position of `rn` (state, node, cursor) fit the document?
Result<void> check_position(const DialogueDoc& doc, DialogueRunState state, const std::string& nodeName,
                            const Json& cursor) {
    if (state != DialogueRunState::Line && state != DialogueRunState::Choices) return {};
    const DialogueNode* node = doc.find_node(nodeName);
    if (!node)
        return make_error(doc.file + ": the saved conversation is in node '" + nodeName +
                              "', which the file no longer has.",
                          did_you_mean(nodeName, node_names(doc)) + " Start it again with dialogue.start.");
    const Path path = path_of(cursor);
    const DialogueStmt* s = resolve(*node, path);
    const DialogueStmtKind want = state == DialogueRunState::Line ? DialogueStmtKind::Line : DialogueStmtKind::Choices;
    if (!s || s->kind != want)
        return make_error(doc.file + ": the saved position " + cursor.dump() + " in node '" + nodeName + "' is not " +
                              (want == DialogueStmtKind::Line ? "a line" : "a choice list") +
                              " of the file as it is now (the file changed since the conversation was saved).",
                          "Start it again with dialogue.start.");
    return {};
}

}  // namespace

// -------------------------------------------------------------------------------------------------------------- public --
Result<void> dialogue_start(World& world, Entity e, const DialogueHost& host, const DialogueStartOptions& options,
                            bool* began) {
    if (began) *began = false;
    auto rnr = runner_of(world, e);
    if (!rnr) return rnr.error();
    DialogueRunner& rn = **rnr;
    // Nothing of the component changes until every check below has passed: a start that is refused leaves it as it was.
    auto doc = load_doc(host, rn.file);
    if (!doc) return doc.error();
    const DialogueDoc& d = **doc;
    if (d.nodes.empty())
        return make_error(d.file + ": the dialogue has no nodes.", "Write a node: `== start` and its lines.");
    std::string startName = !options.node.empty()   ? options.node
                            : !rn.startNode.empty() ? rn.startNode
                                                    : d.start_node();
    if (!d.find_node(startName))
        return make_error(d.file + ": the start node '" + startName +
                              "' does not exist. Nodes: " + join(node_names(d), ", ") + ".",
                          did_you_mean(startName, node_names(d)));
    Json vars = Json::object();
    for (const DialogueVar& v : d.vars) vars[v.name] = v.initial.to_json();
    if (!options.variables.is_null()) {
        if (!options.variables.is_object())
            return make_error("`variables` must be an object {name: value}, got " + options.variables.dump() + ".",
                              "Example: {\"gold\": 5}.");
        for (auto it = options.variables.begin(); it != options.variables.end(); ++it) {
            auto v = check_variable(d, it.key(), it.value(), "variables");
            if (!v) return v.error();
            vars[it.key()] = v->to_json();
        }
    }
    Run r{world, e, rn, host, *doc, {}, 0};
    if (rn.state == DialogueRunState::Line || rn.state == DialogueRunState::Choices)  // the old conversation ends first
        r.events.emplace_back("dialogue.ended",
                              Json::object({{"reason", "stopped"},
                                            {"entity", world.id_of(e)},
                                            {"file", rn.rt.loadedFile.empty() ? rn.file : rn.rt.loadedFile}}));
    r.keep = r.events.size();
    if (began) *began = true;
    rn.rt.doc = *doc;
    rn.rt.loadedFile = rn.file;
    rn.variables = std::move(vars);
    rn.visits = Json::object();
    rn.chosen = Json::array();
    rn.node.clear();
    rn.lineId.clear();
    rn.cursor = Json::array();
    rn.rt.listed.clear();
    rn.rt.listedValid = false;
    rn.rt.seen = true;
    rn.state = DialogueRunState::Idle;
    emit(r, "dialogue.started", Json::object({{"node", startName}}));
    enter_node(r, *d.find_node(startName));
    Result<void> res = run(r, startName, Path{0});
    flush(r);
    return res;
}

Result<void> dialogue_advance(World& world, Entity e, const DialogueHost& host) {
    auto rnr = runner_of(world, e);
    if (!rnr) return rnr.error();
    DialogueRunner& rn = **rnr;
    if (rn.state == DialogueRunState::Choices)
        return make_error("the conversation is waiting for a choice, not for an advance.",
                          "Choose an option: dialogue.choose {\"index\": 0}.");
    if (rn.state != DialogueRunState::Line)
        return make_error(std::string("the conversation is not running (state \"") + state_name(rn.state) + "\").",
                          "Start it with dialogue.start.");
    rn.rt.seen = true;  // a scene loaded mid-conversation must not show this line again in update_dialogue
    auto doc = doc_of(rn, host, false);
    if (!doc) return doc.error();
    if (auto pos = check_position(**doc, rn.state, rn.node, rn.cursor); !pos.ok()) {
        Run r{world, e, rn, host, *doc, {}, 0};
        Result<void> res = fail(r, pos.error());
        flush(r);
        return res;
    }
    Run r{world, e, rn, host, *doc, {}, 0};
    const DialogueNode* node = (*doc)->find_node(rn.node);
    Path path = path_of(rn.cursor);
    Result<void> res;
    if (!advance_path(*node, path))
        res = finish(r, "end");
    else
        res = run(r, rn.node, path);
    flush(r);
    return res;
}

namespace {

Result<void> choose_listed(World& world, Entity e, const DialogueHost& host, int index, std::string_view id) {
    auto rnr = runner_of(world, e);
    if (!rnr) return rnr.error();
    DialogueRunner& rn = **rnr;
    if (rn.state == DialogueRunState::Line)
        return make_error("the conversation shows a line, not a choice list.", "Move it on: dialogue.advance.");
    if (rn.state != DialogueRunState::Choices)
        return make_error(std::string("the conversation is not running (state \"") + state_name(rn.state) + "\").",
                          "Start it with dialogue.start.");
    rn.rt.seen = true;
    auto doc = doc_of(rn, host, false);
    if (!doc) return doc.error();
    Run r{world, e, rn, host, *doc, {}, 0};
    if (auto pos = check_position(**doc, rn.state, rn.node, rn.cursor); !pos.ok()) {
        Result<void> res = fail(r, pos.error());
        flush(r);
        return res;
    }
    const DialogueNode* node = (*doc)->find_node(rn.node);
    Path path = path_of(rn.cursor);
    const DialogueStmt* stmt = resolve(*node, path);
    if (!rn.rt.listedValid) {
        auto listed = list_choices(r, *stmt);
        if (!listed) {
            Result<void> res = fail(r, listed.error());
            flush(r);
            return res;
        }
        rn.rt.listed = std::move(*listed);
        rn.rt.listedValid = true;
    }
    const std::vector<DialogueListedChoice>& listed = rn.rt.listed;
    std::string valid = listed.empty() ? std::string("none") : "0.." + std::to_string(listed.size() - 1);
    int at = index;
    if (!id.empty()) {
        at = -1;
        std::vector<std::string> ids;
        for (std::size_t k = 0; k < listed.size(); ++k) {
            const std::string& cid = stmt->choices[std::size_t(listed[k].choice)].text.id;
            ids.push_back(cid);
            if (cid == id) at = int(k);
        }
        if (at < 0)
            return make_error("no listed option has the id '" + std::string(id) + "'.",
                              (ids.empty() ? std::string() : "The listed ids are: " + join(ids, ", ") + ". ") +
                                  did_you_mean(id, ids));
    }
    if (at < 0 || std::size_t(at) >= listed.size())
        return make_error(
            "option " + std::to_string(at) + " is out of range: the list shown has " + std::to_string(listed.size()) +
                " option(s), valid indexes " + valid + ".",
            "Use the `index` of an entry of the last \"dialogue.choices\" event (dialogue.state lists them).");
    const DialogueListedChoice lc = listed[std::size_t(at)];
    const DialogueChoice& c = stmt->choices[std::size_t(lc.choice)];
    if (!lc.enabled) {
        const std::string reason =
            c.disabledReason.text.empty()
                ? std::string()
                : localize(r, dialogue_text_key((*doc)->stem, dialogue_reason_id(c.text.id)), c.disabledReason.text);
        std::vector<std::string> open;
        for (std::size_t k = 0; k < listed.size(); ++k)
            if (listed[k].enabled) open.push_back(std::to_string(k));
        return make_error("option " + std::to_string(at) + " is listed but disabled" +
                              (reason.empty() ? std::string(".") : ": " + reason),
                          open.empty() ? "No option can be chosen right now."
                                       : "Choose an enabled one: " + join(open, ", ") + ".");
    }
    emit(r, "dialogue.chosen",
         Json::object({{"index", at},
                       {"id", c.text.id},
                       {"text", localize(r, dialogue_text_key((*doc)->stem, c.text.id), c.text.text)}}));
    if (c.once) {
        if (!rn.chosen.is_array()) rn.chosen = Json::array();
        bool known = false;
        for (const Json& v : rn.chosen)
            if (v.is_string() && v.get<std::string>() == c.text.id) known = true;
        if (!known) rn.chosen.push_back(c.text.id);
    }
    path.push_back(lc.choice);
    Result<void> res;
    if (c.body.empty()) {
        path.pop_back();
        if (!advance_path(*node, path))
            res = finish(r, "end");
        else
            res = run(r, rn.node, path);
    } else {
        path.push_back(0);
        res = run(r, rn.node, path);
    }
    flush(r);
    return res;
}

}  // namespace

Result<void> dialogue_choose(World& world, Entity e, const DialogueHost& host, int index) {
    return choose_listed(world, e, host, index, {});
}

Result<void> dialogue_choose_id(World& world, Entity e, const DialogueHost& host, std::string_view id) {
    if (id.empty()) return make_error("the option id is empty.", "Pass the `id` of a listed option, or its `index`.");
    return choose_listed(world, e, host, -1, id);
}

void dialogue_stop(World& world, Entity e, const DialogueHost& host) {
    auto rnr = runner_of(world, e);
    if (!rnr) return;
    DialogueRunner& rn = **rnr;
    rn.rt.seen = true;
    if (rn.state != DialogueRunState::Line && rn.state != DialogueRunState::Choices) return;
    Run r{world, e, rn, host, rn.rt.doc, {}, 0};
    (void)finish(r, "stopped");
    flush(r);
}

Result<void> dialogue_set_variable(World& world, Entity e, const DialogueHost& host, const std::string& name,
                                   const Json& value) {
    auto rnr = runner_of(world, e);
    if (!rnr) return rnr.error();
    DialogueRunner& rn = **rnr;
    // `rt.seen` stays as it is: nothing is shown here, so a scene loaded mid-conversation still gets its resumed line (with
    // the new value) from update_dialogue.
    auto doc = doc_of(rn, host, false);
    if (!doc) return doc.error();
    auto v = check_variable(**doc, name, value, "dialogue.set");
    if (!v) return v.error();
    if (!rn.variables.is_object()) rn.variables = Json::object();
    rn.variables[name] = v->to_json();
    rn.rt.listedValid =
        false;  // the options listed follow the variables: the next dialogue.state / choose lists them again
    return {};
}

Json dialogue_snapshot(const World& world, Entity e) {
    const DialogueRunner* rn = e.is_null() || !world.alive(e) ? nullptr : world.get<DialogueRunner>(e);
    if (!rn) return Json();
    return Json::object({{"format", kDialogueStateFormat},
                         {"file", rn->file},
                         {"startNode", rn->startNode},
                         {"state", state_name(rn->state)},
                         {"node", rn->node},
                         {"lineId", rn->lineId},
                         {"cursor", rn->cursor},
                         {"variables", rn->variables},
                         {"visits", rn->visits},
                         {"chosen", rn->chosen}});
}

Result<void> dialogue_resume(World& world, Entity e, const DialogueHost& host, const Json& state) {
    auto rnr = runner_of(world, e);
    if (!rnr) return rnr.error();
    DialogueRunner& rn = **rnr;
    auto text = [&](const char* key) -> std::optional<std::string> {
        auto it = state.find(key);
        if (it == state.end() || !it->is_string()) return std::nullopt;
        return it->get<std::string>();
    };
    if (!state.is_object())
        return make_error("`state` must be an object made by dialogue.snapshot, got " + state.dump().substr(0, 60) +
                              ".",
                          "Pass the object dialogue.snapshot returned.");
    if (text("format") != std::string(kDialogueStateFormat))
        return make_error("/format: expected \"" + std::string(kDialogueStateFormat) + "\".",
                          "Pass the object dialogue.snapshot returned, unchanged.");
    const std::string file = text("file").value_or(rn.file);
    DialogueRunState st = DialogueRunState::Idle;
    if (!text("state") || !state_from_name(*text("state"), st))
        return make_error("/state: expected \"idle\", \"line\", \"choices\" or \"ended\".");
    for (const char* key : {"variables", "visits"})
        if (!state.contains(key) || !state[key].is_object())
            return make_error(std::string("/") + key + ": expected an object.");
    if (!state.contains("chosen") || !state["chosen"].is_array())
        return make_error("/chosen: expected an array of option ids.");
    for (const Json& id : state["chosen"])
        if (!id.is_string()) return make_error("/chosen: every entry must be a text.");
    if (!state.contains("cursor") || !state["cursor"].is_array())
        return make_error("/cursor: expected an array of numbers.");
    const std::string node = text("node").value_or("");
    auto doc = load_doc(host, file);
    if (!doc) return doc.error();
    const DialogueDoc& d = **doc;
    if (auto pos = check_position(d, st, node, state["cursor"]); !pos.ok()) return pos.error();
    Json variables = Json::object();
    for (auto it = state["variables"].begin(); it != state["variables"].end(); ++it) {
        auto v = check_variable(d, it.key(), it.value(), "/variables");
        if (!v) return v.error();
        variables[it.key()] = v->to_json();
    }
    // A variable the file declares now and the state does not have (the file gained an `@var`): its first value.
    for (const DialogueVar& v : d.vars)
        if (!variables.contains(v.name)) variables[v.name] = v.initial.to_json();
    Json visits = Json::object();
    for (auto it = state["visits"].begin(); it != state["visits"].end(); ++it) {
        if (!d.find_node(it.key()))
            return make_error("/visits: '" + it.key() + "' is not a node of " + d.file + ".",
                              did_you_mean(it.key(), node_names(d)));
        if (!it.value().is_number() || it.value().get<double>() < 0)
            return make_error("/visits/" + it.key() + ": expected a count from 0.");
        visits[it.key()] = static_cast<long long>(it.value().get<double>());
    }
    rn.file = file;
    if (auto s = text("startNode")) rn.startNode = *s;
    rn.state = st;
    rn.node = node;
    rn.lineId = text("lineId").value_or("");
    rn.cursor = state["cursor"];
    rn.variables = std::move(variables);
    rn.visits = std::move(visits);
    rn.chosen = state["chosen"];
    rn.rt.doc = *doc;
    rn.rt.loadedFile = file;
    rn.rt.listed.clear();
    rn.rt.listedValid = false;
    rn.rt.seen = true;
    if (st == DialogueRunState::Line || st == DialogueRunState::Choices) {
        Run r{world, e, rn, host, *doc, {}, 0};
        present_current(r, true);
        flush(r);
    }
    return {};
}

Json dialogue_view(World& world, Entity e, const DialogueHost& host) {
    auto rnr = runner_of(world, e);
    if (!rnr) return Json();
    DialogueRunner& rn = **rnr;
    Json j = Json::object({{"id", world.id_of(e)},
                           {"file", rn.file},
                           {"state", state_name(rn.state)},
                           {"node", rn.node},
                           {"lineId", rn.lineId},
                           {"variables", rn.variables},
                           {"visits", rn.visits},
                           {"chosen", rn.chosen}});
    if (rn.state != DialogueRunState::Line && rn.state != DialogueRunState::Choices) return j;
    auto doc = peek_doc(rn, host);  // read-only: nothing of the component is written here
    if (!doc) {
        j["error"] = doc.error().to_string();
        return j;
    }
    if (auto pos = check_position(**doc, rn.state, rn.node, rn.cursor); !pos.ok()) {
        j["error"] = pos.error().to_string();
        return j;
    }
    Run r{world, e, rn, host, *doc, {}, 0};
    const DialogueNode* node = (*doc)->find_node(rn.node);
    const DialogueStmt* s = resolve(*node, path_of(rn.cursor));
    if (rn.state == DialogueRunState::Line) {
        j["line"] = line_json(r, *node, *s);
    } else {
        // The list the runner shows (dialogue.choose takes an index of it), or, when a variable changed since, the list as
        // it is now with the current variables, which dialogue.choose then lists the same way.
        auto listed = rn.rt.listedValid ? Result<std::vector<DialogueListedChoice>>(rn.rt.listed) : list_choices(r, *s);
        if (!listed) {
            j["error"] = listed.error().to_string();
            return j;
        }
        j["choices"] = choices_json(r, *node, *s, *listed)["choices"];
    }
    return j;
}

void update_dialogue(World& world, const DialogueHost& host) {
    for (Entity e : world.entities_with(&World::type_of<DialogueRunner>())) {
        if (!world.alive(e) || world.pending_destroy(e)) continue;
        DialogueRunner* rnp = world.get<DialogueRunner>(e);
        if (!rnp || !world.active_in_hierarchy(e)) continue;
        DialogueRunner& rn = *rnp;
        const bool running = rn.state == DialogueRunState::Line || rn.state == DialogueRunState::Choices;
        if (!rn.rt.seen) {
            rn.rt.seen = true;
            if (running) {
                // A scene was loaded in the middle of a conversation: show where it is again.
                auto doc = doc_of(rn, host, false);
                Run r{world, e, rn, host, doc ? *doc : std::shared_ptr<const DialogueDoc>(), {}, 0};
                Result<void> pos =
                    doc ? check_position(**doc, rn.state, rn.node, rn.cursor) : Result<void>(doc.error());
                if (!pos.ok()) {
                    FA_ERROR("dialogue", "entity '{}': {}: the saved conversation cannot go on: {}", world.id_of(e),
                             rn.file, pos.error().to_string());
                    rn.state = DialogueRunState::Ended;
                    rn.lineId.clear();
                    rn.cursor = Json::array();
                    r.events.emplace_back("dialogue.ended", Json::object({{"reason", "error"},
                                                                          {"message", pos.error().message},
                                                                          {"entity", world.id_of(e)},
                                                                          {"file", rn.file}}));
                } else {
                    present_current(r, true);
                }
                flush(r);
            } else if (rn.autostart && rn.state == DialogueRunState::Idle && !rn.file.empty()) {
                if (auto s = dialogue_start(world, e, host); !s.ok())
                    FA_ERROR("dialogue", "entity '{}': autostart of {} failed: {}", world.id_of(e), rn.file,
                             s.error().to_string());
            }
            rn.rt.loadedFile = rn.file;
            continue;
        }
        if (running && rn.rt.loadedFile != rn.file) {
            Run r{world, e, rn, host, rn.rt.doc, {}, 0};
            rn.state = DialogueRunState::Ended;
            rn.lineId.clear();
            rn.cursor = Json::array();
            rn.rt.listed.clear();
            rn.rt.listedValid = false;
            r.events.emplace_back(
                "dialogue.ended",
                Json::object({{"reason", "stopped"}, {"entity", world.id_of(e)}, {"file", rn.rt.loadedFile}}));
            flush(r);
            rn.rt.doc.reset();
        }
        if (rn.rt.loadedFile != rn.file) {
            rn.rt.doc.reset();
            rn.rt.loadedFile = rn.file;
        }
    }
}

}  // namespace fa
