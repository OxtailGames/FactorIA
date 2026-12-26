// The input functions of the simulated runtime, included by fake_runtime.cpp inside its anonymous namespace. It keeps
// its own table of what each interaction profile has, written from the specification and never from the engine's: a
// suggestion with one path the profile does not have is refused whole, as a real runtime does.

// XrResult values the engine never names.
constexpr XrResult kPathInvalid = static_cast<XrResult>(-19);
constexpr XrResult kPathUnsupported = static_cast<XrResult>(-22);
constexpr XrResult kActionTypeMismatch = static_cast<XrResult>(-27);
constexpr XrResult kNameDuplicated = static_cast<XrResult>(-44);
constexpr XrResult kNotAttached = static_cast<XrResult>(-46);
constexpr XrResult kAlreadyAttached = static_cast<XrResult>(-48);

const std::string kLeftHand = "/user/hand/left", kRightHand = "/user/hand/right";
const std::string kGazePath = "/user/eyes_ext/input/gaze_ext/pose";

const std::string& path_text(XrPath path) {
    static const std::string none;
    return path == 0 || path > g.input.paths.size() ? none : g.input.paths[static_cast<std::size_t>(path - 1)];
}

XrPath path_id(const std::string& text) {
    for (std::size_t i = 0; i < g.input.paths.size(); ++i)
        if (g.input.paths[i] == text) return i + 1;
    g.input.paths.push_back(text);
    return g.input.paths.size();
}

