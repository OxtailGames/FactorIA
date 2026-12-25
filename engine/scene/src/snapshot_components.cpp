// Components in a World snapshot. Reflected fields are copied and hashed from the type's FieldInfo, whatever the type; the
// members that are NOT reflected are registered here, one line per type (register_states()). A component with such a member
// and no line fails the test "every member of a component is reflected or registered for snapshots"
// (engine/scene/tests/test_world_snapshot.cpp). docs/design/ARCHITECTURE_CORE.md, "World snapshots".
#include <map>

#include "fa/core/reflect.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/networked.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/weather.h"
#include "fa/scene/world_snapshot.h"
#include "fa/scene/xr_interaction.h"
#include "fa/scene/xr_origin.h"
#include "snapshot_structs.h"

namespace fa {

FA_SNAPSHOT_STRUCT(BoneConstraint, type, bone, source, axis, sourceFrame, weight, index)
inline bool snapshot_serial(const BoneConstraintsRuntime& v, const void* m) { return m == &v.serial; }
FA_SNAPSHOT_STRUCT(BoneConstraintsRuntime, skeleton, source, layout, built, reported, started, pose, serial)

namespace snap {
namespace {

struct Member {
    const char* name;
    void (*assign)(void* dst, const void* src);            // null: the destination keeps its own
    void (*describe)(StateWriter& w, const void* object);  // null: not part of the state
};

using ComponentStates = std::map<std::string, std::vector<Member>, std::less<>>;

template <class C>
class Registration {
public:
    Registration(ComponentStates& states, const char* type) : members_(states[type]) {}

