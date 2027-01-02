#include "renderer_visbuf.h"

#include "gpu/device.h"
#include "gpu/sokol_shaders.h"
#include "render_internal.h"
#include "shader_cache.h"
#include "shaders/mesh_visbuf.glsl.h"

#include <algorithm>
#include <cstring>

namespace fa::render {

namespace {

bool valid(gpu::Device& device, gpu::Buffer b) { return b.id && device.state(b) == gpu::ResourceState::Valid; }
bool valid(gpu::Device& device, gpu::View v) { return v.id && device.state(v) == gpu::ResourceState::Valid; }

}  // namespace

bool VisibilityBuffer::prepare(Gpu& gpu, int width, int height) {
    gpu::Device& device = gpu.device();
    if (!tried_) {
        tried_ = true;
        kernel_ =
            make_shader(device, gpu::generated_shader_desc(device, mesh_visbuf_tiles_shader_desc), "mesh_visbuf_tiles");
        gpu::BufferDesc d{};
        d.size = kVisSlots * kVisArgsBytes;
        d.usage.storageBuffer = true;
        d.usage.indirect = true;
        d.usage.copySrc = true;
        d.label = "visibility-args";
        args_ = device.make_buffer(d);
        d = {};
        d.size = std::size_t(kVisListEntries) * 4;
        d.usage.storageBuffer = true;
        d.label = "visibility-tiles";
        list_ = device.make_buffer(d);
        gpu::ViewDesc vd{};
        vd.label = "visibility-args";
        vd.storageBuffer.buffer = args_;
        if (valid(device, args_)) args_view_ = device.make_view(vd);
        vd.label = "visibility-tiles";
        vd.storageBuffer.buffer = list_;
        if (valid(device, list_)) list_view_ = device.make_view(vd);
    }
    if (!kernel_.id || device.state(kernel_) != gpu::ResourceState::Valid ||
        device.state(gpu.compute_pipeline(kernel_)) != gpu::ResourceState::Valid || !valid(device, args_view_) ||
        !valid(device, list_view_))
        return false;

    for (std::size_t i = 0; i < images_.size(); ++i)
        if (images_[i].w == width && images_[i].h == height) {
            current_ = i;
            images_[i].used = frame_;
            return true;
        }
    if (images_.size() >= std::size_t(kVisImages)) {
        const auto oldest = std::min_element(images_.begin(), images_.end(),
                                             [](const Image& a, const Image& b) { return a.used < b.used; });
        release(device, *oldest);
        images_.erase(oldest);
    }
    Image im;
    im.w = width;
    im.h = height;
    im.used = frame_;
    gpu::ImageDesc d{};
    d.usage.colorAttachment = true;
    d.width = width;
    d.height = height;
    d.pixelFormat = gpu::PixelFormat::R32Ui;
    d.sampleCount = 1;
    d.label = "visibility-ids";
    im.image = device.make_image(d);
    if (im.image.id && device.state(im.image) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd{};
        vd.colorAttachment.image = im.image;
        vd.label = "visibility-ids";
        im.target = device.make_view(vd);
        vd = {};
        vd.texture.image = im.image;
        vd.label = "visibility-ids";
        im.texture = device.make_view(vd);
    }
    if (!valid(device, im.target) || !valid(device, im.texture)) {
        release(device, im);
        return false;
    }
    images_.push_back(im);
    current_ = images_.size() - 1;
    return true;
}

void VisibilityBuffer::release(gpu::Device& device, Image& im) {
    if (im.texture.id) device.destroy_view(im.texture);
    if (im.target.id) device.destroy_view(im.target);
    if (im.image.id) device.destroy_image(im.image);
    im = {};
}

void VisibilityBuffer::end_frame(Gpu& gpu) {
    ++frame_;
    for (auto it = images_.begin(); it != images_.end();) {
        if (frame_ - it->used < kVisIdleFrames) {
            ++it;
            continue;
        }
        release(gpu.device(), *it);
        it = images_.erase(it);
    }
    current_ = 0;  // prepare() sets it again before any use
}

gpu::PassDesc VisibilityBuffer::pass(gpu::View depth, gpu::PixelFormat depthFormat) const {
    gpu::PassDesc p{};
    p.label = "cluster-visibility";
    p.color = images_[current_].target;
    p.depth = depth;
    p.format.color = gpu::PixelFormat::R32Ui;
    p.format.depth = depthFormat;
    p.format.samples = 1;
    p.colorLoad = gpu::LoadAction::Clear;
    p.clearColor = {0, 0, 0, 0};
    p.depthLoad = gpu::LoadAction::Clear;
    p.clearDepth = 1.0f;
    p.depthStore = gpu::StoreAction::Store;
    return p;
}

gpu::View VisibilityBuffer::ids() const { return images_[current_].texture; }
int VisibilityBuffer::across() const { return (images_[current_].w + kVisTile - 1) / kVisTile; }

void VisibilityBuffer::classify(Gpu& gpu, std::uint32_t slots) {
    const Image& im = images_[current_];
    const std::uint32_t tiles = std::uint32_t(across()) * std::uint32_t((im.h + kVisTile - 1) / kVisTile);
    slots_ = slots;
    capacity_ = std::max<std::uint32_t>(std::min(tiles, std::min(entries_, kVisListEntries) / slots), 1);
    gpu::CommandList& cl = gpu.commands();
    mesh_visbuf_fa_vt_params_t u{};
    u.fa_vt_a[1] = int(slots);
    u.fa_vt_a[2] = int(capacity_);
    u.fa_vt_a[3] = across();
    u.fa_vt_b[0] = int(tiles);
    u.fa_vt_b[1] = im.w;
    u.fa_vt_b[2] = im.h;
    gpu::Bindings b;
    b.views[VIEW_mesh_visbuf_fa_vt_ids] = im.texture;
    b.samplers[SMP_mesh_visbuf_fa_vt_smp] = gpu.sampler(SamplerKind::Nearest);
    b.views[VIEW_mesh_visbuf_fa_vt_args_buf] = args_view_;
    b.views[VIEW_mesh_visbuf_fa_vt_list_buf] = list_view_;
    // A pass a step: each reads what the one before wrote.
    const std::uint32_t threads[3] = {slots, tiles, slots};
    for (int step = 0; step < 3; ++step) {
        cl.begin_compute_pass("visibility-tiles");
        cl.set_pipeline(gpu.compute_pipeline(kernel_));
        cl.set_bindings(b);
        u.fa_vt_a[0] = step;
        cl.set_uniforms(UB_mesh_visbuf_fa_vt_params, gpu::Range{&u, sizeof u});
        cl.dispatch(int((threads[step] + 63u) / 64u), 1, 1);
        cl.end_pass();
    }
}

void VisibilityBuffer::read_back(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    std::vector<std::uint8_t> bytes;
    if (reading_ && device.poll_buffer_read(ticket_, bytes, false)) {
        device.release_buffer_read(ticket_);
        reading_ = false;
        VisCounts c;
        for (std::uint32_t s = 0; s < read_slots_ && (s + 1) * kVisArgsBytes <= bytes.size(); ++s) {
            std::uint32_t w[kVisArgsBytes / 4];
            std::memcpy(w, bytes.data() + s * kVisArgsBytes, sizeof w);
            c.tiles += w[1];
            c.fallbacks += w[5] ? 1u : 0u;
        }
        counts_ = c;
    }
    if (reading_ || !slots_ || !device.async_read_supported()) return;
    auto ticket = device.request_buffer_read(args_, 0, slots_ * kVisArgsBytes);
    if (!ticket) return;
    ticket_ = ticket.value();
    read_slots_ = slots_;
    reading_ = true;
}

std::size_t VisibilityBuffer::bytes() const {
    std::size_t total = args_.id ? kVisSlots * kVisArgsBytes + std::size_t(kVisListEntries) * 4 : 0;
    for (const Image& im : images_) total += std::size_t(im.w) * std::size_t(im.h) * 4;
    return total;
}

void VisibilityBuffer::destroy(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    if (reading_) device.release_buffer_read(ticket_);
    for (Image& im : images_) release(device, im);
    images_.clear();
    for (const gpu::View v : {args_view_, list_view_})
        if (v.id) device.destroy_view(v);
    for (const gpu::Buffer b : {args_, list_})
        if (b.id) device.destroy_buffer(b);
    if (kernel_.id) gpu.destroy_shader(kernel_);
    const std::uint32_t entries = entries_, draws = draws_;
    *this = VisibilityBuffer{};
    entries_ = entries;
    draws_ = draws;
}

}  // namespace fa::render
