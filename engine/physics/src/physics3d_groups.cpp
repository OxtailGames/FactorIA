// Solving the constraints of groups that share no dynamic body on the job threads. A crowd of jointed characters is many
// such groups: each one's passes are independent of the others', so they run apart and give the same bits as one sweep
// over all of them.
#include <algorithm>
#include <functional>

#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {
// Fewer constraint solves than this are done sooner on the calling thread than handed to others.
constexpr std::size_t kMinParallelSolves = 1024;
constexpr std::size_t kMinChunkItems = 24;  // constraints of one chunk, so that a chunk is worth a thread
constexpr std::size_t kChunks = 32;         // ...and about how many chunks a big step makes
}  // namespace

bool SolveGroups::threads() { return jobs::running() && !jobs::inline_mode() && jobs::worker_count() > 0; }

bool SolveGroups::split(std::size_t bodies) {
    const std::size_t items = ends.size();
    sets_.reset(bodies);
    for (const auto& [a, b] : ends)
        if (a != kNone && b != kNone) sets_.unite(a, b);
    groupOf_.assign(bodies, kNone);
    itemGroup_.resize(items);
    start_.clear();
    for (std::size_t i = 0; i < items; ++i) {
        const auto [a, b] = ends[i];
        std::size_t& group = groupOf_[sets_.find(a != kNone ? a : b)];
        if (group == kNone) {
            group = start_.size();
            start_.push_back(0);
        }
        itemGroup_[i] = group;
        ++start_[group];
    }
    const std::size_t groups = start_.size();
    std::size_t total = 0;
    for (std::size_t& s : start_) s = total += s;  // one past each group's last entry...
    start_.push_back(total);
    order_.resize(items);
    for (std::size_t i = items; i-- > 0;) order_[--start_[itemGroup_[i]]] = i;  // ...and back to its first
    // Some tens of chunks, so that a thread with small groups takes more of them. Their size depends only on the scene:
    // what a step queues is the same whatever the number of threads.
    const std::size_t grain = std::max(items / kChunks, kMinChunkItems);
    chunks_.assign(1, 0);
    std::size_t held = 0;
    for (std::size_t g = 0; g < groups; ++g) {
        held += start_[g + 1] - start_[g];
        if (held < grain) continue;
        chunks_.push_back(g + 1);
        held = 0;
    }
    if (chunks_.back() != groups) chunks_.push_back(groups);
    return chunks_.size() > 2;
}

void SolveGroups::run(std::string_view name,
                      const std::function<void(const std::size_t*, const std::size_t*)>& fn) const {
    const auto chunk = [&](const jobs::Chunk& c) {
        for (std::size_t g = chunks_[c.begin]; g < chunks_[c.end]; ++g)
            fn(order_.data() + start_[g], order_.data() + start_[g + 1]);
    };
    // (By reference: a std::function that holds one allocates nothing.)
    // It fails only when a chunk throws, and the solver throws nothing. Never repeated on this thread: a group that already
    // ran would be solved twice.
    const auto r = jobs::parallel_for(name, chunks_.size() - 1, 1, std::cref(chunk));
    if (!r.ok()) FA_ERROR("physics", "3D solve on the job threads failed: {}", r.error().message);
}

bool Physics3D::solve_in_groups(int from, int iterations, int mode, float h, const Soft& soft, const Soft& softStatic) {
    const std::vector<RigidContact*>& contacts = sc_.passContacts;
    const std::vector<JointState*>& joints = sc_.passJoints;
    const std::size_t items = contacts.size() + joints.size();
    if (items * std::size_t(iterations - from) < kMinParallelSolves || !SolveGroups::threads()) return false;
    SolveGroups& groups = sc_.solveGroups;
    groups.ends.clear();
    auto owned = [&](std::size_t i) { return bodies_[i].type == BodyType::Dynamic ? i : SolveGroups::kNone; };
    for (const RigidContact* rc : contacts) groups.ends.push_back({owned(rc->ia), owned(rc->ib)});
    for (const JointState* j : joints)
        groups.ends.push_back({owned(j->ia), j->hasB ? owned(j->ib) : SolveGroups::kNone});
    if (!groups.split(bodies_.size())) return false;
    auto budget = [&](std::size_t a, std::size_t b) { return std::max(bodies_[a].iterations, bodies_[b].iterations); };
    const std::size_t contactCount = contacts.size();
    // One group: its contacts, then its joints, pass after pass, in the order and directions of the one sweep.
    const auto work = [&](const std::size_t* first, const std::size_t* last) {
        const std::size_t* mid = std::lower_bound(first, last, contactCount);
        const std::size_t nc = std::size_t(mid - first), nj = std::size_t(last - mid);
        int top = 0;
        for (const std::size_t* i = first; i != mid; ++i)
            top = std::max(top, budget(contacts[*i]->ia, contacts[*i]->ib));
        for (const std::size_t* i = mid; i != last; ++i) {
            const JointState& j = *joints[*i - contactCount];
            top = std::max(top, budget(j.ia, j.hasB ? j.ib : j.ia));
        }
        for (int it = from; it < std::min(top, iterations); ++it) {
            for (std::size_t ri = 0; ri < nc; ++ri) {
                RigidContact& rc = *contacts[first[(it & 1) ? nc - 1 - ri : ri]];
                if (it < budget(rc.ia, rc.ib)) solve_manifold(bodies_, rc, mode, h, soft, softStatic);
            }
            for (std::size_t ri = 0; ri < nj; ++ri)
                solve_joint(*joints[mid[(it & 1) ? nj - 1 - ri : ri] - contactCount], it, h);
        }
    };
    groups.run("physics3d.solve", std::cref(work));
    return true;
}

}  // namespace fa::detail