// The rules of the specification for a path's text.
bool well_formed(const std::string& text) {
    if (text.size() < 2 || text.size() >= XR_MAX_PATH_LENGTH || text.front() != '/' || text.back() == '/') return false;
    std::string segment;
    for (std::size_t i = 1; i <= text.size(); ++i) {
        if (i == text.size() || text[i] == '/') {
            if (segment.empty() || segment.find_first_not_of('.') == std::string::npos) return false;
            segment.clear();
            continue;
        }
        const char c = text[i];
        if (!((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.')) return false;
        segment += c;
    }
    return true;
}

bool name_ok(const std::string& name) {
    return !name.empty() && name.find_first_not_of("abcdefghijklmnopqrstuvwxyz0123456789-_.") == std::string::npos;
}

// The components of one hand of a profile; empty for a profile this runtime does not know.
std::set<std::string> components(const std::string& profile, bool left) {
    std::set<std::string> out;
    const auto add = [&](std::initializer_list<const char*> list) {
        for (const char* item : list) out.insert(item);
    };
    const bool touch = profile == "/interaction_profiles/oculus/touch_controller" ||
                       (profile == "/interaction_profiles/facebook/touch_controller_pro" &&
                        g.enabled.count("XR_FB_touch_controller_pro") != 0) ||
                       (profile == "/interaction_profiles/meta/touch_controller_plus" &&
                        g.enabled.count("XR_META_touch_controller_plus") != 0);
    if (profile == "/interaction_profiles/khr/simple_controller") {
        add({"/input/select/click", "/input/menu/click"});
    } else if (touch) {
        add({"/input/squeeze/value", "/input/trigger/value", "/input/trigger/touch", "/input/thumbstick",
             "/input/thumbstick/x", "/input/thumbstick/y", "/input/thumbstick/click", "/input/thumbstick/touch",
             "/input/thumbrest/touch"});
        if (left)
            add({"/input/x/click", "/input/x/touch", "/input/y/click", "/input/y/touch", "/input/menu/click"});
        else
            add({"/input/a/click", "/input/a/touch", "/input/b/click", "/input/b/touch", "/input/system/click"});
    } else if (profile == "/interaction_profiles/valve/index_controller") {
        add({"/input/system/click", "/input/system/touch", "/input/a/click", "/input/a/touch", "/input/b/click",
             "/input/b/touch", "/input/squeeze/value", "/input/squeeze/force", "/input/trigger/click",
             "/input/trigger/value", "/input/trigger/touch", "/input/thumbstick", "/input/thumbstick/x",
             "/input/thumbstick/y", "/input/thumbstick/click", "/input/thumbstick/touch", "/input/trackpad",
             "/input/trackpad/x", "/input/trackpad/y", "/input/trackpad/force", "/input/trackpad/touch"});
    } else if (profile == "/interaction_profiles/htc/vive_controller") {
        add({"/input/system/click", "/input/squeeze/click", "/input/menu/click", "/input/trigger/click",
             "/input/trigger/value", "/input/trackpad", "/input/trackpad/x", "/input/trackpad/y",
             "/input/trackpad/click", "/input/trackpad/touch"});
    } else if (profile == "/interaction_profiles/microsoft/motion_controller") {
        add({"/input/menu/click", "/input/squeeze/click", "/input/trigger/value", "/input/thumbstick",
             "/input/thumbstick/x", "/input/thumbstick/y", "/input/thumbstick/click", "/input/trackpad",
             "/input/trackpad/x", "/input/trackpad/y", "/input/trackpad/click", "/input/trackpad/touch"});
    } else {
        return out;
    }
    add({"/input/grip/pose", "/input/aim/pose", "/output/haptic"});
    return out;
}

bool type_fits(XrActionType type, const std::string& component) {
    const auto ends = [&](const char* tail) {
        const std::string t = tail;
        return component.size() >= t.size() && component.compare(component.size() - t.size(), t.size(), t) == 0;
    };
    const bool pose = ends("/pose"), haptic = ends("/haptic"), vector = ends("/thumbstick") || ends("/trackpad");
    switch (type) {
        case XR_ACTION_TYPE_POSE_INPUT: return pose;
        case XR_ACTION_TYPE_VIBRATION_OUTPUT: return haptic;
        case XR_ACTION_TYPE_VECTOR2F_INPUT: return vector;
        default: return !pose && !haptic && !vector;
    }
}

XrResult FA_XRAPI_CALL fakeStringToPath(XrInstance instance, const char* text, XrPath* out) {
    FA_XR_ENTER("xrStringToPath");
    if (!find(to_id(instance), Kind::Instance, "xrStringToPath")) return XR_ERROR_HANDLE_INVALID;
    if (!well_formed(text)) {
        violation(std::string("path_malformed:") + text);
        return kPathInvalid;
    }
    *out = path_id(text);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakePathToString(XrInstance instance, XrPath path, std::uint32_t capacity, std::uint32_t* count,
                                        char* buffer) {
    FA_XR_ENTER("xrPathToString");
    if (!find(to_id(instance), Kind::Instance, "xrPathToString")) return XR_ERROR_HANDLE_INVALID;
    const std::string& text = path_text(path);
    if (text.empty()) return kPathInvalid;
    *count = static_cast<std::uint32_t>(text.size() + 1);
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < *count) return XR_ERROR_SIZE_INSUFFICIENT;
    std::memcpy(buffer, text.c_str(), *count);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeCreateActionSet(XrInstance instance, const XrActionSetCreateInfo* info, XrActionSet* out) {
    FA_XR_ENTER("xrCreateActionSet");
    if (!find(to_id(instance), Kind::Instance, "xrCreateActionSet")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ACTION_SET_CREATE_INFO, "XrActionSetCreateInfo");
    if (!name_ok(info->actionSetName) || info->localizedActionSetName[0] == '\0') violation("action_set_name");
    *out = to_handle<XrActionSet>(make_object(Kind::ActionSet));
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroyActionSet(XrActionSet set) {
    FA_XR_ENTER("xrDestroyActionSet");
    const std::uint64_t id = to_id(set);
    if (!find(id, Kind::ActionSet, "xrDestroyActionSet")) return XR_ERROR_HANDLE_INVALID;
    for (auto it = g.input.actions.begin(); it != g.input.actions.end();) {
        if (it->second.set == id) {
            g.objects.erase(it->first);
            it = g.input.actions.erase(it);
        } else {
            ++it;
        }
    }
    g.objects.erase(id);
    g.input.suggested.clear();
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeCreateAction(XrActionSet set, const XrActionCreateInfo* info, XrAction* out) {
    FA_XR_ENTER("xrCreateAction");
    if (!find(to_id(set), Kind::ActionSet, "xrCreateAction")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ACTION_CREATE_INFO, "XrActionCreateInfo");
    if (g.input.attached) return kAlreadyAttached;
    if (!name_ok(info->actionName) || info->localizedActionName[0] == '\0') violation("action_name");
    for (const auto& [handle, action] : g.input.actions)
        if (action.name == info->actionName) return kNameDuplicated;
    fa_xr_fake::FakeAction action;
    action.name = info->actionName;
    action.type = info->actionType;
    action.set = to_id(set);
    for (std::uint32_t i = 0; i < info->countSubactionPaths; ++i) action.subactions.insert(info->subactionPaths[i]);
    const std::uint64_t id = make_object(Kind::Action);
    g.input.actions[id] = std::move(action);
    *out = to_handle<XrAction>(id);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeSuggestInteractionProfileBindings(XrInstance instance,
                                                             const XrInteractionProfileSuggestedBinding* info) {
    FA_XR_ENTER("xrSuggestInteractionProfileBindings");
    if (!find(to_id(instance), Kind::Instance, "xrSuggestInteractionProfileBindings")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_INTERACTION_PROFILE_SUGGESTED_BINDING, "XrInteractionProfileSuggestedBinding");
    if (g.input.attached) return kAlreadyAttached;
    if (info->countSuggestedBindings == 0) return XR_ERROR_VALIDATION_FAILURE;
    const std::string profile = path_text(info->interactionProfile);
    const bool eyes = profile == "/interaction_profiles/ext/eye_gaze_interaction";
    std::vector<std::pair<std::uint64_t, std::string>> accepted;
    for (std::uint32_t i = 0; i < info->countSuggestedBindings; ++i) {
        const XrActionSuggestedBinding& binding = info->suggestedBindings[i];
        const auto action = g.input.actions.find(to_id(binding.action));
        if (action == g.input.actions.end()) {
            violation("handle_invalid:xrSuggestInteractionProfileBindings");
            return XR_ERROR_HANDLE_INVALID;
        }
        const std::string path = path_text(binding.binding);
        std::string component;
        bool known = false;
        if (eyes) {
            known = path == kGazePath && g.enabled.count("XR_EXT_eye_gaze_interaction") != 0;
            component = path;
        } else {
            const bool left = path.rfind(kLeftHand + "/", 0) == 0;
            if (left || path.rfind(kRightHand + "/", 0) == 0) {
                component = path.substr(left ? kLeftHand.size() : kRightHand.size());
                known = components(profile, left).count(component) != 0;
            }
        }
        if (!known) {
            violation("path_unsupported:" + profile + " " + path);
            return kPathUnsupported;
        }
        if (!type_fits(action->second.type, component)) {
            violation("binding_type:" + profile + " " + action->second.name + " " + path);
            return kActionTypeMismatch;
        }
        accepted.emplace_back(action->first, path);
    }
    g.input.suggested[profile] = std::move(accepted);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeAttachSessionActionSets(XrSession session, const XrSessionActionSetsAttachInfo* info) {
    FA_XR_ENTER("xrAttachSessionActionSets");
    if (!find(to_id(session), Kind::Session, "xrAttachSessionActionSets")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SESSION_ACTION_SETS_ATTACH_INFO, "XrSessionActionSetsAttachInfo");
    if (g.input.attached) {
        violation("actions_attached_twice");
        return kAlreadyAttached;
    }
    if (info->countActionSets != 1 || !find(to_id(info->actionSets[0]), Kind::ActionSet, "xrAttachSessionActionSets"))
        return XR_ERROR_VALIDATION_FAILURE;
    g.input.attached = true;
    g.input.attachedSet = to_id(info->actionSets[0]);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetCurrentInteractionProfile(XrSession session, XrPath hand,
                                                        XrInteractionProfileState* out) {
    FA_XR_ENTER("xrGetCurrentInteractionProfile");
    if (!find(to_id(session), Kind::Session, "xrGetCurrentInteractionProfile")) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_INTERACTION_PROFILE_STATE, "XrInteractionProfileState");
    if (!g.input.attached) return kNotAttached;
    const std::string which = path_text(hand);
    if (which != kLeftHand && which != kRightHand) return XR_ERROR_VALIDATION_FAILURE;
    const std::string& profile = g.input.profile[which == kLeftHand ? 0 : 1];
    out->interactionProfile = profile.empty() ? 0 : path_id(profile);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeSyncActions(XrSession session, const XrActionsSyncInfo* info) {
    FA_XR_ENTER("xrSyncActions");
    if (!find(to_id(session), Kind::Session, "xrSyncActions")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ACTIONS_SYNC_INFO, "XrActionsSyncInfo");
    if (g.lost) return lost_result();
    if (!g.input.attached || info->countActiveActionSets != 1 ||
        to_id(info->activeActionSets[0].actionSet) != g.input.attachedSet) {
        violation("sync_set_not_attached");
        return kNotAttached;
    }
    g.input.synced = g.sessionState == XR_SESSION_STATE_FOCUSED;
    return g.input.synced ? XR_SUCCESS : XR_SESSION_NOT_FOCUSED;
}

// The components of the current profile of `hand` bound to an action; empty: the action is inactive for that hand.
std::vector<std::string> bound_components(std::uint64_t action, int hand) {
    std::vector<std::string> out;
    const std::string& profile = g.input.profile[static_cast<std::size_t>(hand)];
    const std::string prefix = (hand == 0 ? kLeftHand : kRightHand) + "/";
    const auto it = g.input.suggested.find(profile);
    if (it == g.input.suggested.end()) return out;
    for (const auto& [handle, path] : it->second)
        if (handle == action && path.rfind(prefix, 0) == 0) out.push_back(path.substr(prefix.size() - 1));
    return out;
}

// Whether the state of `get` is active, and the largest of its bound values.
XrResult read_action(XrSession session, const XrActionStateGetInfo* get, XrActionType type, const char* function,
                     bool& active, std::array<float, 2>& value) {
    if (!find(to_id(session), Kind::Session, function)) return XR_ERROR_HANDLE_INVALID;
    typed(get->type, XR_TYPE_ACTION_STATE_GET_INFO, "XrActionStateGetInfo");
    const auto action = g.input.actions.find(to_id(get->action));
    if (action == g.input.actions.end()) return XR_ERROR_HANDLE_INVALID;
    if (!g.input.attached) return kNotAttached;
    if (action->second.type != type) {
        violation("state_type:" + action->second.name);
        return kActionTypeMismatch;
    }
    if (action->second.subactions.count(get->subactionPath) == 0) {
        violation("state_subaction:" + action->second.name);
        return XR_ERROR_VALIDATION_FAILURE;
    }
    const int hand = path_text(get->subactionPath) == kLeftHand ? 0 : 1;
    const std::vector<std::string> bound = bound_components(action->first, hand);
    active = g.input.synced && g.sessionState == XR_SESSION_STATE_FOCUSED && !bound.empty();
    value = {0, 0};
    if (!active) return XR_SUCCESS;
    const auto& values = g.input.values[static_cast<std::size_t>(hand)];
    for (const std::string& component : bound) {
        const auto it = values.find(component);
        if (it == values.end()) continue;
        if (type == XR_ACTION_TYPE_VECTOR2F_INPUT)
            value = it->second;
        else
            value[0] = std::max(value[0], it->second[0]);
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetActionStateBoolean(XrSession session, const XrActionStateGetInfo* get,
                                                 XrActionStateBoolean* out) {
    FA_XR_ENTER("xrGetActionStateBoolean");
    typed(out->type, XR_TYPE_ACTION_STATE_BOOLEAN, "XrActionStateBoolean");
    bool active = false;
    std::array<float, 2> value{};
    const XrResult r = read_action(session, get, XR_ACTION_TYPE_BOOLEAN_INPUT, "xrGetActionStateBoolean", active, value);
    out->isActive = active ? 1 : 0;
    out->currentState = value[0] > 0.5f ? 1 : 0;
    return r;
}

XrResult FA_XRAPI_CALL fakeGetActionStateFloat(XrSession session, const XrActionStateGetInfo* get,
                                               XrActionStateFloat* out) {
    FA_XR_ENTER("xrGetActionStateFloat");
    typed(out->type, XR_TYPE_ACTION_STATE_FLOAT, "XrActionStateFloat");
    bool active = false;
    std::array<float, 2> value{};
    const XrResult r = read_action(session, get, XR_ACTION_TYPE_FLOAT_INPUT, "xrGetActionStateFloat", active, value);
    out->isActive = active ? 1 : 0;
    out->currentState = value[0];
    return r;
}

XrResult FA_XRAPI_CALL fakeGetActionStateVector2f(XrSession session, const XrActionStateGetInfo* get,
                                                  XrActionStateVector2f* out) {
    FA_XR_ENTER("xrGetActionStateVector2f");
    typed(out->type, XR_TYPE_ACTION_STATE_VECTOR2F, "XrActionStateVector2f");
    bool active = false;
    std::array<float, 2> value{};
    const XrResult r =
        read_action(session, get, XR_ACTION_TYPE_VECTOR2F_INPUT, "xrGetActionStateVector2f", active, value);
    out->isActive = active ? 1 : 0;
    out->currentState = {value[0], value[1]};
    return r;
}

XrResult FA_XRAPI_CALL fakeGetActionStatePose(XrSession session, const XrActionStateGetInfo* get,
                                              XrActionStatePose* out) {
    FA_XR_ENTER("xrGetActionStatePose");
    typed(out->type, XR_TYPE_ACTION_STATE_POSE, "XrActionStatePose");
    bool active = false;
    std::array<float, 2> value{};
    const XrResult r = read_action(session, get, XR_ACTION_TYPE_POSE_INPUT, "xrGetActionStatePose", active, value);
    out->isActive = active ? 1 : 0;
    return r;
}

XrResult FA_XRAPI_CALL fakeCreateActionSpace(XrSession session, const XrActionSpaceCreateInfo* info, XrSpace* out) {
    FA_XR_ENTER("xrCreateActionSpace");
    if (!find(to_id(session), Kind::Session, "xrCreateActionSpace")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ACTION_SPACE_CREATE_INFO, "XrActionSpaceCreateInfo");
    const auto action = g.input.actions.find(to_id(info->action));
    if (action == g.input.actions.end() || action->second.type != XR_ACTION_TYPE_POSE_INPUT)
        return XR_ERROR_HANDLE_INVALID;
    const std::uint64_t id = make_object(Kind::Space);
    g.objects[id].action = action->first;
    g.objects[id].hand = info->subactionPath == 0 ? 2 : (path_text(info->subactionPath) == kLeftHand ? 0 : 1);
    *out = to_handle<XrSpace>(id);
    return XR_SUCCESS;
}

XrPosef fake_pose(const float position[3], float yawDegrees) {
    const float half = yawDegrees * 3.14159265f / 360.0f;
    XrPosef pose{};
    pose.orientation = sized({0.0f, std::sin(half), 0.0f, std::cos(half)});
    pose.position = {position[0], position[1], position[2]};
    return pose;
}

XrFlags64 flags_of(int level) {
    if (level <= 0) return 0;
    XrFlags64 flags = XR_SPACE_LOCATION_ORIENTATION_VALID_BIT | XR_SPACE_LOCATION_POSITION_VALID_BIT;
    if (level > 1)
        flags |= XR_SPACE_LOCATION_ORIENTATION_TRACKED_BIT | XR_SPACE_LOCATION_POSITION_TRACKED_BIT;
    return flags;
}

// xrLocateSpace of an action space. The aim pose is 5 cm in front of the grip pose.
void locate_action_space(const Object& space, XrSpaceLocation& out) {
    bool aim = false, active = false;
    if (space.hand == 2) {
        const auto it = g.input.suggested.find("/interaction_profiles/ext/eye_gaze_interaction");
        active = it != g.input.suggested.end() && !it->second.empty() && it->second.front().first == space.action;
    } else {
        const std::vector<std::string> bound = bound_components(space.action, space.hand);
        active = !bound.empty();
        aim = active && bound.front() == "/input/aim/pose";
    }
    active = active && g.input.synced && g.sessionState == XR_SESSION_STATE_FOCUSED;
    const fa_xr_fake::FakePose& pose = g.input.poses[static_cast<std::size_t>(space.hand)];
    out.locationFlags = active ? flags_of(pose.flags) : 0;
    out.pose = fake_pose(pose.position, pose.yaw);
    if (aim) out.pose.position.z -= 0.05f;
    if (auto* velocity = static_cast<XrSpaceVelocity*>(out.next)) {
        if (!typed(velocity->type, XR_TYPE_SPACE_VELOCITY, "XrSpaceVelocity")) return;
        velocity->velocityFlags =
            out.locationFlags != 0 ? (XR_SPACE_VELOCITY_LINEAR_VALID_BIT | XR_SPACE_VELOCITY_ANGULAR_VALID_BIT) : 0;
        velocity->linearVelocity = {pose.velocity[0], pose.velocity[1], pose.velocity[2]};
        velocity->angularVelocity = {0.0f, 1.5f, 0.0f};
    }
}

XrResult haptic_call(XrSession session, const XrHapticActionInfo* info, const char* function, std::string& hand) {
    if (!find(to_id(session), Kind::Session, function)) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_HAPTIC_ACTION_INFO, "XrHapticActionInfo");
    const auto action = g.input.actions.find(to_id(info->action));
    if (action == g.input.actions.end() || action->second.type != XR_ACTION_TYPE_VIBRATION_OUTPUT)
        return kActionTypeMismatch;
    hand = path_text(info->subactionPath) == kLeftHand ? "left" : "right";
    return g.sessionState == XR_SESSION_STATE_FOCUSED ? XR_SUCCESS : XR_SESSION_NOT_FOCUSED;
}

XrResult FA_XRAPI_CALL fakeApplyHapticFeedback(XrSession session, const XrHapticActionInfo* info,
                                               const XrHapticBaseHeader* header) {
    FA_XR_ENTER("xrApplyHapticFeedback");
    std::string hand;
    const XrResult r = haptic_call(session, info, "xrApplyHapticFeedback", hand);
    if (r != XR_SUCCESS) return r;
    typed(header->type, XR_TYPE_HAPTIC_VIBRATION, "XrHapticVibration");
    XrHapticVibration v{};
    std::memcpy(&v, header, sizeof(v));
    if (v.amplitude < 0 || v.amplitude > 1 || (v.duration <= 0 && v.duration != XR_MIN_HAPTIC_DURATION))
        violation("haptic_values");
    char line[128];
    std::snprintf(line, sizeof(line), "%s %.2f %lld %.0f\n", hand.c_str(), static_cast<double>(v.amplitude),
                  static_cast<long long>(v.duration), static_cast<double>(v.frequency));
    g.input.haptics += line;
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeStopHapticFeedback(XrSession session, const XrHapticActionInfo* info) {
    FA_XR_ENTER("xrStopHapticFeedback");
    std::string hand;
    const XrResult r = haptic_call(session, info, "xrStopHapticFeedback", hand);
    if (r == XR_SUCCESS) g.input.haptics += "stop " + hand + "\n";
    return r;
}

XrResult FA_XRAPI_CALL fakeCreateHandTrackerEXT(XrSession session, const XrHandTrackerCreateInfoEXT* info,
                                                XrHandTrackerEXT* out) {
    FA_XR_ENTER("xrCreateHandTrackerEXT");
    if (!find(to_id(session), Kind::Session, "xrCreateHandTrackerEXT")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_HAND_TRACKER_CREATE_INFO_EXT, "XrHandTrackerCreateInfoEXT");
    if (info->hand != XR_HAND_LEFT_EXT && info->hand != XR_HAND_RIGHT_EXT) return XR_ERROR_VALIDATION_FAILURE;
    const std::uint64_t id = make_object(Kind::HandTracker);
    g.objects[id].hand = info->hand == XR_HAND_LEFT_EXT ? 0 : 1;
    if (const auto* source = static_cast<const XrHandTrackingDataSourceInfoEXT*>(info->next)) {
        typed(source->type, XR_TYPE_HAND_TRACKING_DATA_SOURCE_INFO_EXT, "XrHandTrackingDataSourceInfoEXT");
        if (g.enabled.count("XR_EXT_hand_tracking_data_source") == 0)
            violation("chain_without_extension:hand_tracking_data_source");
        if (source->requestedDataSourceCount == 0) return XR_ERROR_VALIDATION_FAILURE;
        g.objects[id].sourced = true;
    }
    *out = to_handle<XrHandTrackerEXT>(id);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroyHandTrackerEXT(XrHandTrackerEXT tracker) {
    FA_XR_ENTER("xrDestroyHandTrackerEXT");
    if (!find(to_id(tracker), Kind::HandTracker, "xrDestroyHandTrackerEXT")) return XR_ERROR_HANDLE_INVALID;
    g.objects.erase(to_id(tracker));
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeLocateHandJointsEXT(XrHandTrackerEXT tracker, const XrHandJointsLocateInfoEXT* info,
                                               XrHandJointLocationsEXT* out) {
    FA_XR_ENTER("xrLocateHandJointsEXT");
    const Object* object = find(to_id(tracker), Kind::HandTracker, "xrLocateHandJointsEXT");
    if (!object || !find(to_id(info->baseSpace), Kind::Space, "xrLocateHandJointsEXT")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_HAND_JOINTS_LOCATE_INFO_EXT, "XrHandJointsLocateInfoEXT");
    typed(out->type, XR_TYPE_HAND_JOINT_LOCATIONS_EXT, "XrHandJointLocationsEXT");
    if (g.lost) return lost_result();
    if (out->jointCount != XR_HAND_JOINT_COUNT_EXT) return XR_ERROR_VALIDATION_FAILURE;
    const std::vector<float>& joints = g.input.joints[static_cast<std::size_t>(object->hand)];
    out->isActive = joints.empty() ? 0 : 1;
    if (joints.empty()) return XR_SUCCESS;
    const float* velocity = g.input.poses[static_cast<std::size_t>(object->hand)].velocity;
    auto* velocities = static_cast<XrHandJointVelocitiesEXT*>(out->next);
    if (velocities && velocities->next) {
        auto* source = static_cast<XrHandTrackingDataSourceStateEXT*>(velocities->next);
        typed(source->type, XR_TYPE_HAND_TRACKING_DATA_SOURCE_STATE_EXT, "XrHandTrackingDataSourceStateEXT");
        if (!object->sourced) return XR_ERROR_VALIDATION_FAILURE;
        source->isActive = 1;
        source->dataSource = static_cast<XrHandTrackingDataSourceEXT>(option("handSource", 1));
    }
    for (std::size_t i = 0; i < XR_HAND_JOINT_COUNT_EXT; ++i) {
        XrHandJointLocationEXT& joint = out->jointLocations[i];
        joint.locationFlags = flags_of(2);
        joint.pose = fake_pose(&joints[i * 3], 0.0f);
        joint.radius = 0.01f;
        if (velocities) {
            velocities->jointVelocities[i].velocityFlags =
                XR_SPACE_VELOCITY_LINEAR_VALID_BIT | XR_SPACE_VELOCITY_ANGULAR_VALID_BIT;
            velocities->jointVelocities[i].linearVelocity = {velocity[0], velocity[1], velocity[2]};
            velocities->jointVelocities[i].angularVelocity = {0.0f, 0.0f, 0.0f};
        }
    }
    return XR_SUCCESS;
}

// What xrGetSystemProperties adds to a chain.
void fill_system_chain(void* next) {
    while (next) {
        const auto type = *static_cast<const XrStructureType*>(next);
        if (type == XR_TYPE_SYSTEM_HAND_TRACKING_PROPERTIES_EXT) {
            auto* hands = static_cast<XrSystemHandTrackingPropertiesEXT*>(next);
            if (g.enabled.count("XR_EXT_hand_tracking") == 0) violation("chain_without_extension:hand_tracking");
            hands->supportsHandTracking = option("handTracking", 1) != 0 ? 1 : 0;
            next = hands->next;
        } else if (type == XR_TYPE_SYSTEM_EYE_GAZE_PROPERTIES_EXT) {
            auto* eyes = static_cast<XrSystemEyeGazeInteractionPropertiesEXT*>(next);
            if (g.enabled.count("XR_EXT_eye_gaze_interaction") == 0) violation("chain_without_extension:eye_gaze");
            eyes->supportsEyeGazeInteraction = option("eyeGaze", 1) != 0 ? 1 : 0;
            next = eyes->next;
        } else if (type == XR_TYPE_SYSTEM_PASSTHROUGH_PROPERTIES_FB) {
            auto* cameras = static_cast<XrSystemPassthroughPropertiesFB*>(next);
            if (g.enabled.count("XR_FB_passthrough") == 0) violation("chain_without_extension:passthrough");
            cameras->supportsPassthrough = option("passthroughCameras", 1) != 0 ? 1 : 0;
            next = const_cast<void*>(cameras->next);
        } else if (type == XR_TYPE_SYSTEM_SPATIAL_ENTITY_PROPERTIES_FB) {
            auto* kept = static_cast<XrSystemSpatialEntityPropertiesFB*>(next);
            if (g.enabled.count("XR_FB_spatial_entity") == 0) violation("chain_without_extension:anchors");
            kept->supportsSpatialEntity = option("anchors", 1) != 0 ? 1 : 0;
            next = const_cast<void*>(kept->next);
        } else if (type == XR_TYPE_SYSTEM_PLANE_DETECTION_PROPERTIES_EXT) {
            auto* planes = static_cast<XrSystemPlaneDetectionPropertiesEXT*>(next);
            if (g.enabled.count("XR_EXT_plane_detection") == 0) violation("chain_without_extension:planes");
            planes->supportedFeatures =
                option("planes", 1) != 0 ? XR_PLANE_DETECTION_CAPABILITY_PLANE_DETECTION_BIT_EXT : 0;
            next = planes->next;
        } else if (type == XR_TYPE_SYSTEM_ENVIRONMENT_DEPTH_PROPERTIES_META) {
            auto* depth = static_cast<XrSystemEnvironmentDepthPropertiesMETA*>(next);
            if (g.enabled.count("XR_META_environment_depth") == 0) violation("chain_without_extension:depth");
            depth->supportsEnvironmentDepth = option("depth", 1) != 0 ? 1 : 0;
            depth->supportsHandRemoval = option("depthHands", 1) != 0 ? 1 : 0;
            next = const_cast<void*>(depth->next);
        } else {
            violation("chain_unknown");
            return;
        }
    }
}

// The test's side.
void control_profile(int hand, const char* profile) {
    std::lock_guard lock(g_mutex);
    g.input.profile[hand == 0 ? 0 : 1] = profile;
    if (g.session == 0) return;
    XrEventDataInteractionProfileChanged event{};
    event.type = XR_TYPE_EVENT_DATA_INTERACTION_PROFILE_CHANGED;
    event.session = to_handle<XrSession>(g.session);
    push_event(event);
}
void control_input(int hand, const char* component, float x, float y) {
    std::lock_guard lock(g_mutex);
    g.input.values[hand == 0 ? 0 : 1][component] = {x, y};
}
void control_pose(int which, const float position[3], float yaw, const float velocity[3], int flags) {
    std::lock_guard lock(g_mutex);
    fa_xr_fake::FakePose& pose = g.input.poses[static_cast<std::size_t>(which < 0 || which > 2 ? 0 : which)];
    std::copy(position, position + 3, pose.position);
    std::copy(velocity, velocity + 3, pose.velocity);
    pose.yaw = yaw;
    pose.flags = flags;
}
void control_joints(int hand, const float* positions) {
    std::lock_guard lock(g_mutex);
    std::vector<float>& joints = g.input.joints[hand == 0 ? 0 : 1];
    if (positions)
        joints.assign(positions, positions + XR_HAND_JOINT_COUNT_EXT * 3);
    else
        joints.clear();
}
const char* control_haptics() {
    static std::string out;
    std::lock_guard lock(g_mutex);
    out = g.input.haptics;
    return out.c_str();
}
const char* control_suggested(const char* profile) {
    static std::string out;
    std::lock_guard lock(g_mutex);
    out.clear();
    const auto it = g.input.suggested.find(profile);
    if (it != g.input.suggested.end())
        for (const auto& [action, path] : it->second) out += g.input.actions[action].name + "=" + path + "\n";
    return out.c_str();
}
