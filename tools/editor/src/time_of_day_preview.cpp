#include "time_of_day_preview.h"

#include <cmath>

namespace fa::editor {

Entity TimeOfDayPreview::driver(const World& world) {
    const TypeInfo* type = &World::type_of<TimeOfDay>();
    if (world.count(type) == 0) return kNullEntity;
    for (Entity e : world.entities_with(type)) {
        if (!world.alive(e) || world.pending_destroy(e) || !world.active_in_hierarchy(e)) continue;
        if (world.get<TimeOfDay>(e)) return e;
    }
    return kNullEntity;
}

void TimeOfDayPreview::save_body(const World& world, Entity e, Body& out) {
    out = Body{};
    if (e.is_null() || !world.alive(e)) return;
    const Light* l = world.get<Light>(e);
    const Transform* t = world.get<Transform>(e);
    if (!l) return;
    out.entity = e;
    out.has = true;
    out.light = *l;
    if (t) out.rotation = t->rotation;
}

void TimeOfDayPreview::restore_body(World& world, const Body& b) {
    if (!b.has || !world.alive(b.entity)) return;
    if (Light* l = world.get<Light>(b.entity)) *l = b.light;
    if (Transform* t = world.get<Transform>(b.entity)) t->rotation = b.rotation;
}

bool TimeOfDayPreview::pose(World& world, double hour, std::string* error) {
    if (posed_ && generation_ != world.scene_generation())
        posed_ = false;  // the world was replaced: nothing of it is saved
    const Entity drv = driver(world);
    if (drv.is_null()) {
        if (error) *error = "The scene has no active TimeOfDay to preview: add the component to an entity first.";
        return false;
    }
    if (posed_ && drv != entity_) unpose(world);
    TimeOfDay* tod = world.get<TimeOfDay>(drv);
    if (!tod) return false;
    if (!posed_) {
        entity_ = drv;
        generation_ = world.scene_generation();
        tod_ = *tod;
        settings_ = world.settings();
        save_body(world, tod->sun, sun_);
        save_body(world, tod->moon, moon_);
        posed_ = true;
    }
    hour = std::isfinite(hour) ? hour : 12.0;
    hour -= 24.0 * std::floor(hour / 24.0);
    if (!(hour >= 0.0 && hour < 24.0)) hour = 0.0;
    hour_ = hour;
    tod->time = float(hour);
    update_time_of_day(world, 0.0f);  // a step of 0: the clock does not move and no hour event is sent
    return true;
}

void TimeOfDayPreview::unpose(World& world) {
    if (!posed_) return;
    posed_ = false;
    if (generation_ != world.scene_generation() || !world.alive(entity_)) return;
    if (TimeOfDay* tod = world.get<TimeOfDay>(entity_)) *tod = tod_;
    world.settings() = settings_;
    restore_body(world, sun_);
    restore_body(world, moon_);
    tod_ = TimeOfDay{};
    settings_ = SceneSettings{};
    sun_ = moon_ = Body{};
}

}  // namespace fa::editor
