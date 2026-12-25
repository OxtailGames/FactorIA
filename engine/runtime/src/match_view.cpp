// What a step of a match that runs on every machine sees of the screen: the same on all of them, whatever each draws into
// (docs/design/NETWORK_MATCH.md, "One screen for every machine").
#include <algorithm>
#include <cmath>

#include "engine_impl.h"
#include "fa/platform/input_state.h"
#include "fa/runtime/localization.h"
#include "fa/scene/localize.h"
#include "fa/scene/ui_rect.h"

namespace fa {

namespace {

bool is_screen_widget(const World& w, Entity e) { return w.alive(e) && ui_kind(w, e) != UiKind::None; }

}  // namespace

void Engine::Impl::enter_match_view() {
    if (matchViewDepth++ > 0) return;
    scripts.set_in_match_step(true);
    LocalScreen& local = localScreen;
    local = LocalScreen{};
    local.safe = world.safe_insets();
    local.textScale = self->text_scale();
    local.uiScale = self->ui_scale();
    world.set_safe_insets({});
    self->put_scales(1.0f, project.uiScale);
    if (i18n.enabled() && i18n.language() != i18n.default_language()) {
        local.language = i18n.language();
        (void)i18n.set_language(i18n.default_language());
        world.set_rtl(i18n.rtl());
        world.set_language(i18n.language());
        localize_world(world, i18n);
    }
    if (!matchText) {
        matchText = std::make_unique<TextMeasurer>();
        matchText->set_rich_text_style(richStyle);
        matchText->set_fallback_fonts(project.localization.fallback_fonts_for(i18n.language()));
    }
    matchText->set_ui_scale(project.uiScale);
    ui.layout(world, design_size(), measure());
    ui.sync_touch_controls(world, input, design_size());
}

void Engine::Impl::leave_match_view() {
    if (--matchViewDepth > 0) return;
    const LocalScreen& local = localScreen;
    // What a step set on purpose (a settings button every machine saw pressed) stays.
    if (world.safe_insets().zero()) world.set_safe_insets(local.safe);
    self->put_scales(local.textSet ? self->text_scale() : local.textScale,
                     local.uiSet ? self->ui_scale() : local.uiScale);
    if (!local.language.empty() && i18n.language() == i18n.default_language()) {
        if (!local.languageSet)
            (void)i18n.set_language(local.language);
        else
            apply_fallback_fonts();
        apply_localization();
    }
    scripts.set_in_match_step(false);
}

// The window draws its own layout (its size, safe area, text size and language), the steps another one: a press on a button
// drawn here must be a press on that button there. The rest of the screen is the middle of it.
void Engine::Impl::to_match_space(InputState& state, std::map<int, Entity>& grabs) {
    const Vec2 drawn = design_size();
    const Vec2 base{static_cast<float>(project.width), static_cast<float>(project.height)};
    if (drawn == base && world.safe_insets().zero() && self->text_scale() == 1.0f &&
        self->ui_scale() == project.uiScale && (!i18n.enabled() || i18n.language() == i18n.default_language())) {
        grabs.clear();
        return;
    }
    constexpr float kUnits = InputState::kUnits;
    struct Pointer {
        int key;
        bool pressed, up;
        std::int32_t *x, *y;
        Entity widget{};
        Rect drawnRect{};
    };
    std::vector<Pointer> pointers;
    pointers.push_back({0, state.mousePressed != 0, state.mouse == 0 && state.mouseReleased != 0, &state.x, &state.y});
    for (InputState::Finger& f : state.fingers)
        pointers.push_back({1 + static_cast<int>(f.id), f.pressed, false, &f.x, &f.y});

    // The layout on this window's screen (a list keeps where it was scrolled: its end can differ here).
    std::vector<std::pair<Entity, float>> scrolls;
    world.each<ScrollList>([&](Entity e, ScrollList& s) { scrolls.emplace_back(e, s.scroll); });
    ui.layout(world, drawn, measure(), false);
    for (Pointer& p : pointers) {
        const Vec2 at{static_cast<float>(*p.x) / kUnits, static_cast<float>(*p.y) / kUnits};
        const auto grabbed = grabs.find(p.key);
        p.widget = grabbed != grabs.end() && !p.pressed ? grabbed->second : ui.widget_at(world, drawn, at, measure());
        if (!is_screen_widget(world, p.widget)) p.widget = kNullEntity;
        if (p.widget != kNullEntity)
            if (const std::optional<Rect> r = ui_screen_rect(world, p.widget, drawn, measure())) p.drawnRect = *r;
    }
    for (const auto& [e, scroll] : scrolls)
        if (ScrollList* s = world.get<ScrollList>(e)) s->scroll = scroll;

    {
        const MatchView view(*this);
        for (Pointer& p : pointers) {
            Vec2 at{static_cast<float>(*p.x) / kUnits, static_cast<float>(*p.y) / kUnits};
            std::optional<Rect> there;
            if (p.widget != kNullEntity && p.drawnRect.w > 0 && p.drawnRect.h > 0)
                there = ui_screen_rect(world, p.widget, base, measure());
            if (there) {
                at.x = there->x + (at.x - p.drawnRect.x) * there->w / p.drawnRect.w;
                at.y = there->y + (at.y - p.drawnRect.y) * there->h / p.drawnRect.h;
            } else {
                at = at - (drawn - base) * 0.5f;
            }
            const auto units = [](float v) {
                constexpr float limit = static_cast<float>(InputState::kMaxPointer);
                return static_cast<std::int32_t>(std::lround(std::clamp(v * kUnits, -limit, limit)));
            };
            *p.x = units(at.x);
            *p.y = units(at.y);
        }
    }
    // A press keeps to what it began on until it is let go (a slider dragged out of its rectangle).
    std::map<int, Entity> held;
    for (const Pointer& p : pointers) {
        const bool down = p.key == 0 ? state.mouse != 0 : true;
        if (down && !p.up) held[p.key] = p.widget;
    }
    grabs = std::move(held);
}

}  // namespace fa
