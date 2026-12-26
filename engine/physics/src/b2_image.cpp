// Box2D 3.1.1 has no snapshot, so this walks b2World through its internal headers (external/ is not edited): the struct
// is copied whole, then the contents of each buffer it owns. A restore keeps the buffers the live world has (growing the
// ones that are too small) and writes the saved contents into them. What a step rebuilds from scratch is left alone: the
// stack allocator, the per-worker bit sets, the debug-draw bit sets, the broad phase's pair lists and the trees' rebuild
// buffers.
//
// A Box2D update can add a buffer this list does not have, and nothing would fail until a replay drifts: review this
// file against world.h, solver_set.h, constraint_graph.h and broad_phase.h then (test_snapshot.cpp fails on a new version).
#include "b2_image.h"

#include <cstddef>
#include <cstring>

// The public headers first and outside extern "C": math_functions.h has C++ operators. MSVC warns inside Box2D's own
// headers (bitset.h narrows a size_t), which this file cannot fix.
#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4267)
#endif
extern "C" {
#include "body.h"
#include "contact.h"
#include "core.h"
#include "island.h"
#include "sensor.h"
#include "shape.h"
#include "solver_set.h"
#include "world.h"

// b2_joint_sizes.c: joint.h is not a header MSVC reads as C++, so b2Joint and b2JointSim are incomplete here.
int fa_b2_joint_size(void);
int fa_b2_joint_sim_size(void);
}
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

namespace fa::detail {
namespace {

template <class T>
std::size_t size_of() {
    if constexpr (std::is_same_v<T, b2Joint>)
        return static_cast<std::size_t>(fa_b2_joint_size());
    else if constexpr (std::is_same_v<T, b2JointSim>)
        return static_cast<std::size_t>(fa_b2_joint_sim_size());
    else
        return sizeof(T);
}

template <class T>
int bytes_of(int count) {
    return static_cast<int>(static_cast<std::size_t>(count) * size_of<T>());
}

struct Writer {
    static constexpr bool loading = false;
    std::vector<std::uint8_t>& out;

    void raw(const void* p, std::size_t n) {
        if (n == 0) return;
        const auto* b = static_cast<const std::uint8_t*>(p);
        out.insert(out.end(), b, b + n);
    }
    // count items of a buffer (b2...Array, a bit set, a hash set, a plain pointer)
    template <class T>
    void items(T*& data, int count) {
        raw(data, static_cast<std::size_t>(count) * size_of<T>());
    }
};

struct Reader {
    static constexpr bool loading = true;
    const std::uint8_t* at;

