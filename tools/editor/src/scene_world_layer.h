// What the scene draws of the whole world (the outlines of every collider and soft body), kept from frame to frame: the
// shapes are read from the world again only when it changed, and put on the screen again only when the camera or the
// picture did. A still scene costs neither, and an orbit around a huge world costs what is in sight. Data only.
#pragma once
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/camera_geometry.h"
#include "fa/toolui/canvas.h"

namespace fa {
class Physics;
class World;
}  // namespace fa

namespace fa::editor {

// World points on the editor's screen (design points), for one camera of one frame. What a point behind the camera
// gives is as meaningless here as in the renderer's own projection.
struct SceneProjector {
    Mat4 viewProj{};  // CameraGeometry::queryViewProj
    Vec2 center{};    // where the clip space's (0, 0) lands
    Vec2 half{};      // the design points of one unit of it; y goes up there and down here
    bool operator==(const SceneProjector& o) const;
    Vec2 at(Vec3 p) const;
};

class SceneWorldLayer {
public:
    // The most lines one frame draws, and what a circle counts as: a cap on work, the same on every machine.
    static constexpr std::size_t kMaxSegments = 30000;
    static constexpr std::size_t kSegmentsPerCircle = 16;

    // Reads the shapes again if what they are made of changed. `physics`: while the game runs, what says the outline of
    // a soft body (then everything is read again at every call: the simulation moves things and says nothing). `dragged`:
    // the entities a gizmo drag writes; while it lasts only they, what hangs from them and what rides a bone are read.
    void update(World& world, const Physics* physics, std::span<const Entity> dragged);
    // The lines on the screen for this camera, in the pixels of a node at `origin` (design points) with `scale` pixels
    // each. Only shapes that can show between `clipMin` and `clipMax` are worked out.
    const std::shared_ptr<const toolui::Canvas>& picture(const SceneProjector& camera, Vec2 origin, float scale,
                                                         Vec2 clipMin, Vec2 clipMax);
    // Shapes in sight that the cap left out of the last picture.
    bool left_out() const { return leftOut_; }
    std::size_t segments() const { return segments_; }  // of the last picture, a circle counted as above
    void clear();                                       // forgets what it read (the layer is hidden, another project)

    // Counted for the tests: whole reads of the world, reads of what a drag moves, and pictures worked out.
    int reads() const { return reads_; }
    int refreshes() const { return refreshes_; }
    int pictures() const { return pictures_; }

private:
    enum class Shape : std::uint8_t { Loop, Circle };  // Circle: two points, the centre and one of the rim
    struct Item {
        Vec3 centre;  // of a sphere that holds it
        float radius = 0.0f;
        std::uint32_t first = 0, count = 0;  // in points_
        Shape shape = Shape::Loop;
        bool trigger = false;
        bool shown = false;  // active in the hierarchy
    };
    struct Seen {  // of the world at a read
        std::uint64_t generation = 0, list = 0, revision = 0, hierarchy = 0;
        std::size_t count = 0;
        bool same_entities(const Seen& o) const {
            return generation == o.generation && list == o.list && count == o.count;
        }
        bool operator==(const Seen&) const = default;
    };

    void read_all(World& world, const Physics* physics);
    void read_collider(const World& world, Entity e, Item& item);
    void put_outline(const std::vector<Vec2>& outline, float z, Item& item);
    void bound(Item& item) const;
    bool refresh(World& world, Entity e, int depth);

    std::vector<Item> items_;
    std::vector<Vec3> points_;
    // By entity index: the item + 1 of its collider and of its soft body, 0 = none.
    std::vector<std::uint32_t> colliderOf_, softOf_;
    std::vector<Entity> attached_;  // what rides a bone (BoneAttachment)
    std::vector<Vec2> scratch_;
    Seen read_, refreshed_;
    bool valid_ = false;
    std::uint64_t version_ = 0;  // of items_ and points_

    std::shared_ptr<toolui::Canvas> canvas_ = std::make_shared<toolui::Canvas>();
    std::shared_ptr<const toolui::Canvas> shown_ = canvas_;
    SceneProjector camera_;
    Vec2 origin_, clipMin_, clipMax_;
    float scale_ = 0.0f;
    std::uint64_t drawn_ = 0;  // the version the canvas shows
    std::vector<Vec2> triggerEnds_;
    bool leftOut_ = false;
    std::size_t segments_ = 0;
    int reads_ = 0, refreshes_ = 0, pictures_ = 0;
};

}  // namespace fa::editor
