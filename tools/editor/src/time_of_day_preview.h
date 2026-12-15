// The editor's time-of-day preview (the "Time of day" section of the Scene settings panel, and the commands
// editor.timeofday.preview / editor.timeofday.stop): it poses the sun, the moon, the sky, the ambient light, the fog and the 2D tint
// of the world at an hour the user picks, WITHOUT changing the scene. It runs the game's own system (update_time_of_day with a step of
// 0, so no hour event is sent) and keeps a copy of every authored value it may write, so unpose() puts them back bit for bit: the
// TimeOfDay component (with the base and the runtime state of the system), the SceneSettings and the Light and the rotation of the sun and
// moon entities. The pose never marks the scene changed: the editor unposes before a save, a scene edit, Play and when the section closes
// (the same places as the Timeline panel's pose). No ImGui here, so the tests run it on a bare World.
#pragma once

#include <cstdint>
#include <string>

#include "fa/scene/components.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/world.h"

namespace fa::editor {

class TimeOfDayPreview {
public:
    // The entity of the TimeOfDay that drives the world (the first active one), or kNullEntity when there is none.
    static Entity driver(const World& world);

    // Poses the world at `hour` (0..24, wrapped). The first call keeps the rest values. False, with the reason in `*error`, when the
    // world has no active TimeOfDay (nothing was changed).
    bool pose(World& world, double hour, std::string* error = nullptr);
    // Puts the rest values back. Does nothing when nothing is posed, and only forgets them when the world was replaced since the pose.
    void unpose(World& world);

    bool posed() const { return posed_; }
    double hour() const { return hour_; }
    Entity entity() const { return entity_; }

private:
    struct Body {
        Entity entity = kNullEntity;
        bool has = false;
        Light light;
        Vec3 rotation;
    };
    static void save_body(const World& world, Entity e, Body& out);
    static void restore_body(World& world, const Body& b);

    bool posed_ = false;
    double hour_ = 12.0;
    std::uint64_t generation_ = 0;
    Entity entity_ = kNullEntity;
    TimeOfDay tod_;
    SceneSettings settings_;
    Body sun_, moon_;
};

}  // namespace fa::editor
