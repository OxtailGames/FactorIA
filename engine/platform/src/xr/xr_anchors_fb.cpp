#include "xr/xr_anchors_fb.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <utility>

#include "fa/core/log.h"

namespace fa::xr {

using namespace fa::openxr;

namespace {

constexpr std::size_t kMaxFlights = 256;
constexpr XrDuration kPatience = 10'000'000'000;  // how long the runtime may take to find or switch on an anchor
constexpr float kMaxDistance = 1000.0f;
constexpr const char* kDigits = "0123456789abcdef";

std::string hex(const XrUuidEXT& uuid) {
    std::string out;
    for (const std::uint8_t byte : uuid.data) {
        out.push_back(kDigits[byte >> 4]);
        out.push_back(kDigits[byte & 15]);
    }
    return out;
}

bool from_hex(const std::string& text, XrUuidEXT& out) {
    if (text.size() != 2 * XR_UUID_SIZE) return false;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char* digit = text[i] != '\0' ? std::strchr(kDigits, text[i]) : nullptr;
        if (!digit) return false;
        const auto value = static_cast<std::uint8_t>(digit - kDigits);
        std::uint8_t& byte = out.data[i / 2];
        byte = static_cast<std::uint8_t>(i % 2 == 0 ? value << 4 : byte | value);
    }
    return true;
}

float rounded(float v) { return std::round(v * 1e4f) / 1e4f; }

template <class T>
T event_of(const XrEventDataBuffer& buffer) {
    T event{};
    std::memcpy(&event, &buffer, sizeof(event));  // the buffer holds another structure's bytes
    return event;
}

}  // namespace

void add_anchor_extensions(std::vector<std::string>& extensions) {
    extensions.emplace_back(XR_FB_SPATIAL_ENTITY_EXTENSION_NAME);
    extensions.emplace_back(XR_FB_SPATIAL_ENTITY_STORAGE_EXTENSION_NAME);
    extensions.emplace_back(XR_FB_SPATIAL_ENTITY_QUERY_EXTENSION_NAME);
}

void SessionAnchors::create(const Runtime& rt, XrSystemId system, bool wanted) {
    supported_ = false;
    if (!wanted || !rt.has(XR_FB_SPATIAL_ENTITY_EXTENSION_NAME) ||
        !rt.has(XR_FB_SPATIAL_ENTITY_STORAGE_EXTENSION_NAME) || !rt.has(XR_FB_SPATIAL_ENTITY_QUERY_EXTENSION_NAME))
        return;
    XrSystemSpatialEntityPropertiesFB spatial{};
    spatial.type = XR_TYPE_SYSTEM_SPATIAL_ENTITY_PROPERTIES_FB;
    XrSystemProperties properties{};
    properties.type = XR_TYPE_SYSTEM_PROPERTIES;
    properties.next = &spatial;
    if (!succeeded(rt.api.xrGetSystemProperties(rt.instance, system, &properties)) || !spatial.supportsSpatialEntity)
        return;
    createAnchor_ = reinterpret_cast<PFN_xrCreateSpatialAnchorFB>(rt.lookup("xrCreateSpatialAnchorFB"));
    status_ = reinterpret_cast<PFN_xrGetSpaceComponentStatusFB>(rt.lookup("xrGetSpaceComponentStatusFB"));
    setStatus_ = reinterpret_cast<PFN_xrSetSpaceComponentStatusFB>(rt.lookup("xrSetSpaceComponentStatusFB"));
    save_ = reinterpret_cast<PFN_xrSaveSpaceFB>(rt.lookup("xrSaveSpaceFB"));
    erase_ = reinterpret_cast<PFN_xrEraseSpaceFB>(rt.lookup("xrEraseSpaceFB"));
    query_ = reinterpret_cast<PFN_xrQuerySpacesFB>(rt.lookup("xrQuerySpacesFB"));
    retrieve_ = reinterpret_cast<PFN_xrRetrieveSpaceQueryResultsFB>(rt.lookup("xrRetrieveSpaceQueryResultsFB"));
    supported_ = createAnchor_ && status_ && setStatus_ && save_ && erase_ && query_ && retrieve_;
}

