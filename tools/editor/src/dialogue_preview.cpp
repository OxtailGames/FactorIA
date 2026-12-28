// "Play from this node" of the Dialogue panel with no window (dialogue_preview.h).
#include "dialogue_preview.h"

#include <algorithm>

#include "dialogue_graph.h"
#include "fa/scene/components.h"

namespace fa::editor {

namespace {

std::string tags_text(const Json& tags) {
    std::string out;
    if (!tags.is_object()) return out;
    for (auto it = tags.begin(); it != tags.end(); ++it) {
        if (!out.empty()) out += ' ';
        out += "#" + it.key();
        if (it.value().is_string() && !it.value().get<std::string>().empty())
            out += ":" + it.value().get<std::string>();
    }
    return out;
}

std::string text_of(const Json& j, const char* key) {
    if (!j.is_object() || !j.contains(key) || !j[key].is_string()) return std::string();
    return j[key].get<std::string>();
}

std::string json_text(const Json& v) { return v.is_string() ? v.get<std::string>() : v.dump(); }

}  // namespace

DialoguePreview::DialoguePreview() {
    ensure_builtin_components();
    world_ = std::make_unique<World>();
    entity_ = world_->create("preview", "preview");
    world_->add<DialogueRunner>(entity_);
    host_.load = [this](const std::string&) -> Result<std::shared_ptr<const DialogueDoc>> {
        if (!runDoc_) return make_error("no dialogue is loaded in the preview.");
        return runDoc_;
    };
    host_.send_event = [this](const std::string& name, const Json& data, Entity) { events_.emplace_back(name, data); };
}

void DialoguePreview::load(const DialogueDoc& doc, const std::string& file) {
    doc_ = std::make_shared<const DialogueDoc>(doc);
    file_ = file.empty() ? std::string("buffer.dialogue") : file;
    // A value the user set stays when its variable still exists with the same kind.
    Json keep = Json::object();
    for (const DialogueVar& v : doc.vars) {
        if (!startVars_.contains(v.name)) continue;
        const auto value = ExprValue::from_json(startVars_[v.name]);
        if (value && value->kind == v.initial.kind) keep[v.name] = startVars_[v.name];
    }
    startVars_ = keep;
    if (!running()) rebuild_variables();
}

void DialoguePreview::rebuild_variables() {
    vars_.clear();
    const DialogueDoc* d = doc_.get();
    if (!d) return;
    Json now = Json::object();
    for (const DialogueVar& v : d->vars) {
        Var var;
        var.name = v.name;
        var.kind = v.initial.kind;
        var.value = startVars_.contains(v.name) ? startVars_[v.name] : v.initial.to_json();
        now[v.name] = var.value;
        vars_.push_back(std::move(var));
    }
    before_ = now;
}

void DialoguePreview::push(Entry e) {
    transcript_.push_back(std::move(e));
    ++pushed_;
    if (int(transcript_.size()) > kMaxTranscript)
        transcript_.erase(transcript_.begin(), transcript_.begin() + (int(transcript_.size()) - kMaxTranscript));
}

void DialoguePreview::absorb() {
    std::vector<std::pair<std::string, Json>> events;
    events.swap(events_);
    for (const auto& [name, data] : events) {
        if (name == "dialogue.node") {
            const std::string node = text_of(data, "node");
            if (!path_.empty()) edges_.insert({path_.back(), node});
            path_.push_back(node);
            visits_.insert(node);
            node_ = node;
        } else if (name == "dialogue.line") {
            Entry e;
            e.kind = Entry::Kind::Line;
            e.speaker = text_of(data, "speaker");
            e.text = text_of(data, "text");
            e.tags = data.contains("tags") ? tags_text(data["tags"]) : std::string();
            e.node = text_of(data, "node");
            e.id = text_of(data, "id");
            e.voice = text_of(data, "voice");
            push(e);
        } else if (name == "dialogue.chosen") {
            Entry e;
            e.kind = Entry::Kind::Chosen;
            e.text = text_of(data, "text");
            e.id = text_of(data, "id");
            e.node = node_;
            push(e);
        } else if (name == "dialogue.call") {
            Entry e;
            e.kind = Entry::Kind::Call;
            e.text = text_of(data, "name") + "(";
            if (data.contains("args") && data["args"].is_array()) {
                bool first = true;
                for (const Json& a : data["args"]) {
                    if (!first) e.text += ", ";
                    first = false;
                    e.text += a.is_string() ? "\"" + a.get<std::string>() + "\"" : json_text(a);
                }
            }
            e.text += ")";
            e.node = node_;
            push(e);
        } else if (name == "dialogue.ended") {
            const std::string reason = text_of(data, "reason");
            if (reason == "error") continue;  // the Result of the call says it, with the line
            Entry e;
            e.kind = Entry::Kind::Ended;
            e.text = reason == "stopped" ? "stopped" : "the conversation ended";
            e.node = node_;
            push(e);
        }
    }
}

void DialoguePreview::refresh() {
    DialogueRunner* rn = world_->get<DialogueRunner>(entity_);
    choices_.clear();
    state_ = State::Idle;
    if (!rn || !started_) return;
    switch (rn->state) {
        case DialogueRunState::Line: state_ = State::Line; break;
        case DialogueRunState::Choices: state_ = State::Choices; break;
        case DialogueRunState::Ended: state_ = State::Ended; break;
        default: state_ = State::Idle; break;
    }
    if (running()) {
        // The view evaluates the line and the options again: a variable set after they were shown changes them.
        const Json view = dialogue_view(*world_, entity_, host_);
        if (state_ == State::Line && view.contains("line")) {
            const Json& l = view["line"];
            lastLine_ = Entry{};
            lastLine_.kind = Entry::Kind::Line;
            lastLine_.speaker = text_of(l, "speaker");
            lastLine_.text = text_of(l, "text");
            lastLine_.tags = l.contains("tags") ? tags_text(l["tags"]) : std::string();
            lastLine_.node = text_of(l, "node");
            lastLine_.id = text_of(l, "id");
            lastLine_.voice = text_of(l, "voice");
        }
        if (state_ == State::Choices && view.contains("choices") && view["choices"].is_array()) {
            for (const Json& c : view["choices"]) {
                Choice ch;
                ch.index = c.value("index", 0);
                ch.text = text_of(c, "text");
                ch.enabled = c.value("enabled", true);
                ch.reason = text_of(c, "reason");
                ch.tags = c.contains("tags") ? tags_text(c["tags"]) : std::string();
                choices_.push_back(std::move(ch));
            }
        }
    }
    // The variables as the runner has them now.
    const DialogueDoc* d = runDoc_.get();
    vars_.clear();
    if (d) {
        Json now = Json::object();
        for (const DialogueVar& v : d->vars) {
            Var var;
            var.name = v.name;
            var.kind = v.initial.kind;
            var.value = rn->variables.contains(v.name) ? rn->variables[v.name] : v.initial.to_json();
            var.changed = !before_.contains(v.name) || before_[v.name] != var.value;
            now[v.name] = var.value;
            vars_.push_back(std::move(var));
        }
        before_ = now;
    }
}

bool DialoguePreview::finish_call(const Result<void>& result) {
    absorb();
    if (!result.ok()) {
        error_ = result.error().to_string();
        errorLine_ = dialogue_error_line(error_);
        Entry e;
        e.kind = Entry::Kind::Error;
        e.text = error_;
        e.node = node_;
        e.line = errorLine_;
        push(e);
    }
    refresh();
    return result.ok();
}

bool DialoguePreview::start(const std::string& node) {
    error_.clear();
    errorLine_ = 0;
    if (!doc_) {
        error_ = "no dialogue is loaded in the preview.";
        return false;
    }
    runDoc_ = doc_;
    startedAt_ = node;
    transcript_.clear();
    path_.clear();
    visits_.clear();
    edges_.clear();
    events_.clear();
    node_.clear();
    DialogueRunner* rn = world_->get<DialogueRunner>(entity_);
    rn->file = file_;
    rebuild_variables();
    started_ = true;
    DialogueStartOptions options;
    options.node = node;
    options.variables = startVars_;
    return finish_call(dialogue_start(*world_, entity_, host_, options));
}

bool DialoguePreview::advance() {
    if (state_ != State::Line) {
        error_ = "there is no line to continue from.";
        errorLine_ = 0;
        return false;
    }
    error_.clear();
    errorLine_ = 0;
    return finish_call(dialogue_advance(*world_, entity_, host_));
}

bool DialoguePreview::choose(int index) {
    error_.clear();
    errorLine_ = 0;
    if (state_ != State::Choices) {
        error_ = "there are no choices to pick from.";
        return false;
    }
    const auto it = std::find_if(choices_.begin(), choices_.end(), [&](const Choice& c) { return c.index == index; });
    if (it == choices_.end()) {
        error_ = "choice " + std::to_string(index) + " is not listed.";
        return false;
    }
    if (!it->enabled) {
        error_ = "choice " + std::to_string(index) + " is disabled" + (it->reason.empty() ? "." : ": " + it->reason);
        return false;
    }
    return finish_call(dialogue_choose(*world_, entity_, host_, index));
}

void DialoguePreview::stop() {
    if (!running()) return;
    dialogue_stop(*world_, entity_, host_);
    finish_call(Result<void>());
}

bool DialoguePreview::set_variable(const std::string& name, const Json& value) {
    error_.clear();
    errorLine_ = 0;
    const DialogueDoc* d = running() ? runDoc_.get() : doc_.get();
    const DialogueVar* var = nullptr;
    if (d)
        for (const DialogueVar& v : d->vars)
            if (v.name == name) var = &v;
    if (!var) {
        error_ = "the document declares no variable '" + name + "' (`@var " + name + " = ...`).";
        return false;
    }
    const auto parsed = ExprValue::from_json(value);
    if (!parsed || parsed->kind != var->initial.kind) {
        error_ = "variable '" + name + "' is " + expr_kind_name(var->initial.kind) + ": the value must be one too.";
        return false;
    }
    if (running()) return finish_call(dialogue_set_variable(*world_, entity_, host_, name, value));
    startVars_[name] = value;
    rebuild_variables();  // the table shows the first values again (not those a finished conversation left)
    return true;
}

}  // namespace fa::editor
