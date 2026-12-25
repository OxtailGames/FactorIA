// ARKit's providers as the plain values of xr_vision.h (senses_visionos.h). Nothing here decides what the game does with
// them: the joints, the planes, the light and the anchors are converted in xr_vision*.cpp, which every platform tests.
#import <CoreHaptics/CoreHaptics.h>
#import <Foundation/Foundation.h>
#import <GameController/GameController.h>
#import <QuartzCore/QuartzCore.h>

#include <algorithm>
#include <cmath>
#include <mutex>
#include <optional>
#include <utility>

#include <uuid/uuid.h>

#include "fa/core/log.h"
#include "xr/senses_visionos.h"

namespace fa::xr::compositor {
namespace {

static_assert(vision::kArkitWrist == static_cast<int>(ar_hand_skeleton_joint_name_wrist));
static_assert(vision::kArkitThumbKnuckle == static_cast<int>(ar_hand_skeleton_joint_name_thumb_knuckle));
static_assert(vision::kArkitIndexMetacarpal == static_cast<int>(ar_hand_skeleton_joint_name_index_finger_metacarpal));
static_assert(vision::kArkitForearmWrist == static_cast<int>(ar_hand_skeleton_joint_name_forearm_wrist));

// What ARKit hands over past these is left out before it is copied.
constexpr std::size_t kMaxVertices = 1u << 17, kMaxIndices = 3u << 17;
constexpr std::size_t kMaxAnchorEvents = 4096, kMaxAccessories = 4;
constexpr std::size_t kProbeSide = 32;

// The kinds of permission visionOS asks for, each with the text the app's Info.plist must have to ask for it.
constexpr std::size_t kKinds = 3;

ar_authorization_type_t kind_type(std::size_t kind) {
    switch (kind) {
        case 0: return ar_authorization_type_hand_tracking;
        case 1: return ar_authorization_type_world_sensing;
        default: return static_cast<ar_authorization_type_t>(1 << 5);  // accessory tracking (visionOS 26)
    }
}

bool described(std::size_t kind) {
    NSString* const keys[kKinds] = {@"NSHandsTrackingUsageDescription", @"NSWorldSensingUsageDescription",
                                    @"NSAccessoryTrackingUsageDescription"};
    return [NSBundle.mainBundle objectForInfoDictionaryKey:keys[kind]] != nil;
}

// What the player has answered, kept while the app runs.
struct Answers {
    std::mutex mutex;
    std::array<Access, kKinds> kinds{Access::NotAsked, Access::NotAsked, Access::NotAsked};
};

// What one session's providers have told: a late callback of an earlier session writes where nobody reads.
struct Results {
    std::mutex mutex;
    std::vector<vision::AnchorEvent> anchors;
    real_light::Estimate light;
    bool lightBusy = false;
    bool ended = false;
    vision::RoomStore room;  // with a lock of its own
};

struct Accessory {
    id accessory = nil;  // ar_accessory_t
    GCController* controller = nil;
};

struct Pads {
    std::mutex mutex;
    std::vector<Accessory> list;
    bool changed = false;
};

// Reads the light probes' cube maps back: a small sample of one, whatever its format. Its queue's thread only.
struct Probe {
    id<MTLDevice> device = nil;
    id<MTLCommandQueue> queue = nil;
    id<MTLComputePipelineState> pipeline = nil;
    bool broken = false;

    bool ready() {
        if (pipeline || broken) return !broken;
        // The faces as Metal numbers them, as vision::light_from_cube reads them.
        NSString* const source = @R"msl(
#include <metal_stdlib>
using namespace metal;
kernel void fa_probe(texturecube<float> cube [[texture(0)]], device float4* out [[buffer(0)]],
                     constant float& lod [[buffer(1)]], uint3 at [[thread_position_in_grid]]) {
    constexpr sampler s(filter::linear, mip_filter::linear);
    const float u = (float(at.x) + 0.5) / 32.0 * 2.0 - 1.0;
    const float v = (float(at.y) + 0.5) / 32.0 * 2.0 - 1.0;
    float3 d;
    switch (at.z) {
        case 0: d = float3(1.0, -v, -u); break;
        case 1: d = float3(-1.0, -v, u); break;
        case 2: d = float3(u, 1.0, v); break;
        case 3: d = float3(u, -1.0, -v); break;
        case 4: d = float3(u, -v, 1.0); break;
        default: d = float3(-u, -v, -1.0); break;
    }
    out[(at.z * 32 + at.y) * 32 + at.x] = cube.sample(s, d, level(lod));
}
)msl";
        NSError* error = nil;
        id<MTLLibrary> library = [device newLibraryWithSource:source options:nil error:&error];
        id<MTLFunction> function = [library newFunctionWithName:@"fa_probe"];
        if (function) pipeline = [device newComputePipelineStateWithFunction:function error:&error];
        queue = [device newCommandQueue];
        broken = !pipeline || !queue;
        if (broken)
            FA_WARN("xr", "the room's light cannot be read: {}",
                    error ? error.localizedDescription.UTF8String : "Metal gave no pipeline");
        return !broken;
    }