bool SessionAnchors::request(const anchors::Request& request) {
    if (!supported_ || asks_.size() >= kMaxFlights) return false;
    asks_.push_back(request);
    return true;
}

SessionAnchors::Entry* SessionAnchors::entry_of(const std::string& name) {
    for (Entry& e : entries_)
        if (e.name == name) return &e;
    return nullptr;
}

SessionAnchors::Entry* SessionAnchors::current(const std::string& name, std::uint32_t serial) {
    Entry* e = entry_of(name);
    return e && e->serial == serial ? e : nullptr;
}

void SessionAnchors::say(const std::string& name, const std::string& error, bool failed) {
    if (const anchors::Anchor* there = book_.find(name); there && failed) {
        anchors::Anchor a = *there;
        a.state = anchors::State::Failed;
        book_.put(std::move(a));
    }
    book_.fail(name, error);
}

void SessionAnchors::not_found(const std::string& name) {
    const anchors::Anchor* there = book_.find(name);
    if (!there) return;
    anchors::Anchor a = *there;
    a.state = anchors::State::NotFound;
    book_.put(std::move(a));
    book_.answer(name, anchors::Answer::NotFound);
}

void SessionAnchors::drop(const Runtime& rt, const std::string& name) {
    for (auto it = entries_.begin(); it != entries_.end(); ++it)
        if (it->name == name) {
            if (it->space != XrSpace{}) rt.api.xrDestroySpace(it->space);
            entries_.erase(it);
            return;
        }
}

void SessionAnchors::ask(const Runtime& rt, XrSession session, XrSpace base, XrTime time,
                         const anchors::Request& request) {
    const std::string& name = request.name;
    Entry* there = entry_of(name);
    switch (request.kind) {
        case anchors::Request::Kind::Create:
        case anchors::Request::Kind::Load: {
            const bool load = request.kind == anchors::Request::Kind::Load;
            drop(rt, name);
            book_.erase(name);
            const Vec3 p = load ? Vec3{} : request.position;
            const Quat q = load ? Quat{} : request.orientation;
            if (!book_.put({name, anchors::State::Pending, p, q, {}, {}, {}})) {
                book_.refuse(name, anchors::full_error());
                return;
            }
            entries_.push_back({name, XrSpace{}, {}, false, ++serial_});
            if (load) {
                query(rt, session, {Step::Load, name, serial_, request.id, XrSpace{}, false});
                return;
            }
            XrSpatialAnchorCreateInfoFB info{};
            info.type = XR_TYPE_SPATIAL_ANCHOR_CREATE_INFO_FB;
            info.space = base;
            info.poseInSpace.position = {p.x, p.y, p.z};
            info.poseInSpace.orientation = {q.x, q.y, q.z, q.w};
            info.time = time;
            XrAsyncRequestIdFB id = 0;
            if (const XrResult r = createAnchor_(session, &info, &id); !succeeded(r))
                say(name, rt.failure("xrCreateSpatialAnchorFB", r).message, true);
            else
                flights_[id] = {Step::Create, name, serial_, {}, XrSpace{}, false};
            return;
        }
        case anchors::Request::Kind::Save: {
            const anchors::Anchor* a = book_.find(name);
            if (!there || there->space == XrSpace{} || !a || a->state != anchors::State::Tracked) {
                say(name, "only a tracked anchor can be saved", false);
                return;
            }
            if (enable(rt, *there, XR_SPACE_COMPONENT_TYPE_STORABLE_FB,
                       {Step::Storable, name, there->serial, request.id, XrSpace{}, false}))
                save(rt, session, *there, request.id);
            return;
        }
        case anchors::Request::Kind::Remove: {
            if (!request.id.empty()) {
                if (there && there->space != XrSpace{} && there->uuid == request.id) {
                    erase(rt, session, there->space);
                    there->space = XrSpace{};  // the erasing owns it now
                } else {
                    query(rt, session, {Step::Forget, {}, 0, request.id, XrSpace{}, false});
                }
            }
            drop(rt, name);
            book_.remove(name);
            return;
        }
    }
}

