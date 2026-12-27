// What Physics3D keeps between two steps: the snapshot's 3D half (fa/physics/snapshot.h).
//
// Every member of Physics3D that carries state has its copy in Image. What has none: settings_ and bruteQueries_
// (configuration) and the working storage of a step (sc_, touchingNext_, impacts_, wheelNear_). Copies are assigned over
// the previous ones, so a warm image (and a warm world on restore) allocates nothing. The two big things that rarely
// change, heightfields and navigation grids, are copied only when their content stamp differs (content_stamp.h).
#include <map>

#include "physics_internal.h"
#include "state_hash.h"

namespace fa::detail {

namespace {

// Assigns src over dst keeping the nodes both have (a standard library's own map assignment may free and allocate them).
template <class Map, class Assign>
void assign_map(Map& dst, const Map& src, Assign assign) {
    auto d = dst.begin();
    for (const auto& [key, value] : src) {
        while (d != dst.end() && dst.key_comp()(d->first, key)) d = dst.erase(d);
        if (d == dst.end() || dst.key_comp()(key, d->first)) d = dst.try_emplace(d, key);
        assign(d->second, value);
        ++d;
    }
    dst.erase(d, dst.end());
}

template <class Map>
void assign_map(Map& dst, const Map& src) {
    assign_map(dst, src, [](auto& to, const auto& from) { to = from; });
}

// A NavState field by field: the grid is the one big part, and it is copied only when it differs.
template <class Nav>
void assign_nav(Nav& to, const Nav& from) {
    to.e = from.e;
    to.id = from.id;
    to.cfg = from.cfg;
    to.position = from.position;
    to.baked = from.baked;
    to.attempted = from.attempted;
    to.stale = from.stale;
    to.sig = from.sig;
    to.error = from.error;
    if (to.grid.version() != from.grid.version()) to.grid = from.grid;
    to.stats = from.stats;
    assign_map(to.obstacleSig, from.obstacleSig);
    to.links = from.links;
    to.linkSig = from.linkSig;
    to.linksResolved = from.linksResolved;
}

}  // namespace

struct Physics3D::Image {
    struct Height {
        std::size_t body = 0;  // index in `bodies`
        HeightfieldShape shape;
    };
    struct Voxel {
        std::uint64_t key = 0;  // in voxelShapes
        ShapeData whole;        // the object the body collides with, which an edit changes in place
    };

