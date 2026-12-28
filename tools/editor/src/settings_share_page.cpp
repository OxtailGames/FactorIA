#include "settings_share_page.h"

#include "fa/toolui/widgets/basic.h"
#include "panel_parts.h"

namespace fa::editor {

using namespace toolui;

namespace {

Text filled(Ui& ui, TextKey key, std::string_view first, std::string_view second = {}, std::string_view third = {},
            std::string_view fourth = {}) {
    return literal_text(std::string(
        ui.strings().resolve(Text(key, Json{{"0", first}, {"1", second}, {"2", third}, {"3", fourth}}))));
}

bool press(SettingsForm& form, std::string_view key, std::string mark, const Text& name, const Text& tooltip = {},
           bool enabled = true, const Text& reason = {}) {
    ButtonProps props;
    props.name = name;
    props.tooltip = tooltip;
    props.enabled = enabled;
    props.reason = reason;
    return form.button(key, std::move(mark), std::move(props));
}

// A line of buttons, so each is as wide as its label.
template <class Body>
void buttons(Ui& ui, std::string_view key, Body&& body) {
    NodeDesc desc;
    desc.layout = panel_wrapping_row();
    ui.open(key, desc);
    body();
    ui.close();
}

Text name_of(ShareMode mode) {
    switch (mode) {
        case ShareMode::Always: return "editor.settings.feedback.always"_k;
        case ShareMode::Ask: return "editor.settings.feedback.ask"_k;
        case ShareMode::Never: return "editor.settings.feedback.never"_k;
        default: return "editor.settings.feedback.unset"_k;
    }
}

// The choices of a mode, one under the other, each marked. `follow`: the first one is "Follow default".
std::string mode_choices(SettingsForm& form, const std::string& mark, const std::string& value, bool follow) {
    Ui& ui = form.ui;
    ChoiceProps props;
    props.name = "editor.settings.feedback.mode"_k;
    props.value = value;
    props.reportsEdits = false;
    const auto add = [&](const char* key, Text name, Text tooltip) {
        Choice choice;
        choice.key = key;
        choice.name = std::move(name);
        choice.tooltip = std::move(tooltip);
        props.choices.push_back(std::move(choice));
    };
    if (follow) add("default", "editor.settings.feedback.follow"_k, {});
    add("always", name_of(ShareMode::Always), "editor.settings.feedback.alwaysTip"_k);
    add("ask", name_of(ShareMode::Ask), "editor.settings.feedback.askTip"_k);
    add("never", name_of(ShareMode::Never), "editor.settings.feedback.neverTip"_k);
    const std::string id = ui.child_id("mode");
    const ChoiceResult result = radio_group(ui, "mode", props);
    for (const Choice& choice : props.choices) form.window.mark(mark + choice.key, id + "/" + choice.key);
    return result.changed ? result.value : std::string();
}

std::optional<ShareMode> mode_of(std::string_view key) {
    if (key == "always") return ShareMode::Always;
    if (key == "ask") return ShareMode::Ask;
    if (key == "never") return ShareMode::Never;
    return std::nullopt;
}

int number_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_number_integer() ? it->get<int>() : 0;
}

std::string string_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

}  // namespace

