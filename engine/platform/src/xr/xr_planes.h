// The player's room as an OpenXR runtime reports it through XR_EXT_plane_detection (docs/design/XR.md, "The room"):
// a detector, asked about once a second while the game wants the room, and answered some frames later.
#pragma once

#include <string>
#include <vector>

#include "fa/platform/openxr.h"
#include "fa/platform/room.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

void add_plane_extensions(std::vector<std::string>& extensions);

class SessionPlanes {
public:
    // The session exists: whether this headset can find planes.
    void create(const Runtime& rt, openxr::XrSystemId system);
    // Whether the game wants the room. Nothing is created, and the player is asked nothing, before it does.
    void want(bool on) { wanted_ = on; }
    // Once per frame of a running session; `base` is the space the pieces are told in.
    void update(const Runtime& rt, openxr::XrSession session, openxr::XrSpace base, openxr::XrTime time);
    // Null until the first answer, and while nobody wants it.
    const real_room::RoomPtr& room() const { return room_; }
    bool supported() const { return supported_; }
    bool refused() const { return refused_; }  // the player, or the system, said no
    void destroy(const Runtime& rt);           // before xrDestroySession

private:
    void read(const Runtime& rt, openxr::XrSpace base, openxr::XrTime time);

    openxr::PFN_xrCreatePlaneDetectorEXT create_ = nullptr;
    openxr::PFN_xrDestroyPlaneDetectorEXT destroy_ = nullptr;
    openxr::PFN_xrBeginPlaneDetectionEXT begin_ = nullptr;
    openxr::PFN_xrGetPlaneDetectionStateEXT stateOf_ = nullptr;
    openxr::PFN_xrGetPlaneDetectionsEXT detections_ = nullptr;
    openxr::PFN_xrGetPlanePolygonBufferEXT polygon_ = nullptr;
    openxr::XrPlaneDetectorEXT detector_{};
    openxr::XrTime nextAt_ = 0;
    bool supported_ = false, wanted_ = false, pending_ = false, refused_ = false;
    real_room::RoomPtr room_;
};

}  // namespace fa::xr
