// Anchors as an OpenXR runtime keeps them through XR_FB_spatial_entity, its storage and its query (docs/design/XR.md,
// "Anchors"): every step of them answers later, with an event.
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "fa/platform/anchors.h"
#include "fa/platform/openxr.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

void add_anchor_extensions(std::vector<std::string>& extensions);

class SessionAnchors {
public:
    // The session exists: whether this headset keeps anchors. Nothing is asked of it until the game asks for one.
    void create(const Runtime& rt, openxr::XrSystemId system, bool wanted);
    // Kept until the next frame. False: this headset keeps none.
    bool request(const anchors::Request& request);
    // Once per frame of a running session; `base` is the space the anchors are told in.
    void update(const Runtime& rt, openxr::XrSession session, openxr::XrSpace base, openxr::XrTime time);
    // An event of the runtime; one of no interest here is left alone.
    void handle(const Runtime& rt, openxr::XrSession session, const openxr::XrEventDataBuffer& buffer);
    anchors::SetPtr set() const { return book_.set(); }
    bool supported() const { return supported_; }
    void destroy(const Runtime& rt);  // before xrDestroySession

private:
    struct Entry {
        std::string name;
        openxr::XrSpace space{};  // null until the runtime gives it
        std::string uuid;         // of the space, 32 hex digits
        bool locatable = false;
        std::uint32_t serial = 0;  // tells a late answer for an anchor that was replaced since
    };
    enum class Step : std::uint8_t { Create, Load, Locatable, Storable, Save, Forget, Erase };
    struct Flight {
        Step step = Step::Create;
        std::string name;
        std::uint32_t serial = 0;
        std::string id;           // Load and Forget: what is looked for; Storable and Save: what was saved before
        openxr::XrSpace space{};  // Erase: destroyed when it is done
        bool found = false;       // Load
    };

    void ask(const Runtime& rt, openxr::XrSession session, openxr::XrSpace base, openxr::XrTime time,
             const anchors::Request& request);
    void query(const Runtime& rt, openxr::XrSession session, Flight flight);
    void results(const Runtime& rt, openxr::XrSession session, openxr::XrAsyncRequestIdFB request);
    void save(const Runtime& rt, openxr::XrSession session, const Entry& entry, std::string before);
    // Owns `space` from here: makes it storable if it is not, erases what is kept of it and destroys it.
    void erase(const Runtime& rt, openxr::XrSession session, openxr::XrSpace space);
    void erase_now(const Runtime& rt, openxr::XrSession session, openxr::XrSpace space);
    // True when the component is on now; else it was asked for (`then` follows) or the anchor failed.
    bool enable(const Runtime& rt, Entry& entry, openxr::XrSpaceComponentTypeFB component, Flight then);
    void drop(const Runtime& rt, const std::string& name);  // its space goes; what is saved stays
    Entry* current(const std::string& name, std::uint32_t serial);
    Entry* entry_of(const std::string& name);
    void say(const std::string& name, const std::string& error, bool failed);
    void not_found(const std::string& name);

    openxr::PFN_xrCreateSpatialAnchorFB createAnchor_ = nullptr;
    openxr::PFN_xrGetSpaceComponentStatusFB status_ = nullptr;
    openxr::PFN_xrSetSpaceComponentStatusFB setStatus_ = nullptr;
    openxr::PFN_xrSaveSpaceFB save_ = nullptr;
    openxr::PFN_xrEraseSpaceFB erase_ = nullptr;
    openxr::PFN_xrQuerySpacesFB query_ = nullptr;
    openxr::PFN_xrRetrieveSpaceQueryResultsFB retrieve_ = nullptr;
    bool supported_ = false;
    std::uint32_t serial_ = 0;
    std::vector<Entry> entries_;
    std::map<openxr::XrAsyncRequestIdFB, Flight> flights_;
    std::vector<anchors::Request> asks_;
    std::vector<openxr::XrSpace> erasing_;  // to be erased once they are storable
    anchors::Book book_;
};

}  // namespace fa::xr
