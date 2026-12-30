#include "settings_platform_page.h"

#include "editor_strings.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <limits>
#include <optional>
#include <vector>

#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/tooling/icons.h"

namespace fa::editor {

using namespace toolui;

namespace {

constexpr float kPictureBox = 64.0f;

void open_box(Ui& ui, std::string_view key, Direction direction, bool grow) {
    NodeDesc desc;
    desc.layout.direction = direction;
    desc.layout.gap = Space::X6;
    desc.layout.minWidth = 0.0f;
    if (direction == Direction::Row) desc.layout.align = Align::Center;
    if (grow) desc.layout.grow = 1.0f;
    ui.open(key, desc);
}

struct Rows {
    SettingsForm& form;
    PlatformPage& page;
    PlatformSettings& ps;
    const SettingsProblems problems;

    Ui& ui() { return form.ui; }
    Text said(TextKey key) { return literal_text(form.ui.strings().resolve(key)); }

    void act(PlatformAct what, std::string_view arg = {}) {
        page.act = what;
        page.arg = arg;
    }

    Text error(const char* pointer) const {
        const ExportSettingsIssue* issue = problems.error_for(pointer);
        if (!issue) return {};
        return literal_text(issue->hint.empty() ? issue->message : issue->message + " " + issue->hint);
    }
    void warning(const char* pointer) {
        if (const ExportSettingsIssue* issue = problems.warning_for(pointer))
            form.warning(std::string("warn:") + pointer,
                         literal_text(issue->hint.empty() ? issue->message : issue->message + " " + issue->hint));
    }
    // Both, for a control that shows no error of its own.
    void said_of(const char* pointer) {
        if (Text bad = error(pointer); !bad.empty()) form.note(std::string("error:") + pointer, bad, true);
        warning(pointer);
    }

    bool button_of(std::string_view key, std::string mark, TextKey name, bool enabled = true,
                   const Text& tooltip = {}) {
        ButtonProps props;
        props.name = name;
        props.enabled = enabled;
        props.tooltip = tooltip;
        return form.button(key, std::move(mark), props);
    }

    // The placeholder is an example of what is written (shown as it is) or a sentence of the editor's.
    void text(std::string_view row, std::string& value, const char* example, const char* pointer) {
        said_text(row, value, literal_text(example), pointer);
    }
    void said_text(std::string_view row, std::string& value, Text placeholder, const char* pointer) {
        form.text(row, "platform:field:" + std::string(row), value, std::move(placeholder), error(pointer));
        warning(pointer);
    }
    Text build_placeholder() const {
        if (ps.info.version.empty()) return "editor.settings_platform.say.theGamesVersion"_k;
        return Text("editor.settings_platform.say.versionIsTheGames"_k, Json{{"version", ps.info.version}});
    }

    void icon(std::string_view row, const char* id, std::string& path, const std::string& fallback, int recommended,
              const char* pointer, TextKey emptyNote);
    // The same widgets without their row, for a row that holds more than one.
    void icon_control(const char* id, std::string& path, const std::string& fallback, int recommended,
                      const char* pointer, TextKey emptyNote);
    void colour_control(std::string_view row, const char* mark, std::string& value);
    // `pointer`: the list's own, "<pointer>/<n>" the error of an item.
    void list(std::string_view row, const char* id, std::vector<std::string>& items,
              const std::vector<SettingsChoice>& presets, TextKey add, const char* pointer);
    void choice(std::string_view row, const char* mark, const std::vector<SettingsChoice>& choices, std::string& value,
                const char* pointer);
    void whole(std::string_view row, const char* mark, int& value, const char* pointer);
    void colour(std::string_view row, const char* mark, std::string& value);
    void setup(std::string_view platform) {
        if (page.setup) page.setup(form, platform);
    }

