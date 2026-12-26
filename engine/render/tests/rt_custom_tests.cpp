// M125: the rules of the custom materials at ray hits that need no GPU (fa/render/rt_custom.h): which material keeps
// its pass at the limit, and where the parts of the hit buffer are.
#include "test_util.h"

#include <cstdint>

#include "fa/render/rt_custom.h"
#include "gpu/recording_device.h"

using namespace fa;
using namespace fa::render;

TEST_CASE("rt custom: a material keeps its pass unless another is clearly nearer") {
    // Two materials at about the same distance: the one that had the pass stays ahead whichever is nearer now.
    for (const float d : {0.0f, 1.0f, 5.0f, 40.0f, 1000.0f}) {
        CHECK(rt_custom_rank(d, true) < rt_custom_rank(d, false));
        CHECK(rt_custom_rank(d * 1.05f, true) < rt_custom_rank(d, false));
    }
    // A newcomer that is much nearer takes its place.
    CHECK(rt_custom_rank(5.0f, false) < rt_custom_rank(10.0f, true));
    CHECK(rt_custom_rank(60.0f, false) < rt_custom_rank(100.0f, true));
}

TEST_CASE("rt custom: the parts of the hit buffer do not overlap") {
    for (const std::uint64_t capacity : {std::uint64_t(64), std::uint64_t(1920 * 144), std::uint64_t(1) << 22}) {
        const std::uint64_t list = rt_custom_list_at(capacity), args = rt_custom_args_at(capacity);
        CHECK(list == capacity * (1 + kRtCustomRecordWords));
        CHECK(args == list + capacity);
        CHECK(rt_custom_args_offset(capacity, 0) == args * 4);
        CHECK(rt_custom_args_offset(capacity, kRtCustomMaxSlots) + kRtCustomArgWords * 4 ==
              rt_custom_hit_bytes(capacity));
    }
    // A band of the largest images stays near the bytes it is meant to hold.
    for (const std::uint32_t width : {640u, 1920u, 3840u, 7680u}) {
        const std::uint32_t rows = rt_custom_band_rows(width, 4320);
        CHECK(rows % 8 == 0);
        CHECK(rt_custom_hit_bytes(std::uint64_t(width) * rows) <= kRtCustomBandBytes + 4096);
    }
}

TEST_CASE("rt custom materials: an indirect dispatch takes its counts from a buffer made for it") {
    gpu::RecordingDevice dev;
    gpu::ShaderDesc shader;
    shader.computeFunc.source = "cs";
    shader.label = "indirect";
    gpu::PipelineDesc desc;
    desc.compute = true;
    desc.shader = dev.make_shader(shader);
    desc.label = "indirect";
    const gpu::Pipeline pipeline = dev.make_pipeline(desc);
    const auto buffer = [&](bool indirect) {
        gpu::BufferDesc b;
        b.size = 32;
        b.usage.storageBuffer = true;
        b.usage.indirect = indirect;
        b.label = "counts";
        return dev.make_buffer(b);
    };
    const gpu::Buffer counts = buffer(true), plain = buffer(false);
    REQUIRE(dev.errors().empty());
    const auto errors_of = [&](gpu::Buffer args, std::size_t offset) {
        const std::size_t before = dev.errors().size();
        gpu::CommandList& list = dev.begin_commands("indirect");
        list.begin_compute_pass("indirect");
        list.set_pipeline(pipeline);
        list.dispatch_indirect(args, offset);
        list.end_pass();
        dev.submit(list);
        dev.commit();
        return dev.errors().size() - before;
    };
    CHECK(errors_of(counts, 0) == 0);
    CHECK(errors_of(counts, 20) == 0);
    CHECK(errors_of(counts, 24) == 1);  // two counts left
    CHECK(errors_of(counts, 2) == 1);
    CHECK(errors_of(plain, 0) == 1);
}