    // State of the simulation: copied by a snapshot and part of the full hash.
    template <auto M>
    Registration& member(const char* name) {
        members_.push_back(
            {name, [](void* d, const void* s) { snap::assign(static_cast<C*>(d)->*M, static_cast<const C*>(s)->*M); },
             [](StateWriter& w, const void* o) { snap::describe(w, static_cast<const C*>(o)->*M); }});
        return *this;
    }
    // What only saves work and is made again when it is found empty: the copy starts empty.
    template <auto M>
    Registration& reset(const char* name) {
        members_.push_back({name, [](void* d, const void*) { static_cast<C*>(d)->*M = {}; }, nullptr});
        return *this;
    }
    // What the component noticed about its own fields: it stays, and notices the change the restore makes.
    template <auto M>
    Registration& keep(const char* name) {
        members_.push_back({name, nullptr, nullptr});
        return *this;
    }

private:
    std::vector<Member>& members_;
};

// The runtime state behind a shared pointer whose identity the World's store holds (Puppet2D, CharacterAppearance): copied
// into the object the destination already has, never shared with it.
template <class R>
void assign_shared(std::shared_ptr<R>& d, const std::shared_ptr<R>& s) {
    if (!s) {
        d.reset();
        return;
    }
    if (!d) d = std::make_shared<R>();
    snap::assign(*d, *s);
}

template <class C, class R, std::shared_ptr<R> C::* M>
Member shared_member(const char* name) {
    return {name, [](void* d, const void* s) { assign_shared(static_cast<C*>(d)->*M, static_cast<const C*>(s)->*M); },
            [](StateWriter& w, const void* o) {
                const std::shared_ptr<R>& p = static_cast<const C*>(o)->*M;
                snap::describe(w, p != nullptr);
                if (p) snap::describe(w, *p);
            }};
}

ComponentStates register_states() {
    ComponentStates s;
    Registration<EntityInfo>(s, "EntityInfo")
        .member<&EntityInfo::tags>("tags")
        .member<&EntityInfo::scriptSpawned>("scriptSpawned")
        .member<&EntityInfo::streamedCell>("streamedCell")
        .member<&EntityInfo::streamedProxy>("streamedProxy")
        .member<&EntityInfo::prefab>("prefab")
        .member<&EntityInfo::fromPrefab>("fromPrefab");
    Registration<SpriteAnimator>(s, "SpriteAnimator").member<&SpriteAnimator::eventStep>("eventStep");
    Registration<XRSocket>(s, "XRSocket")
        .member<&XRSocket::away>("away")
        .member<&XRSocket::wasAt>("wasAt")
        .member<&XRSocket::went>("went");
    Registration<Networked>(s, "Networked").member<&Networked::netId>("netId").member<&Networked::remote>("remote");
    Registration<SpriteSkin>(s, "SpriteSkin").member<&SpriteSkin::warned>("warned");
    Registration<IK2D>(s, "IK2D")
        .member<&IK2D::warned>("warned")
        .member<&IK2D::groundHit>("groundHit")
        .member<&IK2D::warnedGround>("warnedGround")
        .member<&IK2D::groundMisses>("groundMisses");
    // What the capsule hand's mesh was built from: it stays with the mesh, which no snapshot holds.
    Registration<XRHand>(s, "XRHand")
        .keep<&XRHand::laid>("laid")
        .keep<&XRHand::meshVersion>("meshVersion")
        .keep<&XRHand::checkedBones>("checkedBones")
        .member<&XRHand::warned>("warned")
        .member<&XRHand::placed>("placed")
        .member<&XRHand::hiddenByXr>("hiddenByXr")
        .member<&XRHand::madeRenderer>("madeRenderer")
        .member<&XRHand::ownMesh>("ownMesh");
    Registration<XRTracked>(s, "XRTracked")
        .member<&XRTracked::placed>("placed")
        .member<&XRTracked::hiddenByXr>("hiddenByXr");
    Registration<Text>(s, "Text")
        .member<&Text::revealSeen>("revealSeen")
        .member<&Text::revealAnnounced>("revealAnnounced")
        .member<&Text::revealEnded>("revealEnded")
        .member<&Text::revealEnd>("revealEnd");
    // The logs of written tiles start empty, as in any copy (TileEditLog); the size counters are tilemap_version()'s own.
    Registration<Tilemap>(s, "Tilemap")
        .reset<&Tilemap::edits>("edits")
        .reset<&Tilemap::editsArray>("editsArray")
        .reset<&Tilemap::logicEdits>("logicEdits")
        .reset<&Tilemap::logicEditsArray>("logicEditsArray")
        .keep<&Tilemap::seenWidth>("seenWidth")
        .keep<&Tilemap::seenHeight>("seenHeight")
        .keep<&Tilemap::sizeChanges>("sizeChanges")
        .keep<&Tilemap::sizeSeen>("sizeSeen");
    Registration<VoxelVolume>(s, "VoxelVolume").member<&VoxelVolume::runtime>("runtime");
    Registration<LevelGeometry>(s, "LevelGeometry").member<&LevelGeometry::runtime>("runtime");
    Registration<Animator>(s, "Animator")
        .member<&Animator::palette>("palette")
        .member<&Animator::skinPalettes>("skinPalettes")
        .member<&Animator::rt>("rt");
    Registration<LipSync>(s, "LipSync").member<&LipSync::rt>("rt");
    Registration<Face>(s, "Face").member<&Face::rt>("rt");
    Registration<IK3D>(s, "IK3D").member<&IK3D::rt>("rt");
    Registration<BoneConstraints>(s, "BoneConstraints").member<&BoneConstraints::rt>("rt");
    Registration<BoneAttachment>(s, "BoneAttachment").member<&BoneAttachment::rt>("rt");
    Registration<Crowd>(s, "Crowd").member<&Crowd::rt>("rt");
    Registration<MotionMatcher>(s, "MotionMatcher").member<&MotionMatcher::rt>("rt");
    Registration<Ragdoll>(s, "Ragdoll")
        .member<&Ragdoll::warnedBones>("warnedBones")
        .member<&Ragdoll::holdsSeen>("holdsSeen");
    Registration<UiMeter>(s, "UiMeter")
        .member<&UiMeter::shownFill>("shownFill")
        .member<&UiMeter::shownOther>("shownOther")
        .member<&UiMeter::shownLast>("shownLast")
        .member<&UiMeter::shownWait>("shownWait")
        .member<&UiMeter::shownGaining>("shownGaining")
        .member<&UiMeter::shownStarted>("shownStarted");
    Registration<NumberCounter>(s, "NumberCounter")
        .member<&NumberCounter::shown>("shown")
        .member<&NumberCounter::from>("from")
        .member<&NumberCounter::target>("target")
        .member<&NumberCounter::elapsed>("elapsed")
        .member<&NumberCounter::counting>("counting")
        .member<&NumberCounter::started>("started")
        .member<&NumberCounter::finalText>("finalText");
    Registration<Video>(s, "Video").member<&Video::rt>("rt");
    Registration<Vfx>(s, "Vfx").member<&Vfx::rt>("rt");
    Registration<Timeline>(s, "Timeline").member<&Timeline::rt>("rt");
    Registration<DialogueRunner>(s, "DialogueRunner").member<&DialogueRunner::rt>("rt");
    Registration<TimeOfDay>(s, "TimeOfDay").member<&TimeOfDay::rt>("rt");
    Registration<Weather>(s, "Weather").member<&Weather::rt>("rt");
    Registration<SpringBones>(s, "SpringBones").member<&SpringBones::rt>("rt");
    Registration<SpringBones2D>(s, "SpringBones2D").member<&SpringBones2D::rt>("rt");
    Registration<SoftBody2D>(s, "SoftBody2D").member<&SoftBody2D::rt>("rt");
    s["Puppet2D"].push_back(shared_member<Puppet2D, Puppet2DRuntime, &Puppet2D::rt>("rt"));
    s["CharacterAppearance"].push_back(
        shared_member<CharacterAppearance, CharacterAppearanceRuntime, &CharacterAppearance::rt>("rt"));
    return s;
}

const ComponentStates& component_states() {
    static const ComponentStates states = register_states();
    return states;
}

const std::vector<Member>* find_state(std::string_view type) {
    const auto it = component_states().find(type);
    return it == component_states().end() ? nullptr : &it->second;
}

template <class T>
const T& in(const FieldInfo& f, const void* object) {
    return *static_cast<const T*>(f.ptr(object));
}
template <class T>
T& out(const FieldInfo& f, void* object) {
    return *static_cast<T*>(f.ptr(object));
}

// A large array is not compared again while neither side was written since the two were made equal.
template <class T>
void assign_array(T& d, const T& s, ArrayStamps* stamps) {
    const T& dst = d;  // reading a mutable TypedArray counts as a write
    if (!stamps) {
        d = s;
        return;
    }
    ArrayStamp& stamp = (*stamps)[&d];
    if (stamp.srcId == s.id() && stamp.srcVersion == s.version() && stamp.dstId == dst.id() &&
        stamp.dstVersion == dst.version())
        return;
    d = s;
    stamp = {s.id(), s.version(), dst.id(), dst.version()};
}

void assign_field(const FieldInfo& f, void* d, const void* s, ArrayStamps* stamps) {
    switch (f.kind) {
        case FieldKind::Bool: out<bool>(f, d) = in<bool>(f, s); break;
        case FieldKind::Int:
        case FieldKind::Enum: std::memcpy(f.ptr(d), f.ptr(s), sizeof(std::int32_t)); break;
        case FieldKind::Float: out<float>(f, d) = in<float>(f, s); break;
        case FieldKind::String:
        case FieldKind::Asset: out<std::string>(f, d) = in<std::string>(f, s); break;
        case FieldKind::Vec2: out<Vec2>(f, d) = in<Vec2>(f, s); break;
        case FieldKind::Vec3: out<Vec3>(f, d) = in<Vec3>(f, s); break;
        case FieldKind::Vec4: out<Vec4>(f, d) = in<Vec4>(f, s); break;
        case FieldKind::Color: out<Color>(f, d) = in<Color>(f, s); break;
        case FieldKind::Rect: out<Rect>(f, d) = in<Rect>(f, s); break;
        case FieldKind::Entity: out<Entity>(f, d) = in<Entity>(f, s); break;
        case FieldKind::Json: snap::assign(out<Json>(f, d), in<Json>(f, s)); break;
        case FieldKind::ArrayI32: assign_array(out<ArrayI32>(f, d), in<ArrayI32>(f, s), stamps); break;
        case FieldKind::ArrayF32: assign_array(out<ArrayF32>(f, d), in<ArrayF32>(f, s), stamps); break;
        case FieldKind::ArrayU8: assign_array(out<ArrayU8>(f, d), in<ArrayU8>(f, s), stamps); break;
    }
}

void describe_field(StateWriter& w, const FieldInfo& f, const void* o) {
    switch (f.kind) {
        case FieldKind::Bool: snap::describe(w, in<bool>(f, o)); break;
        case FieldKind::Int:
        case FieldKind::Enum: {
            std::int32_t v = 0;
            std::memcpy(&v, f.ptr(o), sizeof v);
            snap::describe(w, v);
            break;
        }
        case FieldKind::Float: snap::describe(w, in<float>(f, o)); break;
        case FieldKind::String:
        case FieldKind::Asset: snap::describe(w, in<std::string>(f, o)); break;
        case FieldKind::Vec2: snap::describe(w, in<Vec2>(f, o)); break;
        case FieldKind::Vec3: snap::describe(w, in<Vec3>(f, o)); break;
        case FieldKind::Vec4: snap::describe(w, in<Vec4>(f, o)); break;
        case FieldKind::Color: snap::describe(w, in<Color>(f, o)); break;
        case FieldKind::Rect: snap::describe(w, in<Rect>(f, o)); break;
        case FieldKind::Entity: snap::describe(w, in<Entity>(f, o)); break;
        case FieldKind::Json: snap::describe(w, in<Json>(f, o)); break;
        case FieldKind::ArrayI32: snap::describe(w, in<ArrayI32>(f, o)); break;
        case FieldKind::ArrayF32: snap::describe(w, in<ArrayF32>(f, o)); break;
        case FieldKind::ArrayU8: snap::describe(w, in<ArrayU8>(f, o)); break;
    }
}

}  // namespace

void assign_component(const TypeInfo& type, void* dst, const void* src, ArrayStamps* stamps) {
    for (const FieldInfo& f : type.fields) assign_field(f, dst, src, stamps);
    if (const std::vector<Member>* state = find_state(type.name))
        for (const Member& m : *state)
            if (m.assign) m.assign(dst, src);
}

void describe_component(StateWriter& w, const TypeInfo& type, const void* object) {
    for (const FieldInfo& f : type.fields) {
        const auto scope = w.field(f.name);
        describe_field(w, f, object);
    }
    if (const std::vector<Member>* state = find_state(type.name))
        for (const Member& m : *state) {
            if (!m.describe) continue;
            const auto scope = w.field(m.name);
            m.describe(w, object);
        }
}

}  // namespace snap

std::vector<std::string> snapshot_members(std::string_view type) {
    std::vector<std::string> names;
    if (const auto* state = snap::find_state(type))
        for (const auto& m : *state) names.emplace_back(m.name);
    return names;
}

}  // namespace fa