SharePageRequest declare_share_page(SettingsForm& form, const SharePageView& view) {
    Ui& ui = form.ui;
    SharePageRequest asked;
    const ShareSettings& settings = view.settings;
    const bool available = view.status.is_object() && view.status.value("available", false);

    form.note("intro", "editor.settings.feedback.intro"_k);
    if (!available) {
        const std::string fix = view.status.is_object() ? string_of(view.status, "howToFix") : std::string();
        form.note("unavailable",
                  fix.empty() ? Text("editor.settings.feedback.unavailable"_k) : literal_text(fix), true);
        form.mark("share:settings:unavailable", "unavailable");
    }
    if (!settings.warning.empty()) form.warning("warning", literal_text(settings.warning));

    form.row("feedback.mode", [&] {
        const std::string value = settings.mode == ShareMode::Unset ? std::string() : share_mode_name(settings.mode);
        const std::string picked = mode_choices(form, "share:settings:mode:", value, false);
        if (const auto mode = mode_of(picked); mode && *mode != settings.mode) asked.mode = *mode;
    });
    if (settings.mode == ShareMode::Unset) form.note("unset", "editor.settings.feedback.unsetNote"_k);

    const bool project = !view.projectDir.empty();
    const std::optional<ShareMode> own =
        project ? share_project_mode(settings, view.projectDir) : std::optional<ShareMode>();
    form.row(
        "feedback.project",
        [&] {
            if (!project) return;
            const std::string value = own ? share_mode_name(*own) : "default";
            const std::string picked = mode_choices(form, "share:settings:project:", value, true);
            if (!picked.empty() && picked != value) asked.projectMode = mode_of(picked);
        },
        project, "editor.settings.feedback.noProject"_k);
    if (project) {
        form.note("projectNote", filled(ui, "editor.settings.feedback.projectNote"_k, view.projectName));
        form.mark("share:settings:project", "projectNote");
        const ShareMode applied = effective_share_mode(settings, view.projectDir);
        form.note("effective",
                  filled(ui, "editor.settings.feedback.applies"_k, ui.strings().resolve(name_of(applied)),
                         ui.strings().resolve(own ? Text("editor.settings.feedback.ownChoice"_k)
                                                  : Text("editor.settings.feedback.defaultChoice"_k))));
        form.mark("share:settings:project:effective", "effective");
    }

    form.block("feedback.id", [&] {
        form.note("idNote", "editor.settings.feedback.idNote"_k);
        form.note("id", settings.installId.empty() ? Text("editor.settings.feedback.noId"_k)
                                                   : literal_text(settings.installId));
        form.mark("share:settings:installid", "id");
        buttons(ui, "idLine", [&] {
            if (press(form, "resetId", "share:settings:resetid", "editor.settings.feedback.resetId"_k,
                      "editor.settings.feedback.resetIdTip"_k, !settings.installId.empty(),
                      "editor.settings.feedback.noId"_k))
                asked.resetId = true;
        });
    });

    form.block("feedback.github", [&] {
        if (view.signingIn) {
            if (!view.code.empty()) {
                form.note("authorize", "editor.settings.feedback.authorize"_k);
                form.note("code", filled(ui, "editor.settings.feedback.code"_k, view.code));
                form.mark("share:settings:code", "code");
                form.note("url", filled(ui, "editor.settings.feedback.address"_k, view.address));
                form.mark("share:settings:url", "url");
            } else {
                form.note("asking", "editor.settings.feedback.asking"_k);
            }
            buttons(ui, "signingIn", [&] {
                if (!view.code.empty() &&
                    press(form, "open", "share:settings:open", "editor.settings.feedback.openBrowser"_k))
                    asked.openBrowser = true;
                if (press(form, "cancel", "share:settings:cancel", "editor.settings.feedback.cancel"_k))
                    asked.cancel = true;
            });
        } else if (view.status.is_object() && view.status.value("signedIn", false)) {
            std::string login = string_of(view.status, "login");
            if (login.empty()) login = "GitHub";
            form.note("login", filled(ui, "editor.settings.feedback.signedIn"_k, login));
            form.mark("share:settings:login", "login");
            buttons(ui, "signedIn", [&] {
                if (press(form, "signOut", "share:settings:signout", "editor.settings.feedback.signOut"_k))
                    asked.signOut = true;
            });
        } else {
            form.note("anonymous", "editor.settings.feedback.anonymous"_k);
            const bool can = available && view.hasSignInClient;
            buttons(ui, "signedOut", [&] {
                if (press(form, "signIn", "share:settings:signin", "editor.settings.feedback.signIn"_k, {}, can,
                          available ? Text("editor.settings.feedback.noClient"_k)
                                    : Text("editor.settings.feedback.unavailable"_k)))
                    asked.signIn = true;
            });
        }
        if (!view.signInError.empty()) form.note("signInError", literal_text(view.signInError), true);
    });

    form.block("feedback.outbox", [&] {
        const Json none = Json::object();
        const auto found = view.status.is_object() ? view.status.find("outbox") : view.status.end();
        const Json& outbox = view.status.is_object() && found != view.status.end() && found->is_object() ? *found : none;
        const int queued = number_of(outbox, "queued"), waiting = number_of(outbox, "waitingForConfirmation");
        const int blocked = number_of(outbox, "blocked");
        form.note("counts", filled(ui, "editor.settings.feedback.outbox"_k, std::to_string(queued),
                                   std::to_string(waiting)));
        form.mark("share:settings:outbox", "counts");
        if (blocked > 0) {
            form.warning("blocked",
                         filled(ui, "editor.settings.feedback.blocked"_k, std::to_string(blocked)));
            form.mark("share:settings:blocked", "blocked");
        }
        if (const auto failed = outbox.find("failed"); failed != outbox.end() && failed->is_array()) {
            std::size_t n = 0;
            for (const Json& f : *failed) {
                if (!f.is_object()) continue;
                if (n >= 20) break;  // the outbox is small; a broken one is not listed without end
                form.warning("failed" + std::to_string(n++),
                             filled(ui, "editor.settings.feedback.failed"_k, string_of(f, "id"),
                                    std::to_string(number_of(f, "attempts")),
                                    std::to_string(number_of(f, "retryInSeconds")), string_of(f, "error")));
            }
        }
        if (view.status.is_object()) {
            if (const auto last = view.status.find("lastSend"); last != view.status.end() && last->is_object())
                form.note("last", filled(ui, "editor.settings.feedback.lastSend"_k, string_of(*last, "outcome"),
                                         string_of(*last, "message")));
        }
        const ShareMode applied = effective_share_mode(settings, view.projectDir);
        const bool sends = applied == ShareMode::Always || applied == ShareMode::Ask;
        const Text why = view.sending    ? Text("editor.settings.feedback.sending"_k)
                         : !available    ? Text("editor.settings.feedback.unavailable"_k)
                         : !sends        ? Text("editor.settings.feedback.off"_k)
                                         : Text("editor.settings.feedback.nothing"_k);
        buttons(ui, "outboxLine", [&] {
            if (waiting > 0 && press(form, "review", "share:settings:review", "editor.settings.feedback.review"_k))
                asked.review = true;
            if (press(form, "sendNow", "share:settings:sendnow", "editor.settings.feedback.sendNow"_k,
                      applied == ShareMode::Ask ? Text("editor.settings.feedback.sendConfirmedTip"_k)
                                                : Text("editor.settings.feedback.sendTip"_k),
                      available && sends && queued > 0 && !view.sending, why))
                asked.sendNow = true;
        });
        if (view.sending) form.note("sending", "editor.settings.feedback.sending"_k);
    });

    if (!view.message.empty()) {
        form.note("message", literal_text(view.message));
        form.mark("share:settings:message", "message");
    }
    return asked;
}

}  // namespace fa::editor
