#include "settings_platform_dialogs.h"

#include <array>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using namespace toolui;

namespace {

void sentence(Ui& ui, std::string_view key, const Text& text) {
    TextLook look;
    look.wrap = true;
    ui.text(key, text, look);
}

}  // namespace

KeystoreChoice declare_keystore_dialog(Ui& ui, KeystoreDialog& d, DialogNodes& nodes, std::string& id) {
    DialogProps props;
    props.title = "editor.settings.keystore.title"_k;
    props.message = "editor.settings.keystore.intro"_k;
    props.buttons = {{.key = "create",
                      .name = "editor.settings.keystore.create"_k,
                      .primary = true,
                      .enabled = !d.busy && d.problem.empty(),
                      .reason = d.busy ? Text("editor.settings.keystore.creating"_k) : literal_text(d.problem)},
                     {.key = "cancel",
                      .name = "editor.settings.keystore.cancel"_k,
                      .cancel = true,
                      .enabled = !d.busy,
                      .reason = "editor.settings.keystore.creating"_k}};
    DialogResult result = dialog_begin(ui, "editor/keystore", props);
    id = result.node == kNoNode ? std::string() : std::string(ui.node(result.node).id);
    KeystoreChoice choice = KeystoreChoice::None;
    KeystoreForm& f = d.form;
    const auto field = [&](const char* key, TextKey name, std::string& value, TextKey tip, const Text& placeholder,
                           bool secret) {
        FormRowProps row;
        row.name = name;
        row.tooltip = tip;
        form_row_begin(ui, key, row);
        TextFieldProps text;
        text.name = name;
        text.value = value;
        text.placeholder = placeholder;
        text.password = secret;
        text.reportsEdits = false;
        text.enabled = !d.busy;
        text.reason = "editor.settings.keystore.creating"_k;
        text.layout.grow = 1.0f;
        const TextFieldResult typed = text_field(ui, "value", text);
        nodes.emplace_back("platform:keystore-" + std::string(key), ui.child_id("value"));
        if (typed.changed || typed.committed) value = typed.value;
        if (typed.submitted) result.submit = true;
        form_row_end(ui, key, row);
    };
    field("path", "editor.settings.keystore.file"_k, f.path, "editor.settings.keystore.fileTip"_k, {}, false);
    {
        ButtonProps folder;
        folder.name = "editor.settings.keystore.folder"_k;
        folder.enabled = !d.busy;
        folder.reason = "editor.settings.keystore.creating"_k;
        folder.layout.alignSelf = Align::End;
        if (button(ui, "folder", folder).clicked) choice = KeystoreChoice::Folder;
        nodes.emplace_back("platform:keystore-folder", ui.child_id("folder"));
    }
    field("alias", "editor.settings.keystore.alias"_k, f.alias, "editor.settings.keystore.aliasTip"_k,
          toolui::Text("editor.settings_platform_dialogs.say.upload"_k), false);
    field("password", "editor.settings.keystore.password"_k, f.password, "editor.settings.keystore.passwordTip"_k, {},
          true);
    field("repeat", "editor.settings.keystore.repeat"_k, f.repeat, "editor.settings.keystore.repeatTip"_k, {}, true);
    field("name", "editor.settings.keystore.name"_k, f.name, "editor.settings.keystore.nameTip"_k,
          "editor.settings.keystore.namePlaceholder"_k, false);
    field("organization", "editor.settings.keystore.organization"_k, f.organization,
          "editor.settings.keystore.organizationTip"_k, "editor.settings.keystore.optional"_k, false);
    field("country", "editor.settings.keystore.country"_k, f.country, "editor.settings.keystore.countryTip"_k,
          "editor.settings.keystore.optional"_k, false);
    const auto box = [&](const char* key, TextKey name, TextKey tip, bool& value) {
        CheckboxProps check;
        check.name = name;
        check.tooltip = tip;
        check.value = value ? CheckState::On : CheckState::Off;
        check.enabled = !d.busy;
        check.reason = "editor.settings.keystore.creating"_k;
        const CheckResult ticked = checkbox(ui, key, check);
        nodes.emplace_back("platform:keystore-" + std::string(key), ui.child_id(key));
        if (ticked.changed) value = ticked.checked;
    };
    box("remember", "editor.settings.keystore.remember"_k, "editor.settings.keystore.rememberTip"_k, f.remember);
    if (d.insideProject)
        box("gitignore", "editor.settings.keystore.gitignore"_k, "editor.settings.keystore.gitignoreTip"_k,
            f.gitignore);
    sentence(ui, "keep", "editor.settings.keystore.keep"_k);
    if (!d.error.empty())
        sentence(ui, "error", literal_text(d.error));
    else if (!d.problem.empty())
        sentence(ui, "problem", literal_text(d.problem));
    else if (d.busy)
        sentence(ui, "busy", "editor.settings.keystore.creating"_k);
    dialog_end(ui, props, result);
    if (!id.empty()) {
        nodes.emplace_back("platform:keystore-create-confirm", id + "/buttons/create");
        nodes.emplace_back("platform:keystore-cancel", id + "/buttons/cancel");
    }
    if (result.chosen == "create") choice = KeystoreChoice::Create;
    if (result.chosen == "cancel") choice = KeystoreChoice::Cancel;
    return choice;
}

namespace {

// The three ways out of "this has changes that are not saved"; `names` are those of Save, Discard and Keep.
UnsavedPlatformChoice unsaved_dialog(Ui& ui, std::string_view key, const Text& title, const Text& message,
                                     const std::array<const char*, 3>& names, DialogNodes& nodes) {
    DialogProps props;
    props.title = title;
    props.message = message;
    props.buttons = {{.key = "save", .name = "editor.settings.platform.saveClose"_k, .primary = true},
                     {.key = "discard", .name = "editor.settings.platform.discard"_k, .danger = true},
                     {.key = "keep", .name = "editor.settings.platform.keepEditing"_k, .cancel = true}};
    const DialogResult result = dialog(ui, key, props);
    if (result.node != kNoNode) {
        const std::string id(ui.node(result.node).id);
        nodes.emplace_back(names[0], id + "/buttons/save");
        nodes.emplace_back(names[1], id + "/buttons/discard");
        nodes.emplace_back(names[2], id + "/buttons/keep");
    }
    if (result.chosen == "save") return UnsavedPlatformChoice::Save;
    if (result.chosen == "discard") return UnsavedPlatformChoice::Discard;
    if (result.chosen == "keep") return UnsavedPlatformChoice::Keep;
    return UnsavedPlatformChoice::None;
}

}  // namespace

UnsavedPlatformChoice declare_platform_unsaved_dialog(Ui& ui, DialogNodes& nodes) {
    return unsaved_dialog(ui, "editor/platform-unsaved", "editor.settings.platform.unsavedTitle"_k,
                          "editor.settings.platform.unsavedAsk"_k,
                          {"platform:close-save", "platform:close-discard", "platform:close-keep"}, nodes);
}

UnsavedPlatformChoice declare_ai_unsaved_dialog(Ui& ui, const std::string& pages, DialogNodes& nodes) {
    return unsaved_dialog(ui, "editor/tools-unsaved", "editor.settings.banner.closeTitle"_k,
                          Text("editor.settings.banner.closeAsk"_k, Json{{"0", pages}}),
                          {"tools:close-save", "tools:close-discard", "tools:close-keep"}, nodes);
}

}  // namespace fa::editor