    void notices();
    void general();
    void windows();
    void macos();
    void linux_page();
    void android();
    void this_computer();
    void ios();
};

void Rows::icon_control(const char* id, std::string& path, const std::string& fallback, int recommended,
                        const char* pointer, TextKey emptyNote) {
    const std::string own = clean_project_path(path);
    const std::string shown = own.empty() ? clean_project_path(fallback) : own;
    static const IconViews::View nothing{};
    const IconViews::View& view = page.icon && !shown.empty() ? page.icon(shown, recommended) : nothing;
    Ui& u = ui();
    open_box(u, "icon", Direction::Column, true);
    open_box(u, "line", Direction::Row, false);
    PictureProps picture;
    picture.name = shown.empty() ? Text("editor.settings.platform.noImage"_k) : literal_text(shown);
    picture.view = view.view;
    picture.size = view.view ? view.size : Vec2{1.0f, 1.0f};
    picture.layout.width = picture.layout.height = kPictureBox;
    picture.layout.shrink = 0.0f;
    toolui::picture(u, "picture", picture);
    open_box(u, "side", Direction::Column, true);
    TextFieldProps field;
    field.name = "editor.settings.platform.path"_k;
    field.value = path;
    field.placeholder = toolui::Text("editor.settings_platform.say.assetsIconPng"_k);
    field.error = error(pointer);
    const TextFieldResult typed = text_field(u, "path", field);
    form.mark("platform:path:" + std::string(id), "path");
    if ((typed.changed || typed.committed) && typed.value != path) path = typed.value;
    open_box(u, "buttons", Direction::Row, false);
    if (button_of("choose", "platform:choose:" + std::string(id), "editor.settings.platform.choose"_k, true,
                  "editor.settings.platform.chooseTip"_k))
        act(PlatformAct::ChooseIcon, id);
    if (button_of("clear", "platform:clear:" + std::string(id), "editor.settings.platform.clear"_k, !path.empty()))
        path.clear();
    u.close();  // buttons
    u.close();  // side
    u.close();  // line
    if (own.empty()) {
        if (!shown.empty())
            form.note("fallback", literal_text(std::string(u.strings().resolve("editor.settings.platform.usesGame"_k)) +
                                               " (" + shown + ")."));
        else
            form.note("empty", emptyNote);
    }
    if (!shown.empty()) {
        if (!view.known) {
            form.note("reading", "editor.settings.platform.reading"_k);
        } else {
            if (view.check.loaded) {
                const std::string side = std::to_string(view.check.size);
                form.note("size",
                          toolui::Text("editor.settings_platform.say.xPx"_k, Json{{"side", side}, {"side2", side}}));
            }
            if (!view.check.error.empty())
                form.note("unreadable",
                          own.empty() ? two_sentences("editor.settings.platform.gameIconBad"_k, view.check.error)
                                      : view.check.error,
                          true);
            for (std::size_t i = 0; i < view.check.warnings.size(); ++i)
                form.warning("check:" + std::to_string(i), view.check.warnings[i]);
        }
    }
    warning(pointer);
    u.close();  // icon
}
void Rows::icon(std::string_view row, const char* id, std::string& path, const std::string& fallback, int recommended,
                const char* pointer, TextKey emptyNote) {
    form.row(row, [&] { icon_control(id, path, fallback, recommended, pointer, emptyNote); });
}

// Nothing but spaces: Save drops such an item of a list.
bool blank_text(const std::string& text) {
    return std::all_of(text.begin(), text.end(), [](unsigned char c) { return std::isspace(c) != 0; });
}

void Rows::list(std::string_view row, const char* id, std::vector<std::string>& items,
                const std::vector<SettingsChoice>& presets, TextKey add, const char* pointer) {
    form.row(row, [&] {
        Ui& u = ui();
        open_box(u, "list", Direction::Column, true);
        std::optional<std::size_t> gone;
        const SettingsRow* known = settings_row(row);
        std::size_t kept = 0;  // the items before this one that Save keeps: their numbers are the ones of the errors
        for (std::size_t i = 0; i < items.size(); ++i) {
            const std::string key = "item:" + std::to_string(i);
            open_box(u, key, Direction::Row, false);
            TextFieldProps field;
            field.name = known ? Text(known->name) : Text(add);
            field.value = items[i];
            field.layout.grow = 1.0f;
            if (!blank_text(items[i])) field.error = error((pointer + ("/" + std::to_string(kept++))).c_str());
            const TextFieldResult typed = text_field(u, "text", field);
            form.mark("platform:item:" + std::string(id) + ":" + std::to_string(i), "text");
            if ((typed.changed || typed.committed) && typed.value != items[i]) items[i] = typed.value;
            if (button_of("remove", "platform:remove:" + std::string(id) + ":" + std::to_string(i),
                          "editor.settings.platform.remove"_k))
                gone = i;
            u.close();
        }
        MenuButtonProps menu;
        menu.name = add;
        for (const SettingsChoice& c : presets) {
            if (std::find(items.begin(), items.end(), c.value) != items.end()) continue;
            menus::Item item;
            item.key = c.value;
            item.label = u.strings().resolve(c.label);
            item.searchAlso = u.strings().resolve_english(c.label);
            item.tooltip = u.strings().resolve(c.note);
            menu.items.push_back(std::move(item));
        }
        menus::Item other;
        other.key = "other";
        other.label = u.strings().resolve("editor.settings.platform.another"_k);
        menu.items.push_back(std::move(other));
        menu.layout.alignSelf = Align::Start;
        const MenuResult chosen = menu_button(u, "add", menu);
        form.mark("platform:add:" + std::string(id), "add");
        if (!chosen.chosen.empty()) {
            items.push_back(chosen.chosen == "other" ? std::string() : chosen.chosen);
            u.invalidate();
        }
        if (gone) {
            items.erase(items.begin() + static_cast<std::ptrdiff_t>(*gone));
            u.invalidate();
        }
        u.close();
    });
}

void Rows::choice(std::string_view row, const char* mark, const std::vector<SettingsChoice>& choices,
                  std::string& value, const char* pointer) {
    std::vector<DropOption> options;
    options.reserve(choices.size() + 1);
    bool known = false;
    for (const SettingsChoice& c : choices) {
        DropOption option;
        option.key = c.value;
        option.name = c.label;
        option.tooltip = c.note;
        options.push_back(std::move(option));
        known = known || value == c.value;
    }
    if (!known && !value.empty()) options.push_back({.key = value, .name = literal_text(value)});
    form.choice(row, mark, options, value);
    said_of(pointer);
}

void Rows::whole(std::string_view row, const char* mark, int& value, const char* pointer) {
    NumberFieldProps props;
    props.step = 1.0;
    props.decimals = 0;
    double typed = value;
    if (form.number(row, mark, typed, props) && std::isfinite(typed))
        value = static_cast<int>(std::clamp(std::round(typed), static_cast<double>(std::numeric_limits<int>::min()),
                                            static_cast<double>(std::numeric_limits<int>::max())));
    said_of(pointer);
}

void Rows::colour_control(std::string_view row, const char* mark, std::string& value) {
    ColorFieldProps props;
    const SettingsRow* known = settings_row(row);
    if (known) {
        props.name = known->name;
        props.tooltip = known->doc;
    }
    props.value = icon_color_from_hex(value, Color::white());
    props.alpha = false;
    props.layout.grow = 1.0f;
    const ColorFieldResult chosen = color_field(ui(), "colour", props);
    form.mark(mark, "colour");
    if (chosen.changed) value = rgb_hex(chosen.value.r, chosen.value.g, chosen.value.b);
}

void Rows::colour(std::string_view row, const char* mark, std::string& value) {
    form.row(row, [&] { colour_control(row, mark, value); });
}

void Rows::notices() {
    if (!ps.fileError.empty()) form.note("fileError", ps.fileError, true);
    if (!ps.parseErrors.empty()) {
        std::string what = std::string(ui().strings().resolve("editor.settings.platform.hasProblems"_k)) + " (" +
                           std::to_string(ps.parseErrors.size()) + "). " +
                           std::string(ui().strings().resolve("editor.settings.platform.fixFile"_k));
        for (const ExportSettingsIssue& e : ps.parseErrors) what += "\n- " + e.to_string();
        form.note("parseErrors", literal_text(what), true);
    }
    for (std::size_t i = 0; i < ps.parseWarnings.size(); ++i)
        form.warning("parseWarning:" + std::to_string(i), literal_text(ps.parseWarnings[i].to_string()));
    if (!ps.machineError.empty()) form.note("machineError", literal_text(ps.machineError), true);
    if (page.view.diskChanged) {
        form.warning("disk", "editor.settings.platform.disk"_k);
        open_box(ui(), "diskButtons", Direction::Row, false);
        if (button_of("reload", "platform:disk-reload", "editor.settings.platform.reload"_k)) act(PlatformAct::Reload);
        if (button_of("keep", "platform:disk-keep", "editor.settings.platform.keep"_k)) {
            page.view.diskChanged = false;
            ui().invalidate();
        }
        ui().close();
    }
}

void Rows::general() {
    form.note("intro", "editor.settings.platform.general"_k);
    icon("general.icon", "icon", ps.project.icon, {}, kRecommendedIconSize, "/icon",
         "editor.settings.platform.noIcon"_k);
    std::string own;
    const auto add = [&](const std::string& path, const char* name) {
        if (clean_project_path(path).empty()) return;
        own += own.empty() ? name : std::string(", ") + name;
    };
    add(ps.project.windows.icon, "Windows");
    add(ps.project.macos.icon, "macOS");
    add(ps.project.linux.icon, "Linux");
    add(ps.project.android.icon, "Android");
    add(ps.project.ios.icon, "iOS");
    if (!own.empty())
        form.note("own", literal_text(std::string(ui().strings().resolve("editor.settings.platform.ownIcons"_k)) + " " +
                                      own + "."));

    form.heading("h:game", "editor.settings.platform.game"_k);
    const auto line = [&](std::string_view row, const std::string& value) {
        form.shown(row, literal_text(value.empty() ? "-" : value));
    };
    line("general.name", ps.info.name);
    line("general.id", ps.info.id);
    line("general.version", ps.info.version);
    line("general.orientation", ps.info.orientation);
    line("general.resolution",
         ps.info.width > 0 ? std::to_string(ps.info.width) + " x " + std::to_string(ps.info.height) : std::string());
    form.note("readOnly", "editor.settings.platform.readOnly"_k);

    form.heading("h:computer", "editor.settings.group.computer"_k);
    form.row("general.setup", [&] {
        if (button_of("open", "setup:open-general", "editor.settings.platform.openSetup"_k, true,
                      "editor.settings.platform.openSetupTip"_k))
            act(PlatformAct::OpenSetup);
    });
}

void Rows::windows() {
    WindowsExportSettings& w = ps.project.windows;
    form.note("intro", "editor.settings.platform.windows"_k);
    icon("windows.icon", "windows-icon", w.icon, ps.project.icon, kRecommendedIconSize, "/export/windows/icon",
         "editor.settings.platform.noIconExe"_k);
    setup("windows");
    form.heading("h:store", "editor.settings.platform.store"_k);
    form.note("store", "editor.settings.platform.storeNote"_k);
    choice("windows.format", "platform:windows-format", windows_formats(), w.format, "/export/windows/format");
    WindowsMsixSettings& m = w.msix;
    text("windows.identityName", m.identityName, "12345MyStudio.MyGame", "/export/windows/msix/identityName");
    text("windows.publisher", m.publisher, "CN=0123ABCD-4567-89EF-0123-456789ABCDEF", "/export/windows/msix/publisher");
    said_text("windows.publisherDisplayName", m.publisherDisplayName, "editor.settings_platform.say.exampleStudio"_k,
              "/export/windows/msix/publisherDisplayName");
    text("windows.displayName", m.displayName, "", "/export/windows/msix/displayName");
    text("windows.description", m.description, "", "/export/windows/msix/description");
    text("windows.backgroundColor", m.backgroundColor, "transparent", "/export/windows/msix/backgroundColor");
    text("windows.version", m.version, "1.2.3.0", "/export/windows/msix/version");
    text("windows.minVersion", m.minVersion, "10.0.17763.0", "/export/windows/msix/minVersion");
    if (w.format == "msix" && (m.identityName.empty() || m.publisher.empty() || m.publisherDisplayName.empty()))
        form.warning("identity", "editor.settings.platform.identity"_k);
}

void Rows::macos() {
    MacosExportSettings& m = ps.project.macos;
    form.note("intro", "editor.settings.platform.macos"_k);
    icon("macos.icon", "macos-icon", m.icon, ps.project.icon, kRecommendedIconSize, "/export/macos/icon",
         "editor.settings.platform.noIconApp"_k);
    form.row("macos.category", [&] {
        Ui& u = ui();
        open_box(u, "category", Direction::Column, true);
        const std::string value = m.category.empty() ? "public.app-category.games" : m.category;
        std::vector<DropOption> options;
        bool known = false;
        for (const SettingsChoice& c : mac_game_categories()) {
            options.push_back({.key = c.value, .name = c.label});
            known = known || value == c.value;
        }
        if (!known) options.push_back({.key = value, .name = "editor.settings.platform.other"_k});
        DropDownProps drop;
        drop.name = "editor.settings.platform.category"_k;
        drop.options = options;
        drop.value = value;
        const DropDownResult chosen = drop_down(u, "choice", drop);
        form.mark("platform:category", "choice");
        if (chosen.changed && !chosen.value.empty() && chosen.value != value) m.category = chosen.value;
        TextFieldProps field;
        field.name = "editor.settings.platform.categoryId"_k;
        field.value = m.category;
        field.placeholder = toolui::Text("editor.settings_platform.say.publicAppCategoryGames"_k);
        field.error = error("/export/macos/category");
        const TextFieldResult typed = text_field(u, "text", field);
        form.mark("platform:field:macos.category", "text");
        if ((typed.changed || typed.committed) && typed.value != m.category) m.category = typed.value;
        warning("/export/macos/category");
        u.close();
    });
    text("macos.minimumSystemVersion", m.minimumSystemVersion, "11.0", "/export/macos/minimumSystemVersion");
    said_text("macos.copyright", m.copyright, "editor.settings_platform.say.exampleCopyright"_k,
              "/export/macos/copyright");
    said_text("macos.buildNumber", m.buildNumber, build_placeholder(), "/export/macos/buildNumber");
    setup("macos");
}

void Rows::linux_page() {
    LinuxExportSettings& l = ps.project.linux;
    form.note("intro", "editor.settings.platform.linux"_k);
    icon("linux.icon", "linux-icon", l.icon, ps.project.icon, kRecommendedIconSize, "/export/linux/icon",
         "editor.settings.platform.noIconBuild"_k);
    list("linux.categories", "linux-categories", l.categories, linux_game_categories(),
         "editor.settings.platform.addCategory"_k, "/export/linux/categories");
    said_of("/export/linux/categories");
    setup("linux");
}

const std::vector<SettingsChoice>& android_permissions() {
    static const std::vector<SettingsChoice> known = {
        {"android.permission.INTERNET", toolui::literal_text("INTERNET"),
         toolui::Text("editor.platform_settings.say.openNetworkConnections"_k)},
        {"android.permission.ACCESS_NETWORK_STATE", toolui::literal_text("ACCESS_NETWORK_STATE"),
         toolui::Text("editor.platform_settings.say.knowWhetherThePhoneIsOnline"_k)},
        {"android.permission.VIBRATE", toolui::literal_text("VIBRATE"),
         toolui::Text("editor.platform_settings.say.vibrateThePhone"_k)},
        {"android.permission.WAKE_LOCK", toolui::literal_text("WAKE_LOCK"),
         toolui::Text("editor.platform_settings.say.keepTheScreenAwake"_k)},
    };
    return known;
}

void Rows::android() {
    AndroidExportSettings& a = ps.project.android;
    form.note("intro", "editor.settings.platform.android"_k);
    form.heading("h:build", "editor.settings.platform.build"_k);
    choice("android.format", "platform:android-format", android_formats(), a.format, "/export/android/format");
    form.note("needs",
              a.format == "gradle" ? "editor.settings.platform.noJdkNeeded"_k : "editor.settings.platform.jdkNeeded"_k);
    // Phones are "": a drop-down takes it as nothing chosen, so it stands as "phones" here.
    std::string headset = a.headset.empty() ? "phones" : a.headset;
    std::vector<SettingsChoice> headsets = android_headsets_choices();
    for (SettingsChoice& c : headsets)
        if (c.value[0] == '\0') c.value = "phones";
    const std::string before = headset;
    choice("android.headset", "platform:android-headset", headsets, headset, "/export/android/headset");
    if (headset != before) a.headset = headset == "phones" ? std::string() : headset;
    whole("android.versionCode", "platform:version-code", a.versionCode, "/export/android/versionCode");
    form.note("versionCode", a.versionCode == 0
                                 ? toolui::Text("editor.settings_platform.say.codeFromVersion"_k,
                                                Json{{"version", ps.info.version}, {"code", ps.derived_version_code()}})
                                 : toolui::Text("editor.settings_platform.say.versionWouldGive"_k,
                                                Json{{"version", ps.info.version},
                                                     {"code", android_version_code_from(ps.info.version)}}));
    whole("android.minSdk", "platform:min-sdk", a.minSdk, "/export/android/minSdk");
    whole("android.targetSdk", "platform:target-sdk", a.targetSdk, "/export/android/targetSdk");
    list("android.permissions", "permissions", a.permissions, android_permissions(),
         "editor.settings.platform.addPermission"_k, "/export/android/permissions");
    said_of("/export/android/permissions");

    form.heading("h:icons", "editor.settings.platform.icons"_k);
    icon("android.icon", "android-icon", a.icon, ps.project.icon, kRecommendedIconSize, "/export/android/icon",
         "editor.settings.platform.noIconAndroid"_k);
    icon("android.foreground", "android-foreground", a.adaptiveIcon.foreground, {}, 432,
         "/export/android/adaptiveIcon/foreground", "editor.settings.platform.noForeground"_k);
    std::string& bg = a.adaptiveIcon.background;
    const int mode = page.view.backgroundMode >= 0 ? page.view.backgroundMode : (bg.empty() || bg[0] == '#' ? 0 : 1);
    form.row("android.background", [&] {
        open_box(ui(), "background", Direction::Column, true);
        const std::vector<DropOption> options = {{.key = "color", .name = "editor.settings.platform.color"_k},
                                                 {.key = "image", .name = "editor.settings.platform.image"_k}};
        DropDownProps drop;
        drop.name = "editor.settings.platform.backgroundKind"_k;
        drop.options = options;
        drop.value = mode == 0 ? "color" : "image";
        const DropDownResult chosen = drop_down(ui(), "mode", drop);
        form.mark("platform:background-mode", "mode");
        if (chosen.changed && chosen.value != drop.value) {
            page.view.backgroundMode = chosen.value == "color" ? 0 : 1;
            bg = chosen.value == "color" ? "#FFFFFF" : "";
            ui().invalidate();
        }
        if (mode == 0)
            colour_control("android.background", "platform:background-color", bg);
        else
            icon_control("android-background", bg, {}, 432, "/export/android/adaptiveIcon/background",
                         "editor.settings.platform.noBackground"_k);
        ui().close();  // background
    });
    if (mode == 0) said_of("/export/android/adaptiveIcon/background");
    icon("android.monochrome", "android-monochrome", a.adaptiveIcon.monochrome, {}, 432,
         "/export/android/adaptiveIcon/monochrome", "editor.settings.platform.noMonochrome"_k);

    form.heading("h:signing", "editor.settings.platform.signing"_k);
    AndroidSigningSettings& sg = a.signing;
    form.row("android.keystore", [&] {
        Ui& u = ui();
        open_box(u, "keystore", Direction::Column, true);
        TextFieldProps field;
        field.name = "editor.settings.platform.keystore"_k;
        field.value = sg.keystore;
        field.placeholder = toolui::Text("editor.settings_platform.say.keysUploadKeystore"_k);
        field.error = error("/export/android/signing/keystore");
        const TextFieldResult typed = text_field(u, "path", field);
        form.mark("platform:field:android.keystore", "path");
        if ((typed.changed || typed.committed) && typed.value != sg.keystore) sg.keystore = typed.value;
        open_box(u, "buttons", Direction::Row, false);
        if (button_of("choose", "platform:keystore-choose", "editor.settings.platform.choose"_k))
            act(PlatformAct::ChooseKeystore);
        if (button_of("create", "platform:keystore-create", "editor.settings.platform.createKeystore"_k, true,
                      "editor.settings.platform.createKeystoreTip"_k))
            act(PlatformAct::CreateKeystore);
        u.close();
        warning("/export/android/signing/keystore");
        if (!clean_project_path(sg.keystore).empty()) {
            if (ps.keystore_seen())
                form.note("found", toolui::Text("editor.settings_platform.say.keystoreFound"_k,
                                                Json{{"keystorePath", ps.keystore_path()}}));
            else
                form.warning("missing", toolui::Text("editor.settings_platform.say.noFileAtYetChoose"_k,
                                                     Json{{"keystorePath", ps.keystore_path()}}));
        }
        u.close();
    });
    text("android.alias", sg.alias, "upload", "/export/android/signing/alias");
    form.row("android.passwords", [&] {
        const SecretStatus ks = ps.keystore_password_status(), ky = ps.key_password_status();
        open_box(ui(), "passwords", Direction::Column, true);
        const auto say = [&](const char* key, toolui::TextKey name, const SecretStatus& status) {
            const toolui::Text line("editor.settings_platform.say.secretLine"_k,
                                    Json{{"what", toolui::Text(name)}, {"state", status.text}});
            if (status.set)
                form.note(key, line);
            else
                form.warning(key, line);
        };
        say("store", "editor.settings_platform.say.keystorePassword"_k, ks);
        say("key", "editor.settings_platform.say.keyPassword"_k, ky);
        ui().close();
    });
    form.note("release", "editor.settings.platform.release"_k);
    this_computer();
}

void Rows::this_computer() {
    MachineExportConfig& m = ps.machine;
    form.heading("h:machine", "editor.settings.group.computer"_k);
    form.note("machine", toolui::Text("editor.settings_platform.say.notPartOfTheGame"_k,
                                      Json{{"machinePath", ps.machine_path()}}));
    // The marks of the two folders are written whole: a rule of agent_ui_person.cpp names each.
    const auto folder = [&](std::string_view row, const char* id, const char* fieldMark, const char* clearMark,
                            std::string& value, PlatformAct choose) {
        form.row(row, [&] {
            Ui& u = ui();
            open_box(u, "folder", Direction::Column, true);
            TextFieldProps field;
            field.name = settings_row(row) ? Text(settings_row(row)->name) : Text();
            field.value = value;
            field.placeholder = "editor.settings.platform.autoDetect"_k;
            const TextFieldResult typed = text_field(u, "path", field);
            form.mark(fieldMark, "path");
            if ((typed.changed || typed.committed) && typed.value != value) value = typed.value;
            open_box(u, "buttons", Direction::Row, false);
            if (button_of("choose", "platform:choose:" + std::string(id), "editor.settings.platform.choose"_k))
                act(choose);
            if (button_of("clear", clearMark, "editor.settings.platform.clear"_k, !value.empty(),
                          "editor.settings.platform.clearFolderTip"_k))
                value.clear();
            u.close();
            u.close();
        });
    };
    folder("android.jdk", "jdk", "platform:field:android.jdk", "platform:clear:jdk", m.androidJdk,
           PlatformAct::ChooseJdk);
    folder("android.sdk", "sdk", "platform:field:android.sdk", "platform:clear:sdk", m.androidSdk,
           PlatformAct::ChooseSdk);
    form.row("android.found", [&] {
        Ui& u = ui();
        open_box(u, "found", Direction::Column, true);
        if (const AndroidToolchain* tc = page.toolchain) {
            if (!tc->jdk.empty())
                form.note("jdk",
                          toolui::Text("editor.settings_platform.say.jdk"_k,
                                       Json{{"jdkMajor", tc->jdkMajor}, {"jdk", tc->jdk}, {"jdkFrom", tc->jdkFrom}}));
            if (!tc->sdk.empty())
                form.note("sdk", toolui::Text("editor.settings_platform.say.androidSdk"_k,
                                              Json{{"sdk", tc->sdk}, {"sdkFrom", tc->sdkFrom}}));
            for (std::size_t i = 0; i < tc->problems.size(); ++i)
                form.note("problem:" + std::to_string(i), literal_text(tc->problems[i]), true);
            for (std::size_t i = 0; i < tc->warnings.size(); ++i)
                form.warning("toolWarning:" + std::to_string(i), literal_text(tc->warnings[i]));
            if (tc->ok() && tc->warnings.empty()) form.note("ready", "editor.settings.platform.ready"_k);
        } else {
            form.note("looking", "editor.settings.platform.looking"_k);
        }
        if (button_of("again", "platform:toolchain-refresh", "editor.settings.platform.checkAgain"_k,
                      page.toolchain != nullptr, "editor.settings.platform.checkAgainTip"_k))
            act(PlatformAct::ToolchainRefresh);
        u.close();
    });
    setup("android");
    {
        form.tip(Text("editor.settings_platform.say.keepsPasswords"_k, Json{{"path", ps.machine_path()}}));
        form.toggle("android.remember", "platform:remember", ps.rememberPasswords);
    }
    const auto password = [&](std::string_view row, const char* mark, const char* clearMark, std::string& value,
                              TextKey empty) {
        form.row(row, [&] {
            Ui& u = ui();
            open_box(u, "password", Direction::Row, true);
            TextFieldProps field;
            field.name = settings_row(row) ? Text(settings_row(row)->name) : Text();
            field.placeholder = value.empty() ? Text(empty) : Text("editor.settings.platform.saved"_k);
            field.enabled = ps.rememberPasswords;
            field.reason = "editor.settings.platform.rememberFirst"_k;
            field.layout.grow = 1.0f;
            form.secret("value", mark, std::move(field), value);
            if (button_of("clear", clearMark, "editor.settings.platform.clear"_k,
                          ps.rememberPasswords && !value.empty()))
                value.clear();
            u.close();
        });
    };
    password("android.storePassword", "platform:keystore-store-password", "platform:keystore-store-clear",
             m.androidKeystorePassword, "editor.settings.platform.notSet"_k);
    password("android.keyPassword", "platform:keystore-key-password", "platform:keystore-key-clear",
             m.androidKeyPassword, "editor.settings.platform.notSetOptional"_k);
    for (std::size_t i = 0; i < m.warnings.size(); ++i)
        form.warning("machineWarning:" + std::to_string(i), literal_text(m.warnings[i]));
}

void Rows::ios() {
    IosExportSettings& s = ps.project.ios;
    form.note("intro", "editor.settings.platform.ios"_k);
    icon("ios.icon", "ios-icon", s.icon, ps.project.icon, kRecommendedIconSize, "/export/ios/icon",
         "editor.settings.platform.noIconIos"_k);
    colour("ios.iconBackground", "platform:ios-background", s.iconBackground);
    said_of("/export/ios/iconBackground");
    said_text("ios.teamId", s.teamId,
              Text("editor.settings_platform.say.exampleTeamId"_k, Json{{"variable", "FA_IOS_DEVELOPMENT_TEAM"}}),
              "/export/ios/teamId");
    said_text("ios.buildNumber", s.buildNumber, build_placeholder(), "/export/ios/buildNumber");
    setup("ios");
}

}  // namespace

std::string_view settings_row_of(std::string_view pointer) {
    if (pointer == "/icon") return "general.icon";  // the project's, beside the "export" key
    if (!pointer.starts_with("/export/")) return {};
    pointer.remove_prefix(8);
    std::vector<std::string_view> parts;
    while (!pointer.empty()) {
        const std::size_t end = pointer.find('/');
        parts.push_back(pointer.substr(0, end));
        pointer.remove_prefix(end == std::string_view::npos ? pointer.size() : end + 1);
    }
    // "<platform>/.../<key>[/<item>]"
    if (parts.size() > 1 &&
        std::all_of(parts.back().begin(), parts.back().end(), [](char c) { return c >= '0' && c <= '9'; }))
        parts.pop_back();
    if (parts.size() < 2) return {};
    const std::string id = std::string(parts.front()) + "." + std::string(parts.back());
    const SettingsRow* row = settings_row(id);
    return row ? row->id : std::string_view();
}

std::string* platform_icon_path(ProjectExportSettings& project, std::string_view id) {
    if (id == "icon") return &project.icon;
    if (id == "windows-icon") return &project.windows.icon;
    if (id == "macos-icon") return &project.macos.icon;
    if (id == "linux-icon") return &project.linux.icon;
    if (id == "ios-icon") return &project.ios.icon;
    if (id == "android-icon") return &project.android.icon;
    if (id == "android-foreground") return &project.android.adaptiveIcon.foreground;
    if (id == "android-background") return &project.android.adaptiveIcon.background;
    if (id == "android-monochrome") return &project.android.adaptiveIcon.monochrome;
    return nullptr;
}

void declare_platform_page(SettingsForm& form, std::string_view id, PlatformPage& page) {
    if (!page.settings.loaded()) {
        form.note("noProject", "editor.settings.platform.noProject"_k);
        return;
    }
    Rows rows{form, page, page.settings, page.settings.validate()};
    rows.notices();
    if (id == "general") rows.general();
    if (id == "windows") rows.windows();
    if (id == "macos") rows.macos();
    if (id == "linux") rows.linux_page();
    if (id == "android") rows.android();
    if (id == "ios") rows.ios();
}

void declare_platform_footer(SettingsForm& form, PlatformPage& page) {
    PlatformSettings& ps = page.settings;
    if (!ps.loaded()) return;
    Ui& ui = form.ui;
    const bool dirty = ps.dirty();
    const SettingsProblems problems = ps.validate();
    const std::size_t bad = problems.errors.size();
    if (!page.view.message.empty())
        form.note("status", literal_text(page.view.message), true);
    else if (!bad)
        form.note("status", dirty ? "editor.settings.platform.unsaved"_k : "editor.settings.platform.saved_all"_k);
    // What keeps Save off is always said here, wherever its line is: the first of them, and the way to it.
    std::string_view row;
    if (bad) {
        const ExportSettingsIssue& first = problems.errors.front();
        row = settings_row_of(first.pointer);
        const std::string where =
            row.empty() ? first.pointer : std::string(ui.strings().resolve(settings_row(row)->name));
        form.note("toFix",
                  toolui::Text("editor.settings.platform.fieldsToFix"_k,
                               Json{{"count", bad}, {"where", where}, {"message", first.message}}),
                  true);
    }
    open_box(ui, "buttons", Direction::Row, false);
    if (bad && !row.empty()) {
        ButtonProps fix;
        fix.name = "editor.settings.platform.showError"_k;
        if (form.button("show", "platform:show-error", fix)) {
            page.act = PlatformAct::ShowError;
            page.arg = row;
        }
    }
    ButtonProps save;
    save.name = "editor.settings.platform.save"_k;
    save.style = ButtonStyle::Primary;
    save.enabled = dirty && bad == 0;
    save.tooltip = "editor.settings.platform.saveTip"_k;
    if (form.button("save", "platform:save", save)) {
        page.act = PlatformAct::Save;
    }
    ButtonProps revert;
    revert.name = "editor.settings.platform.revert"_k;
    revert.enabled = dirty;
    revert.tooltip = "editor.settings.platform.revertTip"_k;
    if (form.button("revert", "platform:revert", revert)) page.act = PlatformAct::Revert;
    ButtonProps close;
    close.name = "editor.settings.platform.close"_k;
    if (form.button("close", "platform:close", close)) page.act = PlatformAct::Close;
    ui.close();
}

}  // namespace fa::editor