    // `owner` keeps the cube's memory until the GPU has read it: ARKit takes it back with its anchor.
    void read(id<MTLTexture> cube, ar_environment_probe_anchor_t owner, const std::shared_ptr<Results>& results) {
        if (cube.textureType != MTLTextureTypeCube || !ready()) return;
        {
            std::lock_guard lock(results->mutex);
            if (results->lightBusy) return;  // probes change slowly: the next one is as good
            results->lightBusy = true;
        }
        const std::size_t texels = kProbeSide * kProbeSide * 6;
        id<MTLBuffer> out = [device newBufferWithLength:texels * 4 * sizeof(float) options:MTLResourceStorageModeShared];
        id<MTLCommandBuffer> commands = [queue commandBuffer];
        id<MTLComputeCommandEncoder> encoder = [commands computeCommandEncoder];
        const float finest = std::log2(std::max(1.0f, static_cast<float>(cube.width) / kProbeSide));
        const float lod = std::min(finest, static_cast<float>(cube.mipmapLevelCount - 1));
        [encoder setComputePipelineState:pipeline];
        [encoder setTexture:cube atIndex:0];
        [encoder setBuffer:out offset:0 atIndex:0];
        [encoder setBytes:&lod length:sizeof(lod) atIndex:1];
        [encoder dispatchThreads:MTLSizeMake(kProbeSide, kProbeSide, 6) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
        [encoder endEncoding];
        const std::shared_ptr<Results> into = results;
        [commands addCompletedHandler:^(id<MTLCommandBuffer> done) {
            const Quat orientation =
                vision::rotation_of(matrix(ar_environment_probe_anchor_get_origin_from_anchor_transform(owner)));
            real_light::Estimate estimate;
            if (done.status == MTLCommandBufferStatusCompleted) {
                const float* from = static_cast<const float*>(out.contents);
                estimate = vision::light_from_cube(static_cast<int>(kProbeSide),
                                                   std::vector<float>(from, from + texels * 4), orientation);
            }
            std::lock_guard lock(into->mutex);
            if (estimate.valid) into->light = estimate;
            into->lightBusy = false;
        }];
        [commands commit];
    }
};

template <class Anchor, class Get>
std::string uuid_text(Anchor anchor, Get get) {
    uuid_t raw;
    get(anchor, raw);
    char text[37] = {};
    uuid_unparse_lower(raw, text);
    return text;
}

std::string text_of(ar_error_t error) {
    if (!error) return {};
    NSError* what = (NSError*)CFBridgingRelease(ar_error_copy_cf_error(error));
    const char* text = what.localizedDescription.UTF8String;
    return text ? text : "";
}

bool read_vertices(ar_geometry_source_t source, std::vector<Vec3>& out) {
    if (!source) return false;
    id<MTLBuffer> buffer = ar_geometry_source_get_buffer(source);
    const std::size_t count = ar_geometry_source_get_count(source), stride = ar_geometry_source_get_stride(source),
                      offset = ar_geometry_source_get_offset(source);
    const auto* bytes = static_cast<const std::uint8_t*>(buffer.contents);
    if (!bytes || ar_geometry_source_get_format(source) != MTLVertexFormatFloat3 || count == 0 || count > kMaxVertices ||
        stride < 12 || stride > 256 || offset > buffer.length || (count - 1) * stride + 12 > buffer.length - offset)
        return false;
    out.resize(count);
    for (std::size_t i = 0; i < count; ++i) {
        float v[3];
        std::memcpy(v, bytes + offset + i * stride, sizeof(v));
        out[i] = {v[0], v[1], v[2]};
    }
    return true;
}

bool read_triangles(ar_geometry_element_t element, std::vector<u32>& out) {
    if (!element || ar_geometry_element_get_index_count_per_primitive(element) != 3) return false;
    id<MTLBuffer> buffer = ar_geometry_element_get_buffer(element);
    const std::size_t triangles = ar_geometry_element_get_count(element),
                      width = ar_geometry_element_get_bytes_per_index(element);
    const auto* bytes = static_cast<const std::uint8_t*>(buffer.contents);
    if (!bytes || triangles > kMaxIndices / 3 || (width != 2 && width != 4) || triangles * 3 * width > buffer.length)
        return false;
    out.resize(triangles * 3);
    for (std::size_t i = 0; i < out.size(); ++i) {
        if (width == 2) {
            std::uint16_t index = 0;
            std::memcpy(&index, bytes + i * 2, 2);
            out[i] = index;
        } else {
            std::memcpy(&out[i], bytes + i * 4, 4);
        }
    }
    return true;
}

real_room::Label plane_label(ar_plane_anchor_t anchor) {
    using real_room::Label;
    if (@available(visionOS 26.0, *)) {
        switch (ar_plane_anchor_get_surface_classification(anchor)) {
            case ar_surface_classification_wall: return Label::Wall;
            case ar_surface_classification_floor: return Label::Floor;
            case ar_surface_classification_ceiling: return Label::Ceiling;
            case ar_surface_classification_table: return Label::Table;
            case ar_surface_classification_seat: return Label::Seat;
            case ar_surface_classification_window: return Label::Window;
            case ar_surface_classification_door: return Label::Door;
            case ar_surface_classification_bed: return Label::Bed;
            case ar_surface_classification_cabinet: return Label::Storage;
            case ar_surface_classification_tv: return Label::Screen;
            case ar_surface_classification_plant: return Label::Plant;
            default: return Label::Unknown;
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    switch (ar_plane_anchor_get_plane_classification(anchor)) {
        case ar_plane_classification_wall: return Label::Wall;
        case ar_plane_classification_floor: return Label::Floor;
        case ar_plane_classification_ceiling: return Label::Ceiling;
        case ar_plane_classification_table: return Label::Table;
        case ar_plane_classification_seat: return Label::Seat;
        case ar_plane_classification_window: return Label::Window;
        case ar_plane_classification_door: return Label::Door;
        default: return Label::Unknown;
    }
#pragma clang diagnostic pop
}

vision::RawPlane read_plane(ar_plane_anchor_t anchor) {
    vision::RawPlane plane;
    plane.id = uuid_text(anchor, ar_plane_anchor_get_identifier);
    plane.label = plane_label(anchor);
    plane.originFromAnchor = matrix(ar_plane_anchor_get_origin_from_anchor_transform(anchor));
    ar_plane_geometry_t geometry = ar_plane_anchor_get_geometry(anchor);
    ar_plane_extent_t extent = ar_plane_geometry_get_plane_extent(geometry);
    plane.anchorFromExtent = matrix(ar_plane_extent_get_plane_anchor_from_plane_extent_transform(extent));
    plane.width = ar_plane_extent_get_width(extent);
    plane.height = ar_plane_extent_get_height(extent);
    if (!read_vertices(ar_plane_geometry_get_mesh_vertices(geometry), plane.vertices) ||
        !read_triangles(ar_plane_geometry_get_mesh_faces(geometry), plane.indices)) {
        plane.vertices.clear();  // the rectangle stands for it
        plane.indices.clear();
    }
    return plane;
}

void put_mesh(vision::RoomStore& room, ar_mesh_anchor_t anchor) {
    vision::RawMesh mesh;
    mesh.id = uuid_text(anchor, ar_mesh_anchor_get_identifier);
    mesh.originFromAnchor = matrix(ar_mesh_anchor_get_origin_from_anchor_transform(anchor));
    ar_mesh_geometry_t geometry = ar_mesh_anchor_get_geometry(anchor);
    if (read_vertices(ar_mesh_geometry_get_vertices(geometry), mesh.vertices) &&
        read_triangles(ar_mesh_geometry_get_faces(geometry), mesh.indices))
        room.put(vision::mesh_piece(std::move(mesh)));
}

void push_anchor(const std::shared_ptr<Results>& results, vision::AnchorEvent event) {
    std::lock_guard lock(results->mutex);
    // Answers are never dropped; news of where anchors are is, when nobody has read it for long.
    if (event.kind == vision::AnchorEvent::Kind::Updated && results->anchors.size() >= kMaxAnchorEvents) return;
    results->anchors.push_back(std::move(event));
}

vision::AnchorEvent anchor_news(ar_world_anchor_t anchor) {
    vision::AnchorEvent event;
    event.id = uuid_text(anchor, ar_world_anchor_get_identifier);
    event.originFromAnchor = matrix(ar_world_anchor_get_origin_from_anchor_transform(anchor));
    event.tracked = ar_world_anchor_is_tracked(anchor);
    return event;
}

void load_accessory(const std::shared_ptr<Pads>& pads, GCController* controller) {
    if (@available(visionOS 26.0, *)) {
        if (![controller.productCategory isEqualToString:GCProductCategorySpatialController]) return;
        const std::shared_ptr<Pads> into = pads;
        ar_accessory_load_from_device(controller, ^(id<GCDevice> /*device*/, bool successful, ar_error_t error,
                                                    ar_accessory_t accessory) {
            if (!successful || !accessory) {
                FA_WARN("xr", "a spatial controller cannot be tracked: {}", text_of(error));
                return;
            }
            if (![GCController.controllers containsObject:controller]) return;  // gone while it loaded
            std::lock_guard lock(into->mutex);
            if (into->list.size() >= kMaxAccessories) return;
            // One that was there at the start may also be told of as it connects.
            for (const Accessory& a : into->list)
                if (a.controller == controller) return;
            into->list.push_back({accessory, controller});
            into->changed = true;
        });
    }
}

ControllerState controls_of(GCController* controller) {
    ControllerState out;
    if (@available(visionOS 26.0, *)) {
        GCPhysicalInputProfile* profile = controller.physicalInputProfile;
        const auto set = [&out](bool on, Button b) {
            if (on) out.buttons |= button_bit(b);
        };
        GCControllerButtonInput* trigger = profile.buttons[GCInputTrigger];
        out.trigger = trigger.value;
        set(trigger.touched, Button::TriggerTouch);
        out.grip = profile.buttons[GCInputGripButton].value;
        set(profile.buttons[GCInputButtonA].pressed, Button::Primary);
        set(profile.buttons[GCInputButtonA].touched, Button::PrimaryTouch);
        set(profile.buttons[GCInputButtonB].pressed, Button::Secondary);
        set(profile.buttons[GCInputButtonB].touched, Button::SecondaryTouch);
        set(profile.buttons[GCInputThumbstickButton].pressed, Button::StickClick);
        set(profile.buttons[GCInputThumbstickButton].touched, Button::StickTouch);
        set(profile.buttons[GCInputButtonMenu].pressed, Button::Menu);
        GCControllerDirectionPad* stick = profile.dpads[GCInputThumbstick];
        out.stick = {stick.xAxis.value, stick.yAxis.value};
    }
    return out;
}

}  // namespace

struct Senses::Impl {
    std::shared_ptr<Answers> answers = std::make_shared<Answers>();
    std::shared_ptr<Results> results = std::make_shared<Results>();
    std::shared_ptr<Pads> pads = std::make_shared<Pads>();
    std::shared_ptr<Probe> probe = std::make_shared<Probe>();
    ar_session_t asking = ar_session_create();  // runs nothing: it asks
    std::array<bool, 5> wanted{};
    std::array<ar_session_t, 5> sessions{};
    ar_world_tracking_provider_t world = nil;
    ar_hand_tracking_provider_t hands = nil;
    ar_hand_anchor_t left = nil, right = nil;
    id controllers = nil;  // ar_accessory_tracking_provider_t
    std::array<GCController*, 2> held{};
    std::array<CHHapticEngine*, 2> engines{};
    std::array<GCController*, 2> engineOf{};
    std::array<id<CHHapticPatternPlayer>, 2> players{};
    dispatch_queue_t roomQueue = dispatch_queue_create("fa-room", DISPATCH_QUEUE_SERIAL);
    dispatch_queue_t lightQueue = dispatch_queue_create("fa-light", DISPATCH_QUEUE_SERIAL);
    dispatch_queue_t anchorQueue = dispatch_queue_create("fa-anchors", DISPATCH_QUEUE_SERIAL);
    dispatch_group_t removals = dispatch_group_create();
    id connected = nil, disconnected = nil;

    static std::size_t index(Sense sense) { return static_cast<std::size_t>(sense); }

    // The permissions the sense's providers need; nothing: the device has no such provider.
    static std::optional<ar_authorization_type_t> required(Sense sense) {
        switch (sense) {
            case Sense::Hands:
                if (!ar_hand_tracking_provider_is_supported()) return std::nullopt;
                return ar_hand_tracking_provider_get_required_authorization_type();
            case Sense::Room: {
                const bool planes = ar_plane_detection_provider_is_supported();
                const bool meshes = ar_scene_reconstruction_provider_is_supported();
                if (!planes && !meshes) return std::nullopt;
                unsigned long types = 0;
                if (planes) types |= ar_plane_detection_provider_get_required_authorization_type();
                if (meshes) types |= ar_scene_reconstruction_provider_get_required_authorization_type();
                return static_cast<ar_authorization_type_t>(types);
            }
            case Sense::Light:
                if (!ar_environment_light_estimation_provider_is_supported()) return std::nullopt;
                return ar_environment_light_estimation_provider_get_required_authorization_type();
            case Sense::Anchors:
                if (!ar_world_tracking_provider_is_supported()) return std::nullopt;
                return ar_world_tracking_provider_get_required_authorization_type();
            case Sense::Controllers:
                if (@available(visionOS 26.0, *)) {
                    if (!ar_accessory_tracking_provider_is_supported()) return std::nullopt;
                    return ar_accessory_tracking_provider_get_required_authorization_type();
                }
                return std::nullopt;
        }
        return std::nullopt;
    }

    Access access(Sense sense) const {
        const std::optional<ar_authorization_type_t> types = required(sense);
        if (!types) return Access::Unavailable;
        unsigned long left_over = *types;
        bool refused = false, waiting = false, unasked = false;
        std::lock_guard lock(answers->mutex);
        for (std::size_t k = 0; k < kKinds; ++k) {
            const unsigned long bit = kind_type(k);
            if (!(left_over & bit)) continue;
            left_over &= ~bit;
            if (!described(k)) return Access::Unavailable;  // visionOS ends an app that asks without the text
            refused = refused || answers->kinds[k] == Access::Refused;
            waiting = waiting || answers->kinds[k] == Access::Asking;
            unasked = unasked || answers->kinds[k] == Access::NotAsked;
        }
        if (left_over) return Access::Unavailable;  // a permission the engine does not know how to ask for
        if (refused) return Access::Refused;
        if (waiting) return Access::Asking;
        return unasked ? Access::NotAsked : Access::Granted;
    }

    // What the player answered in an earlier run of the app: nothing is asked.
    void recall() {
        unsigned long types = 0;
        for (const Sense sense : {Sense::Hands, Sense::Room, Sense::Light, Sense::Controllers})
            if (const auto needed = required(sense)) types |= *needed;
        unsigned long described_types = 0;
        for (std::size_t k = 0; k < kKinds; ++k)
            if (described(k)) described_types |= kind_type(k);
        types &= described_types;
        if (!types) return;
        const std::shared_ptr<Answers> into = answers;
        ar_session_query_authorization_results(
            asking, static_cast<ar_authorization_type_t>(types), ^(ar_authorization_results_t results_, ar_error_t) {
                if (!results_) return;
                ar_authorization_results_enumerate_results(results_, ^bool(ar_authorization_result_t one) {
                    const auto status = ar_authorization_result_get_status(one);
                    std::lock_guard lock(into->mutex);
                    for (std::size_t k = 0; k < kKinds; ++k) {
                        if (ar_authorization_result_get_authorization_type(one) != kind_type(k)) continue;
                        if (into->kinds[k] != Access::NotAsked) continue;
                        if (status == ar_authorization_status_allowed) into->kinds[k] = Access::Granted;
                        if (status == ar_authorization_status_denied) into->kinds[k] = Access::Refused;
                    }
                    return true;
                });
            });
    }

    void ask(Sense sense) {
        const std::optional<ar_authorization_type_t> types = required(sense);
        if (!types) return;
        unsigned long asked = 0;
        {
            std::lock_guard lock(answers->mutex);
            for (std::size_t k = 0; k < kKinds; ++k)
                if ((*types & kind_type(k)) && answers->kinds[k] == Access::NotAsked) {
                    answers->kinds[k] = Access::Asking;
                    asked |= kind_type(k);
                }
        }
        if (!asked) return;
        const std::shared_ptr<Answers> into = answers;
        ar_session_request_authorization(
            asking, static_cast<ar_authorization_type_t>(asked), ^(ar_authorization_results_t results_, ar_error_t) {
                if (results_)
                    ar_authorization_results_enumerate_results(results_, ^bool(ar_authorization_result_t one) {
                        const bool allowed =
                            ar_authorization_result_get_status(one) == ar_authorization_status_allowed;
                        std::lock_guard lock(into->mutex);
                        for (std::size_t k = 0; k < kKinds; ++k)
                            if (ar_authorization_result_get_authorization_type(one) == kind_type(k))
                                into->kinds[k] = allowed ? Access::Granted : Access::Refused;
                        return true;
                    });
                // What got no answer counts as a no: the game is told once and never asks again by itself.
                std::lock_guard lock(into->mutex);
                for (std::size_t k = 0; k < kKinds; ++k)
                    if ((asked & kind_type(k)) && into->kinds[k] == Access::Asking) into->kinds[k] = Access::Refused;
            });
    }

    static ar_session_t run_one(const char* what, ar_data_provider_t first, ar_data_provider_t second) {
        ar_data_providers_t providers = ar_data_providers_create();
        if (first) ar_data_providers_add_data_provider(providers, first);
        if (second) ar_data_providers_add_data_provider(providers, second);
        ar_session_t session = ar_session_create();
        ar_session_set_data_provider_state_change_handler(
            session, dispatch_get_global_queue(QOS_CLASS_UTILITY, 0),
            ^(ar_data_providers_t, ar_data_provider_state_t, ar_error_t error, ar_data_provider_t) {
                if (error) FA_WARN("xr", "ARKit's {} stopped: {}", what, text_of(error));
            });
        ar_session_run(session, providers);
        return session;
    }

    void run(Sense sense) {
        const std::shared_ptr<Results> into = results;
        if (sense == Sense::Hands) {
            hands = ar_hand_tracking_provider_create(ar_hand_tracking_configuration_create());
            left = ar_hand_anchor_create();
            right = ar_hand_anchor_create();
            sessions[index(sense)] = run_one("hand tracking", hands, nil);
        } else if (sense == Sense::Room) {
            ar_plane_detection_provider_t planes = nil;
            ar_scene_reconstruction_provider_t meshes = nil;
            if (ar_plane_detection_provider_is_supported()) {
                ar_plane_detection_configuration_t configuration = ar_plane_detection_configuration_create();
                ar_plane_detection_configuration_set_alignment(
                    configuration, static_cast<ar_plane_alignment_t>(ar_plane_alignment_horizontal |
                                                                     ar_plane_alignment_vertical));
                planes = ar_plane_detection_provider_create(configuration);
                ar_plane_detection_provider_set_update_handler(
                    planes, roomQueue,
                    ^(ar_plane_anchors_t added, ar_plane_anchors_t updated, ar_plane_anchors_t removed) {
                        const auto put = ^bool(ar_plane_anchor_t anchor) {
                            into->room.put(vision::plane_piece(read_plane(anchor)));
                            return true;
                        };
                        ar_plane_anchors_enumerate_anchors(added, put);
                        ar_plane_anchors_enumerate_anchors(updated, put);
                        ar_plane_anchors_enumerate_anchors(removed, ^bool(ar_plane_anchor_t anchor) {
                            into->room.remove(uuid_text(anchor, ar_plane_anchor_get_identifier));
                            return true;
                        });
                        into->room.looked();
                        into->room.publish();
                    });
            }
            if (ar_scene_reconstruction_provider_is_supported()) {
                meshes = ar_scene_reconstruction_provider_create(ar_scene_reconstruction_configuration_create());
                ar_scene_reconstruction_provider_set_update_handler(
                    meshes, roomQueue,
                    ^(ar_mesh_anchors_t added, ar_mesh_anchors_t updated, ar_mesh_anchors_t removed) {
                        const auto put = ^bool(ar_mesh_anchor_t anchor) {
                            put_mesh(into->room, anchor);
                            return true;
                        };
                        ar_mesh_anchors_enumerate_anchors(added, put);
                        ar_mesh_anchors_enumerate_anchors(updated, put);
                        ar_mesh_anchors_enumerate_anchors(removed, ^bool(ar_mesh_anchor_t anchor) {
                            into->room.remove(uuid_text(anchor, ar_mesh_anchor_get_identifier));
                            return true;
                        });
                        into->room.looked();
                        into->room.publish();
                    });
            }
            sessions[index(sense)] = run_one("room sensing", planes, meshes);
        } else if (sense == Sense::Light) {
            ar_environment_light_estimation_provider_t light = ar_environment_light_estimation_provider_create(
                ar_environment_light_estimation_configuration_create());
            const std::shared_ptr<Probe> reader = probe;
            ar_environment_light_estimation_provider_set_update_handler(
                light, lightQueue,
                ^(ar_environment_probe_anchors_t added, ar_environment_probe_anchors_t updated,
                  ar_environment_probe_anchors_t /*removed*/) {
                    const auto read = ^bool(ar_environment_probe_anchor_t anchor) {
                        id<MTLTexture> cube = ar_environment_probe_anchor_get_environment_texture(anchor);
                        if (cube)  // none while the room is badly lit
                            reader->read(cube, anchor, into);
                        return true;
                    };
                    ar_environment_probe_anchors_enumerate_anchors(added, read);
                    ar_environment_probe_anchors_enumerate_anchors(updated, read);
                });
            sessions[index(sense)] = run_one("light estimation", light, nil);
        }
    }

    // The spatial controllers that are connected, tracked once the player allows it.
    void pump_controllers() {
        if (@available(visionOS 26.0, *)) {
            const std::size_t at = index(Sense::Controllers);
            std::vector<Accessory> list;
            {
                std::lock_guard lock(pads->mutex);
                if (!pads->changed) return;
                list = pads->list;
            }
            if (!list.empty()) {
                const Access allowed = access(Sense::Controllers);
                if (allowed == Access::NotAsked) ask(Sense::Controllers);
                if (allowed != Access::Granted) return;  // still changed: looked at again
            }
            {
                std::lock_guard lock(pads->mutex);
                pads->changed = false;
            }
            if (sessions[at]) ar_session_stop(sessions[at]);
            sessions[at] = nil;
            controllers = nil;
            if (list.empty()) return;
            ar_accessories_t all = ar_accessories_create();
            for (const Accessory& a : list) ar_accessories_add_accessory(all, (ar_accessory_t)a.accessory);
            ar_accessory_tracking_configuration_t configuration = ar_accessory_tracking_configuration_create();
            ar_accessory_tracking_configuration_set_accessories(configuration, all);
            ar_accessory_tracking_provider_t provider = ar_accessory_tracking_provider_create(configuration);
            // Without a handler ARKit does not refresh the anchors that get_latest_anchors reads.
            ar_accessory_tracking_provider_set_update_handler(
                provider, dispatch_get_global_queue(QOS_CLASS_UTILITY, 0),
                ^(ar_accessory_anchors_t, ar_accessory_anchors_t, ar_accessory_anchors_t){});
            sessions[at] = run_one("controller tracking", provider, nil);
            controllers = provider;
        }
    }

    void pump() {
        for (const Sense sense : {Sense::Hands, Sense::Room, Sense::Light, Sense::Anchors}) {
            const std::size_t at = index(sense);
            if (!wanted[at] || sessions[at]) continue;
            const Access allowed = access(sense);
            if (allowed == Access::NotAsked) ask(sense);
            if (allowed == Access::Granted && sense != Sense::Anchors) run(sense);
        }
        if (wanted[index(Sense::Controllers)]) pump_controllers();
    }

    void watch_controllers() {
        if (@available(visionOS 26.0, *)) {
            const std::shared_ptr<Pads> into = pads;
            connected = [NSNotificationCenter.defaultCenter addObserverForName:GCControllerDidConnectNotification
                                                                       object:nil
                                                                        queue:nil
                                                                   usingBlock:^(NSNotification* note) {
                                                                       load_accessory(into,
                                                                                      (GCController*)note.object);
                                                                   }];
            disconnected = [NSNotificationCenter.defaultCenter
                addObserverForName:GCControllerDidDisconnectNotification
                            object:nil
                             queue:nil
                        usingBlock:^(NSNotification* note) {
                            std::lock_guard lock(into->mutex);
                            const auto gone = std::remove_if(into->list.begin(), into->list.end(), [&](const auto& a) {
                                return a.controller == note.object;
                            });
                            into->changed = into->changed || gone != into->list.end();
                            into->list.erase(gone, into->list.end());
                        }];
            for (GCController* controller in GCController.controllers) load_accessory(pads, controller);
        }
    }

    void read_hand(ar_hand_anchor_t anchor, vision::RawHand& out) const {
        if (!ar_hand_anchor_is_tracked(anchor)) return;
        ar_hand_skeleton_t skeleton = ar_hand_anchor_get_hand_skeleton(anchor);
        if (!skeleton) return;
        out.present = true;
        out.originFromAnchor = matrix(ar_hand_anchor_get_origin_from_anchor_transform(anchor));
        for (int i = 0; i < vision::kArkitJoints; ++i) {
            ar_skeleton_joint_t joint =
                ar_hand_skeleton_get_joint_named(skeleton, static_cast<ar_hand_skeleton_joint_name_t>(i));
            const simd_float4x4 at = ar_skeleton_joint_get_anchor_from_joint_transform(joint);
            out.joints[static_cast<std::size_t>(i)] = {at.columns[3].x, at.columns[3].y, at.columns[3].z};
        }
    }

    void read_controllers(i64 time, std::array<vision::RawController, 2>& out) {
        held = {};
        if (@available(visionOS 26.0, *)) {
            if (!controllers) return;
            auto* provider = (ar_accessory_tracking_provider_t)controllers;
            ar_accessory_anchors_t anchors = ar_accessory_tracking_provider_get_latest_anchors(provider);
            if (!anchors) return;
            std::vector<Accessory> list;
            {
                std::lock_guard lock(pads->mutex);
                list = pads->list;
            }
            ar_accessory_anchors_enumerate_anchors(anchors, ^bool(ar_accessory_anchor_t latest) {
                ar_accessory_anchor_t anchor = latest;
                ar_accessory_anchor_t predicted = ar_accessory_anchor_create();
                if (ar_accessory_tracking_provider_predict_anchor_at_timestamp(
                        provider, latest, static_cast<double>(time) * 1e-9, predicted))
                    anchor = predicted;
                const auto tracked = ar_accessory_anchor_get_tracking_state(anchor);
                if (tracked != ar_accessory_anchor_tracking_state_position_orientation_tracked &&
                    tracked != ar_accessory_anchor_tracking_state_position_orientation_tracked_low_accuracy)
                    return true;
                ar_accessory_t accessory = ar_accessory_anchor_get_accessory(anchor);
                const auto chirality = ar_accessory_anchor_is_held(anchor)
                                           ? ar_accessory_anchor_get_held_chirality(anchor)
                                           : ar_accessory_get_inherent_chirality(accessory);
                if (chirality == ar_accessory_chirality_unspecified) return true;
                const std::size_t side = chirality == ar_accessory_chirality_left ? 0 : 1;
                vision::RawController& c = out[side];
                c.present = true;
                const Mat4 origin = matrix(ar_accessory_anchor_get_origin_from_anchor_transform(anchor));
                const auto location = [&](const char* name) {
                    return origin * matrix(ar_accessory_anchor_get_anchor_from_location_transform_with_correction(
                                        anchor, name, ar_transform_correction_rendered));  // as `origin` is
                };
                c.originFromGrip = location(ar_accessory_location_name_grip);
                c.originFromAim = location(ar_accessory_location_name_aim);
                // ARKit gives the velocities in the accessory's own axes.
                const Quat turn = vision::rotation_of(origin);
                const simd_float3 v = ar_accessory_anchor_get_velocity(anchor);
                const simd_float3 w = ar_accessory_anchor_get_angular_velocity(anchor);
                c.velocity = turn.rotate({v.x, v.y, v.z});
                c.angularVelocity = turn.rotate({w.x, w.y, w.z});
                c.velocityValid = true;
                const std::string wanted_id = uuid_text(accessory, ar_accessory_get_identifier);
                for (const Accessory& a : list)
                    if (uuid_text((ar_accessory_t)a.accessory, ar_accessory_get_identifier) == wanted_id) {
                        c.controls = controls_of(a.controller);
                        held[side] = a.controller;
                    }
                return true;
            });
        }
    }

    void stop_player(std::size_t side) {
        NSError* error = nil;
        [players[side] stopAtTime:CHHapticTimeImmediate error:&error];  // an error: it was over already
        players[side] = nil;
    }
};

Senses::Senses(id<MTLDevice> device) : impl_(std::make_unique<Impl>()) {
    impl_->probe->device = device;
    impl_->recall();
}

Senses::~Senses() {
    stop();
    if (impl_->connected) [NSNotificationCenter.defaultCenter removeObserver:impl_->connected];
    if (impl_->disconnected) [NSNotificationCenter.defaultCenter removeObserver:impl_->disconnected];
}

Access Senses::access(Sense sense) const { return impl_->access(sense); }

void Senses::start(Sense sense) {
    impl_->wanted[Impl::index(sense)] = true;
    if (sense == Sense::Controllers && !impl_->connected) impl_->watch_controllers();
    impl_->pump();
}

void Senses::attach(ar_world_tracking_provider_t world) {
    impl_->world = world;
    const std::shared_ptr<Results> into = impl_->results;
    ar_world_tracking_provider_set_anchor_update_handler(
        world, impl_->anchorQueue,
        ^(ar_world_anchors_t added, ar_world_anchors_t updated, ar_world_anchors_t removed) {
            const auto news = ^bool(ar_world_anchor_t anchor) {
                push_anchor(into, anchor_news(anchor));
                return true;
            };
            ar_world_anchors_enumerate_anchors(added, news);
            ar_world_anchors_enumerate_anchors(updated, news);
            ar_world_anchors_enumerate_anchors(removed, ^bool(ar_world_anchor_t anchor) {
                vision::AnchorEvent gone = anchor_news(anchor);
                gone.kind = vision::AnchorEvent::Kind::Gone;
                push_anchor(into, std::move(gone));
                return true;
            });
        });
}

void Senses::stop() {
    std::vector<std::string> unread;
    {
        std::lock_guard lock(impl_->results->mutex);
        impl_->results->ended = true;
        // Made in the last frame and never read: nobody knows of them, so they would stay in the headset.
        for (const vision::AnchorEvent& e : impl_->results->anchors)
            if (e.kind == vision::AnchorEvent::Kind::Added && e.ok) unread.push_back(e.id);
    }
    for (const std::string& id : unread) remove(0, id);
    // The anchors nobody saved are being removed: give ARKit a moment before the app may close.
    dispatch_group_wait(impl_->removals, dispatch_time(DISPATCH_TIME_NOW, 500 * NSEC_PER_MSEC));
    for (ar_session_t __strong& session : impl_->sessions) {
        if (session) ar_session_stop(session);
        session = nil;
    }
    for (std::size_t side = 0; side < 2; ++side) impl_->stop_player(side);
    impl_->wanted = {};
    impl_->hands = nil;
    impl_->world = nil;
    impl_->controllers = nil;
    impl_->held = {};
    impl_->results = std::make_shared<Results>();
    impl_->removals = dispatch_group_create();
    std::lock_guard lock(impl_->pads->mutex);
    impl_->pads->changed = !impl_->pads->list.empty();  // the next session tracks them again
}

void Senses::sample(i64 time, std::array<vision::RawHand, 2>& hands,
                    std::array<vision::RawController, 2>& controllers) {
    impl_->pump();  // the player may have answered since the last frame
    if (impl_->hands && impl_->sessions[Impl::index(Sense::Hands)]) {
        bool got = ar_hand_tracking_provider_query_anchors_at_timestamp(
                       impl_->hands, static_cast<double>(time) * 1e-9, impl_->left, impl_->right) ==
                   ar_hand_anchor_query_status_success;
        if (!got) got = ar_hand_tracking_provider_get_latest_anchors(impl_->hands, impl_->left, impl_->right);
        if (got) {
            impl_->read_hand(impl_->left, hands[0]);
            impl_->read_hand(impl_->right, hands[1]);
        }
    }
    impl_->read_controllers(time, controllers);
}

real_room::RoomPtr Senses::room(Vec3 centre) const { return impl_->results->room.room(centre); }

real_light::Estimate Senses::light() const {
    std::lock_guard lock(impl_->results->mutex);
    return impl_->results->light;
}

std::vector<vision::AnchorEvent> Senses::take_anchor_events() {
    std::lock_guard lock(impl_->results->mutex);
    return std::exchange(impl_->results->anchors, {});
}

void Senses::haptic(Hand hand, float amplitude, float seconds, float frequency) {
    const std::size_t side = hand == Hand::Left ? 0 : 1;
    GCController* controller = impl_->held[side];
    if (!controller || !(amplitude > 0.0f)) return;
    NSError* error = nil;
    if (!impl_->engines[side] || impl_->engineOf[side] != controller) {
        impl_->engines[side] = [controller.haptics createEngineWithLocality:GCHapticsLocalityDefault];
        impl_->engineOf[side] = controller;
    }
    CHHapticEngine* engine = impl_->engines[side];
    if (!engine || ![engine startAndReturnError:&error]) return;
    impl_->stop_player(side);
    const float sharp = frequency > 0.0f ? std::min(frequency / 320.0f, 1.0f) : 0.5f;
    CHHapticEvent* buzz = [[CHHapticEvent alloc]
        initWithEventType:CHHapticEventTypeHapticContinuous
               parameters:@[
                   [[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticIntensity
                                                                 value:std::min(amplitude, 1.0f)],
                   [[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticSharpness
                                                                 value:sharp]
               ]
             relativeTime:0
                 duration:std::clamp(seconds, 0.01f, 5.0f)];
    CHHapticPattern* pattern = [[CHHapticPattern alloc] initWithEvents:@[ buzz ] parameters:@[] error:&error];
    if (!pattern) return;
    impl_->players[side] = [engine createPlayerWithPattern:pattern error:&error];
    [impl_->players[side] startAtTime:CHHapticTimeImmediate error:&error];
}

void Senses::stop_haptics(Hand hand) { impl_->stop_player(hand == Hand::Left ? 0 : 1); }

void Senses::add(std::uint32_t serial, const Mat4& originFromAnchor) {
    const std::shared_ptr<Results> into = impl_->results;
    ar_world_tracking_provider_t world = impl_->world;
    if (!world) {
        vision::AnchorEvent event;
        event.kind = vision::AnchorEvent::Kind::Added;
        event.serial = serial;
        event.error = "world tracking is not running";
        push_anchor(into, std::move(event));
        return;
    }
    simd_float4x4 at;
    std::memcpy(&at, originFromAnchor.m, sizeof(at));
    dispatch_group_t group = impl_->removals;  // stop() waits for this one too: it may have to be removed
    dispatch_group_enter(group);
    ar_world_tracking_provider_add_anchor(
        world, ar_world_anchor_create_with_origin_from_anchor_transform(at),
        ^(ar_world_anchor_t made, bool successful, ar_error_t error) {
            vision::AnchorEvent event = anchor_news(made);
            event.kind = vision::AnchorEvent::Kind::Added;
            event.serial = serial;
            event.ok = successful;
            event.error = text_of(error);
            bool ended = false;
            {
                std::lock_guard lock(into->mutex);
                ended = into->ended;
            }
            if (!ended) {
                push_anchor(into, std::move(event));
            } else if (successful) {  // made for a session that is over: it must not stay behind
                dispatch_group_enter(group);
                ar_world_tracking_provider_remove_anchor(
                    world, made, ^(ar_world_anchor_t, bool, ar_error_t) { dispatch_group_leave(group); });
            }
            dispatch_group_leave(group);
        });
}

void Senses::list(std::uint32_t serial) {
    const std::shared_ptr<Results> into = impl_->results;
    vision::AnchorEvent failed;
    failed.kind = vision::AnchorEvent::Kind::Listed;
    failed.serial = serial;
    failed.error = "the headset did not list its anchors";
    if (!impl_->world) {
        push_anchor(into, std::move(failed));
        return;
    }
    ar_world_tracking_provider_copy_all_world_anchors(impl_->world, ^(ar_world_anchors_t all) {
        vision::AnchorEvent event = failed;
        if (all) {
            event.ok = true;
            event.error.clear();
            __block std::vector<std::string> ids;
            ar_world_anchors_enumerate_anchors(all, ^bool(ar_world_anchor_t anchor) {
                ids.push_back(uuid_text(anchor, ar_world_anchor_get_identifier));
                return ids.size() < kMaxAnchorEvents;
            });
            event.ids = ids;
        }
        push_anchor(into, std::move(event));
    });
}

void Senses::remove(std::uint32_t serial, const std::string& id) {
    const std::shared_ptr<Results> into = impl_->results;
    vision::AnchorEvent answer;
    answer.kind = vision::AnchorEvent::Kind::Removed;
    answer.serial = serial;
    answer.id = id;
    uuid_t raw;
    if (!impl_->world || uuid_parse(id.c_str(), raw) != 0) {
        push_anchor(into, std::move(answer));
        return;
    }
    dispatch_group_t group = impl_->removals;
    dispatch_group_enter(group);
    ar_world_tracking_provider_remove_anchor_with_identifier(
        impl_->world, raw, ^(ar_world_anchor_t, bool successful, ar_error_t error) {
            vision::AnchorEvent event = answer;
            event.ok = successful;
            event.error = text_of(error);
            push_anchor(into, std::move(event));
            dispatch_group_leave(group);
        });
}

}  // namespace fa::xr::compositor