void SessionAnchors::query(const Runtime& rt, XrSession session, Flight flight) {
    XrUuidEXT uuid{};
    const bool load = flight.step == Step::Load;
    if (!from_hex(flight.id, uuid)) {
        if (load) not_found(flight.name);
        return;
    }
    if (flights_.size() >= kMaxFlights) {
        if (load)
            say(flight.name, "the headset is still busy with earlier anchor requests", true);
        else
            FA_WARN("xr", "a saved anchor was not erased: the headset is still busy with earlier requests");
        return;
    }
    XrSpaceUuidFilterInfoFB filter{};
    filter.type = XR_TYPE_SPACE_UUID_FILTER_INFO_FB;
    filter.uuidCount = 1;
    filter.uuids = &uuid;
    XrSpaceQueryInfoFB info{};
    info.type = XR_TYPE_SPACE_QUERY_INFO_FB;
    info.queryAction = XR_SPACE_QUERY_ACTION_LOAD_FB;
    info.maxResultCount = 1;
    info.timeout = kPatience;
    info.filter = reinterpret_cast<const XrSpaceFilterInfoBaseHeaderFB*>(&filter);
    XrAsyncRequestIdFB id = 0;
    if (const XrResult r = query_(session, reinterpret_cast<const XrSpaceQueryInfoBaseHeaderFB*>(&info), &id);
        !succeeded(r)) {
        if (load)
            say(flight.name, rt.failure("xrQuerySpacesFB", r).message, true);
        else
            FA_WARN("xr", "{}", rt.failure("xrQuerySpacesFB", r).message);
    } else {
        flights_[id] = std::move(flight);
    }
}

void SessionAnchors::results(const Runtime& rt, XrSession session, XrAsyncRequestIdFB request) {
    const auto found = flights_.find(request);
    if (found == flights_.end()) return;
    XrSpaceQueryResultFB result{};
    XrSpaceQueryResultsFB list{};
    list.type = XR_TYPE_SPACE_QUERY_RESULTS_FB;
    list.resultCapacityInput = 1;  // one uuid was asked for
    list.results = &result;
    Flight& flight = found->second;
    if (const XrResult r = retrieve_(session, request, &list); !succeeded(r)) {
        // Not "not found": the anchor may well be there.
        if (flight.step == Step::Load && current(flight.name, flight.serial))
            say(flight.name, rt.failure("xrRetrieveSpaceQueryResultsFB", r).message, true);
        else
            FA_WARN("xr", "{}", rt.failure("xrRetrieveSpaceQueryResultsFB", r).message);
        flights_.erase(found);
        return;
    }
    if (list.resultCountOutput == 0) return;
    if (hex(result.uuid) != flight.id) {
        rt.api.xrDestroySpace(result.space);
        return;
    }
    if (flight.step == Step::Forget) {
        erase(rt, session, result.space);
        return;
    }
    Entry* e = current(flight.name, flight.serial);
    if (!e || e->space != XrSpace{}) {
        rt.api.xrDestroySpace(result.space);
        return;
    }
    e->space = result.space;
    e->uuid = flight.id;
    flight.found = true;
    const anchors::Anchor* a = book_.find(e->name);
    if (a) {
        anchors::Anchor kept = *a;
        kept.saved = flight.id;
        book_.put(std::move(kept));
    }
    if (enable(rt, *e, XR_SPACE_COMPONENT_TYPE_LOCATABLE_FB,
               {Step::Locatable, e->name, e->serial, {}, XrSpace{}, false}))
        e->locatable = true;
}

