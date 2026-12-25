// The real room of a headset on its way to the game (docs/design/XR.md, "The room"): what xr.simulate writes of it,
// and the pieces of the frame, recentred, given to fa::Input.
#include <algorithm>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/input.h"
#include "xr_play.h"

namespace fa {

namespace {

[[noreturn]] void refuse_room(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", "xr.simulate: " + message, hint);
}

std::vector<real_room::Piece> read_pieces(const Json& list, const std::string& pointer) {
    Result<std::vector<real_room::Piece>> pieces = real_room::pieces_from_json(list, pointer);
    if (!pieces) refuse_room(pieces.error().message, pieces.error().hint);
    return std::move(pieces).value();
}

// A preset, "none", or a .json file of the project: {"pieces": [...]}.
real_room::RoomPtr named_room(const std::string& name) {
    if (name == "none") return nullptr;
    if (real_room::RoomPtr made = real_room::preset(name)) return made;
    std::vector<std::string> names = real_room::preset_names();
    names.push_back("none");
    if (!name.ends_with(".json"))
        refuse_room("there is no room '" + name.substr(0, 60) + "'",
                    did_you_mean(name, names) +
                        " Or the path of a .json file of the project with {\"pieces\": [...]}.");
    const Result<std::string> text = fs::read_text(name);
    if (!text) refuse_room("'room': " + text.error().message, "The path is from the project's folder.");
    const Result<Json> file = parse_json(text.value(), name);
    if (!file) refuse_room(file.error().message, file.error().hint);
    if (!file->is_object() || !file->contains("pieces"))
        refuse_room(name.substr(0, 200) + " must be {\"pieces\": [...]}",
                    "See docs/XR_MIXED_REALITY.md, \"The room\".");
    return real_room::update(nullptr, read_pieces((*file)["pieces"], name.substr(0, 200) + "#/pieces"));
}

}  // namespace

real_room::RoomPtr xr_simulated_room(const Json& value, const real_room::RoomPtr& current) {
    if (value.is_null()) return nullptr;
    if (value.is_string()) return named_room(value.get<std::string>());
    const bool whole = value.contains("pieces"), edit = value.contains("set") || value.contains("remove");
    if (!whole && !edit) return current;  // only the size of the play area
    if (whole && edit)
        refuse_room("'room.pieces' is the whole room, 'set' and 'remove' change it", "Give one of the two.");
    if (whole) return real_room::update(current, read_pieces(value["pieces"], "/room/pieces"));

    std::vector<real_room::Piece> next;
    if (current)
        for (const real_room::PiecePtr& p : current->pieces) next.push_back(*p);
    if (auto it = value.find("remove"); it != value.end()) {
        if (!it->is_array()) refuse_room("/room/remove must be a list of ids", R"({"remove": ["table"]})");
        for (const Json& id : *it) {
            const std::string wanted = id.is_string() ? id.get<std::string>() : id.dump().substr(0, 40);
            if (std::erase_if(next, [&](const real_room::Piece& p) { return p.id == wanted; }) == 0) {
                std::vector<std::string> ids;
                for (const real_room::Piece& p : next) ids.push_back(p.id);
                refuse_room("/room/remove: the room has no piece '" + wanted.substr(0, 60) + "'",
                            did_you_mean(wanted, ids));
            }
        }
    }
    if (auto it = value.find("set"); it != value.end()) {
        for (real_room::Piece& p : read_pieces(*it, "/room/set")) {
            std::erase_if(next, [&](const real_room::Piece& before) { return before.id == p.id; });
            next.push_back(std::move(p));
        }
        if (next.size() > real_room::kMaxPieces)
            refuse_room("/room/set: the room would have more than 256 pieces", "Remove some first.");
    }
    return real_room::update(current, std::move(next));
}

void XrPlay::feed_room(Input& input, xr::SessionState state) {
    if (state == xr::SessionState::Off || state == xr::SessionState::Lost || state == xr::SessionState::Error) return;
    const real_room::RoomPtr source = source_room();
    if (source != roomSource_ || roomRecentred_ != recentred_) {
        roomSource_ = source;
        roomRecentred_ = recentred_;
        if (!source || (heading_ == 0 && centre_.x == 0 && centre_.z == 0)) {
            roomShown_ = source;
        } else {
            const Quat back = Quat::from_euler_deg({0, -heading_, 0});
            std::vector<real_room::Piece> moved;
            moved.reserve(source->pieces.size());
            for (const real_room::PiecePtr& p : source->pieces) {
                moved.push_back(*p);
                moved.back().position = back.rotate(p->position - centre_);
                moved.back().orientation = normalize(back * p->orientation);
            }
            roomShown_ = real_room::update(roomShown_, std::move(moved));
        }
    }
    input.on_xr_room(roomShown_);
}

}  // namespace fa