    void raw(void* p, std::size_t n) {
        if (n == 0) return;
        std::memcpy(p, at, n);
        at += n;
    }
    template <class T>
    void items(T*& data, int count) {
        raw(data, static_cast<std::size_t>(count) * size_of<T>());
    }
};

// b2...Array: `a` is the header of the image (when loading), `live` the header that owns the buffer now.
template <class IO, class A>
void array(IO& io, A& a, const A& live) {
    using T = std::remove_reference_t<decltype(*a.data)>;
    if constexpr (IO::loading) {
        const int savedCapacity = a.capacity;
        a.data = live.data;
        a.capacity = live.capacity;
        // A sensor of the image whose place holds none now has no buffers: Box2D gives every sensor its own from the start
        // and sorts them without a look at the pointer (qsort of nothing, undefined with a null one).
        if (a.capacity < a.count || (a.data == nullptr && savedCapacity > 0)) {
            b2Free(a.data, bytes_of<T>(a.capacity));
            a.data = static_cast<T*>(b2Alloc(bytes_of<T>(savedCapacity)));
            a.capacity = savedCapacity;
        }
    }
    io.items(a.data, a.count);
}

template <class IO>
void bit_set(IO& io, b2BitSet& s, const b2BitSet& live) {
    if constexpr (IO::loading) {
        s.bits = live.bits;
        s.blockCapacity = live.blockCapacity;
        // The blocks past blockCount must read as zero when the set grows in place.
        if (s.blockCapacity < s.blockCount) {
            b2Free(s.bits, bytes_of<std::uint64_t>(static_cast<int>(s.blockCapacity)));
            s.blockCapacity = s.blockCount;
            s.bits = static_cast<std::uint64_t*>(b2Alloc(bytes_of<std::uint64_t>(static_cast<int>(s.blockCapacity))));
        } else if (s.blockCapacity > s.blockCount) {
            std::memset(s.bits + s.blockCount, 0, (s.blockCapacity - s.blockCount) * sizeof(std::uint64_t));
        }
    }
    io.items(s.bits, static_cast<int>(s.blockCount));
}

// A buffer whose size is part of its meaning (a hash table, a tree's node pool with its free list): the same size.
template <class IO, class T>
void exact(IO& io, T*& data, int count, T* liveData, int liveCount) {
    if constexpr (IO::loading) {
        data = liveData;  // may be the same variable
        if (liveCount != count) {
            b2Free(data, bytes_of<T>(liveCount));
            data = count > 0 ? static_cast<T*>(b2Alloc(bytes_of<T>(count))) : nullptr;
        }
    }
    io.items(data, count);
}

template <class IO>
void hash_set(IO& io, b2HashSet& s, const b2HashSet& live) {
    exact(io, s.items, static_cast<int>(s.capacity), live.items, static_cast<int>(live.capacity));
}

// An array whose elements own buffers: the outer array, then each element's (`each(element, liveElement)`); the buffers
// of live elements past the saved count are freed (`drop`).
template <class IO, class A, class Each, class Drop>
void owners(IO& io, A& a, const A& live, Each each, Drop drop) {
    using T = std::remove_reference_t<decltype(*a.data)>;
    thread_local std::vector<T> was;  // (kept: a warm restore allocates nothing)
    if constexpr (IO::loading) was.assign(live.data, live.data + live.count);  // before the image overwrites them
    array(io, a, live);
    for (int i = 0; i < a.count; ++i) {
        T none{};
        T& old = IO::loading ? (static_cast<std::size_t>(i) < was.size() ? was[static_cast<std::size_t>(i)] : none)
                             : a.data[i];
        each(a.data[i], old);
    }
    if constexpr (IO::loading)
        for (std::size_t i = static_cast<std::size_t>(a.count); i < was.size(); ++i) drop(was[i]);
}

template <class A>
void destroy(A& a) {
    b2Free(a.data, bytes_of<std::remove_reference_t<decltype(*a.data)>>(a.capacity));
}

// b2TreeNode is declared in dynamic_tree.c only: its size is what the public byte count of a live tree says.
int tree_node_size(const b2DynamicTree& t) {
    const int scratch = static_cast<int>(sizeof(int) + sizeof(b2AABB) + sizeof(b2Vec2) + sizeof(int));
    return (b2DynamicTree_GetByteCount(&t) - static_cast<int>(sizeof(b2DynamicTree)) - t.rebuildCapacity * scratch) /
           t.nodeCapacity;
}

// `w` is the struct being written from or into; `live` holds the buffers (the same struct when writing).
template <class IO>
void walk(IO& io, b2World& w, const b2World& live) {
    if constexpr (IO::loading) {
        // Scratch: keep what the live world has.
        w.arena = live.arena;
        w.taskContexts = live.taskContexts;
        w.sensorTaskContexts = live.sensorTaskContexts;
        w.debugBodySet = live.debugBodySet;
        w.debugJointSet = live.debugJointSet;
        w.debugContactSet = live.debugContactSet;
        w.debugIslandSet = live.debugIslandSet;
    }

    b2BroadPhase& bp = w.broadPhase;
    const b2BroadPhase& lbp = live.broadPhase;
    for (int i = 0; i < b2_bodyTypeCount; ++i) {
        b2DynamicTree& t = bp.trees[i];
        const b2DynamicTree& lt = lbp.trees[i];
        const int nodeSize = tree_node_size(lt);  // before the scratch capacity changes hands
        auto* nodes = reinterpret_cast<std::uint8_t*>(lt.nodes);
        const int liveNodeBytes = lt.nodeCapacity * nodeSize;
        if constexpr (IO::loading) {
            t.leafIndices = lt.leafIndices;
            t.leafBoxes = lt.leafBoxes;
            t.leafCenters = lt.leafCenters;
            t.binIndices = lt.binIndices;
            t.rebuildCapacity = lt.rebuildCapacity;
        }
        exact(io, nodes, t.nodeCapacity * nodeSize, nodes, liveNodeBytes);
        t.nodes = reinterpret_cast<b2TreeNode*>(nodes);
    }
    hash_set(io, bp.moveSet, lbp.moveSet);
    hash_set(io, bp.pairSet, lbp.pairSet);
    array(io, bp.moveArray, lbp.moveArray);
    if constexpr (IO::loading) {
        bp.moveResults = lbp.moveResults;
        bp.movePairs = lbp.movePairs;
    }

    for (int i = 0; i < B2_GRAPH_COLOR_COUNT; ++i) {
        b2GraphColor& c = w.constraintGraph.colors[i];
        const b2GraphColor& lc = live.constraintGraph.colors[i];
        bit_set(io, c.bodySet, lc.bodySet);
        array(io, c.contactSims, lc.contactSims);
        array(io, c.jointSims, lc.jointSims);
    }

    array(io, w.bodyIdPool.freeArray, live.bodyIdPool.freeArray);
    array(io, w.solverSetIdPool.freeArray, live.solverSetIdPool.freeArray);
    array(io, w.jointIdPool.freeArray, live.jointIdPool.freeArray);
    array(io, w.contactIdPool.freeArray, live.contactIdPool.freeArray);
    array(io, w.islandIdPool.freeArray, live.islandIdPool.freeArray);
    array(io, w.shapeIdPool.freeArray, live.shapeIdPool.freeArray);
    array(io, w.chainIdPool.freeArray, live.chainIdPool.freeArray);

    array(io, w.bodies, live.bodies);
    array(io, w.joints, live.joints);
    array(io, w.contacts, live.contacts);
    array(io, w.islands, live.islands);
    array(io, w.shapes, live.shapes);

    owners(
        io, w.solverSets, live.solverSets,
        [&io](b2SolverSet& s, const b2SolverSet& old) {
            // A set that was free in the image must be free again, buffers included: Box2D makes a new sleeping set by
            // zeroing the slot, so a buffer left in it would be lost (solver_set.c, b2TrySleepIsland).
            if constexpr (IO::loading) {
                if (s.setIndex == B2_NULL_INDEX) {
                    b2SolverSet gone = old;
                    destroy(gone.bodySims);
                    destroy(gone.bodyStates);
                    destroy(gone.jointSims);
                    destroy(gone.contactSims);
                    destroy(gone.islandSims);
                    s = b2SolverSet{};
                    s.setIndex = B2_NULL_INDEX;
                    return;
                }
            }
            array(io, s.bodySims, old.bodySims);
            array(io, s.bodyStates, old.bodyStates);
            array(io, s.jointSims, old.jointSims);
            array(io, s.contactSims, old.contactSims);
            array(io, s.islandSims, old.islandSims);
        },
        [](b2SolverSet& s) {
            destroy(s.bodySims);
            destroy(s.bodyStates);
            destroy(s.jointSims);
            destroy(s.contactSims);
            destroy(s.islandSims);
        });

    // A destroyed chain has null pointers; a live one's buffers have exactly the sizes its counts say.
    owners(
        io, w.chainShapes, live.chainShapes,
        [&io](b2ChainShape& c, const b2ChainShape& old) {
            const int indices = c.id == B2_NULL_INDEX ? 0 : c.count;
            const int materials = c.id == B2_NULL_INDEX ? 0 : c.materialCount;
            exact(io, c.shapeIndices, indices, old.shapeIndices, old.shapeIndices != nullptr ? old.count : 0);
            exact(io, c.materials, materials, old.materials, old.materials != nullptr ? old.materialCount : 0);
        },
        [](b2ChainShape& c) {
            if (c.shapeIndices != nullptr) b2Free(c.shapeIndices, bytes_of<int>(c.count));
            if (c.materials != nullptr) b2Free(c.materials, bytes_of<b2SurfaceMaterial>(c.materialCount));
        });

    owners(
        io, w.sensors, live.sensors,
        [&io](b2Sensor& s, const b2Sensor& old) {
            array(io, s.overlaps1, old.overlaps1);
            array(io, s.overlaps2, old.overlaps2);
        },
        [](b2Sensor& s) {
            destroy(s.overlaps1);
            destroy(s.overlaps2);
        });

    // Events are kept too: those of a destroy between steps are reported by the next one.
    array(io, w.bodyMoveEvents, live.bodyMoveEvents);
    array(io, w.sensorBeginEvents, live.sensorBeginEvents);
    array(io, w.contactBeginEvents, live.contactBeginEvents);
    for (int i = 0; i < 2; ++i) {
        array(io, w.sensorEndEvents[i], live.sensorEndEvents[i]);
        array(io, w.contactEndEvents[i], live.contactEndEvents[i]);
    }
    array(io, w.contactHitEvents, live.contactHitEvents);
}

b2World* world_of(b2WorldId id) {
    if (id.index1 < 1 || id.index1 > B2_MAX_WORLDS) return nullptr;
    b2World* w = b2GetWorld(id.index1 - 1);
    return w->inUse && !w->locked ? w : nullptr;
}

}  // namespace

void b2_image_capture(b2WorldId id, B2WorldImage& out) {
    out.bytes.clear();
    out.id = b2_nullWorldId;
    b2World* w = world_of(id);
    if (w == nullptr) return;
    out.id = id;
    Writer io{out.bytes};
    io.raw(w, sizeof(b2World));
    walk(io, *w, *w);
}

B2Restore b2_image_check(b2WorldId id, const B2WorldImage& image) {
    const b2World* w = world_of(id);
    if (w == nullptr || image.bytes.size() < sizeof(b2World)) return B2Restore::NoWorld;
    if (image.id.index1 != id.index1) return B2Restore::OtherSlot;
    int workers = 0;  // the scratch the live world keeps has one entry per worker
    std::memcpy(&workers, image.bytes.data() + offsetof(b2World, workerCount), sizeof(workers));
    return workers == w->workerCount ? B2Restore::Done : B2Restore::OtherWorkers;
}

B2Restore b2_image_restore(b2WorldId id, const B2WorldImage& image) {
    const B2Restore possible = b2_image_check(id, image);
    if (possible != B2Restore::Done) return possible;
    b2World* w = world_of(id);
    const b2World live = *w;
    Reader io{image.bytes.data()};
    io.raw(w, sizeof(b2World));
    walk(io, *w, live);
    return B2Restore::Done;
}

}  // namespace fa::detail
