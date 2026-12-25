// XR_EXT_plane_detection, part of fake_runtime.cpp: a floor, a table and a wall. Options: "planes" 0 (the system finds
// none), "planesRefused" (the player said no), "planesPending" (answers that are not ready yet, 1), "tableWidth" (cm),
// "planesReported" (the count it claims), "planeVertices" (the outline size it claims), "badPlane" (a NaN pose),
// "planesNotLocatable" (a detection cannot be begun: the headset lost its place).

int g_planePending = 0;

XrResult FA_XRAPI_CALL fakeCreatePlaneDetector(XrSession session, const XrPlaneDetectorCreateInfoEXT* info,
                                               XrPlaneDetectorEXT* out) {
    FA_XR_ENTER("xrCreatePlaneDetectorEXT");
    if (!find(to_id(session), Kind::Session, "xrCreatePlaneDetectorEXT") || !out) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_PLANE_DETECTOR_CREATE_INFO_EXT, "XrPlaneDetectorCreateInfoEXT");
    if (option("planesRefused", 0) != 0) return XR_ERROR_PLANE_DETECTION_PERMISSION_DENIED_EXT;
    *out = to_handle<XrPlaneDetectorEXT>(make_object(Kind::PlaneDetector));
    g.history += "planes created\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroyPlaneDetector(XrPlaneDetectorEXT detector) {
    FA_XR_ENTER("xrDestroyPlaneDetectorEXT");
    if (!find(to_id(detector), Kind::PlaneDetector, "xrDestroyPlaneDetectorEXT")) return XR_ERROR_HANDLE_INVALID;
    g.objects.erase(to_id(detector));
    g.history += "planes destroyed\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeBeginPlaneDetection(XrPlaneDetectorEXT detector, const XrPlaneDetectorBeginInfoEXT* info) {
    FA_XR_ENTER("xrBeginPlaneDetectionEXT");
    if (!find(to_id(detector), Kind::PlaneDetector, "xrBeginPlaneDetectionEXT")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_PLANE_DETECTOR_BEGIN_INFO_EXT, "XrPlaneDetectorBeginInfoEXT");
    if (!find(to_id(info->baseSpace), Kind::Space, "xrBeginPlaneDetectionEXT")) return XR_ERROR_HANDLE_INVALID;
    if (option("planesNotLocatable", 0) != 0) return XR_ERROR_SPACE_NOT_LOCATABLE_EXT;
    g_planePending = option("planesPending", 1);
    g.history += "planes asked\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetPlaneDetectionState(XrPlaneDetectorEXT detector, XrPlaneDetectionStateEXT* state) {
    FA_XR_ENTER("xrGetPlaneDetectionStateEXT");
    if (!find(to_id(detector), Kind::PlaneDetector, "xrGetPlaneDetectionStateEXT")) return XR_ERROR_HANDLE_INVALID;
    *state = g_planePending-- > 0 ? XR_PLANE_DETECTION_STATE_PENDING_EXT : XR_PLANE_DETECTION_STATE_DONE_EXT;
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetPlaneDetections(XrPlaneDetectorEXT detector, const XrPlaneDetectorGetInfoEXT* info,
                                              XrPlaneDetectorLocationsEXT* out) {
    FA_XR_ENTER("xrGetPlaneDetectionsEXT");
    if (!find(to_id(detector), Kind::PlaneDetector, "xrGetPlaneDetectionsEXT")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_PLANE_DETECTOR_GET_INFO_EXT, "XrPlaneDetectorGetInfoEXT");
    typed(out->type, XR_TYPE_PLANE_DETECTOR_LOCATIONS_EXT, "XrPlaneDetectorLocationsEXT");
    out->planeLocationCountOutput = static_cast<std::uint32_t>(option("planesReported", 3));
    if (out->planeLocationCapacityInput == 0) return XR_SUCCESS;
    constexpr float kHalf = 0.70710678f;
    const float table = static_cast<float>(option("tableWidth", 120)) / 100.0f;
    struct Plane {
        std::uint64_t id;
        XrPosef pose;
        XrExtent2Df extents;
        XrPlaneDetectorSemanticTypeEXT type;
    };
    // A plane lies in the XY of its pose with +Z for its normal: the flat ones are turned a quarter about X.
    Plane planes[3] = {
        {1, {{-kHalf, 0, 0, kHalf}, {0, 0, 0}}, {3.0f, 2.5f}, XR_PLANE_DETECTOR_SEMANTIC_TYPE_FLOOR_EXT},
        {2, {{-kHalf, 0, 0, kHalf}, {0, 0.75f, -0.8f}}, {table, 0.8f}, XR_PLANE_DETECTOR_SEMANTIC_TYPE_PLATFORM_EXT},
        {3, {{0, 0, 0, 1}, {0, 1.3f, -1.25f}}, {3.0f, 2.6f}, XR_PLANE_DETECTOR_SEMANTIC_TYPE_WALL_EXT},
    };
    if (option("badPlane", 0) != 0) planes[1].pose.position.x = std::numeric_limits<float>::quiet_NaN();
    const std::uint32_t n = std::min<std::uint32_t>(out->planeLocationCapacityInput, 3);
    for (std::uint32_t i = 0; i < n; ++i) {
        XrPlaneDetectorLocationEXT& at = out->planeLocations[i];
        typed(at.type, XR_TYPE_PLANE_DETECTOR_LOCATION_EXT, "XrPlaneDetectorLocationEXT");
        at.planeId = planes[i].id;
        at.locationFlags = XR_SPACE_LOCATION_POSITION_VALID_BIT | XR_SPACE_LOCATION_ORIENTATION_VALID_BIT;
        at.pose = planes[i].pose;
        at.extents = planes[i].extents;
        at.orientation = i == 2 ? XR_PLANE_DETECTOR_ORIENTATION_VERTICAL_EXT
                                : XR_PLANE_DETECTOR_ORIENTATION_HORIZONTAL_UPWARD_EXT;
        at.semanticType = planes[i].type;
        at.polygonBufferCount = 1;
    }
    out->planeLocationCountOutput = std::min<std::uint32_t>(out->planeLocationCountOutput, n);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetPlanePolygonBuffer(XrPlaneDetectorEXT detector, std::uint64_t plane,
                                                 std::uint32_t buffer, XrPlaneDetectorPolygonBufferEXT* out) {
    FA_XR_ENTER("xrGetPlanePolygonBufferEXT");
    if (!find(to_id(detector), Kind::PlaneDetector, "xrGetPlanePolygonBufferEXT")) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_PLANE_DETECTOR_POLYGON_BUFFER_EXT, "XrPlaneDetectorPolygonBufferEXT");
    if (plane < 1 || plane > 3 || buffer != 0) return XR_ERROR_VALIDATION_FAILURE;
    // The table's outline: a triangle with its point towards +Y of the plane, which is away along -Z.
    const float half = static_cast<float>(option("tableWidth", 120)) / 200.0f;
    const XrVector2f points[3] = {{-half, -0.4f}, {half, -0.4f}, {0, 0.4f}};
    out->vertexCountOutput = static_cast<std::uint32_t>(option("planeVertices", 3));
    for (std::uint32_t i = 0; i < std::min<std::uint32_t>(out->vertexCapacityInput, 3); ++i)
        out->vertices[i] = points[i];
    return XR_SUCCESS;
}