bool SessionAnchors::enable(const Runtime& rt, Entry& entry, XrSpaceComponentTypeFB component, Flight then) {
    XrSpaceComponentStatusFB status{};
    status.type = XR_TYPE_SPACE_COMPONENT_STATUS_FB;
    if (succeeded(status_(entry.space, component, &status)) && status.enabled && !status.changePending) return true;
    XrSpaceComponentStatusSetInfoFB info{};
    info.type = XR_TYPE_SPACE_COMPONENT_STATUS_SET_INFO_FB;
    info.componentType = component;
    info.enabled = 1;
    info.timeout = kPatience;
    XrAsyncRequestIdFB id = 0;
    const XrResult r = setStatus_(entry.space, &info, &id);
    if (r == XR_ERROR_SPACE_COMPONENT_STATUS_ALREADY_SET_FB) return true;
    if (!succeeded(r))
        say(entry.name, rt.failure("xrSetSpaceComponentStatusFB", r).message, then.step == Step::Locatable);
    else
        flights_[id] = std::move(then);
    return false;
}

void SessionAnchors::save(const Runtime& rt, XrSession session, const Entry& entry, std::string before) {
    XrSpaceSaveInfoFB info{};
    info.type = XR_TYPE_SPACE_SAVE_INFO_FB;
    info.space = entry.space;
    info.location = XR_SPACE_STORAGE_LOCATION_LOCAL_FB;
    info.persistenceMode = XR_SPACE_PERSISTENCE_MODE_INDEFINITE_FB;
    XrAsyncRequestIdFB id = 0;
    if (const XrResult r = save_(session, &info, &id); !succeeded(r))
        say(entry.name, rt.failure("xrSaveSpaceFB", r).message, false);
    else
        flights_[id] = {Step::Save, entry.name, entry.serial, std::move(before), XrSpace{}, false};
}

void SessionAnchors::erase(const Runtime& rt, XrSession session, XrSpace space) {
    // Erasing takes a storable space, and one the headset has just loaded is not that until it is told to be.
    XrSpaceComponentStatusFB status{};
    status.type = XR_TYPE_SPACE_COMPONENT_STATUS_FB;
    const bool read = succeeded(status_(space, XR_SPACE_COMPONENT_TYPE_STORABLE_FB, &status));
    if (read && status.enabled && !status.changePending) {
        erase_now(rt, session, space);
        return;
    }
    if (!read || !status.changePending) {
        XrSpaceComponentStatusSetInfoFB info{};
        info.type = XR_TYPE_SPACE_COMPONENT_STATUS_SET_INFO_FB;
        info.componentType = XR_SPACE_COMPONENT_TYPE_STORABLE_FB;
        info.enabled = 1;
        info.timeout = kPatience;
        XrAsyncRequestIdFB id = 0;
        const XrResult r = setStatus_(space, &info, &id);
        if (r == XR_ERROR_SPACE_COMPONENT_STATUS_ALREADY_SET_FB) {
            erase_now(rt, session, space);
            return;
        }
        if (!succeeded(r)) {
            FA_WARN("xr", "a saved anchor was not erased: {}", rt.failure("xrSetSpaceComponentStatusFB", r).message);
            rt.api.xrDestroySpace(space);
            return;
        }
    }
    erasing_.push_back(space);
}

void SessionAnchors::erase_now(const Runtime& rt, XrSession session, XrSpace space) {
    XrSpaceEraseInfoFB info{};
    info.type = XR_TYPE_SPACE_ERASE_INFO_FB;
    info.space = space;
    info.location = XR_SPACE_STORAGE_LOCATION_LOCAL_FB;
    XrAsyncRequestIdFB id = 0;
    if (const XrResult r = erase_(session, &info, &id); !succeeded(r)) {
        FA_WARN("xr", "a saved anchor was not erased: {}", rt.failure("xrEraseSpaceFB", r).message);
        rt.api.xrDestroySpace(space);
    } else {
        flights_[id] = {Step::Erase, {}, 0, {}, space, false};
    }
}

