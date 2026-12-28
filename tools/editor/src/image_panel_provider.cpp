// The Image panel's two actions of the image provider (Inpaint selection, Generate layer): their buttons, the dialog
// that asks for the prompt and shows the price, and the request under way. image_provider.h does the work.
#include "fa/toolui/widgets/text.h"
#include "image_panel.h"
#include "image_panel_parts.h"

namespace fa::editor {

using namespace image_parts;
using toolui::literal_text;
using toolui::operator""_k;
using toolui::NodeDesc;
using toolui::Text;
using toolui::Ui;

void ImagePanel::provider_buttons(Ui& ui, const ImageHost& host) {
    if (!host.provider) return;
    ImageProvider& p = *host.provider;
    ImageModel& m = *host.model;
    p.refresh();
    const bool busy = p.busy();
    const auto action = [&](const char* id, const char* test, Text name, Text tip, bool inpaint,
                            const std::string& problem, bool needsSelection) {
        Text why = problem.empty() ? Text() : literal_text(problem);
        bool enabled = problem.empty();
        if (enabled && needsSelection && !m.has_selection()) {
            why = "editor.image.provider.selectFirst"_k;
            enabled = false;
        }
        if (enabled && busy) {
            why = "editor.image.provider.busy"_k;
            enabled = false;
        }
        if (!host.editable) {
            why = playing_reason();
            enabled = false;
        }
        toolui::ButtonProps props = button_of(std::move(name), std::move(tip), enabled, std::move(why));
        props.compactable = true;
        if (push(ui, nodes_, id, test, props)) {
            p.dismiss();
            p.ask(m, inpaint);
            providerOpen_ = true;
            ui.invalidate();
        }
    };
    NodeDesc d;
    d.kind = "box";
    d.layout = row_of(true);
    d.layout.paddingX.reset();
    d.layout.paddingY.reset();
    ui.open("provider", d);
    action("inpaint", "img:provider:inpaint", "editor.image.provider.inpaint"_k, "editor.image.provider.inpaintTip"_k,
           true, p.no_inpaint(), true);
    action("generate", "img:provider:generate", "editor.image.provider.generate"_k,
           "editor.image.provider.generateTip"_k, false, p.no_generate(), false);
    ui.close();
    if (p.busy()) {
        const std::string layer = p.job_layer();
        const Json args = Json::object({{"layer", layer}, {"seconds", p.seconds()}});
        const Text what = p.job_inpaint() ? layer.empty() ? Text("editor.image.provider.inpainting"_k, args)
                                                          : Text("editor.image.provider.inpaintingFor"_k, args)
                          : layer.empty() ? Text("editor.image.provider.generating"_k, args)
                                          : Text("editor.image.provider.generatingFor"_k, args);
        note(ui, "working", what);
        if (push(ui, nodes_, "cancel", "img:provider:cancel", button_of("editor.image.provider.cancel"_k)))
            p.cancel();
    } else if (!p.error().empty() && !providerOpen_) {
        track("img:provider:error", ui.child_id("error"));
        note(ui, "error", literal_text(p.error()), false);
        if (push(ui, nodes_, "dismiss", "img:provider:dismiss", button_of("editor.image.provider.dismiss"_k))) {
            p.dismiss();
            ui.invalidate();
        }
    }
}

void ImagePanel::provider_dialog(Ui& ui, const ImageHost& host) {
    if (!providerOpen_) return;
    if (!host.provider) {
        providerOpen_ = false;
        return;
    }
    ImageProvider& p = *host.provider;
    const bool ready = !p.prompt.empty() && !p.busy() && host.editable;
    toolui::DialogProps props;
    props.title = p.inpaint() ? Text("editor.image.provider.inpaintTitle"_k)
                              : Text("editor.image.provider.generateTitle"_k);
    props.message = p.inpaint() ? Text("editor.image.provider.inpaintText"_k)
                                : Text("editor.image.provider.generateText"_k);
    toolui::DialogButton go;
    go.key = "go";
    go.name = "editor.image.provider.go"_k;
    go.primary = true;
    go.enabled = ready;
    go.reason = !host.editable ? playing_reason()
                : p.busy()     ? Text("editor.image.provider.busy"_k)
                               : Text("editor.image.provider.needPrompt"_k);
    go.tooltip = "editor.image.provider.goTip"_k;
    toolui::DialogButton close;
    close.key = "close";
    close.name = "editor.image.provider.close"_k;
    close.cancel = true;
    props.buttons = {go, close};
    props.layout.width = 440.0f;
    toolui::DialogResult result = toolui::dialog_begin(ui, "provider-dialog", props);
    if (p.estimating()) {
        note(ui, "pricing", "editor.image.provider.pricing"_k);
    } else if (!p.estimate().empty()) {
        track("img:provider:estimate", ui.child_id("estimate"));
        note(ui, "estimate", literal_text(p.estimate()), false);
    } else if (!p.estimate_error().empty()) {
        track("img:provider:estimate", ui.child_id("estimate"));
        note(ui, "estimate", Text("editor.image.provider.noEstimate"_k, Json::object({{"why", p.estimate_error()}})),
             false);
    }
    {
        toolui::TextAreaProps area;
        area.name = "editor.image.provider.prompt"_k;
        area.value = p.prompt;
        area.placeholder = "editor.image.provider.promptHint"_k;
        area.rows = 3;
        track("img:provider:prompt", ui.child_id("prompt"));
        result.start = ui.child_id("prompt");
        const toolui::TextAreaResult r = toolui::text_area(ui, "prompt", area);
        if (r.changed) p.prompt = r.value;
        if (r.submitted) result.submit = true;
    }
    if (!p.error().empty()) note(ui, "failed", literal_text(p.error()), false);
    toolui::dialog_end(ui, props, result);
    track("img:provider:go", ui.child_id("provider-dialog") + "/buttons/go");
    if (result.chosen == "go") {
        p.start(*host.model);
        if (p.error().empty()) providerOpen_ = false;
        ui.invalidate();
    } else if (result.chosen == "close") {
        providerOpen_ = false;
        ui.invalidate();
    }
}

}  // namespace fa::editor
