// XR_FB_spatial_entity with its storage and its query, part of fake_runtime.cpp. What is saved stays until the next
// reset, across sessions. Options: "anchors" 0 (the system keeps none), "anchorRefused" (creating one fails),
// "anchorSaveRefused" (saving one fails), "anchorQueryFails" (looking for a saved one fails), "anchorsUnseen" (none
// can be located), "anchorShift" (cm along +X: the tracking corrected itself), "badAnchor" (a NaN place).

XrUuidEXT uuid_of(const std::string& bytes) {
    XrUuidEXT uuid{};
    std::memcpy(uuid.data, bytes.data(), std::min<std::size_t>(bytes.size(), XR_UUID_SIZE));
    return uuid;
}
std::string bytes_of(const XrUuidEXT& uuid) { return std::string(uuid.data, uuid.data + XR_UUID_SIZE); }

std::uint64_t make_anchor_space(const FakeAnchor& anchor) {
    const std::uint64_t id = make_object(Kind::Space);
    g.anchors[id] = anchor;
    return id;
}

void locate_anchor(const FakeAnchor& anchor, XrSpaceLocation& out) {
    if (!anchor.locatable) violation("locate_anchor_not_locatable");
    out.locationFlags = option("anchorsUnseen", 0) != 0 ? 0 : pose_flags();
    out.pose = anchor.pose;
    out.pose.position.x += static_cast<float>(option("anchorShift", 0)) / 100.0f;
    if (option("badAnchor", 0) != 0) out.pose.position.y = std::numeric_limits<float>::quiet_NaN();
}

