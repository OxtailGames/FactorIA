// XR_META_environment_depth, part of fake_runtime.cpp: one provider and its swapchain of three images, measured from the
// head. Options: "depth" 0 (the system does not measure), "depthHands" 0 (it cannot leave the hands out),
// "depthWidth" (of the square images, 64), "depthNotAvailable" (nothing to hand out yet), "depthNoWidth" (views whose
// angles leave the picture no width).

bool g_depthRunning = false;
std::uint32_t g_depthNext = 0;

XrResult FA_XRAPI_CALL fakeCreateDepthProvider(XrSession session, const XrEnvironmentDepthProviderCreateInfoMETA* info,
                                               XrEnvironmentDepthProviderMETA* out) {
    FA_XR_ENTER("xrCreateEnvironmentDepthProviderMETA");
    if (!find(to_id(session), Kind::Session, "xrCreateEnvironmentDepthProviderMETA") || !out)
        return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ENVIRONMENT_DEPTH_PROVIDER_CREATE_INFO_META, "XrEnvironmentDepthProviderCreateInfoMETA");
    *out = to_handle<XrEnvironmentDepthProviderMETA>(make_object(Kind::DepthProvider));
    g_depthRunning = false;
    g_depthNext = 0;
    g.history += "depth provider created\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroyDepthProvider(XrEnvironmentDepthProviderMETA provider) {
    FA_XR_ENTER("xrDestroyEnvironmentDepthProviderMETA");
    if (!find(to_id(provider), Kind::DepthProvider, "xrDestroyEnvironmentDepthProviderMETA"))
        return XR_ERROR_HANDLE_INVALID;
    g.objects.erase(to_id(provider));
    g_depthRunning = false;
    g.history += "depth provider destroyed\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeStartDepth(XrEnvironmentDepthProviderMETA provider) {
    FA_XR_ENTER("xrStartEnvironmentDepthProviderMETA");
    if (!find(to_id(provider), Kind::DepthProvider, "xrStartEnvironmentDepthProviderMETA"))
        return XR_ERROR_HANDLE_INVALID;
    g_depthRunning = true;
    g.history += "depth started\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeStopDepth(XrEnvironmentDepthProviderMETA provider) {
    FA_XR_ENTER("xrStopEnvironmentDepthProviderMETA");
    if (!find(to_id(provider), Kind::DepthProvider, "xrStopEnvironmentDepthProviderMETA"))
        return XR_ERROR_HANDLE_INVALID;
    g_depthRunning = false;
    g.history += "depth stopped\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeCreateDepthSwapchain(XrEnvironmentDepthProviderMETA provider,
                                                const XrEnvironmentDepthSwapchainCreateInfoMETA* info,
                                                XrEnvironmentDepthSwapchainMETA* out) {
    FA_XR_ENTER("xrCreateEnvironmentDepthSwapchainMETA");
    if (!find(to_id(provider), Kind::DepthProvider, "xrCreateEnvironmentDepthSwapchainMETA") || !out)
        return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ENVIRONMENT_DEPTH_SWAPCHAIN_CREATE_INFO_META,
          "XrEnvironmentDepthSwapchainCreateInfoMETA");
    *out = to_handle<XrEnvironmentDepthSwapchainMETA>(make_object(Kind::DepthSwapchain));
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroyDepthSwapchain(XrEnvironmentDepthSwapchainMETA chain) {
    FA_XR_ENTER("xrDestroyEnvironmentDepthSwapchainMETA");
    if (!find(to_id(chain), Kind::DepthSwapchain, "xrDestroyEnvironmentDepthSwapchainMETA"))
        return XR_ERROR_HANDLE_INVALID;
    g.objects.erase(to_id(chain));
    g.history += "depth images destroyed\n";
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetDepthSwapchainState(XrEnvironmentDepthSwapchainMETA chain,
                                                  XrEnvironmentDepthSwapchainStateMETA* out) {
    FA_XR_ENTER("xrGetEnvironmentDepthSwapchainStateMETA");
    if (!find(to_id(chain), Kind::DepthSwapchain, "xrGetEnvironmentDepthSwapchainStateMETA"))
        return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_ENVIRONMENT_DEPTH_SWAPCHAIN_STATE_META, "XrEnvironmentDepthSwapchainStateMETA");
    out->width = out->height = static_cast<std::uint32_t>(option("depthWidth", 64));
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeEnumerateDepthImages(XrEnvironmentDepthSwapchainMETA chain, std::uint32_t capacity,
                                                std::uint32_t* count, XrSwapchainImageBaseHeader* out) {
    FA_XR_ENTER("xrEnumerateEnvironmentDepthSwapchainImagesMETA");
    if (!find(to_id(chain), Kind::DepthSwapchain, "xrEnumerateEnvironmentDepthSwapchainImagesMETA"))
        return XR_ERROR_HANDLE_INVALID;
    *count = kImages;
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < kImages) return XR_ERROR_SIZE_INSUFFICIENT;
    auto* images = reinterpret_cast<fa_xr_fake::SwapchainImageFake*>(out);
    for (std::uint32_t i = 0; i < kImages; ++i) {
        if (images[i].type != fa_xr_fake::kSwapchainImageType) violation("structure_type:depth image");
        images[i].image = 200 + i;
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeAcquireDepthImage(XrEnvironmentDepthProviderMETA provider,
                                             const XrEnvironmentDepthImageAcquireInfoMETA* info,
                                             XrEnvironmentDepthImageMETA* out) {
    FA_XR_ENTER("xrAcquireEnvironmentDepthImageMETA");
    if (!find(to_id(provider), Kind::DepthProvider, "xrAcquireEnvironmentDepthImageMETA"))
        return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_ACQUIRE_INFO_META, "XrEnvironmentDepthImageAcquireInfoMETA");
    typed(out->type, XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_META, "XrEnvironmentDepthImageMETA");
    for (const XrEnvironmentDepthImageViewMETA& view : out->views)
        typed(view.type, XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_VIEW_META, "XrEnvironmentDepthImageViewMETA");
    if (!g_depthRunning || !g.frameBegun) {
        violation("depth_acquired_outside_a_frame_or_stopped");
        return XR_ERROR_CALL_ORDER_INVALID;
    }
    if (option("depthNotAvailable", 0) != 0) return XR_ENVIRONMENT_DEPTH_NOT_AVAILABLE_META;
    out->swapchainIndex = g_depthNext;
    g_depthNext = (g_depthNext + 1) % kImages;
    out->nearZ = 0.1f;
    out->farZ = INFINITY;  // no far plane, as headsets give it
    for (int eye = 0; eye < 2; ++eye) {
        XrEnvironmentDepthImageViewMETA& view = out->views[eye];
        view.fov = {-1.0f, 1.0f, 0.8f, -0.8f};
        if (option("depthNoWidth", 0) != 0) view.fov.angleRight = view.fov.angleLeft;
        view.pose = {{0, 0, 0, 1}, {eye == 0 ? -0.03f : 0.03f, kEyeHeight, 0}};
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeSetDepthHandRemoval(XrEnvironmentDepthProviderMETA provider,
                                               const XrEnvironmentDepthHandRemovalSetInfoMETA* info) {
    FA_XR_ENTER("xrSetEnvironmentDepthHandRemovalMETA");
    if (!find(to_id(provider), Kind::DepthProvider, "xrSetEnvironmentDepthHandRemovalMETA"))
        return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_ENVIRONMENT_DEPTH_HAND_REMOVAL_SET_INFO_META,
          "XrEnvironmentDepthHandRemovalSetInfoMETA");
    g.history += info->enabled ? "depth leaves the hands out\n" : "depth keeps the hands\n";
    return XR_SUCCESS;
}
