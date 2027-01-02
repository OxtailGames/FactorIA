#include "fa/scene/components.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <mutex>

#include "fa/core/det_math.h"
#include "fa/core/reflect.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/networked.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/card_cut.h"
#include "fa/scene/component_features.h"
#include "fa/scene/postprocess.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/follow_camera.h"
#include "fa/scene/footprints.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_junction.h"
#include "fa/scene/thrust.h"
#include "fa/scene/hover.h"
#include "fa/scene/tracks.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/water.h"
#include "fa/scene/spline_mesh.h"
#include "fa/scene/voxel_grid.h"
#include "fa/scene/weather.h"
#include "fa/scene/virtual_keyboard.h"
#include "fa/scene/world_canvas.h"
#include "fa/scene/xr_interaction.h"
#include "fa/scene/real_world.h"
#include "fa/scene/xr_origin.h"

namespace fa {

namespace {

// UiBox.tooltip, the same on every widget kind.
constexpr const char* kTooltipDoc =
    "The hint that shows next to the pointer after it rests on the widget for `ui.tooltipDelay` seconds (0.5 by "
    "default) and goes "
    "away when the pointer moves, a button is pressed or another widget is reached. null (default) = none. A string is "
    "one "
    "line of text, or a localization key (docs/LOCALIZATION.md: a string that is a key of the current language is "
    "replaced by its "
    "translation, anything else is shown as written). An object {\"title\": text, \"lines\": [text or {\"text\", "
    "\"color\"}], "
    "\"args\": {...}} has a title and body lines; every text may be a key, `args` fills the {placeholders} of the "
    "keys, and the "
    "tooltip follows a language change while it shows. A widget without a tooltip of its own uses its parent Panel's, "
    "so one on a "
    "Panel covers its children. It is styled by the `ui.tooltip` section of factoria.json, placed beside the pointer "
    "and kept on "
    "the screen, and off while the last input was a touch (unless `ui.tooltipOnTouch` is true). A script that returns "
    "the "
    "text when it shows registers it with ui.setTooltip(entity, () => content) instead. docs/MENUS.md, \"Tooltips\".";

// UiBox.draggable, the same on every widget kind.
constexpr const char* kDraggableDoc =
    "Lets the player drag the widget with the mouse, a finger or a gamepad cursor (ui.setPointer). null or false "
    "(default) = not "
    "draggable; true = draggable with the default slop; an object {\"payload\": any JSON, \"slop\": pixels} sets what "
    "the drag "
    "carries (default null) and how far the pointer must move after the press before the drag starts (default 6, 0 to "
    "100). A "
    "press that is released before the slop is a normal click. When the drag starts the widget is no longer pressed, "
    "the click "
    "the release would make is swallowed, a tooltip hides, and ui.on(\"dragStart\" | \"dragOver\" | \"drop\" | "
    "\"dragCancel\") "
    "report it with the widget as source; a press on a child that is not draggable itself drags the nearest draggable "
    "ancestor. "
    "Slider and TextField keep their own pointer handling and ignore it. docs/MENUS.md, \"Drag and drop\".";

// Custom materials on the renderers that are not meshes (MeshRenderer has its own, longer text): `material` names a
// *.material.json and `materialParams` overrides its params, with the same meaning as MeshRenderer.materialParams.
std::string material_params_doc(const char* sharing) {
    return std::string(
               "Per-entity overrides of the material's params and textures, an object keyed by the name declared in "
               "the material file: numbers for float params, arrays for vectors and colors ([r, g, b, a]), "
               "project-relative paths for textures. Example: {\"glow\": [1, 0.2, 0, 1], \"mask\": "
               "\"textures/leaf.png\"}. Unnamed params keep the material's defaults. Same meaning as "
               "MeshRenderer.materialParams. ") +
           sharing;
}

std::string material_params_doc_2d(const char* extra = "") {
    return material_params_doc(
        (std::string("Entities that share the same material and the same params are still drawn in one batch. A param "
                     "the material declares with \"instanced\": true is sent with each quad, so entities that differ "
                     "only in it stay in one batch; any other param that differs draws in a separate batch. ") +
         extra)
            .c_str());
}

// M74: the doc of `lightLayers` on a lit visual (Sprite, Shape2D, Tilemap).
std::string light_layers_doc_2d(const char* what) {
    return std::string("Bit mask (a whole number, -1 = every bit) of the light layers this ") + what +
           " is lit by: it receives a Light2D when the two masks share a bit (Light2D.lightLayers). Layers 0..31 are "
           "the bits of the number (1 = layer 0, 2 = layer 1, 4 = layer 2 ...). Default 1 (layer 0 only): lights "
           "default to every layer, so a scene that sets no layers is lit as before. Use it to keep a light from "
           "reaching a foreground, an interior or a UI.";
}

std::string material_doc_2d(const char* type, const char* what) {
    return std::string("Project-relative path of a custom material, a *.material.json file of kind \"sprite\" (e.g. "
                       "\"materials/wave.material.json\"), or \"\" (default) for the built-in look. The material's "
                       "fragment() snippet replaces the fragment colour of ") +
           what + " (it receives the colour the " + type +
           " would have drawn, texture times `color`, so it can tint, dissolve, outline or distort it) and its "
           "optional vertex() snippet moves the vertices. The material declares its params, textures and blend. "
           "`material.info` lists them and `shader.compile` compiles the snippets and reports errors with "
           "file:line; a material that does not compile draws magenta and logs why. Guide with worked examples: "
           "docs/SHADERS.md (`factoria docs read shaders`).";
}

std::string sky_material_doc() {
    return "Project-relative path of a custom material of kind \"sky\" (a *.material.json), or \"\" (default) for the "
           "skyColor / horizonColor gradient. The material's sky() snippet receives the view direction, the direction "
           "of the sun (the scene's directional light of slot 0), the time and the colour the gradient would have "
           "drawn, so it can replace or tint it; it draws the background of a perspective camera, opaque. The "
           "reflections and the ambient light of the meshes keep following skyColor and horizonColor. `material.info` "
           "lists the material's params and `shader.compile` compiles it and reports errors with file:line; a "
           "material that does not compile (or is not of kind \"sky\") shows the gradient and logs why. Guide: "
           "docs/SHADERS.md (`factoria docs read shaders`, \"Sky materials\").";
}

std::string sky_material_params_doc() {
    return "Values for the params and textures of skyMaterial, an object keyed by the name declared in the material "
           "file: numbers for float params, arrays for vectors and colors ([r, g, b, a]), project-relative paths for "
           "textures. Example: {\"horizonGlow\": [1, 0.4, 0.1, 1], \"stars\": \"textures/stars.png\"}. Unnamed params "
           "keep the material's defaults. Ignored while skyMaterial is empty. The editor's Scene settings show "
           "one control per param of the material.";
}

// The fields every UI widget shares (UiBox), registered once for each kind so their documentation exists in one place.
template <class T>
TypeBuilder<T>& ui_box_fields(TypeBuilder<T>& b) {
    return b
        .field("size", static_cast<Vec2 T::*>(&UiBox::size),
               "Size [w, h] in UI units: design pixels, drawn `ui.scale` times as big (the interface scale; 1 by "
               "default). The default depends on the kind (Button 240 x 56, Toggle 240 x 40, Slider "
               "320 x 40, TextField 320 x 48, Panel and ScrollList 320 x 240, TouchStick 200 x 200, TouchButton 96 x "
               "96, Captions 960 x 180, Video 640 x 360, Chart 480 x 200, CameraView 320 x 240). A Panel "
               "with fit = true recomputes it every frame (within its minSize and maxSize).")
        .field(
            "pivot", static_cast<Vec2 T::*>(&UiBox::pivot),
            "Which point of the widget sits on the position: [0.5, 0.5] = its centre (default), [0, 1] = top-left "
            "corner, "
            "[1, 0] = bottom-right. Same meaning as Shape2D.pivot in screen space: +Y is down on screen but pivot [0, "
            "1] "
            "is still the visual top-left. So the pivot counts Y UP while `anchor` counts Y DOWN: anchor [0.5, 1] with "
            "pivot [0.5, 0] puts "
            "the widget's bottom edge on the bottom of the screen, and with pivot [0.5, 1] it hangs below the screen "
            "(docs/MENUS.md, \"Anchors and pivots\"). Layout does not care about the pivot of its children. It is also "
            "the "
            "point the Transform's rotation.z (degrees, clockwise on screen) and scale.x / .y turn and scale the "
            "widget around: drawing, hovering, clicking, dragging, the TextField caret and navigation follow the "
            "turned rectangle, and a scale also changes the room a parent's layout gives it (since 0.30.0).")
        .field(
            "anchor", static_cast<Vec2 T::*>(&UiBox::anchor),
            "Screen point the position is relative to, as a fraction of the screen: [0, 0] top-left (default), [1, 0] "
            "top-right, [0.5, 0.5] centre. Anchor [0.5, 0.5] with position [0, 0] centres the widget on any aspect "
            "ratio. "
            "The interface scale (`ui.scale`) never moves the anchor point: a widget anchored to a corner stays in it. "
            "The anchor of the widget itself is used, not its parent's: children of a Panel normally keep anchor [0, "
            "0] "
            "and are placed by the Panel's layout.")
        .field("safeArea", static_cast<bool T::*>(&UiBox::safeArea),
               "Screen space only. true: the anchor names a point of the SAFE area, the screen minus the notch, "
               "rounded corners and system bars of a phone (screen.safeArea in scripts), instead of the whole "
               "screen: anchor [0, 0] is the top-left corner of the safe area, [1, 1] its bottom-right. Keeps "
               "HUD and buttons out of the notch. On a screen without cutouts (desktop, most tablets) it changes "
               "nothing. Default false (true on TouchStick and TouchButton).")
        .field(
            "layer", static_cast<std::int32_t T::*>(&UiBox::layer),
            "Draw order of the background; higher is on top. Defaults to 200, above HUD Text (layer 100). The label "
            "draws at "
            "layer + 1 and the focus ring at layer + 2. Pointer hit-testing follows the same order: the highest layer, "
            "then the latest entity, under the pointer is the hovered widget.")
        .field("color", static_cast<Color T::*>(&UiBox::color),
               "Background colour, multiplied with `texture` when there is one. Hovered widgets are brightened, "
               "pressed ones "
               "darkened, non-interactable ones drawn at half alpha. Accepts [r,g,b,a], \"#rrggbb\" or a name.")
        .asset_field(
            "texture", static_cast<std::string T::*>(&UiBox::texture), "texture",
            "Optional background image (project path), drawn as a 9-slice (see `slice`) with nearest-neighbour "
            "sampling, so pixel art stays crisp. Empty draws a solid rectangle of `color`. A picture made at run time "
            "(`render.captureTexture`, `render.textureFromPNG`) works here too: use its `id` (\"runtime:3\"; "
            "docs/SCRIPTING.md, \"Render\"). So does the live picture of a camera: \"target:<name>\" for the Camera "
            "whose `renderTarget` is that name (docs/RENDERING.md, \"Render targets\").")
        .field("slice", static_cast<Vec4 T::*>(&UiBox::slice),
               "9-slice borders in TEXTURE pixels [left, top, right, bottom]. The four corners are drawn unscaled (1 "
               "texture "
               "pixel = 1 design pixel), the edges stretch along one axis and the centre along both, so one small "
               "image gives "
               "panels of any size. [0, 0, 0, 0] (default) stretches the whole image. When the widget is smaller than "
               "left + right (or top + bottom) the borders shrink proportionally.")
        .asset_field(
            "material", static_cast<std::string T::*>(&UiBox::material), "material",
            material_doc_2d("widget",
                            "the widget's background quads and nothing else: its `texture` drawn as a 9-slice, or the "
                            "solid `color` rectangle. The label of a Button, Toggle or TextField, the Button icon, "
                            "the Slider knob and fill, the Toggle mark, the TextField caret, the focus ring, the "
                            "bars and lines of a Chart, the picture of a Video or CameraView, the Captions text, "
                            "and the disc or knob of a TouchStick or TouchButton (its background only when it has "
                            "a `texture`) stay on the built-in shader, and so does a tooltip")
                .c_str())
        .field("materialParams", static_cast<Json T::*>(&UiBox::materialParams),
               material_params_doc_2d("They apply to the widget's background only (its 9-slice texture or solid color "
                                      "rectangle, the same quads as `material`), not to its text, icons or the "
                                      "picture of a Chart, Video or CameraView.")
                   .c_str())
        .field("tooltip", static_cast<Json T::*>(&UiBox::tooltip), kTooltipDoc)
        .field("draggable", static_cast<Json T::*>(&UiBox::draggable), kDraggableDoc)
        .field("mirror", static_cast<bool T::*>(&UiBox::mirror),
               "true (default): in a right-to-left language the widget is mirrored when `ui.mirrorRtl` is on (it is, "
               "by default, "
               "when i18n.direction is rtl): its anchor.x, pivot.x and position.x flip, so it sits where its mirror "
               "image about "
               "the middle of the screen would, with the same size; a Toggle's box is at the right of its label, a "
               "Slider fills "
               "from its right end, a Button's icon changes side, and a Panel with direction auto runs its rows right "
               "to left. "
               "Text, Sprite and Shape2D below the widget are mirrored with it. false: the widget (and everything "
               "below it) stays "
               "where it is written, for what is not text-like: a map, a joystick, a clock face. A CameraView changes "
               "side with the layout but its picture is never mirrored. Does nothing in a left-to-right "
               "language or with ui.mirrorRtl off (docs/LOCALIZATION.md, \"Right-to-left text\").");
}

// maxTextScale of Text and of the UI widgets.
constexpr const char* kMaxTextScaleDoc =
    "> 0: the player's text size (ui.textScale) stops growing this text at this scale, so a heading or a round button "
    "label "
    "does not outgrow its place: 1.3 means it is drawn at most 1.3 times its fontSize however big the option is. It "
    "only "
    "limits growth: at a text size below the cap it is drawn at the player's size. 0 (default) = no cap. Measuring "
    "(autoSize, layout, ui.measureText, ui.rectOf) and drawing use the same capped size.";

// markup and bold of Text, Button, Toggle, Slider and TouchButton.
constexpr const char* kMarkupDoc =
    "true: the text reads tags: [b]bold[/b], [i]italic[/i] (the italic face of the font: factoria.json text.fonts "
    "\"italic\", or the built-in family's own, e.g. builtin:serif), [c:good]coloured[/c] (a name of factoria.json "
    "text.colors, a built-in colour name or "
    "#rrggbb) and [icon:fish] (a picture of text.icons, drawn inline as tall as the line); [[ is a literal [. "
    "Wrapping, "
    "alignment, maxWidth, autoShrink and ui.measureText all work on the visible characters, so the tags take no room. "
    "A tag the "
    "engine does not know is shown as written, `factoria validate` and ui.markupProblems(text) report it. false "
    "(default): the "
    "string is drawn as it is, so a [ in it is only a [. A run colour replaces the colour of the text and keeps its "
    "opacity. "
    "Docs: docs/TEXT.md, \"Rich text\".";
constexpr const char* kBoldDoc =
    "true: the whole text is bold. It uses the bold face the project gives the font (factoria.json text.fonts); a font "
    "with none "
    "is emboldened by the engine, and `factoria validate` suggests adding one. builtin:serif, builtin:hand and "
    "builtin:display bring real bold or italic faces of their own. [b] in markup does the same for a part of the "
    "text. false (default): regular weight.";

constexpr const char* kTextDirectionDoc = "Base direction of the paragraphs (Unicode bidi). auto (default): the first "
                                          "strong letter decides, except that a Text with a "
                                          "localization key (`key`) takes the language's direction (i18n.direction), "
                                          "so a Hebrew line that starts with a key name or a "
                                          "{placeholder} filled with Latin text is still a right-to-left line, with no "
                                          "U+200F mark in the string. ltr / rtl: the "
                                          "paragraph runs that way whatever its first letter is. The direction also "
                                          "says which edge `align: start` is (rtl: the right "
                                          "one); the glyphs of a line keep their reading order whatever the alignment. "
                                          "Widget labels with a `key` follow the language "
                                          "the same way.";

constexpr const char* kWordBreakDoc = "Where a wrapped line (maxWidth > 0) may end inside a run of letters with no "
                                      "space. auto (default): Korean keeps its words "
                                      "(Hangul lines end at spaces only, as Korean is written for screens), Chinese "
                                      "and Japanese break between any two characters "
                                      "(kinsoku keeps closing punctuation off the start of a line). normal: Hangul "
                                      "also breaks between syllables. keepAll: Hangul, "
                                      "Chinese and Japanese all break at spaces only; a run longer than maxWidth then "
                                      "overflows the box instead of splitting. "
                                      "No effect without maxWidth.";

// autoShrink and minFontSize of Text, Button, Toggle, Slider and TouchButton.
constexpr const char* kAutoShrinkDoc =
    "true: when the text does not fit its box at the current text size (ui.textScale) and language, the font is made "
    "smaller until it does, never under `minFontSize` (so a German label in a fixed button stays inside at 200 % text, "
    "and a long translation is smaller instead of cut). It is decided every frame from the laid-out size, with no "
    "script. If it still does not fit at minFontSize it is drawn there and ui.overflowed(id) is true. false (default): "
    "the size is never reduced.";
constexpr const char* kMinFontSizeDoc =
    "autoShrink floor in design pixels, before ui.textScale (the floor is minFontSize times the player's text size, "
    "capped by maxTextScale, so the accessibility setting keeps working). Never above fontSize.";

constexpr const char* kKeyArgsDoc =
    "Values for the {placeholders} of `key`, an object of name -> string or number: {\"score\": 12} fills \"Score: "
    "{score}\" "
    "(and `count` picks the form of a plural entry). Set it once from a script (`entity.set(\"Text\", { keyArgs: { "
    "score } })` "
    "or `scene.set_component`) instead of rewriting the text every frame: the engine formats the translation with them "
    "when "
    "the text is localized, when the args change and when the language changes, so a language switch keeps them. Empty "
    "(default) = no arguments. Ignored while `key` is empty.";

// UiControl fields: the label font, colours and interaction state of Button, Toggle, Slider and TextField.
template <class T>
TypeBuilder<T>& ui_control_fields(TypeBuilder<T>& b) {
    ui_box_fields(b);
    return b
        .asset_field("font", static_cast<std::string T::*>(&UiControl::font), "font",
                     "Font of the label: project path of a .ttf, empty = the built-in font (same values as Text.font).")
        .field("key", static_cast<std::string T::*>(&UiControl::key),
               "Localization key, e.g. \"menu.play\" (docs/LOCALIZATION.md). Empty (default) = not translated. With a "
               "key, the runtime "
               "writes the translation into the widget's own text: Button.text, Toggle.label, Slider.label, or "
               "TextField.placeholder "
               "(never TextField.text, which is what the player typed). It does so when a scene or prefab loads, every "
               "frame and when the "
               "language changes, so that field is overwritten at run time while `key` is set. A key that no string "
               "table has keeps "
               "the text written in the field and logs one warning. It is a TRANSLATION key, not a hotkey: a Button "
               "has no field for a "
               "keyboard key or pad button. To press a button with one, declare an input action in factoria.json "
               "(\"input\") and "
               "read it with input.pressed in a script.")
        .field("keyArgs", static_cast<Json T::*>(&UiControl::keyArgs), kKeyArgsDoc)
        .field("fontSize", static_cast<float T::*>(&UiControl::fontSize), "Label glyph height in design pixels.")
        .range(1, 4096)
        .field("maxTextScale", static_cast<float T::*>(&UiControl::maxTextScale), kMaxTextScaleDoc)
        .range(0, 3)
        .field("textColor", static_cast<Color T::*>(&UiControl::textColor), "Label colour.")
        .field("accentColor", static_cast<Color T::*>(&UiControl::accentColor),
               "Colour of the focus ring, the slider fill and knob, the toggle check mark and the text caret.")
        .field("interactable", static_cast<bool T::*>(&UiControl::interactable),
               "false: the widget is drawn at half alpha and is never hovered, focused or clicked, so it sends no ui "
               "events. "
               "A focused widget that becomes non-interactable loses focus.")
        .field(
            "autoFocus", static_cast<bool T::*>(&UiControl::autoFocus),
            "Focus rule: nothing takes keyboard / gamepad focus by itself, except that when NOTHING is focused the "
            "first "
            "widget with autoFocus = true (reading order: top, then left) takes it. Mark the first item of each menu; "
            "HUD buttons then stay out of gamepad play (Space / A must never click a HUD button). When the focused "
            "widget "
            "disappears (inactive, destroyed, not interactable) autoFocus applies again. When every visible autoFocus "
            "widget has interactable = false (a greyed-out buy button), the first interactable widget in reading order "
            "takes the focus instead, so the gamepad is never left with nothing focused.")
        .field("focused", static_cast<bool T::*>(&UiControl::focused),
               "Runtime: true while the widget has keyboard / gamepad focus. Written by the UI every frame; move focus "
               "with "
               "ui.focus(entity).")
        .runtime_only()
        .read_only()
        .field(
            "hovered", static_cast<bool T::*>(&UiControl::hovered),
            "Runtime: the pointer (mouse or first touch) is over this widget, the top-most visible interactable one.")
        .runtime_only()
        .read_only()
        .field("pressed", static_cast<bool T::*>(&UiControl::pressed),
               "Runtime: the pointer is held down on this widget.")
        .runtime_only()
        .read_only();
}

// touchOnly of TouchStick and TouchButton.
constexpr const char* kTouchOnlyDoc =
    "true (default): drawn and listed as visible only while the last input came from a finger (input.lastDevice "
    "\"touch\"; "
    "a phone or tablet starts that way), so it hides when the player picks up a gamepad or a keyboard and comes back "
    "on "
    "the next touch. A finger landing on it always works. false: always drawn (desktop previews, screenshots, tests). "
    "To see them on a desktop without editing the scene: ui.force_touch, game.screenshot {forceTouch} or factoria run "
    "--touch.";

// autoSize of Button, Toggle and Slider.
constexpr const char* kAutoSizeDoc =
    "true: the widget is at least its design `size` and grows to fit its label at the current text size (ui.textScale) "
    "and language, re-laid out when either changes (needs no script). Width and height are set every frame, so writing "
    "`size` while this is on sets the NEW design size; turn it off to keep a size. A Button, Toggle or Slider "
    "label wraps at its `maxWidth` (and the widget grows taller); with no maxWidth the label does not wrap. autoSize "
    "makes room for the full-size label, so autoShrink only works on a widget that does not grow. false (default): the "
    "widget keeps its size and a "
    "big label sticks out of it (Button labels are clipped).";

}  // namespace

// register_builtin_components is cut into the static functions below at the boundaries of the feature blocks (M89), so a
// block a profile leaves out is one call the compiler can drop; the bodies keep their original order and layout.
static void register_core_and_2d(TypeRegistry& r) {
    // ------------------------------------------------------------- Core ---
    r.add<EntityInfo>("EntityInfo",
                      "Identity of an entity; present on every entity. In scene files these fields are the entity's "
                      "top-level keys (id, name, tags, active), not a component entry. Tags are handled by "
                      "the scene serializer.",
                      "Core")
        .field("id", &EntityInfo::id,
               "Stable unique string id within the scene (e.g. \"player\"). Used to reference the entity from "
               "Entity fields, scripts (world.find) and tools. Auto-generated (\"e1\", \"e2\"...) if omitted.")
        .field("name", &EntityInfo::name, "Display name shown in the editor and logs. Not unique.")
        .field("active", &EntityInfo::active,
               "If false the entity and all its children are skipped by rendering, physics, audio and scripts.");

    r.add<Transform>("Transform",
                     "Position, rotation and scale of an entity relative to its parent. Present on every entity. "
                     "2D uses x/y of position and the z angle of rotation; 3D units are meters.",
                     "Core")
        .field("position", &Transform::position,
               "Local position relative to the parent [x, y, z]. 2D: x right, y up, z is only used for depth ordering "
               "of 3D content. Units: world units (design pixels in 2D, meters in 3D). A child that a Panel `layout` "
               "or a ScrollList places is not moved by writing here: the engine keeps the layout's place apart (never "
               "saved), so this is your own offset from the slot, 0 = exactly in it, and entity.worldPosition is "
               "where it ends up (since 0.30.0).")
        .field("rotation", &Transform::rotation,
               "Local rotation as euler angles in DEGREES [pitch around X, yaw around Y, roll around Z], applied in "
               "the order Y, X, Z. 2D games only use the z value (counter-clockwise).")
        .field("scale", &Transform::scale, "Local scale [x, y, z]. 1 = original size; negative values mirror.");

    // ----------------------------------------------------------- Camera ---
    r.add<Camera>(
         "Camera",
         "Renders the scene to the screen. Every active camera with primary=true draws its view into its viewport "
         "(the whole screen by default), in ascending depth order: the lowest depth draws first and is \"the\" "
         "camera (camera.main; the bloom and colorFilter of the frame are those of its PostProcess). Two or more "
         "cameras with their own "
         "viewport make split-screen (two players side by side, four in quarters) or an inset (a minimap). Each camera "
         "culls, lights and sorts its own view; screen-space items (UI, HUD) are drawn once over the whole screen, "
         "after all the cameras. 3D cameras look down their local -Z axis.",
         "Camera")
        .enum_field("projection", &Camera::projection, {"orthographic", "perspective"},
                    "orthographic: flat 2D view (no perspective). perspective: 3D view with depth.")
        .field("fov", &Camera::fov, "Perspective only: vertical field of view in degrees.")
        .range(1, 179)
        .field("orthoSize", &Camera::orthoSize,
               "Orthographic only: half of the visible height in world units. 0 = use the design resolution "
               "(pixel perfect: one world unit is one design pixel).")
        .range(0, 100000)
        .field("nearPlane", &Camera::nearPlane,
               "Perspective only: distance of the near clip plane in meters. Keep it as large as possible for depth "
               "precision.")
        .range(0.001f, 100000)
        .field("farPlane", &Camera::farPlane, "Perspective only: distance of the far clip plane in meters.")
        .range(0.01f, 1000000)
        .field("clearColor", &Camera::clearColor, "Background color the camera clears to when clear is true.")
        .field("clear", &Camera::clear,
               "Clear this camera's viewport to clearColor before it draws. Set false on an overlay camera that draws "
               "on top of "
               "what an earlier camera (a lower depth) drew in the same area. The first camera in depth order clears "
               "the whole "
               "target, also the part its viewport does not cover; a camera with clear false first in depth order "
               "keeps the "
               "previous frame under it.")
        .field(
            "primary", &Camera::primary,
            "true: this camera renders (when it is active), into its viewport, in depth order with the other primary "
            "cameras. false: it does not render (an unused camera, or one a script switches on for a split screen).")
        .field("depth", &Camera::depth,
               "Draw order of the cameras: the lowest depth draws first, the highest on top where viewports overlap. "
               "The lowest "
               "is the camera that camera.main, a screen conversion without a camera and the post effects (bloom, "
               "colorFilter of a PostProcess) use. Cameras with the same depth keep the order of creation.")
        .field(
            "viewport", &Camera::viewport,
            "The part of the screen this camera draws into: [x, y, width, height], each from 0 to 1, with [0, 0] the "
            "TOP-LEFT corner and +Y down (like screen space). The fractions count the GAME TARGET (what "
            "`viewportSpace` says): "
            "not the pixels of the window, whose letterbox bars (a window with another shape than the game) are "
            "outside it. "
            "[0, 0, 1, 1] (default) is the whole screen, [0, 0, 0.5, 1] the left "
            "half, [0.5, 0, 0.5, 1] the right half, [0, 0, 0.5, 0.5] the top-left quarter, [0.7, 0.05, 0.25, 0.25] a "
            "minimap "
            "inset. x + width and y + height must not pass 1 and the size must be above 0, or the scene fails to load. "
            "The aspect ratio follows the rectangle: an orthographic camera with orthoSize 0 keeps one world unit per "
            "design pixel "
            "(it sees half the width in a half-width viewport); with an orthoSize it keeps the same visible height, so "
            "set it "
            "equal on the cameras of a split screen to give every player the same zoom. Each camera is culled and lit "
            "on its "
            "own, so a Light2D only lights the cameras it reaches. The post-processing stack of a "
            "camera (exposure, tonemap and the screen effects, outline included) runs over that camera's own "
            "rectangle; only the PostProcess bloom, bloomScreenSpace and colorFilter are applied once to the finished "
            "frame, with the "
            "settings of the lowest-depth camera that draws, and the other cameras' values of those are ignored. UI "
            "and screen-space items cover the whole screen, not one viewport. "
            "camera.screenToWorld(point, camera) and camera.at(point) tell which camera is under a screen point. "
            "To show a camera INSIDE a widget of the UI instead (an item on a stage in a menu, a map in a panel) give "
            "it a "
            "CameraView: that fits the rectangle of the widget, with the clipping, layering and mirroring of the UI, "
            "and "
            "ignores this field.")
        .enum_field(
            "viewportSpace", &Camera::viewportSpace, {"screen", "design"},
            "Which rectangle the fractions of `viewport` count. screen (default): the whole game target, that is the "
            "design "
            "resolution, or the area the Expand scale mode grows it to for a window with another shape (the letterbox "
            "bars of "
            "the Fit modes are not part of it). design: the design resolution (display.designWidth x designHeight) "
            "from the "
            "top-left corner, which is where a UI laid out from anchor [0, 0] in design pixels sits, so a viewport of "
            "[430 / 1280, 84 / 720, 400 / 1280, 360 / 720] lands on the same pixels as a 400 x 360 Panel at [430, 84] "
            "even when Expand has grown the target. The two are the same in every mode but Expand. For a rectangle "
            "that "
            "follows a widget, use a CameraView.")
        .enum_field(
            "lighting", &Camera::lighting, {"scene", "studio"},
            "What lights the 3D meshes this camera draws. scene (default): the Light entities, "
            "SceneSettings.ambientLight, "
            "the sky and environment colours and the fog of the scene. studio: a rig that follows the camera instead, "
            "whatever the scene holds and wherever the camera is: a warm key light from the upper left, a cool fill "
            "from the "
            "right, a rim light from behind, a neutral ambient and environment for reflections, no sky (the camera "
            "paints "
            "clearColor), no fog, no shadows. Scene lights do not reach the camera and a 2D lit sprite it draws is lit "
            "by "
            "the ambient alone (full brightness). Use it for an item turning on a stage in a menu (CameraView), or a "
            "portrait, that must look the same in a dark cellar and in a bright field. MeshRenderer.unlit meshes are "
            "not affected. Scale the rig with studioIntensity.")
        .field("studioIntensity", &Camera::studioIntensity,
               "Only used when lighting is studio. Multiplies the brightness of the studio rig (the three lights, the "
               "ambient and "
               "the environment): 1 (default) shows a mid-grey surface at about its own colour, 0.5 is dimmer, 2 is "
               "bright and "
               "may wash out pale colours.")
        .range(0, 8)
        .field("renderTarget", &Camera::renderTarget,
               "Makes this camera draw into a TEXTURE instead of the screen, live every frame: a name such as "
               "\"book\". The texture "
               "is the id \"target:book\" and goes wherever a texture path does: MeshRenderer.texture or normalMap (a "
               "screen on a "
               "3D model, a page of a book, a mirror), a texture parameter of a material (materialParams), "
               "Sprite.texture, "
               "Panel.texture, Button.icon. A camera with a name draws only into its texture: it is not drawn to the "
               "screen, "
               "ignores viewport, primary and clear (it always clears to clearColor, alpha included, so a transparent "
               "target "
               "composes over what is behind it) and is never camera.main nor the audio listener. It still has to be "
               "active "
               "(entity and ancestors). The target is drawn BEFORE the cameras that show it in the same frame, so "
               "there is no "
               "lag; a camera whose own view shows its target gets a missing-texture checker there and one error that "
               "says so "
               "(a render loop needs two targets: A shows B and B shows A, each one frame late). The camera draws "
               "everything in its "
               "frustum unless you give it showTags / hideTags: tag what a target shows (the root of a 2D page of "
               "Text, Sprites, "
               "Buttons as world-space entities, tag \"page_left\"), give the target camera showTags [\"page_left\"] "
               "and the "
               "camera that draws the model hideTags [\"page_left\"], so each sees only its own content wherever it is "
               "in the "
               "world. Screen-space UI (Panel, Button and the "
               "other widgets, space \"screen\" items) is not drawn into a target: use world-space Sprite, Text and "
               "Shape2D, "
               "whose Interactable components still get the pointer through the mesh (docs/RENDERING.md, \"Render "
               "targets\"). "
               "Names are unique: a second camera with the same name is not drawn, with an error. \"\" (default) = the "
               "screen. "
               "Letters, digits, '_', '-' and '.', up to 64 characters.")
        .field("renderTargetSize", &Camera::renderTargetSize,
               "Only used with renderTarget: the size of the texture in pixels, [width, height], each 1..4096 (default "
               "[1024, 1024]). "
               "The camera's aspect is this rectangle's, so an orthographic camera with orthoSize 0 sees one world "
               "unit per texture "
               "pixel and with an orthoSize it sees that half-height whatever the size. Changing it live remakes the "
               "texture; "
               "memory is about width x height x 8 bytes (4 more per pixel with antialiasing).")
        .field("showTags", &Camera::showTags,
               "Culling mask, the allow list: an array of tag names (EntityInfo \"tags\"), default [] = no "
               "restriction. When it is not "
               "empty the camera draws only the entities that have one of these tags OR have an ancestor that does, so "
               "tagging the "
               "root of a page covers its Sprites, Text, Shape2D and every other child. Applies to what the camera "
               "draws in world "
               "space, on a screen camera and on one with renderTarget alike: Sprite, Shape2D, Text, Tilemap, "
               "ParticleEmitter and "
               "MeshRenderer (a world-space item; screen-space UI and items with space \"screen\" belong to the screen "
               "and ignore "
               "it). Lights are not filtered: a Light still lights everything its camera draws. An entity the camera "
               "does not draw "
               "casts no shadow in that camera's view, takes no click through it and is not picked by it: the pointer, "
               "Interactable hit tests (also through a mesh that shows a render target) and game.click only reach what "
               "the camera "
               "draws. Combine with hideTags: an entity is drawn when it passes showTags AND is not in hideTags. "
               "`factoria validate` "
               "warns about a tag no entity carries (with a did-you-mean) and rejects a tag in both lists. Example: "
               "the camera of a "
               "page, showTags [\"page_left\"]. Assign a whole new array to change it from a script "
               "(cam.showTags = [\"page_right\"]); a tag added with entity.addTag(...) takes effect on the next frame "
               "drawn.")
        .elements("string")
        .field("hideTags", &Camera::hideTags,
               "Culling mask, the block list: an array of tag names (EntityInfo \"tags\"), default [] = nothing "
               "hidden. The camera "
               "does not draw the entities that have one of these tags or have an ancestor that does, whatever "
               "showTags says; it "
               "applies to the same things (world-space Sprite, Shape2D, Text, Tilemap, ParticleEmitter, MeshRenderer; "
               "shadows, "
               "pointer and game.click follow) and spares screen-space UI. Use it on the camera that draws a 3D model "
               "with "
               "render-target pages so it does not also see the pages' own content: hideTags [\"page_left\", "
               "\"page_right\"]. "
               "A tag in both showTags and hideTags is an error for `factoria validate`.")
        .elements("string")
        .field("areaCulling", &Camera::areaCulling,
               "Whether this camera is culled by the OcclusionArea / OcclusionPortal rooms (default true): with true a "
               "mesh in a room is drawn only when a chain of open portals the camera sees leads to it from the "
               "camera's own area. A camera that is not inside the building (outside every area, the area 0) draws "
               "none of its rooms, which is wrong for a minimap, a top-down overview or a render-target camera that "
               "shows the interior: set false there and it draws every room in its view (only the frustum, the "
               "Occluders and the depth pyramid cull it). No effect when the scene has no enabled OcclusionArea.");

    // --------------------------------------------------------------- 2D ---
    r.add<Sprite>("Sprite",
                  "Draws a textured (or solid color) quad. Use `region` to pick a frame from a sprite sheet. "
                  "Draw order: higher `layer` on top; ties sort by position.y (lower y on top), then creation order.",
                  "2D")
        .asset_field(
            "texture", &Sprite::texture, "texture",
            "Project-relative path of the image (e.g. \"assets/hero.png\"). Empty draws a solid quad of `color`. A "
            "picture made at run time (`render.captureTexture`, `render.textureFromPNG`) works here too: use its `id` "
            "(\"runtime:3\"; docs/SCRIPTING.md, \"Render\"). So does the live picture of a camera: \"target:<name>\" "
            "for the Camera whose `renderTarget` is that name (docs/RENDERING.md, \"Render targets\").")
        .field("region", &Sprite::region,
               "Source rectangle [x, y, w, h] in texture pixels with the origin at the TOP-LEFT. A zero size "
               "means the whole texture. SpriteAnimator overwrites it every simulation step.")
        .field("size", &Sprite::size,
               "Size [w, h] in world units. [0, 0] = use the region (or texture) size in pixels.")
        .field("pivot", &Sprite::pivot,
               "Anchor inside the sprite: [0, 0] bottom-left, [0.5, 0.5] center, [1, 1] top-right.")
        .field(
            "color", &Sprite::color,
            "Tint multiplied with the texture. Alpha makes it translucent. Accepts [r,g,b,a], \"#rrggbb\" or a name.")
        .field("flipX", &Sprite::flipX, "Mirror horizontally.")
        .field("flipY", &Sprite::flipY, "Mirror vertically.")
        .field(
            "layer", &Sprite::layer,
            "Draw order. Higher layers draw on top of lower ones. Backgrounds use negative layers. At the same layer "
            "and y, sprites draw before sprite stacks and stacks before shapes (so a stack is above a Sprite), then "
            "creation order within a kind.")
        .enum_field("space", &Sprite::space, {"world", "screen"},
                    "world: positioned in the game world and affected by cameras. screen: UI/HUD in design-resolution "
                    "pixels with (0,0) at the TOP-LEFT and +Y DOWN; drawn after the world.")
        .field("pixelArt", &Sprite::pixelArt,
               "true = nearest-neighbour filtering (crisp pixels), false = smooth linear filtering.")
        .enum_field(
            "blend", &Sprite::blend, {"alpha", "additive", "multiply"},
            "Compositing: alpha (normal), additive (glow, neon, fire, lasers; brightens), multiply (darkens/tints).")
        .field(
            "anchor", &Sprite::anchor,
            "Screen space only: screen point the position is relative to. [0,0] top-left (default), [1,0] top-right, "
            "[0.5,0.5] center, [1,1] bottom-right. Keeps HUD elements glued to screen edges on any aspect ratio.")
        .field("safeArea", &Sprite::safeArea,
               "Screen space only. true: the anchor names a point of the SAFE area, the screen minus the notch, "
               "rounded corners and system bars of a phone (screen.safeArea in scripts), instead of the whole "
               "screen: anchor [0, 0] is the top-left corner of the safe area, [1, 1] its bottom-right. Keeps "
               "HUD and buttons out of the notch. On a screen without cutouts (desktop, most tablets) it changes "
               "nothing. Default false.")
        .field("slice", &Sprite::slice,
               "9-slice borders in texture pixels [left, top, right, bottom], measured inside `region` (or the whole "
               "texture). With "
               "a border set the four corners are drawn at their texture size (1 texture pixel = 1 world unit), the "
               "edges stretch "
               "along one axis and the centre along both, so one small frame gives a panel, bar or platform of any "
               "`size`. "
               "[0, 0, 0, 0] (default) stretches the whole region. Borders that do not fit in `size` shrink together. "
               "Works with atlas-packed textures, flipX / flipY and a lit sprite. Screen-space UI panels use the same "
               "slicing "
               "through Panel.texture and Panel.slice.")
        .field("lit", &Sprite::lit,
               "World space only. true: the sprite is shaded by the Light2D entities of the scene plus "
               "SceneSettings.ambientLight "
               "(its colour is multiplied by ambient + the sum of the lights); false (default): drawn exactly as the "
               "texture "
               "says, whatever lights exist. How many lights shade a frame: see Light2D.")
        .asset_field(
            "normalMap", &Sprite::normalMap, "texture",
            "Lit sprites only. Tangent-space normal map: RGB = (x, y, z) mapped from 0..1 to -1..1, +x to the right "
            "and +y UP the picture (OpenGL / Unity convention), laid out exactly like `texture` and `region` (same "
            "size). "
            "It turns with the sprite's rotation and flips. Empty (default) = a flat sprite lit only by distance. "
            "Ignored unless `lit` is true and normalFrom is file.")
        .field(
            "emissive", &Sprite::emissive,
            "Light the sprite gives out, added after the lighting so it shows in a dark scene whatever the lights "
            "say. Colour components are 0..1 (HDR strength comes from emissiveIntensity); the glow feeds the bloom "
            "of the PostProcess and, with an enabled GlobalIllumination2D, lights the lit visuals around a world-space "
            "sprite (a screen-space sprite does not light the scene). Black "
            "(default) = no emission. Works on lit and unlit sprites alike; it is shaped by the sprite's own alpha. "
            "Alpha of the colour is ignored.")
        .field("emissiveIntensity", &Sprite::emissiveIntensity,
               "HDR strength of the emission: multiplies `emissive` (and the emissiveMap), 0..1000. 1 = the colour as "
               "written; above 1 goes past white and feeds the bloom. Default 1.")
        .range(0, 1000)
        .asset_field(
            "emissiveMap", &Sprite::emissiveMap, "texture",
            "Texture laid out exactly like `texture` and `region` that says where the sprite glows: its RGB is "
            "multiplied with `emissive` per pixel, so only the windows or runes of a sprite shine. Empty "
            "(default) = the whole sprite emits `emissive`, shaped by its own alpha.")
        .field("lightLayers", &Sprite::lightLayers, light_layers_doc_2d("sprite").c_str())
        .field("rimColor", &Sprite::rimColor,
               "Colour of the rim light: a bright edge on the side of the sprite that faces a Light2D, as if light "
               "wrapped around it. Alpha is ignored. Only drawn when rimIntensity is above 0 and the sprite is lit.")
        .field("rimIntensity", &Sprite::rimIntensity,
               "Strength of the rim light. 0 (default) = off. 1 = a rim as bright as the light that makes it.")
        .range(0, 16)
        .field("rimWidth", &Sprite::rimWidth,
               "Width of the rim light as a fraction of the sprite's smaller side, 0.01..1: 0.1 (default) is a thin "
               "edge, 0.5 a wide glow.")
        .range(0.01f, 1)
        .enum_field("normalFrom", &Sprite::normalFrom, {"file", "sprite", "height"},
                    "Where the normals of a lit sprite come from. file (default): the `normalMap` image, as before. "
                    "sprite: generated from the sprite's own alpha and luminance (brighter and more opaque reads as "
                    "higher), no file needed. height: generated from the grey image `heightMap`. `normalStrength` "
                    "sets the relief of a generated map; `normalMap` is ignored with sprite and height.")
        .asset_field("heightMap", &Sprite::heightMap, "texture",
                     "Grey image laid out like `texture` (white = high, black = low) that the normals are generated "
                     "from when normalFrom is height. Ignored with another normalFrom. Empty (default) = none.")
        .field("normalStrength", &Sprite::normalStrength,
               "Relief of a generated normal map (normalFrom sprite or height): 0 = flat, 1 (default) = as the image "
               "says, above 1 exaggerates it. A map is made once per image and strength; past 8 strengths of one "
               "image (an animated strength) a sprite gets the closest one already made.")
        .range(0, 16)
        .field(
            "skew", &Sprite::skew,
            "Shear in degrees [x, y] about the pivot, applied before the entity's rotation and scale: x = 20 leans the "
            "top "
            "edge to the right (an italic slant, a sign swinging in wind, a page seen at an angle), x = -20 to the "
            "left; "
            "y = 20 tilts the right edge up (a flag in a gust). Each angle is clamped to -80..80. [0, 0] (default) = "
            "no "
            "shear. Works with a deformable sprite (the shear is applied after the vertex offsets), a lit sprite and "
            "a screen-space sprite; it also shears the picking box of the editor and the entity's bounds.")
        .field("meshColumns", &Sprite::meshColumns,
               "Makes the sprite deformable: it is drawn as a grid of meshColumns x meshRows cells (so (meshColumns + "
               "1) x "
               "(meshRows + 1) vertices) that textures `region` evenly, and `vertexOffsets` moves the vertices. Needs "
               "meshRows > 0 "
               "too. 0 (default) = a plain quad. A side above 128 is clamped to 128; a grid of more than 4096 cells "
               "(columns x rows) is drawn as a plain quad and a warning is logged once per scene. A bent page, a flag "
               "or cloth is ONE entity with e.g. 16 columns x 1 row or 8 x 8. A deformable sprite "
               "ignores `slice` (9-slice). It costs one quad per cell, still in the sprite's batch: draw calls do not "
               "grow.")
        .range(0, 128)
        .field("meshRows", &Sprite::meshRows,
               "Grid cells down for a deformable sprite (see meshColumns). 0 (default) = a plain quad.")
        .range(0, 128)
        .field(
            "vertexOffsets", &Sprite::vertexOffsets,
            "Deformable sprites only (meshColumns > 0 and meshRows > 0): how far each grid vertex is moved from its "
            "place, in the sprite's local units (the size it is drawn at, before scale and rotation; +x right, +y UP). "
            "A flat array of numbers [dx0, dy0, dx1, dy1, ...] with an x and a y per vertex, row by row starting at "
            "the "
            "TOP row and going left to right: vertex (column c, row r) is at index (r * (meshColumns + 1) + c) * 2. A "
            "shorter array leaves the vertices it does not name in place; extra numbers are ignored; every element "
            "must be a number (a non-finite value counts as 0; null is not accepted, write [] for none). Stored as a "
            "float array (a script reads it as a Float32Array). Write the whole array to change it (a script sets it "
            "every frame: `e.get('Sprite').vertexOffsets = offsets`; changing one element of the array it returned "
            "does not write back). The texture is stretched with the vertices, so offsets bend the picture. [] "
            "(default) = the undeformed grid. Offsets do not change `size`, but the bounds of the entity "
            "(entity.bounds(), editor picking) cover the moved vertices.")
        .field("vertexColors", &Sprite::vertexColors,
               "Deformable sprites only (meshColumns > 0 and meshRows > 0): a colour for every grid vertex, multiplied "
               "with `color` "
               "(and Tint), blended smoothly across each cell. A flat array of numbers [r0, g0, b0, a0, r1, g1, b1, "
               "a1, ...], "
               "components 0..1, one RGBA per vertex in the order of `vertexOffsets` (row by row from the TOP row, "
               "left to right): "
               "vertex (column c, row r) starts at index (r * (meshColumns + 1) + c) * 4. The length must be exactly "
               "(meshColumns + 1) * (meshRows + 1) * 4: a scene or prefab with another length is an error naming the "
               "length it "
               "needs, and a script that writes a wrong length gets one warning and the colours are ignored. A bent "
               "page gets "
               "its light and dark along the curve with [0.6,0.6,0.6,1] at the vertices in shade and [1,1,1,1] in "
               "light. Write the "
               "whole array to change it (like vertexOffsets). [] (default) = every vertex white. Not used with "
               "SpriteSkin.")
        .asset_field("material", &Sprite::material, "material", material_doc_2d("Sprite", "the sprite's quad").c_str())
        .field("materialParams", &Sprite::materialParams, material_params_doc_2d().c_str())
        .field(
            "instances", &Sprite::instances,
            "0 (default) = the sprite draws its one quad. N > 0 = ONE draw of N quads (GPU particles, 2D crowds), "
            "whose "
            "data the material reads from compute buffers (the sprite material declares \"buffers\", and "
            "materialParams gives the id of a compute buffer for each: {\"particles\": 3}; "
            "docs/shaders/SHADERS_COMPUTE.md, \"Sprites from a compute buffer\"). The sprite's own quad (its "
            "Transform, size, pivot, texture, region and colour) is the template every instance starts from: the "
            "material's vertex() gets the instance number as fa_instance_index (0..N-1) (fragment() gets it too) and "
            "moves the corners of the quad to where that instance is (QuadVertex.world_pos, uv, color). Every buffer "
            "the material reads must hold at least N elements (otherwise the sprite is not drawn and the log says "
            "why), and N is at most 16777216: size the buffers for it. The instances are one item of the sprite's "
            "layer, drawn on top of the sprites below it and under those above, and never batched with other "
            "sprites. A sprite with instances ignores meshColumns, slice, SpriteSkin and a Parallax repeat (it is "
            "its one plain quad). Needs a sprite material with buffers, on Metal, D3D11 or OpenGL 4.3 (not GLES3, "
            "WebGL2 or macOS OpenGL); with another material, or none, instances > 0 draws nothing and logs why.")
        .range(0, kMaxMeshInstances)
        .field(
            "reactive", &Sprite::reactive,
            "-1..1: how much the temporal antialiasing and the temporal upscaler "
            "(PostProcess.temporalAAEnabled, render.upscaler \"temporal\") trust this sprite over their history, for a "
            "sprite that changes faster than its motion shows: a glowing or fading overlay, a world-space HUD element, "
            "a flash. Above 0 the sprite writes this value, times its alpha, into the reactive mask "
            "(PostProcess.temporalAAReactiveScale scales it) instead of its motion vector, so the resolve uses the "
            "current frame there. 0 = never reactive, an Additive sprite too (it then writes neither the mask nor a "
            "vector: it is resolved like the rest of the picture and may leave a trail). Any negative value (the "
            "default, "
            "-1) leaves it to the blend "
            "mode: an Additive sprite counts as 1 (a glow has no velocity and would leave a trail), any other writes "
            "its motion vector. A sprite with a material of its own is "
            "marked by its quad's shape and texture alpha, not by what the material's discard or vertex() does. "
            "Nothing changes without a temporal effect.")
        .range(-1, 1)
        .field(
            "cutBudget", &Sprite::cutBudget,
            "0 (default) = the sprite is drawn as its quad. N from 4 to 256 = the sprite is drawn as a polygon of up "
            "to N "
            "vertices cut around the opaque pixels of its picture (every pixel with alpha above 0, and a one- or "
            "two-pixel margin "
            "for the filtering), so the GPU stops shading the transparent corners of a tree, a character or a particle "
            "sprite: "
            "less overdraw, the same picture (the render debug view `overdraw` counts the fragments). 12 to 32 suits "
            "most "
            "sprites; 1 to 3 act as 4. The polygon is made once per picture, region and budget, from the picture's "
            "file (a "
            ".ktx2 or an atlas an export packed is read too), and made again when the file is reloaded; the first "
            "frame that "
            "draws the sprite reads the picture. It stays in the sprite's batch, layer and order. The sprite keeps its "
            "quad when it has flipX or flipY, a `slice` (9-slice), meshColumns / meshRows, a SpriteSkin, `instances`, "
            "a "
            "`material`, a SpriteFx on the same entity, a region that is not whole pixels inside the texture, no "
            "texture "
            "or a picture made at run time (`runtime:`, `target:`, `compute:`), when the picture has no transparent "
            "pixel "
            "to save (less than 10% of the region), or when its file cannot be read (the log says why, once). A "
            "Parallax repeat, a skew, lighting, emission and the blend modes work as with the quad. Colliders, bounds "
            "and "
            "picking still use the quad.")
        .range(0, kCardCutMaxBudget);

    r.add<SpriteStack>(
         "SpriteStack",
         "A 2D object built from slices, like the pages of a book seen from above: the picture `texture` holds "
         "`slices` equal "
         "cells (the bottom slice first) and the renderer draws each cell as one quad, every slice `spacing` world "
         "units "
         "above the one below along the screen's up axis, so a stack that turns (the entity's rotation) looks like a "
         "solid "
         "object in a top-down or three-quarter game. Needs no Sprite on the entity. Drawn in one batch and sorted by "
         "the "
         "position of its base like a Sprite (higher `layer` on top; ties sort by position.y, lower y on top). "
         "`assets.bake_stack` makes the sheet from a model or a voxel document. The same fields as a Sprite mean the "
         "same.",
         "2D")
        .asset_field(
            "texture", &SpriteStack::texture, "texture",
            "Project-relative path of the slice sheet (e.g. \"assets/crate.stack.png\"): `slices` equal cells, cell 0 "
            "= the "
            "BOTTOM slice, laid out left to right and top to bottom, `columns` cells per row. Every cell has the same "
            "size "
            "(the picture's width divided by the columns, its height divided by the rows). Empty draws solid slices of "
            "`color`.")
        .asset_field("normalMap", &SpriteStack::normalMap, "texture",
                     "Lit stacks only. Tangent-space normal map laid out exactly like `texture` (same size, same "
                     "cells): RGB = (x, y, "
                     "z) mapped from 0..1 to -1..1, +x to the right and +y UP the picture (OpenGL / Unity convention). "
                     "It turns with "
                     "the stack's rotation and flips. Empty (default) = flat slices lit only by distance. Ignored "
                     "unless `lit` is "
                     "true.")
        .field("slices", &SpriteStack::slices,
               "1..256: how many cells of the sheet are slices, counted from the bottom slice (cell 0). Default 8. The "
               "sheet has ceil(slices / columns) rows, so every slice has a cell; the last row may hold unused cells.")
        .range(1, 256)
        .field("columns", &SpriteStack::columns,
               "Cells per row of the sheet, 0..256. 0 (default) = every slice in one row (the sheet is `slices` cells "
               "wide). "
               "A sheet of 4 columns and 2 rows holds 8 slices: cells 0-3 in the top row, 4-7 in the bottom one.")
        .range(0, 256)
        .field(
            "spacing", &SpriteStack::spacing,
            "World units each slice sits above the one below, along the screen's up axis (the world's +Y, before the "
            "entity's rotation). 0 (default) = one texel of the sheet: the height of a cell's pixel in world units, so "
            "a sheet drawn at 1 texel = 1 unit stacks pixel by pixel. A negative value stacks downwards.")
        .field("size", &SpriteStack::size,
               "World size [w, h] of ONE slice (the quad of every slice). [0, 0] = the size of a cell in pixels, one "
               "pixel "
               "per world unit.")
        .field(
            "pivot", &SpriteStack::pivot,
            "Anchor inside a slice: [0, 0] bottom-left, [0.5, 0] bottom-centre (default), [1, 1] top-right. The bottom "
            "slice is placed at the entity's position by it and the others rise from there.")
        .field(
            "color", &SpriteStack::color,
            "Tint multiplied with the texture. Alpha makes the stack translucent. Accepts [r,g,b,a], \"#rrggbb\" or a "
            "name.")
        .field("flipX", &SpriteStack::flipX,
               "Mirror every slice horizontally (left to right); the stack keeps its place.")
        .field("flipY", &SpriteStack::flipY,
               "Mirror every slice vertically (top to bottom); the stack keeps its place.")
        .field("layer", &SpriteStack::layer,
               "Draw order. Higher layers draw on top of lower ones. Backgrounds use negative layers. Ties sort by the "
               "position.y of the stack's base (lower y on top), then creation order among the stacks. A stack and a "
               "Sprite of the same layer and y are ordered by kind, not by creation: the stack draws above the Sprite.")
        .field("pixelArt", &SpriteStack::pixelArt,
               "true = nearest-neighbour filtering (crisp pixels), false = smooth linear filtering.")
        .field("lit", &SpriteStack::lit,
               "true: the stack is shaded by the Light2D entities of the scene plus SceneSettings.ambientLight (its "
               "colour is "
               "multiplied by ambient + the sum of the lights), slice by slice, with the normals of `normalMap` when "
               "there "
               "is one; false (default): drawn exactly as the texture says, whatever lights exist.")
        .field("lightLayers", &SpriteStack::lightLayers, light_layers_doc_2d("stack").c_str());

    r.add<SpriteFx>(
         "SpriteFx",
         "Stackable effects of the engine's own sprite shader on the Sprite (or Tilemap) of the same "
         "entity: outer and inner outline, "
         "hit flash, shine sweep, glow, dissolve, burn, drop shadow, glitch, colour split, wave, wobble, "
         "pixelate, hue shift, palette swap, "
         "hologram, gradient fill and wind sway, all in the one pass the sprite is drawn in (no extra draw "
         "call, no render target). Every field is a plain number, vector or colour, so a clip, a tween or a "
         "script animates it; "
         "an effect is active only while its amount or width is above 0 (see each field), so a fresh "
         "component at its defaults "
         "draws exactly what the Sprite draws and costs nothing. Effects stack: set several and they "
         "compose in a fixed order "
         "(dissolve and burn change the picture, then the inner outline, the flash and the shine colour it, "
         "and the shadow, glow "
         "and outer outline are drawn under it). The values are per entity and do not split batches: 50 "
         "sprites with different "
         "effects draw in the same calls as without. Lengths are in texture pixels of the Sprite's region "
         "(1 = one pixel of its "
         "image, whatever its size on screen; a Sprite with no texture counts 1 world unit as a pixel), "
         "directions in degrees "
         "in the sprite's own axes (0 = right, 90 = up), and every colour is authored in sRGB. The outer "
         "effects (outlineWidth, "
         "glowAmount, shadowColor) are drawn in a margin the renderer adds around the sprite's quad: a "
         "Sprite with a 9-slice, a "
         "mesh grid (meshColumns), a SpriteSkin or a Tilemap has none, so there they are clipped at the "
         "quad's edge. They also "
         "work with a custom sprite material (the effects run after the material's fragment()). A Tilemap "
         "applies the effects "
         "to each tile on its own (the noise of dissolve and burn differs from tile to tile). The effects "
         "that move the picture "
         "(glitch, wave, wobble, pixelate, wind, colour split) change where the texture is read, so the "
         "outline, glow and shadow "
         "follow the moved picture, and they need room around the quad like the outer effects: the "
         "renderer widens the quad by "
         "their reach, and a Sprite with no margin (see above) clips them at its edge. Colour split, hue "
         "shift and palette swap "
         "recolour the texture before the lights and a sprite material see it; hologram and gradient colour "
         "the finished picture. "
         "The clock of the moving effects is the game time (the scene's `time`); with the game feel's "
         "reduceMotion on, glitch is off, "
         "hologram flicker and scroll stop and the wave, wobble and wind stand still (they keep their time-0 "
         "shape; the wind keeps only its windLean). "
         "Text: a SpriteFx on a Text entity (world or screen) applies to its glyphs. Every glyph is its own picture: "
         "its frame is the glyph's box in the font atlas, so an outline never reaches the next glyph, and "
         "gradient, shine, burn, wave, wobble, glitch bands and hologram lines run over each glyph, not over the "
         "line; the dissolve noise differs from glyph to glyph. Lengths are in pixels of the font atlas "
         "(about screen pixels at the Text's fontSize). The markup's own per-glyph effects (colour, offset, "
         "rotation, shake) combine with the component; hue shift does nothing to the white of a default Text "
         "and palette swap recolours the Text's colour. With an outline, glow or shadow the Text draws every glyph's "
         "layers under it first, then the glyphs, so an outline never covers the letter before it. "
         "UI: a SpriteFx on a UI entity applies to the entity's own background and image (UiBox, Panel, Button, "
         "meter back) and to its label, and on a UiMeter to the bar as one picture (outer effects need a margin, "
         "which the bar has not: they are clipped at its edge). Children do not inherit it: put the component on "
         "each entity. A Chart takes it on its background and axis labels (not the plot), a Video or CameraView on its "
         "background (not the picture), Captions on their background and lines, a TouchStick or TouchButton on its "
         "textured background and the button's label (not the disc or the knob). A Toggle's box, a Slider, a "
         "Button's icon and the focus ring ignore it, and a 9-slice background has no margin for the outer effects. "
         "The inline pictures of a rich text do not get the Text's effect.",
         "2D")
        .field("outlineWidth", &SpriteFx::outlineWidth,
               "Outer outline: width in texture pixels of a line drawn around the silhouette of the picture (where its "
               "alpha is "
               "above 0), outside it. 0 = no outline. At most 64. Needs the margin around the quad (see the "
               "component's doc).")
        .range(0, 64)
        .field("outlineColor", &SpriteFx::outlineColor,
               "Colour of the outer outline; its alpha is the outline's opacity. Accepts [r,g,b,a], \"#rrggbb\" or a "
               "name.")
        .field("innerOutlineWidth", &SpriteFx::innerOutlineWidth,
               "Inner outline: width in texture pixels of a line inside the silhouette, along its edge and along the "
               "edge of the "
               "sprite's region (a sprite whose image fills the region gets a border). 0 = none. At most 64.")
        .range(0, 64)
        .field("innerOutlineColor", &SpriteFx::innerOutlineColor,
               "Colour of the inner outline; its alpha is the line's opacity.")
        .field("flashAmount", &SpriteFx::flashAmount,
               "Hit flash: how far the colour of every pixel moves towards flashColor, 0 (none) to 1 (flat "
               "flashColor); the alpha "
               "of the picture is kept. Separate from the `flash` of the game-feel helpers, and the two stack.")
        .range(0, 1)
        .field("flashColor", &SpriteFx::flashColor, "Colour of the hit flash (its alpha is ignored).")
        .field("shineProgress", &SpriteFx::shineProgress,
               "Shine: where the bright band is on its sweep across the picture, 0 (just before the first edge) to 1 "
               "(just past "
               "the last). The shine is drawn only while this is strictly between 0 and 1, so animate it from 0 to 1 "
               "for one "
               "sweep and the value 0 (default) draws nothing.")
        .range(0, 1)
        .field("shineWidth", &SpriteFx::shineWidth,
               "Shine: width of the band as a fraction of the picture along the sweep, 0 to 1. 0 = no shine.")
        .range(0, 1)
        .field("shineAngle", &SpriteFx::shineAngle,
               "Shine: direction the band travels, in degrees in the sprite's own axes (0 = to the right, 90 = "
               "upwards); the band "
               "is perpendicular to it.")
        .field("shineColor", &SpriteFx::shineColor,
               "Shine: colour of the band; its alpha is the strength at the middle of the band (the colour moves "
               "towards it by "
               "that much).")
        .field("glowAmount", &SpriteFx::glowAmount,
               "Glow: brightness of a soft halo around the silhouette, 0 (none) to 1 (full colour at the edge). Needs "
               "the margin "
               "around the quad (see the component's doc).")
        .range(0, 1)
        .field("glowColor", &SpriteFx::glowColor, "Glow colour; its alpha multiplies the amount.")
        .field("glowRadius", &SpriteFx::glowRadius,
               "Glow: how far the halo reaches from the silhouette, in texture pixels. At most 64.")
        .range(0, 64)
        .field("dissolveAmount", &SpriteFx::dissolveAmount,
               "Dissolve: how much of the picture has disappeared, 0 (all there) to 1 (gone). The pixels vanish in the "
               "order of a "
               "fixed noise pattern that follows the sprite (the same every frame, practically the same on every "
               "machine). The outline, glow "
               "and "
               "shadow fade out with it.")
        .range(0, 1)
        .field("dissolveEdgeWidth", &SpriteFx::dissolveEdgeWidth,
               "Dissolve: width of the coloured edge that burns along the pixels about to vanish, as a share of the "
               "noise range "
               "(0 = no edge, 0.1 default, up to 1).")
        .range(0, 1)
        .field("dissolveEdgeColor", &SpriteFx::dissolveEdgeColor,
               "Dissolve: colour of that edge; its alpha is the edge's opacity.")
        .field("burnAmount", &SpriteFx::burnAmount,
               "Burn: how far the burning front has travelled across the picture along burnAngle, 0 (not started) to 1 "
               "(all "
               "burnt away). The front is ragged by a fixed noise pattern; behind it nothing is left, at it a glowing "
               "edge shows "
               "and ahead of it the picture chars. The outline, glow and shadow fade out with it.")
        .range(0, 1)
        .field("burnEdgeWidth", &SpriteFx::burnEdgeWidth,
               "Burn: width of the glowing edge as a fraction of the picture along the front (0 = no edge). The "
               "charred zone ahead "
               "of it is twice as wide.")
        .range(0, 1)
        .field(
            "burnAngle", &SpriteFx::burnAngle,
            "Burn: direction the front travels, in degrees in the sprite's own axes (90 = upwards, 0 = to the right).")
        .field("burnEdgeColor", &SpriteFx::burnEdgeColor,
               "Burn: colour of the glowing edge; its alpha is the edge's opacity.")
        .field("burnCharColor", &SpriteFx::burnCharColor,
               "Burn: colour the picture turns to ahead of the front (charred); its alpha is how strongly.")
        .field("noiseScale", &SpriteFx::noiseScale,
               "Size of one cell of the noise pattern of dissolve and burn, in texture pixels (1 = grainy, 8 = "
               "blotchy). At least "
               "0.5.")
        .range(0.5, 64)
        .field("shadowColor", &SpriteFx::shadowColor,
               "Drop shadow: colour of the silhouette copy drawn under the picture; its alpha is the shadow's opacity "
               "and 0 "
               "(default) = no shadow. Needs the margin around the quad (see the component's doc).")
        .field("shadowOffset", &SpriteFx::shadowOffset,
               "Drop shadow: [x, y] distance of the shadow from the picture in texture pixels, in the sprite's own "
               "axes (+x right, "
               "+y up), so the default [2, -2] drops it down and to the right. At most 64 on each axis.")
        .field("shadowSoftness", &SpriteFx::shadowSoftness,
               "Drop shadow: how far its edge is blurred, in texture pixels (0 = sharp). At most 16.")
        .range(0, 16)
        .field("glitchAmount", &SpriteFx::glitchAmount,
               "Glitch: the share of the horizontal bands of the picture that jump sideways at any moment, 0 (off) to "
               "1 (all of them). Which bands tear and how far is a hash of the band and of the step of the clock, so "
               "it is the same on every machine and changes glitchSpeed times a second. Off while the game feel's "
               "reduceMotion is on. Needs the margin around the quad.")
        .range(0, 1)
        .field("glitchShift", &SpriteFx::glitchShift,
               "Glitch: the farthest a band jumps, in texture pixels (to the left or to the right). At most 64.")
        .range(0, 64)
        .field("glitchBandHeight", &SpriteFx::glitchBandHeight,
               "Glitch: height of one band in texture pixels (1 = every row on its own, 16 = coarse blocks). At least "
               "1.")
        .range(1, 64)
        .field("glitchSpeed", &SpriteFx::glitchSpeed,
               "Glitch: how many times a second the pattern of torn bands changes (a step, not a slide). 0 holds the "
               "first pattern.")
        .range(0, 60)
        .field("colorSplitAmount", &SpriteFx::colorSplitAmount,
               "Colour split (chromatic aberration): the red channel of the picture is shifted this many texture "
               "pixels towards colorSplitAngle and the blue channel the same distance the other way, so edges show a "
               "red and a blue fringe. 0 = off. At most 16. Needs the margin around the quad.")
        .range(0, 16)
        .field("colorSplitAngle", &SpriteFx::colorSplitAngle,
               "Colour split: direction of the red fringe in degrees in the sprite's own axes (0 = to the right, 90 = "
               "up).")
        .field("waveAmplitude", &SpriteFx::waveAmplitude,
               "Wave: [x, y] in texture pixels. x moves each row of the picture sideways by a sine of its height (a "
               "heat haze, water ripples), y moves each column up and down by a sine of its position along the "
               "picture. [0, 0] = off. At most 64 on each axis. Needs the margin around the quad.")
        .field("waveLength", &SpriteFx::waveLength,
               "Wave: the distance of one full ripple, in texture pixels. At least 2.")
        .range(2, 256)
        .field("waveSpeed", &SpriteFx::waveSpeed,
               "Wave: how many ripples pass a point of the picture per second (negative runs the other way). Stands "
               "still while reduceMotion is on.")
        .range(-20, 20)
        .field("wobbleAmount", &SpriteFx::wobbleAmount,
               "Wobble: how much the picture squashes and stretches like jelly, as a fraction of its size (0.2 = it "
               "gets 20 % wider while 20 % lower, then the other way). 0 = off. At most 0.5. Stands still (undeformed) "
               "while reduceMotion is on. Needs the margin around the quad.")
        .range(0, 0.5)
        .field("wobbleSpeed", &SpriteFx::wobbleSpeed, "Wobble: full squash-and-stretch cycles per second.")
        .range(0, 20)
        .field("pixelateSize", &SpriteFx::pixelateSize,
               "Pixelate: the picture is read in square blocks of this many texture pixels (whole blocks from its "
               "min-uv corner of the region: the top-left of an unflipped sprite). Active above 1; 0 or 1 = off. At "
               "most 64. "
               "The fringes of colour split are read from the pixelated picture too, but they are not pixelated "
               "again: they keep their own offset.")
        .range(0, 64)
        .field("hueShift", &SpriteFx::hueShift,
               "Hue shift: turns every colour of the texture round the colour wheel by this many degrees (180 = "
               "opposite hue, grey stays grey, the average of r, g and b is kept; a channel that would turn negative "
               "is set to 0, so a saturated colour at 45 or 60 degrees loses a little). 0 = off. Applied to the "
               "texture before the lights and the sprite material.")
        .field("paletteAmount", &SpriteFx::paletteAmount,
               "Palette swap: how far the colours named in the pairs below are replaced, 0 (off) to 1 (fully). The "
               "texture's colours are compared in sRGB with the From colours of up to four pairs (paletteFrom0 -> "
               "paletteTo0 ... paletteFrom3 -> paletteTo3); every pair whose From has alpha above 0 is used. Applied "
               "to the texture before the lights and the sprite material.")
        .range(0, 1)
        .field("paletteTolerance", &SpriteFx::paletteTolerance,
               "Palette swap: how far a colour may be from a From colour and still be swapped, as the distance of the "
               "two in sRGB (0 to 1; the swap is complete up to half of it and fades out at it). At least 0.01, so an "
               "exact colour of 8-bit art always matches.")
        .range(0, 1)
        .field("paletteFrom0", &SpriteFx::paletteFrom0,
               "Palette swap, pair 0: the colour to find in the texture (sRGB). Alpha 0 (default) = this pair is "
               "unused. A pair whose To colour has alpha 0 is ignored too (it would replace nothing).")
        .field("paletteTo0", &SpriteFx::paletteTo0,
               "Palette swap, pair 0: the colour that replaces it; its alpha is how strongly (1 = fully).")
        .field("paletteFrom1", &SpriteFx::paletteFrom1, "Palette swap, pair 1: the colour to find. Alpha 0 = unused.")
        .field("paletteTo1", &SpriteFx::paletteTo1, "Palette swap, pair 1: the colour that replaces it.")
        .field("paletteFrom2", &SpriteFx::paletteFrom2, "Palette swap, pair 2: the colour to find. Alpha 0 = unused.")
        .field("paletteTo2", &SpriteFx::paletteTo2, "Palette swap, pair 2: the colour that replaces it.")
        .field("paletteFrom3", &SpriteFx::paletteFrom3, "Palette swap, pair 3: the colour to find. Alpha 0 = unused.")
        .field("paletteTo3", &SpriteFx::paletteTo3, "Palette swap, pair 3: the colour that replaces it.")
        .field("hologramAmount", &SpriteFx::hologramAmount,
               "Hologram: how far the picture turns into a projection, 0 (off) to 1 (fully): its colours become "
               "hologramColor shaded by the brightness of the picture, dark scanlines run across it, and it flickers.")
        .range(0, 1)
        .field("hologramColor", &SpriteFx::hologramColor, "Hologram: tint of the projection (alpha is ignored).")
        .field("hologramLineSize", &SpriteFx::hologramLineSize,
               "Hologram: distance between two scanlines in texture pixels (half of it is dark). At least 1.")
        .range(1, 64)
        .field("hologramFlicker", &SpriteFx::hologramFlicker,
               "Hologram: how much the brightness jumps from step to step (about 24 times a second), 0 (steady) to 1. "
               "Off while reduceMotion is on.")
        .range(0, 1)
        .field("hologramScroll", &SpriteFx::hologramScroll,
               "Hologram: how many scanline distances the lines crawl per second (negative: the other way). Stops "
               "while reduceMotion is on.")
        .range(-20, 20)
        .field("gradientAmount", &SpriteFx::gradientAmount,
               "Gradient fill: how far the colour of the picture moves towards the gradient, 0 (off) to 1 (the picture "
               "is the gradient; its alpha is kept).")
        .range(0, 1)
        .field("gradientColorA", &SpriteFx::gradientColorA,
               "Gradient fill: the colour at the start of the gradient (alpha is ignored).")
        .field("gradientColorB", &SpriteFx::gradientColorB,
               "Gradient fill: the colour at the end of the gradient (alpha is ignored).")
        .field("gradientAngle", &SpriteFx::gradientAngle,
               "Gradient fill: direction from colour A to colour B across the picture, in degrees in the sprite's own "
               "axes (90 = A at the bottom, B at the top; 0 = A on the left).")
        .field("windStrength", &SpriteFx::windStrength,
               "Wind sway: how far the top of the picture sways sideways, in texture pixels (+x to the right); the "
               "bend grows with the square of the height over the base of the picture (the bottom of the region "
               "stays put). The phase adds 0.02 of a sway per unit of x (25 units apart sway in opposite phases), so a "
               "row of plants sways as a wave. The x is the entity's origin in world units for a sprite or "
               "tilemap, the widget's rectangle in UI units for a UI widget (its label included), and the matrix "
               "of a Text component (pixel-snapped, except under a perspective camera). Whatever moves in x at v of "
               "those units a second adds 0.02 * v sways a second to windSpeed. 0 "
               "and windLean 0 = "
               "off. At most 64. Needs the margin around the quad. Under reduceMotion there is no sway at all "
               "(only windLean stays).")
        .range(-64, 64)
        .field("windSpeed", &SpriteFx::windSpeed,
               "Wind sway: sways per second. Stands still while reduceMotion is on (the sway is off, only windLean "
               "stays).")
        .range(0, 20)
        .field("windLean", &SpriteFx::windLean,
               "Wind sway: a steady lean of the top of the picture in texture pixels (+x to the right), added to the "
               "sway; it stays while reduceMotion is on.")
        .range(-64, 64)
        .field("sceneWind", &SpriteFx::sceneWind,
               "How much the scene's wind (SceneSettings.wind, x and y, with its gusts) adds to the wind sway, 0..4. 1 "
               "(default) = 0.5 texture pixels of lean towards the wind (+x with a wind blowing right) and 0.25 "
               "pixels of sway for every m/s of wind at the entity, on top of windLean and windStrength (the sum is "
               "at most 64 pixels). The sprite and tilemap of the entity only: a UI widget or a Text does not read "
               "the scene wind. Under reduceMotion the lean stays (of the steady wind, without gusts) and the sway "
               "is off. 0 = ignores the wind. With no wind in the scene nothing changes. docs/OUTDOORS.md, "
               "\"Wind\".")
        .range(0, 4);

    r.add<Tint>(
         "Tint",
         "Multiplies a colour (and an opacity) into every 2D visual of this entity and of all its children, "
         "grandchildren "
         "and so on: Sprite, Shape2D, Text (glyph colours and rich-text colours too), Tilemap, ParticleEmitter, "
         "and the screen-space UI widgets (Panel, Button, Toggle, Slider, TextField, ScrollList, the touch controls, "
         "Video, CameraView, Chart, Captions) drawn by the renderer. Put it on the root of a group to fade it "
         "out (color [1, 1, 1, 0.5]), turn it red (a damage flash), or darken a whole room, without touching each "
         "visual. "
         "The tints of an entity and all its ancestors multiply together, so nested groups compose; alpha is "
         "multiplied too (a 0.5 inside a 0.5 shows at 0.25), and a visual whose resulting opacity is 0 is not drawn. "
         "It "
         "multiplies the colours the visual already has (Sprite.color, Shape2D.color and color2 and every gradient "
         "stop, "
         "Text.color, Tilemap.color, a particle's own colour over its life, Panel.color) and does not "
         "affect 3D MeshRenderer, lights, the debug draw or the camera. Entities without a Tint ancestor cost nothing "
         "extra: "
         "the renderer only walks the parents when at least one Tint exists in the scene.",
         "2D")
        .field("color", &Tint::color,
               "RGBA multiplied into the colour of the visuals of this entity and its descendants. [1, 1, 1, 1] "
               "(default) changes "
               "nothing. Alpha is a group opacity: [1, 1, 1, 0.5] draws the group at half opacity (each visual is "
               "faded on its "
               "own, so overlapping visuals of the group still show through one another). Accepts [r,g,b,a], "
               "\"#rrggbb\" or a name.");

    r.add<Parallax>(
         "Parallax",
         "Shifts the drawing of this entity's world-space visuals (Sprite, Shape2D, Text, Tilemap) with the camera so "
         "far layers slide slower than near ones. Offset = camera position * (1 - factor) per axis: factor 1 behaves "
         "like any world object, 0 stays glued to the camera (a sky), 0.5 is half as fast (distant hills), above 1 "
         "is a foreground. With the camera at (0, 0) the entity is exactly where its Transform says. Only the "
         "drawing moves: Transform, physics and picking positions stay put, while entity.bounds() reports "
         "where it is drawn for the first camera (with several cameras, or a render target, each one draws the layer "
         "shifted for itself). With render interpolation the drawing follows the camera's blended pose, while "
         "offset and bounds() follow its real pose, so they do not depend on the frame time. Deterministic: it "
         "depends only on the camera position.",
         "2D")
        .field("factor", &Parallax::factor,
               "[x, y] fraction of the camera's movement this layer follows (0 = fixed on screen, 1 = a normal world "
               "object).")
        .field("repeatX", &Parallax::repeatX,
               "Sprite only. Tile the sprite endlessly left and right (at `repeatSize.x` spacing, or its own width) so "
               "a background "
               "strip never runs out. The copies are drawn only where the camera sees them.")
        .field("repeatY", &Parallax::repeatY, "Sprite only. Same as repeatX, up and down.")
        .field("repeatSize", &Parallax::repeatSize,
               "Distance between repeated copies in world units [x, y]. 0 = the sprite's own width / height. Use a "
               "smaller value "
               "to overlap soft edges, a larger one for gaps.")
        .field("offset", &Parallax::offset,
               "Runtime: the shift [x, y] for the first camera's real pose (written every frame, by the renderer or by "
               "the simulation when there is no renderer). With render interpolation a frame is drawn up to one "
               "fixed step away from it.")
        .runtime_only()
        .read_only();

    r.add<Connector>(
         "Connector",
         "An opening of a level piece (a door, a gap, the end of a corridor) that level.assemble joins to the opening "
         "of another piece. Put it on a child entity of the piece prefab's root: the entity's Transform is the "
         "opening's position and its rotation turns `facing`. Two connectors join when their `type` is equal, their "
         "`size` is equal within a small tolerance and their world facings are opposite; the placer turns the new "
         "piece so its connector faces the open one. Works in 2D (x right, y up; `facing` uses x and y) and in 3D. A "
         "connector with a zero facing or a size that is not above 0 is reported and ignored.",
         "2D")
        .field("type", &Connector::type,
               "The kind of opening, a free word (\"door\", \"corridor\", \"gate\"). Two connectors join only when "
               "their types are equal.")
        .field("size", &Connector::size,
               "Opening width in world units, above 0. Two connectors join only when their sizes are equal within a "
               "small tolerance, so a 2 m door never meets a 1 m corridor.")
        .field("facing", &Connector::facing,
               "The outward direction of the opening, in the entity's local space: [1, 0, 0] (default) is +X. 2D "
               "pieces use x and y (+Y is up); in 3D a piece's forward is -Z. The entity's rotation and its parents' "
               "turn it into the world facing. It must not be zero.");

    r.add<LevelPiece>(
         "LevelPiece",
         "Marks the root of a level piece prefab (a room, corridor or junction) and gives the box level.assemble "
         "rejects overlaps with. By default the box is measured from the sprites, shapes, tilemaps and meshes of the "
         "piece and its active children (piece_bounds, fa/scene/level_piece.h); a piece that mixes 2D visuals and "
         "meshes gets its z extent from the meshes only. Set autoBounds to false to give the box by hand, for doors "
         "that stick out or open sides that should not count.",
         "2D")
        .field("boundsMin", &LevelPiece::boundsMin,
               "Local corner [x, y, z] of the box with the smallest coordinates, in the root's space (scaled and "
               "turned with the root). Used only when autoBounds is false.")
        .field("boundsMax", &LevelPiece::boundsMax,
               "Local corner [x, y, z] of the box with the largest coordinates. Used only when autoBounds is false. 2D "
               "pieces use x and y.")
        .field("autoBounds", &LevelPiece::autoBounds,
               "true (default): the box is measured from the piece's visuals and meshes. false: it is boundsMin and "
               "boundsMax.")
        .field("tags", &LevelPiece::tags,
               "An array of strings, free labels of the piece (\"start\", \"boss\", \"dead-end\"). Entries that "
               "are not strings are ignored.")
        .elements("string");

    r.add<Interpolation>("Interpolation",
                         "Draws this entity at the pose BETWEEN the last two fixed simulation steps, so a 60 Hz "
                         "simulation moves smoothly on "
                         "a 120-144 Hz display (docs/RENDERING.md, \"Render interpolation\"). Only the drawing "
                         "changes: Transform, physics, "
                         "scripts, bounds and commands always see the real, latest pose; the blend is never written to "
                         "the Transform. Children "
                         "follow an interpolated parent and a Camera is viewed from its blended pose. A pose set "
                         "outside the fixed step "
                         "(a script's update, a command) or after entity.teleport() is not smeared: it is drawn where "
                         "it is. The project "
                         "default is factoria.json render.interpolation (false); add this component to opt one entity "
                         "in (\"on\") or out "
                         "(\"off\"). Nothing is blended while the game is paused or stepped.",
                         "Core")
        .enum_field(
            "mode", &Interpolation::mode, {"inherit", "on", "off"},
            "on: interpolated whatever the project says. off: never interpolated (a cursor that must follow the "
            "pointer at once, an entity a script moves every frame). inherit: what factoria.json render.interpolation "
            "says.");

    r.add<Light2D>(
         "Light2D",
         "A light for lit 2D visuals: sprites, shapes and tilemaps with `lit` true. Their colour is multiplied by "
         "SceneSettings.ambientLight plus the light of every Light2D (point: color * intensity * (1 - distance / "
         "radius)^falloff, "
         "scaled by the normal map's angle to the light when the sprite has a normalMap; directional: even light from "
         "one "
         "direction). Unlit visuals ignore lights, so existing games look the same. Point lights are added up in a "
         "light "
         "buffer the size of the picture (SceneSettings.lightScale), so a scene can have hundreds: at most 256 lights "
         "shade a frame, directional lights first, then the point lights whose radius reaches the camera view (the "
         "ones "
         "with more of their radius in view first, then the more intense ones); a light entirely off-view is left out. "
         "More than 256 in view logs one warning per scene, and renderStats().lights2d / lights2dDropped count what "
         "was "
         "kept and left out. A lit sprite or tile WITH a normal map is shaded per pixel by the first 16 of those "
         "lights "
         "(directional first), the rest only lights flat surfaces. `castShadows` lets the solid tiles of a Tilemap "
         "with "
         "occludesLight and every ShadowCaster2D cast shadows (each shadow-casting light in view gets one, up to the "
         "256 lights a frame shades), soft with `size`. "
         "The light sits at the entity's position (Transform) and ignores sorting layers (Sprite.layer): it lights "
         "every layer of the draw order. `lightLayers` chooses which Sprite, Shape2D and Tilemap it lights and which "
         "ShadowCaster2D block it, `size` softens its shadows, and `cookie` shines it through a texture.",
         "2D")
        .enum_field("type", &Light2D::type, {"point", "directional"},
                    "point: a lamp at the entity's position that fades out at `radius`. directional: sun / moon, the "
                    "same everywhere, "
                    "coming from the opposite of `direction`.")
        .field("color", &Light2D::color, "Light colour. Accepts [r,g,b,a], \"#rrggbb\" or a name (alpha is ignored).")
        .field("intensity", &Light2D::intensity,
               "Strength: multiplies color. 1 = full colour at the lamp; above 1 over-brightens.")
        .range(0, 100)
        .field("radius", &Light2D::radius,
               "Point lights: distance in world units at which the light has faded to nothing.")
        .range(0, 100000)
        .field("falloff", &Light2D::falloff,
               "Point lights: fade curve exponent. 1 = linear, 2 (default) = smooth, higher = a tight bright core.")
        .range(0.01f, 16)
        .field("height", &Light2D::height,
               "Point lights: height above the drawing plane in world units. Only matters for normal-mapped sprites: a "
               "low lamp "
               "grazes the surface and shows relief, a high one lights it flatly.")
        .range(0, 100000)
        .field("direction", &Light2D::direction,
               "Directional lights: degrees the light travels towards (0 = right, 90 = up, 270 = down).")
        .field("elevation", &Light2D::elevation,
               "Directional lights: angle above the drawing plane in degrees (90 = straight at the picture, 0 = along "
               "it).")
        .range(0, 90)
        .field(
            "castShadows", &Light2D::castShadows,
            "Point lights: true = the solid tiles of every Tilemap with occludesLight and every ShadowCaster2D block "
            "this light, so the far side of a "
            "wall stays dark. The first solid tile the light reaches is lit (its face); the tiles and floor behind it "
            "are in "
            "shadow. A light placed inside a solid tile shines out of it. Shadows follow tile edits (set_tile) on the "
            "next "
            "frame. Costs more than a plain light: see PERFORMANCE.md; every shadow-casting light in view gets a "
            "shadow (up to the 256 lights a frame shades), and the tiles and ShadowCaster2D that block it are chosen "
            "by lightLayers. Directional lights cast no shadows. Default false.")
        .field("size", &Light2D::size,
               "Point lights: radius of the light source in world units. 0 (default) = a point: shadows have hard "
               "edges. Larger = an area light: shadows get a penumbra that widens with the distance from the "
               "occluder (Tilemap occludesLight tiles and ShadowCaster2D), like a lamp bulb against a candle: about "
               "2 x size x (d - b) / b world units wide, where b is the distance from the light to the far face of the "
               "occluder (where the shadow starts) and d to the shaded point. Only matters with castShadows. Costs up "
               "to 44 shadow-row reads per pixel the "
               "light reaches instead of 2 (12 where nothing blocks it): PERFORMANCE.md, 2D lights.")
        .range(0, 100000)
        .field("lightLayers", &Light2D::lightLayers,
               "Bit mask (a whole number, -1 = every bit) of the light layers this light shines on: it lights a "
               "Sprite, Shape2D or Tilemap when their lightLayers share a bit with it, and a ShadowCaster2D blocks it "
               "only when their lightLayers share a bit. Layers 0..31 are the bits of the number (1 = layer 0, 2 = "
               "layer 1, 4 = layer 2 ...). Default -1 (all layers).")
        .asset_field("cookie", &Light2D::cookie, "texture",
                     "Texture the light shines through (a window, foliage, a gobo): its brightness multiplies the "
                     "light across the light's disc, centred on the entity. Point lights only. Empty (default) = no "
                     "cookie.")
        .field("cookieRotationDeg", &Light2D::cookieRotationDeg,
               "Degrees the cookie is turned around the light, counter-clockwise. Default 0.")
        .range(-360, 360)
        .field("cookieScale", &Light2D::cookieScale,
               "Size of the cookie as a multiple of the light's diameter (2 x radius): 1 (default) fits the "
               "cookie to the whole disc, 0.5 makes it half as big, 2 shows its middle half.")
        .range(0.01f, 100);

    r.add<ShadowCaster2D>(
         "ShadowCaster2D",
         "Makes this entity block the light of Light2D entities with castShadows, like a solid tile of a Tilemap with "
         "occludesLight does, but for a sprite, a moving character, a prop or any shape. The silhouette comes from "
         "`shape`: the sprite's own alpha, a polygon or a box, placed by the entity's Transform (position, rotation "
         "and scale). The caster does not darken itself unless selfShadow is true, and a light inside its outline is "
         "not blocked by it. Which lights it blocks is set by lightLayers. Details and costs: "
         "docs/rendering/RENDERING_2D_SHADOWS.md.",
         "2D")
        .enum_field("shape", &ShadowCaster2D::shape, {"spriteAlpha", "polygon", "box"},
                    "The silhouette that blocks light. spriteAlpha (default): the pixels of the entity's Sprite whose "
                    "alpha is above alphaThreshold (needs a Sprite). polygon: the outline in `points`. box: a "
                    "rectangle of `size` centred on the entity.")
        .field("points", &ShadowCaster2D::points,
               "polygon only: the outline as a flat array of numbers [x0, y0, x1, y1, ...] in the entity's local "
               "space (world units before the Transform's scale and rotation, +y up), at least 3 points (6 numbers) "
               "in order around the shape. The shape may be convex or concave. Default [] (blocks nothing).")
        .elements("number")
        .field("size", &ShadowCaster2D::size,
               "box only: [width, height] in world units, centred on the entity, before its scale. Both must be "
               "above 0. Default [32, 32].")
        .field("alphaThreshold", &ShadowCaster2D::alphaThreshold,
               "spriteAlpha only: pixels with alpha above this value block light, 0..1. Default 0.5; lower it to let "
               "soft edges and smoke cast a shadow.")
        .range(0, 1)
        .field("selfShadow", &ShadowCaster2D::selfShadow,
               "true: the caster is shadowed by its own silhouette, so the side facing away from a light is dark. "
               "false (default): the caster is lit as if it did not block light, which looks right for a character.")
        .field("lightLayers", &ShadowCaster2D::lightLayers,
               "Bit mask (a whole number, -1 = every bit) of the Light2D.lightLayers this caster blocks: a light "
               "whose lightLayers share no bit with it shines through. Layers 0..31 are the bits of the number (1 = "
               "layer 0, 2 = layer 1 ...). Default -1 (every light).")
        .field("enabled", &ShadowCaster2D::enabled,
               "false switches the caster off without removing the component, so it casts no shadow. Default true.");

    r.add<GlobalIllumination2D>(
         "GlobalIllumination2D",
         "Scene-wide 2D global illumination with radiance cascades: light bounces off coloured sprites, shapes and "
         "tiles, and emissive visuals (Sprite.emissive, Tilemap.emissive, Light2D discs) light the scene around them, "
         "with no baking. Off unless an entity of the scene has this component and `enabled` is true (the first one "
         "counts), so a scene without it costs nothing and draws the same pixels. It needs render targets of "
         "16-bit float colour and a memory budget: where the GPU has none, or `quality` and `range` ask for more "
         "than the platform budgets (render.supports 2dGlobalIllumination says which), the scene is drawn without it "
         "and the log tells why once. Only LIT visuals receive the light (albedo times the irradiance at their "
         "position, whatever their lightLayers); unlit visuals, 3D meshes, and pictures drawn into their own image "
         "(render targets, CameraView, editor views, camera captures) get none. Light comes from emitters and "
         "occluders inside the view plus `range`. Details, cost and limits: docs/rendering/RENDERING_2D_GI.md.",
         "2D")
        .field("enabled", &GlobalIllumination2D::enabled,
               "false switches the global illumination off without removing the component. Default true.")
        .enum_field(
            "quality", &GlobalIllumination2D::quality, {"low", "medium", "high"},
            "How finely the cascades sample the light, as counts that are the same on every machine (rays are those of "
            "cascade 0): low = 3 cascades, a probe every 4 texels, 16 rays per probe, 20 steps per ray; medium "
            "(default) = 4 cascades, a probe "
            "every 2 texels, 4 rays per probe, 28 steps; high = 5 cascades, a probe every 2 texels, 4 rays, 40 "
            "steps. A small view uses fewer cascades than that. High needs 5 cascade passes: on a phone or a "
            "browser it is over the budget and the scene is drawn without GI (use medium there). It changes the "
            "cost, not the meaning of the other fields.")
        .field("intensity", &GlobalIllumination2D::intensity,
               "Multiplies the irradiance a lit visual receives (the light it adds is albedo times irradiance times "
               "this), 0..16. 1 = the light as the cascades computed it (default), 0 = no light added.")
        .range(0, 16)
        .field(
            "bounce", &GlobalIllumination2D::bounce,
            "0..1: how much of the light that reached a surface (last frame's irradiance) it bounces back, times its "
            "colour: a red wall tints the floor next to it. 0 = only the light of emitters, no bounce; 1 = "
            "surfaces reflect all they receive times their colour. Only things that block light (ShadowCaster2D, "
            "solid Tilemap cells) bounce. Default 0.5.")
        .range(0, 1)
        .field(
            "range", &GlobalIllumination2D::range,
            "World units added around the camera's view on every side: the field of emitters and occluders covers the "
            "view plus this margin, so a lamp just off screen still lights it and a wall just off screen still "
            "shadows it; what is farther away does not exist for the GI. Larger costs more memory (the field "
            "grows with it) and over the platform's budget turns the GI off with a log line. 1..100000, default "
            "512.")
        .range(1, 100000)
        .field("resolutionScale", &GlobalIllumination2D::resolutionScale,
               "Texels of the field per screen pixel, 0.1..1: 0.5 (default) computes the field at half the screen's "
               "resolution; lower is cheaper and softer, and a thin shadow caster narrower than a texel can be missed. "
               "The field's sides are rounded up to a multiple of 32 texels and its memory is about 64 bytes a texel.")
        .range(0.1f, 1);

    r.add<Water2D>(
         "Water2D",
         "A rectangle of water: it reflects what is above its surface, refracts what is below it and waves "
         "along its top edge. The entity's Transform places the area (its centre) and the top edge of `size` is the "
         "surface (turn the entity to tilt it). The water shows the picture drawn so far in the camera: what is on "
         "lower layers shows refracted below the surface and mirrored in the reflection; what is on higher layers is "
         "drawn over it untouched. Give `material` a sprite material to replace the built-in look (docs/rendering/"
         "RENDERING_2D_WATER.md).",
         "2D")
        .field("size", &Water2D::size,
               "[width, height] of the water area in world units, before the entity's scale; both above 0. The top "
               "edge is the surface. Default [256, 128].")
        .field("tint", &Water2D::tint,
               "Colour (and opacity, the alpha) of the water body: what is seen through it is mixed with this. "
               "Default [0.2, 0.5, 0.7, 0.5].")
        .field("reflection", &Water2D::reflection,
               "0..1: how much of what is above the surface shows mirrored in the water. 0 = none, 1 = a mirror. "
               "Default 0.5.")
        .range(0, 1)
        .field("refraction", &Water2D::refraction,
               "How far what is under the water is displaced by the waves, in pixels of the picture, 0..256. 0 = no "
               "distortion. Default 4.")
        .range(0, 256)
        .field("waveAmplitude", &Water2D::waveAmplitude,
               "Height of the waves of the surface in world units, 0..1000. 0 = a still surface. Default 2.")
        .range(0, 1000)
        .field("waveLength", &Water2D::waveLength,
               "Distance between two wave crests in world units, 0.1..100000. Default 64.")
        .range(0.1f, 100000)
        .field("waveSpeed", &Water2D::waveSpeed,
               "How fast the waves travel, in wave lengths per second, -100..100 (negative = they travel left). "
               "0 = frozen. Default 1.")
        .range(-100, 100)
        .field("layer", &Water2D::layer,
               "Draw order, like Sprite.layer. The water shows (refracts and reflects) what is drawn BEFORE it, so "
               "what must be seen through it goes on a lower layer and what floats on it on a higher one. Default 10.")
        .asset_field("material", &Water2D::material, "material",
                     "Optional sprite material (*.material.json of kind \"sprite\", docs/SHADERS.md) that replaces "
                     "the built-in water look; the area is its quad. Empty (default) = the built-in water.");

    r.add<DistortionZone2D>(
         "DistortionZone2D",
         "A rectangle that bends what is drawn behind it (heat haze, a shockwave, a force field, a lens): the "
         "picture under the area is displaced by a ripple, or by the pattern of a sprite material. The entity's "
         "Transform places the centre of the area.",
         "2D")
        .field("size", &DistortionZone2D::size,
               "[width, height] of the zone in world units, before the entity's scale; both above 0. Default "
               "[128, 128].")
        .field("strength", &DistortionZone2D::strength,
               "How far the picture is displaced, 0..100 (about that many pixels at 1 for the built-in ripple, scaled "
               "by the material when there is one). 0 = no distortion. Default 1.")
        .range(0, 100)
        .field("layer", &DistortionZone2D::layer,
               "Draw order, like Sprite.layer. The zone bends what is drawn BEFORE it (lower layers); what is on a "
               "higher layer is not bent. Default 20.")
        .asset_field("material", &DistortionZone2D::material, "material",
                     "Sprite material (*.material.json of kind \"sprite\", docs/SHADERS.md) that makes the "
                     "displacement. Empty (default) = the built-in ripple.");

    r.add<SpriteAnimator>(
         "SpriteAnimator",
         "Flipbook animation over a grid sprite sheet. Requires a Sprite on the same entity; it "
         "overwrites Sprite.region every simulation step (so it advances in a run with no graphics, a replay and "
         "`factoria test`). Frames are numbered row-major from the top-left. Set `clip` to play a "
         "named clip of the texture's `sheet` entry in assets.json (grid, frames, fps, loop and pivot come from there; "
         "`assets.animate_svg`, `assets.bake_sheet`, `assets.slice_sheet` and the Aseprite import write it): a scene "
         "then "
         "names only the texture and the clip. The numeric fields override the clip when they differ from their "
         "default "
         "(columns 1, rows 1, firstFrame 0, lastFrame 0, fps 10, loop true). From a script: "
         "entity.spriteAnimator.play(name). "
         "A non-looping clip that reaches its end sends the game event `clipEnded` {id, clip}. `events` makes a frame "
         "send a game event and run game feel actions (hit-stop, shake, flash, push, spawn, sound).",
         "2D")
        .field(
            "columns", &SpriteAnimator::columns,
            "Number of columns in the sprite sheet grid. With `clip`, set it (not 1) only to override the sheet entry.")
        .range(1, 4096)
        .field("rows", &SpriteAnimator::rows, "Number of rows in the sprite sheet grid.")
        .range(1, 4096)
        .field("firstFrame", &SpriteAnimator::firstFrame, "First frame of the clip (inclusive, row-major index).")
        .field("lastFrame", &SpriteAnimator::lastFrame, "Last frame of the clip (inclusive, row-major index).")
        .field("fps", &SpriteAnimator::fps, "Playback speed in frames per second.")
        .range(0, 1000)
        .field("loop", &SpriteAnimator::loop,
               "Restart from firstFrame after lastFrame. If false the animation stops on the last frame and sends "
               "`clipEnded`. With `clip`, false overrides a looping clip; true (the default) leaves the clip's own "
               "loop. Older alias of `loopMode`: false = once, true = inherit; prefer `loopMode`.")
        .enum_field("loopMode", &SpriteAnimator::loopMode, {"inherit", "loop", "once"},
                    "Whether the animation restarts after its last frame, whatever the clip says: inherit (the "
                    "default) = the clip's own loop "
                    "flag (with no clip, the `loop` field); loop = always restart, even a clip baked as non-looping; "
                    "once = stop on the last "
                    "frame and send `clipEnded`, even a looping clip. The same sheet clip can so loop in one entity "
                    "and play once in another. "
                    "Anything but inherit wins over `loop`.")
        .field("playing", &SpriteAnimator::playing, "Set false to pause, true to play.")
        .field("clip", &SpriteAnimator::clip,
               "Name of a clip of the Sprite texture's `sheet` entry in assets.json (\"run\"); \"\" = none, the "
               "numeric fields alone. "
               "Changing it restarts the animation. A name the sheet does not have is an error that lists the clips "
               "(\"did you mean\"): "
               "`factoria validate` finds it in scenes, a script's play(name) throws it, a running game logs it once "
               "and shows the first frame.")
        .enum_field("mode", &SpriteAnimator::mode, {"forward", "reverse", "pingpong"},
                    "Order of the frames: forward (first to last), reverse (last to first) or pingpong (first to last "
                    "and back, without "
                    "repeating the end frames). A pingpong clip that does not loop stops back on the first frame.")
        .field("sheetPivot", &SpriteAnimator::sheetPivot,
               "true = the pivot recorded in the sheet entry (or the clip's own pivot) is used as Sprite.pivot while "
               "the Sprite's own pivot "
               "is the default centre [0.5, 0.5]; a Sprite that sets another pivot keeps it. The sheet stores it from "
               "the TOP-left of the "
               "frame, Sprite.pivot counts from the bottom-left, so y is flipped. false = never touch the pivot.")
        .field("events", &SpriteAnimator::events,
               "Frame events, an array of {frame, clip?, name?, data?, feel?}: every time the animation shows grid "
               "frame `frame` (the "
               "same row-major number as firstFrame and lastFrame) the game event `name` is sent with {id, clip, "
               "frame, ...data}, and "
               "the game feel actions of `feel` run (one action object or an array of them, in the form of "
               "`feel.do(action)` in scripts: "
               "shake, hitStop, flash, knockback or push, squash, spawn, sound; docs/GAME_FEEL.md, \"Effects as "
               "data\"). With `clip` "
               "(a name of the sheet's clips) the event belongs to that clip only. An event needs `name` or `feel`. A "
               "frame is "
               "shown once per pass over the clip, so a looping clip fires it once per loop, a frame that a long frame "
               "time "
               "skips still fires, and pingpong shows its middle frames twice. Example: [{\"clip\": \"attack\", "
               "\"frame\": 9, "
               "\"feel\": [{\"action\": \"hitStop\", \"duration\": 0.06}, {\"action\": \"shake\", \"amount\": 0.3}]}].")
        .elements("object")
        .field("ended", &SpriteAnimator::ended,
               "Runtime state: a non-looping clip reached its end (clipEnded was sent).")
        .runtime_only()
        .field("playedClip", &SpriteAnimator::playedClip, "Runtime state: the clip `time` counts in.")
        .runtime_only()
        .field("time", &SpriteAnimator::time, "Runtime state: seconds elapsed in the current clip.")
        .runtime_only()
        .field("frame", &SpriteAnimator::frame, "Runtime state: current frame index.")
        .runtime_only();

    r.add<Bone2D>("Bone2D",
                  "A bone of a 2D skeleton, on a plain entity of the hierarchy (docs/ANIMATION.md, \"Bones and IK\"). "
                  "The bone starts at "
                  "the entity's origin and runs `length` units along its local +X axis, so its tip is where a child "
                  "bone is usually put "
                  "(position [length, 0]). Bones nest by being children of each other; a clip, a script or IK2D poses "
                  "a bone through its "
                  "Transform (rotation.z turns it, position and scale move and stretch it). A SpriteSkin deforms a "
                  "Sprite's mesh with the "
                  "bones; the editor draws the bones of the selection, and `debug.bones()` draws them in a game.",
                  "2D")
        .field("length", &Bone2D::length,
               "How far the bone runs along the entity's local +X axis, from its origin to its tip, in local units "
               "(the entity's "
               "Transform.scale stretches it). The tip is where the weights of a SpriteSkin and the IK2D solvers "
               "measure to. 32 by default.")
        .range(0, 100000)
        .field("minAngle", &Bone2D::minAngle,
               "The lowest Transform.rotation.z (degrees, in the parent's frame) IK2D may give this bone. Only IK2D "
               "keeps a bone "
               "inside the limits: a clip or a script can pose it anywhere. With maxAngle - minAngle of 360 or more "
               "(the default "
               "-180 .. 180) the bone is free. Example: a knee that only bends one way is minAngle 0, maxAngle 150.")
        .range(-360, 360)
        .field(
            "maxAngle", &Bone2D::maxAngle,
            "The highest Transform.rotation.z (degrees, in the parent's frame) IK2D may give this bone; see minAngle.")
        .range(-360, 360);

    r.add<SpriteSkin>(
         "SpriteSkin",
         "Deforms the Sprite on the same entity with bones (docs/ANIMATION.md, \"Bones and IK\"): each vertex of the "
         "sprite's "
         "2D mesh follows up to 4 bones, so one picture bends at an elbow or a tail without cutting it in pieces. The "
         "mesh is the "
         "Sprite's meshColumns x meshRows grid, or with `outline` a grid cut to the texture's opaque pixels. The skin "
         "remembers where the bones were when it was bound (`bindPose`: the first time the engine sees it, so pose the "
         "bones at rest in the scene; write `bindPose` as [] to bind again at the current pose). A bone that moves "
         "from "
         "its bind pose drags its vertices with it; at the bind pose the sprite looks exactly as without a skin. It is "
         "deformed on the CPU into the sprite's own batch: no extra draw call and no shader. World-space sprites only. "
         "Needs Sprite.meshColumns / meshRows or `outline`; Sprite.vertexOffsets still apply (before the bones) and "
         "Sprite.skew after them.",
         "2D")
        .field(
            "bones", &SpriteSkin::bones,
            "The bones that move this sprite: an array of strings, each the id of a Bone2D entity (\"hip\") or the "
            "name of one, "
            "or a path of names (\"skeleton/arm/hand\"). A name or path is looked up under the sprite's entity, then "
            "under its "
            "parent, then under the grandparent and so on, so a character prefab can be instanced many times; an id is "
            "looked up in the whole scene. The order is the bone index of `weights` and `bindPose`. At most 64 bones. "
            "A name that finds no Bone2D is logged once, with a \"did you mean\", and that bone is left out. [] = no "
            "skin.")
        .elements("string")
        .field(
            "weights", &SpriteSkin::weights,
            "How the vertices follow the bones. \"auto\" (default): each vertex follows the nearest bones (at most 4), "
            "weighted by 1 / (distance to the bone's segment)^2 from the bind pose, so a vertex on a bone follows it "
            "alone and one "
            "between two joints blends them; it is the same every run. Or an array with one entry per grid vertex, in "
            "the "
            "order of Sprite.vertexOffsets (row by row from the TOP row, left to right; with `outline` the full grid, "
            "vertices "
            "the outline leaves out are skipped): an entry is [bone, weight, bone, weight, ...] with up to 4 pairs, "
            "`bone` an "
            "index into `bones`, weights normalised to 1; a missing or empty entry leaves the vertex where it is.")
        .field("bindPose", &SpriteSkin::bindPose,
               "Where each bone was when the skin was bound, relative to the sprite: 6 numbers [a, b, c, d, tx, ty] "
               "per bone (the "
               "bone's 2D matrix in the sprite's local space). The engine writes it the first time it sees the skin; "
               "[] binds again, at "
               "the pose the bones have then. If its length does not match `bones` it is recorded again.")
        .field("outline", &SpriteSkin::outline,
               "true: instead of Sprite.meshColumns / meshRows, the mesh is a grid of outlineDetail cells along the "
               "sprite's longer "
               "side, keeping only the cells that hold opaque pixels (alpha above 5%) of the texture's region, so a "
               "thin limb or a "
               "tail costs vertices where it is and transparent corners cost nothing. Needs the texture as an image "
               "file in "
               "the project (png, jpg, tga, bmp): a texture an export packed into an atlas, a `.ktx2` only or a "
               "picture made at run time "
               "draws the full grid instead, with one warning. Hot reload of the texture retraces it.")
        .field("outlineDetail", &SpriteSkin::outlineDetail,
               "outline only: how many cells the grid has along the sprite's longer side (the shorter side gets as "
               "many as keep the "
               "cells square). More cells follow the shape closer and deform smoother, at one quad per kept cell. 16 "
               "by default.")
        .range(2, 64);

    r.add<IK2D>("IK2D",
                "Inverse kinematics for a chain of Bone2D entities: put it on the LAST bone (the hand, the foot) and "
                "name a `target`; "
                "every fixed step, after the animators have posed the bones and before the frame is drawn, the bones "
                "from this one "
                "up through its parents are turned so the tip of this bone reaches the target entity's position, "
                "within each bone's "
                "minAngle / maxAngle. Feet on the ground, a hand on a lever, a head that looks at something "
                "(docs/ANIMATION.md, "
                "\"Bones and IK\"). The solvers are deterministic. A target out of reach leaves the chain straight, "
                "pointing at "
                "it. With several IK2D they solve in the order their components were added. IK2D rewrites the bones' "
                "rotation.z each step: the animator "
                "(or you) pose the bones before it, it adjusts them.",
                "2D")
        .field("target", &IK2D::target,
               "Id of the entity to reach: the tip of this bone (its origin plus Bone2D.length along its +X) is "
               "brought to the "
               "target's world position. Empty = the component does nothing.")
        .field("chainLength", &IK2D::chainLength,
               "ccd: how many bones turn, this one and its parents upward (each must have a Bone2D and be the parent "
               "of the one "
               "before). twoBone ignores it: it always turns this bone and its parent. 2 by default.")
        .range(1, 16)
        .enum_field(
            "bend", &IK2D::bend, {"positive", "negative"},
            "twoBone: which way the middle joint (the elbow, the knee) bends. positive = this bone's rotation.z ends "
            "up "
            "counter-clockwise (greater) from the one above it, negative = clockwise. A character facing right with a "
            "knee in front usually wants one of them; flipping the whole character (a negative Transform.scale.x) is "
            "taken into account, so the knee stays in front.")
        .field("weight", &IK2D::weight,
               "0 to 1. 1 = the chain takes the solved pose; 0 = the animated pose stays; in between blends each "
               "bone's angle "
               "the short way round. Fade it in while a foot is planted, out in the air.")
        .range(0, 1)
        .enum_field("solver", &IK2D::solver, {"twoBone", "ccd"},
                    "twoBone: an exact solution for two bones (a leg, an arm), reaches whenever the target is within "
                    "the two bones' "
                    "length and honours `bend`. ccd: Cyclic Coordinate Descent, any chain of chainLength bones (a "
                    "tail, a tentacle, "
                    "a spine); it converges in at most 24 sweeps, bends where the limits allow and ignores `bend`.")
        .field("groundMask", &IK2D::groundMask,
               "Ground snapping (planted feet as data): a bitmask of the physics layers a ray looks for the floor in; "
               "0 (the default) = off, "
               "the tip is brought to the target as it is. When set, every solve casts a ray straight down at the "
               "target's x, from "
               "`groundReach` above it to `groundReach` below it, and aims at the point it finds instead of at the "
               "target: hit height + "
               "`groundOffset` + the lift (how far the target is above its rest height, see `groundRest`). The target "
               "entity is never moved. "
               "No hit = the target is used as it is (the engine warns once when the ray has never hit anything). The "
               "ray is always "
               "vertical (world down), even for a rotated character. The colliders of the chain's character (its root: "
               "the nearest ancestor with a "
               "RigidBody2D, else the topmost ancestor, and everything under it) are ignored, so a container that "
               "holds both the character "
               "and the terrain works as long as the character has a RigidBody2D. The distance solve_ik2d and "
               "anim.check (CLI, editor, MCP) report "
               "(ik_out_of_reach) is to this grounded aim, not to the target entity. Needs the physics world: the "
               "engine's fixed step has it, a one-off solve (ik2d solve "
               "commands, the editor) does not and leaves feet alone. Example: 1 for a ground on layer 0.")
        .field("groundReach", &IK2D::groundReach,
               "Ground snapping: how far above and below the target the ray looks for the floor, in world units. A "
               "floor further away "
               "than this from the target is not found and the target is used as it is. World units: not scaled by the "
               "character's scale. "
               "The ray starts at target.y + groundReach, so a thin ceiling just above the character's head (within "
               "reach of the target) can "
               "be the first hit: keep it smaller than the gap to any ceiling. 24 by default.")
        .range(0, 10000)
        .field("groundOffset", &IK2D::groundOffset,
               "Ground snapping: the distance, in world units, from the hit point up to where the tip of the chain "
               "rests (the ankle's "
               "height above the sole). World units: not scaled by the root's scale. 0 by default.")
        .field("groundRest", &IK2D::groundRest,
               "Ground snapping: the height of the target above the ORIGIN of the character (its root: the nearest "
               "ancestor with a RigidBody2D, "
               "else the topmost ancestor) when the foot is planted on flat ground, in world units (not scaled with "
               "the root's scale; "
               "negative for a foot below the origin). A walk clip lifts the marker while "
               "a foot swings: the part of the target's height above this rest height is kept as a lift on top of the "
               "ground, so the "
               "swinging foot still rises and a planted foot (at or below the rest height) sits exactly on the floor. "
               "Rule: aim.y = hit.y + groundOffset + max(0, target.y - (root.y + groundRest)). 0 by default.");

    r.add<Shape2D>("Shape2D", "Untextured 2D primitive for prototypes, UI panels and debug visuals.", "2D")
        .enum_field(
            "shape", &Shape2D::shape, {"rectangle", "circle", "line", "triangle", "diamond", "polygon", "star"},
            "Kind of primitive to draw. triangle: isosceles, apex at the middle of the top edge of the size box, base "
            "along "
            "the bottom edge. diamond: a rhombus whose 4 points sit at the middles of the size box's 4 edges (a square "
            "rotated 45 degrees when size is square; handy for gems, enemies and neon markers). polygon: a regular "
            "polygon "
            "with `sides` sides whose vertices lie on the ellipse inscribed in the size box, first vertex pointing up "
            "(hexagons, pentagons, octagons; many sides approach a circle). star: `points` tips on that ellipse, first "
            "tip "
            "pointing up, with notches at `innerRadius` of the outer radius in between. Outlines (filled = false) of "
            "triangle, "
            "diamond, polygon and star grow INWARD from the silhouette, like the rectangle's, so a thick outline never "
            "pokes out of the size box.")
        .field(
            "size", &Shape2D::size,
            "rectangle/triangle/diamond/polygon/star: [width, height] of the box that contains the shape. circle: "
            "diameter in x. line: end point offset from the entity origin. In screen space (space \"screen\", +Y down) "
            "a line's size.y points UP, unlike the size.y of Panels, Texts and Sprites, which grows downwards: size "
            "[100, 40] ends 100 px right and 40 px above the start, [100, -40] ends below it. A chart bar is a "
            "rectangle, not a line: give it pivot [0, 1] so size [w, h] hangs w right and h down from its position.")
        .field("color", &Shape2D::color, "Fill or outline color.")
        .field("filled", &Shape2D::filled,
               "true = solid shape, false = outline only (lines are always drawn as strokes).")
        .field("thickness", &Shape2D::thickness, "Outline / line thickness in world units.")
        .range(0, 10000)
        .field("layer", &Shape2D::layer, "Draw order. Higher layers draw on top.")
        .enum_field("space", &Shape2D::space, {"world", "screen"},
                    "world: affected by cameras. screen: UI in design pixels, origin TOP-LEFT, +Y down.")
        .field("pivot", &Shape2D::pivot,
               "Anchor point within the shape's size box for every shape but line: [0.5,0.5] = the box centre sits "
               "on the position (default), [0,0] bottom-left, [1,1] top-right. This point is also what the entity "
               "rotates and "
               "scales around. In screen space +Y is down, so [0,1] puts the top-left corner at the position. For a "
               "triangle the box centre is NOT its centre of mass (the apex is at the top-middle, the base along the "
               "bottom): use [0.5, 0.3333] to put its centroid on the position, the natural point to spin a triangle "
               "around without it wobbling. Circles and diamonds are symmetric, so the default [0.5,0.5] already spins "
               "them in place.")
        .enum_field("blend", &Shape2D::blend, {"alpha", "additive", "multiply"},
                    "Compositing: alpha (normal), additive (glow/neon), multiply (darken).")
        .field("anchor", &Shape2D::anchor,
               "Screen space only: screen point the position is relative to ([0,0] top-left, [1,1] bottom-right).")
        .field("safeArea", &Shape2D::safeArea,
               "Screen space only. true: the anchor names a point of the SAFE area, the screen minus the notch, "
               "rounded corners and system bars of a phone (screen.safeArea in scripts), instead of the whole "
               "screen: anchor [0, 0] is the top-left corner of the safe area, [1, 1] its bottom-right. Keeps "
               "HUD and buttons out of the notch. On a screen without cutouts (desktop, most tablets) it changes "
               "nothing. Default false.")
        .field("sides", &Shape2D::sides, "polygon only: number of sides (3 = triangle, 6 = hexagon, 8 = octagon).")
        .range(kShape2DMinTips, kShape2DMaxTips)
        .field("points", &Shape2D::points, "star only: number of tips (5 = the classic star).")
        .range(kShape2DMinTips, kShape2DMaxTips)
        .field(
            "innerRadius", &Shape2D::innerRadius,
            "star only: radius of the notches between the tips as a fraction of the outer radius. 0.5 = classic star, "
            "near 1 = a fat spiky polygon, near 0 = thin needles.")
        .range(0, 1)
        .field(
            "lit", &Shape2D::lit,
            "World space only. true: the shape is shaded by the Light2D entities of the scene plus "
            "SceneSettings.ambientLight "
            "(its colour is multiplied by ambient + the sum of the lights), like Sprite.lit, so a dark level can use "
            "shapes "
            "for platforms and hazards; every shape type, outlines and lines included, is flat (no normal map). false "
            "(default): drawn exactly in `color`, whatever lights exist. How many lights shade a frame: see Light2D.")
        .field("lightLayers", &Shape2D::lightLayers, light_layers_doc_2d("shape").c_str())
        .field("cornerRadius", &Shape2D::cornerRadius,
               "rectangle only: radius of the rounded corners in world units, antialiased (a button, a card, a page). "
               "Clamped to half "
               "the shorter side, so a large value makes a pill. 0 (default) = square corners, drawn as before. Other "
               "shapes ignore it.")
        .range(0, 100000)
        .field(
            "softness", &Shape2D::softness,
            "rectangle and circle only: width in world units of a blurred edge, centred on the shape's outline (half "
            "of it fades "
            "in inside the outline, half outside, so the shape's footprint grows by softness / 2 on every side). Turns "
            "a shape "
            "into a soft drop shadow (a dark translucent rounded rectangle, a little offset, softness 12-30), a "
            "vignette or a "
            "light pool (a circle with softness near its diameter and an additive blend). Follows cornerRadius; works "
            "with "
            "filled = false (a blurred ring) and with a gradient. 0 (default) = a crisp, antialiased edge, as before. "
            "Triangles, diamonds, polygons, stars and lines ignore it (draw a circle or rectangle for a soft shape).")
        .range(0, 100000)
        .enum_field("gradient", &Shape2D::gradient, {"none", "linear", "radial"},
                    "rectangle and circle fill only (filled = true): none (default) = flat `color`. linear = `color` "
                    "blends to `color2` "
                    "along the direction gradientAngle, from the box edge to the opposite edge (paper shading, a "
                    "gutter, a sky). radial = "
                    "`color` at the centre blends to `color2` at the edge of the shape's box (a vignette, a light "
                    "pool, a glow); outside "
                    "the box's inscribed ellipse it stays color2. The blend is computed per pixel (and dithered), so "
                    "it is smooth with no "
                    "banding, in one entity. Alpha is blended too (premultiplied, so a "
                    "transparent color2 fades color out without greying it): make color2 transparent to fade out. A "
                    "gradient whose `color` is "
                    "transparent still draws when `color2` is not (the vignette); the shape is skipped only when every "
                    "colour it uses is "
                    "fully transparent. Ignored by outlines and by the other shapes.")
        .field("color2", &Shape2D::color2,
               "gradient only: the colour at the end of the gradient (the right/top end of a linear one, the edge of a "
               "radial one). "
               "`color` is the start. Include its alpha: [0, 0, 0, 0] fades `color` to nothing.")
        .field("gradientAngle", &Shape2D::gradientAngle,
               "linear gradient only: direction in degrees, measured like a rotation (counter-clockwise, y up in world "
               "space): 0 = "
               "`color` on the left to `color2` on the right, 90 = `color` at the bottom to `color2` at the top, 270 = "
               "top to bottom. "
               "The gradient spans the shape's box exactly from corner to corner and turns with the entity. In screen "
               "space, where "
               "y is down, 90 still goes bottom to top on the screen.")
        .field(
            "gradientStops", &Shape2D::gradientStops,
            "gradient only: more than two colours. An array of [position, colour] pairs, position 0..1 along the "
            "gradient "
            "(0 = where `color` was, 1 = the far end or the edge of a radial one), colours as [r,g,b,a], \"#rrggbb\" "
            "or a "
            "name, e.g. [[0, \"#000000cc\"], [0.6, [0, 0, 0, 0.25]], [1, [0, 0, 0, 0]]] for a soft shadow that dies "
            "out slowly. "
            "Up to 8 stops (the others are ignored), sorted by position for you; before the first stop and after the "
            "last "
            "one the gradient keeps that stop's colour. Alpha blends like `color` -> `color2` (premultiplied). With "
            "stops, `color` and `color2` are not used for the fill, and the shape is skipped only when every stop is "
            "fully "
            "transparent. [] (default) = the two-colour gradient "
            "`color` -> `color2`. The colours are baked into a 256-step ramp (one row of a shared texture per distinct "
            "ramp, at most "
            "256 ramps at once), so the cost is the same as a two-colour gradient, shapes with equal ramps still "
            "batch, "
            "and a script may change the stops every frame. An entry that is not [number, colour] is skipped with one "
            "warning.")
        .elements("list")
        .enum_field(
            "gradientEase", &Shape2D::gradientEase,
            {"linear",    "smoothstep", "quadIn",     "quadOut",   "quadInOut", "cubicIn",    "cubicOut", "cubicInOut",
             "quartIn",   "quartOut",   "quartInOut", "quintIn",   "quintOut",  "quintInOut", "sineIn",   "sineOut",
             "sineInOut", "expoIn",     "expoOut",    "expoInOut", "circIn",    "circOut",    "circInOut"},
            "gradient only: the curve the position follows before the colours are looked up, which removes the visible "
            "kink where a linear fade meets its end. The names are those of the script tween easings "
            "(docs/ANIMATION.md). "
            "linear (default) = even steps. A soft shadow or vignette that fades `color` -> a transparent `color2` "
            "looks natural with quadOut/cubicOut (fast start, long gentle tail, no edge) or smoothstep (no kink at "
            "either "
            "end); quadIn/cubicIn hold the start colour longer. It applies to the two-colour gradient and to "
            "gradientStops alike (stop positions are on the curve's input side: a stop at 0.5 is where the eased "
            "position "
            "is 0.5). The shape costs the same as a linear gradient.")
        .asset_field("material", &Shape2D::material, "material", material_doc_2d("Shape2D", "the shape").c_str())
        .field("materialParams", &Shape2D::materialParams, material_params_doc_2d().c_str());

    r.add<Text>("Text", "Draws a string with a TrueType font (or the built-in font). Works in world and screen space.",
                "2D")
        .field("text", &Text::text,
               "The string to draw. Use \\n for line breaks. While `key` is set the engine overwrites it with the "
               "translation of the "
               "current language every frame: edit the string table (locales/<language>.json), not this field.")
        .field(
            "key", &Text::key,
            "Localization key, e.g. \"menu.play\" (docs/LOCALIZATION.md). Empty (default) = this Text is not "
            "translated. With a key, the "
            "runtime writes the string of that key in the current language (locales/<language>.json, falling back to "
            "the base "
            "language and then to localization.defaultLanguage) into `text` when a scene or prefab loads, every frame "
            "and "
            "when the language changes, so `text` is overwritten at run time. A key that no string table has keeps the "
            "text written here and logs one warning.")
        .field("keyArgs", &Text::keyArgs, kKeyArgsDoc)
        .asset_field(
            "font", &Text::font, "font",
            "Project-relative path of a .ttf font. Empty uses the built-in font, DejaVu Sans (Latin, Greek, "
            "Cyrillic, Hebrew, Arabic; the small web player of a playable ad has a Latin-only copy, so name a font of "
            "your own "
            "there for the other scripts). Other built-in fonts, by name: \"builtin:pixel\" (Press Start 2P, retro), "
            "\"builtin:serif\" (Crimson Text, a book serif with real bold, italic and bold italic), \"builtin:hand\" "
            "(Kalam, "
            "handwriting, with bold), \"builtin:blackletter\" (UnifrakturMaguntia, for titles) and \"builtin:display\" "
            "(IM Fell "
            "English, old print, with italic); the four after the pixel font have no Greek, Cyrillic, Hebrew or Arabic "
            "(those fall back to DejaVu Sans) and an export ships "
            "just the ones a project names (docs/TEXT.md, \"Built-in fonts\"). Characters the font has no glyph for "
            "draw as nothing "
            "and log one warning per font: Chinese, Japanese and Korean need a .ttf that covers them (e.g. Noto "
            "Sans SC, JP or KR). Keep this empty and list the extra fonts in factoria.json "
            "(localization.fallbackFonts, "
            "localization.languageFonts) to cover every Text of the game (docs/TEXT.md).")
        .field("fontSize", &Text::fontSize,
               "Glyph height in world units (pixels in 2D, meters in a 3D scene). A world Text may be tiny: 0.07 is 7 "
               "cm. The glyphs "
               "are rasterized for the size they have ON SCREEN, not for this number, so small world text stays sharp. "
               "Screen-space "
               "text is in design pixels (use 1 or more). docs/TEXT.md, \"Text in a 3D scene\".")
        .range(0.001f, 4096)
        .field(
            "lit", &Text::lit,
            "World space only: true = the text is shaded by the scene's 3D lights (Light entities and "
            "SceneSettings.ambientLight) like a lit material, so gold lettering on a book cover darkens with the "
            "shading. "
            "The text is a flat surface facing its +Z (the side you read it from; seen from behind it uses the facing "
            "side); "
            "directional, point and spot lights are summed ONCE per Text, at the text's origin, and multiply `color` "
            "(and the colours and pictures of a rich text): no shadows, no per-pixel variation. false (default) = "
            "drawn "
            "unlit, exactly `color`. Ignored in screen space and under a Camera with lighting \"studio\". For a Text "
            "under 2D lights use a Sprite or Shape2D with `lit`.")
        .field("color", &Text::color, "Text color.")
        .enum_field(
            "align", &Text::align, {"left", "center", "right", "start", "end"},
            "Horizontal alignment of lines inside the text box. left / right are always the left / right edge, "
            "even for right-to-left text. start / end follow the current language: start = left and end = right "
            "in a left-to-right language, start = right and end = left in Arabic, Hebrew and the other right-to-left "
            "languages (i18n.direction), or when `direction` is rtl; use them for text that must read from its start "
            "side.")
        .field("pivot", &Text::pivot,
               "Anchor of the text box: [0, 1] top-left (default), [0.5, 0.5] center, [1, 0] bottom-right.")
        .field("maxWidth", &Text::maxWidth,
               "If > 0, lines wrap at this width in world units. 0 = no wrapping. With autoShrink "
               "it is also the width the text must fit (a word longer than the box shrinks the font).")
        .range(0, 100000)
        .field("maxHeight", &Text::maxHeight,
               "Box height in the same units as maxWidth that autoShrink fits the text into: a card title with "
               "maxWidth 200 and "
               "maxHeight 30 stays on one line at any text size by shrinking. 0 (default) = only the width counts. "
               "Nothing is "
               "clipped or wrapped by it; it only drives autoShrink and ui.overflowed(id).")
        .range(0, 100000)
        .field("autoShrink", &Text::autoShrink, kAutoShrinkDoc)
        .field("minFontSize", &Text::minFontSize, kMinFontSizeDoc)
        .range(0.001f, 4096)
        .field("maxTextScale", &Text::maxTextScale, kMaxTextScaleDoc)
        .range(0, 3)
        .field("markup", &Text::markup, kMarkupDoc)
        .field("bold", &Text::bold, kBoldDoc)
        .enum_field("direction", &Text::direction, {"auto", "ltr", "rtl"}, kTextDirectionDoc)
        .enum_field("wordBreak", &Text::wordBreak, {"auto", "normal", "keepAll"}, kWordBreakDoc)
        .field(
            "visibleCharacters", &Text::visibleCharacters,
            "Typewriter reveal. -1 (default) draws the whole text. n >= 0 draws only its first n characters, counted "
            "in grapheme "
            "clusters (a letter with its accents, an emoji sequence or a Hangul syllable is one; spaces and line "
            "breaks count, "
            "the tags of `markup` do not and a [icon:name] picture is one). The text is laid out as a whole and only "
            "clipped, so the box, its wrapping, its alignment, ui.rectOf and a Panel that fits it keep the size of the "
            "full line while it "
            "reveals, and no word jumps to the next line. Reveal order is the order of the text, so a right-to-left "
            "line "
            "appears from its right end. Raise it from a script a few characters per second; a value above the length "
            "shows "
            "everything.")
        .range(-1, 1000000)
        .field("revealSpeed", &Text::revealSpeed,
               "Timed reveal: how many units (`revealBy`: characters, words or lines) appear per second, on the engine "
               "clock. 0 (default) = no reveal, the whole text shows. The text is laid out whole and only its drawing "
               "is held back, so the box, wrapping and alignment never change while it appears. Changing `text` (a "
               "script, a language change) restarts the reveal from the first character; `revealElapsed` is the "
               "clock. A screen-space Text runs on the UI's frame time (it keeps going at time.scale 0, like a "
               "dialogue box), a world-space Text on the game clock. Also applies while `visibleCharacters` caps "
               "the text (the lower of the two shows). entity.textReveal.skip() / restart() and the events "
               "\"textRevealed\" and (revealCharEvents) \"textRevealChar\" control and follow it. "
               "docs/text/TEXT_EFFECTS.md, \"Revealing text\".")
        .range(0, 100000)
        .enum_field("revealBy", &Text::revealBy, {"character", "word", "line"},
                    "What one step of the reveal is. character (default): a grapheme cluster, what a reader calls a "
                    "character (spaces count, tags of `markup` do not, an [icon] is one). word: a run of characters "
                    "between spaces, with its trailing space; every ideograph and kana is a word of its own. line: a "
                    "line of the text as written (up to a \\n); a line wrapped by maxWidth is still one line. "
                    "`revealSpeed` counts these units per second.")
        .enum_field("revealStyle", &Text::revealStyle, {"none", "fade", "pop", "slideUp", "slideDown"},
                    "How a character looks while it appears (`revealGlyphDuration` seconds). none (default): it is "
                    "there from its moment on, an instant typewriter. fade: its alpha rises. pop: it grows from "
                    "nothing and overshoots its size a little. slideUp: it rises into place from below while it "
                    "fades in; slideDown: it drops into place from above. With reduce motion on "
                    "(game.accessibility.reduceMotion) pop and the slides are a plain fade. Drawn after the "
                    "[wave] / [shake] ... effects, by grapheme cluster, pictures included. Needs revealSpeed > 0.")
        .field("revealGlyphDuration", &Text::revealGlyphDuration,
               "Seconds a character takes to go from hidden to at rest with a `revealStyle` other than none (the "
               "last character's end is the end of the reveal). Characters of different steps overlap when this is "
               "longer than a step.")
        .range(0, 60)
        .field("revealPause", &Text::revealPause,
               "Extra seconds the reveal waits after a word that ends in one of `revealPauseChars` (optionally "
               "followed by closing quotes or brackets), so a sentence breathes: \"Wait.\" then the pause then the "
               "next word. Decimal numbers and abbreviations inside a word (\"3.5\") do not pause. 0 = never.")
        .range(0, 60)
        .field("revealPauseChars", &Text::revealPauseChars,
               "The characters after which `revealPause` applies (UTF-8). Default: . , ! ? ; : the ellipsis and the "
               "ideographic and full-width stops, commas, marks and colons. An ASCII mark pauses only when it ends "
               "a word (a space, the end of a line or of the text follows); the others pause wherever they are.")
        .field("revealCharEvents", &Text::revealCharEvents,
               "true: the game event \"textRevealChar\" {id, index, count, char} is sent in each simulation step "
               "that reveals characters (`index` = the last character's number, `count` = how many appeared in the "
               "step, `char` = the last one; a screen-space Text runs on frames, so at most one per frame), so a "
               "script can play a blip. false (default): only the end "
               "(\"textRevealed\") is sent.")
        .field("revealElapsed", &Text::revealElapsed,
               "Seconds into the reveal, on the engine clock; saved with the scene, so a game saved in the middle of "
               "a line shows the same characters when loaded. The system adds the frame's time to it until the "
               "text is fully shown. Set it to jump (0 = restart, a large number = show everything; it is clamped "
               "to the length of the reveal). Assigning `text` already sets it to 0.")
        .range(0, 1000000)
        .field("layer", &Text::layer, "Draw order. Higher layers draw on top. Text defaults above sprites.")
        .enum_field("space", &Text::space, {"world", "screen"},
                    "world: affected by cameras. screen: HUD/UI in design pixels, origin TOP-LEFT, +Y down.")
        .field("anchor", &Text::anchor,
               "Screen space only: screen point the position is relative to ([0,0] top-left, [1,0] top-right, "
               "[0.5,0] top-center, [1,1] bottom-right). Combine with pivot, e.g. anchor [1,0] + pivot [1,1] + "
               "position [-20, 20] = right-aligned 20px from the top-right corner.")
        .field("safeArea", &Text::safeArea,
               "Screen space only. true: the anchor names a point of the SAFE area, the screen minus the notch, "
               "rounded corners and system bars of a phone (screen.safeArea in scripts), instead of the whole "
               "screen: anchor [0, 0] is the top-left corner of the safe area, [1, 1] its bottom-right. Keeps "
               "HUD and buttons out of the notch. On a screen without cutouts (desktop, most tablets) it changes "
               "nothing. Default false.")
        .asset_field(
            "material", &Text::material, "material",
            material_doc_2d(
                "Text",
                "the glyph quads (the glyph coverage is part of the alpha it receives; the glyph atlas is the "
                "main texture, so `fa_sample_main(uv)` reads the glyph coverage, not a picture of the text). The "
                "pictures of a rich text (`[icon:name]`) keep the built-in shader")
                .c_str())
        .field("materialParams", &Text::materialParams, material_params_doc_2d().c_str());

    r.add<Tilemap>("Tilemap",
                   "A grid of tiles drawn from a tileset texture; tile index -1 is empty. Row 0 is the TOP row. "
                   "Solid tiles can generate static 2D collision.",
                   "2D")
        .asset_field("tileset", &Tilemap::tileset, "texture",
                     "Project-relative path of the tileset image (tiles laid out left-to-right, top-to-bottom).")
        .field("tileSize", &Tilemap::tileSize,
               "Size of one tile [w, h], both in the tileset texture (pixels) and in the world (units).")
        .enum_field(
            "projection", &Tilemap::projection, {"orthogonal", "isometric"},
            "How the cells lie in the world. \"orthogonal\" (default): square tiles of tileSize, tile (col, row) at "
            "x = col * tileSize.x, y = -row * tileSize.y from the entity's top-left corner. \"isometric\": diamond "
            "tiles, "
            "tileSize.x wide and groundHeight (default tileSize.y) high, 2:1 for the usual 100 x 50. +col runs "
            "down-right "
            "and +row down-left on screen; the entity's position is the TOP corner of the map (the top vertex of tile "
            "(0, 0)), tile (col, row) has its centre at ((col - row) * tileSize.x / 2, -(col + row + 1) * groundHeight "
            "/ 2). "
            "The tiles are one batched mesh drawn row by row from row 0 and left to right, which is back to front, so "
            "a "
            "tile covers the edge of the ones behind it. Collision (a diamond per solid tile), light occluders, "
            "nav.findTilePath points and scene.place_ascii objects all follow it; entity.tilemap.cellAt / cellToWorld "
            "convert between cells and world points for both projections.")
        .field("groundHeight", &Tilemap::groundHeight,
               "Isometric only. Height of the ground diamond, in world units: the rows of the map are groundHeight / 2 "
               "apart. "
               "0 (the default) = tileSize.y, a tile image that is exactly the diamond (tileSize [100, 50]). Set it "
               "when the "
               "tile image is taller than the diamond because it also shows the side of a block or a low wall: "
               "tileSize [100, 65] "
               "with groundHeight 50 is a 100 x 50 diamond with 15 units of side below it.")
        .range(0, 100000)
        .field("groundOffset", &Tilemap::groundOffset,
               "Isometric only. How far the top corner of the ground diamond lies below the top edge of the tile "
               "image, in world "
               "units. 0 (the default) = the image starts at the diamond's top corner and anything taller hangs below "
               "it (a block "
               "side). Set it to the height of a tree or a wall that rises above the ground to draw the image that "
               "much higher: "
               "tileSize [100, 96], groundHeight 50, groundOffset 31 has 31 units above the diamond and 15 below.")
        .range(0, 100000)
        .field(
            "columns", &Tilemap::columns,
            "Number of tile columns in the tileset texture (used to find a tile's source rectangle). Optional: 0 (the "
            "default) derives it from the tileset texture, as many whole tiles of tileSize.x as fit across its width. "
            "Set it only when the image has a different layout.")
        .range(0, 4096)
        .field("margin", &Tilemap::margin,
               "Pixels between the edge of the tileset image and its first tile (the border many tileset packers add). "
               "Default 0: tiles start at the corner of the image. Used for the tile's source rectangle, for the tile "
               "count and for the normal map.")
        .range(0, 4096)
        .field(
            "spacing", &Tilemap::spacing,
            "Pixels between two neighbouring tiles of the tileset image (gutters, extruded borders). Default 0: tiles "
            "are packed edge to edge. With margin M and spacing S, tile (col, row) starts at "
            "(M + col*(tileSize.x+S), M + row*(tileSize.y+S)).")
        .range(0, 4096)
        .field(
            "width", &Tilemap::width,
            "Map width in tiles: the length of one row of the flat tiles array (drawing and collision both use it). "
            "Not needed when a scene or prefab file writes tiles as an array of rows: the loader takes the size "
            "from the rows. Each side is at most 65536, and width*height at most 16,777,216 cells (the longest array a "
            "component can hold): a bigger map is refused by the editing commands and reported by the scene load.")
        .range(0, 65536)
        .field("height", &Tilemap::height,
               "Map height in tiles: the number of rows of the flat tiles array. Not needed when a scene or prefab "
               "file writes tiles as an array of rows. Each side is at most 65536, and width*height at most 16,777,216 "
               "cells.")
        .range(0, 65536)
        .field(
            "tiles", &Tilemap::tiles,
            "Tile values: ONE flat array of width*height integers, row-major with row 0 at the TOP (set width and "
            "height); stored as an Int32Array in scripts (a COPY: read it, change it and assign it back, "
            "`const t = comp.tiles; t[3] = 5; comp.tiles = t`; for single cells use entity.tilemap.setTile). A scene "
            "or prefab file may also write an array of rows ([[0, 1], [2, 3]]): the loader flattens it and takes "
            "width and height from the rows, and the file is always saved flat. -1 = empty. A value is the tileset "
            "index, "
            "optionally plus flags that mirror or turn that tile when drawn: 268435456 flips it left-right (flipX), "
            "536870912 top-bottom (flipY), 1073741824 mirrors it across the diagonal (transpose). The image is "
            "transposed "
            "first, then flipped in x, then in y; a 90 degree clockwise turn is transpose + flipX = 1342177280 + "
            "index, "
            "180 is flipX + flipY = 805306368 + index, 90 counter-clockwise is transpose + flipY = 1610612736 + index. "
            "scene.place_ascii legends write these for you: {\"tile\": 3, \"rotate\": 90, \"flipX\": true}.")
        .field("solidTiles", &Tilemap::solidTiles,
               "List of plain tile indices (no flip flags) that block movement; static colliders are generated for "
               "them. A "
               "flipped or rotated copy of a solid tile is still solid. Empty = nothing collides.")
        .elements("integer")
        .field(
            "terrains", &Tilemap::terrains,
            "Autotile rules: an array of terrains that tilemap.paint_terrain (scripts: entity.tilemap.paintTerrain) "
            "paints, "
            "choosing for every cell the edge, corner or inside tile that fits the cells around it. A terrain is "
            "{\"name\": \"grass\", \"mode\": \"blob47\", \"first\": 0}. mode: \"basic16\" looks at the 4 neighbours "
            "(16 tiles, slot = N*1 + E*2 + S*4 + W*8) and \"blob47\" at the 8 (47 tiles; a diagonal counts only when "
            "both "
            "cells next to it are in the terrain; the slots are the 47 reduced masks N=1 NE=2 E=4 SE=8 S=16 SW=32 W=64 "
            "NW=128 "
            "in ascending order, `factoria call image.tileset.info` prints them). The tiles come as \"first\": the "
            "tileset "
            "index of slot 0, the rest follow; or \"tiles\": one entry per slot, each a tile index or an array of tile "
            "indices that are variations of that look (one is picked from the cell's column, row and the terrain's "
            "\"seed\", "
            "the same every time). A cell belongs to the terrain whose tiles contain its tile index, so two terrains "
            "cannot "
            "share a tile. Optional: \"seed\" (integer, default 0), \"joins\" (names of terrains whose cells count as "
            "neighbours, e.g. a path that meets the grass), \"outside\": \"terrain\" (the map edge counts as this "
            "terrain, "
            "so no border is drawn there; default \"empty\"). image.tileset.build writes the terrain of a tileset it "
            "bakes; "
            "tilemap.set_terrains sets them from a rules file. Empty = no rules.")
        .elements("object")
        .field("logic", &Tilemap::logic,
               "Logic layer: ONE flat array of width*height integers with the same size and row order as `tiles` "
               "(row-major, row 0 at the TOP), or an array of rows in a scene or prefab file (the loader flattens it; "
               "the file is saved flat). 0 = empty; 1..65535 = a meaning you choose (1 ground, 2 wall, 3 water...; "
               "`rules.values` can name them). It draws nothing and collides with nothing: it is the data the `rules` "
               "read to choose tiles. Empty array (the default) = no logic layer. Stored as an Int32Array in scripts "
               "(a COPY, like `tiles`). A value outside 0..65535 or an array of another size than `tiles` is "
               "reported when the scene loads. Single cells are written with the tilemap editing commands, which "
               "count the change.")
        .field("rules", &Tilemap::rules,
               "Rule layers (empty object = none): dress cells of tilemaps from the integers of `logic`. "
               "{\"values\": {\"ground\": 1, \"wall\": 2}, \"seed\": 0, \"auto\": true, \"rules\": [rule...]}. "
               "`values` names logic values (optional: patterns may use numbers); `seed` mixes with each rule's seed; "
               "`auto` true (the default) re-evaluates around logic edits at run time and in the editor. A rule is "
               "{\"name\": \"wall top\" (required, unique in this Tilemap), \"target\": \"\" (the NAME of the "
               "Tilemap entity the rule writes: \"\" = this one, else a sibling or a child of this entity), "
               "\"pattern\": [\"* wall *\", \"* wall *\", \"* !wall *\"] (N rows of N space-separated tokens, N odd, 1 "
               "to 7; "
               "the centre token is the cell being dressed; a token is a value name or number, \"*\" any, \"!x\" not "
               "x, \".\" empty (0), \"!.\" not empty; cells outside the map read as empty), \"tiles\": [12, 13] "
               "(candidate tiles, flip bits allowed, one is picked per cell) with optional \"weights\": [3, 1] (same "
               "length) OR \"stamp\": {\"w\": 2, \"h\": 3, \"tiles\": [w*h tile values, -1 = leave the cell]} with "
               "\"anchor\": [x, y] (the cell of the stamp put on the matched cell, default [0, 0]), \"chance\": 1.0 "
               "(0..1, decided deterministically per seed, rule seed, column and row), \"seed\": 0, \"mirrorX\" / "
               "\"mirrorY\": false (also match the pattern mirrored; the written tile gets the flip bit), "
               "\"offset\": [0, 0] (write at the matched cell plus this many cells, -256..256), \"every\": [1, 1] "
               "with \"everyOffset\": [0, 0] (only cells where (col - ox) % ex == 0 and (row - oy) % ey == 0), "
               "\"stop\": true (the first matching rule wins for that cell; false = keep looking)}. Rules are tried in "
               "order for every cell. A Tilemap that any rule writes is an OUTPUT layer: evaluating a region rewrites "
               "every cell of it, and the cells no rule writes become empty (-1), so a hand edit of an output layer "
               "lasts until the next evaluation around it. At most 4096 rules. Problems are reported when the scene "
               "loads, with the JSON pointer of the entry.")
        .field(
            "tileAnimations", &Tilemap::tileAnimations,
            "Animated tiles: [{\"tile\": 5, \"frames\": [{\"tile\": 5, \"ms\": 100}, {\"tile\": 6, \"ms\": 100}]}]. "
            "A cell whose tile index (flip bits removed) is `tile` shows the frame the engine clock says, keeping "
            "the cell's own flip bits; the tiles array itself never changes. `tile` and every frame `tile` are "
            "plain tileset indices; `ms` is how long the frame shows, in milliseconds (above 0); the frames repeat "
            "in a loop. At most one entry per tile, 1024 frames per entry and 65536 frames in all. What blocks light "
            "stays the cell's OWN tile (solidTiles, so Light2D shadows and physics do not flicker with the frames); "
            "the "
            "picture drawn, and the 2D GI emission and occluder pictures, use the frame. Empty array (the default) = "
            "no "
            "tile animates. The renderer compares this list with the one its table was built from every frame, so "
            "list only the tiles that animate. Problems are reported when the scene loads; an entry with a problem is "
            "skipped.")
        .elements("object")
        .field(
            "tileShapes", &Tilemap::tileShapes,
            "Collision shapes of single tiles: [{\"tile\": 7, \"shapes\": [{\"rect\": [x, y, w, h]}, "
            "{\"polygon\": [[x, y], ...]}]}]. Units are tile pixels (the same as tileSize), origin at the TOP-LEFT "
            "of the tile, +y down; the shapes turn with the cell's flip bits. A tile listed here collides with "
            "its shapes instead of the whole cell (also when it is in `solidTiles` too); `solidTiles` keeps meaning "
            "the whole cell. 2D physics builds them on orthogonal maps (an isometric map ignores them); a concave "
            "polygon is cut into convex pieces, and one with no area or whose edges cross is left out with a "
            "warning in the log. Navigation (`nav.findTilePath`) does not read them: list the tile in `solidTiles` "
            "as well to make it block paths. A rect has w > 0 and h > 0; a polygon has 3 to 64 points. At most one "
            "entry per tile. Empty array (the default) = no custom shapes. Physics compares a hash of this list with "
            "the "
            "last one every fixed step to notice a change, so a very long list costs a little per step. Problems are "
            "reported when the scene loads.")
        .elements("object")
        .field("color", &Tilemap::color, "Tint multiplied with the tileset.")
        .field("layer", &Tilemap::layer, "Draw order. Defaults below sprites (-10).")
        .field("lit", &Tilemap::lit,
               "true: the tiles are shaded by the Light2D entities and SceneSettings.ambientLight, like Sprite.lit. "
               "Default false.")
        .asset_field(
            "normalMap", &Tilemap::normalMap, "texture",
            "Lit tilemaps only. Normal map image laid out exactly like the tileset (same size, same tile positions); "
            "flipped and rotated tiles turn their normals with them. Empty = flat tiles.")
        .field("occludesLight", &Tilemap::occludesLight,
               "true: the tiles whose index is in solidTiles block the light of every Light2D with castShadows, so a "
               "wall hides "
               "what is behind it from the lamp (a cave, a dungeon, fog of war). The collision and the shadow use the "
               "same "
               "solidTiles. Editing a tile at run time (set_tile) moves the shadows on the next frame. The tilemap "
               "needs no "
               "`lit` itself to cast. Default false.")
        .field("lightLayers", &Tilemap::lightLayers,
               (light_layers_doc_2d("tilemap") +
                " With occludesLight it also selects which lights the solid tiles block: a tile blocks a Light2D "
                "with castShadows only when the two masks share a bit, the same rule as ShadowCaster2D.lightLayers.")
                   .c_str())
        .field("emissive", &Tilemap::emissive,
               "Light the tiles give out, added after the lighting so they show in a dark scene. Colour components "
               "are 0..1 (HDR strength comes from emissiveIntensity); the glow feeds the bloom and, with an "
               "enabled GlobalIllumination2D, lights the lit visuals around the tiles. Black (default) = none. Works "
               "with or without "
               "`lit`; it is shaped by the tiles' own alpha. Alpha of the colour is ignored.")
        .field("emissiveIntensity", &Tilemap::emissiveIntensity,
               "HDR strength of the emission: multiplies `emissive`, 0..1000. 1 = the colour as written; above 1 goes "
               "past white and feeds the bloom. Default 1.")
        .range(0, 1000)
        .asset_field(
            "material", &Tilemap::material, "material",
            material_doc_2d("Tilemap",
                            "every tile (one material for the whole Tilemap: all its tiles draw as one batch; give "
                            "another layer its own Tilemap to give it another material)")
                .c_str())
        .field("materialParams", &Tilemap::materialParams, material_params_doc_2d().c_str());

    r.add<ParticleEmitter>(
         "ParticleEmitter",
         "Emits short-lived particles (smoke, sparks, explosions, fire, trails). Particles interpolate size and color "
         "over their lifetime, or follow a colour gradient and curves for size, speed and alpha; they can turn and "
         "spin, "
         "feel drag and turbulence, be born on a shape (circle, box, cone, edge, a 3D mesh surface), play a flipbook, "
         "leave "
         "ribbon trails, bounce on a plane or a Tilemap, and spawn sub-emitters when they are born, die or hit "
         "something. "
         "Pixel mode draws hard-edged squares in the project palette. The simulation is deterministic (the same seed "
         "gives "
         "the same particles) and capped at 10000 live particles per emitter; docs/PARTICLES.md has the budgets and "
         "worked examples (hit spark, smoke puff, pixel-art fire). Every field added after startColor/endColor has a "
         "default that changes nothing, so an older emitter looks the same.",
         "2D")
        .field("emitting", &ParticleEmitter::emitting,
               "Continuously emit while true. Set false to stop spawning (live particles finish).")
        .field("rate", &ParticleEmitter::rate, "Particles emitted per second while emitting.")
        .range(0, 100000)
        .field("burst", &ParticleEmitter::burst,
               "Number of particles emitted once when the emitter starts (explosions).")
        .range(0, 100000)
        .field("maxParticles", &ParticleEmitter::maxParticles, "Upper limit of simultaneously alive particles.")
        .range(1, 1000000)
        .field("lifetime", &ParticleEmitter::lifetime, "How long a particle lives, in seconds.")
        .range(0.001f, 3600)
        .field("lifetimeVariance", &ParticleEmitter::lifetimeVariance,
               "Random +- fraction applied to lifetime (0.2 = +-20%).")
        .range(0, 1)
        .field("speed", &ParticleEmitter::speed, "Initial speed in world units per second.")
        .field("speedVariance", &ParticleEmitter::speedVariance, "Random +- fraction applied to speed.")
        .range(0, 1)
        .field("direction", &ParticleEmitter::direction, "2D emission direction in degrees: 0 = right, 90 = up.")
        .field("spread", &ParticleEmitter::spread, "Half-angle of the emission cone in degrees (180 = all directions).")
        .range(0, 180)
        .field("gravity", &ParticleEmitter::gravity,
               "Constant acceleration [x, y, z] in world units/s^2 (default pulls down).")
        .field("startSize", &ParticleEmitter::startSize, "Particle size when born, in world units.")
        .field("endSize", &ParticleEmitter::endSize, "Particle size at the end of its life.")
        .field("startColor", &ParticleEmitter::startColor, "Particle color when born.")
        .field("endColor", &ParticleEmitter::endColor, "Particle color at the end of life (alpha 0 fades out).")
        .asset_field("texture", &ParticleEmitter::texture, "texture",
                     "Particle image. Empty uses a soft round particle.")
        .field("worldSpace", &ParticleEmitter::worldSpace,
               "true = particles stay where they were emitted when the emitter moves; false = they follow the emitter.")
        .field("is3D", &ParticleEmitter::is3D,
               "Emit in a 3D cone as camera-facing billboards instead of in the 2D plane.")
        .field("layer", &ParticleEmitter::layer, "Draw order. Higher layers draw on top.")
        .enum_field("blend", &ParticleEmitter::blend, {"alpha", "additive", "multiply"},
                    "Compositing of particles: additive is ideal for sparks, fire, magic and neon effects.")
        .field("castShadow", &ParticleEmitter::castShadow,
               "The particles cast a shadow with shadow maps (no ray tracing): each one takes its alpha of the sun's "
               "light and of up to three point, spot or area lights from the opaque surfaces and terrain under it, "
               "and keeps its colour of the rest. For smoke, dust, steam. False (default): no shadow. An additive or "
               "screen-space emitter casts none; trails cast none; lights traced with rays ignore it. A sub-emitter "
               "has its own castShadow.")
        .field("autoDestroy", &ParticleEmitter::autoDestroy,
               "Destroy the entity automatically once it is not emitting and all its particles died. Use with "
               "burst > 0 and emitting = false for one-shot effects (explosions, pickups).")
        .enum_field(
            "space", &ParticleEmitter::space, {"world", "screen"},
            "world: affected by cameras. screen: HUD/UI effects (menu sparks, score bursts) in design pixels, origin "
            "TOP-LEFT, +Y down, unaffected by cameras and drawn in the screen-space pass (so with "
            "PostProcess.bloomScreenSpace "
            "= false they are not bloomed). direction, gravity and speed keep their world meaning on screen: 90 = up, "
            "negative gravity y falls down the screen. Ignored (treated as world) when is3D is true.")
        .field(
            "anchor", &ParticleEmitter::anchor,
            "Screen space only: screen point the position is relative to ([0,0] top-left, [1,0] top-right, [0.5,0.5] "
            "center, [1,1] bottom-right).")
        .field("safeArea", &ParticleEmitter::safeArea,
               "Screen space only. true: the anchor names a point of the SAFE area, the screen minus the notch, "
               "rounded corners and system bars of a phone (screen.safeArea in scripts), instead of the whole "
               "screen: anchor [0, 0] is the top-left corner of the safe area, [1, 1] its bottom-right. Keeps "
               "HUD and buttons out of the notch. On a screen without cutouts (desktop, most tablets) it changes "
               "nothing. Default false.")
        // ---- over life ----
        .field("colorGradient", &ParticleEmitter::colorGradient,
               "Colour over the particle's life, alpha included: a list of [position, colour] keys, position 0 = born, "
               "1 = dies, blended "
               "linearly: [[0, \"#ffffff\"], [0.4, \"#ffcc33\"], [1, \"#ff220000\"]] (a colour is \"#rrggbb\", "
               "\"#rrggbbaa\", a name or "
               "[r, g, b, a]). At most 16 keys. [] (default) = startColor -> endColor. A form that does not parse is "
               "reported "
               "with the right form, and the emitter falls back to startColor -> endColor.")
        .elements("list")
        .field("sizeCurve", &ParticleEmitter::sizeCurve,
               "Multiplies the size over life: [[0, 0.2], [0.2, 1], [1, 0]] pops in and shrinks away. Keys are "
               "[position, value]; "
               "{\"keys\": [...], \"interp\": \"smooth\"} eases between them (interp: linear, smooth, step); a plain "
               "number is a "
               "constant. It multiplies startSize -> endSize, so [] (default) leaves the size as it was.")
        .elements("list")
        .field("speedCurve", &ParticleEmitter::speedCurve,
               "Multiplies how fast a particle flies over its life, in the same form as sizeCurve: [[0, 1], [1, 0]] "
               "slows it to a stop. "
               "The particle's velocity is not changed, only the distance it covers per second, so gravity and drag "
               "still act on "
               "the real velocity. [] (default) = 1.")
        .elements("list")
        .field("alphaCurve", &ParticleEmitter::alphaCurve,
               "Multiplies the alpha over life, in the same form as sizeCurve: [[0, 0], [0.1, 1], [1, 0]] fades in and "
               "out whatever "
               "the colours are. [] (default) = 1.")
        .elements("list")
        .field("sizeVariance", &ParticleEmitter::sizeVariance,
               "Random +- fraction of the size, chosen once per particle (0.3 = between 70% and 130%). Default 0.")
        .range(0, 1)
        // ---- flipbook ----
        .field("flipbookColumns", &ParticleEmitter::flipbookColumns,
               "Flipbook: how many columns of frames the texture holds (1 = the texture is one picture). Frames are "
               "numbered along the "
               "rows from the top-left.")
        .range(1, 64)
        .field("flipbookRows", &ParticleEmitter::flipbookRows,
               "Flipbook: how many rows of frames the texture holds (1 = one row).")
        .range(1, 64)
        .field("flipbookFrames", &ParticleEmitter::flipbookFrames,
               "Flipbook: how many of the columns * rows cells are frames (the last cells of a sheet may be empty). 0 "
               "(default) = all of "
               "them.")
        .range(0, 4096)
        .field("flipbookFps", &ParticleEmitter::flipbookFps,
               "Flipbook: frames per second, looping from the first frame (or the random start). 0 (default) = the "
               "frames play once "
               "over the particle's life, so a 16-frame explosion sheet ends with the particle.")
        .range(0, 240)
        .field("flipbookRandomStart", &ParticleEmitter::flipbookRandomStart,
               "Flipbook: each particle starts at a random frame. With flipbookFps 0 it then keeps that one frame "
               "(variety in a puff "
               "of smoke); with fps it plays on from there.")
        // ---- motion ----
        .field("startRotation", &ParticleEmitter::startRotation,
               "[min, max] degrees a particle starts turned by, random in between ([0, 360] = any way up). "
               "Counter-clockwise on "
               "screen, like Transform.rotation. Default [0, 0]. Billboards of is3D emitters turn in the screen plane.")
        .field("spin", &ParticleEmitter::spin,
               "[min, max] degrees per second a particle turns, random in between ([-90, 90] turns either way). "
               "Default [0, 0].")
        .field("alignToVelocity", &ParticleEmitter::alignToVelocity,
               "true: the particle's +x axis points where it flies (streaks, arrows, sparks stretch along their path); "
               "startRotation and "
               "spin turn it on top of that. Default false.")
        .field("drag", &ParticleEmitter::drag,
               "How fast the velocity fades, per second: velocity is divided by 1 + drag * dt each step (0 = none, 2 = "
               "loses most of its "
               "speed in a second). Default 0.")
        .range(0, 1000)
        .field("noiseStrength", &ParticleEmitter::noiseStrength,
               "Turbulence: acceleration (world units/s^2) from a smooth random field that depends on where the "
               "particle is, so "
               "neighbours drift together (smoke, embers). Seeded: the same seed gives the same wind on every "
               "platform. 0 (default) = off.")
        .field("noiseScale", &ParticleEmitter::noiseScale,
               "Turbulence: the size of one eddy, in world units. Larger = broader, lazier swirls. Default 64.")
        .range(0.001f, 100000)
        .field("noiseSpeed", &ParticleEmitter::noiseSpeed,
               "Turbulence: how fast the field changes, in eddies per second (0 = frozen field). Default 0.5.")
        .field("sceneWind", &ParticleEmitter::sceneWind,
               "How much the scene's wind (SceneSettings.wind, with its gusts) pushes the particles, 0..10. The wind "
               "acts through `drag`: the velocity moves towards the wind's, by the same share the drag takes each "
               "step, so a particle with drag 2 follows the wind within a second or so and one with drag 0 ignores "
               "it. 1 (default) = the wind as set; 0 = this emitter ignores it. worldSpace emitters only (a local "
               "space one moves with its emitter), not screen-space emitters; a 2D emitter reads x and y of the wind "
               "and counts 1 m/s as 100 units a second. With no wind in the scene nothing changes. "
               "docs/OUTDOORS.md, \"Wind\".")
        .range(0, 10)
        .field("inheritVelocity", &ParticleEmitter::inheritVelocity,
               "Fraction of the emitter's own velocity (how fast its position moves) added to every new particle, so a "
               "moving "
               "emitter throws what it emits forward (1 = the particle starts as fast as the emitter). worldSpace "
               "emitters only; a "
               "teleport counts as one very fast frame. Default 0.")
        .field("velocityStretch", &ParticleEmitter::velocityStretch,
               "Seconds, 0..1: stretches each particle along the direction it flies on screen, by its speed times "
               "this value, keeping its width (rain streaks, fast sparks, shooting stars: 0.02 makes a particle "
               "flying at 10 units/s 0.2 units longer). The head stays on the particle and the tail trails behind "
               "it, so a streak that stops at a wall or the ground ends on it. Setting it above 0 also turns the "
               "particle to face its velocity (alignToVelocity is implied), on top of startRotation and spin. The "
               "length is the speed on the screen, so a particle flying straight at the camera has no streak. "
               "Not applied in pixelMode of a 2D emitter. 0 (default) = off.")
        .range(0, 1)
        .field("prewarm", &ParticleEmitter::prewarm,
               "Seconds, 0..20: when the emitter starts (first appears, or `emitting` goes from false to true "
               "while it holds no particle) it is simulated for this long at once, so the first frame already shows "
               "the effect as it looks after that time (a sky already full of rain, a campfire already burning) "
               "instead of filling over seconds. Deterministic (the emitter's own seed). At most 120 simulated steps "
               "of at least 1/30 s are run (beyond 4 s the steps get longer), whatever the value, and the particle cap "
               "still applies. All of it is paid at once, in the step the emitter starts in, and again each time an "
               "emitter that holds no particle is switched on. The start "
               "burst fires at the beginning of the pre-warm. 0 (default) = off. The pre-warm moves the particles "
               "with the emitter where it stands; a moving emitter is not replayed along its path.")
        .range(0, 20)
        // ---- emission shape ----
        .enum_field("shape", &ParticleEmitter::shape, {"point", "circle", "box", "cone", "edge", "mesh"},
                    "Where particles are born, relative to the entity's Transform (rotation and scale apply). point "
                    "(default): at "
                    "the position. circle: a disc of radius shapeSize.x (a sphere when is3D). box: a rectangle "
                    "shapeSize.x * shapeSize.y "
                    "(a box with .z when is3D). cone: a base of radius shapeSize.x across the emission direction, "
                    "which spreads by "
                    "`spread` (see shapeDirection). edge: a line of length shapeSize.x along local x. mesh (3D): the "
                    "surface of the mesh "
                    "named by shapeMesh, chosen by area; the emitter's Transform places and scales the mesh.")
        .field("shapeSize", &ParticleEmitter::shapeSize,
               "Size of the emission shape in world units: circle radius = x; box = [width, height, depth] (depth only "
               "when is3D); "
               "edge length = x; cone base radius = x. Default [32, 32, 32].")
        .enum_field("shapeFrom", &ParticleEmitter::shapeFrom, {"volume", "edge"},
                    "volume (default): anywhere inside the shape, evenly. edge: only on its outline (the circle's rim, "
                    "the box's "
                    "perimeter or faces, the cone base's rim, the edges of the mesh triangles).")
        .enum_field("shapeDirection", &ParticleEmitter::shapeDirection, {"direction", "outward"},
                    "direction (default): particles fly along `direction` +- `spread`, wherever on the shape they are "
                    "born. outward: "
                    "away from the shape (a circle or box: from its centre; mesh: along the surface normal; cone: "
                    "fanning out across "
                    "the spread; edge and point: no change), +- `spread`.")
        .asset_field("shapeMesh", &ParticleEmitter::shapeMesh, "mesh",
                     "shape \"mesh\" only: the mesh whose surface particles are born on: a primitive name (\"sphere\", "
                     "\"cube\", ...), a "
                     ".gltf/.glb path or a procedural \"mesh:N\" id. A mesh that cannot be read logs why once and the "
                     "particles are born at "
                     "the point.")
        // ---- trails ----
        .enum_field("trail", &ParticleEmitter::trail, {"none", "particle", "emitter"},
                    "none (default). particle: each particle drags a ribbon of the path it flew, trailTime seconds "
                    "long (at most 32 points) "
                    "and gone when the particle dies. emitter: one ribbon behind the emitter itself while it is "
                    "emitting (a sword swing, "
                    "a comet; worldSpace only).")
        .field("trailTime", &ParticleEmitter::trailTime, "How many seconds of path a trail keeps. Default 0.5.")
        .range(0.001f, 60)
        .field("trailWidth", &ParticleEmitter::trailWidth,
               "Width of the ribbon at its head, in world units (design pixels on screen). Default 4. A ribbon is "
               "camera-facing in 3D.")
        .range(0, 100000)
        .field("trailWidthCurve", &ParticleEmitter::trailWidthCurve,
               "Multiplies trailWidth along the ribbon, position 0 = the head, 1 = the oldest point: [[0, 1], [1, 0]] "
               "(also what [] "
               "means) tapers to a point; [[0, 1], [1, 1]] keeps it as wide.")
        .elements("list")
        .field("trailGradient", &ParticleEmitter::trailGradient,
               "Colour along the ribbon, position 0 = the head, 1 = the oldest point, in the form of colorGradient. [] "
               "(default) = "
               "the particle's own colour fading to transparent at the tail. The particle's alphaCurve and the "
               "entity's tint "
               "multiply it.")
        .elements("list")
        // ---- sub-emitters ----
        .field(
            "subEmitters", &ParticleEmitter::subEmitters,
            "Particles that spawn other particles. An object with the events \"birth\", \"death\" and \"collision\", "
            "each a "
            "sub-emitter {\"count\": 6, \"emitter\": {...ParticleEmitter fields...}} or a list of them. Instead of "
            "\"emitter\" a "
            "sub-emitter can name \"prefab\": \"prefabs/spark.prefab.json\" (the first ParticleEmitter in it) or "
            "\"entity\": \"<id>\" "
            "(that entity's ParticleEmitter, followed live). Also \"inherit\" (fraction of the parent's velocity the "
            "children start "
            "with, default 0) and \"chance\" (0..1, default 1). The children are born where the parent was, live in "
            "the parent's "
            "space, and ignore their own rate, burst and emitting. A collision child's direction is relative to the "
            "surface "
            "(90 = along the normal). Limits: 2 levels deep, 32 particles per event, 8 sub-emitters per emitter, 256 "
            "sub-emitter "
            "particles per step, and each sub-emitter's own maxParticles; what does not fit is not born. Default {}.")
        .elements("object")
        // ---- collision ----
        .enum_field("collision", &ParticleEmitter::collision, {"none", "plane", "tilemap"},
                    "What particles bounce on. none (default). plane: the plane collisionPlane. tilemap: the "
                    "solidTiles of a Tilemap "
                    "(collisionTilemap), 2D. worldSpace emitters only. A particle that starts behind a surface passes "
                    "through it.")
        .field("collisionPlane", &ParticleEmitter::collisionPlane,
               "collision \"plane\": [nx, ny, nz, d] = the plane dot(n, p) = d; particles stay on the side n points "
               "to. [0, 1, 0, 0] "
               "is the floor y = 0, [0, 1, 0, -120] a floor at y = -120.")
        .field("collisionTilemap", &ParticleEmitter::collisionTilemap,
               "collision \"tilemap\": the entity of the Tilemap whose solidTiles stop the particles. None = the first "
               "active "
               "Tilemap in the scene that has solidTiles.")
        .field("collisionBounce", &ParticleEmitter::collisionBounce,
               "Fraction of the speed into the surface that comes back out: 0 = sticks, 0.5 = default, 1 = a perfect "
               "bounce.")
        .range(0, 2)
        .field("collisionFriction", &ParticleEmitter::collisionFriction,
               "Fraction of the speed along the surface lost on every hit: 0 (default) = slides on, 1 = stops dead. A "
               "particle that "
               "slides or rests on the surface loses speed per second instead (the same at any frame rate): 1 slows it "
               "to a tenth in "
               "half a second.")
        .range(0, 1)
        .field("collisionLifetimeLoss", &ParticleEmitter::collisionLifetimeLoss,
               "Fraction of its whole lifetime a particle loses on every hit (0.5: two hits kill it). Default 0. A "
               "particle resting "
               "on the surface is not hitting it again.")
        .range(0, 1)
        .field("collisionKill", &ParticleEmitter::collisionKill,
               "true: a particle dies on its first hit (rain splashes through the \"collision\" sub-emitter, sparks "
               "that burn out on "
               "the floor). Default false.")
        // ---- pixel mode ----
        .field("pixelMode", &ParticleEmitter::pixelMode,
               "true: particles are hard-edged squares whose position and size snap to a grid of pixelSize world "
               "units, and whose "
               "colours are the nearest entries of the palette (no soft blending, no texture): fire and sparks for "
               "pixel art. Default false.")
        .field("pixelSize", &ParticleEmitter::pixelSize,
               "Pixel mode: the size of one pixel in world units (design pixels on screen). Match the pixel size of "
               "the art (a 4x "
               "scaled game: 4). Default 1.")
        .range(0.001f, 1000)
        .field("palette", &ParticleEmitter::palette,
               "Pixel mode: the colours to snap to, [\"#1a1c2c\", \"#b13e53\", \"#ffcd75\"]; the alpha of a particle "
               "is kept. [] (default) "
               "= the project's palette (assets.json style.palette); with neither, colours are only snapped in alpha "
               "steps.")
        .elements("color")
        .field("seed", &ParticleEmitter::seed,
               "0 (default): the random run is derived from the entity's stable id. Another number gives another run, "
               "and the same number "
               "always the same one, on every platform. Read when the emitter first appears.")
        .asset_field("material", &ParticleEmitter::material, "material",
                     material_doc_2d("ParticleEmitter",
                                     "every particle and its trail (one material per emitter: all its particles batch "
                                     "together, whatever their colour, size or age)")
                         .c_str())
        .field("materialParams", &ParticleEmitter::materialParams, material_params_doc_2d().c_str())
        .field(
            "reactive", &ParticleEmitter::reactive,
            "0..1 (default 1): how much the temporal antialiasing and the temporal upscaler "
            "(PostProcess.temporalAAEnabled, "
            "render.upscaler \"temporal\") trust this emitter's particles and trails over their history. Particles are "
            "blended and carry no motion vector of their own, so a fast or fading one would leave a smeared trail in "
            "the "
            "resolved picture; the renderer writes this value, times the particle's coverage, into a reactive mask "
            "that "
            "makes the resolve use the current frame there (PostProcess.temporalAAReactiveScale scales it). 0: the "
            "particles are resolved like the rest of the picture (slow, soft smoke may look smoother). Nothing changes "
            "without a temporal effect.")
        .range(0, 1);
}

// Feature::Mesh3D
static void register_meshes_and_lights(TypeRegistry& r) {
    // --------------------------------------------------------------- 3D ---
    r.add<Billboard>(
         "Billboard",
         "Puts the Sprite of the same entity in a 3D scene: a flat cutout that the 3D Lights light (ambient, the sun "
         "with its shadows, point and spot lights), that the meshes hide by depth and that casts a shadow of its alpha "
         "shape. The entity needs a Sprite (texture, region or SpriteAnimator frame, size, pivot, flipX/flipY, "
         "pixelArt, colour and emissive are read from it) and a perspective Camera. The Sprite then draws only "
         "through the mesh pipeline, so its 2D-only fields do nothing: `layer`, `space`, `blend`, `lit`, `normalMap`, "
         "`material`, `skew`, mesh grids, 9-slice and SpriteFx, and the alpha of `color` (the cutout is hard; a "
         "texel is drawn or not). The Transform places the pivot of the sprite and its scale multiplies the size "
         "(docs/rendering/RENDERING_BILLBOARDS.md, \"Sprites in 3D (billboards)\"). Needs the Mesh3D feature.",
         "3D")
        .enum_field("mode", &Billboard::mode, {"none", "spherical", "cylindrical"},
                    "How the sprite turns toward the camera. none: a flat quad in the plane of the entity's own "
                    "Transform (its rotation applies). spherical: always faces the camera, tilting with it. "
                    "cylindrical (default): turns about the world's Y axis only, so it stays upright like a tree or "
                    "a character seen from above. Spherical and cylindrical ignore the entity's rotation (its "
                    "position and scale still apply).")
        .field("alphaCutoff", &Billboard::alphaCutoff,
               "0..1: texels of the sprite with an alpha below this are not drawn and cast no shadow; the others "
               "are fully opaque. Default 0.5. A soft edge needs a higher or lower value to look right.")
        .range(0, 1)
        .field("castShadows", &Billboard::castShadows,
               "true (default) = the sprite shadows the scene, with the shape of its alpha cutout. Needs a light that "
               "casts shadows.")
        .field("receiveShadows", &Billboard::receiveShadows,
               "true (default) = the shadows of the scene darken the sprite.")
        .field("unlit", &Billboard::unlit,
               "true = the lights do not shade the sprite: it shows its texture colour (and emissive) as it is. "
               "Default false.")
        .field("pixelsPerUnit", &Billboard::pixelsPerUnit,
               "When the Sprite's `size` is [0, 0], the sprite measures its region (or its whole texture) in pixels "
               "divided by this, in world units: 100 (default) makes a 64x128 image 0.64 x 1.28 units. 0.001..100000. "
               "Ignored when `size` is set.")
        .range(0.001f, 100000);

    r.add<VoxelVolume>(
         "VoxelVolume",
         "A grid of cubes (a voxel model) drawn in 3D that the game can dig into. It shows the `*.voxel.json` document "
         "named by `document` (docs: fa/scene/voxel_doc.h; the voxel.* commands edit it). While `voxels` is empty the "
         "volume IS its document and a scene stores only the path. The first edit by the game (voxel.dig, "
         "voxel.set_at, "
         "...) copies the document's frame into `voxels` and `sizeX/Y/Z`, and from then on the cells are saved with "
         "the "
         "scene and a save keeps the holes. The document's `pivot` point (in cells) sits at the entity's origin, so "
         "the "
         "transform moves, turns and scales the volume around it; one "
         "cell is `voxelSize` world units. Needs the Mesh3D feature.",
         "3D")
        .asset_field(
            "document", &VoxelVolume::document, "any",
            "Project-relative path of the *.voxel.json document the volume shows (e.g. "
            "\"assets/models/castle.voxel.json\"). Its palette colours the cells whatever `voxels` holds. Empty "
            "= no volume, unless `voxels` holds cells (then the palette is the default one).")
        .field("frame", &VoxelVolume::frame,
               "Which animation frame of the document shows while `voxels` is empty (0 = the first). A number past the "
               "last "
               "frame shows the last. Once `voxels` holds cells it is the game's own copy of one frame and `frame` no "
               "longer changes it.")
        .range(0, 255)
        .field("voxelSize", &VoxelVolume::voxelSize,
               "World units of one cell side. 0 (default) = the document's `voxelSize`. 0..1000.")
        .range(0, 1000)
        .field(
            "smooth", &VoxelVolume::smooth,
            "true: the surface is meshed with marching cubes, so the blocks look like rounded terrain or clay. false "
            "(default): flat-faced blocks with their faces merged. Changing it rebuilds the mesh.")
        .field("collision", &VoxelVolume::collision,
               "true: the volume is static ground: a few large boxes per 32-cell chunk cover its solid cells, and "
               "together they are one static triangle-mesh collider of the entity (no Collider3D needed; one that has "
               "its own Collider3D keeps that one, and so does a Terrain3D with collision on the same entity: the "
               "volume then does not collide and a warning says so, put it on its own entity). Only the box faces "
               "that show are in the mesh. A chunk that changes gets its boxes and its piece of the mesh again, "
               "and only the sleeping bodies near it wake. A RigidBody3D that is not static on the entity is "
               "refused. false (default): the volume has no collider of its own. Needs the Physics3D feature.")
        .field("castShadows", &VoxelVolume::castShadows,
               "true (default) = the volume shadows the scene. Needs a light that casts shadows.")
        .field(
            "lodDistances", &VoxelVolume::lodDistances,
            "Camera distances in metres, ascending, from which the volume is drawn with coarser cells: past the first "
            "distance 2 x 2 x 2 cells are merged into one, past the second 4 x 4 x 4, and so on. The distance is "
            "from the camera to the volume's box (0 while the camera is inside it) and the whole volume uses one "
            "level, so chunks never meet at different resolutions. [] (default) = always full detail. At most 4 "
            "distances. A flat array of "
            "numbers, e.g. [40, 120]. The more distances, the more chunks an edit "
            "near a chunk border re-meshes (the margin is 2^n cells for blocks and 3 x 2^n for smooth, n = the "
            "number of distances).")
        .field(
            "sizeX", &VoxelVolume::sizeX,
            "Cells along x of `voxels`. 0 while `voxels` is empty. A system fills it with the first edit; set it with "
            "sizeY, sizeZ and `voxels` together when you write the cells yourself.")
        .range(0, kVoxelMaxSide)
        .field("sizeY", &VoxelVolume::sizeY, "Cells along y of `voxels` (up). 0 while `voxels` is empty.")
        .range(0, kVoxelMaxSide)
        .field("sizeZ", &VoxelVolume::sizeZ,
               "Cells along z of `voxels` (towards the viewer). 0 while `voxels` is empty.")
        .range(0, kVoxelMaxSide)
        .field(
            "voxels", &VoxelVolume::voxels,
            "The game's own copy of the cells: sizeX * sizeY * sizeZ palette indices (0 = empty, 1..255 = a colour of "
            "the "
            "document's palette), one Y slice after the other, each slice row by row: the cell (x, y, z) is at index x "
            "+ "
            "sizeX * (z + sizeZ * y). [] (default) = the volume shows its document and the scene file holds only the "
            "path; a scene saved after a dig holds the whole array (up to 16 Mi cells, so a big volume makes a big "
            "scene file). Stored as a byte array (a script reads it as a Uint8Array copy); the length must equal "
            "sizeX * sizeY * sizeZ.");

    r.add<LevelGeometry>(
         "LevelGeometry",
         "A level made of brushes (a greybox: boxes, wedges, cylinders, stairs, arches and extruded polygons that add "
         "solid or cut it away) drawn in 3D. It shows the `*.level.json` document named by `document` (docs: "
         "fa/scene/level_doc.h and modeling-levels; the level.* commands and the editor's Level tools edit it). The "
         "level is built in columns of the document's `cellSize` metres: a change rebuilds only the columns it "
         "touches, and the camera draws only the ones in view. The entity's transform moves, turns and scales the "
         "whole "
         "level. Needs the Mesh3D feature.",
         "3D")
        .asset_field("document", &LevelGeometry::document, "any",
                     "Project-relative path of the *.level.json document the component shows (e.g. "
                     "\"assets/levels/hall.level.json\"). Empty = nothing to build.")
        .field("enabled", &LevelGeometry::enabled,
               "true (default): the level is built, drawn and collided. false: nothing is built and what was built is "
               "released.")
        .enum_field(
            "collision", &LevelGeometry::collision, {"none", "mesh"},
            "What the solid does to physics. \"mesh\" (default): every built column is a static triangle-mesh "
            "collider of the entity (no Collider3D needed). \"none\": the level only shows. Needs the Physics3D "
            "feature for \"mesh\".")
        .field("occluders", &LevelGeometry::occluders,
               "true: every built column is also an occluder of the culling, so what stands behind a wall of the level "
               "is not drawn. false (default): the level hides nothing. Costs a little per column; worth it for rooms "
               "and corridors.")
        .field("castShadows", &LevelGeometry::castShadows,
               "true (default) = the level shadows the scene. Needs a light that casts shadows.")
        .field("lightmapScale", &LevelGeometry::lightmapScale,
               "Lightmap density of the level, as a multiple of the project's default texels per metre. 0 = the level "
               "takes no lightmap; 1 (default) = the default density. 0..16. Kept for the lightmap bake of the level; "
               "nothing reads it yet (level.bake's unwrap does not depend on it).")
        .range(0.0f, 16.0f)
        .field("guideEntity", &LevelGeometry::guideEntity,
               "The character whose jump height and reach the editor draws as guides over the level (a "
               "CharacterController3D entity). Empty (default) = the first CharacterController3D in the scene.")
        .field("baked", &LevelGeometry::baked,
               "Project-relative folder written by level.bake (e.g. \"assets/levels/hall\"): one .glb per column with "
               "lightmap UVs. While that bake is fresh (every column's hash matches the document) the level draws "
               "those files instead of the live meshes; a stale or missing bake falls back to the live build with one "
               "warning. The collider and the occluders are always built live from the document. Empty (default) = "
               "built live from `document`.");

    r.add<MeshRenderer>("MeshRenderer",
                        "Draws a 3D mesh with a PBR material (GGX highlights, sky reflections, normal maps; glTF "
                        "materials are read). Needs a perspective Camera and (unless unlit) "
                        "a Light to be visible.",
                        "3D")
        .field(
            "mesh", &MeshRenderer::mesh,
            "Built-in shape name (\"cube\", \"sphere\", \"plane\", \"cylinder\", \"capsule\", \"cone\", \"quad\") or a "
            "project-relative path to a .gltf/.glb model (e.g. \"assets/models/ship.glb\"), or the `id` (\"mesh:3\") "
            "of a "
            "procedural mesh a script made with mesh.create() (it lives as long as the scene: a scene load releases "
            "it).")
        .asset_field(
            "texture", &MeshRenderer::texture, "texture",
            "Base color texture. Empty = none (or the glTF material). \"target:<name>\" shows the live picture of the "
            "Camera whose `renderTarget` is that name (a screen, a mirror, the page of a book; docs/RENDERING.md, "
            "\"Render targets\"). A pointer over the mesh reaches the Interactables of that camera.")
        .asset_field(
            "normalMap", &MeshRenderer::normalMap, "texture",
            "Tangent-space normal map (glTF convention: +Y up, the usual blue-ish image) that adds small-scale relief "
            "without more triangles. Empty = none (or the glTF material's normalTexture). Replaces the glTF one when "
            "set. Takes \"target:<name>\" like `texture`.")
        .field("normalScale", &MeshRenderer::normalScale, "How strong the normal map is: 0 = flat, 1 = as authored.")
        .range(0, 4)
        .field("color", &MeshRenderer::color, "Base color, multiplied with the texture.")
        .field(
            "tint", &MeshRenderer::tint,
            "Per-entity color [r,g,b,a] multiplied into the material's base color (after `color`, the texture and "
            "the glTF material). Default white = no change. Only r, g and b are used: the alpha is ignored (`color`'s "
            "alpha does the transparency). Unlike `color`, a different tint does not split instanced batches: many "
            "entities with the same mesh, material and color but different tints still draw in one call, skinned "
            "ones included, so this is the field for varying a crowd. Chosen in sRGB like `color` (converted in linear "
            "scenes). Ray-traced reflections and GI, lightmap bakes and HLOD merges apply it. A custom `mode: "
            "\"full\"` shader receives it as `fa_inst_tint` and applies it only if its code does (so it can differ "
            "from the "
            "reflections). Entities drawn alone (morph targets, lightmaps) are never instanced: for them it is just a "
            "color multiplier. A `flash` (game feel) replaces the shaded color after the tint, so a full flash hides "
            "it; flash is raster only, so ray-traced reflections and GI ignore it and show the tint.")
        .field("metallic", &MeshRenderer::metallic,
               "0 = plastic/stone, 1 = metal. glTF models use their own metallic value and metallicRoughnessTexture "
               "instead.")
        .range(0, 1)
        .field("roughness", &MeshRenderer::roughness,
               "0 = mirror-smooth, 1 = fully rough/matte. glTF models use their own roughness and "
               "metallicRoughnessTexture instead.")
        .range(0, 1)
        .field("emissive", &MeshRenderer::emissive,
               "Light emitted by the surface regardless of lighting (glow). Black = none.")
        .field("emissiveStrength", &MeshRenderer::emissiveStrength,
               "HDR multiplier of the emitted light: `emissive` (and the glTF model's own emissive color) times this. "
               "1 = as written; "
               "above 1 the glow is brighter than white, which a color array cannot say (an array with a channel over "
               "1 is read "
               "as 0..255), and with `PostProcess.bloomEnabled` it makes a bigger, brighter halo. The screen still "
               "shows at most "
               "white. "
               "Meshes that differ only here are not drawn in the same batch.")
        .range(0, 100)
        .field("unlit", &MeshRenderer::unlit, "true = ignore lighting and draw the flat base color.")
        .field("castShadows", &MeshRenderer::castShadows, "Cast shadows from shadow-casting lights.")
        .field("receiveShadows", &MeshRenderer::receiveShadows, "Receive shadows from shadow-casting lights.")
        .field("uvScale", &MeshRenderer::uvScale, "Texture tiling [u, v]; 2 repeats the texture twice.")
        .asset_field(
            "displacementMap", &MeshRenderer::displacementMap, "texture",
            "Height map that builds real geometry: project path of an image (a 16-bit PNG keeps its 16 bits), or \"\" "
            "(default) for none. A static mesh is subdivided where the map has detail and its surface moves along the "
            "smooth normal by (value - displacementMiddle) * displacementScale, so the silhouette, the shadows and ray "
            "tracing show the relief. Read with the uv and uvScale of `texture`. Not for skinned or morphed models nor "
            "for a `material` with vertex(). docs/assets/ASSETS_DISPLACEMENT.md.")
        .enum_field("displacementChannel", &MeshRenderer::displacementChannel, {"r", "g", "b", "a"},
                    "The channel of displacementMap that holds the height. A greyscale picture has it in r, g and b.")
        .field("displacementScale", &MeshRenderer::displacementScale,
               "Metres of the model (before Transform scale) between the values 0 and 1 of displacementMap. Negative "
               "digs where the map is bright; 0 = no displacement.")
        .range(-100, 100)
        .field(
            "displacementMiddle", &MeshRenderer::displacementMiddle,
            "The value of displacementMap that leaves the surface where it is: 0.5 (default) moves both ways, 0 only "
            "outwards.")
        .range(0, 1)
        .field("displacementError", &MeshRenderer::displacementError,
               "How far the built geometry may be from the map, in metres of the model. 0 (default): a hundredth of "
               "displacementScale. Lower makes more triangles, up to the project's render.displacementTriangles.")
        .range(0, 100)
        .asset_field(
            "material", &MeshRenderer::material, "material",
            "Project-relative path of a custom material, a *.material.json file (e.g. "
            "\"materials/water.material.json\"), "
            "or \"\" (default) for the standard PBR material. The material file names a GLSL snippet whose surface() "
            "changes what the standard material computed (albedo, alpha, normal, emission...) and whose optional "
            "vertex() "
            "moves the vertices (it can sample the material's textures), and declares its params, textures, lighting "
            "(pbr, unlit, or custom: the snippet's light() shades each light) and alphaMode (opaque, clip "
            "or blend). The `material.info` command lists a material's params and textures; `shader.compile` compiles "
            "it "
            "and reports errors with file:line. The material's alphaMode wins over color.a < 1; `unlit` true forces "
            "unlit lighting. A material that does not compile draws magenta and logs why. Guide with worked examples: "
            "docs/SHADERS.md (`factoria docs read shaders`).")
        .field("materialParams", &MeshRenderer::materialParams,
               "Per-entity overrides of the material's params and textures, as an object keyed by the name declared in "
               "the "
               "material file: numbers for float params, arrays for vectors and colors ([r, g, b, a]), "
               "project-relative paths "
               "for textures (a path, or \"target:<name>\" for the live picture of a render-target camera). Example: "
               "{\"glow\": [1, 0.2, 0, 1], \"mask\": \"textures/leaf.png\"}. Unnamed params keep the "
               "material's defaults. A material that declares \"buffers\" takes the id of a compute buffer for each, "
               "as an "
               "integer: {\"particles\": 3} (see instances). An entity without overrides batches with the others that "
               "share the "
               "material.")
        .field(
            "materialColors", &MeshRenderer::materialColors,
            "Per-material colours of a glTF model, an object keyed by glTF material name: {\"Body\": [0.2, 0.8, 0.7, "
            "1]}. "
            "The colour REPLACES that material's baseColorFactor on its sub-meshes (the texture still multiplies it) "
            "and "
            "`color` still multiplies the result, so `color` stays the tint of the whole model. Materials not named "
            "keep "
            "their own colour. Names come from the model (the sub-mesh keeps its material name from import); `factoria "
            "validate` checks them and suggests the right one for a typo. Ignored by built-in shapes. Entities that "
            "differ "
            "only in materialColors are drawn in separate batches.")
        .field("materials", &MeshRenderer::materials,
               "Materials per part of a glTF model, an object keyed by glTF material name: {\"Hair\": "
               "\"materials/hair.material.json\"}. The sub-meshes of a named material are drawn with that "
               "*.material.json, the others with `material`. Each distinct file is a draw of its own, and "
               "`materialParams` applies to all of them. Not lightmapped. An entry that is not a text, a \"sprite\", "
               "\"sky\", \"post\" or \"compute\" material, or a material with buffers is drawn with the engine's "
               "shader. `factoria validate` checks the names and the files. Ignored by built-in shapes.")
        .elements("string")
        .field("lods", &MeshRenderer::lods,
               "Lower-detail meshes the renderer swaps in with distance, an array ordered from the nearest: "
               "[{\"mesh\": \"assets/models/lamp.lod1.glb\", \"distance\": 12}, {\"mesh\": "
               "\"assets/models/lamp.lod2.glb\", \"distance\": 30}]. "
               "From the camera distance (metres, between the camera and the entity's origin) of an entry on, that "
               "mesh is drawn instead of `mesh`; "
               "farther entries win. `mesh` itself is the full-detail one. `model.bake` writes these files and the "
               "prefab that sets this field when a "
               "model document has gameReady.lods (docs/MODELING.md). An entry that is not an object with a `mesh` "
               "string and a `distance` number is "
               "ignored. Colliders and picking keep using `mesh`. Entities that differ only in their LOD are drawn in "
               "the batch of the mesh they show. With lodMode \"screenSize\" an entry takes {\"mesh\": ..., "
               "\"screenSize\": 0.25} instead of `distance`: the screen size 0..1 (see lodMode: the bounding sphere's "
               "diameter over the height of the view at that distance), below which that mesh replaces the one "
               "before it (entries ordered from the largest screenSize to the smallest). The camera of the main view "
               "chooses the level, and the shadows and the probe and GI captures draw the level it chose; a "
               "split-screen camera chooses for its own view. With lodCrossFade above 0 the switch fades (see "
               "lodCrossFade).")
        .elements("object")
        .field(
            "instances", &MeshRenderer::instances,
            "0 (default) = a normal draw of the mesh. N > 0 = ONE draw of N instances of the mesh, whose data the "
            "material reads from compute buffers (the material declares \"buffers\", and materialParams gives the id "
            "of a compute buffer for each: {\"particles\": 3}; docs/shaders/SHADERS_COMPUTE.md, \"Drawing from a "
            "compute buffer\"). The material's vertex() gets the instance number as fa_instance_index (0..N-1) and "
            "places each instance; the entity's Transform is the base every instance is placed relative to (fa_model "
            "in a full shader). Every buffer the material reads must hold at least N elements (otherwise the entity "
            "is not "
            "drawn and the log says why), and N is at most 16777216: size the buffers for it. The instances cast "
            "shadows and enter the depth "
            "prepass like the mesh does; an entity with instances is drawn on its own and never batched with others. "
            "Needs a material with buffers, on Metal, D3D11 or OpenGL 4.3 (not GLES3, WebGL2 or macOS OpenGL); "
            "with another material, or none, instances > 0 draws nothing and logs why.")
        .range(0, kMaxMeshInstances)
        .field(
            "instanceBounds", &MeshRenderer::instanceBounds,
            "For a material with buffers only: the half-extent, in the entity's local metres, of the box around the "
            "entity that "
            "holds every instance (the instances are placed by the GPU, so the CPU cannot know where they are). The "
            "entity is skipped, with its shadows, when that box (scaled by the Transform) is outside the camera's "
            "view. 0 (default) = never culled by the camera, always drawn: safe, but it costs GPU time for an entity "
            "that is off screen.")
        .range(0, 1000000)
        .field("lightmapScale", &MeshRenderer::lightmapScale,
               "Resolution of this mesh in the baked lightmap, as a multiple of the scene's lightmap density (1 = the "
               "scene's). The lightmap.bake command gives the mesh that many texels per metre of its surface "
               "(16 per metre times this, capped by the page size); 0 keeps it out of the bake, and an entity the "
               "bake left out is lit as without a lightmap. Has no effect on its own: the bake writes the result into "
               "the scene's lightmap manifest (SceneSettings.lightmaps, docs/rendering/RENDERING_LIGHTMAPS.md, "
               "\"Baking\").")
        .range(0, 100)
        .field("contributeGI", &MeshRenderer::contributeGI,
               "Whether the surface bounces light onto others in a lightmap bake and in the realtime global "
               "illumination. No effect yet: M73.4 brings the bake and M73.5 the realtime GI.")
        .field("receiveGI", &MeshRenderer::receiveGI,
               "Whether the surface is lit by the baked lightmap (when the manifest of SceneSettings.lightmaps has an "
               "entry for this entity: the baked irradiance replaces the ambient light and the sky's diffuse "
               "light, and lights with mode baked are skipped on it). false = the entity ignores its lightmap entry "
               "and is lit in realtime, and a bake leaves it out as a receiver. A mesh with no lightmap entry (a "
               "moving object, lightmapScale 0, a skinned mesh) that stands inside a LightProbeGroup takes the "
               "baked probe light as its ambient light; receiveGI false turns that off too. The realtime global "
               "illumination (M73.5) reads it as well.")
        .field("probeAnchor", &MeshRenderer::probeAnchor,
               "The entity whose world position samples the light probes for this mesh (a character's chest, a "
               "car's centre). Empty (default) = the centre of the mesh's bounds. Only meshes without a lightmap "
               "entry read the probes, see LightProbeGroup. A missing or disabled entity is the same as empty.")
        .field("clearcoat", &MeshRenderer::clearcoat,
               "Strength 0..1 of a clear coat layer over the surface (car paint, lacquer; glTF "
               "KHR_materials_clearcoat). 0 = none. A glTF model with the extension brings its own value; a value here "
               "replaces it.")
        .range(0, 1)
        .field("clearcoatRoughness", &MeshRenderer::clearcoatRoughness,
               "Roughness 0..1 of the clear coat layer (the engine keeps it at 0.05 or more). The default 0.03 leaves "
               "the model's own value.")
        .range(0, 1)
        .field(
            "sheenColor", &MeshRenderer::sheenColor,
            "Colour of the cloth sheen at grazing angles (velvet, satin; glTF KHR_materials_sheen). Black (default) = "
            "no sheen. A colour here replaces the one of a glTF model (KHR_materials_sheen).")
        .field("sheenRoughness", &MeshRenderer::sheenRoughness,
               "Roughness 0..1 of the sheen layer (the engine keeps it at 0.1 or more). The default 0.5 leaves the "
               "model's own value.")
        .range(0, 1)
        .field("anisotropy", &MeshRenderer::anisotropy,
               "Stretch -1..1 of the highlight along the tangent direction (brushed metal, hair; glTF "
               "KHR_materials_anisotropy); 0 = round highlights; negative stretches across the tangent. A value here "
               "replaces the model's own.")
        .range(-1, 1)
        .field("anisotropyRotation", &MeshRenderer::anisotropyRotation,
               "Degrees that turn the direction of the anisotropic stretch around the normal. 0 leaves the model's own "
               "rotation.")
        .range(-360, 360)
        .field(
            "hair", &MeshRenderer::hair,
            "Strength 0..1 of the hair shading, for hair cards and strands: the surface's GGX highlight is replaced by "
            "two highlights shifted along the strand (a white one and a coloured one, hairSecondaryColor) and the "
            "diffuse light wraps softly past the terminator (hairWrap). The strand direction is the mesh tangent "
            "turned by anisotropyRotation (90 for a card whose strands run along the V of its UVs), or the normal "
            "map's RG with hairFlowMap. It is lit by every light, the sky and the probes like any other surface "
            "(an area light gives the plain diffuse and specular). 0 (default) = off, the same picture as without "
            "the field. A glTF model's own factors (material extras factoriaHair) are replaced field by field by the "
            "fields here that are not at their default; a model whose material has extras.factoriaHair keeps its hair "
            "when this field is 0 (0 is the default, not an off switch), so turning it off means editing the model's "
            "material.")
        .range(0, 1)
        .field("hairShift", &MeshRenderer::hairShift,
               "Where the primary (white) highlight of the hair sits along the strand, -1..1: the tangent is tilted "
               "toward the normal by this much, so a negative value moves the highlight toward the root and a positive "
               "one toward the tip. The default -0.1 leaves the model's own value. Has an effect only when hair is "
               "above 0.")
        .range(-1, 1)
        .field(
            "hairSecondaryShift", &MeshRenderer::hairSecondaryShift,
            "Where the coloured secondary highlight sits along the strand, -1..1, like hairShift (the secondary one "
            "is also broader). The default 0.2 leaves the model's own value. Has an effect only when hair is above 0.")
        .range(-1, 1)
        .field("hairSecondaryColor", &MeshRenderer::hairSecondaryColor,
               "Colour of the secondary highlight of the hair (usually the hair's own colour, lightened); the primary "
               "highlight is always white. White (default) leaves the model's own value. Has an effect only when hair "
               "is above 0.")
        .field("hairWrap", &MeshRenderer::hairWrap,
               "How far the diffuse light wraps past the terminator on hair, 0..1: 0 is Lambert, 1 lights the whole "
               "sphere of directions (soft, scattered look); the wrap is scaled by hair, so a hair of 0 wraps "
               "nothing. The default 0.3 leaves the model's own value. Has an effect only when hair is above 0.")
        .range(0, 1)
        .field("hairFlowMap", &MeshRenderer::hairFlowMap,
               "true = the RG channels of the normal map (the MeshRenderer.normalMap or the model's normalTexture) are "
               "the strand direction in the tangent frame (0.5, 0.5 = zero; the blue channel is not read) and the "
               "normal is NOT bent by the map. false (default) = the strand follows the mesh tangent and the normal "
               "map bends the normal as usual (a model whose material extras say flowMap true keeps it). The mesh "
               "shader has no spare texture unit for a map of its own. Has an "
               "effect only when hair is above 0.")
        .field("leafTransmission", &MeshRenderer::leafTransmission,
               "Light through leaves, 0..1: how much of the sun and of the local lights behind a two-sided leaf shows "
               "on the side the camera sees (foliage, grass, petals; use it on a doubleSided material). The light is "
               "tinted by the albedo and leafTransmissionColor, fades with leafBacklightFalloff when the camera "
               "looks away from the light, and is shadowed like the light itself. 0 (default) = off, the same "
               "picture as without the field. A glTF model's own factors (material extras factoriaLeaf, or `leaf` in "
               "a model document's material) are replaced field by field by the fields here that are not at their "
               "default; a model whose material has extras.factoriaLeaf keeps its transmission when this field is 0 "
               "(0 is the default, not an off switch), so turning it off means editing the model's material. Costs "
               "nothing on a mesh that has none; the graphics preset's vegetationQuality turns it off below "
               "`full`. Not shown by the path tracer or the ray tracing kernels; a \"custom\" lighting draws "
               "none of it.")
        .range(0, 1)
        .field("leafTransmissionColor", &MeshRenderer::leafTransmissionColor,
               "Tint of the light that passes through the leaf (a yellow green gives the glow of a sunlit leaf), "
               "multiplied by the albedo. White (default) leaves the model's own value; the albedo alone tints the "
               "light then. Has an effect only when leafTransmission is above 0.")
        .field("leafBacklightFalloff", &MeshRenderer::leafBacklightFalloff,
               "How fast the glow of the transmitted light dies off, 0..16, when the camera does not look straight "
               "toward the light: the exponent of the cosine between the view ray and the light direction. 0 glows "
               "from every angle, 2 (default; it also leaves the model's own value) a soft glow, 8 a tight one "
               "around the light. Has an effect only when leafTransmission is above 0.")
        .range(0, 16)
        .field("specular", &MeshRenderer::specular,
               "Strength 0..1 of the specular reflection of a non-metal surface (glTF KHR_materials_specular); 1 = the "
               "usual look; 0 removes the reflection, and with ior 1.5 the reflectance at normal incidence is 4% x "
               "specular. "
               "Another value replaces the model's own.")
        .range(0, 1)
        .field("ior", &MeshRenderer::ior,
               "Index of refraction, 1..3 (glTF KHR_materials_ior): 1.5 is glass and plastic, 1.33 water, 2.4 "
               "diamond. It sets the reflectance of a non-metal at normal incidence, ((ior - 1) / (ior + 1))^2 (1.5 = "
               "4%). "
               "Another value replaces the model's own.")
        .range(1, 3)
        .field("transmission", &MeshRenderer::transmission,
               "How much light 0..1 passes through the surface instead of reflecting, as glass does (glTF "
               "KHR_materials_transmission). 0 = opaque. The mesh is drawn after the opaque ones (like a blended mesh) "
               "and shows "
               "the opaque picture behind it, refracted and blurred by roughness "
               "(docs/rendering/RENDERING_TRANSMISSION.md).")
        .range(0, 1)
        .field("thickness", &MeshRenderer::thickness,
               "Metres the light travels inside the volume of a transmissive surface (glTF KHR_materials_volume). "
               "0 = a thin surface (no tint, no offset of the refraction); the thicker, the more the refraction shifts "
               "the "
               "picture behind and the more attenuationColor tints it. It is in world metres, not scaled by the "
               "entity's scale.")
        .range(0, 1000)
        .field("attenuationColor", &MeshRenderer::attenuationColor,
               "Colour the light takes after travelling attenuationDistance inside the volume (tinted glass, "
               "liquids), with attenuationDistance. White (default) = no tint.")
        .field("attenuationDistance", &MeshRenderer::attenuationDistance,
               "Metres of travel inside the volume at which the light has the colour attenuationColor. 0 (default) = "
               "the volume does not tint the light (glTF infinity reads as 0).")
        .range(0, 100000)
        .field("volumePriority", &MeshRenderer::volumePriority,
               "Ray tracing: which of two overlapping glass volumes (thickness > 0) is there, the higher number; with "
               "equal numbers the one the ray went into last. Give the liquid of a glass more than the glass, and "
               "overlap them a little, so no gap of air shows between them. Translucency and path tracer only.")
        .range(0, 255)
        .field("solidShadow", &MeshRenderer::solidShadow,
               "true makes this transmissive or translucentShadow mesh block the light whole, like an opaque one, with "
               "ray traced shadows and with shadow maps. False (default) lets the light of the sun and of 3 local "
               "lights through glass in its colour (baseColor times transmission, and the attenuation of a volume). "
               "Nothing changes for a mesh with transmission 0 and no translucentShadow.")
        .field("translucentShadow", &MeshRenderer::translucentShadow,
               "With shadow maps (no ray tracing), a blended mesh (its material's alphaMode \"blend\", or an alpha "
               "below 1 without a material) casts a shadow that lets light through: its colour times its alpha are "
               "taken from the light, so several multiply in any order. False (default): a solid shadow. It needs "
               "castShadows; opaque meshes and glass (transmission above 0, which does this by itself) ignore it.")
        .enum_field("cutoutShadow", &MeshRenderer::cutoutShadow, {"hard", "soft", "auto"},
                    "The shadow-map shadow of a cut-out mesh (leaves, hair cards, fences: alphaMode \"clip\", glTF "
                    "MASK). hard (default) = the holes are cut at alphaCutoff. soft = the cut varies over the mesh's "
                    "surface around alphaCutoff and the light's shadow filter averages it, so the shadow follows the "
                    "alpha and does not crawl as the camera moves; it is smoothest with soft shadows. auto = soft "
                    "where the picture smooths the edges with alpha to coverage (a model's own cut-out parts with "
                    "MSAA), hard elsewhere. Nothing changes for a mesh without cut-out parts, nor for a light traced "
                    "with rays.")
        .field("subsurface", &MeshRenderer::subsurface,
               "Strength 0..1 of the screen-space subsurface scattering (skin, wax, marble): the diffuse light "
               "of the surface is blurred over subsurfaceRadius metres, so light that enters the lit side leaves "
               "the shadow side softly, and the specular stays sharp. 0 (default) = none and no extra cost. Drawn "
               "for opaque meshes with the engine's own material program; see docs/rendering/RENDERING_LIGHTING.md.")
        .range(0, 1)
        .field("subsurfaceRadius", &MeshRenderer::subsurfaceRadius,
               "Metres the diffuse light spreads inside the surface, for the colour channel with the widest "
               "spread (subsurfaceColor 1): about 0.005..0.02 for skin, 0.02..0.06 for wax. Clamped to 0..0.5. "
               "Has an effect only when subsurface is above 0.")
        .range(0, 0.5f)
        .field("subsurfaceColor", &MeshRenderer::subsurfaceColor,
               "How far each colour channel spreads, relative to subsurfaceRadius: red 1.0 and green and blue "
               "lower give the red glow of skin (default 1, 0.4, 0.25); white scatters every channel the same "
               "(marble). Alpha is ignored. Has an effect only when subsurface is above 0.")
        .field("receiveDecals", &MeshRenderer::receiveDecals,
               "true (default): the Decal components whose box reaches this mesh paint it. false: decals skip it "
               "(a character that must stay clean, a mesh drawn by a custom shader that does not call "
               "fa_apply_decals). Drawn since M73.5b.")
        .field("decalLayer", &MeshRenderer::decalLayer,
               "0..15: the layer of this mesh for decals. A Decal draws on it when bit decalLayer of its `layers` "
               "mask is set (a `layers` of 0 matches every layer). Drawn since M73.5b.")
        .range(0, 15)
        .field("inGroundTexture", &MeshRenderer::inGroundTexture,
               "For a static mesh lying on a terrain with groundTexture on (a road, a path, a painted patch): it is "
               "composed once into the terrain's texture, seen from above, instead of drawn by itself. The faces that "
               "look down are not composed; its colour, normal, roughness, metallic and occlusion are. A composed "
               "mesh casts no shadow and rays (shadows, reflections, GI) do not see it, as they do not see the "
               "terrain. An unlit, glowing, blended, skinned or virtual textured mesh, one with levels of detail or a "
               "custom material and one whose centre is over no such terrain are drawn by themselves as before. Moving "
               "or changing it "
               "recomposes the pages under it. Default false (docs/rendering/RENDERING_GROUND.md).")
        .field("groundBlend", &MeshRenderer::groundBlend,
               "Metres: for a mesh standing on a terrain with groundTexture on, its colour, normal and roughness fade "
               "into the ground's over this height above it, so a rock or a wall meets the ground without a hard "
               "edge. 0 (default) = off. Not with a custom material, blending or an emissive texture "
               "(docs/rendering/RENDERING_GROUND.md).")
        .range(0, 100)
        .field(
            "lightChannels", &MeshRenderer::lightChannels,
            "Bit mask of the light channels of this mesh, bits 0..7 (1 = channel 0, 2 = channel 1, 4 = channel 2 ..."
            "; -1 = every channel): a Light lights the mesh only when its lightChannels share a bit with it. Default "
            "1, the channel every light is on by default. 0 = no light reaches it (ambient, sky, emissive and "
            "baked light remain). It does not change shadows: the mesh still casts them (castShadows).")
        .range(-1, 255)
        .field("weatherResponse", &MeshRenderer::weatherResponse,
               "0..1: how much the Weather's look shows on this mesh (default 1). The engine's lit shader darkens a "
               "porous (not metallic) surface and makes it shinier when it is wet (Weather wetness), and lays snow "
               "white on the faces that look up (snowCover; snow covers the wet); this field scales both, so 0.5 is "
               "half as wet and snowy and 0 turns the look off: use 0 for an indoor prop, water, glass or a mesh "
               "whose colours must not change. An unlit mesh never changes (it draws its colour as it is), and a "
               "material in `full` mode draws its own look (read fa_weather). A material with a surface() and the "
               "engine's own lighting gets the change after surface() runs; with a custom lighting() it sees the "
               "changed Surface. The lightning flash is not scaled: it lights every mesh through the ambient light "
               "and the reflections. With no Weather in the scene nothing changes. Drawn since M109.")
        .range(0, 1)
        .field(
            "windStrength", &MeshRenderer::windStrength,
            "Plants (M111.2b): metres the top of the plant sways by itself in the wind, 0..10, on a mesh that has the "
            "wind channel (the COLOR_1 of the model, which the `tree` op of a model document writes: r = the trunk "
            "weight, g = the branch weight, b = the leaf weight, a = the phase of the branch). The base stays put "
            "and the weight grows toward the crown. 0 (default) = only the scene's wind (sceneWind) moves it. The "
            "GPU moves the vertices, in the colour pass, the shadow maps, the depth prepass and its motion vectors "
            "alike, so there is no cost on a mesh without the channel. The graphics preset's vegetationQuality "
            "chooses the levels: off = none, cheap = the trunk, full = trunk, branches and leaves. The cut-out "
            "parts of an alphaMode \"clip\" glTF material (leaf cards) sway with the rest. A skinned, morphed or "
            "lightmapped mesh, one with a custom material, and the path tracer and ray tracing, stay still. "
            "docs/OUTDOORS.md, \"Wind\".")
        .range(0, 10)
        .field("windFrequency", &MeshRenderer::windFrequency,
               "Plants (M111.2b): swings per second of the trunk's sway, 0..20; the branches swing about 3 times and "
               "the leaves about 7 times faster. Default 0.5. 0 holds the plant still.")
        .range(0, 20)
        .field("sceneWind", &MeshRenderer::sceneWind,
               "Plants (M111.2b): how much the scene's wind (SceneSettings.wind, with its gusts, read at the plant's "
               "own place) moves a mesh with the wind channel, 0..4. 1 (default) = the top leans 0.04 m for every m/s "
               "of wind (at most 3 m) and the branches and leaves follow it; 0 = the plant ignores the scene's wind. "
               "With no wind in the scene and windStrength 0 nothing moves.")
        .range(0, 4)
        .field("branchWind", &MeshRenderer::branchWind,
               "Plants (M111.2b): how much the branches swing, 0..4 times the default (1): a swing of about a third "
               "of the plant's own movement, weighted by the branch weight of each vertex and shifted by its phase. "
               "Drawn only with vegetationQuality full.")
        .range(0, 4)
        .field("leafWind", &MeshRenderer::leafWind,
               "Plants (M111.2b): how much the leaves flutter, 0..4 times the default (1): a small fast shake of "
               "2 cm plus a tenth of the plant's own movement, weighted by the leaf weight of each vertex. There is "
               "no flutter while nothing moves the plant. Drawn only with vegetationQuality full.")
        .range(0, 4)
        .field("windStiffness", &MeshRenderer::windStiffness,
               "Plants (M111.2b): 0..1, how much of the sway (the three levels) the plant resists: 0 (default) = "
               "all of it, 0.5 = half, 1 = it stays still. Quantized to steps of 0.05 on the GPU.")
        .range(0, 1)
        .enum_field("lodMode", &MeshRenderer::lodMode, {"distance", "screenSize"},
                    "What the thresholds of `lods` and `impostorDistance` measure. distance (default): metres between "
                    "the camera and the entity's origin, as every scene made before M75 has it. screenSize: the "
                    "diameter of the mesh's world-space bounding sphere divided by the height of the view at that "
                    "distance (2 * d * tan(fovY / 2) in perspective, 2 * orthoSize in orthographic): 1 = as tall as "
                    "the screen, 0.1 = a tenth of it. A fraction, so a threshold means the same at every resolution; "
                    "it does change with the field of view, the zoom and the size of the object. The distance d is the "
                    "one to the entity's origin; the sphere's diameter is the diagonal of the mesh's box (the "
                    "full-detail mesh) times the entity's largest scale. Drawn by the 3D renderer.")
        .field("lodCrossFade", &MeshRenderer::lodCrossFade,
               "Seconds a switch between two LODs (and to the impostor) fades over, as a dithered cross-fade, so the "
               "change does not pop. 0 (default) = a hard switch. 0..5. During the fade both levels are drawn, each "
               "on a complementary screen-space dither (two draws of the entity; renderStats.lodCrossFades counts "
               "them), so a mesh fades by dissolving, with no blending and no sorting. A mesh switches at once, with "
               "no fade, when its material is a full shader, a custom material that is not alphaMode \"clip\" (only "
               "the engine's own program and a clip material have the dither), or when it has subsurface scattering. "
               "The shadow passes draw the new level only. An entity that is fading is "
               "drawn on its own, outside the instanced batch of its mesh. The fade lasts lodCrossFade seconds of the "
               "frame delta and is never part of the simulation; going back to the first level during a fade turns "
               "it round where it stands. `renderer.supports` lodCrossFade is true on every backend.")
        .range(0, 5)
        .asset_field("impostor", &MeshRenderer::impostor, "any",
                     "Project-relative path of a baked impostor (a *.impostor.json that `model.bake_impostor` writes "
                     "next to its atlas): a ring of pictures of the model that a camera-facing quad shows from "
                     "impostorDistance on, for trees and other things that are far away. \"\" (default) = none. A "
                     "missing or invalid file warns once and the last LOD keeps drawing. See docs/BIG_WORLDS_LOD.md, "
                     "\"Impostors\".")
        .field("impostorDistance", &MeshRenderer::impostorDistance,
               "Where the impostor takes over from the last LOD, in the unit of lodMode: metres for distance, a "
               "screen fraction 0..1 for screenSize (the impostor is drawn when the mesh covers LESS than this). "
               "0 (default) = never. Needs impostor; with impostor empty it is ignored and `factoria validate` "
               "warns. 0..100000. The switch cross-fades with the last LOD over lodCrossFade seconds.")
        .range(0, 100000)
        .field("vertexSnap", &MeshRenderer::vertexSnap,
               "Retro 3D (docs/rendering/RENDERING_RETRO3D.md): snaps every vertex to a grid of screen pixels, as "
               "early 3D "
               "consoles did, so a slowly moving model wobbles. The value is the grid's height in pixels (the width "
               "follows the picture's aspect): 240 snaps to the pixels of a 240-line picture, 0 = off, -1 (default) = "
               "inherit SceneSettings.retro3dVertexSnap. -1 or 0..4096. The snap is done in the vertex stage of the "
               "standard mesh program and of custom mesh materials (not of full-shader materials) and is free when "
               "off; the shadow maps are not snapped (renderer.supports retro3d).")
        .range(-1, 4096)
        .enum_field("affine", &MeshRenderer::affine, {"inherit", "off", "on"},
                    "Retro 3D: affine texture mapping, the texture coordinates interpolate linearly across the screen "
                    "instead of across the surface, so a texture swims and bends on a large polygon seen at an "
                    "angle (the look of early 3D consoles); more triangles hide it. inherit (default) = "
                    "SceneSettings.retro3dAffine, off = perspective-correct, on = affine. Free when off; a "
                    "full-shader material is not affected (renderer.supports retro3d).")
        .enum_field("filter", &MeshRenderer::filter, {"inherit", "linear", "nearest"},
                    "Retro 3D: how the textures of the standard mesh surface (base colour, normal, metallic-roughness, "
                    "occlusion and emissive maps; fa_smp in a custom mesh material) are sampled. linear = smooth (the "
                    "look of every scene made before this field), nearest = hard pixels. inherit (default) = "
                    "SceneSettings.retro3dFilter. Both repeat (renderer.supports retro3d).")
        .field("colorDepth", &MeshRenderer::colorDepth,
               "Retro 3D: quantises the lit colour of the mesh to this many bits per colour channel (5 = the 15-bit "
               "colour of early consoles), after lighting and fog. 0 = off, -1 (default) = inherit "
               "SceneSettings.retro3dColorDepth. -1 or 0..8. In a scene with colorSpace linear the quantising is "
               "done on the sRGB-encoded colour, so the steps look the same in both. It happens at the end of the "
               "main mesh pass, before tonemap, exposure and bloom: with PostProcess on the steps of the final "
               "image are not exactly 2^bits, and a colour above 1 (HDR) is clipped before the bloom. For exact "
               "steps on the final image use the posterize post effect. A full-shader material is not "
               "affected (renderer.supports retro3d).")
        .range(-1, 8)
        .enum_field("colorDither", &MeshRenderer::colorDither, {"inherit", "off", "on"},
                    "Retro 3D: a 4x4 ordered (Bayer) dither added before colorDepth quantises, in screen pixels, so "
                    "the steps of a gradient break into a pattern instead of bands. inherit (default) = "
                    "SceneSettings.retro3dColorDither. Only matters where colorDepth is above 0. The same pattern "
                    "every frame.");

    r.add<Light>("Light",
                 "A light source for 3D meshes. A directional light shines along the entity's forward direction (-Z "
                 "rotated by the Transform), point and spot lights shine from the entity's position, an area light "
                 "from a rectangle, disc or tube around it. A view lights with up to 1024 lights at once (32 of them "
                 "directional): each fragment reads only the lights of its cluster. The fields after castShadows "
                 "belong to the lighting of M73; the doc string of each says whether the renderer draws it yet "
                 "(docs/rendering/RENDERING_LIGHTING.md).",
                 "3D")
        .enum_field(
            "type", &Light::type, {"directional", "point", "spot", "area"},
            "directional: sun-like, infinite distance. point: radiates in all directions. spot: cone along forward. "
            "area: a rectangle, disc or tube (`shape`, `size`) that lights with soft highlights and a diffuse "
            "term that follows its extent (linearly transformed cosines; drawn since M73.1b). Far from a surface it "
            "lights like a point light of the same `intensity`; near it, it is bounded, never infinitely bright. "
            "Materials with a lighting() or light() hook and full shaders get it as the light of one point of the "
            "emitter (the nearest to the reflection of the view), not the whole shape.")
        .field("color", &Light::color, "Light color.")
        .field("intensity", &Light::intensity, "Brightness multiplier.")
        .range(0, 1000)
        .field("range", &Light::range, "Point/spot only: distance in meters where the light fades to zero.")
        .range(0.01f, 100000)
        .field("spotAngle", &Light::spotAngle, "Spot only: cone half-angle in degrees.")
        .range(1, 89)
        .field("castShadows", &Light::castShadows,
               "Cast shadows (M73.2). A directional light shadows with cascades (the first one that casts: see "
               "SceneSettings.shadowCascades); a spot light with one perspective map and a point (or area) light with "
               "six, an area light from the centre of its emitter (with shadowFilter pcss the penumbra is as wide "
               "as the emitter: see shadowSoftness), "
               "all in the same atlas (SceneSettings.shadowAtlasSize). The point and spot lights that cast share a "
               "budget per frame: the most important for the camera (brightness, range, distance) keep their maps, get "
               "smaller ones when the atlas is full and lose the shadow when even that does not fit (a warning names "
               "the fix once).")
        .field("innerAngle", &Light::innerAngle,
               "Spot only: half-angle in degrees of the cone inside which the light is at full strength; it fades to "
               "nothing at spotAngle (a larger value is used as spotAngle). 0 (default) = the cone fades as it "
               "does today (a smoothstep of the cosine from the edge of the cone inwards). Drawn since M73.1a.")
        .range(0, 89)
        .enum_field(
            "shape", &Light::shape, {"rectangle", "disc", "tube"},
            "Area lights only: the shape of the emitter. rectangle and disc lie in the entity's X and Y axes and "
            "emit from their front, the side the entity's forward direction points to (nothing behind); a tube "
            "is a line of light along the entity's X axis and emits all around. Drawn since M73.1b.")
        .field("size", &Light::size,
               "[width, height] in metres of a rectangle, [diameter, -] of a disc (x), [length, thickness] of a tube "
               "(area lights); of a directional light with a cookie, the metres one copy of the cookie covers along "
               "the light's X and Y axes (the cookie repeats over the world, starting at the world origin). Other "
               "lights ignore it.")
        .range(0.001f, 1000)
        .asset_field(
            "cookie", &Light::cookie, "texture",
            "A texture the light projects (window blinds, a leaf canopy, a flashlight's shape). A spot light "
            "projects it through its cone (the edge of the cone is the edge of the picture); a directional "
            "light projects it straight along its forward direction, repeated every `size` metres. Its "
            "colour multiplies the light's (premultiplied by its alpha); the texture is resampled to 254 x 254 "
            "texels. A point light projects it all around: the picture is read as an equirectangular panorama (the "
            "centre in the light's forward direction), stored as six faces of 254 texels, so 1024 x 512 or more "
            "is useful. Area lights ignore it (a warning says so once). "
            "Empty = none. Drawn since M73.1b; render.supports lightCookies.")
        .asset_field(
            "function", &Light::function, "material",
            "A light function: a *.material.json of kind \"light\" whose mask() snippet draws the colour of the "
            "light's picture, and may move over time (caustics, a projector, passing clouds, a lamp that flickers). "
            "It is a cookie that is drawn: a spot light projects it through its cone, a directional light repeats it "
            "every `size` metres, a point light reads it all around like a panorama cookie, and it multiplies the "
            "light's colour. It takes the place of `cookie` (give a picture to the function as a texture param "
            "instead). The picture is redrawn only when the light can be seen and the function reads the time "
            "(at most 16 pictures a frame, the oldest first). Area lights ignore it (a warning says so once). "
            "Empty = none. render.supports lightFunctions. Guide: docs/rendering/RENDERING_LIGHT_FUNCTIONS.md.")
        .field("functionParams", &Light::functionParams,
               "Values for the params and textures of `function`, an object keyed by the name declared in the "
               "material file: numbers for float params, arrays for vectors and colors ([r, g, b, a]), "
               "project-relative paths for textures. Example: {\"speed\": 2.5}. Unnamed params keep the material's "
               "defaults. Lights with the same function and the same values share one picture. Ignored while "
               "`function` is empty.")
        .field("lightChannels", &Light::lightChannels,
               "Bit mask of the light channels this light shines on, bits 0..7 (1 = channel 0, 2 = channel 1, 4 = "
               "channel 2 ...; -1 = every channel): it lights a mesh only when the MeshRenderer's (or Terrain's) "
               "lightChannels share a bit with it. Default 1, so a scene that sets no channels is lit as before. It "
               "filters light only: shadows are still cast by every mesh that casts them, and the volumetric fog, "
               "lightmap bakes and ray traced bounces ignore it (docs/rendering/RENDERING_LIGHT_FUNCTIONS.md).")
        .range(-1, 255)
        .asset_field("ies", &Light::ies, "any",
                     "An IES profile (.ies file, LM-63 photometric type C; import it with assets.import) with the "
                     "measured light distribution of a real lamp, on a point or spot light. The profile's nadir "
                     "points along the entity's forward direction. The table is divided by its peak, so `intensity` "
                     "stays the brightness at the brightest direction and the file only shapes the light. Empty = the "
                     "plain distribution. Drawn since M73.1b; render.supports iesProfiles.")
        .field(
            "shadowResolution", &Light::shadowResolution,
            "Texels per side of each shadow map of this light, 0..4096. Directional: per cascade (a value under 128 "
            "is raised to 128, rounded down to a power of two); 0 (default) = the engine picks, 2048 for one cascade "
            "and 1024 for several. Point and spot: per tile (a point light has six, one per face), 64..2048 rounded "
            "down to a power of two; 0 = from the distance to the camera (1024, 512 per face of a point light, "
            "smaller as the camera moves away from the light's range). When the maps do not fit the atlas "
            "(SceneSettings.shadowAtlasSize) the largest are halved, the least important first, down to 128 for "
            "the sun and 64 for the others. With SceneSettings.shadowMethod virtual the sun ignores it, and for "
            "a point, spot or area light it caps the finest level of its pages (rounded up to a power of two from "
            "128; 0 = up to 4096).")
        .range(0, 4096)
        .field(
            "shadowBias", &Light::shadowBias,
            "Depth offset of the shadow test in metres along the light, 0..1, against shadow acne; it grows with "
            "the slope of the surface. 0 (default) = the engine's own bias, 1.5 texels of the map (of the tile at the "
            "surface's distance for a point or spot light).")
        .range(0, 1)
        .field("shadowNormalBias", &Light::shadowNormalBias,
               "Offset along the surface normal, in metres 0..1, against shadow acne on slopes. 0 (default) = the "
               "engine's own, 1.5 texels of the map (of the tile at the surface's distance for a point or spot light).")
        .range(0, 1)
        .enum_field("shadowFilter", &Light::shadowFilter, {"pcf", "hard", "pcss"},
                    "How the edge of the shadow is filtered. pcf (default): a small fixed blur. hard: no filtering, "
                    "the sharpest and cheapest. pcss: a penumbra that grows with the distance to the caster, sized "
                    "by shadowSoftness.")
        .field("shadowSoftness", &Light::shadowSoftness,
               "With shadowFilter pcss: the size of the light for the penumbra, 0..10 (1 = the usual: a sun about 6 "
               "degrees wide; for an area light 1 = the size of its emitter, `size`). 0 = the narrowest penumbra, a "
               "plain PCF of 1.5 texels (use shadowFilter hard for a hard shadow).")
        .range(0, 10)
        .field(
            "shadowDistance", &Light::shadowDistance,
            "How far from the camera, in metres, this light draws shadows. Directional: the end of the last cascade. "
            "Point and spot: the shadow fades out between 75% of this distance and this distance from the camera, "
            "and a light farther away than this plus its range gets no map at all (it costs nothing). 0 (default) = "
            "the scene's SceneSettings.shadowDistance; when that is 0 too, a point or spot light has no limit.")
        .range(0, 100000)
        .enum_field("mode", &Light::mode, {"realtime", "baked", "mixed"},
                    "realtime (default): lit every frame. baked: its light is computed once into the lightmaps "
                    "(lightmap.bake) and an entity lit by a lightmap no longer gets it at run time; an entity with no "
                    "lightmap entry is still lit by it every frame, so nothing goes dark before the bake (with "
                    "castShadows, a point or spot light of this mode gets a shadow map only while a mesh with no "
                    "lightmap is within its range: the lightmapped ones skip it). mixed: "
                    "lit every frame like a realtime light, with shadows (its bounce light in the lightmaps and the "
                    "light probes for moving objects: M73.4c and M73.4d).")
        .field("volumetric", &Light::volumetric,
               "Strength 0..10 of this light's shafts in the volumetric fog: how much of its light the fog scatters "
               "towards the camera (1 = as bright as the light makes a white surface). It only matters with "
               "SceneSettings.volumetricFog on; the light's shadows cut the shafts when castShadows is on. 0 "
               "(default) = no shafts, and a directional light needs a value above 0 too. A camera scatters up to "
               "4 directional lights and its most important point and spot lights (4, 8 or 16 by "
               "SceneSettings.volumetricQuality); stats volumetricLightsDropped counts the others.")
        .range(0, 10)
        .field("contactShadowLength", &Light::contactShadowLength,
               "Metres of the screen-space contact shadow of this light: from every pixel a short ray (12 steps) "
               "marches toward the light through the depth the camera sees, and what it runs into shadows the light, "
               "which adds fine shadows where objects touch the floor or each other, closing the gap a shadow map "
               "leaves at the contact line. 0 (default) = off; 0.1 to 1 is typical, the ray never goes past the "
               "light. It needs SceneSettings.contactShadows on, a GPU that can render the depth prepass "
               "(render.supports contactShadows) and a mesh that receives shadows; it multiplies the light's "
               "shadow, so it also works with a light that has castShadows off. A directional light, a spot and a "
               "point light have it (an area light marches toward the point of its emitter that lights the pixel). "
               "Screen space: only what is in the "
               "picture casts it, not thin objects or things off screen, and transparent meshes neither cast nor "
               "receive it. Custom lighting() hooks get it inside fa_light(n, i) and fa_light_shadow(n, i).")
        .range(0, 10);

    r.add<Decal>(
         "Decal",
         "A texture projected onto the 3D meshes that stand inside the box of this entity: bullet holes, blood, "
         "graffiti, dirt, road markings, the cracks of a wall. The box is the Transform's world matrix applied to a "
         "cube "
         "of side 1 (scale = size in metres); the decal projects along the entity's forward (-Z), its image is upright "
         "when seen from +Z (the top of the image is +Y). Every mesh with receiveDecals inside the box takes it, the "
         "albedo blended over the surface and the normal bent, with no extra geometry and one draw per mesh. Up to "
         "256 decals are drawn at once (the ones that reach the view). It is drawn by the lit forward shaders only: a "
         "mesh drawn by a custom shader must call fa_apply_decals (docs/shaders/SHADERS_LIGHTING.md). Not the same as "
         "the decals of a model's `texturing` section, which bake a picture into the UV texture of one model. The "
         "textures of all the "
         "decals share one atlas; see docs/rendering/RENDERING_DECALS_FOG.md, \"Decals\".",
         "3D")
        .asset_field("albedo", &Decal::albedo, "texture",
                     "The colour texture painted onto the surface (its alpha is the shape of the decal). Empty = the "
                     "decal is a flat patch of `color` over the whole box. The texture is read as sRGB colour.")
        .asset_field("normal", &Decal::normal, "texture",
                     "Optional normal map (tangent space, +Y up, the file is read as linear data) that bends the "
                     "normal of the surface under the decal (bullet dents, bumpy paint, a raised sticker). Empty = "
                     "the normal stays.")
        .field("color", &Decal::color,
               "Tint multiplied with the albedo texture; its alpha is multiplied with the texture's alpha. White "
               "(default) leaves the texture as it is.")
        .field("opacity", &Decal::opacity,
               "0..1: strength of the whole decal, for fading it out (a bloodstain that dries).")
        .range(0, 1)
        .field("normalStrength", &Decal::normalStrength,
               "0..4: how strongly `normal` bends the surface (1 = the map as painted, 0 = not at all).")
        .range(0, 4)
        .field("angleFade", &Decal::angleFade,
               "Degrees 0..90. The decal is at full strength while the angle between the surface's normal and the "
               "projector's axis (the decal looks along its local -Z) is under this; beyond it the strength falls as "
               "cos(angle) / cos(angleFade) and reaches 0 only when the surface is edge-on (90 degrees), so a smaller "
               "value keeps the decal from smearing along walls seen at a slant. 90 keeps full strength until the "
               "surface is edge-on. Default 60.")
        .range(0, 90)
        .field("sortOrder", &Decal::sortOrder,
               "Decals are drawn in ascending order of this value (a larger one lands on top of a smaller one); "
               "equal values keep the order in which the world visits its Decal components (a stable sort). When "
               "more than 32 decals cover one cluster of the view the lowest values are kept.")
        .range(-1000000, 1000000)
        .field("layers", &Decal::layers,
               "Bit mask 0..65535 of the MeshRenderer.decalLayer values this decal draws on: bit 0 is layer 0, bit 1 "
               "layer 1, up to bit 15. 0 (default) = every layer.")
        .range(0, 65535)
        .field("inGroundTexture", &Decal::inGroundTexture,
               "For a static mark on the ground: over a terrain with groundTexture on, the decal is composed once into "
               "the terrain's texture instead of projected in every pixel every frame, so it costs nothing to draw "
               "however many there are. It then paints only the terrain (and what is composed before it), not other "
               "meshes, and `layers` is not read. Moving or changing it recomposes the pages under it. Elsewhere it is "
               "drawn as any decal. Default false.");
}

// Feature::Lighting3D
static void register_lighting3d(TypeRegistry& r) {
    r.add<ReflectionProbe>(
         "ReflectionProbe",
         "Captures the scene around this entity into a small map (an octahedral image: the six directions of a cube "
         "unfolded onto a square) with its blurry versions for rough surfaces and the diffuse light as nine spherical "
         "harmonics, and keeps it in the engine's probe atlas. The box (boxSize, boxOffset) is the region the probe "
         "lights: a lit mesh inside it reflects the probe (and takes its diffuse light where no lightmap or light "
         "probe covers it), "
         "blended with the next probe or the sky in the blendDistance band at the box edge; where boxes overlap the "
         "one "
         "with the larger importance wins, a mesh outside every box reflects the sky. A baked probe is written once by "
         "the "
         "command probe.bake (HDR pages on disk, referenced by bakedMap, reloaded when they change); a realtime probe "
         "is captured while the game runs, within a budget per frame (update). The command render.probes shows the "
         "atlas "
         "and, with `entity`, which probes a mesh reflects. "
         "See docs/rendering/RENDERING_LIGHTING.md, \"Reflection probes\".",
         "3D")
        .enum_field("mode", &ReflectionProbe::mode, {"baked", "realtime"},
                    "baked (default): the probe shows what probe.bake wrote to bakedMap (nothing until it is baked; "
                    "it costs no GPU time while the game runs). realtime: the scene is captured from this position "
                    "while the game runs, as `update` says.")
        .field("boxSize", &ReflectionProbe::boxSize,
               "Size in metres of the box the probe lights, along the entity's local X, Y and Z (the entity's scale "
               "multiplies it). Each side 0.01..100000. Default [10, 10, 10].")
        .field("boxOffset", &ReflectionProbe::boxOffset,
               "Where the centre of the box is, in metres from the entity's origin along its local axes (the capture "
               "is taken from the origin). Default [0, 0, 0].")
        .field("blendDistance", &ReflectionProbe::blendDistance,
               "Metres, 0..1000: the band inside the edge of the box where the probe fades out into the next one. "
               "Default 1.")
        .range(0, 1000)
        .field("importance", &ReflectionProbe::importance,
               "-1000..1000. Where boxes overlap the probe with the larger importance is drawn on top, and when the "
               "atlas has no room the probe with the smallest importance is evicted first. Default 0.")
        .range(-1000, 1000)
        .field("resolution", &ReflectionProbe::resolution,
               "Texels per side of the probe's map: 32, 64, 128 (default) or 256 (another value is rounded to the "
               "nearest of these). A map of 128 costs about 128 KB in RGBA16F with its blurry versions.")
        .range(32, 256)
        .field("nearPlane", &ReflectionProbe::nearPlane,
               "Metres, 0.01..100: the nearest distance the capture draws. Default 0.1.")
        .range(0.01f, 100)
        .field("farPlane", &ReflectionProbe::farPlane,
               "Metres, 0.1..100000: the farthest distance the capture draws; farther than this the capture shows "
               "`clear`. Default 100.")
        .range(0.1f, 100000)
        .enum_field("clear", &ReflectionProbe::clear, {"sky", "color"},
                    "What the capture shows where no mesh is drawn: sky (default, the scene's sky) or color "
                    "(clearColor).")
        .field("clearColor", &ReflectionProbe::clearColor,
               "The colour of the empty space with clear color (alpha is ignored). "
               "Default black.")
        .field("showTags", &ReflectionProbe::showTags,
               "Culling mask, the allow list: an array of tag names, default [] = capture everything. When it is not "
               "empty the capture draws only the entities that have one of these tags or a parent that does (as "
               "Camera.showTags).")
        .elements("string")
        .field("hideTags", &ReflectionProbe::hideTags,
               "Culling mask, the deny list: an entity with one of these tags (or a parent that has) is not in the "
               "capture (as Camera.hideTags). Default [].")
        .elements("string")
        .enum_field("update", &ReflectionProbe::update, {"everyFrame", "timeSliced", "onDemand"},
                    "Only for mode realtime. A capture is six cube faces and the filtering, and all realtime probes "
                    "together draw at most the renderer's face budget a frame (2 by default), so a capture takes "
                    "several frames. everyFrame: a new capture starts as soon as the last one is done, before the "
                    "probes of the other kinds (use it for one or two probes). timeSliced (default): the probes take "
                    "turns, the more important and the longest ago captured first. onDemand: captured when the probe "
                    "appears and then only when the command render.probe_refresh asks for it.")
        .asset_field(
            "bakedMap", &ReflectionProbe::bakedMap, "any",
            "Project-relative path of the .probe.json that probe.bake wrote for this probe (it lists the .hdr or .exr "
            "pages next to it). Empty = not baked. A baked probe whose file is missing or older than its "
            "format logs one warning and stays empty; the file is watched and reloaded when it changes.")
        .field("intensity", &ReflectionProbe::intensity,
               "0..100: multiplies what the probe reflects and the diffuse light it gives. Default 1.")
        .range(0, 100)
        .field("boxProjection", &ReflectionProbe::boxProjection,
               "True (default): the reflection is corrected for the box (the room's walls are where the box edge "
               "is), which suits an interior. False: the reflection is the one of an infinitely far environment.");

    r.add<LightProbeGroup>(
         "LightProbeGroup",
         "Light probes for moving objects: a grid of points that lightmap.bake fills with the light around them "
         "(spherical harmonics, as the direct light of the baked lights, the sky and their bounces). A MeshRenderer "
         "that has no lightmap of its own (a character, a door, a pickup, anything with lightmapScale 0 or a skinned "
         "mesh) reads the probes around it and takes that light as its ambient light, so it is not lit by the flat sky "
         "while it walks through a baked room. The grid is axis-aligned in the world: its centre is the entity's world "
         "position + `offset`, `size` is the box and `spacing` the distance between probes; the entity's rotation and "
         "scale do not turn it. `points` adds single probes. A probe inside a wall or prop (most of its rays hit the "
         "back of a surface) is flagged invalid by the bake and skipped at runtime. Outside every group the object is "
         "lit by the sky's ambient light as before. A group makes at most 16384 grid probes and a scene 65536 in all. "
         "docs/rendering/RENDERING_LIGHT_PROBES.md.",
         "3D")
        .field(
            "size", &LightProbeGroup::size,
            "[x, y, z] metres: the box the grid fills, centred on the entity's world position + offset. 0 on an axis "
            "makes one layer of probes on that axis (a floor of probes for a flat level). Default [10, 4, 10].")
        .field("spacing", &LightProbeGroup::spacing,
               "Metres between two probes of the grid, 0.25..100. A probe is a ray-traced point: halving the spacing "
               "makes eight times the probes in a box. 1 to 2 m is usual for rooms. The count along an axis is "
               "floor(size / spacing) + 1.")
        .range(0.25f, 100)
        .field("offset", &LightProbeGroup::offset,
               "[x, y, z] metres: where the box's centre is relative to the entity's world position. Lift it so the "
               "layers of probes are at the height of the objects' centres, not at their feet.")
        .field("grid", &LightProbeGroup::grid,
               "true (default): the box of `size` is filled with a grid of probes. false: only the single `points` "
               "are probes (size, spacing and offset are ignored).")
        .field("points", &LightProbeGroup::points,
               "Extra single probes: an array of [x, y, z] world positions, up to 256. A manual probe lights the "
               "objects within 5 metres of it (the nearer, the stronger), next to the grid's own. Use them for a "
               "corridor or a corner the grid is too coarse for. A bad entry is an error when baking.")
        .elements("vec3")
        .field("showGizmo", &LightProbeGroup::showGizmo,
               "The editor draws every probe of this group as a small sphere coloured by the baked light it holds "
               "(grey before the first bake, red when the bake found it inside geometry). Not drawn in the game.");

    r.add<RealtimeGI>(
         "RealtimeGI",
         "Realtime global illumination: a grid of probes over an axis-aligned box of the world "
         "(centred on the entity's world position + `offset`, `size` and `spacing` as LightProbeGroup) that the "
         "renderer captures a few at a time while the game runs. A capture is the scene seen from the probe in six "
         "small pictures (resolution 16 or 32 texels); each probe keeps the diffuse light that reaches it as nine "
         "spherical harmonics and how far the surfaces around it are (the mean distance and the mean squared "
         "distance of every direction, to stop the light of a room leaking through its walls). `probesPerFrame` "
         "probes are refreshed a frame in a fixed order, the longest ago refreshed first, and a new capture is "
         "blended with the old value (`hysteresis`) so the light does not flicker. A probe whose rays mostly hit "
         "the back of a surface is inside geometry and is flagged invalid. The grid costs nothing in a scene without "
         "this component. All data lives in the probe atlas on the GPU; nothing is read back to the CPU while the "
         "game runs. With ray tracing on (render.rayTracing.gi \"probes\", docs/RAY_TRACING.md) the probes are updated "
         "by "
         "rays instead of captures (`raysPerProbe`, `rtProbesPerFrame`); the lit meshes read the grid the same way. "
         "The lit meshes read the grid: where a ready grid covers a point, its diffuse light replaces the "
         "sky/ambient and reflection-probe light there (a lightmap or baked light probes still win); the commands "
         "render.gi_grid and render.probes show what it holds. A grid has at most 1224 probes in all (the scene "
         "shares them). docs/rendering/RENDERING_LIGHT_PROBES.md, \"Realtime global illumination\".",
         "3D")
        .field("size", &RealtimeGI::size,
               "[x, y, z] metres: the box the grid fills, axis-aligned in the world, centred on the entity's world "
               "position + offset. 0 on an axis makes one layer of probes on that axis. The grid answers fully inside "
               "the probe lattice and fades out over the outer half spacing, so the box must extend past the surfaces "
               "it lights. Default [20, 6, 20].")
        .field(
            "offset", &RealtimeGI::offset,
            "[x, y, z] metres: where the box's centre is relative to the entity's world position. Default [0, 0, 0].")
        .field("spacing", &RealtimeGI::spacing,
               "Metres between two probes, 0.25..100. The count along an axis is floor(size / spacing) + 1; halving "
               "the spacing makes eight times the probes in a box, and the grid may have at most 1224 probes. 1 to 3 "
               "m is usual for rooms. Default 2.")
        .range(0.25f, 100)
        .field("probesPerFrame", &RealtimeGI::probesPerFrame,
               "1..32: how many probes this grid refreshes a frame; each one draws the scene six times at "
               "`resolution`, so this is the grid's cost. A grid of 100 probes at 2 a frame is refreshed in 50 frames. "
               "All grids together refresh at most 32 a frame. Default 2.")
        .range(1, 32)
        .field("resolution", &RealtimeGI::resolution,
               "Texels per side of one of the six pictures of a capture: 16 (default) or 32 (another value is an "
               "error). 32 sees small bright lights better and costs about four times as much.")
        .range(16, 32)
        .field("intensity", &RealtimeGI::intensity,
               "0..16: multiplies the light the grid gives to the meshes of every lit mesh the grid covers. Changing "
               "it does not capture again. Default 1.")
        .range(0, 16)
        .field("bounce", &RealtimeGI::bounce,
               "0..1: how much of the grid's own light the captures of the grid's probes see, that is how many bounces "
               "the "
               "light makes (0 = one bounce, 1 = as many as the frames allow). Meshes drawn on screen and the captures "
               "of a ReflectionProbe always see the grid at full strength. Default 1.")
        .range(0, 1)
        .field("hysteresis", &RealtimeGI::hysteresis,
               "0..0.99: the share of a probe's old value that a new capture keeps. 0.9 (default) takes a tenth of "
               "each capture: smooth light that follows a change within about 20 refreshes of the probe; 0 replaces "
               "the old value at once (flickers when the scene moves).")
        .range(0, 0.99f)
        .field("nearExclusion", &RealtimeGI::nearExclusion,
               "Metres, 0.01..10: a surface closer to the probe than this is not captured (the near plane of the "
               "captures), so a prop right next to a probe does not paint it. Default 0.1.")
        .range(0.01f, 10)
        .field("maxDistance", &RealtimeGI::maxDistance,
               "Metres, 1..1000: the farthest surface a probe sees (the far plane of the captures); farther than "
               "this a ray shows the sky and counts as this distance. Default 30.")
        .range(1, 1000)
        .field("backfaceTolerance", &RealtimeGI::backfaceTolerance,
               "0.02..0.9: a probe is inside geometry (invalid, not used by the shading) when more than this fraction "
               "of its directions hit the back of a surface before the front of any. Default 0.25.")
        .range(0.02f, 0.9f)
        .field("raysPerProbe", &RealtimeGI::raysPerProbe,
               "16..256: the rays a probe traces in one update when the project turns on ray traced GI "
               "(render.rayTracing.gi \"probes\", needs a GPU with ray tracing; the raster captures ignore this). The "
               "rays are a spherical Fibonacci set turned a little differently at every update, so the updates add up "
               "to more directions over time; more rays make a smoother probe per update and cost proportionally more. "
               "A value outside is clamped. Default 64.")
        .range(16, 256)
        .field("rtProbesPerFrame", &RealtimeGI::rtProbesPerFrame,
               "1..64: how many probes of this grid the ray traced mode updates a frame (round robin, the longest ago "
               "updated first), a budget independent of `probesPerFrame`, which counts raster captures. All grids "
               "together update at most 64 a frame. Cost is probes x raysPerProbe rays a frame. A value outside is "
               "clamped. Default 16.")
        .range(1, 64)
        .field("showTags", &RealtimeGI::showTags,
               "Culling mask, the allow list: an array of tag names, default [] = capture everything. When it is not "
               "empty a capture draws only the entities that have one of these tags or a parent that does.")
        .elements("string")
        .field("hideTags", &RealtimeGI::hideTags,
               "Culling mask, the deny list: an entity with one of these tags (or a parent that has) is not in the "
               "captures (use it for the player or for particles). Default [].")
        .elements("string");

    r.add<ProbeVolumeComponent>(
         "ProbeVolume",
         "Probe volume: one component that gives a level its bounce light with no size to think about. lightmap.bake "
         "places probes in bricks of 4x4x4, dense (`minSpacing`) near the static geometry that receives light and "
         "sparse (`maxSpacing`) in the open air, moves the ones that fall inside walls and stores the light around "
         "each (spherical harmonics, how far the surfaces are, and how much sky it sees). A MeshRenderer that "
         "receives global illumination and has no lightmap of its own takes its ambient light from the probes around "
         "it, the way it does from a LightProbeGroup, and a probe behind a wall does not light it. The lattice is "
         "aligned with the world: the entity's rotation and scale do not turn it. Where several volumes cover a point "
         "the one with the finer cells there wins, then the lower entity id. A volume has at most 4096 bricks and "
         "65536 "
         "probes. probes.preview says what a volume places without baking. docs/rendering/RENDERING_PROBE_VOLUMES.md.",
         "3D")
        .enum_field(
            "mode", &ProbeVolumeComponent::mode, {"baked", "realtime"},
            "baked (default): the light is traced by lightmap.bake and stored in a file next to the lightmaps. "
            "realtime: the probes are captured while the game runs, as RealtimeGI captures its grid, so a light that "
            "moves or a door that opens is followed; no bake is needed (a bake's placement is used when there is one, "
            "and its light is shown where the device cannot capture).")
        .field(
            "fitScene", &ProbeVolumeComponent::fitScene,
            "true (default): the box of the volume is that of the static geometry that receives light, grown by "
            "one coarse cell (maxSpacing); size and offset are ignored. false: the box is `size` around the entity's "
            "world position + `offset`.")
        .field("size", &ProbeVolumeComponent::size,
               "[x, y, z] metres: the box of the volume when fitScene is false. Bricks are placed to cover it, so the "
               "probes can reach a little past it. Default [20, 6, 20].")
        .field("offset", &ProbeVolumeComponent::offset,
               "[x, y, z] metres: where the box's centre is relative to the entity's world position, when fitScene is "
               "false. Default [0, 0, 0].")
        .field("minSpacing", &ProbeVolumeComponent::minSpacing,
               "Metres between two probes near geometry, 0.25..100. Default 1. Halving it makes about four times the "
               "probes along walls and floors.")
        .range(0.25f, 100)
        .field(
            "maxSpacing", &ProbeVolumeComponent::maxSpacing,
            "Metres between two probes in open air, default 8. It is minSpacing times a power of two (1, 2, 4, 8, 16, "
            "32 or 64); another value is an error that names the two valid ones next to it.")
        .range(0.25f, 6400)
        .field("density", &ProbeVolumeComponent::density,
               "What counts as near geometry, 0..8, in cells: a brick is split in eight while a triangle of a static "
               "receiver lies within `density` of its cells. 0 splits only the bricks geometry crosses. Default 1.")
        .range(0, 8)
        .field("skyOcclusion", &ProbeVolumeComponent::skyOcclusion,
               "true (default): the probes keep how much sky they see apart from the rest of their light, and the "
               "current sky is applied when an object is lit, so one bake follows a sky that changes. false: the sky "
               "of the moment of the bake is baked into the light.")
        .field("intensity", &ProbeVolumeComponent::intensity,
               "0..16: multiplies the light the volume gives. Changing it does not need a bake. Default 1.")
        .range(0, 16)
        .field("bounce", &ProbeVolumeComponent::bounce,
               "0..1: how much of the light beyond the first bounce is kept (0 = one bounce off the surfaces, 1 = "
               "every bounce the bake traces). Default 1.")
        .range(0, 1)
        .field("backfaceTolerance", &ProbeVolumeComponent::backfaceTolerance,
               "0.02..0.9: a probe is inside geometry when more than this fraction of its rays hit the back of a "
               "surface first. The bake moves such a probe out, up to 0.45 of its cell; one that cannot leave is not "
               "used. Default 0.25.")
        .range(0.02f, 0.9f)
        .field("maxDistance", &ProbeVolumeComponent::maxDistance,
               "Metres, 1..1000: the farthest surface a probe sees; farther counts as this distance in the depth a "
               "probe keeps to stop light leaking through walls. Keep it above twice maxSpacing. Default 30.")
        .range(1, 1000)
        .field("showTags", &ProbeVolumeComponent::showTags,
               "Culling mask, the allow list: an array of tag names, default [] = everything. When it is not empty the "
               "volume places its probes only around the entities that have one of these tags or a parent that does. "
               "Every static mesh still blocks and bounces light.")
        .elements("string")
        .field("hideTags", &ProbeVolumeComponent::hideTags,
               "Culling mask, the deny list: no probes are placed around an entity with one of these tags (or a parent "
               "that has); it still blocks and bounces light. Default [].")
        .elements("string")
        .field(
            "showGizmo", &ProbeVolumeComponent::showGizmo,
            "Draws the bricks of the baked volume in the editor's Scene view. The game never draws them. Default true.")
        .field("hours", &ProbeVolumeComponent::hours,
               "Hours of the day, numbers from 0 to under 24, at most 12, for example [6, 9, 12, 17, 20, 0]: the bake "
               "stores one set of light for each, with the scene's TimeOfDay put at that hour. Empty (default): one "
               "set, at the scene's present time. A scene with no TimeOfDay component cannot use it.")
        .elements("number")
        .field("probesPerFrame", &ProbeVolumeComponent::probesPerFrame,
               "mode realtime, 1..32: how many probes are captured a frame (six pictures each), which is its cost; a "
               "graphics preset may cap it and RealtimeGI grids take their share of the same 32 first. Default 4.")
        .range(1, 32)
        .field("resolution", &ProbeVolumeComponent::resolution,
               "mode realtime: texels per side of one of the six pictures of a capture, 16 (default) or 32; any "
               "number between them is taken as 16.")
        .range(16, 32)
        .field("hysteresis", &ProbeVolumeComponent::hysteresis,
               "mode realtime, 0..0.99: how much of a probe's old value a new capture keeps. Higher flickers less and "
               "reacts later. Default 0.9.")
        .range(0, 0.99f);
}

// No feature: the keyframed 2D clips of `clips` are 2D game functionality, so the playable profile has the Animator too. Only its
// glTF skeleton path (`model`, a MeshRenderer's glTF) needs Feature::Mesh3D (animation.cpp: resolve_skeleton).
static void register_animator(TypeRegistry& r) {
    r.add<Animator>(
         "Animator",
         "Plays animation clips: the skeletal clips of a skinned glTF model (the model of the MeshRenderer on the "
         "same entity, or `model`), or, when there is no glTF model, the keyframed 2D clips of `clips` "
         "(*.anim.json files that animate fields of this entity and its children: position, rotation.z, "
         "color.a, Sprite.region...). One clip at a time with cross-fades, clip events, an optional small state "
         "machine (`params`, `states`, `transitions`) and, for 2D clips, `layers`. It runs in the fixed step, so "
         "headless runs and replays match. Scripts: entity.animator.play(\"Run\", 0.2), .set(\"speed\", 3), "
         ".stop(); events reach world.on(name, ...).",
         "2D")
        .field(
            "model", &Animator::model,
            "Project-relative .gltf/.glb path with the skin and the clips. Empty = the `mesh` of the MeshRenderer on "
            "the same entity (usual case: leave it empty). A glTF model needs the 3D player: the 'playable' profile "
            "(the small web player of an ad) has no skeletons and says so; its 2D clips (`clips`) play.")
        .field("clip", &Animator::clip,
               "Name of the clip playing now: a glTF animation, or a key of `clips` (see entity.animator.clips). "
               "Assigning it "
               "at run time switches clips with a cross-fade of `fade` seconds. Empty = bind pose (the model as "
               "exported), "
               "or, for 2D clips, the fields rest where they were before the first clip drove them.")
        .field(
            "clips", &Animator::clips,
            "Clip files, an object name -> project-relative *.anim.json path, such as "
            "{\"walk\": \"anim/hero_walk.anim.json\", \"idle\": \"anim/hero_idle.anim.json\"}. Two kinds "
            "(docs/ANIMATION.md). "
            "2D clips (\"2D clips\") are used when the Animator has no glTF `model` (and the MeshRenderer on the "
            "entity is not a "
            "glTF): they animate fields of this entity and its descendants (found by EntityInfo name), a runtime pose "
            "that "
            "scene.save does not write. 3D bone clips (format factoria.anim3d/1, \"3D bone clips\") are used when the "
            "Animator "
            "plays a skinned glTF (a rig.bake .glb): they pose its bones, and sit next to the model's own animations. "
            "`clip`, `states` and play() name these either way.")
        .elements("string")
        .field("speed", &Animator::speed,
               "Playback speed multiplier: 1 = authored speed, 2 = twice as fast, 0 = frozen. A state machine writes "
               "the size of the state's `speed` here; a negative one plays the clip backwards.")
        .range(0, 100)
        .field(
            "loop", &Animator::loop,
            "true = start over when the clip ends. false = stop on the last pose and send the `anim.finished` event.")
        .field("playing", &Animator::playing, "Set false to pause, true to play.")
        .field(
            "rateByDistance", &Animator::rateByDistance,
            "true = a character far from the camera or out of its view rebuilds its pose less often: every step up to "
            "the graphics preset's animationFullRateDistance, every 2nd step up to animationBakedDistance, every 4th "
            "beyond it, and not at all while it is outside the view. The clip time, the events and the state machine "
            "always run every step, so what the game sees (events, state, time) is the same with it on or off; only "
            "the drawn pose is older. Default false: every step, as before. Needs a camera and the project's graphics "
            "preset (graphics.preset); without them nothing is skipped. Caveats: the rate follows the first "
            "rendering camera only, so a shadow cast by a character outside that camera's view, a reflection, a "
            "second camera (a minimap, a mirror, a render target) and game code that reads the bones or the palette "
            "see the pose of its last allowed rebuild (it can be older, and the cone is the first camera's: a "
            "character out of its view is not rebuilt at all). The cone also depends on the size of the game "
            "target (the window): which characters are rebuilt can change when the window is resized. Leave this "
            "off for a character those must see exact.")
        .field("fade", &Animator::fade,
               "Cross-fade seconds used when `clip` is changed by assignment (play() takes its own).")
        .range(0, 60)
        .field("params", &Animator::params,
               "State machine parameters and their start values, an object such as {\"speed\": 0, \"grounded\": true}. "
               "Numbers and booleans. Scripts change them with animator.set(name, value); transitions read them.")
        .field("states", &Animator::states,
               "State machine states, an object name -> {clip, loop (default true), speed (default 1; a number, a "
               "parameter name or {param, scale, min, max}), onEnter, onExit}. "
               "`onEnter` and `onExit` are the names of game events sent when the state starts and ends (world.on). A "
               "glTF Animator's state may have `blend` instead of `clip`, a mix of clips by one or two parameters "
               "(docs/animation/ANIMATION_GRAPH.md, \"Blend states\"). A state with `states`, `entry` and "
               "`transitions` instead of `clip` is a machine of its own (\"Substates\"). Example: "
               "{\"idle\": {\"clip\": \"Idle\"}, \"run\": {\"clip\": \"Run\", \"onEnter\": \"started_running\"}}.")
        .elements("object")
        .field(
            "transitions", &Animator::transitions,
            "State machine transitions, an array checked in order every step; the first that matches fires. Each: "
            "{from (a state, or \"*\"/omitted = any), to, when, fade (seconds, default 0.2, or {time, curve, "
            "from: \"frozen\"}), onFinish, sync (the new state starts at the phase of the old one), exitTime (cycles "
            "the state has to play first), offset (cycles the new one starts at), curve, interrupt (none, source, "
            "destination or any)}. `when` is an "
            "expression over `params` and trigger names: comparisons (> >= < <= == !=), !, &&, || and parentheses, "
            "such as `speed > 0.1`, `!grounded && vy < -4`, `jump || (hp <= 0 && !dead)`. A trigger set with "
            "animator.trigger(name) is true for one step where its name stands alone. onFinish: true fires when the "
            "current non-looping clip ended (alone or together with `when`).")
        .elements("object")
        .asset_field(
            "graph", &Animator::graph, "animgraph",
            "A *.animgraph.json file (format factoria.animgraph/1) with the state machine: params, states and "
            "transitions, so several Animators share one. `params`, `states` and `transitions` set here add to it, "
            "or replace what has the same name (a transition: the same from and to). Empty = only the fields here. "
            "docs/animation/ANIMATION_GRAPH.md.")
        .field(
            "layers", &Animator::layers,
            "Layers played at the same time as the main clip (2D clips and glTF models), an array of {name, clip | "
            "states (with transitions and state, like the Animator's own), weight (0..1, default 1), mode "
            "(\"override\" blends toward the layer's pose, \"additive\" adds the layer's change from its first pose; "
            "default override), mask, speed (default 1), loop}. Layers apply in order over the main clip. A layer at "
            "weight 0 is not playing; it starts from its first pose when its weight rises. In 2D, mask lists paths "
            "(the layer drives only the parts under them; none = all). With a glTF model, mask is {bones, without, "
            "weights, children, feather, morphs} or a named one of the graph file, weight may name a parameter, and a "
            "layer may also have blend, space (\"local\" or \"model\"), sync (\"base\" or a layer) and root "
            "(docs/animation/ANIMATION_3D_LAYERS.md). Example: [{\"name\": \"upper\", \"clip\": \"Aim\", \"mask\": "
            "{\"bones\": [\"spine*\"]}}].")
        .elements("object")
        .field("events", &Animator::events,
               "Clip events, an array of {clip, time, name?, feel?, blend?}: when the clip's time passes `time` "
               "(seconds) the game event "
               "`name` is sent once per loop, with data {id, clip, time}; listen with world.on(name, fn). `feel` (one "
               "action object "
               "or an array, the form of `feel.do(action)`: shake, hitStop, flash, knockback or push, squash, spawn, "
               "sound; "
               "docs/GAME_FEEL.md, \"Effects as data\") runs game feel actions on this entity at the same moment. An "
               "event needs "
               "`name` or `feel`. In a blend state only the heaviest clip fires, unless the event has \"blend\": "
               "\"all\" (any clip that weighs more than 0.01). Example: [{\"clip\": \"Walk\", \"time\": 0.3, \"name\": "
               "\"footstep\"}, "
               "{\"clip\": \"Attack\", \"time\": 0.2, \"feel\": {\"action\": \"hitStop\", \"duration\": 0.06}}].")
        .elements("object")
        .field("state", &Animator::state,
               "State machine: the state the animator is in (the start state when set in the scene; empty = the first "
               "state of `states`), as a path inside machines (\"locomotion/run\"). Updated as transitions fire; "
               "assigning another one goes there without a fade.")
        .enum_field(
            "rootMotion", &Animator::rootMotion, {"off", "planar", "full"},
            "What the movement of the clip's root bone does to the entity (glTF models and 3D bone clips). off "
            "(default): "
            "nothing, the clip plays in place or the root moves the mesh away from the entity. planar: the root's x, z "
            "movement and its turn around Y move and turn the entity, and the visible pose keeps the root where the "
            "clip "
            "starts on those axes. full: the same with y too (a jump, a climb). The movement of each fixed step goes "
            "to "
            "the CharacterController3D (walls and slopes stop it), to the velocity of a dynamic RigidBody3D, or to the "
            "Transform (docs/animation/ANIMATION_3D_MOTION.md, \"Root motion\"). Read the last step in rootDelta and "
            "rootYawDelta.")
        .field("rootBone", &Animator::rootBone,
               "Root motion: the bone the movement is taken from, by name. Empty (default) = the rig's root bone (the "
               "hips of "
               "every rig.bake rig), else a bone called hips or pelvis, else the first joint of the skin. An unknown "
               "name is "
               "logged once and no root motion happens.")
        .field("time", &Animator::time,
               "Runtime state: seconds into the current clip. Assigning it seeks (no events fire).")
        .runtime_only()
        .field("values", &Animator::values, "Runtime state: current value of every state machine parameter.")
        .runtime_only()
        .field("rootDelta", &Animator::rootDelta,
               "Runtime state, read only, overwritten every step: the movement root motion took from the clip in the "
               "last fixed step, in the "
               "entity's own frame (+Z = forward, +X = left of a rig.bake character) and in model units, before the "
               "entity's "
               "scale. Zero while rootMotion is off, the clip is paused or the last step followed a seek.")
        .runtime_only()
        .field("rootYawDelta", &Animator::rootYawDelta,
               "Runtime state, read only, overwritten every step: the turn around Y root motion took from the clip in "
               "the last fixed step, "
               "degrees "
               "(positive turns the forward axis towards +X).")
        .runtime_only()
        .field(
            "blendWeights", &Animator::blendWeights,
            "Runtime state, read only, overwritten every step: while a blend state plays, the weight (0 to 1, sum 1) "
            "of each of its clips, such as {\"Walk\": 0.25, \"Run\": 0.75}. Empty otherwise.")
        .runtime_only()
        .field(
            "blendState", &Animator::blendState,
            "Runtime state the engine keeps of a blend state, of a cross-fade from or into one (the shared phase, the "
            "clip times and the fade), of what a state machine remembers (cycles for `exitTime`, history, a fade "
            "with a rule of its own) and of the layers of a glTF Animator (`layerMachines`: the state, times, weight "
            "and fade of each). Empty when there is none of that. To resume after a save, keep it with state, "
            "clip, time, speed, loop, values and playing, and write them all back before the first step; do not edit "
            "it.")
        .runtime_only();
}

// Feature::Mesh3D
static void register_geometry_cache(TypeRegistry& r) {
    r.add<GeometryCache>(
         "GeometryCache",
         "Plays a deforming mesh animation imported as a geometry cache (.fageo: cloth, fluids, simulations, "
         "anything a skeleton cannot describe; docs/assets/ASSETS_GEOMETRY_CACHE.md). The entity needs no "
         "MeshRenderer: this component draws the cache, with shadows, picking and motion vectors, placed by the "
         "entity's Transform. The clock runs in the fixed step (game.paused and time.scale apply); frames are read "
         "from the file as they are needed. A non-looping one sends the `geocache.finished` event when it stops.",
         "3D")
        .asset_field("cache", &GeometryCache::cache, "geometryCache",
                     "Project-relative path of the .fageo (assets.import makes one from an Alembic file).")
        .field("track", &GeometryCache::track,
               "Name of the one track (mesh) of the cache to draw. Empty = all of them. assets.inspect lists them.")
        .asset_field("material", &GeometryCache::material, "material",
                     "A *.material.json used by every material slot `materials` does not name. Empty = the standard "
                     "material with `color`, `texture`, `metallic`, `roughness` and `normalMap`.")
        .field("materials", &GeometryCache::materials,
               "Materials by slot name of the cache: {\"cloth\": \"materials/cloth.material.json\"}. assets.inspect "
               "lists the slot names of each track.")
        .elements("string")
        .asset_field("texture", &GeometryCache::texture, "texture", "Base color texture. Empty = none.")
        .asset_field("normalMap", &GeometryCache::normalMap, "texture",
                     "Tangent-space normal map (glTF convention, +Y up). Needs a cache with UVs.")
        .field("color", &GeometryCache::color, "Base color, multiplied with the texture and the cache's vertex colors.")
        .field("metallic", &GeometryCache::metallic, "0 = dielectric, 1 = metal.")
        .range(0, 1)
        .field("roughness", &GeometryCache::roughness, "0 = mirror, 1 = matte.")
        .range(0, 1)
        .field("time", &GeometryCache::time,
               "Seconds from the first frame of the cache: what is shown. Advances while `playing`; assignable to "
               "seek or scrub (a timeline or an animation clip can drive it, with `playing` false).")
        .field("speed", &GeometryCache::speed,
               "Playback speed multiplier: 1 = as authored, 0 = frozen, negative = backwards.")
        .range(-100, 100)
        .field("playing", &GeometryCache::playing, "false = `time` stays where it is.")
        .enum_field("loop", &GeometryCache::loop, {"once", "loop", "pingpong"},
                    "At the end of the range: once = stop there, set `playing` false and send `geocache.finished` "
                    "(set `time` back to play it again); loop = start over; pingpong = play back and forth.")
        .field("backwards", &GeometryCache::backwards,
               "Set by the clock: a pingpong is on its returning half. Leave it alone.")
        .field("startTime", &GeometryCache::startTime, "First second of the range that plays.")
        .range(0, 1000000)
        .field("endTime", &GeometryCache::endTime, "Last second of the range that plays. 0 = the last frame.")
        .range(0, 1000000)
        .field("interpolate", &GeometryCache::interpolate,
               "Blend between frames (tracks whose topology changes move by their velocities instead). false = hold "
               "each frame until the next.")
        .field("castShadows", &GeometryCache::castShadows, "Cast shadows from shadow-casting lights.")
        .field("receiveShadows", &GeometryCache::receiveShadows, "Receive shadows from shadow-casting lights.")
        .enum_field(
            "playback", &GeometryCache::playback, {"auto", "stream", "gpu"},
            "Where the frames are while it plays. stream = read from the file as they are needed, the vertices "
            "made on the CPU: any cache, any length. gpu = every frame in a texture, sampled by the vertex "
            "shader: no CPU work per frame and entities of one cache at different times draw instanced; needs "
            "a track whose topology, UVs and vertex colors do not change and fits 256 MB, no Shells and "
            "no full-shader or compute-buffer material (otherwise it streams), and room in what all the tracks "
            "held on the GPU may take together (512 MB, 128 MB on Android, iOS and the web). auto = gpu when "
            "the tracks the entity plays take 32 MB or less together, else stream. In a running game the frames "
            "are read on the workers while the track streams, then it changes over. assets.inspect says which "
            "each track gets and why.");
}

static void register_morph_weights(TypeRegistry& r) {
    r.add<MorphWeights>(
         "MorphWeights",
         "The weights of the morph targets (blend shapes) of the 3D model on this entity: facial expressions, muscle "
         "bulges, corrective shapes. `names` lists the targets and `weights` gives each one a value: 0 is the base "
         "shape, 1 the full target. The Animator writes it when a clip of the glTF has weight tracks; a script sets "
         "it by assigning the whole array (entity.morphWeights.weights = [0.5, 0]: reading `weights` returns a copy, "
         "so writing one element of it changes nothing). Empty `names` = the model's own order of targets.",
         "3D")
        .field("names", &MorphWeights::names,
               "The morph targets the weights belong to, by name (an unnamed glTF target is \"target<i>\"). Empty: the "
               "weights follow the model's own order, the union of the targets of all its meshes by name, first seen "
               "first. The engine never fills it from the model, so a script reads the same with and without a "
               "renderer; a game may set it to choose its own order.")
        .elements("string")
        .field("weights", &MorphWeights::weights,
               "One number per name, in the same order: 0 = the base shape, 1 = the full target. Values outside 0..1 "
               "are allowed (an exaggerated expression). A missing entry counts as 0 and extra entries are ignored. "
               "The Animator overwrites it every step while its clip has weight tracks.");
}

float morph_weight(const MorphWeights& m, std::string_view name) {
    const int i = morph_index(m, name);
    return i >= 0 && std::size_t(i) < m.weights.size() ? m.weights[std::size_t(i)] : 0.0f;
}
void morph_set_weight(MorphWeights& m, std::string_view name, float w) {
    int i = morph_index(m, name);
    if (i < 0) {
        if (!m.names.is_array()) m.names = Json::array();
        m.names.push_back(std::string(name));
        i = int(m.names.size()) - 1;
    }
    if (m.weights.size() <= std::size_t(i)) m.weights.resize(std::size_t(i) + 1, 0.0f);
    m.weights.set(std::size_t(i), w);
}
std::uint64_t morph_names_hash(const MorphWeights& m) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](unsigned char c) { h = (h ^ c) * 1099511628211ull; };
    if (!m.names.is_array()) return h;
    for (const Json& n : m.names) {
        if (n.is_string())
            for (unsigned char c : n.get_ref<const std::string&>()) mix(c);
        mix(0);  // the end of a name
    }
    return h ^ std::uint64_t(m.names.size());
}
int morph_index(const MorphWeights& m, std::string_view name) {
    if (!m.names.is_array()) return -1;
    for (std::size_t i = 0; i < m.names.size(); ++i)
        if (m.names[i].is_string() && m.names[i].get<std::string>() == name) return int(i);
    return -1;
}

// No feature: a face speaks and looks in 2D (Puppet2D, sprite sheets) as well as in 3D (MorphWeights), so every profile has them.
static void register_face_components(TypeRegistry& r) {
    r.add<LipSync>(
         "LipSync",
         "Makes a face speak: it turns the visemes (mouth shapes: sil PP FF TH DD kk CH SS nn RR aa E I O U) of a "
         "voice "
         "into the mouth of the entity. `visemes` is a *.visemes.json made by audio.visemes (or by hand); the shapes "
         "cross-fade as a person's mouth does (at most three at once) and are written every fixed step, after the "
         "Animator and before the Puppet2D, to the first target the entity has: the morph targets of its MorphWeights "
         "(viseme_aa... when the face has them, else the jawOpen, mouthRound, smile... channels), the mouth parameters "
         "of "
         "its Puppet2D (mouthOpen, mouthSmile, mouthRound), or the frame of its SpriteAnimator (`frames`). With "
         "`source` "
         "naming an entity that has an AudioSource, playing that sound starts the track; `time` then follows the "
         "engine clock since it started, so the same run always gives the same mouth. `mode` live reads the voice that "
         "is playing instead (a sound with no track; presentation only, it can differ between runs). Write `playing` "
         "to start or stop it from a script. Face on the same entity keeps the rest of the face (eyes, brows, mood) "
         "away from the mouth while a voice speaks. docs/animation/ANIMATION_FACES.md.",
         "Animation")
        .asset_field(
            "visemes", &LipSync::visemes, "visemes",
            "Project-relative path of the *.visemes.json track (format factoria.visemes/1) to play. Empty = no "
            "track (mode live needs none).")
        .field(
            "source", &LipSync::source,
            "Id of the entity whose AudioSource is the voice. Starting that sound starts the track and the track ends "
            "with it; mode live reads that voice. Empty = the track runs when `playing` is set true.")
        .enum_field(
            "mode", &LipSync::mode, {"track", "live"},
            "track = follow the *.visemes.json on the engine clock (deterministic, the default). live = read the "
            "voice that is playing on `source`, with no track: its loudness and tone choose the mouth, in real "
            "time. A live mouth is for presentation: it is not the same on every run and is not for rules or "
            "replays.")
        .enum_field(
            "target", &LipSync::target, {"auto", "morph", "puppet2d", "sprite"},
            "What to write. auto = the first this entity has: MorphWeights (3D faces), Puppet2D, "
            "SpriteAnimator. morph = the MorphWeights (targets named viseme_<name>, the Oculus, VRM and "
            "ARKit names of docs/animation/ANIMATION_FACES.md, and for a face with only channel targets the jawOpen, "
            "mouthRound, mouthWide and smile mix of the visemes). puppet2d = Puppet2D.mouthOpen, mouthSmile "
            "and mouthRound. sprite = SpriteAnimator.frame from `frames`.")
        .field("weight", &LipSync::weight,
               "0..1: how much of the mouth the voice drives; 0 leaves it to the animation, 1 takes it over.")
        .range(0.0f, 1.0f)
        .field("smoothing", &LipSync::smoothing,
               "Seconds the written values take to follow the visemes (a low-pass on top of the cross-fade of the "
               "track): 0 = exactly the track, larger = a softer mouth. 0.04 by default.")
        .range(0.0f, 1.0f)
        .field("frames", &LipSync::frames,
               "target sprite: an object that maps a viseme name to a frame number of the SpriteAnimator sheet, for "
               "example {\"sil\": 0, \"aa\": 1, \"O\": 2, \"E\": 3}. Any subset: a viseme without a frame uses the "
               "nearest one that has (docs/animation/ANIMATION_FACES.md, \"Sprite faces\"). Empty = the sheet's clips "
               "named "
               "viseme_<name> (viseme_aa, viseme_PP...).")
        .elements("integer")
        .field("playing", &LipSync::playing,
               "True while the track runs. Set it true to start from the beginning (a track with no `source`); set it "
               "false to stop (the mouth closes). It becomes false when the track ends. With a `source` it follows the "
               "sound.")
        .field("time", &LipSync::time, "Runtime state: seconds into the track. Assigning it seeks.")
        .runtime_only()
        .field("viseme", &LipSync::viseme,
               "Runtime state, read-only: the name of the viseme that weighs most now (\"sil\" when the voice is "
               "silent).")
        .runtime_only()
        .read_only()
        .field(
            "activity", &LipSync::activity,
            "Runtime state, read-only: 0 = silent, 1 = a full sound (1 minus the weight of sil). Face uses it to keep "
            "mood off the mouth while a voice speaks; a script can use it to know that someone is talking.")
        .runtime_only()
        .read_only();

    r.add<Face>(
         "Face",
         "The life of a face: the eyes look at something within limits, the eyelids blink on their own, and the face "
         "holds a mood. It drives abstract channels (blinkL, blinkR, browUpL, jawOpen, smile, lookX... docs/animation/"
         "ANIMATION_FACES.md) that it writes to what the entity has: the morph targets of its MorphWeights (found by "
         "name, with "
         "the Oculus, VRM and ARKit aliases), the eye bones of its skeleton (a look-at on `eye_l` and `eye_r` with the "
         "limits below), the parameters of its Puppet2D (eyeOpen, browRaise, mouthSmile, lookX, lookY). Every fixed "
         "step, after LipSync and before the Puppet2D. A mood moves every channel and the mouth ones (jaw, smile...) "
         "give way to the voice while a LipSync on the entity speaks; a blink closes the eyelids on top of the mood. "
         "Blink times come from the world's seeded random generator, so a replay blinks at the same moments. "
         "docs/animation/ANIMATION_FACES.md.",
         "Animation")
        .field("lookAt", &Face::lookAt,
               "Id of the entity the eyes look at (a head or a camera, say). Empty = look at `lookPoint` when "
               "`lookAtPoint` is "
               "true, else straight ahead.")
        .field("lookOrigin", &Face::lookOrigin,
               "Id of the entity the look is measured from for the morph targets and the Puppet2D: the head, an eye or "
               "any "
               "entity that turns with the face. Empty = this entity. A Face on a character's root (its feet) with no "
               "`lookOrigin` sees a target at eye height as always 'up'; point this at the head. The eye bones of a "
               "skeleton "
               "aim from their own place and ignore it.")
        .field("lookPoint", &Face::lookPoint,
               "A world point [x, y, z] to look at when `lookAt` is empty and `lookAtPoint` is true. Any point, the "
               "world origin included.")
        .field("lookAtPoint", &Face::lookAtPoint,
               "true = when `lookAt` is empty, look at `lookPoint`. false (default) = with no `lookAt` the eyes look "
               "straight ahead.")
        .field("lookWeight", &Face::lookWeight,
               "0..1: how far the eyes follow the target; 0 = straight ahead, 1 = all the way to the limits at most.")
        .range(0.0f, 1.0f)
        .field("lookYawLimit", &Face::lookYawLimit,
               "Degrees the eyes may turn sideways from straight ahead; a target further round is looked at as far as "
               "this allows.")
        .range(0.0f, 180.0f)
        .field("lookPitchLimit", &Face::lookPitchLimit, "Degrees the eyes may turn up or down from straight ahead.")
        .range(0.0f, 90.0f)
        .field("blink", &Face::blink,
               "true = the eyelids blink on their own, at a random time between `blinkInterval[0]` and "
               "`blinkInterval[1]` seconds after the last blink. false = they never do (an animation may still).")
        .field(
            "blinkInterval", &Face::blinkInterval,
            "[min, max] seconds between two blinks: [2, 6] by default, each 0 to 3600. The next time is drawn between "
            "them from `world.rng()` after each blink, so it is the same on every run of a seed. A pair with min "
            "above max, or a NaN, is put right when used (the smaller is the minimum), never an error.")
        .range(0.0f, 3600.0f)
        .field("blinkDuration", &Face::blinkDuration,
               "Seconds one blink takes, from open to closed to open again: 0.15 by default.")
        .range(0.02f, 2.0f)
        .field(
            "mood", &Face::mood,
            "The expression the face holds: neutral, happy, sad, angry, surprised, afraid, disgusted, thinking, or a "
            "mood of `moods`. Changing it blends to the new one over `moodBlend` seconds. An unknown name logs one "
            "warning with a did-you-mean list and keeps the face as it was.")
        .field("moodWeight", &Face::moodWeight,
               "0..1: how strongly the mood shows (0.5 = a half-hearted smile for happy).")
        .range(0.0f, 1.0f)
        .field("moodBlend", &Face::moodBlend,
               "Seconds a change of `mood` or `moodWeight` takes to show in full. 0 = at once.")
        .range(0.0f, 10.0f)
        .asset_field("moods", &Face::moods, "moods",
                     "Project-relative path of a *.moods.json (format factoria.moods/1) with moods of your own, each a "
                     "set of channel weights. A name there wins over a built-in of the same name. Optional.");
}

// Feature::Mesh3D
static void register_ik3d(TypeRegistry& r) {
    r.add<IK3D>(
         "IK3D",
         "3D inverse kinematics on the skinned model of the Animator on the same entity (docs/ANIMATION.md, \"3D "
         "IK\"). Every "
         "fixed step, after the Animator has posed the bones, the `solvers` adjust them and the model is drawn with "
         "the result: "
         "a hand that reaches a lever (twoBone, with a pole vector for the elbow), a head that looks at something "
         "within limits "
         "(lookAt), feet that stand on uneven ground with the pelvis lowered to fit (foot, one ray per foot through "
         "the physics "
         "world). Solvers apply in order. The bones are found by the canonical names of rig.bake (docs/RIGGING.md). "
         "Deterministic; the animated pose is never changed, the solvers start from it every step.",
         "3D")
        .field("enabled", &IK3D::enabled, "false: the animated pose is drawn untouched.")
        .field("weight", &IK3D::weight,
               "0 to 1. 0 = the animated pose, 1 = the solved pose; multiplies the weight of every solver. Fade it in "
               "while a hand "
               "holds something, out when it lets go.")
        .range(0, 1)
        .field(
            "solvers", &IK3D::solvers,
            "An array of solvers, applied in order. Every solver has \"type\", an optional \"name\", \"weight\" (0..1, "
            "default 1) and "
            "\"enabled\" (default true). A target is an entity id or name (\"player\"), a world position [x, y, z], or "
            "{\"entity\": \"player\", \"offset\": [0, 1.6, 0]} (the offset in world units). "
            "twoBone: {root, mid, end} bone names (or limb \"arm\"|\"leg\" with side \"l\"|\"r\"), target, optional "
            "pole (the "
            "elbow or knee bends towards it). lookAt: {bone, target, forward (the bone's axis that looks: \"+z\" by "
            "default), "
            "yawLimit (70), pitchLimit (45), turnSpeed (degrees per second, 360; 0 = snap)}. foot: {side \"l\"|\"r\" "
            "(or thigh, shin, "
            "foot), footHeight (height of the ankle above the sole; default = its rest height), alignToGround (true), "
            "maxFootAngle (30)}; all foot solvers act together on the lowest ground under them. Example: "
            "[{\"type\": \"lookAt\", \"bone\": \"head\", \"target\": \"player\"}, {\"type\": \"foot\", \"side\": "
            "\"l\"}, "
            "{\"type\": \"foot\", \"side\": \"r\"}]. Problems are logged once; `ik3d.check` lists all of them.")
        .elements("object")
        .field("pelvis", &IK3D::pelvis,
               "Foot placement: the bone moved vertically so the feet reach lower or higher ground ('root' = the hips "
               "of every "
               "rig.bake template).")
        .field("rayUp", &IK3D::rayUp,
               "Foot placement: world units above the animated ankle where the ground ray starts.")
        .range(0, 100)
        .field("rayDown", &IK3D::rayDown,
               "Foot placement: world units below the animated ankle the ray reaches. No hit = the foot is left as "
               "animated.")
        .range(0, 100)
        .field("groundMask", &IK3D::groundMask,
               "Foot placement: bitmask of the physics layers the ray hits (-1 = all). The colliders of this entity "
               "are ignored.")
        .field("pelvisSmooth", &IK3D::pelvisSmooth,
               "Foot placement: seconds the feet and the pelvis take to settle on a new ground height, so a step does "
               "not pop (0 = at once).")
        .range(0, 5)
        .field("maxPelvisDrop", &IK3D::maxPelvisDrop,
               "Foot placement: the most the pelvis goes down, in model units. A leg that cannot reach stretches "
               "straight.")
        .range(0, 10)
        .field("maxPelvisRise", &IK3D::maxPelvisRise, "Foot placement: the most the pelvis goes up, in model units.")
        .range(0, 10)
        .field("status", &IK3D::status,
               "Runtime state: one object per solver, {name, type, active, ...}: twoBone adds reached and error "
               "(distance of the end "
               "to the target, model units), lookAt clamped, yaw and pitch (degrees turned), foot contact (0 in the "
               "air, 1 planted), "
               "lift (ground offset, model units), reached and error. A solver with problem:true did not parse.")
        .runtime_only()
        .read_only();
}

// Feature::Mesh3D
static void register_bone_constraints(TypeRegistry& r) {
    r.add<BoneConstraints>(
         "BoneConstraints",
         "Bones of the skinned model of the Animator on the same entity that follow other bones: forearm twist bones, "
         "eyes, the helper bones of sleeves and shoulders (docs/animation/ANIMATION_3D_CONSTRAINTS.md). Every fixed "
         "step they are applied to the pose of the clip and IK3D, before SpringBones. A constraint that reads a "
         "constrained bone is solved after it. The VRM import writes this component.",
         "3D")
        .field("enabled", &BoneConstraints::enabled, "False draws the pose as the clip and IK3D left it.")
        .field(
            "constraints", &BoneConstraints::constraints,
            "An array of {type, bone, source, ...}. type \"roll\": `bone` gets the turn `source` made since rest, only "
            "the part of it around `axis`. \"aim\": `bone` turns by the shortest arc so that its `axis` points at "
            "`source`. \"rotation\": `bone` gets the turn `source` made since rest. `bone` and `source` are node names "
            "of the model (`rig.info` lists them); a bone takes one constraint. `axis` (roll, aim): \"x\", \"+y\", "
            "\"-z\"... or "
            "[x, y, z], in the frame the bone has at rest. `weight` 0..1 (1): how far from the bone's own rotation "
            "towards the constrained one. `sourceFrame` (roll, rotation): a quaternion [x, y, z, w] applied to the "
            "source's turn, for a source whose axes are laid out differently from the bone's.")
        .elements("object")
        .field("status", &BoneConstraints::status,
               "Runtime state: one object per entry, {type, bone, source, used}; used:false comes with `problem`.")
        .runtime_only()
        .read_only();
}

// Feature::Mesh3D
static void register_bone_attachment(TypeRegistry& r) {
    r.add<BoneAttachment>(
         "BoneAttachment",
         "Keeps the entity on a bone of a skinned model: a sword in a hand, a hat on a head, a lamp on a belt "
         "(docs/animation/ANIMATION_3D_ATTACH.md). While it applies, the entity's world matrix is the target's, times "
         "the bone as it is drawn (after clips, IK3D, Face and SpringBones), times `offset` / `rotation` / `scale`. "
         "The "
         "Transform is not used and never written; rendering, physics, raycasts, sound, lights, particles, cameras, "
         "picking and children see the attached place. Colliders follow with one fixed step of delay, and a dynamic "
         "Rigidbody acts as kinematic while attached. Example: {\"bone\": \"hand_r\", \"offset\": [0, 0.05, 0]}.",
         "3D")
        .field("target", &BoneAttachment::target,
               "Entity with the skinned model (an Animator, or a MeshRenderer with a .gltf/.glb). Empty = the nearest "
               "ancestor with an Animator.")
        .field("bone", &BoneAttachment::bone,
               "Where to attach: a socket (rig.add_socket, or any node of the glTF), a bone (node) name, or a rig role "
               "with its side (\"hand_r\", \"head\", \"spine_2\"). A name the model does not have is logged once "
               "and the entity stays at its parent.")
        .field("offset", &BoneAttachment::offset, "Position from the bone, along the bone's own axes, in its units.")
        .field("rotation", &BoneAttachment::rotation, "Degrees from the bone's orientation, as Transform.rotation.")
        .field("scale", &BoneAttachment::scale, "Size of the entity, as Transform.scale.")
        .field("inheritScale", &BoneAttachment::inheritScale,
               "true: a scaled target or bone resizes the entity with it. false: the entity keeps the size `scale` "
               "says; its place still follows the scaled bone.")
        .field("enabled", &BoneAttachment::enabled, "false: not attached; the entity is where its Transform says.");
}

// Feature::Mesh3D
static void register_crowd(TypeRegistry& r) {
    r.add<Crowd>(
         "Crowd",
         "A crowd of up to 100000 agents that walk to a goal and steer around each other, drawn as instances of one "
         "skinned model (docs/NAVIGATION.md, \"Crowds\"). This is the configuration only: the agents are runtime data "
         "(not entities, not bodies, not saved with the scene: a loaded scene spawns them again from `count`). `count` "
         "agents appear inside `spawnArea` when the scene starts; `crowd.spawn`, `crowd.clear`, `crowd.set_goal` and "
         "`crowd.info` (a script calls them with fa.call) change and read them later. They walk the flow field of a "
         "navigation grid built from the static colliders inside `bounds` and steer around each other. Each agent "
         "picks the idle, walk or run clip of `clips` by its speed, with its own phase, and is drawn by distance "
         "as a real skinned character, a frame of a baked clip or a card of the animated impostor.",
         "3D")
        .asset_field("model", &Crowd::model, "mesh",
                     "Project-relative path of the skinned model (.glb/.gltf) every agent shows. Empty = nothing is "
                     "drawn.")
        .field("clips", &Crowd::clips,
               "Object {\"idle\": ..., \"walk\": ..., \"run\": ...}: for each, a clip name of the model or the path of "
               "a 3D clip file (*.anim3d.json). A missing key = that clip is not used (an agent that is slower than "
               "that gait plays the next one it has).")
        .elements("string")
        .asset_field("impostor", &Crowd::impostor, "any",
                     "Project-relative path of an animated impostor atlas (`model.bake_impostor` with a clip) that the "
                     "agents beyond the animated-impostor distance of the graphics preset show. Empty = none: far "
                     "agents keep the baked animation.")
        .field("count", &Crowd::count,
               "How many agents appear when the scene starts, 0 to 100000 (the graphics preset's maxCrowdAgents "
               "lowers it on a weaker device). 0 = none: add them with `crowd.spawn`. Changing it while the game runs "
               "removes the agents and spawns the new number.")
        .range(0, static_cast<float>(kMaxCrowdAgents))
        .field("spawnArea", &Crowd::spawnArea,
               "Object {\"min\": [x, y, z], \"max\": [x, y, z]} in world metres: the box the first `count` agents "
               "appear in (a random place of it for each, from the seed). The agents walk on the plane y = min y of "
               "the box. "
               "Empty = x and z within 5 m of the entity, at its height.")
        .field("goal", &Crowd::goal, "World position [x, y, z] the agents walk to when `goals` is empty.")
        .field("goals", &Crowd::goals,
               "Optional array of world positions [x, y, z]. Each agent walks to the one it was given when it "
               "appeared (by its index), so a crowd can split over several exits. Empty = every agent walks to "
               "`goal`.")
        .elements("vec3")
        .field("bounds", &Crowd::bounds,
               "Object {\"min\": [x, y, z], \"max\": [x, y, z]} in world metres: the area of the navigation grid the "
               "agents steer on. Static boxes, spheres and capsules inside it (no RigidBody3D, or a Static one) that "
               "stand "
               "higher than 0.3 m above the walking plane and start lower than 2 m above it block the agents. Agents "
               "never "
               "leave it. Empty = the spawn area grown by 20 m on x and z.")
        .field("cellSize", &Crowd::cellSize,
               "Metres a cell of the navigation grid is wide. Smaller cells follow walls more closely and cost more "
               "memory (the grid is capped at 1048576 cells: a larger area gets wider cells and one warning).")
        .range(0.05f, 100.0f)
        .field("speed", &Crowd::speed, "Walking speed in metres per second: the speed of the `walk` clip.")
        .range(0.0f, 100.0f)
        .field("maxSpeed", &Crowd::maxSpeed,
               "The fastest an agent goes, in metres per second (the speed of the `run` clip). Not below `speed`.")
        .range(0.0f, 100.0f)
        .field("radius", &Crowd::radius, "The space an agent takes, in metres: other agents keep this far apart.")
        .range(0.01f, 10.0f)
        .field("avoidance", &Crowd::avoidance,
               "0 to 1: how strongly an agent steers around the others. 0 = it walks through them, 1 = it gives way "
               "as early and as much as it can.")
        .range(0.0f, 1.0f)
        .field("neighbourRadius", &Crowd::neighbourRadius,
               "Metres around an agent in which it looks for others to avoid. Larger sees them earlier and costs more.")
        .range(0.1f, 100.0f)
        .field("maxNeighbours", &Crowd::maxNeighbours,
               "The most other agents an agent considers (the nearest ones, ties by index). Lower is faster.")
        .range(1.0f, 64.0f)
        .field("seed", &Crowd::seed,
               "0 to 2147483647 (read as an unsigned 32-bit number): mixed with world.rng() to give each agent its "
               "own animation phase and tint. The same seed in the same scene gives the same crowd.")
        .range(0.0f, 2147483647.0f)
        .field("tint", &Crowd::tint,
               "0 to 1: how much the colour of each agent differs from the model's (a different tint per agent, with "
               "no extra draw call). 0 = every agent has the model's colour.")
        .range(0.0f, 1.0f);
}

// Feature::Mesh3D
static void register_motion_matcher(TypeRegistry& r) {
    r.add<MotionMatcher>(
         "MotionMatcher",
         "Motion matching for the skinned model of the Animator on the same entity "
         "(docs/animation/ANIMATION_3D_MOTION.md, "
         "\"Motion matching\"): every `searchInterval` seconds it looks in a motion database (`anim3d.motion_db`) for "
         "the frame whose pose and future path fit `desiredVelocity` and `desiredFacing` best, and plays on from "
         "there; a jump to another frame blends over `blendTime` as an inertial offset that fades out (never a "
         "cross-fade). The matcher poses the Animator itself: the Animator's own clip does not play. The "
         "character's movement and turn go to the entity through `Animator.rootMotion` (planar or full; off = the "
         "entity is moved by something else and the matcher only poses the bones). With a CharacterController3D "
         "or a body on the entity the usual setup is `followController` on and `Animator.rootMotion` off.",
         "3D")
        .asset_field("database", &MotionMatcher::database, "any",
                     "Project-relative path of the *.motiondb.json that `anim3d.motion_db` writes next to the clips. "
                     "Empty = nothing plays (said once in the log). A database whose clips do not load, or that "
                     "was written again, is read again at the next search.")
        .field("weights", &MotionMatcher::weights,
               "Object {\"trajectory\": w, \"feet\": w, \"hips\": w} with numbers 0 or more: how much each part of "
               "the cost counts (the future path, the feet, the hip speed). A missing key = 1; a key that is not one "
               "of the three, or a value that is not a number, is said once in the log and counts 1.")
        .elements("number")
        .field("searchInterval", &MotionMatcher::searchInterval,
               "Seconds between two searches of the database (0.016 to 1; the matcher also searches at once when the "
               "frame playing no longer goes where the character wants, or when its clip ends). Shorter reacts faster "
               "and costs more.")
        .range(0.016f, 1.0f)
        .field("blendTime", &MotionMatcher::blendTime,
               "Seconds a jump to another frame takes to blend in: the difference between the old pose and the new one "
               "is kept per bone and fades out along a quintic curve, with no speed carried over. 0 = at once.")
        .range(0.0f, 1.0f)
        .field(
            "footLock", &MotionMatcher::footLock,
            "true = a foot that is planted in the clip stays where it touched down, in world space, until the "
            "clip lifts it, so it does not slide when the entity moves differently from the clip. The matcher solves "
            "the "
            "leg with the IK3D two-bone solver (no IK3D component needed) and fades the pin out over 0.15 s. A foot is "
            "planted while the playing clip lists a contact for its bone (the generated gaits do); a clip with no "
            "contacts "
            "never pins. Needs a rig with the humanoid leg roles (thigh, shin, foot).")
        .field("followController", &MotionMatcher::followController,
               "true = `desiredVelocity` (metres per second, y 0) and `desiredFacing` are read every step from the "
               "CharacterController3D of the entity, else from its dynamic RigidBody3D, else from how far the entity "
               "moved, and written back to the two fields (the facing is the direction of travel when it moves faster "
               "than 0.1 m/s, else the entity's own). false = a script sets them.")
        .field("desiredVelocity", &MotionMatcher::desiredVelocity,
               "Where the character wants to go, metres per second in world space [x, y, z] (y is ignored). Written by "
               "a script, or by the matcher when `followController` is on.")
        .field("desiredFacing", &MotionMatcher::desiredFacing,
               "The yaw the character wants to look at, in radians about +Y (0 looks along +Z). Written by a script, "
               "or by the matcher when `followController` is on.")
        .field("mirror", &MotionMatcher::mirror,
               "true = the mirrored entries of the database may be chosen (a left turn from a right turn). false = "
               "only the clips as they were made. The mirrored pose is the pose with the left and right bones "
               "swapped (names ending in _l / _r).");
}

static void register_physics2d(TypeRegistry& r) {
    // ---------------------------------------------------------- Physics ---
    r.add<RigidBody2D>(
         "RigidBody2D",
         "Puts the entity under 2D physics (Box2D). Pair it with a Collider2D. Positions are simulated in "
         "world units; gravity comes from the scene settings (gravity2D).",
         "Physics")
        .enum_field(
            "type", &RigidBody2D::type, {"static", "dynamic", "kinematic"},
            "static: never moves (walls, floors). dynamic: moved by forces and collisions. kinematic: moved only "
            "by setting velocity or the Transform; pushes dynamic bodies but is not pushed back.")
        .field("gravityScale", &RigidBody2D::gravityScale,
               "Multiplier on world gravity. 0 = floats, negative = falls upwards.")
        .field("linearDamping", &RigidBody2D::linearDamping,
               "Air resistance for movement; 0 = none, higher slows faster.")
        .range(0, 1000)
        .field("angularDamping", &RigidBody2D::angularDamping, "Air resistance for spinning.")
        .range(0, 1000)
        .field("fixedRotation", &RigidBody2D::fixedRotation,
               "true = never rotates from collisions (platformer characters).")
        .field("bullet", &RigidBody2D::bullet,
               "true = continuous collision detection, for fast small objects that would tunnel through walls.")
        .field(
            "velocity", &RigidBody2D::velocity,
            "Linear velocity [x, y] in world units per second. Read/write: writes apply before the next physics step.")
        .field("angularVelocity", &RigidBody2D::angularVelocity,
               "Spin in degrees per second (counter-clockwise positive).");

    r.add<Collider2D>("Collider2D",
                      "Collision shape for 2D physics. Without a RigidBody2D the collider acts as a static obstacle. "
                      "Colliders collide when each one's layer is included in the other's mask.",
                      "Physics")
        .enum_field("shape", &Collider2D::shape, {"box", "circle", "capsule"},
                    "Shape type; uses size (box, capsule) or radius (circle).")
        .field("size", &Collider2D::size, "box/capsule: [width, height] in world units (capsule is vertical).")
        .field("radius", &Collider2D::radius, "circle: radius in world units.")
        .field("offset", &Collider2D::offset, "Shape center offset [x, y] from the entity origin, in world units.")
        .field(
            "enabled", &Collider2D::enabled,
            "false = the collider is switched off: raycasts and overlap queries pass through it, it makes no contacts "
            "or "
            "trigger events, but the component and its settings stay. Writable at run time (a door that opened stops "
            "blocking, closing it turns the collider back on).")
        .field("isTrigger", &Collider2D::isTrigger,
               "true = sensor: reports overlaps (onTriggerEnter/Exit) but does not block movement.")
        .field("friction", &Collider2D::friction, "Surface friction; 0 = ice, 1 = grippy.")
        .range(0, 10)
        .field("restitution", &Collider2D::restitution, "Bounciness: 0 = no bounce, 1 = perfectly elastic.")
        .range(0, 1)
        .field("density", &Collider2D::density, "Mass per area; mass = density * shape area.")
        .range(0, 10000)
        .field("layer", &Collider2D::layer, "Collision category of this collider, 0..31.")
        .range(0, 31)
        .field("mask", &Collider2D::mask,
               "Bitmask of layers this collider collides with. -1 = all layers (bit i = layer i).")
        .field("oneWay", &Collider2D::oneWay,
               "One-way platform: only blocks bodies landing on it from above (the entity's +Y side); bodies can jump "
               "up through it from below and pass sideways.");

    r.add<Joint2D>(
         "Joint2D",
         "A Box2D joint on this entity's body: revolute (a hinge / pendulum / wheel axle), distance (a rope or spring "
         "of fixed length), prismatic (a slider along an axis) or weld (glue two bodies together). Both this entity "
         "and `connected` need a RigidBody2D (or a Collider2D, which makes a static body); leave `connected` empty to "
         "pin to the world. Lengths and anchors are world units (pixels), angles degrees; created when the entity "
         "is, destroyed with either body or when the component is removed. Changing type, connected, anchors, axis or "
         "collideConnected rebuilds the joint; limits, motor, spring and length apply live, so scripts can toggle a "
         "motor. "
         "Positive angle, motor speed and translation move THIS entity counter-clockwise / along +axis relative to "
         "`connected` (the axis is in the connected body's frame, the world's when empty). Reaction force, angle and "
         "translation are read-only runtime fields.",
         "Physics")
        .enum_field("type", &Joint2D::type, {"revolute", "distance", "prismatic", "weld"},
                    "revolute: the bodies share the anchor point and may turn around it. distance: the anchors stay "
                    "`length` apart "
                    "(a spring when enableSpring). prismatic: the anchor slides along `axis` and the bodies cannot "
                    "turn relative "
                    "to each other. weld: the bodies stay rigidly together (soft with springHertz > 0).")
        .field("connected", &Joint2D::connected,
               "Id of the other entity (it needs a body). Empty (leave it out, null or \"\") = the joint is fixed to "
               "the world and connectedAnchor is a world position.")
        .field(
            "anchor", &Joint2D::anchor,
            "Joint point [x, y] in THIS entity's local space (scaled by Transform.scale), world units from its origin.")
        .field("connectedAnchor", &Joint2D::connectedAnchor,
               "Joint point [x, y] in the connected entity's local space; a world position when `connected` is empty. "
               "For a hinge "
               "both anchors name the same spot in the world when the joint is created.")
        .field("axis", &Joint2D::axis,
               "Prismatic only: slide direction [x, y] in this entity's local space; normalised. [1, 0] slides along "
               "local x.")
        .field("collideConnected", &Joint2D::collideConnected,
               "true: the two joined bodies still collide with each other (default false).")
        .field("length", &Joint2D::length,
               "Distance only: rest length in world units. 0 = the distance between the anchors when the joint is "
               "created.")
        .range(0, 1000000)
        .field("enableLimit", &Joint2D::enableLimit,
               "Limit the motion: revolute angle, prismatic translation, or distance length (needs enableSpring to "
               "stretch).")
        .field("lowerLimit", &Joint2D::lowerLimit,
               "Lower limit: revolute degrees (between -178 and 178, 0 = the pose at creation), prismatic translation "
               "in world units "
               "(0 = anchors coincide), distance minimum length in world units.")
        .field("upperLimit", &Joint2D::upperLimit, "Upper limit, same units as lowerLimit.")
        .field("enableMotor", &Joint2D::enableMotor,
               "Drive the joint at motorSpeed with at most maxMotorTorque. Revolute and prismatic; a distance joint "
               "motor works only with enableSpring.")
        .field("motorSpeed", &Joint2D::motorSpeed,
               "Target speed: revolute degrees per second (positive = counter-clockwise), prismatic / distance world "
               "units per second.")
        .field("maxMotorTorque", &Joint2D::maxMotorTorque,
               "Strongest push the motor may apply: a torque for a revolute joint, a force for prismatic and distance "
               "joints (the same units as "
               "physics.applyForce). 0 = the motor does nothing.")
        .range(0, 1e12f)
        .field("enableSpring", &Joint2D::enableSpring,
               "Revolute, prismatic, distance: make the free motion springy, pulling towards the rest pose (angle 0, "
               "translation 0, `length`).")
        .field("springHertz", &Joint2D::springHertz,
               "Spring stiffness in cycles per second (about 1 = a slow bounce, 5 = stiff). Weld joints: 0 = rigid, "
               "above 0 = a soft weld "
               "(no enableSpring needed).")
        .range(0, 1000)
        .field("dampingRatio", &Joint2D::dampingRatio, "Spring damping: 0 = bounces on, 1 = settles without overshoot.")
        .range(0, 100)
        .field("reactionForce", &Joint2D::reactionForce,
               "Runtime: the force [x, y] the joint applied last step to hold the bodies (same units as "
               "physics.applyForce). Compare it with a limit to break a rope.")
        .runtime_only()
        .read_only()
        .field("reactionTorque", &Joint2D::reactionTorque, "Runtime: the torque the joint applied last step.")
        .runtime_only()
        .read_only()
        .field("angle", &Joint2D::angle,
               "Runtime: revolute and weld: the current joint angle in degrees (0 = the pose at creation).")
        .runtime_only()
        .read_only()
        .field("translation", &Joint2D::translation,
               "Runtime: prismatic: the current slide position; distance: the current length, in world units.")
        .runtime_only()
        .read_only();
}

// Feature::Physics3D
static void register_physics3d(TypeRegistry& r) {
    r.add<RigidBody3D>(
         "RigidBody3D",
         "Simple 3D physics body for arcade games (spheres, oriented boxes, capsules and convex hulls; a "
         "triangle-mesh collider is for static level geometry only). Pair it with a Collider3D; add a "
         "Joint3D to hinge it to the world or to another body. A capsule body with lockRotation is a "
         "simple physics character (for a controller that slides, climbs steps and checks slopes use "
         "CharacterController3D instead). "
         "Gravity comes from scene settings (gravity3D). Fast bodies are swept against every solid collider "
         "(continuous collision, automatic). A dynamic BOX is a rigid body: collisions and friction apply "
         "torque at the contact points (inertia from its size and mass), so it tips over a ledge, tumbles "
         "and settles on a face; set lockRotation for a character or an upright crate. A sphere is an "
         "arcade rolling ball by default (rollWithMotion = true: spun to match its motion, contacts never "
         "turn it); with rollWithMotion = false it is a rigid body too: friction at the contact point spins "
         "it, so it rolls down slopes and a glancing hit spins it. A tumbling box precesses like a real one. A dynamic "
         "body "
         "whose fastest point stays under 5 cm/s for half a second falls asleep together with the bodies it touches "
         "(no cost, no events); in a pile of 64 or more bodies up to one in 64 may still creep, slower than 0.3 m/s, "
         "and the pile sleeps anyway. It wakes when touched by something moving, when gameplay writes its position, "
         "rotation or velocity, applies a force, places a static or kinematic body on it, or when what it rests on "
         "goes away. A slow rotating body pressed against another dynamic body loses speed (1/s below 0.5 m/s), so "
         "a capsule rolling on a pile comes to rest; a body alone on the ground keeps its motion.",
         "Physics")
        .enum_field("type", &RigidBody3D::type, {"static", "dynamic", "kinematic"},
                    "static: never moves. dynamic: moved by gravity and collisions. kinematic: moved only by "
                    "velocity/Transform.")
        .field("mass", &RigidBody3D::mass, "Mass in kilograms (affects collision responses between dynamic bodies).")
        .range(0.0001f, 1000000)
        .field("gravityScale", &RigidBody3D::gravityScale, "Multiplier on world gravity.")
        .field("linearDamping", &RigidBody3D::linearDamping, "Air resistance; 0 = none.")
        .range(0, 1000)
        .field("velocity", &RigidBody3D::velocity, "Linear velocity [x, y, z] in meters per second. Read/write.")
        .field(
            "angularVelocity", &RigidBody3D::angularVelocity,
            "Rotation speed in degrees/second around x, y, z; integrated into Transform.rotation each step. Read/write "
            "(writing it wakes a sleeping body). A box spinning about a non-principal axis keeps its angular "
            "momentum, so this vector wanders (precession) while it tumbles.")
        .field("rollWithMotion", &RigidBody3D::rollWithMotion,
               "Sphere colliders only. true (default, arcade ball): while it touches the ground the sphere is spun to "
               "match its rolling motion (sets angularVelocity from the horizontal velocity) and uses rolling "
               "resistance (rollingFriction) instead of sliding friction; contacts never turn it, so setting velocity "
               "every frame steers it exactly. false: the sphere is a rigid body (solid-sphere inertia 2/5 m r^2): "
               "friction at the contact point spins it, so on a slope it rolls (spin = speed / radius) and a glancing "
               "hit makes it spin; on flat ground it keeps rolling until angularDamping / linearDamping or an obstacle "
               "stops it. Add lockRotation for a ball that slides and is never spun by contacts.")
        .field(
            "rollingFriction", &RigidBody3D::rollingFriction,
            "Rolling resistance of a dynamic sphere with rollWithMotion = true: friction cap = rollingFriction * "
            "normal "
            "force, replacing the sliding friction of its contacts, so on flat ground its speed decays by about "
            "rollingFriction * gravity per second (default 0.02 rolls about 23 m from 3 m/s; 0 never slows down). "
            "Ignored "
            "when rollWithMotion is false (then Collider3D.friction acts at the contact point of the rigid sphere) and "
            "for boxes.")
        .range(0, 10)
        .field(
            "angularDamping", &RigidBody3D::angularDamping,
            "Rotation drag of a dynamic body: angularVelocity is divided by (1 + dt * angularDamping) every step, so "
            "0 = a spinning body keeps spinning in the air, larger values slow it down faster.")
        .range(0, 1000)
        .field("lockRotation", &RigidBody3D::lockRotation,
               "true = collisions and friction never turn this body (a dynamic box, or a sphere with rollWithMotion = "
               "false): it stays upright and slides, as boxes did before rotation dynamics. Use it for characters and "
               "upright crates. angularVelocity and Transform.rotation written by gameplay still turn it. A "
               "rollWithMotion sphere is never turned by contacts either way.")
        .field("chainDrag", &RigidBody3D::chainDrag,
               "Extra damping (1/s, linear and angular) of a dynamic body that is part of a chain of three or more "
               "jointed dynamic bodies, so that a rope bridge settles. Such a body falls and swings slower than a free "
               "one (at about 10 m/s at most with 1). 0 turns it off: use it for ragdolls and chains that must swing "
               "or fall at full speed. Default 1; no effect outside such a chain.")
        .range(0, 1000)
        .field("centerOfMass", &RigidBody3D::centerOfMass,
               "Where the centre of mass is, as an offset from the centre of the Collider3D on the entity's own axes, "
               "multiplied by Transform.scale (like the collider's offset). 0,0,0 (default) is the centre of the "
               "collider. A dynamic body turns about it: forces, contacts and joints act around it. Lower it to keep a "
               "vehicle from rolling over. linearVelocity is the velocity of this point. No effect on a body physics "
               "does not turn (kinematic, static, a character, lockRotation without joints, a rollWithMotion sphere).")
        .field("inertiaScale", &RigidBody3D::inertiaScale,
               "Multiplies the inertia about each of the body's own axes (x, y, z), which the collider and the mass "
               "give: 2 takes twice the torque to spin up about that axis. Default 1,1,1; each is limited to "
               "0.001..1000.");

    r.add<Collider3D>(
         "Collider3D",
         "Collision shape for 3D physics: box, sphere, capsule, convex hull, triangle mesh or heightfield (terrain). "
         "Boxes, capsules "
         "and meshes are ORIENTED: they follow the entity's world rotation (parents included), so a box "
         "rotated 45 degrees blocks at its rotated edge. Scaled by the Transform scale. A `mesh` collider is "
         "for level geometry and needs a static body (no RigidBody3D, or type static): a dynamic or "
         "kinematic body with one is reported as an error and ignored. The same holds for a `heightfield`, whose "
         "grid of heights is the Heightfield3D on the same entity.",
         "Physics")
        .enum_field(
            "shape", &Collider3D::shape, {"box", "sphere", "capsule", "convex", "mesh", "heightfield"},
            "box: uses size. sphere: uses radius. capsule: uses radius and height, along the entity's local Y. "
            "convex: the convex hull of the vertices of `mesh` (any dynamic body, fast). mesh: the triangles of "
            "`mesh` (static level geometry only; concave shapes, ramps). heightfield: the grid of heights of the "
            "Heightfield3D component on the same entity (static terrain only; much cheaper than a mesh, a body only "
            "tests the cells under it, the ground is solid up to 8 m below the surface (see Heightfield3D), and "
            "editing the heights updates only what changed).")
        .field("size", &Collider3D::size,
               "box: full extents [x, y, z] in meters along the entity's own (rotated) axes, before Transform scale.")
        .field("radius", &Collider3D::radius, "sphere and capsule: radius in meters.")
        .field("height", &Collider3D::height,
               "capsule: full height in meters from tip to tip along the entity's local Y (so the straight part is "
               "height - 2 * radius; never less than 2 * radius).")
        .range(0.002f, 100000)
        .field(
            "mesh", &Collider3D::mesh,
            "convex / mesh shapes: a built-in primitive name (\"cube\", \"sphere\", \"plane\", \"cylinder\", "
            "\"capsule\", \"cone\", \"quad\", the same sizes as MeshRenderer) or a project-relative path to a "
            ".gltf/.glb model (every mesh node of the file, with its node transform), or the `id` (\"mesh:3\") of a "
            "procedural mesh "
            "made with mesh.create() (the collider is rebuilt whenever the mesh is updated). Use the same value as the "
            "MeshRenderer so the collider matches what is drawn.")
        .field(
            "meshError", &Collider3D::meshError,
            "convex / mesh shapes of a .gltf/.glb model: 0 (default) collides with the source mesh. Above 0, with a "
            "coarser mesh no further than this from it (metres of the model, before Transform scale), cut from its "
            "mesh clusters: the same bytes on every platform. A project makes the model's cluster file when the "
            "collider loads and the cache has none, whatever the import settings. Exports pack it for the models that "
            "scenes and prefabs give a meshError; one set only by a script has it in a desktop export with "
            "render.meshClusters true. When the cut cannot be made the source mesh collides and a warning says why.")
        .range(0, 1000)
        .field("displaced", &Collider3D::displaced,
               "convex / mesh shapes: true collides with what the displacementMap of the entity's MeshRenderer draws, "
               "the same on every platform and within meshError of that geometry. meshError 0 takes a quarter of "
               "displacementScale, from 0.005 to 0.05, and at most 200000 triangles. A `mesh` given here that is not "
               "the MeshRenderer's wins, with a warning. false (default) collides with the mesh without the relief. "
               "When the geometry cannot be made the plain mesh collides and a warning says why.")
        .field(
            "offset", &Collider3D::offset,
            "Shape center offset [x, y, z] from the entity origin, scaled and rotated with the entity (for convex and "
            "mesh: where the model's own origin sits).")
        .field(
            "enabled", &Collider3D::enabled,
            "false = the collider is switched off: raycasts, shape casts and overlap queries pass through it, it makes "
            "no contacts or trigger events and the NavMesh bake leaves it out, but the component and its settings "
            "stay. "
            "Writable at run time (a door that opened stops blocking, closing it turns the collider back on).")
        .field("isTrigger", &Collider3D::isTrigger, "true = sensor: reports overlaps but does not block movement.")
        .field("friction", &Collider3D::friction, "Surface friction; 0 = ice, 1 = grippy.")
        .range(0, 10)
        .field("restitution", &Collider3D::restitution, "Bounciness: 0 = none, 1 = perfectly elastic.")
        .range(0, 1)
        .field("layer", &Collider3D::layer, "Collision category of this collider, 0..31.")
        .range(0, 31)
        .field("mask", &Collider3D::mask, "Bitmask of layers this collider collides with. -1 = all layers.")
        .field("noCollideGroup", &Collider3D::noCollideGroup,
               "Colliders with the same non-empty value do not collide with each other: no contacts, no trigger events "
               "between them, whatever their layer and mask say (the bones of one ragdoll, the parts of one machine). "
               "Raycasts, shape casts and overlap queries still find them. A CharacterController3D has no group: keep "
               "it off its own bone colliders with layer and mask. Empty = no group.")
        .field(
            "surface", &Collider3D::surface,
            "The ground a wheel meets on this collider: asphalt, dirt, grass, sand, gravel, snow, ice, their wet "
            "forms (wetAsphalt...) or one of \"surfaces\" in factoria.json (docs/VEHICLES.md). It sets grip, rolling "
            "resistance, dust and marks; it is not derived from friction and does not change how bodies slide. "
            "Empty = asphalt.")
        .field("navObstacle", &Collider3D::navObstacle,
               "true = a NavMesh3D does not bake this collider into the ground (a crate, a gate, a door that moves): "
               "it blocks the navigation cells it covers, plus the agent's radius, wherever it is NOW, and the "
               "affected cells are marked again each time it moves, so nav.findPath goes around it. Use it on anything "
               "that moves or is removed during play; static level geometry needs nothing.")
        .field(
            "navWalkable", &Collider3D::navWalkable,
            "true = a NavMesh3D does not bake this collider either, but its TOP surface is walkable wherever it is "
            "NOW: put it on a kinematic body or a body held by a joint that characters stand on (a rope-bridge plank, "
            "a seesaw, a moving platform, a lift). The cells it covers are added to the navigation mesh and marked "
            "again each time it moves (only the cells it left and entered), and they join the ground around them "
            "within stepHeight, so nav.findPath crosses a bridge, rides a platform that is docked and says "
            "`disconnected` while it is away. The ground under it is blocked meanwhile. Surfaces steeper than "
            "maxSlope are not walkable. Wins over navObstacle when both are set.");

    r.add<Heightfield3D>(
         "Heightfield3D",
         "The grid of heights of a terrain collider: put it with a Collider3D whose shape is \"heightfield\" on a "
         "static entity (no RigidBody3D, or type static). Spheres, capsules, boxes and convex bodies, raycasts, shape "
         "casts, overlap queries and CharacterController3D collide with it; each grid cell is two triangles and a body "
         "only tests the cells under it. Sample (row r, column c) is heights[r * columns + c], at x = (c - (columns - "
         "1) / 2) * cellSize.x and z = (r - (rows - 1) / 2) * cellSize.y from the entity origin (the grid is centred "
         "on it; Transform scale and rotation apply, Collider3D.offset moves it) and at y = heights[i] * heightScale "
         "+ heightOffset. Cell (r, c) joins the samples (r, c), (r + 1, c), (r, c + 1), (r + 1, c + 1) and is split "
         "along the diagonal from (r, c) to (r + 1, c + 1). The ground is solid down to 8 m below its lowest "
         "sample: a body that is under the surface of a solid cell, whether the terrain was raised under it in one "
         "edit or it was put there, is pushed back up along the normal of the triangle over its centre, as long as "
         "the cell under the centre of the body is not a hole, the centre is inside the grid's x and z extent and the "
         "body's lowest point is at most 8 m below the surface there. A body under a hole cell, outside the grid or "
         "deeper than 8 m is not pushed: it keeps falling (so does one that fell through a hole and then slid "
         "sideways under solid ground deeper than that). Edit the grid at run time (a brush stroke, a crater: assign "
         "the changed array from a script, or `heights.set(i, v)` in C++): physics reads only the span between the "
         "first and last sample that changed, recomputes the bounds incrementally and wakes only the sleeping "
         "bodies near them; replacing the whole array or changing rows, columns, cellSize, heightScale or heightOffset "
         "rebuilds the field and wakes every body on it. A mistake (a wrong array length, a NaN, fewer than 2 rows or "
         "columns) is reported once, with what to change, and the collider is ignored.",
         "Physics")
        .field("rows", &Heightfield3D::rows,
               "Number of samples along z (>= 2, at most 4096). The field has rows - 1 cells in that direction. "
               "heights must hold rows * columns numbers.")
        .range(2, 4096)
        .field("columns", &Heightfield3D::columns,
               "Number of samples along x (>= 2, at most 4096). The field has columns - 1 cells in that direction.")
        .range(2, 4096)
        .field("cellSize", &Heightfield3D::cellSize,
               "Distance in meters between neighbouring samples [x, z] (both > 0), before Transform.scale. The field "
               "is (columns - 1) * cellSize.x wide and (rows - 1) * cellSize.y deep.")
        .field("heightScale", &Heightfield3D::heightScale,
               "Meters of height per unit of `heights` (world y = heights[i] * heightScale + heightOffset). Changing "
               "it rebuilds the whole field; edit `heights` for local changes.")
        .field("heightOffset", &Heightfield3D::heightOffset, "Meters added to every scaled height.")
        .field("heights", &Heightfield3D::heights,
               "rows * columns finite numbers, row by row (sample (r, c) at index r * columns + c; row 0 is the most "
               "negative z, column 0 the most negative x). A flat array of numbers on disk and in commands, a "
               "Float32Array in scripts. Writing single elements is cheap: physics reads only the ones that changed. "
               "A length other than rows * columns, or a NaN or infinite value, makes the collider be ignored with a "
               "message naming the fix.")
        .field("holes", &Heightfield3D::holes,
               "Cells without collision (a cave mouth, a pit): (rows - 1) * (columns - 1) numbers, row by row, 1 = "
               "hole, 0 = solid (cell (r, c) at index r * (columns - 1) + c). Empty (default) = no holes; any other "
               "length is an error. A body falls through a hole and is held by the cells around it.");

    r.add<Joint3D>(
         "Joint3D",
         "Joins this entity's RigidBody3D to another body or to the world: a hinge (door, pendulum, wheel), a "
         "ball joint (rope link, ragdoll shoulder, with a swing cone and a twist range), a fixed joint (welds the "
         "two bodies), a slider (piston, drawer, lift), a distance joint (rod, rope, spring) or a sixDof joint "
         "(each of three translations and three rotations locked, free or limited). Solved together "
         "with the contacts. Put it on the body that moves; set `connected` to the other entity (empty = the "
         "world). A jointed dynamic body is always a rotating rigid body. Bodies joined together fall asleep "
         "together once the whole chain is at rest (a speed motor keeps its bodies awake), so a settled rope "
         "bridge costs nothing. With breakForce or breakTorque it breaks under load. A chain of three or more jointed "
         "bodies is solved with extra iterations, so planks "
         "of any width hang still without heavy damping, and jointed bodies of very different masses with more still. "
         "A body held by a joint moves no faster than 1000 m/s and turns no faster than 1000 rad/s. "
         "The joint holds the pose the bodies have when it is "
         "first simulated (autoAnchor); limits are measured from that pose, which is saved in `reference`, so a "
         "scene saved with a door half open loads with the same limits.",
         "Physics")
        .enum_field("type", &Joint3D::type, {"hinge", "ball", "fixed", "slider", "distance", "sixDof"},
                    "hinge: rotation about `axis` only. ball: free rotation about the anchor point (swingLimit and "
                    "the twist limits bound it). fixed: no relative movement at all. slider: movement along `axis` "
                    "only, no rotation. distance: the two anchor points are kept a length apart (rigid, between "
                    "limits, or on a spring); the bodies turn freely. sixDof: each translation (linearX, linearY, "
                    "linearZ) and rotation (angularX, angularY, angularZ) about the joint's own axes is locked, free "
                    "or limited, each with an optional motor and spring. Its axes: Z is `axis`, X is `swingAxis`, "
                    "Y = Z x X (with the defaults, this entity's local axes).")
        .field("connected", &Joint3D::connected,
               "The other body's entity id. Empty (leave it out, null or \"\") = the world: the anchor point stays "
               "where it is. The entity needs a RigidBody3D (any type) or a Collider3D.")
        .field("anchor", &Joint3D::anchor,
               "Joint point [x, y, z] in THIS entity's local space (scaled and rotated with it): the pendulum's pivot, "
               "the door's hinge edge.")
        .field("connectedAnchor", &Joint3D::connectedAnchor,
               "Joint point in the connected entity's local space, or a world position when `connected` is empty. "
               "Ignored while autoAnchor is true, except by a distance joint, which always uses it.")
        .field(
            "autoAnchor", &Joint3D::autoAnchor,
            "true (default): connectedAnchor is computed from `anchor` when the joint is created, so the bodies stay "
            "joined exactly where they are. false: use connectedAnchor as given (the bodies are pulled together). "
            "A distance joint ignores it (its two points are apart by design).")
        .field("axis", &Joint3D::axis,
               "[x, y, z] in THIS entity's local space (normalized): the hinge's rotation axis, the slider's direction "
               "of movement, the ball joint's twist axis and the centre of its swing cone, a sixDof joint's Z axis "
               "(its twist axis).")
        .field("useLimits", &Joint3D::useLimits,
               "hinge, slider, distance: keep the value between lowerLimit and upperLimit. A ball joint has its own "
               "swing and twist limits and ignores this.")
        .field("lowerLimit", &Joint3D::lowerLimit,
               "hinge: lowest angle in degrees, relative to the reference pose (0 there). slider: lowest position in "
               "meters along `axis` (0 in the reference pose, or at connectedAnchor when autoAnchor is false). "
               "distance: shortest length in meters (below 0 counts as 0).")
        .range(-100000, 100000)
        .field("upperLimit", &Joint3D::upperLimit,
               "hinge: highest angle in degrees. slider: highest position in meters. distance: longest length in "
               "meters.")
        .range(-100000, 100000)
        .field("swingLimit", &Joint3D::swingLimit,
               "ball: the most `axis` may lean away from where it pointed in the reference pose, in degrees: a cone. "
               "Turning about `swingAxis` when swingLimit2 differs. 180 (default) = free; other values go up to 179.")
        .range(0, 180)
        .field("swingLimit2", &Joint3D::swingLimit2,
               "ball: the cone's half angle for turning about axis x swingAxis, making it elliptical (a shoulder or "
               "hip goes further one way than the other). 0 (default) = the same as swingLimit.")
        .range(0, 180)
        .field("swingAxis", &Joint3D::swingAxis,
               "ball, elliptical cone: the direction [x, y, z] in THIS entity's local space that swingLimit turns "
               "about; only its part perpendicular to `axis` counts. [0, 0, 0] (default) = the engine picks one, so "
               "set it when swingLimit2 differs from swingLimit. sixDof: the joint's X axis ([0, 0, 0] = this "
               "entity's +X when `axis` is [0, 0, 1]).")
        .field("twistLowerLimit", &Joint3D::twistLowerLimit,
               "ball: lowest twist about `axis` in degrees from the reference pose. -180 (default) = no lower limit.")
        .range(-180, 180)
        .field("twistUpperLimit", &Joint3D::twistUpperLimit,
               "ball: highest twist about `axis` in degrees from the reference pose. 180 (default) = no upper limit.")
        .range(-180, 180)
        .field("length", &Joint3D::length,
               "distance: the rest length in meters between the two anchor points. 0 (default) = the length they are "
               "apart when the joint is first simulated. Without a spring and with useLimits on, only the limits "
               "count (a rope).")
        .range(0, 100000)
        .field("enableSpring", &Joint3D::enableSpring,
               "distance: hold `length` with a spring (springHertz, dampingRatio) instead of rigidly; useLimits still "
               "bounds how far it stretches.")
        .field("springHertz", &Joint3D::springHertz,
               "distance spring: stiffness in cycles per second (1 = one bounce a second, whatever the mass; 4..8 is "
               "a stiff suspension). 0 = the spring does nothing.")
        .range(0, 1000)
        .field("dampingRatio", &Joint3D::dampingRatio,
               "distance spring: 0 = bounces forever, 1 = returns without overshooting; 0.2..0.7 suits a vehicle.")
        .range(0, 1000)
        .field("useMotor", &Joint3D::useMotor,
               "hinge, slider: drive the joint at motorSpeed (a wheel, an opening door, a lift).")
        .field("motorSpeed", &Joint3D::motorSpeed,
               "Motor target speed of this body relative to the connected one, about or along `axis`: degrees/second "
               "for a hinge, meters/second for a slider.")
        .field("maxMotorTorque", &Joint3D::maxMotorTorque,
               "The most the motor may apply: newton-meters for a hinge, newtons for a slider (more than mass * 9.81 "
               "to lift a body), newton-meters for the orientation motor of a ball or sixDof joint (motorHertz); "
               "0 = no motor.")
        .range(0, 1000000)
        .field("collideConnected", &Joint3D::collideConnected,
               "false (default): the two joined bodies do not collide with each other. true: they do.")
        .field("damping", &Joint3D::damping,
               "Resistance to the two bodies turning relative to each other, per second: each physics sub-step the "
               "relative angular velocity (about the axis for a hinge, every axis for a ball, distance or sixDof "
               "joint) is "
               "divided by 1 + damping * dt. 0 (default) = free; 1 takes the swing out of a door in a few seconds; "
               "2..5 stops a rope-bridge plank ringing. A chain of 3+ bodies already settles without it.")
        .range(0, 1000)
        .field("reference", &Joint3D::reference,
               "Written by the engine the first time the joint is simulated: the pose limits and angles are measured "
               "from (18 numbers, not meant to be edited). It is saved with the scene. Changing type, connected, axis, "
               "anchor or autoAnchor takes it again from the pose then, as does connectedAnchor when it names a point "
               "of the `connected` body (autoAnchor false, or a distance joint); set it to [] to do that yourself "
               "after moving or turning a body by hand, also for a duplicated or pasted copy of a joint to the world, "
               "which keeps the original's. The slider position and the distance length in it follow the entity's "
               "scale (an instance twice as big has them doubled; lowerLimit, upperLimit and length stay in meters). "
               "A prefab made from an entity leaves it out for a joint to the world or to a body outside the prefab, "
               "so each instance takes its own, and prefab.overrides, prefab.apply and prefab.revert do not count it "
               "as a difference.")
        .field("referenceBody", &Joint3D::referenceBody,
               "Written by the engine: the `connected` entity `reference` was taken against.")
        .field("angle", &Joint3D::angle,
               "Runtime: the current hinge angle in degrees, relative to the reference pose; a sixDof joint's twist "
               "about its Z axis (about X or Y when that is the only axis it turns about). 0 for the other types.")
        .runtime_only()
        .read_only()
        .field("translation", &Joint3D::translation,
               "Runtime, read only: a slider's position along `axis` in meters (the value the limits bound), or a "
               "distance joint's current length. 0 for the other types.")
        .runtime_only()
        .read_only()
        .field(
            "stalled", &Joint3D::stalled,
            "Runtime, read only: true while a motor (useMotor with a non-zero motorSpeed) cannot move the joint: the "
            "relative speed stayed below a tenth of motorSpeed for a quarter of a second, e.g. a gate pushing against "
            "a wall, or a maxMotorTorque too low for the load. False when the joint simply reached its limit. "
            "Scripts read it to open another way or raise the torque. hinge and slider only.")
        .runtime_only()
        .read_only()
        .enum_field("linearX", &Joint3D::linearX, {"locked", "free", "limited"},
                    "sixDof: movement along the joint's X axis. locked (default), free, or limited to "
                    "linearLower.x .. linearUpper.x.")
        .enum_field("linearY", &Joint3D::linearY, {"locked", "free", "limited"},
                    "sixDof: movement along the joint's Y axis: locked, free, or limited to the y of linearLower and "
                    "linearUpper.")
        .enum_field("linearZ", &Joint3D::linearZ, {"locked", "free", "limited"},
                    "sixDof: movement along the joint's Z axis (`axis`): locked, free, or limited to the z of "
                    "linearLower and linearUpper.")
        .enum_field("angularX", &Joint3D::angularX, {"locked", "free", "limited"},
                    "sixDof: swing about the joint's X axis: locked, free, or limited to angularLower.x .. "
                    "angularUpper.x degrees. With angularY and angularZ locked it turns as a hinge does, full turns "
                    "included; with another one unlocked a swing stays within 180 degrees.")
        .enum_field("angularY", &Joint3D::angularY, {"locked", "free", "limited"},
                    "sixDof: swing about the joint's Y axis: locked, free, or limited to the y of angularLower and "
                    "angularUpper. Alone, as angularX, it turns as a hinge does.")
        .enum_field("angularZ", &Joint3D::angularZ, {"locked", "free", "limited"},
                    "sixDof: twist about the joint's Z axis (`axis`): locked, free, or limited to the z of "
                    "angularLower and angularUpper.")
        .field("linearLower", &Joint3D::linearLower,
               "sixDof: lowest position in meters of each limited translation [x, y, z], from the reference pose.")
        .field("linearUpper", &Joint3D::linearUpper,
               "sixDof: highest position in meters of each limited translation [x, y, z].")
        .field("angularLower", &Joint3D::angularLower,
               "sixDof: lowest angle in degrees of each limited rotation [x, y, z], from the reference pose (-179 to "
               "179). X and Y are the two components of the swing of the Z axis, Z is the twist about it.")
        .field("angularUpper", &Joint3D::angularUpper,
               "sixDof: highest angle in degrees of each limited rotation [x, y, z] (-179 to 179).")
        .field("linearMotorSpeed", &Joint3D::linearMotorSpeed,
               "sixDof: target speed in meters/second of this body along each joint axis [x, y, z]. Only the axes "
               "with a linearMotorForce have a motor.")
        .field("linearMotorForce", &Joint3D::linearMotorForce,
               "sixDof: the most force in newtons each translation motor [x, y, z] may apply; 0 (default) = no motor "
               "on that axis. A speed of 0 with a force is a brake.")
        .field("angularMotorSpeed", &Joint3D::angularMotorSpeed,
               "sixDof: target speed in degrees/second of this body about each joint axis [x, y, z]. Only the axes "
               "with an angularMotorTorque have a motor.")
        .field("angularMotorTorque", &Joint3D::angularMotorTorque,
               "sixDof: the most torque in newton-meters each rotation motor [x, y, z] may apply; 0 (default) = no "
               "motor on that axis. A speed of 0 with a torque is a brake.")
        .field("linearSpringHertz", &Joint3D::linearSpringHertz,
               "sixDof: stiffness in cycles per second of the spring of each translation [x, y, z] towards "
               "linearSpringRest, whatever the mass; 0 (default) = no spring on that axis.")
        .field("linearSpringDamping", &Joint3D::linearSpringDamping,
               "sixDof: damping ratio of each translation spring [x, y, z]: 0 = bounces on, 1 (default) = returns "
               "without overshooting.")
        .field("linearSpringRest", &Joint3D::linearSpringRest,
               "sixDof: the position in meters each translation spring [x, y, z] pulls towards.")
        .field("angularSpringHertz", &Joint3D::angularSpringHertz,
               "sixDof: stiffness in cycles per second of the spring of each rotation [x, y, z] towards "
               "angularSpringRest, whatever the inertia; 0 (default) = no spring on that axis.")
        .field("angularSpringDamping", &Joint3D::angularSpringDamping,
               "sixDof: damping ratio of each rotation spring [x, y, z]: 0 = swings on, 1 (default) = returns without "
               "overshooting.")
        .field("angularSpringRest", &Joint3D::angularSpringRest,
               "sixDof: the angle in degrees each rotation spring [x, y, z] pulls towards.")
        .field("targetRotation", &Joint3D::targetRotation,
               "ball, sixDof: the orientation motor's target as euler degrees [x, y, z] in this entity's local axes: "
               "its rotation relative to the connected body, counted from the reference pose ([0, 0, 0] = that "
               "pose). Needs motorHertz and maxMotorTorque. It may be written every step.")
        .field("motorHertz", &Joint3D::motorHertz,
               "hinge, ball, sixDof: stiffness of the orientation motor in cycles per second towards targetRotation, "
               "whatever the inertia; 0 (default) = no motor. 2..8 suits a limb. A hinge only turns about its axis, "
               "so only that part of targetRotation counts.")
        .range(0, 1000)
        .field("motorDampingRatio", &Joint3D::motorDampingRatio,
               "hinge, ball, sixDof: damping ratio of the orientation motor: 1 (default) = reaches the target without "
               "overshooting, below 1 = springy.")
        .range(0, 1000)
        .field(
            "breakForce", &Joint3D::breakForce,
            "The joint breaks when the force it applies, in newtons averaged over one physics step, goes over "
            "this: `broken` becomes true and the event \"joint.broken\" is sent. 0 (default) = never. A hanging "
            "mass pulls with mass * 9.81. The push that brings drifted anchors back together is not counted. A joint "
            "just made or loaded (or made again by broken = false) does not break in its first 0.2 s of simulation, "
            "neither by breakForce nor by breakTorque, while the solver finds its load; changing its fields does "
            "not start that time again.")
        .range(0, 1000000000)
        .field("breakTorque", &Joint3D::breakTorque,
               "The joint breaks when the torque it applies about the joint point (locked and limited rotations, "
               "motors, springs, damping), in newton-meters averaged over one physics step, goes over this; 0 "
               "(default) = never.")
        .range(0, 1000000000)
        .field("broken", &Joint3D::broken,
               "true = the joint does nothing and the two bodies collide with each other again. Set by the engine "
               "when breakForce or breakTorque is passed (saved with the scene); a script may set it to let go "
               "without the event. Back to false the joint is made again as when the scene loads: with autoAnchor at "
               "the point where the bodies are now, with angles still counted from `reference` (set reference to [] "
               "to join them as they are now).")
        .field("reactionForce", &Joint3D::reactionForce,
               "Runtime: the force [x, y, z] in newtons (world axes) the joint applied to this body, averaged over "
               "the last physics step; kept while the bodies sleep, 0 once broken.")
        .runtime_only()
        .read_only()
        .field("reactionTorque", &Joint3D::reactionTorque,
               "Runtime: the torque [x, y, z] in newton-meters (world axes, about the joint point) the joint applied "
               "to this body, averaged over the last physics step.")
        .runtime_only()
        .read_only();

    r.add<Ragdoll>(
         "Ragdoll",
         "A character physics can take over: it falls, is hit, lies and gets up again "
         "(docs/animation/ANIMATION_RAGDOLL.md). `ragdoll.create` adds it, together with the bodies: the direct "
         "children with a BoneAttachment, a RigidBody3D and a Collider3D. Set `state` to \"ragdoll\" (or call "
         "ragdoll.activate) and each body leaves its bone with the pose and speed it has; the bones then follow the "
         "bodies and the entity follows the pelvis, while root motion, IK3D and the character controller of the "
         "character stop. Set `state` to \"gettingUp\" (or call ragdoll.recover) to stand up again: it picks the "
         "get-up clip nearest to how the body lies, stands there and blends back to the animation. The event "
         "`ragdoll.state` {id, state, previous, clip?, blocked?} tells of every change.",
         "Physics")
        .enum_field("state", &Ragdoll::state, {"animated", "ragdoll", "gettingUp"},
                    "animated: the bodies are kinematic and follow the bones. ragdoll: physics has them. gettingUp: "
                    "coming back; written while physical it asks to get up, which waits until there is ground under "
                    "the pelvis and room to stand (the field reads ragdoll meanwhile). Writing animated snaps back at "
                    "once, with no blend; writing ragdoll while getting up lets go again.")
        .field("rootBone", &Ragdoll::rootBone,
               "The pelvis: the bone the entity follows and that settling and getting up look at. Empty = the bone of "
               "the topmost body.")
        .field("selfCollision", &Ragdoll::selfCollision,
               "true: the bodies of this character also collide with each other (those a joint ties never do). Other "
               "ragdolls, copies of this one included, always collide with it.")
        .field("getUpClips", &Ragdoll::getUpClips,
               "Names of the clips it gets up with, each starting as the body lies: [\"get_up_front\", "
               "\"get_up_back\"]. Empty = those two names, the ones the model or its Animator has. With none it "
               "blends to the present animation.")
        .elements("string")
        .field("resumeState", &Ragdoll::resumeState,
               "Animator.state written when getting up ends, so the state machine goes on from there. Empty = the "
               "state is left as it is. ragdoll.create fills it with the state the Animator has.")
        .field("autoGetUp", &Ragdoll::autoGetUp, "true: it gets up by itself once it has settled.")
        .field("settleSpeed", &Ragdoll::settleSpeed, "m/s: the pelvis counts as slow under this speed.")
        .range(0, 100)
        .field("settleTime", &Ragdoll::settleTime,
               "Seconds the pelvis has to stay slow to be settled (counted in fixed steps).")
        .range(0, 60)
        .field("blendTime", &Ragdoll::blendTime,
               "Seconds of the blend from the lying pose into the get-up clip, and of the one from the clip back to "
               "the animation.")
        .range(0, 10)
        .field("impulse", &Ragdoll::impulse,
               "N*s given to the bodies at the next step they are physical, then set back to 0: what ragdoll.activate "
               "takes as `impulse`. All of the body gets the same change of speed (impulse / total mass), or only "
               "`impulseBone` does.")
        .field("impulseBone", &Ragdoll::impulseBone,
               "The bone `impulse` hits, by its name or its rig role with side (\"head\", \"hand_r\"). Empty = the "
               "whole body. Set back to empty with `impulse`.")
        .field("settled", &Ragdoll::settled, "Runtime: physical and slow for settleTime. Do not write it.")
        .field("progress", &Ragdoll::progress, "Engine state saved with the scene. Do not write it.")
        .field("fromPose", &Ragdoll::fromPose, "Engine state: the pose a get-up started from. Do not write it.")
        .field("anchor", &Ragdoll::anchor, "Engine state: where the character was when the bodies were placed.")
        .field("power", &Ragdoll::power,
               "Muscles, 0..1: how hard the joints of the physical bodies (all of them when `state` is ragdoll, else "
               "those of `physicalFrom`) pull towards the animation's pose. 0 (default) = limp, 1 = holds the "
               "animation. The torque follows the mass and length each joint carries, so the same number suits a child "
               "and a giant. It is written to Joint3D.targetRotation, motorHertz and maxMotorTorque, which are given "
               "back when the muscles let go.")
        .range(0, 1)
        .field("strengths", &Ragdoll::strengths,
               "Factor of `power` per bone, for that bone and everything below it (the nearest one wins): "
               "{\"spine_2\": 1, \"arm_upper_l\": 0.3}. Bone names or rig roles; 0..4, 1 where nothing is said.")
        .elements("number")
        .field("balance", &Ragdoll::balance,
               "0..1: how hard a physical pelvis is pulled to where the animation has it, weight included, so a "
               "powered body can stand and walk. 0 (default) = no pull, it falls.")
        .range(0, 1)
        .field("physicalFrom", &Ragdoll::physicalFrom,
               "Partial ragdoll: bone names or rig roles. While `state` is animated, the bodies of these bones and of "
               "everything below are physical, moved by `power`; the rest stay on their bones and the character goes "
               "on walking. [\"arm_upper_l\", \"arm_upper_r\"] = the arms, [\"spine_1\"] = above the hips, "
               "[\"root\"] (the pelvis) = all of it. Empty (default) = none.")
        .elements("string")
        .field("fallImpulse", &Ragdoll::fallImpulse,
               "N*s: a ragdoll.hit with at least this impulse makes the whole character go limp. 0 (default) = no hit "
               "does.")
        .range(0, 1e9)
        .field("reactions", &Ragdoll::reactions,
               "Engine state saved with the scene: the hits and grabs in flight and what the muscles replaced. Do not "
               "write it.");

    r.add<CharacterController3D>(
         "CharacterController3D",
         "A walking character: a kinematic capsule that moves and slides. Move it with "
         "physics.moveCharacter(entity, [dx, dy, dz]) (Unity-style: you add gravity and jumping to "
         "the move yourself, using isGrounded) or set `velocity`. It slides along walls and "
         "ceilings, climbs steps up to stepOffset, will not climb slopes steeper than slopeLimit "
         "(it slides down them), stays on the ground going down ramps, is carried by the kinematic "
         "platform it stands on (carriedByPlatforms), weighs on the dynamic body below it "
         "(applyWeight, mass: a seesaw tips) and pushes the free dynamic bodies it walks into "
         "(pushStrength). Other bodies treat it as a kinematic capsule. The entity origin is the capsule "
         "centre (plus `center`). Do not add RigidBody3D or Collider3D to the same entity.",
         "Physics")
        .field("radius", &CharacterController3D::radius, "Capsule radius in meters (scaled by Transform.scale).")
        .range(0.01f, 100)
        .field("height", &CharacterController3D::height,
               "Capsule height in meters from tip to tip (never less than 2 * radius).")
        .range(0.02f, 1000)
        .field("center", &CharacterController3D::center, "Capsule centre [x, y, z] from the entity origin, in meters.")
        .field("stepOffset", &CharacterController3D::stepOffset,
               "Highest step in meters the character walks up (and the distance it snaps down to stay on the ground).")
        .range(0, 10)
        .field("slopeLimit", &CharacterController3D::slopeLimit,
               "Steepest slope in degrees the character can walk up; steeper surfaces count as walls.")
        .range(0, 89)
        .field("skin", &CharacterController3D::skin,
               "Gap in meters kept between the capsule and the surfaces it touches; avoids jitter and tunnelling.")
        .range(0.001f, 1)
        .field("layer", &CharacterController3D::layer, "Collision category of the character, 0..31.")
        .range(0, 31)
        .field("mask", &CharacterController3D::mask, "Bitmask of layers the character collides with. -1 = all layers.")
        .field("velocity", &CharacterController3D::velocity,
               "Velocity in meters/second [x, y, z]: when not zero the character moves by velocity * dt every physics "
               "step (no gravity is added). Use it or moveCharacter, not both for the same motion.")
        .field("carriedByPlatforms", &CharacterController3D::carriedByPlatforms,
               "When true (default) a kinematic RigidBody3D the character stands on carries it: every physics step it "
               "moves "
               "with the platform's displacement (velocity, or a teleport by script) and turns about the platform's "
               "centre "
               "with its angularVelocity (the character also yaws with it). Set false and it stays where it is, so a "
               "moving platform slides out from under it and the script must carry it.")
        .field("applyWeight", &CharacterController3D::applyWeight,
               "When true (default) a character standing on a dynamic RigidBody3D presses on it with mass * gravity at "
               "its feet, every physics step: a seesaw tips towards the side it stands on, a bridge plank or a crate "
               "feels the load. Set false for a character that weighs nothing.")
        .field("mass", &CharacterController3D::mass,
               "Weight in kilograms pressed on the dynamic body below when applyWeight is on (see applyWeight).")
        .range(0, 100000)
        .field("pushStrength", &CharacterController3D::pushStrength,
               "How hard the character shoves the free dynamic bodies it walks into: 1 (default) gives them its own "
               "speed, 0.5 half of it, 0 none (they block it like a wall). A body held by a Joint3D (a seesaw on its "
               "pivot, a bridge plank, a door) is never shoved whatever the value.")
        .range(0, 10)
        .field("isGrounded", &CharacterController3D::isGrounded,
               "Runtime: true when the last move ended standing on walkable ground (slope up to slopeLimit).")
        .runtime_only()
        .read_only()
        .field("groundNormal", &CharacterController3D::groundNormal,
               "Runtime: the normal of the ground under the character after the last move (up when airborne).")
        .runtime_only()
        .read_only();

    r.add<NavMesh3D>(
         "NavMesh3D",
         "A navigation mesh for path finding on 3D ground. It is baked from the STATIC colliders (no "
         "RigidBody3D, or a static one) inside a box around this entity, when the scene loads (autoBake) or "
         "with the nav.bake command: the box is cut into cells of cellSize; a cell is walkable where the "
         "ground is not steeper than maxSlope, has agentHeight of free space above it and lies at least "
         "agentRadius from a wall or a drop; neighbouring cells connect when their heights differ by at most "
         "stepHeight. Then nav.findPath(from, to) in scripts (the nav.find_path command) returns the "
         "points of a path over it. A collider with Collider3D.navObstacle is not baked: it blocks the cells "
         "it covers while it is there; one with Collider3D.navWalkable (a bridge, a lift) adds its top surface while "
         "it is there, and NavLink3D entities add off-mesh links. The mesh is deterministic: the same colliders always "
         "give the same "
         "cells. See docs/NAVIGATION.md.",
         "Physics")
        .field("size", &NavMesh3D::size,
               "Size [x, y, z] in meters of the baked box, centred on the entity's world position; rotation and scale "
               "are ignored. Cover the whole level: ground outside is not walkable and the box edge counts as a drop. "
               "y must reach from below the lowest floor to above the highest head.")
        .field("cellSize", &NavMesh3D::cellSize,
               "Width of one cell on the ground plane, meters. Smaller = finer paths, more memory and a slower bake "
               "(cells = x/cellSize * z/cellSize, at most 4 million). Walls thinner than half a cell can be missed.")
        .range(0.05f, 10)
        .field("cellHeight", &NavMesh3D::cellHeight,
               "Heights are rounded to a multiple of this, meters; a path is up to half of it above or below the true "
               "surface. Keep it at most stepHeight / 4.")
        .range(0.01f, 5)
        .field("agentRadius", &NavMesh3D::agentRadius,
               "Radius in meters of the walker the mesh is made for: walkable cells stay this far from walls and "
               "drops, so a body of that radius never touches them. findPath with a bigger radius is an error (bake "
               "another NavMesh3D for the bigger agent).")
        .range(0, 10)
        .field("agentHeight", &NavMesh3D::agentHeight,
               "Height in meters of the walker; ground with less free space above it (under a low ceiling or table) is "
               "not walkable.")
        .range(0.1f, 50)
        .field("stepHeight", &NavMesh3D::stepHeight,
               "Highest step in meters the walker climbs; a higher ledge is a wall. Match "
               "CharacterController3D.stepOffset.")
        .range(0, 10)
        .field("maxSlope", &NavMesh3D::maxSlope,
               "Steepest walkable ground in degrees; steeper ground is a wall. Match CharacterController3D.slopeLimit.")
        .range(0, 89)
        .field("autoBake", &NavMesh3D::autoBake,
               "true (default): bake when the scene loads and again when a static collider is added, moved or removed. "
               "false: only the nav.bake command bakes (and a scene without a bake has no paths).")
        .field("enabled", &NavMesh3D::enabled, "false = nav.findPath ignores this mesh (and it is not baked).")
        .field("walkableCells", &NavMesh3D::walkableCells,
               "Runtime: how many cells can be walked on after the last bake (read only).")
        .runtime_only()
        .read_only()
        .field("regions", &NavMesh3D::regions,
               "Runtime: how many separate walkable areas the last bake found; two points in different areas have no "
               "path (read only).")
        .runtime_only()
        .read_only();

    r.add<NavLink3D>("NavLink3D",
                     "An off-mesh link of the NavMesh3D: a jump across a gap, a climb up a ladder, a drop off a ledge. "
                     "The walkable cells do not join the two places, so this joins them: the link runs from this "
                     "entity's world position to `end` (both are moved onto the nearest walkable cell). nav.findPath "
                     "may take it, and its result lists where in `links` (the index of the point where the link starts "
                     "and the link's entity), so a script makes the character jump or climb there; the next point is "
                     "where it ends. See docs/NAVIGATION.md.",
                     "Physics")
        .field("end", &NavLink3D::end,
               "World position [x, y, z] where the link ends. The entity's own world position is where it starts. "
               "Both ends must be within the NavMesh3D box and near walkable ground (agentRadius + two cells "
               "horizontally, about stepHeight up and agentHeight down); a link whose end is not is ignored, and "
               "nav.info says so.")
        .field("bidirectional", &NavLink3D::bidirectional,
               "true (default): the path may also go from `end` to the entity. false: one way only, from the entity "
               "to `end` (a drop, a jump that cannot be climbed back).")
        .field("cost", &NavLink3D::cost,
               "Extra path length in meters added to the straight distance between the two ends. 0 = as long as the "
               "straight line; raise it so a path prefers walking around when that is not much longer.")
        .range(0, 1000);
}

static void register_audio_to_ui(TypeRegistry& r) {
    // ------------------------------------------------------------ Audio ---
    r.add<AudioSource>("AudioSource",
                       "Plays a sound clip from the entity. Set playOnStart to start automatically, or set `playing` "
                       "from a script to trigger it.",
                       "Audio")
        .asset_field("clip", &AudioSource::clip, "audio",
                     "Project-relative path of the sound (.wav, .ogg, .mp3 or .qoa).")
        .field("variants", &AudioSource::variants,
               "Number of baked variants of `clip` (0 = just the clip). With 2 to 64 every play picks one of clip_01 "
               "... clip_NN (\"assets/sfx/step.wav\" plays assets/sfx/step_03.wav; sfx.bake writes them for a sound "
               "patch with `variations`), at random but never the one that played last on this entity, and the same on "
               "every run with the same seed: it reads the world RNG without consuming it.")
        .range(0, 64)
        .field("volume", &AudioSource::volume, "Loudness multiplier, 0 (silent) to 1 (full).")
        .range(0, 1)
        .field("pitch", &AudioSource::pitch, "Playback speed multiplier; 2 = one octave higher and twice as fast.")
        .range(0.05f, 8)
        .field("loop", &AudioSource::loop, "Restart the clip when it ends.")
        .field("playOnStart", &AudioSource::playOnStart, "Start playing when the entity spawns / the scene loads.")
        .field("playing", &AudioSource::playing,
               "Runtime state: true while a voice is playing. Set true to play, false to stop.")
        .runtime_only()
        .field("spatial", &AudioSource::spatial,
               "true = pan and attenuate relative to the AudioListener; false = plain stereo (music, UI).")
        .field("range", &AudioSource::range,
               "Spatial only: distance in world units where the volume reaches 0 (the sound is cut beyond it, whatever "
               "the rolloff). "
               "The AudioListener's zoom multiplies it.")
        .range(0, 1000000)
        .enum_field(
            "rolloff", &AudioSource::rolloff, {"linear", "inverse", "exponential", "curve"},
            "Spatial only: how the volume falls with the distance d from the listener (r = refDistance, k = "
            "rolloffFactor, "
            "d clamped to at least r). linear (default): 1 - k*(d-r)/(range-r), down to 0 at range; with the "
            "defaults it is "
            "1 - d/range. inverse: r/(r + k*(d-r)), a loud close sound that fades slowly far away (like Web "
            "Audio and OpenAL). "
            "exponential: (d/r)^-k. inverse and exponential do not reach 0 by themselves: the sound is cut at "
            "`range`, so set "
            "`range` where they are already quiet. curve: the gain is `rolloffCurve` evaluated at d / range (0 = at "
            "the listener, 1 = at `range`). Same curves as audio.play({position, range, rolloff}).")
        .field("refDistance", &AudioSource::refDistance,
               "Spatial only: the reference distance r in world units: up to it the sound is at full volume. 0 "
               "(default) = linear "
               "starts at 0 (the classic 1 - d/range), inverse and exponential use range / 20. A value at or above "
               "`range` is "
               "held just under it (99.9% of range), so linear drops to 0 right before `range`.")
        .range(0, 1000000)
        .field("rolloffFactor", &AudioSource::rolloffFactor,
               "Spatial only: the curve parameter k (default 1): how fast the volume falls. For linear 1 reaches 0 at "
               "`range`, "
               "less leaves some volume there (cut at range anyway); for inverse and exponential higher = quieter far "
               "away.")
        .range(0, 100)
        .field("rolloffCurve", &AudioSource::rolloffCurve,
               "Spatial only, used when rolloff is \"curve\": the volume over the distance, as a curve of [position, "
               "gain] keys where position is the distance divided by `range` (0 = at the listener, 1 = at `range`, "
               "where the sound is cut anyway) and gain is 0 to 1: [[0, 1], [0.3, 0.8], [1, 0]]. Same form as "
               "ParticleEmitter.sizeCurve: {\"keys\": [...], \"interp\": \"smooth\"} eases between keys, at most 16 "
               "keys. [] (default) or a form that does not parse (the log says why) = the linear curve. refDistance "
               "and rolloffFactor do not apply to it.")
        .elements("list")
        .field("coneInnerAngle", &AudioSource::coneInnerAngle,
               "Spatial only: full angle in degrees of the cone around `coneAxis` where the sound is at full volume. "
               "360 (default) = no cone, the sound is the same in every direction. The cone points where the entity "
               "faces (its rotation turns coneAxis), in 2D and 3D.")
        .range(0, 360)
        .field("coneOuterAngle", &AudioSource::coneOuterAngle,
               "Spatial only: full angle in degrees of the outer cone: outside it the volume is multiplied by "
               "`coneOuterGain`; between the inner and the outer cone it blends linearly in the angle. 360 (default) "
               "with an inner angle below 360 blends all the way to straight behind. A value below coneInnerAngle is "
               "taken as coneInnerAngle.")
        .range(0, 360)
        .field("coneOuterGain", &AudioSource::coneOuterGain,
               "Spatial only: volume multiplier outside the outer cone, 0 (silent, default) to 1 (no effect).")
        .range(0, 1)
        .field("coneAxis", &AudioSource::coneAxis,
               "Spatial only: the direction the cone points in the entity's local space. Default (0, 0, -1) is forward "
               "in 3D (as lights and cameras); in a 2D game, where sprites face +X, use (1, 0, 0). A zero vector "
               "turns the cone off.")
        .field("dopplerLevel", &AudioSource::dopplerLevel,
               "Spatial only: how much the pitch shifts with the speed the source and the listener approach or "
               "separate at (the AudioListener's speedOfSound). 0 (default) = off, 1 = the real shift, more "
               "exaggerates (it is the exponent of the real pitch ratio). The pitch factor is limited to 0.25..4 and "
               "glides "
               "over about 0.05 s. Velocities come from the change of each one's world position between frames (not "
               "from RigidBody), so scripted and animated movement shifts too; the first frame and a teleport give "
               "velocity 0.")
        .range(0, 10)
        .field(
            "occlusion", &AudioSource::occlusion,
            "Spatial only: true = a physics ray from the listener to the source that hits a collider of "
            "`occlusionMask` muffles the sound (occlusionGain, occlusionLowpass). Default false. Each source is asked "
            "every 0.1 s, but at most 8 rays per frame go out in the whole game: with more sources than that the "
            "ones not asked yet come first, then the one asked longest ago, so none is left out for good. The "
            "change is smoothed over 0.1 s and the mixer ramps the volume and the low-pass to it (no click).")
        .field("occlusionMask", &AudioSource::occlusionMask,
               "Spatial only: the physics layers (bitmask, -1 = all) whose colliders block the sound when `occlusion` "
               "is on. The source's own colliders, the listener's and triggers are ignored.")
        .field("occlusionGain", &AudioSource::occlusionGain,
               "Spatial only: volume multiplier while the path is blocked, 0 to 1 (default 0.4).")
        .range(0, 1)
        .field("occlusionLowpass", &AudioSource::occlusionLowpass,
               "Spatial only: low-pass cutoff in Hz while the path is blocked (default 1500; 20000 = no filtering): "
               "a wall makes a sound dull. The voice gets its own 12 dB/octave low-pass.")
        .range(20, 20000)
        .field(
            "priority", &AudioSource::priority,
            "Voice stealing, 0..255 (default 128): when all 64 voices play, a new sound replaces the voice of the "
            "lowest "
            "priority, the quietest of those, if its own priority is higher, or the same and it is louder; otherwise "
            "the new sound does not play (and `playing` goes back to false). Raise it for sounds that must be heard "
            "(dialogue, alarms), lower it for ambient detail.")
        .range(0, 255);

    r.add<MusicPlayer>("MusicPlayer",
                       "Plays a song document (*.song.json, docs/MUSIC.md) as adaptive music. `intensity` (0..1) "
                       "brings the song's layers in and out with "
                       "smooth fades; goToSection, stingers and crossfades to another song wait for the next beat, bar "
                       "or section end (`quantize`); beats, "
                       "bars and sections reach scripts as events (music.beat, music.bar, music.section ...). `mode` "
                       "picks how the song sounds: live "
                       "(rendered from the document when the player starts, the same bytes as music.preview) or stems "
                       "(the files music.render wrote, for "
                       "phones). The musical clock is the mixer's sample count, so a headless run gives the same beats "
                       "on every machine. Script API: "
                       "entity.music (docs/SCRIPTING.md); docs/MUSIC.md, \"Playing a song in a game\".",
                       "Audio")
        .asset_field("song", &MusicPlayer::song, "music",
                     "Project-relative path of the song document (*.song.json). Set it while playing to crossfade to "
                     "the new song (crossfadeBars, quantize).")
        .enum_field(
            "mode", &MusicPlayer::mode, {"auto", "live", "stems"},
            "How the song is played. live: the mixer renders the song's layers from the document when the player "
            "starts (no extra files, costs a few seconds of CPU once and the memory of the PCM). "
            "stems: plays the stem files music.render wrote (assets.json import.music), which start at once and cost "
            "no synthesis; long ogg stems stream from their encoded ogg in memory through a small window of decoded "
            "chunks instead of being decoded whole; it falls back to live, with a warning, when they are missing. "
            "auto: stems whenever the song has stem files and they are current, live when it has none or when the song "
            "was edited after music.render (live, with a warning, so the edit is heard; docs/MUSIC.md).")
        .field("volume", &MusicPlayer::volume,
               "Loudness of the player, 0 (silent) to 1 (full). Changes fade over 20 ms.")
        .range(0, 1)
        .field("bus", &MusicPlayer::bus,
               "Mixer bus the music is summed into: \"music\" (default), \"sfx\", \"ui\" or a bus of the project "
               "(factoria.json audio.buses). Its volume, effects and ducking apply.")
        .field("intensity", &MusicPlayer::intensity,
               "0..1: how much of the song plays. Each layer of the song has a threshold (music.edit set_layers); a "
               "layer is silent below threshold - layerRange and full from its threshold. The first layer (threshold "
               "0) always plays.")
        .range(0, 1)
        .field("playOnStart", &MusicPlayer::playOnStart, "Start playing when the entity spawns / the scene loads.")
        .field("loop", &MusicPlayer::loop,
               "true: stay in the song's loop section (the loop sections, repeats included) until a section change or "
               "stop; a song without a loop section restarts at its end. false: play through the outro to the end, "
               "then music.ended.")
        .field("startSection", &MusicPlayer::startSection,
               "Name of the section to start at (\"\" = the beginning of the song). An unknown name logs an error that "
               "lists the song's sections and starts at the beginning.")
        .enum_field("quantize", &MusicPlayer::quantize, {"none", "beat", "bar", "section"},
                    "When a section change, stinger or crossfade lands unless the call says otherwise. none: at once. "
                    "beat: on the next beat (a dotted quarter in 6/8, 9/8, 12/8). bar: on the next bar line. section: "
                    "when the current section pass ends (the loop wrap counts as the end of the loop).")
        .enum_field("layerQuantize", &MusicPlayer::layerQuantize, {"none", "beat", "bar", "section"},
                    "When a change of `intensity` starts its layer fades. none: at once.")
        .field("layerFade", &MusicPlayer::layerFade, "Seconds a layer takes to fade in or out when intensity changes.")
        .range(0, 30)
        .field("layerRange", &MusicPlayer::layerRange,
               "How far below its threshold a layer starts to fade in (0.25: a layer with threshold 0.5 begins at 0.25 "
               "and is full at 0.5). 0 switches layers at their thresholds.")
        .range(0, 1)
        .field("transitionFade", &MusicPlayer::transitionFade,
               "Seconds of the equal-power crossfade between the old and the new position at a section jump.")
        .range(0, 5)
        .field("crossfadeBars", &MusicPlayer::crossfadeBars,
               "Length of the crossfade to another song, in bars of the outgoing song (so it follows its tempo).")
        .range(0, 64)
        .field("playing", &MusicPlayer::playing,
               "Runtime state: true while the song plays (or waits for its first section to land). Set true to play, "
               "false to stop.")
        .runtime_only()
        .field("ready", &MusicPlayer::ready,
               "Runtime state: the song is rendered or loaded. False while a live render is still working (play waits "
               "for it).")
        .runtime_only()
        .field("section", &MusicPlayer::section, "Runtime state: name of the section being played (\"\" when stopped).")
        .runtime_only()
        .field("bar", &MusicPlayer::bar, "Runtime state: bar of the song being played, 1-based (0 when stopped).")
        .runtime_only()
        .field("beat", &MusicPlayer::beat, "Runtime state: beat of the bar, 1-based (0 when stopped).")
        .runtime_only()
        .field("tempo", &MusicPlayer::tempo,
               "Runtime state: quarter notes per minute of the song being played (0 when stopped).")
        .runtime_only()
        .field("activeMode", &MusicPlayer::activeMode,
               "Runtime state: \"live\" or \"stems\", what `mode` resolved to for the song being played.")
        .runtime_only();

    r.add<AudioListener>(
         "AudioListener",
         "The 'ears' for spatial audio, usually on the camera or player. If no listener exists, the first camera drawn "
         "is used (the primary camera with the lowest depth: player one's in a split screen).",
         "Audio")
        .field("volume", &AudioListener::volume, "Master volume multiplier for everything this listener hears.")
        .range(0, 4)
        .field("zoom", &AudioListener::zoom,
               "Scales how far positional sounds are heard: a spatial AudioSource is silent at `range * zoom` from the "
               "listener "
               "(gain = 1 - distance / (range * zoom), and the pan spans the same distance), so 2 doubles the reach "
               "and 0.5 halves it. "
               "A game with a zoomable 2D camera sets it from the camera's orthoSize each frame. When the camera is "
               "the listener "
               "(no AudioListener component) the zoom is 1.")
        .range(0.01f, 100)
        .enum_field(
            "spatialization", &AudioListener::spatialization, {"pan", "hrtf"},
            "How spatial sounds are placed for the ears. pan (default): left/right pan and volume, for "
            "speakers. hrtf: a head model for headphones (time and level differences between the ears and "
            "the shadow of the head, from a parametric model with no recorded data; stereo clips are mixed to mono "
            "first). It needs this AudioListener entity (a 2D camera as the listener keeps pan) and a stereo "
            "output (a mono device and a surround one, 5.1 and more, keep pan). A change between pan and hrtf "
            "crossfades over 4 ms. See docs/sound/SOUND_SPATIAL.md, Headphones.")
        .field(
            "headRadius", &AudioListener::headRadius,
            "hrtf only: radius of the listener's head in world units (default 0.0875, a human head in meters; "
            "scale it with the world in a game that does not use meters). It sets the time difference between "
            "the ears (Woodworth: about 0.66 ms at 90 degrees for the default). A head smaller than 0.03 m or larger "
            "than 0.12 m at speedOfSound 343 (the ratio headRadius / speedOfSound is what counts) is clamped, with "
            "a warning that says how to fix it.")
        .range(0.001f, 100000)
        .field(
            "speedOfSound", &AudioListener::speedOfSound,
            "Doppler only: the world units per second a sound travels at (default 343, meters per second in air). "
            "A 2D game in pixels sets it to the pixels per meter it uses times 343. The doppler shift of a source "
            "is its dopplerLevel as the exponent of the pitch ratio this speed gives. With hrtf it is also the speed "
            "the head model divides headRadius by to get the time between the ears.")
        .range(1, 10000000);

    // --------------------------------------------------------------- UI ---
    {
        auto panel = r.add<Panel>(
            "Panel",
            "Container widget: a background rectangle (solid or 9-slice) whose children are laid out in a row, a "
            "column or a "
            "grid. Children are ordinary entities parented to it (Button, Toggle, Slider, TextField, Text, other "
            "Panels...). Every UI widget is SCREEN SPACE only (design pixels, origin top-left, +Y down; no `space` "
            "field); rotation and scale of UI entities are ignored by layout and hit-testing. Widgets draw above "
            "the world and above HUD Text; the interface scale `ui.scale` (docs/SCRIPTING.md) multiplies every size, "
            "offset, padding, spacing and "
            "font size of them; events (ui.click, ui.change...) and focus are in docs/SCRIPTING.md.",
            "UI");
        ui_box_fields(panel)
            .enum_field(
                "layout", &Panel::layout, {"none", "row", "column", "grid"},
                "How children are placed, every frame: none = they keep their own positions; row / column = one after "
                "the other along that axis; grid = `columns` per row, every cell as large as the largest child. "
                "Children are the active child entities that have a size (a widget, or a Text / Sprite / Shape2D in "
                "screen space); the rest are skipped. A child's own anchor and pivot do not matter: layout puts it in "
                "its slot every frame without writing its Transform.position, which stays the child's own offset "
                "from the slot (0 = exactly in it; a script or the inspector can nudge it, and the layout keeps the "
                "nudge; since 0.30.0). A widget moved into a laid-out Panel with scene.set_parent goes to its slot "
                "(position 0, as the layout would put it). A child's Transform.scale multiplies the "
                "room its slot takes (a row makes room for a child at scale 2); its rotation.z does not: the slot "
                "stays and the child turns in place around its pivot. A turned or scaled Panel lays its children out "
                "as if it were not and then turns and scales them with it (since 0.30.0).")
            .field("spacing", &Panel::spacing,
                   "Gap in UI units between children (a grid uses it on both axes; `ui.scale` multiplies it).")
            .range(0, 10000)
            .field("padding", &Panel::padding,
                   "Space [left, top, right, bottom] in UI units between the panel's edge and its children (`ui.scale` "
                   "multiplies it).")
            .field("columns", &Panel::columns, "Grid only: number of columns.")
            .range(1, 64)
            .enum_field("align", &Panel::align, {"start", "center", "end"},
                        "Cross-axis alignment: horizontal in a column, vertical in a row, both axes inside a grid "
                        "cell. start = "
                        "left / top, end = right / bottom (a panel with `direction` rtl, or auto in a right-to-left "
                        "language, swaps left and "
                        "right: start = right).")
            .enum_field("justify", &Panel::justify, {"start", "center", "end"},
                        "Main-axis placement of the whole run of children inside the padded box: start = packed at the "
                        "left / top, center, end = packed at the right / bottom (with a right-to-left `direction`, "
                        "start = the right edge). "
                        "A grid is placed as one block on both axes.")
            .enum_field(
                "direction", &Panel::direction, {"ltr", "auto", "rtl"},
                "Horizontal reading direction of the layout. ltr (default) = a row runs left to right and start means "
                "left. rtl = the first child of a row is at the right, a grid fills its columns from the right and "
                "align / justify `start` means the right edge. auto = ltr in a left-to-right language and rtl in "
                "Arabic, "
                "Hebrew and the other right-to-left languages (i18n.direction): one menu that mirrors itself.")
            .field("fit", &Panel::fit,
                   "true: `size` is recomputed every frame as the content size + padding (needs layout row, column or "
                   "grid); "
                   "the pivot then decides which point of the fitted box stays on the position. The fitted size is "
                   "still held between "
                   "`minSize` and `maxSize`.")
            .field("minSize", &Panel::minSize,
                   "Lower bound [w, h] of the panel's size in UI units; 0 on an axis = no bound. The size is raised to "
                   "it, "
                   "also when `fit` is true (a fitted panel never gets smaller than this, so a menu keeps one width "
                   "while its "
                   "texts change) and also when `layout` is none. Children are laid out inside the panel as clamped. "
                   "`ui.scale` multiplies it like `size`.")
            .field("maxSize", &Panel::maxSize,
                   "Upper bound [w, h] of the panel's size in UI units; 0 on an axis = no bound. The size is cut to "
                   "it, also "
                   "when `fit` is true (a fitted panel stops growing and its content overflows: use a ScrollList or "
                   "`autoShrink`/`maxWidth` on the texts to keep it readable). When both bounds are set and cross, "
                   "`minSize` "
                   "wins. `ui.scale` multiplies it like `size`.")
            .range(0, 100000)
            .field(
                "uniformSize", &Panel::uniformSize,
                "true: every Button, Toggle and Slider with autoSize anywhere inside this panel (children, and the "
                "children "
                "of the panels and lists inside it; active ones only) takes the size of the largest of them, width and "
                "height separately, every layout. Widgets without autoSize keep their size and do not count. Use it "
                "for a "
                "grid of level buttons as wide as the widest label.")
            .field(
                "modal", &Panel::modal,
                "true: while this panel is active (in the hierarchy) it is a modal: the pointer, the wheel and "
                "keyboard / "
                "gamepad navigation reach only the widgets inside it (the panel and its descendants). Everything else "
                "under it gets no hover, press, click, focus, tooltip or drop, the focus leaves a widget outside and "
                "stays inside (an autoFocus widget in the panel takes it), `ui.pointerOverUi` is true everywhere so "
                "the "
                "game's own mouse handling stands down, and the wheel is consumed unless a ScrollList inside scrolls. "
                "With several modal panels active the one with the highest `layer` (the later entity on a tie) is the "
                "scope. It does not pause the game: a script that wants that holds the clock itself (the menu kit's "
                "card does, with its `holdClock` option). A fully transparent panel draws nothing and is not hit, but "
                "still scopes the input; give it a dim `color` as a backdrop to block clicks on the sprites too.")
            .field(
                "wheelPassThrough", &Panel::wheelPassThrough,
                "true: a `modal` panel leaves the mouse wheel to scripts instead of consuming it: input.mouse.wheel "
                "keeps "
                "reading what the player turned (a zoom in an inventory view that is a modal). A ScrollList inside the "
                "modal that has more to show still scrolls and keeps the wheel for itself, as before. Only the modal "
                "panel that scopes the input counts; no effect on a panel that is not modal.")
            .enum_field(
                "fallbackLayout", &Panel::fallbackLayout, {"none", "row", "column", "grid"},
                "Layout used instead of `layout` when the panel laid out with `layout` would not fit the screen "
                "(none = never switch). The panel leaves the screen when its content size + padding, or the size of "
                "the outermost fit Panel around it, is wider than the screen and `layout` is row or grid, or taller "
                "and `layout` is column or grid. The deepest panels switch first, so a menu changes one level at a "
                "time until it fits; the choice is made again every frame, so it follows the text size and the "
                "language and goes back to `layout` when the texts shrink. Example: a column of two blocks with "
                "fallbackLayout \"row\" stands them side by side at a big text size; a row of buttons with "
                "fallbackLayout \"column\" stacks them. Scripts that must adapt read `usingFallback`.")
            .field("usingFallback", &Panel::usingFallback,
                   "Runtime: true while the panel is laid out with `fallbackLayout` instead of `layout`.")
            .runtime_only()
            .read_only();
    }
    {
        auto button = r.add<Button>(
            "Button",
            "Clickable button with a text label. Activated by the mouse / a touch, or by ui_submit (Enter, Space, "
            "gamepad A) while it has focus; the event is ui.click {id}. Focus rules and the other widgets: see Panel.",
            "UI");
        ui_control_fields(button)
            .field("text", &Button::text,
                   "Label, centred on the button. `\n` starts a new line; every line is centred. Text longer than the "
                   "button is "
                   "clipped to it: use `maxWidth` to wrap it, `autoSize` to grow the button or `autoShrink` to shrink "
                   "the text.")
            .field("maxWidth", &Button::maxWidth,
                   "> 0 wraps the label at this width in design pixels (like Text.maxWidth); 0 = the label wraps only "
                   "at `\n`. "
                   "With autoSize the button is at most maxWidth plus its margins wide and grows taller instead.")
            .range(0, 100000)
            .field("autoSize", &Button::autoSize, kAutoSizeDoc)
            .field("autoShrink", &Button::autoShrink, kAutoShrinkDoc)
            .field("minFontSize", &Button::minFontSize, kMinFontSizeDoc)
            .range(1, 4096)
            .field("markup", &Button::markup, kMarkupDoc)
            .field("bold", &Button::bold, kBoldDoc)
            .asset_field("icon", &Button::icon, "texture",
                         "Project-relative path of an icon image drawn inside the button, so a click on the icon "
                         "presses the button. "
                         "Empty (default) = no icon. See `iconPosition` for where it sits; `autoSize` and `autoShrink` "
                         "count it. A picture made at run time (`render.captureTexture`, `render.textureFromPNG`) "
                         "works here too: use its `id` (\"runtime:3\"; docs/SCRIPTING.md, \"Render\"). So does the "
                         "live picture of a camera: \"target:<name>\" for the Camera whose `renderTarget` is that name "
                         "(docs/RENDERING.md, \"Render targets\").")
            .field("iconRegion", &Button::iconRegion,
                   "Part of `icon` to draw: [x, y, w, h] in texture pixels with the origin at the TOP-LEFT (a "
                   "sprite-sheet frame). "
                   "A zero size means the whole texture.")
            .field("iconSize", &Button::iconSize,
                   "Size [w, h] the icon is drawn at, in design pixels (stretched from its region). Default [32, 32].")
            .enum_field("iconPosition", &Button::iconPosition, {"left", "top", "alone"},
                        "left: the icon sits left of the label, the pair centred in the button. top: the icon sits "
                        "above the label, "
                        "the pair centred. alone: only the icon is drawn, centred, and the label is not shown. With "
                        "`autoSize` the "
                        "button grows to hold both (an icon-only button needs just the icon plus margins); with "
                        "`autoShrink` the "
                        "label shrinks to the room the icon leaves.");
    }
    {
        auto toggle = r.add<Toggle>(
            "Toggle",
            "Check box with a label: a square box at the left (a filled inner square in accentColor when on) and the "
            "label to its right. Flips on click or ui_submit; the event is ui.change {id, value: bool}. The box is one "
            "line of the "
            "label high (fontSize at the player's text size, times 1.2, plus 4 px), centred in the widget and never "
            "bigger than "
            "its height minus 12: a wrapped label or a taller widget does not make the box bigger. autoShrink and "
            "minFontSize "
            "shrink the label to the room right of the box.",
            "UI");
        ui_control_fields(toggle)
            .field("label", &Toggle::label,
                   "Text to the right of the box, which follows the font size (see the Toggle description).")
            .field("maxWidth", &Toggle::maxWidth,
                   "> 0 wraps the label at this width in design pixels (like Text.maxWidth); 0 = one line. With "
                   "autoSize the "
                   "toggle is at most maxWidth plus the box and margins wide and grows taller instead.")
            .range(0, 100000)
            .field("autoSize", &Toggle::autoSize, kAutoSizeDoc)
            .field("autoShrink", &Toggle::autoShrink, kAutoShrinkDoc)
            .field("minFontSize", &Toggle::minFontSize, kMinFontSizeDoc)
            .range(1, 4096)
            .field("markup", &Toggle::markup, kMarkupDoc)
            .field("bold", &Toggle::bold, kBoldDoc)
            .field("value", &Toggle::value, "true = checked. Scripts may write it; no event is sent for a write.");
    }
    {
        auto slider = r.add<Slider>(
            "Slider",
            "Horizontal value slider: label in the left 35% (when not empty), the track in the next 50% (85% without a "
            "label) with a fill and a knob in accentColor, the value in the last 15% (with labelAbove the label is "
            "above the track "
            "and the track gets the 85%). Left / right (ui_left / ui_right, "
            "d-pad, stick) change the value while focused; dragging the track with the mouse sets it. Event: "
            "ui.change {id, value: number}.",
            "UI");
        ui_control_fields(slider)
            .field("label", &Slider::label,
                   "Text at the left (or above the track with labelAbove); empty gives the track the extra room.")
            .field("maxWidth", &Slider::maxWidth,
                   "> 0 wraps the label at this width in design pixels (like Text.maxWidth); 0 = one line. With "
                   "autoSize the "
                   "slider grows taller for the extra lines.")
            .range(0, 100000)
            .field("labelAbove", &Slider::labelAbove,
                   "true: the label is drawn above the track on the slider's full width (wrapping at maxWidth or the "
                   "width) and "
                   "the track, knob and value sit in a row of 28 px at the bottom, so a long label does not squeeze "
                   "the track. "
                   "The slider needs a height of the label plus 28 px (autoSize adds it). false (default): the label "
                   "is in "
                   "the left 35%.")
            .field("autoSize", &Slider::autoSize, kAutoSizeDoc)
            .field("autoShrink", &Slider::autoShrink, kAutoShrinkDoc)
            .field("minFontSize", &Slider::minFontSize, kMinFontSizeDoc)
            .range(1, 4096)
            .field("markup", &Slider::markup, kMarkupDoc)
            .field("bold", &Slider::bold, kBoldDoc)
            .field("value", &Slider::value,
                   "Current value, always within [min, max] and snapped to `step` by the UI. Scripts may write it; no "
                   "event is "
                   "sent for a write.")
            .field("min", &Slider::min, "Smallest value.")
            .field("max", &Slider::max, "Largest value.")
            .field("step", &Slider::step,
                   "Keyboard / gamepad increment, and the grid the value is snapped to (also when dragging). 0 = "
                   "continuous: "
                   "keys move (max - min) / 20 per press and dragging is not snapped.")
            .range(0, 1000000)
            .field("showValue", &Slider::showValue,
                   "Draw the value at the right. Without `format`: \"60%\" when min is 0 and max is 1, else the number "
                   "with up to 2 "
                   "decimals.")
            .field("format", &Slider::format,
                   "Pattern of the shown value, e.g. \"{v}%\" or \"{v:1}x\". {v} is the value with up to 2 decimals "
                   "(trailing "
                   "zeros dropped), {v:N} the value with exactly N decimals (0 to 6), {percent} the value times 100 "
                   "rounded to a "
                   "whole number (a 0.3..1 opacity slider shows 30%..100% with \"{percent}%\"; {percent} does not "
                   "depend on min "
                   "and max). A doubled brace writes one brace; any other {name} is drawn as it is, so a typo is "
                   "visible. Empty = the "
                   "default of showValue. It sizes autoSize and draws in the value column only; ui.state `value` stays "
                   "the "
                   "number. Use formatKey for a pattern per language.")
            .field(
                "formatKey", &Slider::formatKey,
                "Localization key whose translation is the pattern, written into `format` like `key` writes the label "
                "(\"slider.percent\": \"{v} %\" in French). \"\" = none. A key no table has is reported once and "
                "`format` "
                "stays as it is.");
    }
    {
        auto ia = r.add<Interactable>(
            "Interactable",
            "Makes this entity, whatever it is made of (sprites, shapes, text, children), a widget that joins the same "
            "focus, "
            "navigation and events as Button, Toggle and Slider: hover, press, click, focus, the arrow keys / d-pad "
            "(spatial "
            "navigation), ui_next / ui_previous (Tab), ui_submit / ui_cancel, Panel.modal scopes, game.click, "
            "ui.widgetAt and "
            "the ui.* commands find it by id. The hit area is `size` (a rectangle in the entity's local space) or, "
            "with size "
            "0, the bounds of the entity and its children; in world space it is projected through the camera that "
            "draws "
            "there, so it follows parents that move, scale or rotate (a turning page, a swaying sign). An entity with "
            "screen-space visuals is a screen-space widget. An entity that is also a Button, Toggle, Slider, "
            "TextField, Panel "
            "or other UI-box component keeps that role and its Interactable is ignored. Draw the look with ordinary "
            "children and "
            "InteractableVisual (show, hide or tint per state). Events (ui.on): click (button), change (toggle / "
            "slider, "
            "value), focus, blur, hover (value true = entered, false = left), press and release (value true = released "
            "over it). "
            "A world-space widget under a screen-space widget (or outside a modal Panel) is not reached.",
            "UI");
        ia.enum_field("kind", &Interactable::kind, {"button", "toggle", "slider"},
                      "button: a click or ui_submit sends ui.click {id}. toggle: it flips `on` and sends ui.change "
                      "{id, value: bool}. "
                      "slider: dragging along the area or left / right (down / up with axis y) sets `value` and sends "
                      "ui.change {id, value: number}.")
            .field("enabled", &Interactable::enabled,
                   "false: the Disabled state. It is never hovered, focused, pressed or clicked and sends no events; a "
                   "focused one loses "
                   "focus. Visuals with when/disabled show.")
            .field("autoFocus", &Interactable::autoFocus,
                   "Same rule as Button.autoFocus: when NOTHING is focused the first widget with autoFocus (reading "
                   "order of their "
                   "areas on the screen) takes the keyboard / gamepad focus. Mark the first item of each menu.")
            .field("focusOnHover", &Interactable::focusOnHover,
                   "true: the pointer entering the widget moves the focus to it (once per entry, so the arrow keys "
                   "still move it "
                   "away). A widget that appears (or turns on) under a resting pointer counts as an entry. false "
                   "(default, like the built-in widgets): the focus moves on a press.")
            .field("size", &Interactable::size,
                   "Hit area [w, h] in the entity's LOCAL units, y up (screen space: UI units), so it scales and turns "
                   "with the entity "
                   "and its parents. [0, 0] (default) = the bounding box (in the entity's own frame) of the visuals of "
                   "the entity and "
                   "its active children, not counting InteractableVisual entities that Show/Hide with the state, a "
                   "slider's knob and fill, "
                   "and children that are Interactables themselves; an entity with no visuals then has no area and "
                   "cannot be hit.")
            .field("offset", &Interactable::offset,
                   "Centre of the explicit area [x, y] from the entity origin, in local units. Ignored when size is "
                   "[0, 0].")
            .enum_field("space", &Interactable::space, {"auto", "world", "screen"},
                        "auto (default): screen space when the entity or one of its children draws in screen space or "
                        "has a UI box, "
                        "else world space. world: the area is projected through the camera. screen: the area is in "
                        "screen space "
                        "(UI units; the anchor and safeArea of the entity's own screen-space Text, Sprite or Shape2D, "
                        "else the top-left corner of the screen).")
            .field("on", &Interactable::on,
                   "Toggle: the value. Scripts may write it; no event is sent for a write. Visuals with when on / off "
                   "follow it.")
            .field("value", &Interactable::value,
                   "Slider: the value, always within [min, max] and snapped to `step` by the UI. Scripts may write it; "
                   "no event is "
                   "sent for a write. `knob` and `fill` follow it every frame.")
            .field("min", &Interactable::min, "Slider: the smallest value.")
            .field("max", &Interactable::max, "Slider: the largest value.")
            .field("step", &Interactable::step,
                   "Slider: the keyboard / gamepad increment and the grid the value snaps to (also when dragging). 0 = "
                   "continuous: "
                   "keys move (max - min) / 20 per press.")
            .range(0, 1000000)
            .enum_field(
                "axis", &Interactable::axis, {"x", "y"},
                "Slider: the track runs along the area's local x (min at the left end, max at the right) or local y "
                "(min at the "
                "bottom, max at the top). The area is the track: its length along the axis is the travel of the knob.")
            .field("knob", &Interactable::knob,
                   "Slider: id of the entity moved along the track so that it sits at the value (only its local "
                   "position along "
                   "`axis` is set, in the frame of its own parent: make it a child of this entity). Empty = none.")
            .field("fill", &Interactable::fill,
                   "Slider: id of the entity whose local scale along `axis` becomes the fraction (value - min) / (max "
                   "- min), and "
                   "whose position along the axis is the start of the track. Give it a pivot at its start (a Shape2D "
                   "or Sprite with "
                   "pivot [0, 0.5]) and the size of the whole track. Empty = none.")
            .field("label", &Interactable::label,
                   "Accessibility label, what ui.state reports as `text` and the read-aloud recipe speaks. Empty = the "
                   "text of the "
                   "first Text among the entity and its children. Overwritten by the translation while `key` is set.")
            .field("key", &Interactable::key,
                   "Localization key for `label` (docs/LOCALIZATION.md), like Button.key. Empty = not translated.")
            .field("keyArgs", &Interactable::keyArgs, kKeyArgsDoc)
            .field("focused", &Interactable::focused,
                   "Runtime: has keyboard / gamepad focus. Written by the UI every frame; move focus with "
                   "ui.focus(entity).")
            .runtime_only()
            .read_only()
            .field("hovered", &Interactable::hovered,
                   "Runtime: the pointer (mouse or first touch) is over it and it is the top-most widget there.")
            .runtime_only()
            .read_only()
            .field("pressed", &Interactable::pressed, "Runtime: the pointer is held down on it.")
            .runtime_only()
            .read_only()
            .enum_field("state", &Interactable::state, {"normal", "hover", "pressed", "focused", "disabled"},
                        "Runtime: the one state the visuals show: disabled (enabled is false), else pressed, else "
                        "hover, else focused, "
                        "else normal. Written by the UI every frame.")
            .runtime_only()
            .read_only();
    }
    {
        auto vis = r.add<InteractableVisual>("InteractableVisual",
                                             "Makes this entity follow the state of an Interactable with no script. "
                                             "Show: the entity is active only while `when` "
                                             "holds (a highlight on hover, a check mark when a toggle is on, a pressed "
                                             "sprite). Tint: the colour of its Sprite, "
                                             "Shape2D or Text (the first one it has) is set from the state every "
                                             "frame. Put it on a child of the Interactable "
                                             "or give `target`.",
                                             "UI");
        vis.field("target", &InteractableVisual::target,
                  "Id of the Interactable to follow. Empty (default) = the nearest ancestor that has an Interactable.")
            .enum_field("mode", &InteractableVisual::mode, {"show", "tint"},
                        "show: the entity is active only while `when` holds. tint: its colour follows the state (the "
                        "colours below).")
            .enum_field("when", &InteractableVisual::when,
                        {"always", "normal", "hover", "pressed", "focused", "highlighted", "disabled", "on", "off"},
                        "Show only. always: always active. normal: neither hovered, pressed, focused nor disabled. "
                        "hover, pressed, "
                        "focused: that flag is set (a hovered and focused widget shows both). highlighted: hovered OR "
                        "focused (one look for the pointer and the keyboard / gamepad, so they never disagree). "
                        "disabled: enabled is false. on / off: "
                        "a toggle's `on` is true / false.")
            .field("normal", &InteractableVisual::normal, "Tint: colour in the normal state.")
            .field("hover", &InteractableVisual::hover, "Tint: colour while hovered (and not pressed).")
            .field("pressed", &InteractableVisual::pressed, "Tint: colour while pressed.")
            .field("focused", &InteractableVisual::focused, "Tint: colour while focused (and not hovered or pressed).")
            .field("disabled", &InteractableVisual::disabled, "Tint: colour while the Interactable is not enabled.");
    }
    {
        auto motion = r.add<UiMotion>(
            "UiMotion",
            "Declared transitions of a UI element: the engine plays them, a game needs no tweens. Seven transitions: "
            "appear "
            "(plays when the element becomes active: the scene loads or it is set active), leave (plays when `leaving` "
            "is set to "
            "true, then `onLeave` hides or destroys it), hover, press, focus and disabled (follow the state of the "
            "Button, Toggle, "
            "Slider, TextField or Interactable on the same entity; priority disabled, pressed, hover, focused like "
            "Interactable.state) and valueChanged (a toggle or slider value changed). Each has a preset (fade, scale, "
            "pop, "
            "slideUp / slideDown / slideLeft / slideRight, bounce, shake, pulse), a duration and delay in seconds, an "
            "easing "
            "(a tween easing name such as \"quadOut\" or \"backOut\"; \"\" = the preset's own; ignored by bounce, "
            "shake and pulse, "
            "which play once and return to rest) and an amount (0 = the preset's default). The effect is a movement, a "
            "scale and an "
            "alpha on top of the element's Transform and Tint: the authored values never change and a scene saved "
            "mid-transition "
            "holds them. A Button, Toggle, Slider or TextField with a hover, press or disabled transition does not get "
            "the old "
            "instant brighten, darken or half alpha for that state. `stagger` delays the appear of the children one "
            "after another. "
            "With the player's reduce-motion setting on (docs/GAME_FEEL.md) slide, scale, pop, bounce, shake and pulse "
            "appear and "
            "leave as a short fade and do nothing for the other states. Details and an example: docs/UI.md, "
            "\"Motion\".",
            "UI");
        static const char* const kStates[7] = {"appear", "leave",    "hover",       "press",
                                               "focus",  "disabled", "valueChanged"};
        static const char* const kWhen[7] = {
            "when the element becomes active (the scene loads, or it is set active again)",
            "when `leaving` is set to true",
            "while the pointer is over it",
            "while it is pressed",
            "while it has keyboard / gamepad focus",
            "while it is disabled",
            "when the value of the toggle / slider / Interactable changes"};
        auto add = [&](int i, UiMotionPreset UiMotion::* preset, float UiMotion::* duration, float UiMotion::* delay,
                       std::string UiMotion::* easing, float UiMotion::* amount) {
            const std::string n = kStates[i], when = kWhen[i];
            motion
                .enum_field(
                    n.c_str(), preset,
                    {"none", "fade", "scale", "pop", "slideUp", "slideDown", "slideLeft", "slideRight", "bounce",
                     "shake", "pulse"},
                    ("Transition " + when +
                     ". none: nothing. fade: the alpha drops (appear starts from it, leave ends in it; "
                     "hover / press / focus / disabled hold it while the state lasts). scale: the same with the size. "
                     "pop: "
                     "scale with an overshoot. slideUp / slideDown / slideLeft / slideRight: it moves that way (appear "
                     "arrives moving that way, leave goes away moving that way). bounce, shake, pulse: play once from "
                     "the "
                     "start of the transition and return to rest.")
                        .c_str())
                .field((n + "Duration").c_str(), duration,
                       ("Seconds the " + n + " transition takes (after its delay). 0 = it jumps to the end.").c_str())
                .range(0.0f, 60.0f)
                .field((n + "Delay").c_str(), delay,
                       ("Seconds to wait before the " + n + " transition starts" +
                        (i == 0 ? ", on top of the parent's `stagger`." : "."))
                           .c_str())
                .range(0.0f, 60.0f)
                .field((n + "Easing").c_str(), easing,
                       ("Easing of the " + n +
                        " transition: a tween easing name (\"linear\", \"quadOut\", \"cubicInOut\", "
                        "\"backOut\", \"elasticOut\"...; docs/ANIMATION.md). \"\" = the preset's own (backOut for pop, "
                        "else "
                        "quadOut; quadIn / backIn on leave). Ignored by bounce, shake and pulse.")
                           .c_str())
                .field(
                    (n + "Amount").c_str(), amount,
                    ("How far the " + n +
                     " preset goes; 0 = its default. fade: how much alpha drops, 0..1 (default 1, 0.5 for "
                     "the states). scale and pop: how much the size changes, as a fraction (appear / leave default "
                     "0.8; "
                     "states 0.06, growing on hover and focus, shrinking on press and disabled). slide*, bounce, "
                     "shake: "
                     "design pixels (slide 64 on appear / leave, 4 on a state; bounce 12 / 6; shake 8 / 4). pulse: the "
                     "fraction the size grows (default 0.1).")
                        .c_str())
                .range(0.0f, 1000.0f);
        };
        add(0, &UiMotion::appear, &UiMotion::appearDuration, &UiMotion::appearDelay, &UiMotion::appearEasing,
            &UiMotion::appearAmount);
        add(1, &UiMotion::leave, &UiMotion::leaveDuration, &UiMotion::leaveDelay, &UiMotion::leaveEasing,
            &UiMotion::leaveAmount);
        add(2, &UiMotion::hover, &UiMotion::hoverDuration, &UiMotion::hoverDelay, &UiMotion::hoverEasing,
            &UiMotion::hoverAmount);
        add(3, &UiMotion::press, &UiMotion::pressDuration, &UiMotion::pressDelay, &UiMotion::pressEasing,
            &UiMotion::pressAmount);
        add(4, &UiMotion::focus, &UiMotion::focusDuration, &UiMotion::focusDelay, &UiMotion::focusEasing,
            &UiMotion::focusAmount);
        add(5, &UiMotion::disabled, &UiMotion::disabledDuration, &UiMotion::disabledDelay, &UiMotion::disabledEasing,
            &UiMotion::disabledAmount);
        add(6, &UiMotion::valueChanged, &UiMotion::valueChangedDuration, &UiMotion::valueChangedDelay,
            &UiMotion::valueChangedEasing, &UiMotion::valueChangedAmount);
        motion
            .field("stagger", &UiMotion::stagger,
                   "Seconds between the appear of this element's children that have a UiMotion, in sibling order: the "
                   "first "
                   "child waits 0, the second `stagger`, the third twice that, added to the child's own appearDelay. 0 "
                   "= all "
                   "at once. Only direct children count.")
            .range(0.0f, 10.0f)
            .enum_field(
                "onLeave", &UiMotion::onLeave, {"hide", "destroy", "none"},
                "What happens when the leave transition ends. hide: the entity is set inactive (set it active again "
                "to play its appear again). destroy: the entity and its children are destroyed. none: it stays "
                "where the leave ended until `leaving` is set back to false, which plays its appear again.")
            .field("leaving", &UiMotion::leaving,
                   "Runtime: set it to true (from a script, `entity.set(\"UiMotion.leaving\", true)`, or ui.set_field) "
                   "to play "
                   "the leave transition, then onLeave happens. It goes back to false when the leave ends. Not saved.")
            .runtime_only();
    }
    {
        auto meter = r.add<UiMeter>(
            "UiMeter",
            "A display-only bar (health, energy, progress) with a trailing segment: the engine animates it, a game "
            "needs no tween code (docs/UI.md, \"Meters\"). Set `value` between `min` and `max` (a script writes "
            "`meter.value = hp`). When the value DROPS the fill snaps to the new value and the lost part stays as a "
            "trail segment in `trailColor`, which waits `trailDelay` seconds and then shrinks at `trailSpeed` "
            "(fraction "
            "of the bar per second) until it is gone. When the value RISES the fill stays and the gained part shows at "
            "once in `gainColor`; after `trailDelay` the fill grows over it at `trailSpeed`. With the player's "
            "reduce-motion setting on, the segment shows the change for `trailDelay` seconds and then ends at once "
            "(it never slides). The back is the widget's own `color` and `texture`; `segments` draws tick marks. "
            "The animation state is runtime only: a scene saved mid-animation holds `value` and the other authored "
            "fields. A Slider draws its own fill; UiMeter is for bars the player cannot drag. Like every widget it "
            "takes the pointer (it blocks hover and clicks to a Button below it with an equal or lower layer). It "
            "animates on the UI's frame time (real time, also at time.scale 0; the same dt sequence gives the same "
            "picture). A non-finite `value` draws an empty bar. Default size 240 x 24.",
            "UI");
        ui_box_fields(meter)
            .field("value", &UiMeter::value,
                   "The amount the bar shows, between `min` and `max` (clamped). NaN counts as `min`.")
            .field("min", &UiMeter::min, "The value of an empty bar.")
            .field("max", &UiMeter::max, "The value of a full bar. A `max` that is not above `min` draws an empty bar.")
            .field("fillColor", &UiMeter::fillColor, "Colour of the solid fill.")
            .field("trailColor", &UiMeter::trailColor,
                   "Colour of the trail segment: the part of the bar that was just lost.")
            .field("gainColor", &UiMeter::gainColor,
                   "Colour of the gain segment: the part that was just gained and that the fill has not reached yet.")
            .field("trailDelay", &UiMeter::trailDelay,
                   "Seconds the trail or gain segment waits after a change before it starts to move. With reduce "
                   "motion on it is how long the segment shows before it ends at once.")
            .range(0.0f, 60.0f)
            .field("trailSpeed", &UiMeter::trailSpeed,
                   "How fast the segment moves once it starts, as a fraction of the whole bar per second (0.5 = a "
                   "full bar in 2 s). 0 = it ends at once after the delay.")
            .range(0.0f, 100.0f)
            .enum_field("direction", &UiMeter::direction, {"leftToRight", "rightToLeft", "bottomToTop", "topToBottom"},
                        "Where the bar grows from: leftToRight: the fill starts at the left edge; rightToLeft: at the "
                        "right; bottomToTop: at the bottom; topToBottom: at the top. A right-to-left language mirrors "
                        "leftToRight and rightToLeft like every widget (UiBox.mirror).")
            .field("segments", &UiMeter::segments,
                   "More than 1: tick marks in `segmentColor` divide the bar into this many equal parts (a 10-heart "
                   "bar uses 10). 0 or 1 = none.")
            .range(0, 256)
            .field("segmentColor", &UiMeter::segmentColor, "Colour of the tick marks of `segments`.")
            .field("padding", &UiMeter::padding, "UI units between the edge of the box and the bar.")
            .range(0.0f, 1000.0f);
    }
    {
        auto counter = r.add<NumberCounter>(
            "NumberCounter",
            "Counts a number up or down on the Text of the same entity (a score, coins, a price): set `value` and "
            "the engine writes prefix + the number + suffix into Text.text every frame (on the UI's frame time: real "
            "time, also at time.scale 0), from the number it showed "
            "to the new `value` in `duration` seconds with `easing`. The first update writes `value` at once (a "
            "scene never counts when it loads) and the count ends exactly on `value`. Changing `value` in the "
            "middle of a count restarts from the number shown. It works on a screen-space Text and on a "
            "world-space one (it needs no canvas). With the player's reduce-motion setting on the number jumps to "
            "`value`. A Text with a `key` has its text overwritten by the translation: do not combine them. A scene "
            "saved mid-count holds the final formatted text, never a half-counted number (docs/UI.md, \"Counting "
            "numbers\").",
            "UI");
        counter
            .field("value", &NumberCounter::value,
                   "The target number the Text counts to (a float: whole numbers are exact up to 16,777,216).")
            .field("duration", &NumberCounter::duration, "Seconds a count takes. 0 = the number jumps to `value`.")
            .range(0.0f, 600.0f)
            .field("easing", &NumberCounter::easing,
                   "A tween easing name (\"linear\", \"quadOut\", \"cubicInOut\"...; docs/ANIMATION.md). An "
                   "unknown name logs one warning and counts linearly.")
            .field("decimals", &NumberCounter::decimals, "Digits after the decimal point, 0..9.")
            .range(0, 9)
            .field("prefix", &NumberCounter::prefix, "Text written before the number, e.g. \"$\".")
            .field("suffix", &NumberCounter::suffix, "Text written after the number, e.g. \" pts\".")
            .field(
                "thousandsSeparator", &NumberCounter::thousandsSeparator,
                "true: the number is written in the current language's format (grouped digits and that "
                "language's decimal separator: 12,345.5 in English, 12.345,5 in Spanish; docs/LOCALIZATION.md). "
                "false: plain digits with a \".\" decimal point (12345.5). Neither depends on the machine's locale.");
    }
    {
        auto field = r.add<TextField>(
            "TextField",
            "Single-line text input with a caret, a selection, the clipboard and IME composition. While focused it "
            "takes "
            "the typed characters at the caret (replacing the selection); Left / Right move the caret (with Ctrl, or "
            "Alt on macOS, a word at a time; with Shift they extend the selection), Home / End go to the ends, "
            "Backspace and Delete remove the selection or the character (they repeat while held), Ctrl+A (Cmd+A on "
            "macOS) selects all, Ctrl+C / X / V (Cmd on macOS) copy, cut and paste, and Enter submits. A click places "
            "the caret, a drag selects, a double click selects a word, a triple click all of it. Focusing a field puts "
            "the caret at the end of its text. The caret never stops inside a base character plus its combining marks "
            "or an emoji sequence. Text composed with an input method shows at the caret, underlined, and is typed "
            "when the player commits it (a click in the field, or the focus moving to another field, commits it too). "
            "Caret and selection assume left-to-right text for now. A field that loses the focus keeps its last "
            "scroll. Events: ui.change {id, value} on every edit (one per frame), ui.submit "
            "{id, value} on Enter. Space types a space (ui_submit is ignored); Up / Down move the focus.",
            "UI");
        ui_control_fields(field)
            .field("text", &TextField::text, "The text, UTF-8. Scripts may write it; no event is sent for a write.")
            .field("placeholder", &TextField::placeholder, "Hint drawn at half alpha while `text` is empty.")
            .field("keyboard", &TextField::keyboard,
                   "Layout of the virtual keyboard for this field: \"\" (the game's language), \"numeric\", "
                   "\"email\", a language (\"fr\") or a file of the project, keyboards/<name>.json "
                   "(docs/UI_WORLD.md, \"Virtual keyboard\").")
            .field("maxLength", &TextField::maxLength, "Longest text, in characters (code points). 0 = unlimited.")
            .range(0, 1000000)
            .field("password", &TextField::password,
                   "Draws every character (and the composition) as '*'; Copy and Cut do nothing, the platform's input "
                   "method "
                   "is off, and the whole text is one word (word keys go to its ends, a double click selects all). "
                   "`text` still holds what was typed and scripts can read it, and the composition.")
            .field("caret", &TextField::caret,
                   "Runtime: the caret is in the visible half of its blink (a 1 second cycle of the UI's own unscaled "
                   "clock; it "
                   "restarts visible on every edit). Drawn only while focused.")
            .runtime_only()
            .read_only()
            .field(
                "caretIndex", &TextField::caretIndex,
                "Where the caret is, in code points from the start of `text` (0 = before the first character). It "
                "follows "
                "the player's edits and clicks, and a script may write it to move the caret. Clamped to 0..length of "
                "`text` every frame. A script that changes `text` without touching the caret, selection or caretIndex "
                "puts the caret at the end.")
            .range(0, 1000000)
            .field(
                "selectionStart", &TextField::selectionStart,
                "Start of the selected text, in code points. selectionStart == selectionEnd means nothing is selected. "
                "Either may be the larger one (the selection's anchor is selectionStart, its moving end selectionEnd, "
                "the caret). A script selects a range by writing both (caretIndex follows selectionEnd when it is not "
                "written). Clamped to 0..length of `text` every frame.")
            .range(0, 1000000)
            .field(
                "selectionEnd", &TextField::selectionEnd,
                "End of the selected text, in code points (see selectionStart). Clamped to 0..length of `text` every "
                "frame.")
            .range(0, 1000000)
            .field(
                "composition", &TextField::composition,
                "Runtime: the text an input method (IME) is composing in this field, UTF-8, \"\" when none. It is not "
                "part of `text` until the player commits it. Only the focused field has one.")
            .runtime_only()
            .read_only()
            .field("compositionCaret", &TextField::compositionCaret,
                   "Runtime: the input method's caret inside `composition`, in code points (0 = at its start).")
            .runtime_only()
            .read_only()
            .field("compositionSelection", &TextField::compositionSelection,
                   "Runtime: how many code points from compositionCaret the input method is converting (the clause "
                   "drawn highlighted); 0 = none.")
            .runtime_only()
            .read_only()
            .field("scrollX", &TextField::scrollX,
                   "Runtime: how many UI units the text is scrolled to the left so that the caret stays visible in a "
                   "field narrower than its text.")
            .runtime_only()
            .read_only();
    }
    {
        auto list = r.add<ScrollList>(
            "ScrollList",
            "Scrolling container: its children are stacked in a column (aligned left, packed at the top) at "
            "-scroll, and everything drawn by them and their descendants (widgets, Text, Sprite, Shape2D) is CLIPPED "
            "to the list's rectangle. The mouse wheel over the list scrolls it (the innermost list under the pointer) "
            "when it has more content than it shows; that wheel is then consumed: input.mouse.wheel reads 0 for "
            "the frame and ui.wheelConsumed is true. Focusing a widget inside scrolls just enough to show it.",
            "UI");
        ui_box_fields(list)
            .field("spacing", &ScrollList::spacing, "Gap in design pixels between children.")
            .range(0, 10000)
            .field("padding", &ScrollList::padding,
                   "Space [left, top, right, bottom] between the list's edge and its children.")
            .field("scroll", &ScrollList::scroll,
                   "Runtime: pixels scrolled from the top. Scripts may write it; it is clamped to [0, content height - "
                   "inner "
                   "height] every frame.")
            .runtime_only()
            .field("scrollSpeed", &ScrollList::scrollSpeed, "Pixels scrolled per mouse-wheel notch.")
            .range(0, 10000)
            .field(
                "fill", &ScrollList::fill,
                "true: when the parent is a Panel with layout column, `size.y` is set every frame to the height the "
                "other "
                "children leave. In a Panel with `fit` that is the screen height (minus the safe-area insets) minus "
                "the "
                "panel's padding, the gaps and the other children, so the panel ends exactly as tall as the screen at "
                "most "
                "(never below 64 px; if the other children do not leave that, the panel is taller than the screen and "
                "warns). In a Panel without fit it is the panel's own inner height minus the others. Several fill "
                "lists "
                "share the room equally. Ignored when the parent is not a column Panel. `size.x` is yours.")
            .field(
                "shrink", &ScrollList::shrink,
                "true: like `fill`, but the list is only as tall as its content (padding, children and gaps) when that "
                "is less "
                "than the room the other children leave, so inside a `fit` Panel a short list makes a short panel and "
                "a "
                "long one stops at the screen height and scrolls. The room is computed as for `fill` (it needs a "
                "parent "
                "Panel with layout column; ignored otherwise; never below 64 px). `fill` and `shrink` together: `fill` "
                "wins. Several shrink lists share the room: each takes what it needs, and a list that needs more than "
                "an "
                "equal share takes what the shorter ones leave. `size.x` is yours.");
    }
    {
        auto stick = r.add<TouchStick>(
            "TouchStick",
            "On-screen analog stick for phones and tablets (docs/MOBILE.md): a disc in `color` with a knob that "
            "follows the "
            "finger. A finger that lands on it moves a stick of the TOUCH PAD, a virtual gamepad the action bindings "
            "read "
            "like a real one, so actions bound to GamepadLeftStickLeft/Right/Up/Down (or the right stick) work with no "
            "change to the game; the default ui_* actions include the left stick, so it also walks menus. Full tilt is "
            "the "
            "edge of the disc (half the shorter side); the pad deadzone (input.deadzone) applies like on a real stick. "
            "That finger is the stick's until it lifts, even outside the disc: it is not in input.touches, the Touch "
            "binding or the mouse. Several fingers work at once (a stick and buttons). Defaults: 200 x 200, inside the "
            "safe area, shown only while the player uses touch (touchOnly).",
            "UI");
        ui_box_fields(stick)
            .enum_field("stick", &TouchStick::stick, {"left", "right"}, "Which stick of the touch pad it moves.")
            .field("knobColor", &TouchStick::knobColor, "Colour of the knob, a disc 45% as wide as the stick.")
            .field("touchOnly", &TouchStick::touchOnly, kTouchOnlyDoc)
            .field(
                "value", &TouchStick::value,
                "Runtime: the finger's offset from the centre over the radius [x, y], length <= 1, +Y up; [0, 0] when "
                "no "
                "finger holds it. Before the deadzone; read actions (input.vector) for the value the game should use.")
            .runtime_only()
            .read_only()
            .field("pressed", &TouchStick::pressed, "Runtime: a finger holds the stick.")
            .runtime_only()
            .read_only()
            .field("shown", &TouchStick::shown, "Runtime: drawn this frame (see touchOnly).")
            .runtime_only()
            .read_only();
    }
    {
        auto button = r.add<TouchButton>(
            "TouchButton",
            "On-screen button for phones and tablets (docs/MOBILE.md): a disc in `color` (darker while held) with an "
            "optional label. While a finger holds it, `button` of the TOUCH PAD is down, a virtual gamepad the action "
            "bindings read like a real one: a TouchButton with button \"A\" fires every action bound to GamepadA, with "
            "no "
            "change to the game. The finger is the button's until it lifts, even if it slides off, and it is not in "
            "input.touches, the Touch binding or the mouse. Several fingers work at once. Defaults: 96 x 96, inside "
            "the "
            "safe area, shown only while the player uses touch (touchOnly). It is not focusable and sends no ui "
            "events.",
            "UI");
        ui_box_fields(button)
            .enum_field(
                "button", &TouchButton::button,
                {"A", "B", "X", "Y", "Start", "Back", "Guide", "DpadLeft", "DpadRight", "DpadUp", "DpadDown",
                 "LeftShoulder", "RightShoulder", "LeftThumb", "RightThumb"},
                "The pad button it holds down: actions bound to \"Gamepad\" + this name (GamepadA, GamepadDpadUp...) "
                "fire. Bind the game's actions to pad buttons in factoria.json input.actions to use them.")
            .field("text", &TouchButton::text,
                   "Label centred on the button, e.g. \"A\" or \"Jump\". Empty (default) draws none.")
            .field("key", &TouchButton::key,
                   "Localization key, e.g. \"touch.jump\" (docs/LOCALIZATION.md). Empty (default) = not translated. "
                   "With a key, the "
                   "runtime writes the translation into `text` when a scene loads, every frame and when the language "
                   "changes. A key "
                   "that no string table has keeps `text` and logs one warning.")
            .field("keyArgs", &TouchButton::keyArgs, kKeyArgsDoc)
            .asset_field("font", &TouchButton::font, "font",
                         "Font of the label: project path of a .ttf, empty = the built-in font.")
            .field("fontSize", &TouchButton::fontSize, "Label glyph height in design pixels.")
            .range(1, 4096)
            .field("autoShrink", &TouchButton::autoShrink, kAutoShrinkDoc)
            .field("minFontSize", &TouchButton::minFontSize, kMinFontSizeDoc)
            .range(1, 4096)
            .field("maxTextScale", &TouchButton::maxTextScale, kMaxTextScaleDoc)
            .range(0, 3)
            .field("markup", &TouchButton::markup, kMarkupDoc)
            .field("bold", &TouchButton::bold, kBoldDoc)
            .field("textColor", &TouchButton::textColor, "Label colour.")
            .field("touchOnly", &TouchButton::touchOnly, kTouchOnlyDoc)
            .field("pressed", &TouchButton::pressed, "Runtime: a finger holds the button.")
            .runtime_only()
            .read_only()
            .field("shown", &TouchButton::shown, "Runtime: drawn this frame (see touchOnly).")
            .runtime_only()
            .read_only();
    }
    {
        auto captions = r.add<Captions>("Captions",
                                        "The subtitles of the game (docs/TEXT.md, \"Captions\"): draws the lines that "
                                        "`audio.play(path, { caption })` and "
                                        "`ui.caption(text, seconds)` put on the caption list, the newest `maxLines` of "
                                        "them, at the bottom of this entity's "
                                        "rectangle on a background that hugs the text. Text is drawn like Text: it "
                                        "follows ui.textScale, the localization "
                                        "font chain and right-to-left languages. Put ONE per scene (or in a persistent "
                                        "HUD). Without any Captions entity "
                                        "captions are still tracked (game.captions() in tests lists them) but nothing "
                                        "is drawn, and the log says so once. "
                                        "An inactive Captions entity draws nothing either: that is how a \"Subtitles\" "
                                        "option turns them off. Defaults: "
                                        "bottom centre of the safe area, 960 x 180, over a dark background.",
                                        "UI");
        ui_box_fields(captions)
            .field("maxLines", &Captions::maxLines,
                   "How many captions show at once. When more are on the list the oldest are not drawn (they stay on "
                   "the list "
                   "until their sound ends or their seconds run out).")
            .range(1, 16)
            .field("padding", &Captions::padding,
                   "Space [left, top, right, bottom] between the edge of the background and the text.")
            .asset_field(
                "font", &Captions::font, "font",
                "Font of the captions: project path of a .ttf, empty = the built-in font (same values as Text.font).")
            .field("fontSize", &Captions::fontSize, "Glyph height in design pixels, before ui.textScale.")
            .range(1, 4096)
            .field("textColor", &Captions::textColor, "Colour of the caption text.")
            .field("speakerColor", &Captions::speakerColor,
                   "Colour of the speaker's name, drawn before the line (\"Mara:\"). Captions without a speaker have "
                   "no name.")
            .enum_field("align", &Captions::align, {"left", "center", "right", "start", "end"},
                        "Where the block of captions sits inside the rectangle's width, and how the lines align in it. "
                        "Same values as "
                        "Text.align: start / end follow the language (start = right in Arabic or Hebrew).")
            .field("spacing", &Captions::spacing, "Gap in design pixels between two captions.")
            .range(0, 1000)
            .field("lines", &Captions::lines,
                   "Runtime: what is drawn now, [{text, speaker}] oldest first, at most `maxLines`. Written by the "
                   "engine every frame "
                   "from the caption list; do not edit it.")
            .runtime_only()
            .read_only();
    }
}

void register_builtin_components(TypeRegistry& r, FeatureSet fs) {
    register_core_and_2d(r);
    if (feature_on(fs, Feature::Mesh3D))
        register_meshes_and_lights(r);
    else
        mark_feature_components_unavailable(r, Feature::Mesh3D);
    if (feature_on(fs, Feature::Lighting3D))
        register_lighting3d(r);
    else
        mark_feature_components_unavailable(r, Feature::Lighting3D);
    register_animator(r);
    register_face_components(r);
    if (feature_on(fs, Feature::Mesh3D)) {
        register_ik3d(r);
        register_bone_constraints(r);
        register_bone_attachment(r);
        register_crowd(r);
        register_motion_matcher(r);
        register_morph_weights(r);
        register_geometry_cache(r);
    }
    register_physics2d(r);
    register_soft_body2d_components(r);  // fa/scene/soft_body2d.h (M116)
    if (feature_on(fs, Feature::Physics3D))
        register_physics3d(r);
    else
        mark_feature_components_unavailable(r, Feature::Physics3D);
    register_audio_to_ui(r);

    if (feature_on(fs, Feature::Video)) {
        auto video = r.add<Video>(
            "Video",
            "A video on the screen (docs/menus/MENUS_RECIPES.md, \"A studio intro\"): plays an .mpg file (MPEG-1 video "
            "with MP2 sound, "
            "the same "
            "decoder on every platform) in this entity's rectangle, the way an image fills a widget. Convert any other "
            "video with "
            "`factoria call assets.import '{\"source\":\"intro.mp4\"}'` (needs ffmpeg: `factoria setup ffmpeg`). The "
            "sound plays "
            "on the mixer bus `bus` at `volume`. Time follows the game clock: the video pauses with the game "
            "(time.scale 0) and a "
            "headless run shows the same pictures at the same times as a windowed one. Control it from a script with "
            "`entity.video.play()`, `pause()`, `stop()`, `seek(seconds)` and read `time`, `duration`, `playing`; when "
            "it reaches "
            "its end the game event `video.ended` ({id, path}) fires once (`entity.video.on(\"ended\", fn)`). The "
            "picture is "
            "decoded on the CPU: keep videos at most about 1280 x 720. Defaults: 640 x 360, a black background (shown "
            "as bars "
            "where the picture does not fill the rectangle), starts playing at once.",
            "UI");
        ui_box_fields(video)
            .asset_field(
                "path", &Video::path, "video",
                "Project path of the video (.mpg). Changing it opens the new file (and starts it again when "
                "`autoplay`). A "
                "file that is missing or is not MPEG-1 video is logged once and the entity draws only its background.")
            .field("autoplay", &Video::autoplay,
                   "true (default): `playing` becomes true as soon as the file is open. false: it waits for "
                   "`entity.video.play()` or "
                   "`playing = true`, showing the first picture.")
            .field("loop", &Video::loop,
                   "true: at the end the video starts over from the beginning, picture and sound (no `video.ended` "
                   "event). false: it stops "
                   "on its last picture and fires `video.ended`.")
            .field("volume", &Video::volume, "Loudness of the sound, 0 (silent) to 1 (full), before the bus volume.")
            .range(0, 1)
            .field("bus", &Video::bus,
                   "Mixer bus of the sound: \"sfx\" (default), \"music\" or \"ui\". The bus volumes of a Settings menu "
                   "apply to it "
                   "like to any other sound. Any other name plays on sfx.")
            .enum_field("fit", &Video::fit, {"contain", "cover", "stretch"},
                        "How the picture fills the rectangle: contain (default) shows all of it, with bars of `color` "
                        "where the shapes "
                        "differ; cover fills the rectangle and cuts off what overflows; stretch fills it and distorts "
                        "the picture.")
            .field("tint", &Video::tint,
                   "Colour multiplied with the picture: white (default) leaves it as it is, alpha below 1 fades the "
                   "video over what is "
                   "behind it. `color` (the background) is a separate colour.")
            .field("playing", &Video::playing,
                   "Runtime: true while the video advances. Set true to play (from the start when it had ended), false "
                   "to pause. "
                   "Becomes false when the video ends.")
            .runtime_only()
            .field("ended", &Video::ended,
                   "Runtime: true once the video reached its end (never while `loop`); false again after a seek or a "
                   "restart.")
            .runtime_only()
            .read_only()
            .field("time", &Video::time,
                   "Runtime: seconds into the video, 0 .. duration. Assign to seek (the picture and the sound jump "
                   "there).")
            .runtime_only()
            .range(0, 1000000)
            .field("duration", &Video::duration,
                   "Runtime: length of the video in seconds; 0 while the file is not open.")
            .runtime_only()
            .read_only();
    } else {
        mark_feature_components_unavailable(r, Feature::Video);
    }

    r.add<Vfx>("Vfx",
               "A visual effect placed in the scene, like a prefab (docs/PARTICLES.md, \"Effect documents\"): plays "
               "the effect document "
               "`effect` (a *.vfx.json that bundles emitters, a light flash, sounds and commands such as a camera "
               "shake on one timeline). "
               "Its emitters and lights become child entities when their time comes; a sound plays once; a command is "
               "called once. "
               "The effect starts when the scene starts (`autoplay`) and runs to its end; `loop` starts it again, "
               "setting `playing` "
               "to true after it ended replays it. It follows this entity: put it under a moving entity, or move it. "
               "`vfx.play` (a "
               "command; `vfx.play()` in scripts) makes one of these at a position with `autoDestroy` on, so a hit "
               "effect is one call. "
               "The timeline follows the game clock (it pauses with time.scale 0) and uses no clock or random numbers "
               "of its own: "
               "the same effects at the same steps do the same on every run. At most 64 effects play at once.",
               "2D")
        .asset_field(
            "effect", &Vfx::effect, "vfx",
            "Project path of the effect document, e.g. \"assets/vfx/hit.vfx.json\". Changing it starts that effect "
            "from the "
            "beginning. A file that is missing or has errors is logged once with the JSON pointer of the first problem "
            "(`vfx.check` lists them all) and nothing plays.")
        .field("autoplay", &Vfx::autoplay,
               "True (default): the effect starts by itself the first time the system sees this entity (scene start, "
               "or spawn). False: "
               "it waits until a script (or `scene.set_component`) sets `playing` to true.")
        .field("playing", &Vfx::playing,
               "Runtime: true while the timeline advances. Set true to play (from the start when it had ended), false "
               "to pause. "
               "Becomes false when the effect ends.")
        .runtime_only()
        .field("loop", &Vfx::loop,
               "True: at the end the effect starts again from the beginning (its emitters keep their own particles "
               "until they empty). "
               "False (default): it ends and `playing` becomes false.")
        .field("autoDestroy", &Vfx::autoDestroy,
               "True: this entity is removed once the effect ended and its emitters have no particles left. `vfx.play` "
               "sets it. "
               "False (default, for an effect placed in a scene): it stays, ready to play again.")
        .field("speed", &Vfx::speed,
               "Speed of the timeline: 1 (default) = as written, 2 = twice as fast, 0.5 = half. It moves the parts' "
               "start times and "
               "the light fades; the particles of an emitter keep their own speed.")
        .range(0.05f, 20)
        .field("time", &Vfx::time,
               "Runtime: seconds into the effect (before `speed`: the document's own clock). Assign to seek forward.")
        .runtime_only()
        .range(0, 1000000)
        .field("duration", &Vfx::duration,
               "Runtime: length of the effect in seconds, from the document; 0 until the document is read.")
        .runtime_only()
        .read_only();

    r.add<Timeline>(
         "Timeline",
         "A timeline placed in the scene (docs/animation/ANIMATION_TIMELINE.md): plays the document `path` (a "
         "*.timeline.json that puts tracks on one time line), the way a game makes a trailer or a cut-scene. Property "
         "tracks move any field of any entity (a camera track moves the Camera component), animation items start "
         "clips, and cards (text), fades, sounds, music, events for scripts and a few commands happen at their time. "
         "`autoplay` starts it when the scene starts, or set `playing` to true (also `timeline.play`, and "
         "`fa.timeline.play()` in scripts); `factoria run --record-video` records it. Entity names in the document are "
         "resolved from this entity down (or by id). The time follows the game clock (it pauses with time.scale 0) and "
         "uses no clock or random numbers of its own: the same timeline at the same steps does the same on every run.",
         "2D")
        .asset_field("path", &Timeline::path, "timeline",
                     "Project path of the timeline document, e.g. \"assets/timelines/trailer.timeline.json\". "
                     "Changing it reads that document and goes back to time 0 (it plays on when `playing` is true). A "
                     "file that is missing or has errors is logged once, with the JSON pointer of the first problem, "
                     "and nothing plays.")
        .field("autoplay", &Timeline::autoplay,
               "True: the timeline starts by itself the first time the system sees this entity active (scene "
               "start, or spawn); it needs a `path`. False (default): it waits until `timeline.play`, a script or "
               "`scene.set_component` sets `playing` to true.")
        .field("loop", &Timeline::loop,
               "True: at the end the timeline starts again from the beginning (the items at time 0 fire again); a "
               "timeline shorter than 0.1 s plays once instead (logged once). False (default): it ends, sends the "
               "game event \"timeline.ended\", holds its last picture and `playing` becomes false.")
        .field("speed", &Timeline::speed,
               "Speed of the timeline: 1 (default) = as written, 2 = twice as fast, 0.5 = half. It scales every "
               "track together; the sounds and animations it starts keep their own speed. A value outside 0.05 .. 20 "
               "is clamped to that range (0 does not pause: set `playing` to false).")
        .range(0.05f, 20)
        .field("playing", &Timeline::playing,
               "Runtime: true while the timeline advances. Set true to play (from the start when it had ended), false "
               "to pause (the music of the timeline is silenced until it plays again; a sound already playing "
               "finishes). Becomes false when a timeline that does not loop ends.")
        .runtime_only()
        .field("time", &Timeline::time,
               "Runtime: seconds into the timeline, 0 .. duration. Assign to seek (or call `timeline.seek`): the "
               "property tracks, cards and fades jump there and no sound, event or command in between fires; music "
               "that should be playing there starts as far into its file or song as the time is past the item's `at`.")
        .runtime_only()
        .range(0, 1000000)
        .field("duration", &Timeline::duration,
               "Runtime: length of the timeline in seconds, from the document; 0 until the document is read.")
        .runtime_only()
        .read_only();

    r.add<DialogueRunner>(
         "DialogueRunner",
         "A conversation playing in the scene (docs/DIALOGUE.md): the document `file` (a *.dialogue written like a "
         "script, with "
         "nodes, lines with a speaker, choices with conditions, variables and jumps) says what is said, and this "
         "component holds "
         "where the conversation is, so a saved game resumes it on the same line. The runner raises the game events "
         "\"dialogue.line\", \"dialogue.choices\" and \"dialogue.ended\" (no drawing of its own: a script or the UI "
         "shows "
         "them), and `dialogue.advance` / `dialogue.choose` move it on. Conditions, variables and visit counts use no "
         "clock "
         "or random numbers: the same choices always give the same conversation. The commands dialogue.start, "
         ".advance, .choose, .stop, .state, .set, .snapshot and .resume play it (docs/DIALOGUE.md, \"Playing a "
         "conversation\"); `autostart` begins it when the scene runs.",
         "UI")
        .asset_field(
            "file", &DialogueRunner::file, "dialogue",
            "Project path of the dialogue document, e.g. \"assets/dialogue/elder.dialogue\". Changing it ends the "
            "conversation that was running. A file that is missing or has errors is logged once with the line and "
            "column of the first problem and nothing plays.")
        .field("startNode", &DialogueRunner::startNode,
               "Name of the node to begin at. Empty (default): the document's `@start`, else a node called \"start\", "
               "else "
               "the first node. A name that is not in the document is an error that lists the nodes.")
        .field("autostart", &DialogueRunner::autostart,
               "True: the conversation begins by itself the first time the system sees this entity active (scene "
               "start, or "
               "spawn); it needs a `file`. False (default): it waits for `dialogue.start` or `fa.dialogue.start()`.")
        .enum_field(
            "state", &DialogueRunner::state, {"idle", "line", "choices", "ended"},
            "Runtime: \"idle\" = not started, \"line\" = a line is shown and the runner waits for `dialogue.advance`, "
            "\"choices\" = a choice list is shown and it waits for `dialogue.choose`, \"ended\" = the conversation "
            "reached `end`. Do not assign it: use the commands.")
        .field("node", &DialogueRunner::node, "Runtime: the node the conversation is in now; empty while idle.")
        .field("lineId", &DialogueRunner::lineId,
               "Runtime: the id of the line shown now (the `#id:` of the text; docs/DIALOGUE.md, \"Line ids\"); while "
               "a choice list is shown, the id of its first option; empty when none.")
        .field("cursor", static_cast<Json DialogueRunner::*>(&DialogueRunner::cursor),
               "Runtime: where the runner is inside the node, a JSON array of statement indexes. Opaque: it is saved "
               "so a game "
               "resumes on the same line, and it only makes sense for the document version it was written with.")
        .field("variables", static_cast<Json DialogueRunner::*>(&DialogueRunner::variables),
               "Runtime: the values of the dialogue's `@var` variables as a JSON object {name: number | text | bool}, "
               "starting at "
               "the declared values. Set one from a game with `dialogue.set` or `fa.dialogue.set()`; the conditions of "
               "the "
               "document read them as `$name`.")
        .field("visits", static_cast<Json DialogueRunner::*>(&DialogueRunner::visits),
               "Runtime: how many times each node was entered, a JSON object {node: count}; what `visits(\"node\")` "
               "answers in a "
               "condition.")
        .field(
            "chosen", static_cast<Json DialogueRunner::*>(&DialogueRunner::chosen),
            "Runtime: the ids of the `[once]` choices already taken, a JSON array of text; they are not listed again.");

    {
        auto cv = r.add<CameraView>(
            "CameraView",
            "A 3D (or 2D) view inside the UI (docs/MENUS.md, \"A camera inside the UI\"): "
            "draws the camera named by `camera` into "
            "this entity's rectangle, so an item turning on a stage, a character portrait or a "
            "map lives in a menu with the "
            "clipping of a ScrollList, the `layer` order, the right-to-left mirroring and the "
            "modal Panel of any widget. The camera "
            "is rendered into an image of the size of the rectangle (its aspect follows it; "
            "Camera.viewport is ignored) before "
            "the frame's UI is drawn, then that image is drawn in the rectangle. Give the "
            "camera primary = false, or it also "
            "draws in the main view; the camera and the widget must both be active. The "
            "background is drawn at `layer`, the "
            "picture at `layer` + 1: a widget meant to sit over the picture needs a layer of "
            "at least `layer` + 2. Camera.lighting = \"studio\" lights it with its own key, "
            "fill and rim lights, wherever it stands. bloom and colorFilter of the camera's PostProcess are "
            "ignored (the frame has one set of "
            "post effects). A pointer press, drag, release and the wheel over it are the game "
            "event `ui.viewPointer` ({id, phase, "
            "x, y, u, v, dx, dy, wheel}; `ui.on(\"viewPointer\", fn)` in scripts) so a script "
            "can turn what it shows. It "
            "is a widget for hit-testing (it blocks clicks to the world below it) but is not "
            "focusable. Costs one more render "
            "pass per view per frame, and the image per view: keep it as small as the picture "
            "needs (see `resolution`). "
            "Defaults: 320 x 240, no background colour.",
            "UI");
        ui_box_fields(cv)
            .field("camera", &CameraView::camera,
                   "Id or name of the Camera entity to draw (an id is tried first, then a name). \"\" or an entity "
                   "that is missing, "
                   "inactive or has no Camera draws only the background `color`. The same camera may be "
                   "shown by several CameraViews: each gets its own image.")
            .field("tint", &CameraView::tint,
                   "Colour multiplied with the picture: white (default) leaves it as it is, alpha below 1 fades the "
                   "view over what is "
                   "behind it. `color` (the background) is a separate colour.")
            .field("pointerEvents", &CameraView::pointerEvents,
                   "true (default): a pointer (mouse or finger) pressed over the view sends ui.viewPointer events "
                   "\"down\", then \"drag\" "
                   "while it moves and \"up\" when it is released, to the view that was pressed. false: no events, the "
                   "widget still "
                   "blocks clicks to what is below it.")
            .field("captureWheel", &CameraView::captureWheel,
                   "true (default): the mouse wheel over the view is sent as a ui.viewPointer event with phase "
                   "\"wheel\" and kept from "
                   "scripts that read input.mouse.wheel (a zoom). false: the wheel is left alone.")
            .field("resolution", &CameraView::resolution,
                   "Pixels of the view's image per pixel of its rectangle: 1 (default) is sharp, 0.5 draws four times "
                   "fewer pixels "
                   "(soft, cheap), 2 supersamples. The result is multiplied by the renderer's own render scale.")
            .range(0.25f, 2);
    }

    {
        auto chart = r.add<Chart>("Chart",
                                  "A bar or line chart (docs/MENUS.md, \"Charts\"): draws `values` as bars or lines "
                                  "inside this entity's rectangle, "
                                  "scaled to the axis, in one batch by the UI layer, with a baseline rule, the axis "
                                  "maximum and minimum written in the "
                                  "current language's number format, and optional vertical `marks`. `values` is one "
                                  "series ([3, 5, 2]) or several "
                                  "([[3, 5, 2], [1, 4, 4]]); write it from a script (`chart.values = history`) "
                                  "whenever the data changes. The axis is "
                                  "automatic (the lowest and highest value, always including the baseline, zero by "
                                  "default) unless `min` / `max` are "
                                  "set. The sample under the pointer is reported: the game event `ui.chartHover` ({id, "
                                  "index, series, value}; index and "
                                  "series are -1 when the pointer leaves), `ui.on(\"chartHover\", fn)` in scripts, and "
                                  "`hoverIndex` / `hoverSeries` on "
                                  "the component. A Chart is a widget for hit-testing (it blocks clicks to the world "
                                  "below it) but is not focusable. "
                                  "Defaults: 480 x 200, a dark translucent background, bars.",
                                  "UI");
        ui_box_fields(chart)
            .field("values", &Chart::values,
                   "The data: an array of numbers (one series), or an array of arrays of numbers (a series each, "
                   "oldest value first). "
                   "Anything that is not a number counts as 0. Series may have different lengths; the samples line up "
                   "from the newest "
                   "(right) end.")
            .enum_field("kind", &Chart::kind, {"bar", "line"},
                        "bar (default): one column per sample, the series side by side in it, each bar growing from "
                        "`baseline`. line: "
                        "one polyline per series through its points, spanning the plot from edge to edge.")
            .field("colors", &Chart::colors,
                   "Colour of each series: an array of colours (\"#rrggbb\", a name or [r, g, b, a]). Series beyond "
                   "the list start over "
                   "from its first colour; an empty list uses a built-in palette.")
            .elements("color")
            .field("min", &Chart::min, "Lowest value of the axis. null (default) = automatic.")
            .field("max", &Chart::max, "Highest value of the axis. null (default) = automatic.")
            .field("baseline", &Chart::baseline,
                   "The value bars grow from and where the baseline rule is drawn (0 by default, the line between "
                   "gains and losses).")
            .field("showBaseline", &Chart::showBaseline,
                   "true (default): draw a thin rule at `baseline` when it is inside the axis.")
            .field("includeBaseline", &Chart::includeBaseline,
                   "true (default): the automatic axis always includes `baseline`, so bars of a series that is all "
                   "large numbers still "
                   "start at zero. false: the axis fits the data tightly (a line of coins that stays near 5000). "
                   "Ignored for a side "
                   "set by `min` / `max`.")
            .field("slots", &Chart::slots,
                   "How many samples the plot has room for. With fewer values the series is right-aligned, so a chart "
                   "that fills up "
                   "keeps each sample's width. 0 (default) = as many as the longest series.")
            .range(0, 100000)
            .field("marks", &Chart::marks,
                   "Sample indexes (counted from the first value of the longest series) where a thin vertical rule is "
                   "drawn, e.g. "
                   "the first day of each season: [7, 14]. null = none.")
            .elements("integer")
            .field("baselineColor", &Chart::baselineColor, "Colour of the baseline rule.")
            .field("markColor", &Chart::markColor, "Colour of the vertical rules of `marks`.")
            .field("lineWidth", &Chart::lineWidth, "Thickness of a line chart's lines, in UI units.")
            .range(0, 64)
            .field("barGap", &Chart::barGap,
                   "Fraction of a sample's column left empty between neighbouring bars, 0 to 0.9.")
            .range(0, 0.9f)
            .field("padding", &Chart::padding, "Space in UI units between the box and the plot area.")
            .range(0, 1000)
            .field("showLabels", &Chart::showLabels,
                   "true (default): write the axis maximum at the top-left and the minimum at the bottom-left of the "
                   "plot, in the "
                   "current language's number format (\"1,234.5\" in English, \"1.234,5\" in Spanish).")
            .field("decimals", &Chart::decimals,
                   "Digits after the decimal separator in the labels, 0 to 9. -1 (default) = as many as the value has, "
                   "rounded to two.")
            .range(-1, 9)
            .asset_field(
                "font", &Chart::font, "font",
                "Font of the labels: project path of a .ttf, empty = the built-in font (same values as Text.font).")
            .field("fontSize", &Chart::fontSize, "Label glyph height in design pixels, before ui.textScale.")
            .range(1, 4096)
            .field("textColor", &Chart::textColor, "Colour of the axis labels.")
            .field("hoverIndex", &Chart::hoverIndex,
                   "Runtime: the sample under the pointer (0 = the first value of the series), -1 when none. Written "
                   "by the UI every frame.")
            .runtime_only()
            .read_only()
            .field("hoverSeries", &Chart::hoverSeries,
                   "Runtime: the series of the sample under the pointer, -1 when none.")
            .runtime_only()
            .read_only();
    }

    // -------------------------------------------------------- Scripting ---
    r.add<Script>("Script",
                  "Attaches JavaScript behaviour to the entity. `path` is an ES module whose default export is a class "
                  "extending Behaviour (see docs/SCRIPTING.md).",
                  "Scripting")
        .asset_field("path", &Script::path, "script",
                     "Project-relative path of the script, e.g. \"scripts/player.js\".")
        .field("props", &Script::props,
               "JSON object of tunable values assigned onto the behaviour instance (this.speed = props.speed) before "
               "onStart. "
               "Lets one script serve many entities with different settings.")
        .field("enabled", &Script::enabled, "false = the script receives no callbacks.");

    register_postprocess_component(r);            // fa/scene/postprocess.h (M71)
    register_world_components(r, fs);             // fa/scene/components_world.h (M75)
    register_spring_bones_components(r, fs);      // fa/scene/spring_bones.h (M82)
    register_puppet2d_components(r);              // fa/scene/puppet2d.h (M106)
    register_character_appearance_components(r);  // fa/scene/character_appearance.h (M106.4)
    register_footprints_components(r);            // fa/scene/footprints.h (M109)
    register_spline_components(r);                // fa/scene/spline.h (M110)
    if (feature_on(fs, Feature::Mesh3D))
        register_spline_mesh_components(r);  // fa/scene/spline_mesh.h (M110): a mesh needs Mesh3D
    if (feature_on(fs, Feature::Mesh3D))
        register_spline_junction_components(r);  // fa/scene/spline_junction.h (M110): a mesh needs Mesh3D
    register_water_components(r, fs);            // fa/scene/water.h (M109): Water needs Mesh3D, Buoyancy Physics3D
    register_vehicle_components(r, fs);          // fa/scene/vehicle.h (M122): Vehicle and Wheel need Physics3D
    if (feature_on(fs, Feature::Mesh3D))
        register_follow_camera_components(r);  // fa/scene/follow_camera.h (M122): a 3D camera
    register_thrust_components(r, fs);         // fa/scene/thrust.h (M122): Propeller and Sail need Physics3D
    register_track_components(r, fs);          // fa/scene/tracks.h (M122): Tracks needs Physics3D
    register_hover_components(r, fs);          // fa/scene/hover.h (M122): HoverCushion needs Physics3D
    register_aircraft_components(r, fs);       // fa/scene/aircraft.h (M122): AeroSurface, Rotor, Aircraft
    register_networked_components(r);          // fa/scene/networked.h (M123)
    register_virtual_keyboard_component(r);    // fa/scene/virtual_keyboard.h (M124)
    if (feature_on(fs, Feature::Mesh3D))
        register_world_canvas_components(r);  // fa/scene/world_canvas.h (M124): drawn as a mesh
    if (feature_on(fs, Feature::XR)) {
        register_xr_origin_components(r);       // fa/scene/xr_origin.h
        register_real_world_components(r);      // fa/scene/real_world.h
        register_xr_interaction_components(r);  // fa/scene/xr_interaction.h
    } else {
        mark_feature_components_unavailable(r, Feature::XR);
    }

    // ------------------------------------------------------------ Scene ---
    r.add<TimeOfDay>(
         "TimeOfDay",
         "The clock of the game day and the sun and moon it drives (docs/OUTDOORS.md). Every step the engine advances "
         "`time` with the game clock, turns it into the direction of the sun and the moon (from `latitude`, "
         "`dayOfYear` and `north`), aims the entities `sun` and `moon` (their Transform rotation) and sets their Light "
         "colour and intensity, and sets SceneSettings.ambientLight (also the base light of lit 2D visuals), "
         "fogColor, skyStars, skyMoonDirection, skyMoonPhase and tint2D (the colour of every 2D visual); a `cycle` "
         "document (*.daycycle.json) replaces the built-in day with curves over the 24 hours "
         "and names events. It sends the game events timeOfDay.hour, timeOfDay.sunrise and timeOfDay.sunset (data "
         "{hour}) and the cycle's own, so scripts can open the shops at nine. A world has ONE TimeOfDay: the first "
         "active one drives and a second one is ignored with a warning. The values it writes are the base the author "
         "chose adopted again whenever a script or the editor changes them, so edit the sun Light or the ambient "
         "light as you always did. The same time at the same steps gives the same sky on every platform.",
         "Scene")
        .field("time", &TimeOfDay::time,
               "The hour of the day, 0..24 (6.5 is half past six in the morning, 12 noon, 0 midnight). Saved with the "
               "scene, so a saved game resumes the same hour. A script or the editor that sets it moves the clock "
               "there without sending the events of the hours it skips. Default 12.")
        .range(0, 24)
        .field(
            "dayLength", &TimeOfDay::dayLength,
            "Real seconds of game time (the game clock: it pauses with time.scale 0) one 24-hour day takes, 0..86400. "
            "0 means time stands still (the sky still follows `time`, which you can set). 600 (default) is a "
            "ten-minute day. When the clock passes 24 `dayOfYear` goes up by one.")
        .range(0, 86400)
        .field("latitude", &TimeOfDay::latitude,
               "Degrees north of the equator, -90..90 (negative = south). It sets how high the sun climbs and how long "
               "the days are: at 0 the sun rises straight up and every day is 12 hours; near 66 the summer sun hardly "
               "sets. Default 40.")
        .range(-90, 90)
        .field("dayOfYear", &TimeOfDay::dayOfYear,
               "The day of the year, 1..365: it sets the season (the sun's declination: 172 is the northern summer, "
               "355 the northern winter, 80 and 266 the equinoxes) and the phase of the moon (day 1 is a new moon, "
               "every 29.53 days again). It goes up by one each day the clock passes 24 and wraps from 365 to 1. "
               "Default 80.")
        .range(1, 365)
        .field("north", &TimeOfDay::north,
               "The world heading of north, degrees about the +Y axis: 0 (default) means north is -Z and east is +X. "
               "Turn it to put the sunrise where your level needs it.")
        .field("sun", &TimeOfDay::sun,
               "The entity whose directional Light is the sun: its Transform rotation is aimed along the sun's rays "
               "and its Light colour and intensity follow the day (the intensity you set on the Light is its value at "
               "full day). Empty = no sun entity is driven (the sky settings still are). An entity without a "
               "directional Light is ignored with a warning. Give it no rotated parent.")
        .field("moon", &TimeOfDay::moon,
               "The entity whose directional Light is the moon, driven like `sun` (the intensity you set on its Light "
               "is its value at a full moon; it is 0 by day, below the horizon and at a new moon). Empty = none.")
        .field("tint2D", &TimeOfDay::tint2D,
               "true (default) = also drive SceneSettings.tint2D, the colour every world-space 2D visual is "
               "multiplied by: the value you set there is the colour of the day and the night dims it and turns it "
               "blue (a daycycle curve named tint2D replaces that). Lit 2D visuals also follow the day through "
               "SceneSettings.ambientLight, which the TimeOfDay always drives. It is on by default, so the "
               "world-space sprites, text, particles and water of a 3D scene (a billboard, a HUD in the world) are "
               "dimmed and tinted at night too: turn it off for a 3D scene that lights its sprites, or for a 2D game "
               "that darkens the night with its own lights only. No effect on a scene without such visuals.")
        .asset_field(
            "cycle", &TimeOfDay::cycle, "daycycle",
            "Project path of a *.daycycle.json, e.g. \"assets/cycles/forest.daycycle.json\": curves over the "
            "hours 0..24 (sunIntensity, sunColor, moonIntensity, moonColor, ambientLight, fogColor, fogDensity, "
            "skyExposure, cloudCoverage, skyStars, tint2D) that replace the built-in day, and named events. Empty "
            "(default) = the built-in day. A file that is missing or has errors is logged and the built-in day "
            "is used. See docs/OUTDOORS.md.")
        .field("outdoorBase", &TimeOfDay::outdoorBase,
               "INTERNAL, written by the system every step, never by hand: the value the author chose for each field "
               "the TimeOfDay drives and the value it wrote last, as raw float bits. It is saved with the scene so a "
               "saved game that is loaded keeps the authored base (without it the night values written before the "
               "save would become the base and the sun would stay dark). Leave it as it is.");

    r.add<Weather>(
         "Weather",
         "The weather of the scene (docs/OUTDOORS.md, \"Weather\"): blends weather STATES (the built-in clear, cloudy, "
         "rain, storm, snow, fog and sandstorm, or your own *.weather.json) on top of the TimeOfDay. Every step it "
         "moves the blend, then writes SceneSettings.cloudCoverage, cloudDensity, fogDensity (adds), fogColor, wind, "
         "windGust and skyExposure, and dims the Light of the sun and the moon and the ambient light, starting from "
         "the "
         "values the TimeOfDay left (a field no TimeOfDay drives keeps what you authored). It also publishes what "
         "falls and how wet the world is (fa::weather_output): precipitation and its kind, wetness, snow cover, "
         "puddles and the lightning flash, which the particles, the ambience and the surface shaders read. The state "
         "is chosen by hand (set `state` from a script), by a `schedule` of hours, or seeded at random. Give a Weather "
         "a `shape` to make a region (a rainy valley) that blends over the global one at the camera like a post "
         "volume. It sends the game events weather.changed, weather.settled and weather.lightning. Everything follows "
         "the game clock: the same seed and steps give the same weather. Disabling it or removing it gives the "
         "authored values back.",
         "Scene")
        .field("enabled", &Weather::enabled,
               "false: this Weather drives nothing and the values it wrote are given back (its blend is kept).")
        .field(
            "state", &Weather::state,
            "The state the weather is in or moving to: a built-in name (\"clear\", \"cloudy\", \"rain\", \"storm\", "
            "\"snow\", \"fog\", \"sandstorm\") or the project path of a *.weather.json. Write it from a script "
            "(entity.get(\"Weather\").state = \"storm\") to change the weather: it blends over `transition` seconds. "
            "The system writes the target here, so reading it tells what the weather is heading to; a name that is "
            "not a state is refused with a warning and the weather stays. Default \"clear\".")
        .field("transition", &Weather::transition,
               "Seconds of game time a change of state takes to blend (smooth in and out). 0 = at once. A change "
               "during a blend starts from the blend as it is. Default 10.")
        .range(0, 3600)
        .enum_field(
            "mode", &Weather::mode, {"manual", "schedule", "seeded"},
            "Who chooses the state. manual: only `state` (a script). schedule: `schedule` gives a state per hour "
            "of the day (the TimeOfDay's clock, or this Weather's own day of `dayLength` seconds without one). "
            "seeded: states picked at random from `pool` with `seed`, each kept between minDuration and "
            "maxDuration seconds; the same seed and steps give the same sequence. Writing `state` from a script "
            "works in every mode (the schedule or the pool takes over again at its next change).")
        .field(
            "schedule", &Weather::schedule,
            "mode schedule: JSON array of {\"hour\": 0..24, \"state\": name or path}, e.g. [{\"hour\": 6, \"state\": "
            "\"clear\"}, {\"hour\": 15, \"state\": \"rain\"}]. The entry in force is the last one at or before the "
            "hour (before the first one of the day, the last one of the day before). At most 256 entries; "
            "entries that are not valid are skipped.")
        .elements("object")
        .field(
            "seed", &Weather::seed,
            "The seed of the random streams (the seeded picks and the lightning). Same seed, same weather. Default 1.")
        .field("pool", &Weather::pool,
               "mode seeded: JSON array of {\"state\": name or path, \"weight\": number >= 0 (default 1)}, e.g. "
               "[{\"state\": \"clear\", \"weight\": 3}, {\"state\": \"rain\", \"weight\": 1}]. At most 64 entries. "
               "A pool with no weight above 0 leaves the weather as it is, with a warning.")
        .elements("object")
        .field("minDuration", &Weather::minDuration,
               "mode seeded: the shortest time in seconds of game time a picked state is kept. Default 120.")
        .range(0, 86400)
        .field("maxDuration", &Weather::maxDuration,
               "mode seeded: the longest time in seconds a picked state is kept (below minDuration counts as "
               "minDuration). Default 600.")
        .range(0, 86400)
        .field("dayLength", &Weather::dayLength,
               "Seconds of game time one 24-hour day of the schedule takes WHEN THERE IS NO TimeOfDay (with one, its "
               "clock is used). Default 600.")
        .range(1, 86400)
        .enum_field(
            "shape", &Weather::shape, {"global", "box", "circle", "sphere"},
            "Where this weather applies, taken at the active camera (the primary camera of the lowest depth; the "
            "world origin when there is none). global: everywhere, the base. box, circle, sphere: a region "
            "that blends over the weights below it, like a PostProcess volume (box: size is the full width, "
            "height and depth; circle and sphere: size.x is the radius; turned and scaled with the entity; a "
            "2D camera is tested in x and y).")
        .field("size", &Weather::size,
               "Box: full width, height and depth; circle and sphere: x is the radius. World units.")
        .field("blendDistance", &Weather::blendDistance,
               "World units outside the shape over which the strength fades from 1 to 0; 0 = a hard edge.")
        .range(0, 100000)
        .field("priority", &Weather::priority,
               "Weathers are applied in ascending priority (equal ones by entity id) and the last one wins where it "
               "has full strength. The global one of the lowest priority is the base.")
        .field("weight", &Weather::weight,
               "0..1: how strongly this Weather applies, multiplied with its region strength. 0 turns it off without "
               "losing its state.")
        .range(0, 1)
        .field(
            "ambience", &Weather::ambience,
            "true (default): the looping beds of the states (the `ambience` clip of a *.weather.json, or the clip of "
            "`ambienceClips`) play and crossfade with the blend, and `thunder` answers each lightning flash. false: "
            "this Weather makes no sound. The built-in states ship no audio, so with no clip named nothing plays.")
        .field("ambienceVolume", &Weather::ambienceVolume,
               "0..1: scales every bed and thunder of this Weather (the bus volume still applies). Default 1.")
        .range(0, 1)
        .field(
            "ambienceBus", &Weather::ambienceBus,
            "The audio bus the beds and the thunder play on: \"sfx\" (default), \"music\", \"ui\" or a bus of the "
            "project (factoria.json \"audio.buses\"; declare an \"ambience\" bus there to route and duck the weather "
            "on its own). The engine has no bus of its own for it.")
        .field(
            "ambienceClips", &Weather::ambienceClips,
            "Object {stateName: clip}: the bed of a state, which wins over the `ambience` of its document and gives "
            "the "
            "built-in states a sound, e.g. {\"rain\": \"audio/rain.ogg\", \"storm\": {\"clip\": \"audio/storm.ogg\", "
            "\"volume\": 0.8}, \"snow\": false}. A value of false (or null, or \"\") turns the bed of that state off. "
            "The clip loops, at its volume times the strength of the rain or wind of the state. Default {}.")
        .elements("string")
        .field(
            "thunder", &Weather::thunder,
            "List of clip paths played on a lightning flash, e.g. [\"audio/thunder1.ogg\", \"audio/thunder2.ogg\"] "
            "(at most 16). Not empty: it replaces the `thunder` list of the state's document. The clip is picked and "
            "the delay (up to 6 seconds, the farther the strike the later and quieter) is derived from the Weather's "
            "seeded lightning stream, so a seed gives the same storm every run. Default [] (the document's list).")
        .elements("string")
        .field(
            "precipitationParticles", &Weather::precipitationParticles,
            "true (default): while the weather lets something fall (rain, snow or dust; `precipitation` above 0) the "
            "engine drives one ParticleEmitter around the active camera (born above a perspective camera, in a strip "
            "above an orthographic view), at a rate that follows the precipitation, pushed by the scene's wind, and "
            "keeps what falls off the places under a roof (the cover map, command weather.covered). At most 4000 "
            "drops live at once. false: no emitter and no cover rays, so a game that draws its own rain pays nothing. "
            "Read from the first Weather by priority. docs/outdoors/OUTDOORS_WEATHER.md, \"Precipitation\".")
        .field(
            "precipitationLooks", &Weather::precipitationLooks,
            "Object {kind: prefab}: your own particles for what falls, e.g. {\"rain\": \"prefabs/rain.prefab.json\", "
            "\"snow\": \"prefabs/snow.prefab.json\"}. The kinds are rain, snow and dust; the prefab is an entity with "
            "a "
            "ParticleEmitter (its first one is used). Its look (texture, colours, sizes, lifetime, gravity, drag, "
            "turbulence, material, trails...) is kept and `rate` is the rate at precipitation 1; the engine decides "
            "where the drops are born (a box around the camera), that they live in world space, that they follow the "
            "scene's wind and that at most 4000 live. A kind with no entry, or a prefab that cannot be read (warned "
            "once), uses the built-in look. Read once per path. Default {}.")
        .elements("string")
        .field("wetnessRise", &Weather::wetnessRise,
               "How fast wetness rises toward the state's target, per second of game time (0.1: ten seconds to go from "
               "dry to wet). Default 0.1.")
        .range(0, 10)
        .field("wetnessFall", &Weather::wetnessFall,
               "How fast wetness dries after the rain stops, per second (0.01: a hundred seconds). Default 0.01.")
        .range(0, 10)
        .field("snowRise", &Weather::snowRise,
               "How fast snow cover builds toward the state's target, per second (0.02: fifty seconds). Default 0.02.")
        .range(0, 10)
        .field("snowFall", &Weather::snowFall,
               "How fast snow melts when the state has less of it, per second (0.004: four minutes). Default 0.004.")
        .range(0, 10)
        .field("puddleRise", &Weather::puddleRise,
               "How fast puddles fill toward the state's target, per second. Default 0.05.")
        .range(0, 10)
        .field("puddleFall", &Weather::puddleFall, "How fast puddles dry, per second. Default 0.005.")
        .range(0, 10)
        .field("sun", &Weather::sun,
               "The entity whose Light the weather dims as the sun. Empty (default) = the TimeOfDay's `sun`.")
        .field("moon", &Weather::moon,
               "The entity whose Light the weather dims as the moon. Empty (default) = the TimeOfDay's `moon`.")
        .field("weatherState", &Weather::weatherState,
               "INTERNAL, written by the system every step, never by hand: the blend, the wetness, snow and puddle "
               "levels, the random streams and the timers. It is saved with the scene so a saved game continues the "
               "same weather. Leave it as it is.")
        .field("outdoorBase", &Weather::outdoorBase,
               "INTERNAL, written by the system on the first Weather of the world, never by hand: the value the author "
               "chose for each field the weather drives and the value it wrote last, as raw float bits. Saved with the "
               "scene so a loaded game keeps the authored values. Leave it as it is.");

    r.add<SceneSettings>("SceneSettings",
                         "Scene-wide settings stored under \"settings\" in the scene file: lighting, fog, gravity and "
                         "background music.",
                         "Scene")
        .field("ambientLight", &SceneSettings::ambientLight,
               "Base light added to all lit 3D surfaces so shadows are not pitch black. It is also the base light of "
               "lit 2D visuals "
               "(Sprite.lit, Tilemap.lit): a lit sprite shows its texture multiplied by this colour plus the Light2D "
               "lights. "
               "Raise it to [1, 1, 1] and the lit sprites look unlit.")
        .field("tint2D", &SceneSettings::tint2D,
               "A colour multiplied into every world-space 2D visual (Sprite, Shape2D, Text, Tilemap and particles, "
               "also the lit ones, which are then lit as usual) like a Tint on the root of the whole scene, without "
               "touching the screen-space visuals (HUD, UI widgets) or the 3D meshes (a sprite, text or particles "
               "drawn in a 3D scene "
               "are tinted, they are world-space visuals). [1, 1, 1, 1] (default) changes "
               "nothing and costs nothing. A TimeOfDay with `tint2D` on writes it every step (dim and blue at night, "
               "or a daycycle curve named tint2D), so the value you set here is the colour of the day; set it by hand "
               "(without an active TimeOfDay) for a scene that is always dusk. Alpha multiplies the opacity of the "
               "visuals.")
        .field("gravity2D", &SceneSettings::gravity2D,
               "2D gravity [x, y] in world units/s^2 (default 980 pixels/s^2 downwards).")
        .field("gravity3D", &SceneSettings::gravity3D, "3D gravity [x, y, z] in m/s^2 (default 9.81 downwards).")
        .field("ragdollBudget", &SceneSettings::ragdollBudget,
               "How many ragdolls (Ragdoll) may keep simulating at once. Beyond it the oldest ones that are at rest "
               "freeze where they lie, out of the solver, until something hits them or moves what they lie on. A "
               "falling one is never frozen. 0 = no limit.")
        .range(0, 100000)
        .field("fogColor", &SceneSettings::fogColor, "Color distant 3D objects fade to.")
        .field("fogDensity", &SceneSettings::fogDensity, "Fog thickness; 0 disables fog.")
        .range(0, 10)
        .field("skyColor", &SceneSettings::skyColor,
               "Top color of the 3D background gradient (used when a perspective camera clears).")
        .field("horizonColor", &SceneSettings::horizonColor, "Bottom color of the 3D background gradient.")
        .asset_field("music", &SceneSettings::music, "audio",
                     "Looping background music asset path. Empty = none. Loading a scene stops every sound and the "
                     "music, then starts this "
                     "track again, even when the previous scene had the same one; music a script started with "
                     "audio.music(path, {persist: true}) keeps playing through the load, and is not restarted when "
                     "this is the same track.")
        .field("musicVolume", &SceneSettings::musicVolume, "Volume of the background music, 0..1.")
        .range(0, 1)
        .field("lightScale", &SceneSettings::lightScale,
               "Size of the Light2D light buffer as a fraction of the picture, 0.25 .. 1 (default 1: one light pixel "
               "per picture "
               "pixel). Lower values make lights cost less fill rate and look softer (the light is smoothed up to the "
               "picture); "
               "use 0.5 on mobile or the web when many lights are on screen. Only matters when a scene has lit visuals "
               "and Light2D lights.")
        .range(0.25f, 1)
        .enum_field(
            "colorSpace", &SceneSettings::colorSpace, {"gamma", "linear"},
            "How lighting and blending are computed. gamma (default, what every project made before M71 uses, so "
            "old projects keep their exact look): on the sRGB-encoded values, with 8-bit targets. linear: in "
            "linear light. The colours you pick (tints, sprite and material colours, light colours, ambient, fog, "
            "sky, clear colour, particle colours) are still sRGB values and are converted for you; colour textures "
            "(sprites, albedo, emissive, particles) are read as sRGB and data textures (normal, "
            "metallic-roughness, masks) as plain numbers; lights add up and fade as they do in the world, and the "
            "result is encoded for the display. The frame is kept in RGBA16F (values above 1 survive), else "
            "R11G11B10 (no alpha), else 8 bits that hold linear light (SRGB8A8), else plain RGBA8 with banding in "
            "the darks. RGBA16F costs twice the memory of RGBA8. Switch it on deliberately: colours picked by eye "
            "in gamma space look different and a project needs a second look (docs/RENDERING.md, Color space). "
            "Switching at run time is allowed. render.supports {\"feature\": \"linearColor\"} says whether this "
            "build and GPU can. Values above 1 survive until the display: without exposure, tonemap or "
            "colour filter in a PostProcess they clip there and the HUD blends in linear light too; with one, the "
            "final pass tonemaps and encodes the picture once and the HUD is drawn after it in display colours.")
        .enum_field(
            "hdrOutput", &SceneSettings::hdrOutput, {"off", "auto"},
            "off (default): the picture is shown in the standard range. auto: use a high dynamic range display "
            "where the platform allows it (Windows scRGB or HDR10, macOS and iOS EDR); on any other display it "
            "is the standard range, with no error. Only the tonemap of a camera's PostProcess (exposure or "
            "tonemap on) goes above paper white, up to the display's headroom; the HUD, a camera without it and "
            "a colour-filtered frame stay at paper white. render.output says what the window shows and why; "
            "render.supports {\"feature\": \"hdrOutput\"} says whether the window's display could.")
        .field("paperWhiteNits", &SceneSettings::paperWhiteNits,
               "Only used with hdrOutput auto on an HDR display: the brightness of white (1.0) in nits (cd/m2), "
               "80..1000. 200 is "
               "comfortable indoors, 400 and more suits a bright room; the display shows brighter highlights above it.")
        .range(80, 1000)
        .asset_field("skyMaterial", &SceneSettings::skyMaterial, "material", sky_material_doc().c_str())
        .field("skyMaterialParams", &SceneSettings::skyMaterialParams, sky_material_params_doc().c_str())
        .field("shadowCascades", &SceneSettings::shadowCascades,
               "Cascades of the directional light's shadow map, 1..4: each covers a longer stretch from the camera, so "
               "shadows stay sharp near it. Each is fitted to its slice of the view and keeps its texels still while "
               "the camera moves (no shimmer). 1 (default) = a single map. A GPU without float32Targets draws no "
               "shadow (render.supports cascadedShadows; docs/rendering/RENDERING_LIGHTING.md).")
        .range(1, 4)
        .field("shadowCascadeSplit", &SceneSettings::shadowCascadeSplit,
               "Where the cascades split along shadowDistance, 0..1: 0 = evenly spaced, 1 = logarithmic (a lot of "
               "detail near the camera), 0.5 (default) between.")
        .range(0, 1)
        .field("shadowCascadeBlend", &SceneSettings::shadowCascadeBlend,
               "Fraction 0..0.5 of a cascade over which it blends into the next, hiding the seam. 0 = a hard seam.")
        .range(0, 0.5f)
        .field(
            "shadowDistance", &SceneSettings::shadowDistance,
            "How far from the camera, in metres, shadows are drawn. 0 (default) = the engine's own fit around the "
            "view (the camera's far plane, or what the casters need when that is shorter: the distance to the farthest "
            "caster corner and a body's length, rounded up, the same whichever way the camera looks). A light's own "
            "shadowDistance overrides it. The cascades split this stretch.")
        .range(0, 100000)
        .field("shadowAtlasSize", &SceneSettings::shadowAtlasSize,
               "The most texels per side the shadow atlas that holds every shadow map may have, 512..8192 (4096 "
               "default; the GPU's own limit also applies). Only the part the maps need is allocated (R32F: four "
               "bytes a texel, 2048 x 2048 = 16 MB); when they do not fit, the maps shrink, then the least "
               "important is dropped, the same every frame.")
        .range(512, 8192)
        .enum_field(
            "shadowMethod", &SceneSettings::shadowMethod, {"cascades", "virtual"},
            "How the shadows of the lights are stored. cascades (default): shadowCascades maps of the sun and one "
            "map a face for each lamp, all in one atlas. virtual: the maps of the sun and of the point, spot and area "
            "lights are made of pages of 128 x 128 texels, only the pages the screen looks at exist, their texel is "
            "about the size of a pixel near and far, and a page is kept until something in it changes, so a still "
            "picture draws no shadow. Needs compute shaders (render.supports virtualShadows); elsewhere, and in the "
            "captures of probes, the cascades and the atlas are drawn, with one warning "
            "(docs/rendering/RENDERING_VIRTUAL_SHADOWS.md).")
        .field("shadowPageBudget", &SceneSettings::shadowPageBudget,
               "shadowMethod virtual: the most pages resident at once, 64..3600. 900 (default) = 64 MB; 3600 = "
               "256 MB. A quality preset may lower it. When the screen asks for more, the shadows get coarser in "
               "half-level steps, the least important lamp first and the sun last; only if even the coarsest pages "
               "do not fit do the least important lamps cast none.")
        .range(64, 3600)
        .field("shadowPageBias", &SceneSettings::shadowPageBias,
               "shadowMethod virtual: levels added to the one each pixel asks for, -2..4. 0 (default) = a shadow "
               "texel no larger than a pixel; 1 = texels twice as wide, a quarter of the pages; -1 = half as wide, "
               "four times the pages.")
        .range(-2, 4)
        .field("contactShadows", &SceneSettings::contactShadows,
               "Master switch of the screen-space contact shadows: the lights with Light.contactShadowLength above 0 "
               "march a short ray toward the light through the depth the camera sees and shadow what it runs into, "
               "adding fine shadows where objects touch. Off (default) = nothing changes, no depth prepass is made "
               "for it and the picture is bit-identical. Needs a GPU that can render the depth prepass "
               "(render.supports contactShadows); on one that cannot, nothing is drawn. Screen space: no "
               "off-screen casters, no thin objects, and transparent meshes neither cast nor receive it "
               "(docs/rendering/RENDERING_LIGHTING.md, \"Contact shadows\").")
        .asset_field(
            "environmentMap", &SceneSettings::environmentMap, "hdri",
            "An HDR image (.hdr or .exr, equirectangular: twice as wide as it is tall) of the surroundings. It lights "
            "and "
            "reflects in every mesh (image-based lighting, baked on the GPU into the same cubes a sky uses), and "
            "it is drawn as the background too unless a skyMaterial is set or environmentBackground is off. It "
            "wins over the sky's own lighting (a skyMaterial or the physical sky) but not over a skyMaterial's "
            "background. Empty (default) = the sky material, the physical sky or the gradient. Pictures wider "
            "than 4096 are shrunk when loaded; values are limited to 60000 and one sample of the blur to 64, "
            "so a sun in the picture does not speckle the reflections. Import one with assets.import; "
            "render.supports {\"feature\": \"environmentMap\"} says whether the GPU can.")
        .field("environmentIntensity", &SceneSettings::environmentIntensity,
               "Brightness multiplier of the environment map (background and lighting) and of the lighting a sky "
               "material or the physical sky gives, 0..100 (1 default: unchanged). It does not brighten the sky that "
               "a skyMaterial or the physical sky draws as the background.")
        .range(0, 100)
        .field("environmentRotation", &SceneSettings::environmentRotation,
               "Degrees the environment map is turned around the up axis (positive = counter-clockwise seen from "
               "above: what was at +X ends up at -Z at 90), -360..360. Looking along -Z shows the middle of the "
               "picture.")
        .range(-360, 360)
        .field("environmentBackground", &SceneSettings::environmentBackground,
               "Whether the environment map is also drawn as the background (true, default). False keeps the sky "
               "material, the physical sky or the gradient as the background and uses the picture for the lighting "
               "and the reflections only. A skyMaterial that is set always draws the background.")
        .enum_field(
            "skyModel", &SceneSettings::skyModel, {"gradient", "physical"},
            "gradient (default): the skyColor and horizonColor gradient. physical: a sky computed from the sun, the "
            "air and the clouds (the sky* and cloud* fields below). The sun is the directional light the renderer "
            "puts first: the one with castShadows, else the brightest directional light; its direction, colour and "
            "intensity drive the sky, so turning the "
            "light turns the sun across it, and the same sky lights and reflects in every mesh (image-based "
            "lighting: rebuilt in one frame after a big change, over three frames while the sun or the clouds move "
            "slowly). Without a directional light the sun stands overhead. A skyMaterial takes the place of the "
            "physical sky. render.supports {\"feature\": \"physicalSky\"} says whether the GPU can (it needs RGBA16F "
            "render targets); where it cannot, the gradient is drawn.")
        .field(
            "skySunSize", &SceneSettings::skySunSize,
            "Physical sky: angular diameter of the sun disc in degrees, 0.1..10. 0.53 (default) is the real sun; "
            "a larger disc is easier to see in a small window. Only used with skyModel physical. It is also the sun's "
            "size for the penumbra of the ray traced soft shadows (render.rayTracing shadows soft), whatever the "
            "skyModel.")
        .range(0.1f, 10)
        .field("skyTurbidity", &SceneSettings::skyTurbidity,
               "Physical sky: how much dust and haze (aerosols) the air holds, 1..10. 1 is very clean air with a deep "
               "blue sky, 2 (default) a clear day, 6 and more a hazy white-yellow sky with a big glow around the "
               "sun. Only used with skyModel physical.")
        .range(1, 10)
        .field("skyGroundAlbedo", &SceneSettings::skyGroundAlbedo,
               "Physical sky: the colour of the ground the atmosphere sees below the horizon (it lights the air near "
               "the horizon and the lower half of the reflections). Default grey 0.3; snow is 0.8, dark soil 0.15. "
               "Alpha is ignored. Only used with skyModel physical.")
        .field("skyExposure", &SceneSettings::skyExposure,
               "Physical sky: multiplier of the sky's brightness, of the light it gives the meshes (image-based "
               "lighting) and of the sun disc, 0..16. At 1 (default) the sky is as bright as the sun's light says: "
               "the sky is scaled by the colour times the intensity of the sun light, so the sky and a surface facing "
               "the sun keep the proportion they have in a real noon (the sky is much dimmer than the sun-lit "
               "surface). Only used with skyModel physical.")
        .range(0, 16)
        .field("skyTintsSun", &SceneSettings::skyTintsSun,
               "Physical sky: true (default) multiplies the colour of the sun (the directional light the sky follows) "
               "by what "
               "the air and the clouds let through, relative to a noon sun: a sun on the horizon turns orange and "
               "dim, a sun behind a thick cloud cover turns weak, and the colour you chose is the colour of the "
               "sun at noon. false keeps the light exactly as authored (the sky still follows its direction). "
               "Only used with skyModel physical.")
        .field("cloudCoverage", &SceneSettings::cloudCoverage,
               "Physical sky: how much of the sky the clouds cover, 0..1. 0 is a clear sky, 0.25 (default) a few "
               "clouds, 1 a full overcast. The directional light also weakens with it (skyTintsSun), and the "
               "clouds shade the image-based lighting. Only used with skyModel physical.")
        .range(0, 1)
        .field("cloudDensity", &SceneSettings::cloudDensity,
               "Physical sky: how thick and dark the clouds are, 0..1: 0.2 thin white wisps, 0.6 (default) "
               "cumulus, 1 heavy grey clouds with dark bellies. Only used with skyModel physical.")
        .range(0, 1)
        .field("cloudAltitude", &SceneSettings::cloudAltitude,
               "Physical sky: height of the cloud layer above the camera ground in metres, 300..12000 (default "
               "2500). Higher clouds look smaller and finer. The layer follows the viewing direction, not the "
               "camera position (like a skybox). Only used with skyModel physical.")
        .range(300, 12000)
        .field("cloudWind", &SceneSettings::cloudWind,
               "Physical sky: metres per second [x, z] the clouds drift along the world axes (beyond 1000 it is "
               "clamped). The drift follows the game clock (never the wall clock), so a replay shows the same sky. "
               "[0, 0] stands still. Only used with skyModel physical.")
        .field("skyMoonDirection", &SceneSettings::skyMoonDirection,
               "The unit direction from the ground towards the moon (world space). A TimeOfDay writes it every step; "
               "set it by hand (without an active TimeOfDay) for a night that never changes. The default [0, -1, 0] "
               "puts the moon below the "
               "horizon, where it is not drawn. Physical sky only: it draws the moon disc and its halo there, hidden "
               "below the horizon and behind thick clouds, with its terminator towards the sun (the sun of the "
               "TimeOfDay when there is one, else the sun light). The moon's light on the scene is the moon Light the "
               "TimeOfDay drives, not this field.")
        .field("skyMoonPhase", &SceneSettings::skyMoonPhase,
               "How much of the moon's disc is lit, 0..1: 0 a new moon, 0.5 (default) a half moon, 1 a full moon. A "
               "TimeOfDay writes it every step (set it by hand only without an active TimeOfDay). The physical sky "
               "draws the moon's disc lit by this fraction (0 shows "
               "only a faint earthshine disc, 1 a full disc), the lit side towards the sun.")
        .range(0, 1)
        .field("skyStars", &SceneSettings::skyStars,
               "Brightness of the stars of the night sky, 0..1: 0 (default) none, 1 all of them. A TimeOfDay writes "
               "it (stars come out as the sun sinks 3 to 12 degrees below the horizon), or a daycycle curve named "
               "skyStars does; set it by hand (without an active TimeOfDay) for a night that never changes. Physical "
               "sky only: it draws a fixed "
               "field of "
               "stars (the same on every machine and in every frame, no textures) that fades with this value, with "
               "the clouds and near the horizon. Under a TimeOfDay the field turns with the hours and the days of "
               "the year about the celestial pole of its latitude and north; without one it stands still.")
        .range(0, 1)
        .field("skyMoonSize", &SceneSettings::skyMoonSize,
               "Physical sky: angular diameter of the moon disc in degrees, 0.1..20. 1 (default) is about twice "
               "the real moon (0.52), which is easy to see in a small window. The halo round it grows with it. Only "
               "used with skyModel physical, and only when the moon is above the horizon (skyMoonDirection).")
        .range(0.1f, 20)
        .field("volumetricFog", &SceneSettings::volumetricFog,
               "Turns on the volumetric fog: a medium the lights shine through, drawn from the camera to the surface "
               "behind each pixel (or volumetricDistance, in the sky). Lights with volumetric above 0 and the "
               "ambient light are scattered by it, and the shadows of the sun and of the point and spot lights cut "
               "shafts into it. Its colour is fogColor. While it is on, the scene's fogDensity and the PostProcess "
               "fog are off for the cameras that draw it (they would fog twice). Off (default) = nothing changes. "
               "An orthographic or studio camera, a camera that draws no depth prepass, or a GPU without RGBA16F "
               "render targets draws no volumetric fog and keeps its analytic one (render.supports {\"feature\": "
               "\"volumetricFog\"}); a scene with no light and no ambient is a black medium. "
               "docs/rendering/RENDERING_DECALS_FOG.md, \"Volumetric fog and light shafts\".")
        .field("volumetricDensity", &SceneSettings::volumetricDensity,
               "Volumetric fog: how thick the medium is, as extinction per metre at the height base: the light "
               "reaching the camera through a distance d is cut by exp(-density * d). 0.02 (default) = clear air "
               "with shafts, 0.1 = a dense mist, 1 = you see a few metres. 0..10. Only used with volumetricFog.")
        .range(0, 10)
        .field("volumetricHeightBase", &SceneSettings::volumetricHeightBase,
               "Volumetric fog: the world y (metres) below which the density is the full volumetricDensity; above "
               "it the density fades with volumetricHeightFalloff. Only used with volumetricFog.")
        .range(-10000, 10000)
        .field("volumetricHeightFalloff", &SceneSettings::volumetricHeightFalloff,
               "Volumetric fog: how fast the density drops above volumetricHeightBase, per metre (0.1 = it halves "
               "every 7 m). 0 (default) = the same density at every height. 0..10. Only used with volumetricFog.")
        .range(0, 10)
        .field("volumetricAnisotropy", &SceneSettings::volumetricAnisotropy,
               "Volumetric fog: which way the fog scatters light, the g of the Henyey-Greenstein phase function, "
               "-0.99..0.99. 0 = evenly in every direction, above 0 = mostly forward (shafts glow when you look "
               "towards the light; 0.4 is the default and suits mist), below 0 = mostly back. Only used with "
               "volumetricFog.")
        .range(-0.99f, 0.99f)
        .field("volumetricAmbient", &SceneSettings::volumetricAmbient,
               "Volumetric fog: how much of ambientLight the fog scatters (it glows even where no light reaches), "
               "0..10. 1 (default) = ambientLight times fogColor; 0 = the fog is dark where no light reaches. Only "
               "used with volumetricFog.")
        .range(0, 10)
        .field("volumetricDistance", &SceneSettings::volumetricDistance,
               "Volumetric fog: how far from the camera, in metres, the medium extends, 1..10000. Surfaces beyond "
               "it are fogged as at this distance, and sky pixels see the fog up to it. The samples are spread over "
               "the shorter of this and the surface's distance, so a shorter value is sharper. Only used with "
               "volumetricFog.")
        .range(1, 10000)
        .enum_field("volumetricQuality", &SceneSettings::volumetricQuality, {"low", "medium", "high"},
                    "Volumetric fog quality, the size of the fog image and the samples per pixel: low = a quarter of "
                    "the picture's size (a 16th of its pixels), 16 steps, at most 4 shaft lights, for mobile and the "
                    "web; medium (default) = half the size, 32 steps, 8 shaft lights: desktop and a good phone; high "
                    "= half the size, 48 steps, 16 shaft lights. The cost grows with the steps and the lights, "
                    "never with the number of lights in the scene. Only used with volumetricFog.")
        .enum_field(
            "occlusionMode", &SceneSettings::occlusionMode, {"cpu", "gpu", "auto"},
            "Which occlusion culling the 3D cameras use (docs/BIG_WORLDS_LOD.md, \"Occlusion\"): cpu (default) = "
            "the Occluder entities are rasterised on the CPU into a small depth buffer and the meshes behind "
            "them are left out of the picture; gpu = the opaque meshes of the last frame (their depth and "
            "normal prepass) are reduced to a hierarchical depth image by a compute shader, read back without "
            "waiting, and every mesh is tested against it, so the Occluders are not needed and a mesh hides "
            "what is behind it. The depth is one frame old (a mesh that comes out from behind another can "
            "show one frame late, a camera cut draws everything for a frame) and the camera draws the "
            "prepass every frame: it costs one more pass over the opaque meshes, so use it for scenes with "
            "thousands of meshes behind buildings and hills. A camera culled this way does not use the Occluders. "
            "Where the backend has no compute shaders (GLES3, WebGL2, macOS OpenGL; render.supports "
            "occlusionGpu says no) gpu falls back to cpu with one warning and auto to cpu silently. "
            "Perspective cameras only (an orthographic one keeps the cpu culling); a camera that draws into "
            "a CameraView, a render target or a capture is not culled by the pyramid (the Occluders cull it), "
            "and a reflection probe's or realtime GI capture never is. Shadows are never culled by it.")
        .asset_field(
            "lightmaps", &SceneSettings::lightmaps, "any",
            "The scene's baked lightmap: a *.lightmap.json manifest (written by the lightmap.bake command, "
            "next to its .hdr or .exr pages) that says, per entity, which rectangle of which page lights it. The "
            "renderer loads it with the scene and reloads it when a file changes; an entity listed in it "
            "(and with MeshRenderer.receiveGI) is lit by the baked irradiance instead of the ambient "
            "light, and lights with mode baked stop lighting it. \"\" (default) = no lightmap. A missing "
            "or invalid manifest is reported (render.assets) and the scene is drawn without it. "
            "docs/rendering/RENDERING_LIGHTMAPS.md.")
        .field("wind", &SceneSettings::wind,
               "The scene's wind: the world direction it blows towards times its speed, [x, y, z] in metres per "
               "second (each component is clamped to 1000). [0, 0, 0] (default) = no wind: nothing that reads it "
               "moves differently. A 2D scene reads x and y, and counts 1 metre as 100 world units (the ratio of "
               "gravity2D to gravity3D). The things that move in it each have a multiplier of their own, "
               "`sceneWind` (default 1) on a Foliage, a SpriteFx, a ParticleEmitter, a SpringBones and a "
               "SpringBones2D (0 = that one ignores the wind); the physical sky's clouds drift by cloudWind plus the "
               "horizontal wind. Water2D does not read it; a 3D Water ocean reads it when its windSpeed or "
               "windDirection is negative. docs/OUTDOORS.md, \"Wind\".")
        .field("windGust", &SceneSettings::windGust,
               "How much the wind gusts, 0..1. 0 (default) = a steady wind. Above 0 the speed varies from place to "
               "place and over time between (1 - windGust) and (1 + windGust) times `wind`, by a smooth noise that "
               "travels along the wind (a gust crosses a field instead of everything swaying together), driven by "
               "the game clock and the position only, never the wall clock or a random number, so a replay gusts the "
               "same. The clouds drift by the steady wind (the gusts would make them jump). Needs `wind` above 0.")
        .range(0, 1)
        .field("windGustFrequency", &SceneSettings::windGustFrequency,
               "How often gusts pass a point, per second, 0..10 (default 0.25 = one every four seconds). A gust "
               "travels along the wind at 30 metres times this per second. Only used with windGust above 0.")
        .range(0, 10)
        .enum_field("fogMode", &SceneSettings::fogMode, {"exp2", "linear"},
                    "How the scene's own fog (fogColor) thickens with distance. exp2 (default) = exponential squared "
                    "by fogDensity, 0 = no fog. linear = no fog before fogStart, full fogColor from fogEnd on, a "
                    "straight ramp between them (the draw-distance fog of early 3D consoles); fogDensity is ignored "
                    "in this mode and the fog is on when fogEnd is above fogStart. The PostProcess fog, the "
                    "volumetric fog and the studio camera replace the scene's fog in either mode. The scene's fog is "
                    "applied by the mesh shaders: the sky is not fogged by it (renderer.supports retro3d).")
        .field("fogStart", &SceneSettings::fogStart,
               "Linear fog (fogMode linear): the distance from the camera in metres where the fog starts, "
               "0..100000. Ignored with fogMode exp2.")
        .range(0, 100000)
        .field("fogEnd", &SceneSettings::fogEnd,
               "Linear fog (fogMode linear): the distance in metres where the fog is complete, 0..100000. A value "
               "not above fogStart switches the linear fog off. Ignored with fogMode exp2.")
        .range(0, 100000)
        .field("retro3dVertexSnap", &SceneSettings::retro3dVertexSnap,
               "Whole-game default of MeshRenderer.vertexSnap (the retro 3D look, "
               "docs/rendering/RENDERING_RETRO3D.md): the height in "
               "pixels of the grid the vertices snap to, 0 (default) = off. 0..4096. A MeshRenderer.vertexSnap of 0 "
               "or more replaces it for that mesh.")
        .range(0, 4096)
        .field("retro3dAffine", &SceneSettings::retro3dAffine,
               "Whole-game default of MeshRenderer.affine: affine (screen-space linear) texture mapping. false "
               "(default) = perspective-correct.")
        .enum_field("retro3dFilter", &SceneSettings::retro3dFilter, {"linear", "nearest"},
                    "Whole-game default of MeshRenderer.filter: how the textures of meshes are sampled. linear "
                    "(default) = smooth, nearest = hard pixels.")
        .field("retro3dColorDepth", &SceneSettings::retro3dColorDepth,
               "Whole-game default of MeshRenderer.colorDepth: bits per colour channel the lit colour of meshes is "
               "quantised to, 1..8; 0 (default) = off. 0..8.")
        .range(0, 8)
        .field("retro3dColorDither", &SceneSettings::retro3dColorDither,
               "Whole-game default of MeshRenderer.colorDither: the 4x4 ordered dither added before the colour depth "
               "quantises. false (default) = none. Only matters where the colour depth is above 0.")
        .field("skidMarkPoints", &SceneSettings::skidMarkPoints,
               "Skid marks: points of all the vehicles' marks of the scene together; the oldest strips go first. "
               "4000 (default) is about 600 m of marks; 0 = no marks (docs/VEHICLES.md, \"Feel\").")
        .range(0, 20000)
        .enum_field(
            "softwareRays", &SceneSettings::softwareRays, {"off", "on", "high"},
            "Bounced light traced in compute shaders through distance fields of the scene, on a GPU with no ray "
            "tracing hardware: a diffuse gather that replaces the ambient light where the camera "
            "sees it, from lit points that hold the sun, the point and spot lights, emissive surfaces and one more "
            "bounce. off (default) = nothing is built and nothing changes. on = meshes that stand still in their "
            "shape and the terrain are in the traced world (import setting distanceField), one ray for each 4x4 "
            "pixels a frame; it costs GPU time every frame and about 80 MB of GPU memory at 1080p. high = one ray "
            "for each 2x2 pixels: less noise, more GPU time. Needs compute shaders (render.supports softwareRays); not "
            "used in XR "
            "eyes. docs/SOFTWARE_RAYS.md.")
        .enum_field(
            "globalIllumination", &SceneSettings::globalIllumination, {"none", "probes", "screen", "gather"},
            "Which technique brings bounced diffuse light to each pixel, in one setting. none (default) = the other "
            "fields decide (PostProcess.ssgiEnabled, softwareRays) and nothing changes. probes = no per-pixel "
            "technique: only probe volumes, RealtimeGI, lightmaps and ambient light. screen = screen-space GI "
            "(PostProcess.ssgi* numbers). gather = probes on the screen that trace the screen, then the distance "
            "fields of the scene, then the sky; where the GPU or the graphics preset cannot, screen, then probes. "
            "Other than none it replaces ssgiEnabled and softwareRays; rayTracing.gi perPixel and the path tracer "
            "still win. docs/GLOBAL_ILLUMINATION.md.");

    // M103.4: fog-of-war memory of one viewer.
    r.add<TileMemory>(
         "TileMemory",
         "The cells of a Tilemap that one viewer (the player, a scout) has already seen, for fog of war in roguelikes "
         "and "
         "tactics games. It does not draw anything and does not change the Tilemap: `tilemap.fov` with `memory` set to "
         "this "
         "entity marks the cells in sight as explored, and a script reads `runs` (or the TileMemory component of the "
         "entity) to draw the fog (docs/ai-guide/AI_GUIDE_RECIPES_WORLD.md, \"9.18.1 Fog of war\"). It saves with the "
         "scene "
         "as run lengths, so a "
         "mostly unexplored or mostly explored map is a few numbers. A memory belongs to one map size: when the "
         "Tilemap's "
         "width or height no longer match `width` and `height`, the memory counts as empty and the next write starts "
         "over.",
         "2D")
        .field(
            "width", &TileMemory::width,
            "Columns of the Tilemap this memory was written for; 0 = nothing remembered yet. Set by tilemap.fov. When "
            "it differs from the Tilemap's width the memory is stale: it reads as nothing explored.")
        .range(0, 65536)
        .field(
            "height", &TileMemory::height,
            "Rows of the Tilemap this memory was written for; 0 = nothing remembered yet. Set by tilemap.fov. When it "
            "differs from the Tilemap's height the memory is stale: it reads as nothing explored.")
        .range(0, 65536)
        .field(
            "runs", &TileMemory::runs,
            "The explored cells as run lengths over the cells in row-major order (row 0 = the TOP row): first the "
            "number of UNSEEN cells (0 when the first cell is seen), then the seen cells, then unseen, alternating. "
            "The numbers add up to width * height; a list that does not (a hand edit, a resized map) reads as nothing "
            "explored. [] = nothing explored. Example for a 4 x 2 map whose top row and the first cell of the bottom "
            "row are seen: [0, 5, 3]. Write it through tilemap.fov, not by hand.");
}

void ensure_builtin_components() {
    static std::once_flag once;
    std::call_once(once, [] {
        TypeRegistry& reg = TypeRegistry::global();
        if (!reg.find("EntityInfo")) register_builtin_components(reg);
    });
}

}  // namespace fa

namespace fa {
std::string render_target_id(const std::string& name) { return "target:" + name; }
std::string render_target_name(const std::string& id) {
    return id.rfind("target:", 0) == 0 ? id.substr(7) : std::string();
}

void camera_render_target_pixels(const Camera& c, int& width, int& height, bool* clamped) {
    const Vec2 sz = c.renderTargetSize;
    const bool ok = std::isfinite(sz.x) && std::isfinite(sz.y) && sz.x >= 1 && sz.y >= 1 &&
                    sz.x <= kMaxRenderTargetSide + 0.5f && sz.y <= kMaxRenderTargetSide + 0.5f;
    if (clamped) *clamped = !ok;
    width = std::isfinite(sz.x) ? std::clamp(int(std::lround(sz.x)), 1, kMaxRenderTargetSide) : 1024;
    height = std::isfinite(sz.y) ? std::clamp(int(std::lround(sz.y)), 1, kMaxRenderTargetSide) : 1024;
}

std::string camera_render_target_problem(const Camera& c) {
    if (c.renderTarget.empty()) return {};
    if (c.renderTarget.size() > 64)
        return "Camera.renderTarget '" + c.renderTarget.substr(0, 20) + "...' is longer than 64 characters";
    for (char ch : c.renderTarget) {
        const bool ok = (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '_' ||
                        ch == '-' || ch == '.';
        if (!ok)
            return "Camera.renderTarget '" + c.renderTarget +
                   "' has a character that is not a letter, a digit, '_', '-' or '.'";
    }
    const auto num = [](float f) {
        char b[32];
        std::snprintf(b, sizeof b, "%g", double(f));
        return std::string(b);
    };
    const Vec2 sz = c.renderTargetSize;
    const std::string shown = "[" + num(sz.x) + ", " + num(sz.y) + "]";
    if (!std::isfinite(sz.x) || !std::isfinite(sz.y))
        return "Camera.renderTargetSize " + shown + " has a value that is not a number";
    if (sz.x < 1 || sz.y < 1) return "Camera.renderTargetSize " + shown + " is smaller than 1 x 1 pixel";
    if (sz.x > kMaxRenderTargetSide || sz.y > kMaxRenderTargetSide)
        return "Camera.renderTargetSize " + shown + " is larger than " + std::to_string(kMaxRenderTargetSide) + " x " +
               std::to_string(kMaxRenderTargetSide) + " pixels";
    return {};
}

std::string camera_viewport_problem(const Rect& v) {
    constexpr float eps = 1e-4f;
    const auto num = [](float f) {
        char b[32];
        std::snprintf(b, sizeof b, "%g", double(f));
        return std::string(b);
    };
    const std::string shown = "[" + num(v.x) + ", " + num(v.y) + ", " + num(v.w) + ", " + num(v.h) + "]";
    if (!std::isfinite(v.x) || !std::isfinite(v.y) || !std::isfinite(v.w) || !std::isfinite(v.h))
        return "Camera.viewport " + shown + " has a value that is not a number";
    if (v.x < -eps || v.y < -eps || v.x > 1 + eps || v.y > 1 + eps)
        return "Camera.viewport " + shown + " starts outside the screen (x and y are 0..1)";
    if (v.w <= eps || v.h <= eps) return "Camera.viewport " + shown + " has no size (width and height must be above 0)";
    if (v.x + v.w > 1 + eps || v.y + v.h > 1 + eps)
        return "Camera.viewport " + shown +
               " reaches past the edge of the screen (x + width and y + height must be at most 1)";
    return {};
}
}  // namespace fa

namespace fa {
float gradient_ease_apply(GradientEase ease, float t) {
    t = std::clamp(t, 0.0f, 1.0f);
    // The curve is described by its "In" function; Out is its mirror image, InOut plays In for the first half and Out for the
    // second (the definitions of the script tween easings, factoria.js).
    enum class Kind { In, Out, InOut };
    float (*in)(float) = nullptr;
    Kind kind = Kind::In;
    const int v = static_cast<int>(ease);
    if (ease == GradientEase::Linear) return t;
    if (ease == GradientEase::Smoothstep) return t * t * (3.0f - 2.0f * t);
    const int family = (v - static_cast<int>(GradientEase::QuadIn)) / 3;
    kind = static_cast<Kind>((v - static_cast<int>(GradientEase::QuadIn)) % 3);
    switch (family) {
        case 0: in = [](float x) { return x * x; }; break;
        case 1: in = [](float x) { return x * x * x; }; break;
        case 2:
            in = [](float x) {
                float q = x * x;
                return q * q;
            };
            break;
        case 3:
            in = [](float x) {
                float q = x * x;
                return q * q * x;
            };
            break;
        case 4: in = [](float x) { return 1.0f - det::cos(x * 1.57079632679f); }; break;
        case 5: in = [](float x) { return x <= 0.0f ? 0.0f : det::pow(2.0f, 10.0f * x - 10.0f); }; break;
        case 6: in = [](float x) { return 1.0f - std::sqrt(std::max(0.0f, 1.0f - x * x)); }; break;
        default: return t;
    }
    switch (kind) {
        case Kind::In: return in(t);
        case Kind::Out: return 1.0f - in(1.0f - t);
        case Kind::InOut: return t < 0.5f ? in(2.0f * t) * 0.5f : 1.0f - in(2.0f - 2.0f * t) * 0.5f;
    }
    return t;
}
}  // namespace fa