    std::vector<Body> bodies;
    std::uint32_t layoutGen = 1;
    Rows rows;
    bool awakeStale = true, chainsMarked = false, bpDirty = false;
    Broadphase3D bp;
    std::unordered_map<std::uint64_t, std::size_t> index;
    std::uint64_t nextSeq = 1;
    Vec3 lastGravity;
    const World* lastWorld = nullptr;
    std::uint64_t syncCounter = 0, stepCounter = 0;
    PairList touching, frozen;
    std::uint32_t frozenLayout = 0;
    bool frozenDirty = false;
    std::vector<WarmEntry> warm;
    std::map<std::uint64_t, JointState> joints;
    std::vector<std::uint64_t> jointOrder;  // jointOrder_ as keys of `joints`
    std::vector<std::pair<Entity, Entity>> ignored;
    std::vector<WheelConstraint> wheelInput;
    bool wheelsHanded = false;
    std::vector<Wheel3D> wheels;
    std::vector<WheelState> wheelStates;
    std::vector<std::pair<std::uint64_t, std::uint64_t>> wheelSeen;
    std::vector<std::pair<std::uint64_t, std::size_t>> wheelByEntity;
    std::vector<std::uint64_t> wheeledBodies;
    std::map<std::string, std::shared_ptr<ShapeData>> shapes;
    std::uint64_t shapesLimitsGen = 0;
    std::unordered_map<std::uint64_t, VoxelShape> voxelShapes;
    std::unordered_map<std::uint64_t, std::uint64_t> voxelTerrainWarned;
    std::uint64_t voxelRevision = 0;
    std::map<std::uint64_t, NavState> navs;
    std::vector<std::uint64_t> navOrder;
    float lastDt = 0.0f;
    bool skipped = false;
    // The first `...Count` of each are in use; the others keep their storage.
    std::vector<Height> heights;
    std::vector<Voxel> voxels;
    std::size_t heightCount = 0, voxelCount = 0;
};

Physics3D::Image* Physics3D::make_image() { return new Image(); }
void Physics3D::delete_image(Image* image) { delete image; }
const World* Physics3D::image_world(const Image& image) { return image.lastWorld; }

std::size_t Physics3D::image_bytes(const Image& img) {
    std::size_t total = sizeof(Image) + img.bodies.size() * sizeof(Body) + img.index.size() * 2 * sizeof(std::size_t) +
                        (img.touching.size() + img.frozen.size()) * sizeof(PairList::value_type) +
                        img.warm.size() * sizeof(WarmEntry) + img.joints.size() * sizeof(JointState) +
                        img.wheels.size() * sizeof(Wheel3D) + img.wheelInput.size() * sizeof(WheelConstraint) +
                        img.wheelStates.size() * sizeof(WheelState);
    total += static_cast<std::size_t>(img.bp.size()) * 2 * 48;  // about two tree nodes a leaf
    for (std::size_t i = 0; i < img.heightCount; ++i) {
        const HeightfieldShape& f = img.heights[i].shape;
        total += sizeof(Image::Height) + (f.h.size() + f.bmin.size() + f.bmax.size()) * sizeof(float) + f.holes.size();
    }
    total += img.voxelCount * sizeof(Image::Voxel);
    for (const auto& [key, n] : img.navs)
        total += sizeof(NavState) + static_cast<std::size_t>(n.grid.total_count()) * sizeof(NavGrid::Span);
    return total;
}

void Physics3D::capture(Image& out) const {
    out.bodies = bodies_;
    out.layoutGen = layoutGen_;
    out.rows = rows_;
    out.awakeStale = awakeStale_;
    out.chainsMarked = chainsMarked_;
    out.bpDirty = bpDirty_;
    out.bp = bp_;
    out.index = index_;
    out.nextSeq = nextSeq_;
    out.lastGravity = lastGravity_;
    out.lastWorld = lastWorld_;
    out.syncCounter = syncCounter_;
    out.stepCounter = stepCounter_;
    out.touching = touching_;
    out.frozen = frozen_;
    out.frozenLayout = frozenLayout_;
    out.frozenDirty = frozenDirty_;
    out.warm = warm_;
    assign_map(out.joints, joints_);
    out.jointOrder.clear();
    for (const JointState* j : jointOrder_) out.jointOrder.push_back(j->e.bits());
    out.ignored = ignored_;
    out.wheelInput = wheelInput_;
    out.wheelsHanded = wheelsHanded_;
    out.wheels = wheels_;
    out.wheelStates = wheelStates_;
    out.wheelSeen = wheelSeen_;
    out.wheelByEntity = wheelByEntity_;
    out.wheeledBodies = wheeledBodies_;
    assign_map(out.shapes, shapes_);
    out.shapesLimitsGen = shapesLimitsGen_;
    out.voxelShapes = voxelShapes_;
    out.voxelTerrainWarned = voxelTerrainWarned_;
    out.voxelRevision = voxelRevision_;
    assign_map(out.navs, navs_, [](NavState& to, const NavState& from) { assign_nav(to, from); });
    out.navOrder = navOrder_;
    out.lastDt = lastDt_;
    out.skipped = skipped_;

    out.heightCount = 0;
    for (std::size_t i = 0; i < bodies_.size(); ++i) {
        const HeightfieldShape* hf = bodies_[i].hf.get();
        if (!hf) continue;
        if (out.heightCount == out.heights.size()) out.heights.emplace_back();
        Image::Height& slot = out.heights[out.heightCount++];
        slot.body = i;
        if (slot.shape.stamp != hf->stamp) slot.shape = *hf;
    }
    out.voxelCount = 0;
    for (const auto& [key, v] : voxelShapes_) {
        if (!v.whole) continue;
        if (out.voxelCount == out.voxels.size()) out.voxels.emplace_back();
        Image::Voxel& slot = out.voxels[out.voxelCount++];
        slot.key = key;
        slot.whole = *v.whole;
    }
}

void Physics3D::restore(const Image& img) {
    bodies_ = img.bodies;
    layoutGen_ = img.layoutGen;
    rows_ = img.rows;
    awakeStale_ = img.awakeStale;
    chainsMarked_ = img.chainsMarked;
    bpDirty_ = img.bpDirty;
    bp_ = img.bp;
    index_ = img.index;
    nextSeq_ = img.nextSeq;
    lastGravity_ = img.lastGravity;
    lastWorld_ = img.lastWorld;
    syncCounter_ = img.syncCounter;
    stepCounter_ = img.stepCounter;
    touching_ = img.touching;
    frozen_ = img.frozen;
    frozenLayout_ = img.frozenLayout;
    frozenDirty_ = img.frozenDirty;
    warm_ = img.warm;
    assign_map(joints_, img.joints);
    jointOrder_.clear();
    for (const std::uint64_t key : img.jointOrder) jointOrder_.push_back(&joints_.find(key)->second);
    wheelInput_ = img.wheelInput;
    wheelsHanded_ = img.wheelsHanded;
    ignored_ = img.ignored;
    wheels_ = img.wheels;
    wheelStates_ = img.wheelStates;
    wheelSeen_ = img.wheelSeen;
    wheelByEntity_ = img.wheelByEntity;
    wheeledBodies_ = img.wheeledBodies;
    assign_map(shapes_, img.shapes);
    shapesLimitsGen_ = img.shapesLimitsGen;
    voxelShapes_ = img.voxelShapes;
    voxelTerrainWarned_ = img.voxelTerrainWarned;
    voxelRevision_ = img.voxelRevision;
    assign_map(navs_, img.navs, [](NavState& to, const NavState& from) { assign_nav(to, from); });
    navOrder_ = img.navOrder;
    lastDt_ = img.lastDt;
    skipped_ = img.skipped;

    for (std::size_t i = 0; i < img.heightCount; ++i) {
        const Image::Height& slot = img.heights[i];
        HeightfieldShape& live = *bodies_[slot.body].hf;  // the object of the capture, edited or not since
        if (live.stamp != slot.shape.stamp) live = slot.shape;
    }
    for (std::size_t i = 0; i < img.voxelCount; ++i) {
        const Image::Voxel& slot = img.voxels[i];
        *voxelShapes_.find(slot.key)->second.whole = slot.whole;
    }
}

void Physics3D::hash_state(StateHasher& out) const {
    out.part("3d world");
    out.add(nextSeq_, lastGravity_, syncCounter_, stepCounter_, layoutGen_);
    out.add(bpDirty_, awakeStale_, chainsMarked_, frozenDirty_, frozenLayout_);
    out.add(lastDt_, skipped_, shapesLimitsGen_, voxelRevision_, bp_.size(), bp_.writes(), bp_.height());
    out.add(ignored_.size());
    for (const auto& [a, b] : ignored_) out.add(a.bits(), b.bits());

    for (const Body& b : bodies_) {
        const std::string name = "3d body " + b.id + " (entity " + std::to_string(b.e.index) + ")";
        out.part(name + " pose");
        out.add(b.center, b.offset, b.localOffset, b.localCom, b.comW, b.hasCom, b.lastPos, b.lastCenter);
        out.add(b.orient, b.lastEuler, b.rotated, b.rotDirty, b.originDirty, b.localScale);
        for (int k = 0; k < 3; ++k) out.add(b.rot[k], b.ax[k], b.parentAx[k]);
        out.part(name + " velocity");
        out.add(b.vel, b.angVel, b.lastAngVel, b.force, b.torque, b.lastVel, b.pendingCarry, b.carry);
        out.part(name + " sleep");
        out.add(b.asleep, b.sleepTime, b.sleepGroup, b.moved, b.boxStale, b.seen, b.startChecked);
        out.part(name + " settings");
        out.add(b.seq, b.type, b.hasRigid, b.hasShape, b.trigger, b.enabled, b.mass, b.invMass, b.gravityScale);
        out.add(b.damping, b.angDamping, b.friction, b.restitution, b.layer, b.mask, b.group, b.kind);
        out.add(b.half, b.radius, b.segHalf, b.gscale, b.lcenter, b.jointed, b.chainDrag, b.posed, b.jointDrag);
        out.add(b.iterations, b.navObstacle, b.navWalkable, b.rotDyn, b.invI, b.rollMu, b.inertiaScale);
        out.add(b.rollWithMotion, b.wheels, b.problem, b.meshName, b.noCollide.size());
        for (const std::uint64_t other : b.noCollide) out.add(other);
        out.part(name + " character");
        out.add(b.character, b.stepOffset, b.slopeLimit, b.skin, b.carriedByPlatforms, b.applyWeight, b.charMass);
        out.add(b.pushStrength, b.support, b.pendingTurn, b.doll, b.dollPart, b.limp);
        out.add(b.held, b.heldStep, b.heldStamp, b.heldCenter, b.heldQuat, b.heldRawVel, b.heldRawSpin);
        if (b.proxy != Broadphase3D::kNone) {
            out.part(name + " broad phase box");
            const Aabb3& box = bp_.fat(b.proxy);
            out.add(box.lo, box.hi, bp_.payload(b.proxy));
        }
        if (b.data) out.add(b.data->revision);
        if (b.hf) {
            out.part(name + " heightfield");
            out.add(b.hf->valid, b.hf->rows, b.hf->cols, b.hf->minH, b.hf->maxH, b.hf->revision);
            for (const float v : b.hf->h) out.add(v);
            for (const std::uint8_t v : b.hf->holes) out.add(v);
        }
    }

    out.part("3d pairs");
    for (const PairList* list : {&touching_, &frozen_}) {
        out.add(list->size());
        for (const auto& [key, state] : *list) out.add(key.first, key.second, state.a, state.b, state.trigger);
    }
    out.part("3d contact impulses");
    out.add(warm_.size());
    for (const WarmEntry& w : warm_) {
        out.add(w.key.first, w.key.second, w.count);
        for (int k = 0; k < w.count; ++k) out.add(w.pt[k].pos, w.pt[k].id, w.pt[k].jn, w.pt[k].jt);
    }

    for (const JointState* joint : jointOrder_) {
        const JointState& j = *joint;
        out.part("3d joint of entity " + std::to_string(j.e.index));
        out.add(j.e, j.conn, j.seqA, j.seqB, j.active, j.type, j.broken, j.built, j.stepped, j.live);
        out.add(j.pImp, j.aImp, j.lowImp, j.upImp, j.motorImp, j.swingImp, j.twistLowImp, j.twistUpImp);
        out.add(j.rodImp, j.springImp, j.angle, j.translation, j.position, j.anchorA, j.anchorB, j.axisA, j.axisB);
        out.add(j.rest, j.restLength, j.stallTime, j.settling, j.restTime, j.restError, j.target, j.wokeTarget);
        out.add(j.driveImp, j.driveOn, j.corrP, j.corrL, j.carriedP, j.carriedL, j.problem, j.record.size());
        for (const float v : j.record) out.add(v);
        for (const DofImpulse& d : j.dofImp) out.add(d.lock, d.low, d.up, d.motor, d.spring);
    }

    out.part("3d wheels");
    out.add(wheelsHanded_, wheels_.size());
    for (const Wheel3D& w : wheels_) {
        out.add(w.key, w.entity, w.chassisEntity, w.usable, w.cast, w.hit, w.live, w.chassis, w.ground, w.partner);
        out.add(w.lambdaN, w.lambdaF, w.lambdaS, w.lambdaL, w.omega, w.omegaFree, w.x, w.warmGround);
        out.add(w.groundCenter, w.groundRot[0], w.groundRot[1], w.groundRot[2]);
        out.add(w.out.grounded, w.out.ground, w.out.point, w.out.normal, w.out.compression, w.out.load);
        out.add(w.out.slipRatio, w.out.slipAngle, w.out.angularSpeed, w.out.longitudinal, w.out.lateral, w.out.force);
        out.add(w.out.antiLock, w.out.traction);
        out.add(w.in.driveTorque, w.in.brakeTorque, w.in.angularSpeed, w.in.anchor, w.in.forward);
        // (the group a wheel turns with, its inertia and its spin are worked out again in every step from these)
        out.add(w.lock, w.spin, w.in.lockSpeed, w.in.lockSum, w.in.spinPartner, w.in.antiLockSlip, w.in.tractionSlip);
    }
    for (const auto& [wheel, chassis] : wheelSeen_) out.add(wheel, chassis);
    for (const std::uint64_t e : wheeledBodies_) out.add(e);

    for (const std::uint64_t key : navOrder_) {
        const auto found = navs_.find(key);
        if (found == navs_.end()) continue;
        const NavState& n = found->second;
        out.part("3d navigation " + n.id);
        out.add(n.e, n.position, n.baked, n.attempted, n.stale, n.sig, n.error, n.linkSig, n.linksResolved);
        out.add(n.grid.span_count(), n.grid.total_count());
        for (int s = 0; s < n.grid.total_count(); ++s) {
            const NavGrid::Span& span = n.grid.span(s);
            out.add(span.y, span.ceil, span.cell, span.region, span.block, span.eroded);
        }
        for (const auto& [body, sig] : n.obstacleSig) out.add(body, sig);
        for (const NavState::Link& l : n.links) out.add(l.id, l.from, l.to, l.bidirectional, l.cost, l.connected);
    }
}

}  // namespace fa::detail
