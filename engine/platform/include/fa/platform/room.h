// The player's real room as a device reports it (docs/design/XR.md, "The room"): flat pieces (floor, walls, a table)
// and triangle meshes, each with an id that stays while the device follows the same thing. A headset fills it, a phone's
// camera can, and `xr.simulate {room}` writes it by hand.
//
// Space: the tracking origin's (metres, +Y up, -Z forward). A piece's local +Y is the normal of its surface and its
// polygon lies in the local XZ plane, so a floor is not rotated and a wall is turned 90 degrees about X.
//
// Nothing about a room leaves the process by itself: no id, size or point of it goes into a log, a report or a message.
#pragma once

#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::real_room {

enum class Label : u8 {
    Unknown,
    Floor,
    Ceiling,
    Wall,
    Table,
    Seat,
    Bed,
    Storage,
    Door,
    Window,
    Screen,
    Lamp,
    Plant,
    Art,
    Mesh,  // the triangles of the room as scanned, of no one thing
    Count
};
std::string_view to_string(Label label);  // "floor", "wall", ... ; "unknown" out of range
bool label_from_string(std::string_view text, Label& out);
std::vector<std::string> label_names();

// What a room may hold, whatever a device or a file says: more is left out.
inline constexpr std::size_t kMaxPieces = 256;
inline constexpr std::size_t kMaxPolygonPoints = 256;   // more: the piece keeps its rectangle
inline constexpr std::size_t kMaxMeshVertices = 65535;  // more: the piece keeps no mesh
inline constexpr std::size_t kMaxMeshTriangles = 131072;
inline constexpr std::size_t kMaxRoomVertices = 262144;  // of all its meshes together
inline constexpr std::size_t kMaxIdLength = 64;
inline constexpr float kMaxDistance = 1000.0f;  // of a position or a vertex from the origin, per axis
inline constexpr float kMaxExtent = 200.0f;     // of a side of a piece

struct Piece {
    std::string id;  // 1..64 of letters, digits, '_', '-', '.', ':'
    Label label = Label::Unknown;
    Vec3 position{};  // the middle of its surface
    Quat orientation{};
    Vec3 size{};                 // x width, z depth of the surface; y how far the thing goes below it (0: not known)
    std::vector<Vec2> polygon;   // the surface's outline in local XZ, around the position
    std::vector<Vec3> vertices;  // a mesh, in the same local space; empty for a flat piece
    std::vector<u32> indices;    // three per triangle, counter-clockwise seen from the front
    u32 version = 1;             // counts the changes of this piece
    bool mesh() const { return !indices.empty(); }
};
using PiecePtr = std::shared_ptr<const Piece>;

// How large the piece is in its local space. A scanned mesh has no outline: its extents around the position.
Vec3 extents(const Piece& piece);

struct Room {
    std::vector<PiecePtr> pieces;  // by id, no two alike
    const Piece* find(std::string_view id) const;
};
// Null: nothing is known of the room. An empty Room: the device looked and there is nothing.
using RoomPtr = std::shared_ptr<const Room>;

// What a device reports, made safe: pieces with a bad id, a number that is not finite or no size are left out, long
// lists are cut to the limits above, numbers are rounded to a millimetre and the ids put in order.
std::vector<Piece> sanitize(std::vector<Piece> pieces);

// The room after a device reports `next` (sanitized here). A piece that moved or grew less than a centimetre or a
// degree stays as it was, so tracking noise changes nothing; `previous` itself comes back when nothing changed.
RoomPtr update(const RoomPtr& previous, std::vector<Piece> next);

// One piece as JSON: {"id", "label", "position", "rotation" (degrees, omitted when none), "size", "polygon",
// "mesh": {"vertices": [x,y,z, ...], "indices"}}.
Json to_json(const Piece& piece);
Json to_json(const Room& room);  // {"pieces": [...]}

// The pieces of a list written by hand or recorded. `pointer` is where the list is, for the errors.
Result<std::vector<Piece>> pieces_from_json(const Json& list, const std::string& pointer);

// What turns `previous` into `next`: {"set": [pieces added or changed], "removed": [ids]}; {"gone": true} when `next`
// is unknown. Empty object: the same.
Json delta_to_json(const RoomPtr& previous, const RoomPtr& next);
Result<RoomPtr> apply_delta(const RoomPtr& previous, const Json& delta, const std::string& pointer);

// Rooms made by hand, to try a game with no headset: "livingRoom", "office", "hall".
std::vector<std::string> preset_names();
RoomPtr preset(std::string_view name);  // null for a name that is none of them

// What happened to one piece between two rooms.
struct Change {
    enum class Kind : u8 { Added, Changed, Removed };
    Kind kind = Kind::Added;
    std::string id;
    Label label = Label::Unknown;
};
std::vector<Change> changes(const RoomPtr& previous, const RoomPtr& next);

}  // namespace fa::real_room
