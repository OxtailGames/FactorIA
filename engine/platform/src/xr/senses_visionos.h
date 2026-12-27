// ARKit's providers of a headset session besides the device's pose (compositor_host_visionos.mm uses it): the hands,
// the room's planes and meshes, the light, the world anchors and the spatial controllers. Only for the visionOS SDK.
#pragma once

#import <ARKit/ARKit.h>
#import <Metal/Metal.h>

#include <array>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

#include "xr/xr_compositor.h"

namespace fa::xr::compositor {

inline Mat4 matrix(simd_float4x4 from) {
    Mat4 out;
    static_assert(sizeof(out.m) == sizeof(from));
    std::memcpy(out.m, &from, sizeof(out.m));  // both are four columns of four floats
    return out;
}

// Every method is the game thread's. A provider runs from the first start() of its sense, once the player has said yes
// where visionOS asks; what the providers tell arrives on queues of their own.
class Senses final : public vision::AnchorPlatform {
public:
    explicit Senses(id<MTLDevice> device);
    ~Senses() override;

    Access access(Sense sense) const;
    void start(Sense sense);
    // The device's world tracking, before its session runs: the anchors are its.
    void attach(ar_world_tracking_provider_t world);
    // Ends the session: the providers stop and what they told is forgotten. The player's answers stay.
    void stop();

    void sample(i64 time, std::array<vision::RawHand, 2>& hands, std::array<vision::RawController, 2>& controllers);
    real_room::RoomPtr room(Vec3 centre) const;
    real_light::Estimate light() const;
    std::vector<vision::AnchorEvent> take_anchor_events();
    void haptic(Hand hand, float amplitude, float seconds, float frequency);
    void stop_haptics(Hand hand);

    void add(std::uint32_t serial, const Mat4& originFromAnchor) override;
    void list(std::uint32_t serial) override;
    void remove(std::uint32_t serial, const std::string& id) override;

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa::xr::compositor
