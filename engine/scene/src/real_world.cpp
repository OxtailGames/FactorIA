#include "fa/scene/real_world.h"

#include "fa/core/reflect.h"

namespace fa {

void register_real_world_components(TypeRegistry& r) {
    r.add<RealSurface>(
         "RealSurface",
         "Shows the real world where this entity's mesh is, for a headset that can see through (or xr.simulate): the "
         "mesh of its MeshRenderer is used as a shape only, its material is not seen. What is in front of it is drawn "
         "as usual and what is behind it is hidden, so it is a window out of a virtual room (show hole), or stands for "
         "a "
         "real table that hides what goes under it. show shadows lets the real floor through and darkens it where the "
         "scene's directional light is blocked. While nothing can see through, the mesh draws as usual. Set "
         "MeshRenderer.castShadows false on a surface that stands for a real one. docs/XR_MIXED_REALITY.md.",
         "XR")
        .enum_field("show", &RealSurface::show, {"hole", "shadows"},
                    "hole: the real world, as it is. shadows: the real world, darkened where virtual things cast a "
                    "shadow on this surface (needs a directional light with castShadows).")
        .field("shadowStrength", &RealSurface::shadowStrength,
               "show shadows: how dark a full shadow makes the real world, 0 (nothing) to 1 (black).")
        .range(0, 1)
        .field("onlyInPassthrough", &RealSurface::onlyInPassthrough,
               "Drawn only while the XROrigin's background is the real world (passthrough) and something can see "
               "through; at any other time the mesh is not drawn at all. The surfaces of a RealRoom have it on.");

    r.add<RealRoom>(
         "RealRoom",
         "On the XROrigin: makes an entity under the origin for every piece of the player's real room (floor, walls, "
         "table, ...; a headset that knows the room, or xr.simulate {room}), moves it when the device corrects itself "
         "and destroys it when the piece is gone. Scripts hear roomAdded, roomChanged and roomRemoved. The entities "
         "are "
         "not saved with the scene. docs/XR_MIXED_REALITY.md, \"The room\".",
         "XR")
        .field("enabled", &RealRoom::enabled, "false: no entities of the room (those there are destroyed).")
        .field(
            "prefabs", &RealRoom::prefabs,
            "The prefab to make for a piece, by its label: {\"table\": \"prefabs/table.prefab.json\", \"*\": "
            "\"...\"}. Labels: unknown, floor, ceiling, wall, table, seat, bed, storage, door, window, screen, lamp, "
            "plant, art, mesh; \"*\" is every label not named. A label with no prefab gets the engine's entity "
            "(colliders, occluders below). The prefab's root takes the piece's position and rotation; it can read the "
            "size in its RealPiece.")
        .elements("string")
        .field("colliders", &RealRoom::colliders, "The engine's entities have a static Collider3D.")
        .field(
            "occluders", &RealRoom::occluders,
            "The engine's entities hide what is behind them when the background is the real world (a RealSurface: the "
            "floor, tables and seats also take shadows).")
        .field("navigation", &RealRoom::navigation,
               "Keeps a NavMesh3D under the origin that covers the room, baked from the static colliders.");

    r.add<RealPiece>(
         "RealPiece",
         "Written by the engine on the entity of one piece of the player's room (RealRoom): read it, do not "
         "set it.",
         "XR")
        .field("piece", &RealPiece::piece, "The piece's id: the same while the device follows the same thing.")
        .read_only()
        .field("label", &RealPiece::label, "What it is: floor, wall, table, ... (RealRoom.prefabs lists them).")
        .read_only()
        .field("size", &RealPiece::size,
               "Metres: x width and z depth of the surface, y how far the thing goes below it (0: not known).")
        .read_only()
        .field("polygon", &RealPiece::polygon,
               "The outline of the surface, [[x, z], ...] in the entity's local space; empty for a scanned mesh.")
        .elements("vec2")
        .read_only()
        .field("version", &RealPiece::version, "Grows each time the device changes the piece.")
        .read_only()
        .field("made", &RealPiece::made,
               "What RealRoom asked for when the entity was made: the prefab's path, or \"default\" followed by "
               "+colliders and +occluders.")
        .read_only();

    r.add<RealAnchor>(
         "RealAnchor",
         "Puts the entity where an anchor is (game.xr.anchors.create or load): it takes the anchor's position and "
         "rotation while the headset tracks it, so it stays on the same spot of the real room when the headset "
         "corrects itself, and keeps its last pose while it does not. docs/XR_MIXED_REALITY.md, \"Anchors\".",
         "XR")
        .field("anchor", &RealAnchor::anchor, "The anchor's name, as given to game.xr.anchors.")
        .field("state", &RealAnchor::state,
               "Written by the engine: none (no anchor of that name), pending, tracked, lost, notFound or failed.")
        .read_only();
}

}  // namespace fa