XrResult FA_XRAPI_CALL fakeCreateSpatialAnchor(XrSession session, const XrSpatialAnchorCreateInfoFB* info,
                                               XrAsyncRequestIdFB* request) {
    FA_XR_ENTER("xrCreateSpatialAnchorFB");
    if (!find(to_id(session), Kind::Session, "xrCreateSpatialAnchorFB") || !request) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SPATIAL_ANCHOR_CREATE_INFO_FB, "XrSpatialAnchorCreateInfoFB");
    if (!find(to_id(info->space), Kind::Space, "xrCreateSpatialAnchorFB")) return XR_ERROR_HANDLE_INVALID;
    if (info->time <= 0) violation("anchor_time");
    XrEventDataSpatialAnchorCreateCompleteFB event{};
    event.type = XR_TYPE_EVENT_DATA_SPATIAL_ANCHOR_CREATE_COMPLETE_FB;
    event.requestId = *request = g.nextHandle++;
    if (option("anchorRefused", 0) != 0) {
        event.result = XR_ERROR_RUNTIME_FAILURE;
    } else {
        std::string uuid(XR_UUID_SIZE, '\0');
        const std::uint64_t n = g.nextHandle++;
        std::memcpy(uuid.data(), &n, sizeof(n));
        event.uuid = uuid_of(uuid);
        event.space = to_handle<XrSpace>(make_anchor_space({info->poseInSpace, uuid, true, false}));
    }
    push_event(event);
    g.history += "anchor made\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetSpaceComponentStatus(XrSpace space, XrSpaceComponentTypeFB component,
                                                   XrSpaceComponentStatusFB* out) {
    FA_XR_ENTER("xrGetSpaceComponentStatusFB");
    const auto it = g.anchors.find(to_id(space));
    if (it == g.anchors.end()) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_SPACE_COMPONENT_STATUS_FB, "XrSpaceComponentStatusFB");
    const bool on = component == XR_SPACE_COMPONENT_TYPE_LOCATABLE_FB ? it->second.locatable : it->second.storable;
    out->enabled = on ? 1 : 0;
    out->changePending = 0;
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeSetSpaceComponentStatus(XrSpace space, const XrSpaceComponentStatusSetInfoFB* info,
                                                   XrAsyncRequestIdFB* request) {
    FA_XR_ENTER("xrSetSpaceComponentStatusFB");
    const auto it = g.anchors.find(to_id(space));
    if (it == g.anchors.end() || !request) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SPACE_COMPONENT_STATUS_SET_INFO_FB, "XrSpaceComponentStatusSetInfoFB");
    bool& on = info->componentType == XR_SPACE_COMPONENT_TYPE_LOCATABLE_FB ? it->second.locatable
                                                                          : it->second.storable;
    if (on) return XR_ERROR_SPACE_COMPONENT_STATUS_ALREADY_SET_FB;
    on = info->enabled != 0;
    XrEventDataSpaceSetStatusCompleteFB event{};
    event.type = XR_TYPE_EVENT_DATA_SPACE_SET_STATUS_COMPLETE_FB;
    event.requestId = *request = g.nextHandle++;
    event.space = space;
    event.uuid = uuid_of(it->second.uuid);
    event.componentType = info->componentType;
    event.enabled = info->enabled;
    push_event(event);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeSaveSpace(XrSession session, const XrSpaceSaveInfoFB* info, XrAsyncRequestIdFB* request) {
    FA_XR_ENTER("xrSaveSpaceFB");
    if (!find(to_id(session), Kind::Session, "xrSaveSpaceFB") || !request) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SPACE_SAVE_INFO_FB, "XrSpaceSaveInfoFB");
    const auto it = g.anchors.find(to_id(info->space));
    if (it == g.anchors.end()) return XR_ERROR_HANDLE_INVALID;
    if (!it->second.storable) violation("save_anchor_not_storable");
    XrEventDataSpaceSaveCompleteFB event{};
    event.type = XR_TYPE_EVENT_DATA_SPACE_SAVE_COMPLETE_FB;
    event.requestId = *request = g.nextHandle++;
    event.space = info->space;
    event.uuid = uuid_of(it->second.uuid);
    event.location = info->location;
    if (option("anchorSaveRefused", 0) != 0)
        event.result = XR_ERROR_RUNTIME_FAILURE;
    else
        g.savedAnchors[it->second.uuid] = it->second.pose;
    push_event(event);
    g.history += "anchor saved\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeEraseSpace(XrSession session, const XrSpaceEraseInfoFB* info, XrAsyncRequestIdFB* request) {
    FA_XR_ENTER("xrEraseSpaceFB");
    if (!find(to_id(session), Kind::Session, "xrEraseSpaceFB") || !request) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SPACE_ERASE_INFO_FB, "XrSpaceEraseInfoFB");
    const auto it = g.anchors.find(to_id(info->space));
    if (it == g.anchors.end()) return XR_ERROR_HANDLE_INVALID;
    if (!it->second.storable) violation("erase_anchor_not_storable");
    XrEventDataSpaceEraseCompleteFB event{};
    event.type = XR_TYPE_EVENT_DATA_SPACE_ERASE_COMPLETE_FB;
    event.requestId = *request = g.nextHandle++;
    event.space = info->space;
    event.uuid = uuid_of(it->second.uuid);
    event.location = info->location;
    g.savedAnchors.erase(it->second.uuid);
    push_event(event);
    g.history += "anchor erased\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeQuerySpaces(XrSession session, const XrSpaceQueryInfoBaseHeaderFB* header,
                                       XrAsyncRequestIdFB* request) {
    FA_XR_ENTER("xrQuerySpacesFB");
    if (!find(to_id(session), Kind::Session, "xrQuerySpacesFB") || !header || !request) return XR_ERROR_HANDLE_INVALID;
    typed(header->type, XR_TYPE_SPACE_QUERY_INFO_FB, "XrSpaceQueryInfoFB");
    const auto* info = reinterpret_cast<const XrSpaceQueryInfoFB*>(header);
    const auto* filter = reinterpret_cast<const XrSpaceUuidFilterInfoFB*>(info->filter);
    if (!filter || filter->uuidCount != 1) return XR_ERROR_VALIDATION_FAILURE;
    typed(filter->type, XR_TYPE_SPACE_UUID_FILTER_INFO_FB, "XrSpaceUuidFilterInfoFB");
    *request = g.nextHandle++;
    const std::string uuid = bytes_of(filter->uuids[0]);
    const bool fails = option("anchorQueryFails", 0) != 0;
    if (!fails && g.savedAnchors.count(uuid) != 0) {
        g.anchorQueries[*request] = uuid;
        XrEventDataSpaceQueryResultsAvailableFB available{};
        available.type = XR_TYPE_EVENT_DATA_SPACE_QUERY_RESULTS_AVAILABLE_FB;
        available.requestId = *request;
        push_event(available);
    }
    XrEventDataSpaceQueryCompleteFB done{};
    done.type = XR_TYPE_EVENT_DATA_SPACE_QUERY_COMPLETE_FB;
    done.requestId = *request;
    if (fails) done.result = XR_ERROR_RUNTIME_FAILURE;
    push_event(done);
    g.history += "anchors asked\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeRetrieveSpaceQueryResults(XrSession session, XrAsyncRequestIdFB request,
                                                     XrSpaceQueryResultsFB* out) {
    FA_XR_ENTER("xrRetrieveSpaceQueryResultsFB");
    if (!find(to_id(session), Kind::Session, "xrRetrieveSpaceQueryResultsFB")) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_SPACE_QUERY_RESULTS_FB, "XrSpaceQueryResultsFB");
    const auto it = g.anchorQueries.find(request);
    out->resultCountOutput = it == g.anchorQueries.end() ? 0 : 1;
    if (out->resultCapacityInput == 0 || it == g.anchorQueries.end()) return XR_SUCCESS;
    // A loaded anchor cannot be located, saved or erased until it is told to be.
    out->results[0].space =
        to_handle<XrSpace>(make_anchor_space({g.savedAnchors[it->second], it->second, false, false}));
    out->results[0].uuid = uuid_of(it->second);
    g.anchorQueries.erase(it);
    return XR_SUCCESS;
}
