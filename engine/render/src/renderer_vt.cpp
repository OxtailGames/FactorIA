#include "renderer_vt.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "renderer_impl.h"
#include "shader_cache.h"
#include "shaders/vt_feedback.glsl.h"

namespace fa::render {

void append_vt_tables(std::span<VtUse> uses, const VirtualCache& cache, LightTexture& tex) {
    for (VtUse& use : uses) {
        const std::vector<float>& table = cache.table(use.view.id);
        if (table.empty()) continue;
        const std::size_t base = std::size_t(tex.height) * kLightTextureWidth;
        const std::size_t texels = (table.size() + 3) / 4;
        const std::size_t rows = (texels + kLightTextureWidth - 1) / kLightTextureWidth;
        tex.texels.resize((base + rows * kLightTextureWidth) * 4, 0.0f);
        std::copy(table.begin(), table.end(), tex.texels.begin() + std::ptrdiff_t(base * 4));
        tex.height += int(rows);
        use.base = static_cast<long long>(base);
    }
}

void want_from_feedback(const float* texels, std::size_t count, const std::vector<VtSet>& sets, float bias,
                        VirtualCache& cache) {
    // Neighbouring texels mostly share their set and their pages: a set's maps are looked up when it changes.
    struct Map {
        std::uint32_t id = 0;
        int width = 0, height = 0, top = 0;
        float shift = 0.0f;  // log2 of the longer side, plus the bias
        std::uint64_t last = 0;
    };
    std::array<Map, kVtMaps> maps{};
    int used = 0;
    std::size_t current = 0;  // the set of `maps`, counted from 1
    const float limit = float(sets.size()) + 0.5f;
    for (const float *t = texels, *end = texels + count * 4; t != end; t += 4) {
        // 0 is the cleared image; anything out of range (a NaN too) is not a set.
        if (!(t[3] >= 0.5f) || !(t[3] < limit)) continue;
        const std::size_t set = std::size_t(t[3] + 0.5f);
        if (set != current) {
            current = set;
            used = 0;
            const VtSet& s = sets[set - 1];
            for (std::size_t k = 0; k < std::size_t(kVtMaps); ++k)
                if (const VtGeometry* g = s.ids[k] ? cache.geometry(s.ids[k]) : nullptr)
                    maps[std::size_t(used++)] =
                        Map{s.ids[k], g->width, g->height, g->levels() - 1, std::log2(s.side[k]) + bias, 0};
        }
        const float u = std::clamp(t[0], 0.0f, 1.0f), v = std::clamp(t[1], 0.0f, 1.0f);
        for (int k = 0; k < used; ++k) {
            Map& m = maps[std::size_t(k)];
            const float wanted = t[2] + m.shift;
            const int level = wanted > 0.0f ? int(std::min(wanted, float(m.top))) : 0;
            const int x = int(u * float(std::max(m.width >> level, 1))) / kVtPageSize;
            const int y = int(v * float(std::max(m.height >> level, 1))) / kVtPageSize;
            const std::uint64_t key = (std::uint64_t(level + 1) << 32) | (std::uint64_t(y) << 16) | std::uint64_t(x);
            if (key == m.last) continue;
            m.last = key;
            cache.want(m.id, level, x, y);
        }
    }
}

bool VtFeedback::due(std::uint64_t signature, std::uint64_t serial, bool idle, int& phase) {
    Seen* oldest = &seen_[0];
    for (Seen& s : seen_) {
        if (s.signature == signature) {
            s.frame = serial;
            if (idle && serial < s.looked + kVtStillEvery) return false;
            s.looked = serial;
            phase = ++s.phase;
            return true;
        }
        if (s.frame < oldest->frame) oldest = &s;
    }
    phase = ++nextPhase_;
    *oldest = Seen{signature, serial, serial, phase};
    return true;
}

VtFeedback::Copy* VtFeedback::begin(gpu::Device& device, int w, int h) {
    if (used_ >= 64) return nullptr;  // more views than a frame has: nothing submits them
    if (used_ == copies_.size()) copies_.push_back(std::make_unique<Copy>());
    Copy& c = *copies_[used_];
    const std::size_t texels = std::size_t(w) * std::size_t(h);
    if (!c.cells.id || c.capacity < texels) {
        if (c.cellsView.id) device.destroy_view(c.cellsView);
        if (c.cells.id) device.destroy_buffer(c.cells);
        c.cellsView = {};
        c.cells = {};
        c.capacity = 0;
        gpu::BufferDesc bd{};
        bd.size = texels * 4 * sizeof(float);
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = true;  // sokol: a storage buffer with no initial data is made with copy_dst
        bd.label = "vt-feedback";
        c.cells = device.make_buffer(bd);
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = c.cells;
        vd.label = "vt-feedback";
        c.cellsView = device.make_view(vd);
        if (device.state(c.cells) != gpu::ResourceState::Valid ||
            device.state(c.cellsView) != gpu::ResourceState::Valid)
            return nullptr;
        c.capacity = texels;
    }
    c.w = w;
    c.h = h;
    c.written = false;
    c.sets.clear();
    ++used_;
    return &c;
}

void VtFeedback::copy(Gpu& gpu, gpu::CommandList& list, Copy& c, gpu::View image) {
    if (!tried_) {
        tried_ = true;
        shader_ = make_shader(gpu.device(), gpu::generated_shader_desc(gpu.device(), vt_feedback_copy_shader_desc),
                              "vt_feedback_copy");
    }
    if (!shader_.id) return;
    const gpu::Pipeline pipeline = gpu.compute_pipeline(shader_);
    if (gpu.device().state(pipeline) != gpu::ResourceState::Valid) return;
    gpu::Bindings bind{};
    bind.views[VIEW_vt_feedback_vt_cells_buf] = c.cellsView;
    bind.views[VIEW_vt_feedback_vt_image] = image;
    bind.samplers[SMP_vt_feedback_vt_smp] = gpu.sampler(SamplerKind::Nearest);
    vt_feedback_vt_copy_params_t u{};
    u.vt_size[0] = float(c.w);
    u.vt_size[1] = float(c.h);
    list.begin_compute_pass("vt-feedback-copy");
    list.set_pipeline(pipeline);
    list.set_bindings(bind);
    list.set_uniforms(UB_vt_feedback_vt_copy_params, gpu::Range{&u, sizeof(u)});
    list.dispatch((c.w + 7) / 8, (c.h + 7) / 8, 1);
    list.end_pass();
    gpu.note_work();
    c.written = true;
}

void VtFeedback::submit(Gpu& gpu, VirtualCache& cache, bool wait) {
    bool pending = false;
    for (std::size_t i = 0; i < used_; ++i) pending = pending || copies_[i]->written;
    if (pending && !gpu.committed()) {
        gpu.commit_frame();
        gpu.note_commit();
    }
    gpu::Device& device = gpu.device();
    const auto take = [&](Flight& f, bool block) {
        if (!f.active || !device.poll_buffer_read(f.ticket, bytes_, block)) return;
        f.active = false;
        ++reads_;
        // (a vector of bytes from the heap is aligned for floats)
        want_from_feedback(reinterpret_cast<const float*>(bytes_.data()), bytes_.size() / (4 * sizeof(float)), f.sets,
                           f.bias, cache);
    };
    ++serial_;
    for (std::size_t i = 0; i < used_; ++i) {
        Copy& c = *copies_[i];
        if (!c.written) continue;
        c.written = false;
        for (Flight& f : flights_) {
            if (f.active) continue;
            const Result<gpu::ReadTicket> asked =
                device.request_buffer_read(c.cells, 0, std::size_t(c.w) * std::size_t(c.h) * 4 * sizeof(float));
            // No ticket (every slot of the device in flight, or an error): the next frame's image serves.
            if (!asked || !asked.value().valid()) break;
            f.ticket = asked.value();
            f.bias = c.bias;
            f.serial = serial_;
            f.active = true;
            f.sets.swap(c.sets);
            if (wait) take(f, true);
            break;
        }
    }
    used_ = 0;
    for (Flight& f : flights_) {
        take(f, wait);
        // A device that never answers must not keep the ring full.
        if (f.active && serial_ > f.serial + 16) {
            device.release_buffer_read(f.ticket);
            f.active = false;
        }
    }
}

void VtFeedback::release(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    for (Flight& f : flights_) {
        if (f.active) device.release_buffer_read(f.ticket);
        f.active = false;
    }
    for (const auto& c : copies_) {
        if (c->cellsView.id) device.destroy_view(c->cellsView);
        if (c->cells.id) device.destroy_buffer(c->cells);
    }
    copies_.clear();
    used_ = 0;
    if (shader_.id) gpu.destroy_shader(shader_);
    shader_ = {};
    tried_ = false;
}

}  // namespace fa::render
