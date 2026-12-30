#include "renderer_clusters.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include "fa/core/log.h"
#include "gpu/sokol_shaders.h"
#include "render_features.h"
#include "render_internal.h"
#include "shader_cache.h"
#include "renderer_gpu_scene.h"
#include "shaders/cluster_cull.glsl.h"
#include "shaders/mesh_cluster.glsl.h"

namespace fa::render {

namespace {

// Runs, clusters tested, triangles, unused; then the chosen clusters of each part and the triangles of each part.
constexpr std::uint32_t kCtrlWords = 4 + 2 * kClusterMaxParts;
// All the lists of chosen clusters of one camera together; past it every list gets less room.
constexpr std::uint64_t kRunEntries = 4u << 20;

}  // namespace

// ---------------------------------------------------------------- the passes

namespace {

bool fit(gpu::Device& device, ClusterPasses::Store& s, std::size_t need, const gpu::BufferUsage& usage,
         const char* label) {
    if (need <= s.bytes) return true;
    const std::size_t size = std::max<std::size_t>(std::bit_ceil(need), 1024);
    if (s.view.id) device.destroy_view(s.view);
    if (s.buffer.id) device.destroy_buffer(s.buffer);
    s = {};
    gpu::BufferDesc d{};
    d.size = size;
    d.usage = usage;
    d.label = label;
    s.buffer = device.make_buffer(d);
    if (s.buffer.id && device.state(s.buffer) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = s.buffer;
        vd.label = label;
        s.view = device.make_view(vd);
    }
    if (!s.view.id || device.state(s.view) != gpu::ResourceState::Valid) {
        if (s.buffer.id) device.destroy_buffer(s.buffer);
        s = {};
        return false;
    }
    s.bytes = size;
    return true;
}

// The six planes of a view-projection, pointing in.
void frustum_planes(const Mat4& m, bool depthZeroToOne, float out[6][4]) {
    const auto row = [&](int i) { return std::array<float, 4>{m.m[i], m.m[4 + i], m.m[8 + i], m.m[12 + i]}; };
    const std::array<float, 4> x = row(0), y = row(1), z = row(2), w = row(3);
    for (int k = 0; k < 4; ++k) {
        out[0][k] = w[k] + x[k];
        out[1][k] = w[k] - x[k];
        out[2][k] = w[k] + y[k];
        out[3][k] = w[k] - y[k];
        out[4][k] = depthZeroToOne ? z[k] : w[k] + z[k];
        out[5][k] = w[k] - z[k];
    }
    for (int p = 0; p < 6; ++p) {
        const float length = std::sqrt(out[p][0] * out[p][0] + out[p][1] * out[p][1] + out[p][2] * out[p][2]);
        if (length > 1.0e-12f) {
            for (int k = 0; k < 4; ++k) out[p][k] /= length;
        } else {
            out[p][0] = out[p][1] = out[p][2] = 0.0f;
            out[p][3] = 1.0f;
        }
    }
}

}  // namespace

void ClusterShaders::destroy(Gpu& gpu) {
    for (gpu::Shader* shader : {&expand, &cull, &finish, &expandSkin, &cullSkin}) {
        if (shader->id) gpu.destroy_shader(*shader);
        *shader = {};
    }
    tried = false;
}

bool ClusterPasses::prepare(Gpu& gpu, ClusterShaders& shaders) {
    gpu::Device& device = gpu.device();
    if (!shaders.tried) {
        shaders.tried = true;
        shaders.expand = make_shader(
            device, gpu::generated_shader_desc(device, cluster_cull_cluster_expand_shader_desc), "cluster_expand");
        shaders.cull = make_shader(device, gpu::generated_shader_desc(device, cluster_cull_cluster_cull_shader_desc),
                                   "cluster_cull");
        shaders.finish = make_shader(
            device, gpu::generated_shader_desc(device, cluster_cull_cluster_finish_shader_desc), "cluster_finish");
        shaders.expandSkin =
            make_shader(device, gpu::generated_shader_desc(device, cluster_cull_cluster_expand_skin_shader_desc),
                        "cluster_expand_skin");
        shaders.cullSkin =
            make_shader(device, gpu::generated_shader_desc(device, cluster_cull_cluster_cull_skin_shader_desc),
                        "cluster_cull_skin");
    }
    for (const gpu::Shader shader :
         {shaders.expand, shaders.cull, shaders.finish, shaders.expandSkin, shaders.cullSkin})
        if (!shader.id || device.state(shader) != gpu::ResourceState::Valid || !gpu.compute_pipeline(shader).id)
            return false;
    return true;
}

std::vector<std::uint32_t> share_lists(std::span<const ListWant> wants, std::uint64_t entries) {
    std::uint64_t camera = 0, others = 0;
    for (const ListWant& w : wants) (w.camera ? camera : others) += w.each * w.parts;
    std::uint64_t cameraShare = camera, othersShare = others;
    if (camera + others > entries) {
        cameraShare = std::min(camera, std::max(entries - std::min(others, entries), entries - entries / 4));
        othersShare = entries - cameraShare;
    }
    std::vector<std::uint32_t> out;
    out.reserve(wants.size());
    for (const ListWant& w : wants) {
        const std::uint64_t whole = w.camera ? camera : others, share = w.camera ? cameraShare : othersShare;
        const std::uint64_t each = whole > share ? std::max<std::uint64_t>(w.each * share / whole, 1) : w.each;
        out.push_back(std::uint32_t(each));
    }
    return out;
}

float next_error_scale(float scale, std::span<const ListFill> lists) {
    bool overflowed = false, roomy = true;
    for (const ListFill& l : lists) {
        overflowed = overflowed || l.used > l.capacity;
        roomy = roomy && (!l.bounded || l.used * 4 < l.capacity);
    }
    if (overflowed) return std::min(scale * 1.5f, 16.0f);
    return roomy ? std::max(scale / 1.02f, 1.0f) : scale;
}

bool ClusterPasses::lay_out(Gpu& gpu, std::vector<ClusterCut>& cuts, const ClusterCopy& copy) {
    // What each list would take if every cluster of the source triangles of every instance were chosen, within the caps.
    std::vector<ListWant> listWants, runWants;
    for (ClusterCut& cut : cuts) {
        std::uint64_t leaves = 0;
        for (const ClusterPart& p : cut.model->parts) leaves = std::max<std::uint64_t>(leaves, p.leafClusters);
        cut.listMost = std::max<std::uint64_t>(leaves * cut.instances, 1);
        const std::uint64_t perInstance = (cut.model->clusters + 63u) / 64u + cut.model->levels;
        cut.runsMost = std::max<std::uint64_t>(perInstance * cut.instances, 1);
        listWants.push_back(
            {std::min<std::uint64_t>(cut.listMost, listCap_), std::uint32_t(cut.model->parts.size()), !cut.shadow});
        runWants.push_back({std::min<std::uint64_t>(cut.runsMost, listCap_), 1, !cut.shadow});
    }
    const std::vector<std::uint32_t> listShare = share_lists(listWants, kClusterListEntries);
    const std::vector<std::uint32_t> runShare = share_lists(runWants, kRunEntries);
    std::vector<ListWant> triWants;
    std::uint64_t triMost = 0;
    for (std::size_t i = 0; i < cuts.size(); ++i) {
        const ListWant& w = listWants[i];
        triWants.push_back({cuts[i].indices ? w.each * kClusterTriangles : 0, w.parts, w.camera});
        triMost += triWants.back().each * w.parts;
    }
    // Where they do not all fit, the lists of what the depth pyramid's second look finds, nearly empty, ask for less.
    if (triMost > indexCap_)
        for (std::size_t i = 0; i < cuts.size(); ++i)
            if (cuts[i].occlude) triWants[i].each /= 4;
    const std::vector<std::uint32_t> triShare = share_lists(triWants, indexCap_);
    std::uint64_t triangles = 0;
    std::uint32_t lists = 0, runs = 0, draws = 0, index = 0;
    for (ClusterCut& cut : cuts) {
        cut.listCapacity = listShare[index];
        cut.runsCapacity = runShare[index];
        cut.ctrlBase = index * kCtrlWords;
        cut.listBase = lists;
        cut.runsBase = runs;
        cut.drawsBase = draws;
        cut.dispatchAt = index * 3;
        // No room for one whole cluster, or none left (each list has one entry at least): without indices.
        const std::uint64_t parts = cut.model->parts.size();
        std::uint64_t each = triShare[index];
        if (each < kClusterTriangles || triangles + each * parts > indexCap_) each = 0;
        if (!cut.indices) each = 0;
        cut.triBase = std::uint32_t(triangles);
        cut.triCapacity = std::uint32_t(each);
        triangles += each * parts;
        lists += cut.listCapacity * std::uint32_t(cut.model->parts.size());
        runs += cut.runsCapacity;
        draws += std::uint32_t(cut.model->parts.size()) * 10;  // two indexed draws a part (cluster_finish)
        ++index;
    }
    // The wants of each model, after the counters: one word a page of its file, whatever view writes it.
    const std::vector<Wants> before = std::move(wants_);
    const std::uint32_t ctrlBefore = ctrl_.buffer.id;
    wants_.clear();
    std::uint32_t words = index * kCtrlWords;
    for (ClusterCut& cut : cuts) {
        const auto found =
            std::find_if(wants_.begin(), wants_.end(), [&](const Wants& w) { return w.serial == cut.model->serial; });
        if (found != wants_.end()) {
            cut.wantBase = found->base;
            continue;
        }
        cut.wantBase = words;
        wants_.push_back({cut.model->serial, words, cut.model->pages});
        words += cut.model->pages;
    }
    ctrlWords_ = words;
    std::vector<std::uint64_t> layout;
    layout.reserve(cuts.size() * 3);
    for (const ClusterCut& cut : cuts) {
        layout.push_back(cut.view);
        layout.push_back(cut.model->serial);
        layout.push_back(cut.model->parts.size());
    }
    gpu::BufferUsage plain{};
    plain.storageBuffer = true;
    gpu::BufferUsage copied{};  // tests read the list back
    copied.storageBuffer = true;
    copied.copySrc = true;
    gpu::BufferUsage counted{};
    counted.storageBuffer = true;
    counted.copyDst = true;
    counted.copySrc = true;
    gpu::BufferUsage arguments{};
    arguments.storageBuffer = true;
    arguments.indirect = true;
    arguments.copySrc = true;  // tests read the draws back
    gpu::BufferUsage indices{};
    indices.storageBuffer = true;
    indices.indexBuffer = true;
    gpu::Device& device = gpu.device();
    const std::size_t ctrlBytes = ctrlWords_ * 4;
    if (!fit(device, ctrl_, ctrlBytes, counted, "cluster-ctrl") ||
        !fit(device, runs_, std::size_t(runs) * 8, plain, "cluster-runs") ||
        !fit(device, list_, std::size_t(lists) * 8, copied, "cluster-list") ||
        !fit(device, draws_, std::size_t(draws) * 4, arguments, "cluster-draws") ||
        !fit(device, dispatch_, std::size_t(index) * 12, arguments, "cluster-dispatch"))
        return false;
    if (!fit(device, index_, (std::size_t(kClusterSequential) + std::size_t(triangles) * 3) * 4, indices,
             "cluster-indices")) {
        // No memory for them: the clusters are drawn without, from now on (asking again would fail in every frame).
        indexCap_ = 0;
        for (ClusterCut& cut : cuts) cut.triBase = cut.triCapacity = 0;
        if (!fit(device, index_, std::size_t(kClusterSequential) * 4, indices, "cluster-indices")) return false;
    }
    layout.push_back(ctrl_.buffer.id);
    laidOut_ = std::move(layout);
    zero_.assign(ctrlWords_, 0);
    // Wants that nothing has read yet stay: only the counters in front of them start again.
    const bool keep = gathered_ && ctrl_.buffer.id == ctrlBefore && before.size() == wants_.size() &&
                      std::equal(before.begin(), before.end(), wants_.begin(), [](const Wants& a, const Wants& b) {
                          return a.serial == b.serial && a.base == b.base && a.pages == b.pages;
                      });
    gathered_ = later_ && !wants_.empty();
    const ClusterSegment whole{0, 0, keep ? std::size_t(index) * kCtrlWords * 4 : ctrlBytes};
    return zero_.empty() || copy(zero_.data(), whole.size, ctrl_.buffer, std::span<const ClusterSegment>(&whole, 1));
}

void ClusterPasses::run(Gpu& gpu, const ClusterShaders& shaders, const std::vector<ClusterCut>& cuts, std::size_t first,
                        std::size_t end, const ClusterCutCamera& camera, const Input& in) {
    if (first >= end) return;
    struct Params {  // the generated type aligns itself, which GCC says a template argument loses
        cluster_cull_mc_cut_t u;
    };
    std::vector<Params> params(end - first);
    for (std::size_t i = first; i < end; ++i) {
        const ClusterCut& cut = cuts[i];
        cluster_cull_mc_cut_t& u = params[i - first].u;
        u = {};
        frustum_planes(cut.viewProj, camera.depthZeroToOne, u.planes);
        std::memcpy(u.view_proj, cut.viewProj.m, sizeof(u.view_proj));
        std::memcpy(u.eye, cut.eye.data(), sizeof(u.eye));
        u.cam_eye[0] = camera.eye.x;
        u.cam_eye[1] = camera.eye.y;
        u.cam_eye[2] = camera.eye.z;
        u.cam_eye[3] = camera.perspective ? 1.0f : 0.0f;
        u.lod[0] = cut.pixelsPerUnit;
        u.lod[1] = camera.pixelError * errorScale_;
        u.lod[2] = camera.nearDistance;
        u.lod[3] = camera.pixelsPerUnit;
        std::memcpy(u.sphere, cut.sphere.data(), sizeof(u.sphere));
        u.mc_slot_i[0] = int(cut.countWord);
        u.mc_slot_i[1] = int(cut.rowBase);
        u.mc_slot_i[2] = int(cut.runsBase);
        u.mc_slot_i[3] = int(cut.runsCapacity);
        u.mc_lists_i[0] = int(cut.ctrlBase);
        u.mc_lists_i[1] = int(cut.listBase);
        u.mc_lists_i[2] = int(cut.listCapacity);
        u.mc_lists_i[3] = int(cut.model->parts.size());
        u.mc_flags_i[0] = std::bit_cast<std::int32_t>(cut.twoSided);
        u.mc_flags_i[1] = cut.occlude && in.pyramidSize[2] > 0 ? 1 : 0;
        u.mc_flags_i[2] = cut.shadow ? 1 : 0;
        u.mc_outputs_i[1] = int(cut.dispatchAt);
        u.mc_outputs_i[2] = int(cut.drawsBase);
        u.mc_outputs_i[3] = std::bit_cast<std::int32_t>(camera.nearDistance);
        u.mc_model_i[0] = int(cut.model->base);
        u.mc_model_i[1] = int(cut.wantBase);
        u.mc_model_i[2] = std::bit_cast<std::int32_t>(cut.sway);
        u.mc_index_i[0] = int(cut.triBase);
        u.mc_index_i[1] = int(cut.triCapacity);
        u.pyramid[0] = in.pyramidSize[0];
        u.pyramid[1] = in.pyramidSize[1];
        u.pyramid[2] = in.pyramidSize[2];
        u.depth_size[0] = in.depthSize[0];
        u.depth_size[1] = in.depthSize[1];
    }
    gpu::CommandList& cl = gpu.commands();
    const auto uniforms = [&](std::size_t i, int mode) {
        params[i - first].u.mc_outputs_i[0] = mode;
        cl.set_uniforms(UB_cluster_cull_mc_cut, gpu::Range{&params[i - first].u, sizeof(cluster_cull_mc_cut_t)});
    };
    // The kernel of a cut: a skinned model's reads the palettes too.
    std::uint32_t pipeline = 0;
    const auto pick = [&](const ClusterCut& cut, gpu::Shader plain, gpu::Shader skinned, gpu::Bindings& b) {
        const bool skin = cut.model->joints != 0;
        const gpu::Pipeline p = gpu.compute_pipeline(skin ? skinned : plain);
        if (p.id != pipeline) {
            cl.set_pipeline(p);
            pipeline = p.id;
        }
        if (!skin) return;
        b.views[VIEW_cluster_cull_mc_pal_tex] = in.palette;
        b.samplers[SMP_cluster_cull_mc_pal_smp] = gpu.sampler(SamplerKind::Nearest);
    };
    // A pass for each step: what one writes, the next reads.
    cl.begin_compute_pass("cluster-expand");
    for (std::size_t i = first; i < end; ++i) {
        gpu::Bindings b{};
        pick(cuts[i], shaders.expand, shaders.expandSkin, b);
        b.views[VIEW_cluster_cull_mc_data_buf] = cuts[i].model->view;
        b.views[VIEW_cluster_cull_mc_rows_buf] = in.rows;
        b.views[VIEW_cluster_cull_mc_counts_buf] = in.counts;
        b.views[VIEW_cluster_cull_mc_runs_buf] = runs_.view;
        b.views[VIEW_cluster_cull_mc_ctrl_buf] = ctrl_.view;
        cl.set_bindings(b);
        uniforms(i, 0);
        cl.dispatch(int((cuts[i].instances + 63u) / 64u), 1, 1);
    }
    cl.end_pass();
    const auto finish = [&](const char* label, int mode) {
        cl.begin_compute_pass(label);
        cl.set_pipeline(gpu.compute_pipeline(shaders.finish));
        for (std::size_t i = first; i < end; ++i) {
            gpu::Bindings b{};
            b.views[VIEW_cluster_cull_mc_data_buf] = cuts[i].model->view;
            b.views[VIEW_cluster_cull_mc_counts_buf] = in.counts;
            b.views[VIEW_cluster_cull_mc_ctrl_buf] = ctrl_.view;
            b.views[VIEW_cluster_cull_mc_dispatch_buf] = dispatch_.view;
            b.views[VIEW_cluster_cull_mc_draws_buf] = draws_.view;
            b.views[VIEW_cluster_cull_mc_sequential_buf] = index_.view;
            cl.set_bindings(b);
            uniforms(i, mode);
            cl.dispatch(1, 1, 1);
        }
        cl.end_pass();
    };
    finish("cluster-dispatch", 0);
    cl.begin_compute_pass("cluster-cull");
    pipeline = 0;
    for (std::size_t i = first; i < end; ++i) {
        gpu::Bindings b{};
        pick(cuts[i], shaders.cull, shaders.cullSkin, b);
        b.views[VIEW_cluster_cull_mc_data_buf] = cuts[i].model->view;
        b.views[VIEW_cluster_cull_mc_rows_buf] = in.rows;
        b.views[VIEW_cluster_cull_mc_runs_buf] = runs_.view;
        b.views[VIEW_cluster_cull_mc_ctrl_buf] = ctrl_.view;
        b.views[VIEW_cluster_cull_mc_list_buf] = list_.view;
        b.views[VIEW_cluster_cull_mc_indices_buf] = index_.view;
        b.views[VIEW_cluster_cull_mc_pyramid_buf] = in.pyramid;
        cl.set_bindings(b);
        uniforms(i, 0);
        cl.dispatch_indirect(dispatch_.buffer, std::size_t(cuts[i].dispatchAt) * 4);
    }
    cl.end_pass();
    finish("cluster-draws", 1);
    gpu.note_work();
}

void ClusterPasses::give(const std::vector<Wants>& layout, const std::vector<std::uint8_t>& bytes,
                         const WantSink& sink) {
    std::vector<std::uint32_t> words;
    for (const Wants& w : layout) {
        if ((std::size_t(w.base) + w.pages) * 4 > bytes.size()) continue;
        words.resize(w.pages);
        if (w.pages) std::memcpy(words.data(), bytes.data() + std::size_t(w.base) * 4, std::size_t(w.pages) * 4);
        sink(w.serial, words);
    }
}

bool ClusterPasses::unread() const {
    if (!canRead_ || changes_ > kReadPatience || waits_ > kReadPatience) return false;
    return takenStamp_ != stamp_ || (rescaled_ && rescales_ <= kReadPatience);
}

void ClusterPasses::later_wants(Gpu& gpu, const WantSink& wants, bool canRead) {
    gpu::Device& device = gpu.device();
    std::vector<std::uint8_t> bytes;
    if (reading_ && device.poll_buffer_read(ticket_, bytes, false)) {
        device.release_buffer_read(ticket_);
        reading_ = false;
        give(readWants_, bytes, wants);
    }
    if (!gathered_ || reading_) return;
    if (!canRead) {
        gathered_ = false;
        return;
    }
    auto ticket = device.request_buffer_read(ctrl_.buffer, 0, ctrlWords_ * 4);
    if (!ticket) return;
    ticket_ = ticket.value();
    reading_ = true;
    gathered_ = false;
    readWants_ = wants_;
}

void ClusterPasses::read_wants_now(Gpu& gpu, const WantSink& wants) const {
    if (wants_.empty()) return;
    std::vector<std::uint8_t> bytes;
    if (gpu.device().read_buffer(ctrl_.buffer, 0, ctrlWords_ * 4, bytes).ok()) give(wants_, bytes, wants);
}

void ClusterPasses::read_back(Gpu& gpu, const std::vector<ClusterCut>& cuts, std::uint32_t mainView,
                              const WantSink& wants, std::uint64_t stamp, bool canRead) {
    gpu::Device& device = gpu.device();
    std::vector<std::uint8_t> bytes;
    if (reading_ && device.poll_buffer_read(ticket_, bytes, false)) {
        device.release_buffer_read(ticket_);
        reading_ = false;
        ClusterCounts c;
        std::vector<ListFill> fills;
        for (std::size_t i = 0; i < read_.size(); ++i) {
            const Read& r = read_[i];
            std::array<std::uint32_t, kCtrlWords> w{};
            if ((i + 1) * sizeof(w) > bytes.size()) break;
            std::memcpy(w.data(), bytes.data() + i * sizeof(w), sizeof(w));
            const bool main = r.view == readMainView_;
            fills.push_back({w[0], r.runsCapacity, r.runsCapacity < r.runsMost});
            if (main) {
                c.tested += w[1];
                c.triangles += w[2];
            }
            for (std::uint32_t p = 0; p < r.parts; ++p) {
                const std::uint32_t chosen = w[4 + p];
                if (chosen > r.listCapacity) {
                    ++c.fallbacks;
                    if (main) {
                        c.drawn += std::uint64_t(r.roots[p]) * r.instances;
                        c.triangles += std::uint64_t(r.roots[p]) * r.instances * 128u;
                    }
                } else if (main) {
                    c.drawn += chosen;
                }
                fills.push_back({chosen, r.listCapacity, r.listCapacity < r.listMost});
            }
        }
        counts_ = c;
        const float scale = errorScale_;
        errorScale_ = next_error_scale(errorScale_, fills);
        rescaled_ = errorScale_ != scale;
        rescales_ += rescaled_ ? 1u : 0u;
        give(readWants_, bytes, wants);
        if (settles_) takenStamp_ = askedStamp_;
    }
    const bool same = stamp == stamp_;
    if (!same) rescales_ = 0;
    changes_ = same || rested_ ? 0u : changes_ + 1;
    rested_ = false;
    waits_ = same && takenStamp_ != stamp_ ? waits_ + 1 : 0u;
    stamp_ = stamp;
    canRead_ = canRead;
    const bool steady = laidOut_ == readAt_;
    readAt_ = laidOut_;
    if (reading_ || !steady || cuts.empty() || !canRead) return;
    auto ticket = device.request_buffer_read(ctrl_.buffer, 0, ctrlWords_ * 4);
    if (!ticket) return;
    ticket_ = ticket.value();
    reading_ = true;
    askedStamp_ = stamp;
    settles_ = same;
    readMainView_ = mainView;
    readWants_ = wants_;
    read_.clear();
    for (const ClusterCut& cut : cuts) {
        Read r{};
        r.view = cut.view;
        r.instances = cut.instances;
        r.listCapacity = cut.listCapacity;
        r.listMost = cut.listMost;
        r.runsCapacity = cut.runsCapacity;
        r.runsMost = cut.runsMost;
        r.parts = std::uint32_t(cut.model->parts.size());
        for (std::uint32_t p = 0; p < r.parts; ++p) r.roots[p] = cut.model->parts[p].rootsCount;
        read_.push_back(r);
    }
}

void ClusterPasses::destroy(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    if (reading_) device.release_buffer_read(ticket_);
    laidOut_.clear();
    readAt_.clear();
    reading_ = gathered_ = false;
    stamp_ = askedStamp_ = takenStamp_ = 0;
    rested_ = false;
    for (Store* s : {&ctrl_, &runs_, &list_, &draws_, &dispatch_, &index_}) {
        if (s->view.id) device.destroy_view(s->view);
        if (s->buffer.id) device.destroy_buffer(s->buffer);
        *s = {};
    }
}

std::size_t ClusterPasses::bytes() const {
    return ctrl_.bytes + runs_.bytes + list_.bytes + draws_.bytes + dispatch_.bytes + index_.bytes;
}

// ---------------------------------------------------------------- the draws

// The highest binding of the cluster programs is what kClusterGlBindings says (render_features.h).
static_assert(VIEW_mesh_cluster_fa_mc_prev_buf < kClusterGlBindings);
static_assert(kClusterSequential == std::uint32_t(kClusterIndices));
static_assert(kClusterTriangles == clusters::kMaxClusterTriangles);
// cluster_cull.glsl packs a vertex of a cluster in 7 bits of a compacted index.
static_assert(clusters::kMaxClusterVertices <= 128);
static_assert(VIEW_cluster_cull_mc_draws_buf < kClusterStorageBuffers);

void bind_cluster(Gpu& gpu, gpu::Bindings& b, const GpuClusterDraw& d, bool prevs, bool compacted) {
    for (gpu::Buffer& buffer : b.vertexBuffers) buffer = {};
    for (int& offset : b.vertexBufferOffsets) offset = 0;
    b.indexBuffer = compacted ? d.indices : gpu.cluster_indices();
    b.indexBufferOffset = 0;
    b.views[VIEW_mesh_cluster_fa_mc_data_buf] = d.data;
    b.views[VIEW_mesh_cluster_fa_mc_list_buf] = d.list;
    b.views[VIEW_mesh_cluster_fa_mc_rows_buf] = d.rows;
    b.views[VIEW_mesh_cluster_fa_mc_ctrl_buf] = d.ctrl;
    if (prevs) b.views[VIEW_mesh_cluster_fa_mc_prev_buf] = d.prevs;
    if (!d.skinned) return;
    b.views[VIEW_mesh_cluster_fa_mc_pal_tex] = d.palette;
    if (prevs) b.views[VIEW_mesh_cluster_fa_mc_prev_pal_tex] = d.prevPalette;
    b.samplers[SMP_mesh_cluster_fa_mc_pal_smp] = gpu.sampler(SamplerKind::Nearest);
}

void apply_cluster(gpu::CommandList& list, const GpuClusterDraw& d, int colours) {
    mesh_cluster_fa_mc_draw_t u{};
    for (int k = 0; k < 4; ++k) {
        u.fa_mc_ai[k] = d.a[k];
        u.fa_mc_bi[k] = d.b[k];
    }
    u.fa_mc_bi[3] = colours;
    u.fa_mc_mi[0] = int(d.base);
    u.fa_mc_mi[1] = std::bit_cast<std::int32_t>(d.perPixel);
    u.fa_mc_mi[2] = d.perspective ? 1 : 0;
    list.set_uniforms(UB_mesh_cluster_fa_mc_draw, gpu::Range{&u, sizeof u});
}

}  // namespace fa::render