void SessionAnchors::handle(const Runtime& rt, XrSession session, const XrEventDataBuffer& buffer) {
    if (!supported_) return;
    const auto take = [this](XrAsyncRequestIdFB id, Flight& out) {
        const auto it = flights_.find(id);
        if (it == flights_.end()) return false;
        out = std::move(it->second);
        flights_.erase(it);
        return true;
    };
    Flight flight;
    if (buffer.type == XR_TYPE_EVENT_DATA_SPATIAL_ANCHOR_CREATE_COMPLETE_FB) {
        const auto event = event_of<XrEventDataSpatialAnchorCreateCompleteFB>(buffer);
        const bool known = take(event.requestId, flight) && flight.step == Step::Create;
        Entry* e = known ? current(flight.name, flight.serial) : nullptr;
        if (!e) {
            if (succeeded(event.result)) rt.api.xrDestroySpace(event.space);
        } else if (!succeeded(event.result)) {
            say(e->name, rt.failure("xrCreateSpatialAnchorFB", event.result).message, true);
        } else {
            e->space = event.space;
            e->uuid = hex(event.uuid);
            e->locatable = true;
        }
    } else if (buffer.type == XR_TYPE_EVENT_DATA_SPACE_SET_STATUS_COMPLETE_FB) {
        const auto event = event_of<XrEventDataSpaceSetStatusCompleteFB>(buffer);
        const bool asked = take(event.requestId, flight);
        const auto waiting = std::find(erasing_.begin(), erasing_.end(), event.space);
        if (waiting != erasing_.end() && event.componentType == XR_SPACE_COMPONENT_TYPE_STORABLE_FB) {
            erasing_.erase(waiting);
            if (succeeded(event.result)) {
                erase_now(rt, session, event.space);
            } else {
                FA_WARN("xr", "a saved anchor was not erased: {}",
                        rt.failure("xrSetSpaceComponentStatusFB", event.result).message);
                rt.api.xrDestroySpace(event.space);
            }
            return;
        }
        if (!asked) return;
        Entry* e = current(flight.name, flight.serial);
        if (!e) return;
        if (!succeeded(event.result))
            say(e->name, rt.failure("xrSetSpaceComponentStatusFB", event.result).message,
                flight.step == Step::Locatable);
        else if (flight.step == Step::Locatable)
            e->locatable = true;
        else if (flight.step == Step::Storable)
            save(rt, session, *e, flight.id);
    } else if (buffer.type == XR_TYPE_EVENT_DATA_SPACE_SAVE_COMPLETE_FB) {
        const auto event = event_of<XrEventDataSpaceSaveCompleteFB>(buffer);
        if (!take(event.requestId, flight)) return;
        Entry* e = current(flight.name, flight.serial);
        const anchors::Anchor* a = e ? book_.find(e->name) : nullptr;
        if (!a) {
            // Removed or replaced meanwhile: what the headset has just kept is nobody's.
            if (succeeded(event.result)) query(rt, session, {Step::Forget, {}, 0, hex(event.uuid), XrSpace{}, false});
        } else if (!succeeded(event.result)) {
            say(e->name, rt.failure("xrSaveSpaceFB", event.result).message, false);
        } else {
            anchors::Anchor kept = *a;
            kept.saved = e->uuid;
            kept.error.clear();
            book_.put(std::move(kept));
            book_.answer(e->name, anchors::Answer::Saved);
            if (!flight.id.empty() && flight.id != e->uuid)
                query(rt, session, {Step::Forget, {}, 0, flight.id, XrSpace{}, false});
        }
    } else if (buffer.type == XR_TYPE_EVENT_DATA_SPACE_ERASE_COMPLETE_FB) {
        const auto event = event_of<XrEventDataSpaceEraseCompleteFB>(buffer);
        if (!take(event.requestId, flight) || flight.space == XrSpace{}) return;
        if (!succeeded(event.result))
            FA_WARN("xr", "a saved anchor was not erased: {}", rt.failure("xrEraseSpaceFB", event.result).message);
        rt.api.xrDestroySpace(flight.space);
    } else if (buffer.type == XR_TYPE_EVENT_DATA_SPACE_QUERY_RESULTS_AVAILABLE_FB) {
        results(rt, session, event_of<XrEventDataSpaceQueryResultsAvailableFB>(buffer).requestId);
    } else if (buffer.type == XR_TYPE_EVENT_DATA_SPACE_QUERY_COMPLETE_FB) {
        const auto event = event_of<XrEventDataSpaceQueryCompleteFB>(buffer);
        if (!take(event.requestId, flight)) return;
        if (flight.step == Step::Forget && !succeeded(event.result))
            FA_WARN("xr", "a saved anchor was not erased: {}", rt.failure("xrQuerySpacesFB", event.result).message);
        if (flight.step != Step::Load || flight.found || !current(flight.name, flight.serial)) return;
        if (succeeded(event.result))
            not_found(flight.name);
        else
            say(flight.name, rt.failure("xrQuerySpacesFB", event.result).message, true);
    }
}

