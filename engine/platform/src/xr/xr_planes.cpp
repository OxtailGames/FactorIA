#include "xr/xr_planes.h"

#include <algorithm>
#include <format>

#include "fa/core/log.h"

namespace fa::xr {

using namespace fa::openxr;

namespace {

constexpr XrDuration kAskEvery = 1'000'000'000;  // a room changes slowly, and a detection is not free

// The specification's plane lies in the XY of its pose with +Z for a normal; a piece of the room lies in its XZ with
// +Y. A quarter turn about X takes one to the other.
real_room::Piece piece_of(const XrPlaneDetectorLocationEXT& at) {
    real_room::Piece p;
    p.id = std::format("plane-{}", at.planeId);
    switch (at.semanticType) {
        case XR_PLANE_DETECTOR_SEMANTIC_TYPE_CEILING_EXT: p.label = real_room::Label::Ceiling; break;
        case XR_PLANE_DETECTOR_SEMANTIC_TYPE_FLOOR_EXT: p.label = real_room::Label::Floor; break;
        case XR_PLANE_DETECTOR_SEMANTIC_TYPE_WALL_EXT: p.label = real_room::Label::Wall; break;
        case XR_PLANE_DETECTOR_SEMANTIC_TYPE_PLATFORM_EXT: p.label = real_room::Label::Table; break;
        default: p.label = real_room::Label::Unknown; break;
    }
    const XrQuaternionf& q = at.pose.orientation;
    p.position = {at.pose.position.x, at.pose.position.y, at.pose.position.z};
    p.orientation = normalize(Quat{q.x, q.y, q.z, q.w}) * Quat::from_euler_deg({90, 0, 0});
    p.size = {at.extents.width, 0.0f, at.extents.height};
    return p;
}

}  // namespace

void add_plane_extensions(std::vector<std::string>& extensions) {
    extensions.emplace_back(XR_EXT_PLANE_DETECTION_EXTENSION_NAME);
}

void SessionPlanes::create(const Runtime& rt, XrSystemId system) {
    supported_ = false;
    if (!rt.has(XR_EXT_PLANE_DETECTION_EXTENSION_NAME)) return;
    XrSystemPlaneDetectionPropertiesEXT planes{};
    planes.type = XR_TYPE_SYSTEM_PLANE_DETECTION_PROPERTIES_EXT;
    XrSystemProperties properties{};
    properties.type = XR_TYPE_SYSTEM_PROPERTIES;
    properties.next = &planes;
    if (!succeeded(rt.api.xrGetSystemProperties(rt.instance, system, &properties)) ||
        (planes.supportedFeatures & XR_PLANE_DETECTION_CAPABILITY_PLANE_DETECTION_BIT_EXT) == 0)
        return;
    create_ = reinterpret_cast<PFN_xrCreatePlaneDetectorEXT>(rt.lookup("xrCreatePlaneDetectorEXT"));
    destroy_ = reinterpret_cast<PFN_xrDestroyPlaneDetectorEXT>(rt.lookup("xrDestroyPlaneDetectorEXT"));
    begin_ = reinterpret_cast<PFN_xrBeginPlaneDetectionEXT>(rt.lookup("xrBeginPlaneDetectionEXT"));
    stateOf_ = reinterpret_cast<PFN_xrGetPlaneDetectionStateEXT>(rt.lookup("xrGetPlaneDetectionStateEXT"));
    detections_ = reinterpret_cast<PFN_xrGetPlaneDetectionsEXT>(rt.lookup("xrGetPlaneDetectionsEXT"));
    polygon_ = reinterpret_cast<PFN_xrGetPlanePolygonBufferEXT>(rt.lookup("xrGetPlanePolygonBufferEXT"));
    supported_ = create_ && destroy_ && begin_ && stateOf_ && detections_ && polygon_;
}

void SessionPlanes::update(const Runtime& rt, XrSession session, XrSpace base, XrTime time) {
    if (!supported_ || refused_) return;
    if (!wanted_) {
        destroy(rt);
        return;
    }
    const auto failed = [&](const char* call, XrResult r) {
        // The headset lost its place for a moment, or the frame's time is no longer one it knows: asked again later.
        if (r == XR_ERROR_SPACE_NOT_LOCATABLE_EXT || r == XR_ERROR_TIME_INVALID) {
            pending_ = false;
            nextAt_ = time + kAskEvery;
            return;
        }
        if (r == XR_ERROR_PLANE_DETECTION_PERMISSION_DENIED_EXT) {
            refused_ = true;
        } else {
            FA_WARN("xr", "{}: the room is not read any more", rt.failure(call, r).message);
            supported_ = false;
        }
        destroy(rt);
    };
    if (detector_ == XrPlaneDetectorEXT{}) {
        XrPlaneDetectorCreateInfoEXT info{};
        info.type = XR_TYPE_PLANE_DETECTOR_CREATE_INFO_EXT;
        info.flags = XR_PLANE_DETECTOR_ENABLE_CONTOUR_BIT_EXT;
        if (const XrResult r = create_(session, &info, &detector_); !succeeded(r)) {
            detector_ = XrPlaneDetectorEXT{};
            failed("xrCreatePlaneDetectorEXT", r);
            return;
        }
    }
    if (!pending_) {
        if (time < nextAt_) return;
        XrPlaneDetectorBeginInfoEXT info{};
        info.type = XR_TYPE_PLANE_DETECTOR_BEGIN_INFO_EXT;
        info.baseSpace = base;
        info.time = time;
        info.maxPlanes = static_cast<std::uint32_t>(real_room::kMaxPieces);
        info.minArea = 0.01f;
        info.boundingBoxPose.orientation = {0, 0, 0, 1};
        info.boundingBoxExtent = {40.0f, 20.0f, 40.0f};
        if (const XrResult r = begin_(detector_, &info); !succeeded(r))
            failed("xrBeginPlaneDetectionEXT", r);
        else
            pending_ = true;
        return;
    }
    XrPlaneDetectionStateEXT state = XR_PLANE_DETECTION_STATE_NONE_EXT;
    if (const XrResult r = stateOf_(detector_, &state); !succeeded(r)) {
        failed("xrGetPlaneDetectionStateEXT", r);
        return;
    }
    if (state == XR_PLANE_DETECTION_STATE_PENDING_EXT) return;
    pending_ = false;
    nextAt_ = time + kAskEvery;
    if (state == XR_PLANE_DETECTION_STATE_DONE_EXT) read(rt, base, time);
    if (state == XR_PLANE_DETECTION_STATE_FATAL_EXT) failed("xrGetPlaneDetectionStateEXT", XR_ERROR_RUNTIME_FAILURE);
}

void SessionPlanes::read(const Runtime& rt, XrSpace base, XrTime time) {
    XrPlaneDetectorGetInfoEXT info{};
    info.type = XR_TYPE_PLANE_DETECTOR_GET_INFO_EXT;
    info.baseSpace = base;
    info.time = time;
    XrPlaneDetectorLocationsEXT list{};
    list.type = XR_TYPE_PLANE_DETECTOR_LOCATIONS_EXT;
    XrResult r = detections_(detector_, &info, &list);
    if (!succeeded(r)) {
        FA_WARN("xr", "{}", rt.failure("xrGetPlaneDetectionsEXT", r).message);
        return;
    }
    // More than a detector was asked for is a runtime's mistake: nothing is read rather than a huge list made.
    if (list.planeLocationCountOutput > 4 * real_room::kMaxPieces) return;
    XrPlaneDetectorLocationEXT blank{};
    blank.type = XR_TYPE_PLANE_DETECTOR_LOCATION_EXT;
    std::vector<XrPlaneDetectorLocationEXT> found(list.planeLocationCountOutput, blank);
    list.planeLocationCapacityInput = static_cast<std::uint32_t>(found.size());
    list.planeLocations = found.data();
    r = detections_(detector_, &info, &list);
    if (!succeeded(r)) {
        FA_WARN("xr", "{}", rt.failure("xrGetPlaneDetectionsEXT", r).message);
        return;
    }
    found.resize(std::min<std::size_t>(found.size(), list.planeLocationCountOutput));

    constexpr XrFlags64 kLocated = XR_SPACE_LOCATION_ORIENTATION_VALID_BIT | XR_SPACE_LOCATION_POSITION_VALID_BIT;
    std::vector<real_room::Piece> pieces;
    for (const XrPlaneDetectorLocationEXT& at : found) {
        if ((at.locationFlags & kLocated) != kLocated || pieces.size() >= real_room::kMaxPieces) continue;
        real_room::Piece piece = piece_of(at);
        // The first polygon is the outline; holes are not kept.
        XrPlaneDetectorPolygonBufferEXT outline{};
        outline.type = XR_TYPE_PLANE_DETECTOR_POLYGON_BUFFER_EXT;
        if (at.polygonBufferCount > 0 && succeeded(polygon_(detector_, at.planeId, 0, &outline)) &&
            outline.vertexCountOutput >= 3 && outline.vertexCountOutput <= real_room::kMaxPolygonPoints) {
            std::vector<XrVector2f> points(outline.vertexCountOutput);
            outline.vertexCapacityInput = outline.vertexCountOutput;
            outline.vertices = points.data();
            if (succeeded(polygon_(detector_, at.planeId, 0, &outline))) {
                points.resize(std::min<std::size_t>(points.size(), outline.vertexCountOutput));
                for (const XrVector2f& v : points) piece.polygon.push_back({v.x, -v.y});
            }
        }
        pieces.push_back(std::move(piece));
    }
    room_ = real_room::update(room_, std::move(pieces));
}

void SessionPlanes::destroy(const Runtime&) {
    if (detector_ != XrPlaneDetectorEXT{}) destroy_(detector_);
    detector_ = XrPlaneDetectorEXT{};
    pending_ = false;
    nextAt_ = 0;
    room_.reset();
}

}  // namespace fa::xr
