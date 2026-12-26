#include "light_grid_scene.h"

#include <algorithm>
#include <bit>

namespace fa::render {

void LightGridScene::destroy(Stream& stream) {
    if (device_ && stream.buffer.id) device_->destroy_buffer(stream.buffer);
    if (device_ && stream.staging.id) device_->destroy_buffer(stream.staging);
    stream = {};
}

void LightGridScene::release() {
    if (!live_) return;
    live_ = false;
    for (Stream& s : streams_) destroy(s);
    grid.clear();
    dirty_ = true;
    stagedFrame_ = ~std::uint64_t(0);
}

bool LightGridScene::upload(gpu::CommandList& list, Stream& stream, const void* data, std::size_t bytes,
                            const char* label) {
    if (!stream.buffer.id || bytes > stream.capacity) {
        destroy(stream);
        const std::size_t capacity = std::bit_ceil(std::max<std::size_t>(bytes, 256));
        gpu::BufferDesc bd;
        bd.size = capacity;
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = true;
        bd.label = label;
        stream.buffer = device_->make_buffer(bd);
        bd = {};
        bd.size = capacity;
        bd.usage.stagingBuffer = true;
        bd.usage.writeTransient = true;
        bd.usage.copySrc = true;
        bd.label = "light grid staging";
        stream.staging = device_->make_buffer(bd);
        if (device_->state(stream.buffer) != gpu::ResourceState::Valid ||
            device_->state(stream.staging) != gpu::ResourceState::Valid) {
            destroy(stream);
            return false;
        }
        stream.capacity = capacity;
    }
    if (!bytes) return true;  // nothing to read: the counts say so
    gpu::BufferWrite w;
    w.data = gpu::Range{data, bytes};
    w.buffer = stream.staging;
    list.write_buffer(w);
    gpu::BufferCopy c;
    c.src = stream.staging;
    c.dst = stream.buffer;
    c.size = bytes;
    list.copy_buffer_to_buffer(c);
    return true;
}

bool LightGridScene::record(gpu::Device& device, gpu::CommandList& list, std::uint64_t frame) {
    if (device_ && device_ != &device) {
        for (Stream& s : streams_) destroy(s);
        dirty_ = true;
    }
    device_ = &device;
    live_ = true;
    if (!dirty_) return true;
    if (stagedFrame_ == frame) return false;  // a staging buffer is written once per frame
    stagedFrame_ = frame;
    const bool ok =
        upload(list, streams_[0], grid.lights().data(), grid.lights().size_bytes(), "light grid lights") &&
        upload(list, streams_[1], grid.triangles().data(), grid.triangles().size_bytes(), "light grid triangles") &&
        upload(list, streams_[2], grid.table().data(), grid.table().size_bytes(), "light grid cells") &&
        upload(list, streams_[3], grid.entries().data(), grid.entries().size_bytes(), "light grid entries");
    dirty_ = !ok;
    return ok;
}

}  // namespace fa::render