void SessionAnchors::update(const Runtime& rt, XrSession session, XrSpace base, XrTime time) {
    if (!supported_) return;
    for (const anchors::Request& request : std::exchange(asks_, {})) ask(rt, session, base, time, request);
    for (const Entry& e : entries_) {
        if (e.space == XrSpace{} || !e.locatable) continue;
        const anchors::Anchor* there = book_.find(e.name);
        if (!there) continue;
        XrSpaceLocation at{};
        at.type = XR_TYPE_SPACE_LOCATION;
        constexpr XrFlags64 valid = XR_SPACE_LOCATION_POSITION_VALID_BIT | XR_SPACE_LOCATION_ORIENTATION_VALID_BIT;
        bool seen = succeeded(rt.api.xrLocateSpace(e.space, base, time, &at)) && (at.locationFlags & valid) == valid;
        const XrVector3f& p = at.pose.position;
        const XrQuaternionf& q = at.pose.orientation;
        const float length = q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w;
        // NaN fails every comparison, so what is not a place is not seen.
        seen = seen && std::fabs(p.x) <= kMaxDistance && std::fabs(p.y) <= kMaxDistance &&
               std::fabs(p.z) <= kMaxDistance && length >= 0.25f && length <= 4.0f;
        anchors::Anchor a = *there;
        if (seen) {
            a.state = anchors::State::Tracked;
            a.position = {rounded(p.x), rounded(p.y), rounded(p.z)};
            a.orientation = {rounded(q.x), rounded(q.y), rounded(q.z), rounded(q.w)};
        } else if (a.state == anchors::State::Tracked) {
            a.state = anchors::State::Lost;
        }
        // Found once when it first has a place; a tracked one that comes back is told by its state.
        const bool arrived = seen && there->state != anchors::State::Tracked && there->state != anchors::State::Lost;
        book_.put(std::move(a));
        if (arrived) book_.answer(e.name, anchors::Answer::Found);
    }
}

void SessionAnchors::destroy(const Runtime& rt) {
    for (const Entry& e : entries_)
        if (e.space != XrSpace{}) rt.api.xrDestroySpace(e.space);
    for (const auto& [id, flight] : flights_)
        if (flight.space != XrSpace{}) rt.api.xrDestroySpace(flight.space);
    for (const XrSpace space : erasing_) rt.api.xrDestroySpace(space);
    erasing_.clear();
    entries_.clear();
    flights_.clear();
    asks_.clear();
    book_.reset();
    supported_ = false;
}

}  // namespace fa::xr
