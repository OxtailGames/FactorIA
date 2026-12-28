// The Tool servers page of Settings: the MCP servers the user lets the AI use. A key, and any header, variable,
// argument or address that could hold one, is never shown, listed or written into a message.
#include "settings_tools_page.h"

#include <algorithm>
#include <cctype>
#include <set>

#include "fa/ai/assets.h"
#include "fa/ai/detect.h"
#include "fa/ai/mcp_client.h"
#include "fa/core/strings.h"
#include "panel_parts.h"

namespace fa::editor {

using namespace toolui;

namespace {

// The most a password field of the toolkit takes (an eighth of the text of one build).
constexpr std::size_t kMaxPastedJson = toolui::kMaxTextBytes / 8;

std::string lower(std::string_view text) {
    std::string out(text);
    for (char& c : out) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return out;
}

bool names_a_secret(std::string_view name) {
    const std::string n = lower(name);
    for (const char* word : {"key", "token", "secret", "pass", "auth", "credential", "sig"})
        if (n.find(word) != std::string::npos) return true;
    return false;
}

// A word of a command line or a value that has the shape of a key whatever stands before it.
bool looks_like_a_key(std::string_view word) {
    for (const char* start : {"sk-", "sk_", "ghp_", "gho_", "github_pat_", "xoxb-", "xoxp-", "AIza", "Bearer "})
        if (word.starts_with(start)) return true;
    if (word.size() < 32) return false;
    bool letters = false, digits = false;
    for (const char c : word) {
        if (std::isalpha(static_cast<unsigned char>(c)))
            letters = true;
        else if (std::isdigit(static_cast<unsigned char>(c)))
            digits = true;
        else if (c != '-' && c != '_' && c != '=' && c != '+')
            return false;  // a path, a package or an address
    }
    return letters && digits;
}

// The values of a command line that are secrets.
std::vector<std::string> secret_words(const std::vector<std::string>& words) {
    std::vector<std::string> out;
    bool next = false;  // the flag before names one
    for (const std::string& w : words) {
        const bool flag = w.starts_with("-");
        const std::size_t eq = w.find('=');
        if (eq != std::string::npos && names_a_secret(std::string_view(w).substr(0, eq))) {
            const std::string value = w.substr(eq + 1);
            if (!only_placeholders(value)) out.push_back(value);
        } else if ((next && !flag && !only_placeholders(w)) || looks_like_a_key(w)) {
            out.push_back(w);
        }
        next = flag && eq == std::string::npos && names_a_secret(w);
    }
    return out;
}

std::vector<std::string> url_secrets(std::string_view url) {
    std::vector<std::string> out;
    const std::size_t scheme = url.find("://");
    const std::size_t from = scheme == std::string_view::npos ? 0 : scheme + 3;
    const std::size_t path = std::min(url.find_first_of("/?#", from), url.size());
    const std::size_t at = url.substr(from, path - from).rfind('@');
    if (at != std::string_view::npos && !only_placeholders(url.substr(from, at)))
        out.emplace_back(url.substr(from, at));
    const std::size_t query = url.find_first_of("?#");
    if (query == std::string_view::npos) return out;
    for (const std::string& part : fa::split(std::string(url.substr(query + 1)), '&')) {
        const std::size_t eq = part.find('=');
        if (eq == std::string::npos) continue;
        const std::string value = part.substr(eq + 1);
        if (!value.empty() && !only_placeholders(value) &&
            (names_a_secret(std::string_view(part).substr(0, eq)) || looks_like_a_key(value)))
            out.push_back(value);
    }
    return out;
}

bool is_default_roles(const std::vector<std::string>& roles) {
    const std::set<std::string> have(roles.begin(), roles.end());
    std::set<std::string> usual;
    for (const char* r : ai::kDefaultToolServerRoles) usual.insert(r);
    return have == usual;
}

std::string env_key_hint(const std::string& name) {
    std::string out;
    for (const char c : name)
        out += std::isalnum(static_cast<unsigned char>(c))
                   ? static_cast<char>(std::toupper(static_cast<unsigned char>(c)))
                   : '_';
    return (out.empty() ? std::string("MY_SERVER") : out) + "_API_KEY";
}

// A name for a pasted single server: "mcp.scenario.com" -> "scenario", "npx" -> "npx".
std::string derive_name(const Json& entry) {
    std::string base;
    const auto text = [&](const char* key) {
        const auto at = entry.find(key);
        return at != entry.end() && at->is_string() ? at->get<std::string>() : std::string();
    };
    if (const std::string url = text("url"); !url.empty()) {
        std::vector<std::string> labels = fa::split(ai::asset_site_host(url), '.');
        if (labels.size() > 2 && (labels[0] == "mcp" || labels[0] == "www" || labels[0] == "api"))
            labels.erase(labels.begin());
        base = labels.empty() ? std::string() : labels[0];
    } else {
        base = text("command");
        if (const auto slash = base.find_last_of("/\\"); slash != std::string::npos) base = base.substr(slash + 1);
    }
    std::string out;
    for (const char c : base)
        if (std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-') out += c;
    return out;
}

// Every long text of a pasted document: whichever of them a message quotes, it is not shown.
void texts_of(const Json& j, std::vector<std::string>& out, int depth) {
    if (depth > 8) return;
    if (j.is_string()) {
        const std::string& s = j.get_ref<const std::string&>();
        if (s.size() >= 8 && !only_placeholders(s)) out.push_back(s);
    } else if (j.is_structured()) {
        for (const Json& child : j) texts_of(child, out, depth + 1);
    }
}

std::string dump(const std::vector<ai::ToolServer>& servers) {
    Json all = Json::array();
    for (const ai::ToolServer& s : servers) all.push_back(ai::tool_server_to_json(s, false));
    return all.dump();
}

std::string word(Ui& ui, const Text& text) { return std::string(ui.strings().resolve(text)); }

// The words of `key` with `with` as their {0}.
std::string filled(Ui& ui, TextKey key, std::string_view with) {
    return std::string(ui.strings().resolve(Text(key, Json{{"0", std::string(with)}})));
}

NodeDesc line() {
    NodeDesc desc;
    desc.layout = panel_wrapping_row();
    return desc;
}

NodeDesc stack() {
    NodeDesc desc;
    desc.layout.gap = Space::X6;
    desc.layout.shrink = 0.0f;
    return desc;
}

bool press(SettingsForm& form, std::string_view key, std::string mark, const Text& name,
           ButtonStyle style = ButtonStyle::Plain, const Text& tooltip = {}, bool enabled = true,
           const Text& reason = {}) {
    ButtonProps b;
    b.name = name;
    b.style = style;
    b.tooltip = tooltip;
    b.enabled = enabled;
    b.reason = reason;
    return form.button(key, std::move(mark), b);
}

TextFieldProps field(const Text& name, const Text& placeholder, const std::string& value, bool masked,
                     const Text& tooltip = {}) {
    TextFieldProps props;
    props.name = name;
    props.placeholder = placeholder;
    props.value = value;
    props.password = masked;
    props.tooltip = tooltip;
    props.layout = panel_filling();
    return props;
}

// A field of the form with its name before it; `value` follows what is typed.
void labelled(SettingsForm& form, std::string_view key, std::string mark, const Text& label,
              const TextFieldProps& props, std::string& value) {
    Ui& ui = form.ui;
    ui.open(key, line());
    panel_label(ui, label);
    const TextFieldResult typed = text_field(ui, "field", props);
    form.mark(std::move(mark), "field");
    value = typed.value;
    ui.close();
}

// A password field: `value` takes what is typed in it, erased included.
void typed_secret(SettingsForm& form, std::string_view key, std::string mark, const TextFieldProps& props,
                  std::string& value) {
    std::string typed("\x01");  // what no field holds, so that an erased one counts as typed
    if (form.secret(key, std::move(mark), props, typed)) value = typed;
}

// The headers or the variables: a name and a value each. A value is never written in its field.
void declare_pairs(SettingsForm& form, ToolsState& state, std::vector<ToolPair>& pairs, std::string_view kind,
                   const Text& label, const Text& namePlaceholder, const Text& add) {
    Ui& ui = form.ui;
    std::size_t gone = std::string::npos, at = 0;  // the pair to take out, if one
    ui.open(kind, stack());
    for (ToolPair& pair : pairs) {
        ui.open(std::to_string(pair.id), line());
        panel_label(ui, at == 0 ? label : Text());
        const std::string mark = "aiset:tools:" + std::string(kind) + ":" + std::to_string(at);
        TextFieldProps name = field(namePlaceholder, namePlaceholder, pair.name, false);
        const TextFieldResult typed = text_field(ui, "name", name);
        form.mark(mark + ":name", "name");
        pair.name = typed.value;
        const bool shown = !pair.value.empty() && only_placeholders(pair.value);
        const Text hint = pair.value.empty() ? Text("editor.settings.tools.value"_k)
                          : shown            ? literal_text(pair.value)
                                             : Text("editor.settings.tools.kept"_k);
        typed_secret(form, "value", mark + ":value",
                     field("editor.settings.tools.value"_k, hint, {}, true, "editor.settings.tools.valueTip"_k),
                     pair.value);
        if (press(form, "remove", mark + ":remove", "editor.settings.tools.remove"_k)) gone = at;
        ui.close();
        ++at;
    }
    ui.open("more", line());
    panel_label(ui, pairs.empty() ? label : Text());
    if (press(form, "add", "aiset:tools:" + std::string(kind) + ":add", add)) pairs.push_back({{}, {}, ++state.pairs});
    ui.close();
    ui.close();
    if (gone != std::string::npos) pairs.erase(pairs.begin() + std::ptrdiff_t(gone));
}

// The server of the open form takes its place in the list; false with the reason under the form.
bool apply_tool_form(ToolsState& state) {
    auto built = build_tool_form(state);
    if (!built) {
        state.editError = scrubbed(built.error().to_string(), tool_server_secrets(state.edit));
        return false;
    }
    {
        std::lock_guard lock(state.tests->mu);
        state.tests->text.erase(built->name);
        state.tests->ok.erase(built->name);
    }
    if (state.adding)
        state.servers.push_back(*built);
    else if (state.editing >= 0 && state.editing < int(state.servers.size()))
        state.servers[std::size_t(state.editing)] = *built;
    state.editing = -1;
    state.newKey.clear();
    return true;
}

// The open form holds something that was not there when it was opened.
bool tool_form_touched(const ToolsState& state) {
    if (state.editing < 0) return false;
    if (!state.newKey.empty()) return true;
    ToolsState was;
    was.servers = state.servers;
    open_tool_form(was, state.adding ? -1 : state.editing);
    const auto same = [](const ToolPair& a, const ToolPair& b) { return a.name == b.name && a.value == b.value; };
    return state.args != was.args || !std::ranges::equal(state.headers, was.headers, same) ||
           !std::ranges::equal(state.env, was.env, same) ||
           dump(std::vector<ai::ToolServer>{state.edit}) != dump(std::vector<ai::ToolServer>{was.edit});
}

void declare_form(SettingsForm& form, ToolsState& state, const ToolsView& view, ToolsRequest& asked) {
    Ui& ui = form.ui;
    ai::ToolServer& e = state.edit;
    // A form is a new set of fields: what was typed in the one before does not come into it.
    ui.open("form" + std::to_string(state.forms), stack());
    form.heading("title", state.adding ? Text("editor.settings.tools.newServer"_k)
                                       : literal_text(filled(ui, "editor.settings.tools.editing"_k, e.name)));
    labelled(form, "name", "aiset:tools:name", "editor.settings.tools.name"_k,
             field("editor.settings.tools.name"_k, literal_text("scenario"), e.name, false,
                   "editor.settings.tools.nameTip"_k),
             e.name);

    ui.open("kind", line());
    panel_label(ui, "editor.settings.tools.kind"_k);
    ChoiceProps kind;
    kind.name = "editor.settings.tools.kind"_k;
    Choice web, program;
    web.key = "http";
    web.name = "editor.settings.tools.web"_k;
    program.key = "stdio";
    program.name = "editor.settings.tools.program"_k;
    kind.choices = {web, program};
    kind.value = e.is_stdio() ? "stdio" : "http";
    const ChoiceResult picked = segmented(ui, "kind", kind);
    form.mark("aiset:tools:type", "kind");
    if (picked.changed && !picked.value.empty()) e.type = picked.value;
    ui.close();

    if (!e.is_stdio()) {
        labelled(form, "url", "aiset:tools:url", "editor.settings.tools.address"_k,
                 field("editor.settings.tools.address"_k, literal_text("https://mcp.scenario.com/mcp"), e.url,
                       url_holds_secret(e.url), "editor.settings.tools.addressTip"_k),
                 e.url);
        declare_pairs(form, state, state.headers, "header", "editor.settings.tools.headers"_k,
                      literal_text("Authorization"), "editor.settings.tools.addHeader"_k);
    } else {
        labelled(form, "command", "aiset:tools:command", "editor.settings.tools.programName"_k,
                 field("editor.settings.tools.programName"_k, literal_text("npx"), e.command, false,
                       "editor.settings.tools.programTip"_k),
                 e.command);
        labelled(form, "args", "aiset:tools:args", "editor.settings.tools.args"_k,
                 field("editor.settings.tools.args"_k, literal_text("-y @scope/server --api-key {key}"), state.args,
                       args_hold_secret(state.args), "editor.settings.tools.argsTip"_k),
                 state.args);
        declare_pairs(form, state, state.env, "env", "editor.settings.tools.env"_k, literal_text("NAME"),
                      "editor.settings.tools.addVariable"_k);
    }

    // A key put in the box of the variable's name is not said back.
    const std::string envName =
        e.apiKeyEnv.empty() || looks_like_a_key(e.apiKeyEnv) ? env_key_hint(e.name) : e.apiKeyEnv;
    ui.open("key", line());
    panel_label(ui, "editor.settings.tools.key"_k);
    const bool kept = !e.apiKey.empty() || !state.newKey.empty();
    TextFieldProps key = field("editor.settings.tools.key"_k,
                               kept ? Text("editor.settings.tools.kept"_k) : Text("editor.settings.tools.keyHint"_k),
                               {}, true, literal_text(filled(ui, "editor.settings.tools.keyTip"_k, view.path)));
    typed_secret(form, "field", "aiset:tools:key", key, state.newKey);
    if (kept && press(form, "forget", "aiset:tools:key:remove", "editor.settings.tools.forgetKey"_k)) {
        e.apiKey.clear();
        state.newKey.clear();
    }
    ui.close();
    labelled(form, "keyEnv", "aiset:tools:keyenv", "editor.settings.tools.keyEnv"_k,
             field("editor.settings.tools.keyEnv"_k, literal_text(env_key_hint(e.name)), e.apiKeyEnv,
                   looks_like_a_key(e.apiKeyEnv),  // a key put in the wrong box
                   "editor.settings.tools.keyEnvTip"_k),
             e.apiKeyEnv);
    form.note("betterEnv", literal_text(filled(ui, "editor.settings.tools.betterEnv"_k, envName)));
    labelled(form, "note", "aiset:tools:note", "editor.settings.tools.note"_k,
             field("editor.settings.tools.note"_k, Text(), e.note, false, "editor.settings.tools.noteTip"_k), e.note);

    ui.open("roles", line());
    panel_label(ui, "editor.settings.tools.roles"_k);
    for (const char* role : ai::kAllRoles) {
        const auto at = std::ranges::find(e.roles, std::string(role));
        CheckboxProps box;
        box.name = literal_text(role);
        box.value = at != e.roles.end() ? CheckState::On : CheckState::Off;
        if (std::string_view(role) == ai::kRoleArtCritic || std::string_view(role) == ai::kRoleReviewer)
            box.tooltip = "editor.settings.tools.reviewTip"_k;
        const CheckResult checked = checkbox(ui, role, box);
        form.mark(std::string("aiset:tools:role:") + role, role);
        if (!checked.changed) continue;
        if (checked.checked && at == e.roles.end())
            e.roles.push_back(role);
        else if (!checked.checked && at != e.roles.end())
            e.roles.erase(at);
    }
    ui.close();

    ui.open("timeout", line());
    panel_label(ui, "editor.settings.tools.timeout"_k);
    NumberFieldProps wait;
    wait.name = "editor.settings.tools.timeout"_k;
    wait.value = e.timeoutSeconds;
    wait.min = 1.0;
    wait.decimals = 0;
    wait.unit = "s";
    wait.tooltip = "editor.settings.tools.timeoutTip"_k;
    const NumberFieldResult seconds = number_field(ui, "field", wait);
    form.mark("aiset:tools:timeout", "field");
    if (seconds.changed) e.timeoutSeconds = std::max(1.0, seconds.value);
    ui.close();

    if (!state.editError.empty()) form.note("error", literal_text(state.editError), true);
    ui.open("buttons", line());
    if (press(form, "apply", "aiset:tools:apply", "editor.settings.tools.apply"_k, ButtonStyle::Primary,
              "editor.settings.tools.applyTip"_k)) {
        (void)apply_tool_form(state);
    }
    if (press(form, "cancel", "aiset:tools:cancel", "editor.settings.tools.cancel"_k)) {
        state.editing = -1;
        state.newKey.clear();
    }
    if (press(form, "test", "aiset:tools:form-test", "editor.settings.tools.testThese"_k, ButtonStyle::Plain,
              "editor.settings.tools.testTip"_k, !view.testing, "editor.settings.tools.testing"_k)) {
        if (auto built = build_tool_form(state); !built) {
            state.editError = scrubbed(built.error().to_string(), tool_server_secrets(e));
        } else {
            state.editError.clear();
            asked.test = true;
            asked.server = *built;
        }
    }
    ui.close();
    std::string result;
    bool good = false;
    {
        std::lock_guard lock(state.tests->mu);
        const std::string name(trim(e.name));
        if (const auto text = state.tests->text.find(name); text != state.tests->text.end()) {
            result = text->second;
            good = state.tests->ok.count(name) != 0 && state.tests->ok.at(name);
        }
    }
    if (!result.empty()) form.note("result", literal_text(result), !good && !view.testing);
    ui.close();
}

void declare_server(SettingsForm& form, ToolsState& state, const ToolsView& view, const ai::ToolServerStatus& st,
                    std::size_t i, ToolsRequest& asked, std::size_t& remove, int& edit) {
    Ui& ui = form.ui;
    ai::ToolServer& s = state.servers[i];
    const std::vector<std::string> secrets = tool_server_secrets(s);
    ui.open("server:" + s.name, stack());
    ui.open("head", line());
    SwitchProps on;
    on.name = literal_text(s.name);
    on.hideName = true;  // the line says it next
    on.value = s.enabled;
    on.tooltip = "editor.settings.tools.offTip"_k;
    const ToggleResult enabled = toggle_switch(ui, "enabled", on);
    form.mark("aiset:tools:enabled:" + s.name, "enabled");
    if (enabled.changed) s.enabled = !s.enabled;
    panel_note(ui, "name", literal_text(s.name), false, false, false);
    const std::string kind =
        word(ui, s.is_stdio() ? Text("editor.settings.tools.kindProgram"_k) : Text("editor.settings.tools.kindWeb"_k));
    const std::string who = s.roles.empty()
                                ? word(ui, "editor.settings.tools.defaultRoles"_k)
                                : std::to_string(s.roles.size()) + " " + word(ui, "editor.settings.tools.rolesWord"_k);
    panel_note(ui, "target", literal_text(kind + "  " + scrubbed(st.target, secrets) + "  -  " + who), false, false);
    ui.close();

    std::string shown;
    bool good = false;
    {
        std::lock_guard lock(state.tests->mu);
        if (const auto text = state.tests->text.find(s.name); text != state.tests->text.end()) {
            shown = text->second;
            good = state.tests->ok.count(s.name) != 0 && state.tests->ok.at(s.name);
        }
    }
    const std::string gets = filled(ui, "editor.settings.tools.whoGets"_k, fa::join(st.roles, ", "));
    if (!shown.empty()) {
        form.note("status", literal_text(shown), !good && !view.testing);
    } else if (!s.enabled) {
        form.note("status", "editor.settings.tools.off"_k);
    } else if (!st.problem.empty()) {
        form.warning("status", literal_text(scrubbed(st.problem, secrets)));
    } else {
        std::string ready = word(ui, "editor.settings.tools.ready"_k);
        if (!st.keySource.empty()) ready += " (" + filled(ui, "editor.settings.tools.keyFrom"_k, st.keySource) + ")";
        form.note("status", literal_text(scrubbed(ready, secrets)));
    }
    form.mark("aiset:tools:status:" + s.name, "status");
    ui.open("buttons", line());
    if (press(form, "test", "aiset:tools:test:" + s.name, "editor.settings.tools.test"_k, ButtonStyle::Plain,
              "editor.settings.tools.testTip"_k, !view.testing, "editor.settings.tools.testing"_k)) {
        asked.test = true;
        asked.server = s;
    }
    if (press(form, "edit", "aiset:tools:edit:" + s.name, "editor.settings.tools.edit"_k, ButtonStyle::Plain,
              literal_text(gets)))
        edit = int(i);
    if (press(form, "remove", "aiset:tools:remove:" + s.name, "editor.settings.tools.remove"_k, ButtonStyle::Plain,
              "editor.settings.tools.removeTip"_k))
        remove = i;
    ui.close();
    ui.close();
}

}  // namespace

bool only_placeholders(std::string_view value) {
    std::size_t i = 0;
    while (i < value.size()) {
        if (std::isspace(static_cast<unsigned char>(value[i]))) {
            ++i;
        } else if (value.substr(i).starts_with("{key}")) {
            i += 5;
        } else if (value.substr(i).starts_with("${")) {
            const std::size_t end = value.find('}', i + 2);
            if (end == std::string_view::npos) return false;
            for (std::size_t c = i + 2; c < end; ++c)
                if (!std::isalnum(static_cast<unsigned char>(value[c])) && value[c] != '_') return false;
            i = end + 1;
        } else {
            std::size_t n = 0;
            for (const std::string_view scheme : {"Basic ", "Bearer ", "Token ", "ApiKey ", "Key "})
                if (value.substr(i).starts_with(scheme)) n = scheme.size();
            if (n == 0) return false;
            i += n;
        }
    }
    return true;
}

bool args_hold_secret(std::string_view args) { return !secret_words(ai::split_args(std::string(args))).empty(); }

bool url_holds_secret(std::string_view url) { return !url_secrets(url).empty(); }

std::vector<std::string> tool_server_secrets(const ai::ToolServer& server) {
    std::vector<std::string> out;
    const auto add = [&out](const std::string& s) {
        // A shorter one would take letters out of every message.
        if (s.size() >= 4 && !only_placeholders(s)) out.push_back(s);
    };
    add(server.apiKey);
    if (looks_like_a_key(server.apiKeyEnv)) add(server.apiKeyEnv);
    for (const auto& [name, value] : server.headers) {
        add(value);
        // "Bearer abc": the part after the scheme, which a message may quote alone.
        if (const std::size_t space = value.rfind(' '); space != std::string::npos) add(value.substr(space + 1));
    }
    for (const auto& [name, value] : server.env) add(value);
    for (const std::string& s : secret_words(server.args)) add(s);
    for (const std::string& s : url_secrets(server.url)) add(s);
    std::ranges::sort(out, [](const std::string& a, const std::string& b) { return a.size() > b.size(); });
    return out;
}

std::string scrubbed(std::string text, const std::vector<std::string>& secrets) {
    for (const std::string& s : secrets) {
        if (s.empty()) continue;
        for (std::size_t at = text.find(s); at != std::string::npos; at = text.find(s, at + 3))
            text.replace(at, s.size(), "***");
    }
    return text;
}

std::string test_tool_server(const ai::ToolServer& server, const ai::EnvLookup& env, const ai::HttpTransport& transport,
                             const CancelFlag* cancel, bool& ok) {
    ok = false;
    std::vector<std::string> secrets = tool_server_secrets(server);
    // What the references of the server stood for is as secret as a key typed in it.
    const auto keep = [&secrets](const std::string& value) {
        if (value.size() >= 8) secrets.push_back(value);
    };
    const auto resolved = ai::resolve_tool_server(server, [&env, &keep](const std::string& name) {
        std::string value = env(name);
        keep(value);
        return value;
    });
    std::string text;
    if (!resolved) {
        text = resolved.error().message + (resolved.error().hint.empty() ? "" : " " + resolved.error().hint);
    } else {
        for (const auto& [name, value] : resolved->headers) {
            keep(value);
            // "Bearer abc": a server may quote the token alone.
            if (const std::size_t space = value.rfind(' '); space != std::string::npos) keep(value.substr(space + 1));
        }
        for (const auto& [name, value] : resolved->env) keep(value);
        ai::McpOptions mo;
        mo.transport = transport;
        mo.cancel = cancel;
        mo.connectTimeoutSeconds = 20;
        auto client = ai::McpClient::connect(*resolved, mo);
        if (!client) {
            text = client.error().message + (client.error().hint.empty() ? "" : " " + client.error().hint);
        } else {
            ok = true;
            const auto& tools = (*client)->tools();
            text =
                "Connected" +
                ((*client)->server_description().empty() ? std::string() : " to " + (*client)->server_description()) +
                ": " + std::to_string(tools.size()) + (tools.size() == 1 ? " tool" : " tools");
            for (std::size_t i = 0; i < tools.size() && i < 12; ++i) text += (i == 0 ? " (" : ", ") + tools[i].name;
            if (!tools.empty()) text += tools.size() > 12 ? ", ...)" : ")";
        }
    }
    // The longest first, so that a token inside a header does not leave the rest of the header behind.
    std::ranges::sort(secrets, [](const std::string& a, const std::string& b) { return a.size() > b.size(); });
    return scrubbed(std::move(text), secrets);
}

bool tool_servers_pending(const ToolsState& state) {
    return tool_servers_changed(state) || !state.paste.empty() || tool_form_touched(state);
}

bool apply_tool_typing(ToolsState& state) {
    if (!state.paste.empty()) {
        import_tool_json(state);
        if (state.pasteFailed) {
            state.showPaste = true;
            return false;
        }
    }
    return !tool_form_touched(state) || apply_tool_form(state);
}

bool tool_servers_changed(const ToolsState& state) { return dump(state.servers) != dump(state.saved); }

void read_tool_servers(ToolsState& state, const ai::AiConfig& config, std::uint64_t revision) {
    const bool first = state.readRevision == ~std::uint64_t(0);
    state.readRevision = revision;
    state.inheritEnvGlobal = config.inheritEnv;
    if (!first && tool_servers_changed(state)) {
        if (dump(config.toolServers) != dump(state.saved)) state.changedOutside = true;
        return;
    }
    if (!first && dump(config.toolServers) == dump(state.saved)) return;
    state.servers = state.saved = config.toolServers;
    state.editing = -1;
    state.changedOutside = false;
}

namespace {

// The paste box goes with its text: what is no longer seen is not imported by a later Save.
void close_tool_paste(ToolsState& state) {
    state.showPaste = false;
    state.pasteFailed = false;
    state.pasteMessage.clear();
    state.paste.clear();
}

}  // namespace

void open_tool_form(ToolsState& state, int index) {
    state.editError.clear();
    close_tool_paste(state);
    state.newKey.clear();
    ++state.forms;
    state.adding = index < 0 || index >= int(state.servers.size());
    state.editing = state.adding ? int(state.servers.size()) : index;
    state.edit = state.adding ? ai::ToolServer{} : state.servers[std::size_t(index)];
    if (state.adding) state.edit.type = "http";
    if (state.edit.roles.empty())
        for (const char* r : ai::kDefaultToolServerRoles) state.edit.roles.push_back(r);
    state.headers.clear();
    state.env.clear();
    for (const auto& [name, value] : state.edit.headers) state.headers.push_back({name, value, ++state.pairs});
    for (const auto& [name, value] : state.edit.env) state.env.push_back({name, value, ++state.pairs});
    state.args = ai::join_args(state.edit.args);
}

Result<ai::ToolServer> build_tool_form(const ToolsState& state) {
    ai::ToolServer s = state.edit;
    s.name = std::string(trim(s.name));
    s.url = std::string(trim(s.url));
    s.command = std::string(trim(s.command));
    s.apiKeyEnv = std::string(trim(s.apiKeyEnv));
    if (!state.newKey.empty()) s.apiKey = state.newKey;
    s.apiKey = std::string(trim(s.apiKey));
    s.note = std::string(trim(s.note));
    if (const std::string problem = ai::tool_server_name_problem(s.name); !problem.empty())
        return make_error("The name '" + s.name + "' cannot be used: " + problem,
                          "The name is what the AI sees; use letters, digits, '_' or '-' (for example scenario).");
    for (std::size_t i = 0; i < state.servers.size(); ++i)
        if (int(i) != state.editing && state.servers[i].name == s.name)
            return make_error("There is already a server named '" + s.name + "'",
                              "Pick another name, or edit that one.");
    s.type = s.is_stdio() ? "stdio" : "http";
    s.headers.clear();
    s.args.clear();
    s.env.clear();
    const bool program = s.is_stdio();
    if (program) {
        s.url.clear();
        s.args = ai::split_args(state.args);
    } else {
        s.command.clear();
    }
    std::size_t n = 0;
    for (const ToolPair& pair : program ? state.env : state.headers) {
        ++n;
        const std::string name(trim(pair.name)), value(trim(pair.value));
        if (name.empty() && value.empty()) continue;
        if (name.empty())
            return make_error(std::string(program ? "Variable " : "Header ") + std::to_string(n) + " has no name",
                              program ? "Write the name of the variable, for example SCENARIO_TOKEN."
                                      : "Write the name of the header, for example Authorization.");
        if (program)
            s.env[name] = value;
        else
            s.headers.emplace_back(name, value);
    }
    if (is_default_roles(s.roles)) s.roles.clear();
    // The same checks ai.json gets when it loads (url shape, header names, roles...): their messages say how to fix it.
    auto parsed = ai::parse_tool_server(ai::tool_server_to_json(s, false), s.name, "the server '" + s.name + "'");
    if (!parsed) return parsed.error();
    // Not a key of the server: Test inherits ai.json's global list like a saved server.
    parsed->inheritEnvGlobal = state.inheritEnvGlobal;
    return *parsed;
}

void import_tool_json(ToolsState& state) {
    state.pasteFailed = true;
    const Json j = Json::parse(state.paste, nullptr, false);
    if (j.is_discarded() || !j.is_object()) {
        state.pasteMessage =
            "That is not a JSON object. Paste {\"mcpServers\": {\"name\": {...}}} or one server such as "
            "{\"url\": \"https://...\"}.";
        return;
    }
    std::vector<std::string> texts;
    texts_of(j, texts, 0);
    std::vector<std::string> ignored;
    Result<std::vector<ai::ToolServer>> got = make_error("nothing to import", "");
    if (!j.contains("mcpServers") && (j.contains("url") || j.contains("command"))) {
        std::string name(trim(state.pasteName));
        if (name.empty()) name = derive_name(j);
        if (const std::string problem = ai::tool_server_name_problem(name); !problem.empty())
            got = make_error("A single server needs a name: " + problem, "Type one in Name (for example scenario).");
        else if (auto one = ai::parse_tool_server(j, name, "the pasted server", &ignored))
            got = std::vector<ai::ToolServer>{*one};
        else
            got = one.error();
    } else {
        got = ai::parse_tool_servers(j, "the pasted JSON", &ignored);
    }
    if (!got) {
        state.pasteMessage = scrubbed(got.error().to_string(), texts);
        return;
    }
    if (got->empty()) {
        state.pasteMessage = "No server in that JSON.";
        return;
    }
    std::string names;
    for (ai::ToolServer& s : *got) {
        const auto at = std::ranges::find(state.servers, s.name, &ai::ToolServer::name);
        s.inheritEnvGlobal = state.inheritEnvGlobal;
        if (at != state.servers.end())
            *at = s;
        else
            state.servers.push_back(s);
        names += (names.empty() ? "" : ", ") + s.name;
    }
    state.pasteMessage = "Imported " + names + ". Press Save to keep " + (got->size() == 1 ? "it" : "them") + ".";
    if (!ignored.empty()) state.pasteMessage += " Not used by FactorIA: " + fa::join(ignored, ", ") + ".";
    state.pasteFailed = false;
    state.paste.clear();
}

ToolsRequest declare_tools_page(SettingsForm& form, ToolsState& state, const ToolsView& view) {
    Ui& ui = form.ui;
    ToolsRequest asked;
    if (!view.configError.empty()) {
        form.note("configError", literal_text(word(ui, "editor.settings.ai.unreadable"_k) + " " + view.configError),
                  true);
        form.note("configFix", "editor.settings.ai.fixFile"_k);
    }
    form.note("intro", "editor.settings.tools.intro"_k);
    form.note("where", literal_text(filled(ui, "editor.settings.tools.where"_k, view.path)));
    if (state.changedOutside) {
        form.note("outside", "editor.settings.tools.outside"_k, true);
        if (press(form, "reread", "aiset:tools:reread", "editor.settings.tools.reread"_k)) asked.reread = true;
    }

    form.block("tools.servers", [&] {
        ai::AiConfig live;
        live.toolServers = state.servers;
        const std::vector<ai::ToolServerStatus> statuses = ai::tool_server_statuses(live);
        if (state.servers.empty()) form.note("none", "editor.settings.tools.none"_k);
        std::size_t remove = state.servers.size();
        int edit = -1;
        for (std::size_t i = 0; i < state.servers.size() && i < statuses.size(); ++i)
            declare_server(form, state, view, statuses[i], i, asked, remove, edit);
        if (view.testing && press(form, "cancelTest", "aiset:tools:test-cancel", "editor.settings.tools.cancelTest"_k))
            asked.cancelTest = true;
        if (remove < state.servers.size()) {
            state.servers.erase(state.servers.begin() + std::ptrdiff_t(remove));
            state.editing = -1;
        }
        if (edit >= 0) open_tool_form(state, edit);
        ui.open("add", line());
        if (press(form, "server", "aiset:tools:add", "editor.settings.tools.add"_k, ButtonStyle::Plain,
                  "editor.settings.tools.addTip"_k))
            open_tool_form(state, -1);
        ui.close();
        if (state.editing >= 0) declare_form(form, state, view, asked);
    });

    form.row("tools.paste", [&] {
        if (press(form, "open", "aiset:tools:paste", "editor.settings.tools.paste"_k, ButtonStyle::Plain,
                  "editor.settings.tools.pasteTip"_k)) {
            const bool shown = state.showPaste;
            close_tool_paste(state);
            state.showPaste = !shown;
            state.editing = -1;
        }
    });
    if (state.showPaste) {
        ui.open("pasting", stack());
        ui.open("json", line());
        panel_label(ui, "editor.settings.tools.json"_k);
        TextFieldProps box = field("editor.settings.tools.json"_k,
                                   state.paste.empty() ? Text("editor.settings.tools.jsonHint"_k)
                                                       : Text("editor.settings.tools.jsonHeld"_k),
                                   {}, true, "editor.settings.tools.jsonTip"_k);
        box.maxLength = kMaxPastedJson;  // a whole .mcp.json, not the 4096 characters of a field
        typed_secret(form, "field", "aiset:tools:paste-text", box, state.paste);
        ui.close();
        labelled(form, "pasteName", "aiset:tools:paste-name", "editor.settings.tools.name"_k,
                 field("editor.settings.tools.name"_k, "editor.settings.tools.singleName"_k, state.pasteName, false,
                       "editor.settings.tools.singleNameTip"_k),
                 state.pasteName);
        if (press(form, "import", "aiset:tools:import", "editor.settings.tools.import"_k, ButtonStyle::Plain, {},
                  !state.paste.empty(), "editor.settings.tools.pasteFirst"_k))
            import_tool_json(state);
        ui.close();
    }
    if (state.showPaste && !state.pasteMessage.empty())
        form.note("pasteMessage", literal_text(state.pasteMessage), state.pasteFailed);
    return asked;
}

ToolsRequest declare_tools_footer(SettingsForm& form, ToolsState& state, const ToolsView& view) {
    Ui& ui = form.ui;
    ToolsRequest asked;
    const bool dirty = tool_servers_changed(state);
    if (!state.saveError.empty())
        form.note("saveError", literal_text(state.saveError), true);
    else if (dirty)
        form.warning("dirty", "editor.settings.tools.unsaved"_k);
    else
        form.note("saved", "editor.settings.tools.saved"_k);
    ui.open("buttons", line());
    const bool readable = view.configError.empty();
    // Over a file that changed outside is another button (its key too): a press on Save never turns into it.
    const bool over = state.changedOutside;
    if (press(form, over ? "saveOver" : "save", over ? "aiset:tools:save-over" : "aiset:tools:save",
              over ? Text("editor.settings.tools.saveOver"_k) : Text("editor.settings.tools.save"_k),
              ButtonStyle::Primary, {}, readable && dirty,
              readable ? Text("editor.settings.tools.saved"_k) : Text("editor.settings.ai.fixFile"_k))) {
        asked.save = true;
        asked.saveOver = over;
    }
    if (press(form, "revert", "aiset:tools:revert", "editor.settings.tools.revert"_k, ButtonStyle::Plain,
              "editor.settings.tools.revertTip"_k, dirty, "editor.settings.tools.saved"_k)) {
        state.servers = state.saved;
        state.editing = -1;
        state.saveError.clear();
        asked.reread = true;
    }
    ui.close();
    return asked;
}

}  // namespace fa::editor
