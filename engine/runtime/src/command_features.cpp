#include "fa/runtime/command_features.h"

#include <array>

namespace fa {

namespace {

constexpr std::array kTable = {
    // The development commands: session reports, layout and picture inspection, the input recorder, test runners.
    CommandFeature{"game.screenshot", Feature::DevCommands},
    CommandFeature{"input.record", Feature::DevCommands},
    CommandFeature{"net.call", Feature::DevCommands},
    CommandFeature{"net.command", Feature::DevCommands},
    CommandFeature{"net.discover", Feature::DevCommands},
    CommandFeature{"net.host", Feature::DevCommands},
    CommandFeature{"net.info", Feature::DevCommands},
    CommandFeature{"net.join", Feature::DevCommands},
    CommandFeature{"net.leave", Feature::DevCommands},
    CommandFeature{"net.lobby.", Feature::DevCommands},
    CommandFeature{"net.quick_match", Feature::DevCommands},
    CommandFeature{"net.replay_save", Feature::DevCommands},
    CommandFeature{"net.set_owner", Feature::DevCommands},
    CommandFeature{"net.simulate", Feature::DevCommands},
    CommandFeature{"net.stats", Feature::DevCommands},
    CommandFeature{"net.sync_test", Feature::DevCommands},
    CommandFeature{"play.report", Feature::DevCommands},
    CommandFeature{"play.sessions", Feature::DevCommands},
    CommandFeature{"project.test", Feature::DevCommands},
    CommandFeature{"render.inspect", Feature::DevCommands},
    CommandFeature{"render.pick", Feature::DevCommands},
    CommandFeature{"ui.check_layout", Feature::DevCommands},
    // Compute shaders.
    CommandFeature{"compute.", Feature::ComputeShaders},
    // Songs and sound-effect patches synthesised at run time.
    CommandFeature{"audio.music", Feature::GenerativeAudio},
    CommandFeature{"audio.music_state", Feature::GenerativeAudio},
    // The big-world streaming of M75 (floating origin, streamed cells).
    CommandFeature{"world.", Feature::Terrain},
    // 3D navigation (nav.find_tile_path(s) and nav.flow_field are 2D tile navigation and stay).
    CommandFeature{"nav.bake", Feature::Physics3D},
    CommandFeature{"nav.find_path", Feature::Physics3D},
    CommandFeature{"nav.find_paths", Feature::Physics3D},
    CommandFeature{"nav.info", Feature::Physics3D},
    // The vehicle.* commands of a game drive Vehicles with the 3D solver (vehicle.create, a tool command, is not gated).
    CommandFeature{"vehicle.info", Feature::Physics3D},
    CommandFeature{"vehicle.set", Feature::Physics3D},
    // spline.connect adds a SplineJunction, a component that draws a 3D mesh.
    CommandFeature{"spline.connect", Feature::Mesh3D},
    // water.sample asks the Water component, which needs Mesh3D.
    CommandFeature{"water.sample", Feature::Mesh3D},
    // water.ripple queues a ripple of the 3D water renderer.
    CommandFeature{"water.ripple", Feature::Mesh3D},
    // The voxel.* commands of the game dig into a VoxelVolume, a 3D mesh (the voxel.* DOCUMENT commands of the tools are not gated).
    CommandFeature{"voxel.get_at", Feature::Mesh3D},
    CommandFeature{"voxel.set_at", Feature::Mesh3D},
    CommandFeature{"voxel.dig", Feature::Mesh3D},
    CommandFeature{"voxel.fill_sphere", Feature::Mesh3D},
    CommandFeature{"voxel.raycast", Feature::Mesh3D},
    // The Crowd commands move agents drawn as 3D models. (crowd.budget is not here: it only reads the project.)
    CommandFeature{"crowd.spawn", Feature::Mesh3D},
    CommandFeature{"crowd.clear", Feature::Mesh3D},
    CommandFeature{"crowd.set_goal", Feature::Mesh3D},
    CommandFeature{"crowd.info", Feature::Mesh3D},
    // anim3d.motion_debug describes a MotionMatcher, which poses a 3D model.
    CommandFeature{"anim3d.motion_debug", Feature::Mesh3D},
    // The fake platform's controls and the services behind them.
    CommandFeature{"platform.", Feature::PlatformServices},
    // The headset's runtime (OpenXR), which no playable ad opens.
    CommandFeature{"xr.", Feature::XR},
};

}  // namespace

std::span<const CommandFeature> command_features() { return std::span<const CommandFeature>(kTable); }

bool command_feature_of(std::string_view name, Feature& out) {
    const CommandFeature* best = nullptr;
    for (const CommandFeature& e : kTable) {
        if (e.name == name) {
            out = e.feature;
            return true;
        }
        if (e.name.back() == '.' && name.substr(0, e.name.size()) == e.name &&
            (best == nullptr || e.name.size() > best->name.size()))
            best = &e;
    }
    if (best == nullptr) return false;
    out = best->feature;
    return true;
}

}  // namespace fa
