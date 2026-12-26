// The texture table on Metal (M125; docs/design/ARCHITECTURE_RT_SURFACE.md, "Metal"): a compute kernel samples textures
// it picks by number through the argument buffer, beside the buffers and uniforms sokol binds for it.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

#if defined(__APPLE__)

#include "gpu/device.h"
#include "gpu/sokol_device.h"
#include "test_util.h"

using namespace fa;
using namespace fa::gpu;

namespace {

constexpr int kRows = 8;

const char* kKernel = R"msl(
#include <metal_stdlib>
using namespace metal;
struct Params { float4 scale; };
struct FaTexture { texture2d<float> t; };
kernel void table_probe(constant Params& params [[buffer(0)]], device const uint* slots [[buffer(8)]],
                        device float4* out [[buffer(9)]], device const FaTexture* table [[buffer(24)]],
                        uint3 id [[thread_position_in_grid]]) {
    constexpr sampler s(filter::nearest, address::repeat);
    if (id.x >= 8) return;  // kRows
    out[id.x] = table[slots[id.x]].t.sample(s, float2(0.25), level(0.0)) * params.scale;
}
)msl";

struct Table {
    std::unique_ptr<Device> dev;
    Pipeline pipeline{};
    Shader shader{};

    bool open(std::string& skip) {
        auto& g = fa::test::gfx();
        if (!g.ok) {
            skip = "no GPU here (" + g.error + ")";
            return false;
        }
        if (built_sokol_backend() != Backend::Metal) {
            skip = std::string("the sokol backend of this build is ") + backend_name(built_sokol_backend());
            return false;
        }
        auto made = make_device(built_sokol_backend());
        REQUIRE_MESSAGE(made, (made ? "" : made.error().message));
        dev = std::move(made.value());
        std::string why;
        if (!dev->texture_table_supported(&why)) {
            CHECK_FALSE(why.empty());
            skip = why;
            return false;
        }
        ShaderDesc sd;
        sd.computeFunc.source = kKernel;
        sd.computeFunc.entry = "table_probe";
        sd.mtlThreadsPerThreadgroup[0] = 32;  // sokol asks for a multiple of 32 threads per group
        sd.mtlThreadsPerThreadgroup[1] = 1;
        sd.mtlThreadsPerThreadgroup[2] = 1;
        sd.uniformBlocks[0].stage = ShaderStage::Compute;
        sd.uniformBlocks[0].size = 16;
        sd.uniformBlocks[0].binding.mslIndex = 0;
        sd.views[0].storageBuffer.stage = ShaderStage::Compute;
        sd.views[0].storageBuffer.readonly = true;
        sd.views[0].storageBuffer.binding.mslIndex = 8;
        sd.views[1].storageBuffer.stage = ShaderStage::Compute;
        sd.views[1].storageBuffer.binding.mslIndex = 9;
        sd.usesTextureTable = true;
        sd.label = "table_probe";
        shader = dev->make_shader(sd);
        REQUIRE(dev->state(shader) == ResourceState::Valid);
        PipelineDesc pd;
        pd.compute = true;
        pd.shader = shader;
        pd.label = "table_probe";
        pipeline = dev->make_pipeline(pd);
        REQUIRE(dev->state(pipeline) == ResourceState::Valid);
        return true;
    }

    // A 2x2 texture of one colour.
    View texture(std::uint8_t r, std::uint8_t g, std::uint8_t b) {
        std::vector<std::uint8_t> texels;
        for (int i = 0; i < 4; ++i) texels.insert(texels.end(), {r, g, b, 255});
        ImageDesc id;
        id.width = 2;
        id.height = 2;
        id.pixelFormat = PixelFormat::Rgba8;
        id.data.mipLevels[0] = Range{texels.data(), texels.size()};
        id.label = "table texel";
        ViewDesc vd;
        vd.texture.image = dev->make_image(id);
        vd.label = "table texel view";
        const View view = dev->make_view(vd);
        REQUIRE(dev->state(view) == ResourceState::Valid);
        return view;
    }

    // Runs the kernel over `slots` with the table bound for `used`; what it wrote, 4 floats per row.
    std::vector<float> run(const std::vector<std::uint32_t>& slots, const std::vector<View>& used,
                           bool bindTable = true) {
        BufferDesc in;
        in.size = slots.size() * sizeof(std::uint32_t);
        in.usage.storageBuffer = true;
        in.data = Range{slots.data(), in.size};
        in.label = "table slots";
        const Buffer inBuffer = dev->make_buffer(in);
        BufferDesc out;
        out.size = slots.size() * 4 * sizeof(float);
        out.usage.storageBuffer = true;
        const std::vector<float> unwritten(slots.size() * 4, -1.0f);  // what a skipped dispatch leaves
        out.data = Range{unwritten.data(), out.size};
        out.label = "table out";
        const Buffer outBuffer = dev->make_buffer(out);
        ViewDesc iv;
        iv.storageBuffer.buffer = inBuffer;
        const View inView = dev->make_view(iv);
        ViewDesc ov;
        ov.storageBuffer.buffer = outBuffer;
        const View outView = dev->make_view(ov);

        const float scale[4] = {1, 1, 1, 1};
        CommandList& list = dev->begin_commands("table probe");
        list.begin_compute_pass("table probe");
        list.set_pipeline(pipeline);
        Bindings b;
        b.views[0] = inView;
        b.views[1] = outView;
        list.set_bindings(b);
        list.set_uniforms(0, Range{scale, sizeof scale});
        if (bindTable) {
            list.use_texture_table(used);
            list.use_texture_table(used);  // binding it again is harmless
        }
        list.dispatch(1, 1, 1);
        list.end_pass();
        dev->submit(list);
        dev->commit();

        std::vector<std::uint8_t> bytes;
        auto r = dev->read_buffer(outBuffer, 0, out.size, bytes);
        REQUIRE_MESSAGE(r.ok(), r.error().message);
        std::vector<float> values(slots.size() * 4);
        REQUIRE(bytes.size() == values.size() * sizeof(float));
        std::memcpy(values.data(), bytes.data(), bytes.size());
        dev->destroy_view(inView);
        dev->destroy_view(outView);
        dev->destroy_buffer(inBuffer);
        dev->destroy_buffer(outBuffer);
        return values;
    }
};

}  // namespace

TEST_CASE("metal texture table: a compute kernel samples the textures it picks by number") {
    Table t;
    std::string skip;
    if (!t.open(skip)) {
        MESSAGE("skipped: " << skip);
        return;
    }
    const View red = t.texture(255, 0, 0), green = t.texture(0, 255, 0), blue = t.texture(0, 0, 255);
    const std::uint32_t r = t.dev->texture_table_index(red), g = t.dev->texture_table_index(green),
                        b = t.dev->texture_table_index(blue);
    REQUIRE(r != kNoBindlessIndex);
    REQUIRE(g != kNoBindlessIndex);
    REQUIRE(b != kNoBindlessIndex);
    CHECK(r != g);
    CHECK(g != b);
    CHECK(t.dev->texture_table_index(red) == r);

    const std::vector<std::uint32_t> slots{b, r, g, g, r, b, b, r};
    static_assert(kRows == 8);
    const std::vector<float> got = t.run(slots, {red, green, blue});
    for (int i = 0; i < kRows; ++i) {
        CAPTURE(i);
        CHECK(got[std::size_t(i) * 4 + 0] == (slots[std::size_t(i)] == r ? 1.0f : 0.0f));
        CHECK(got[std::size_t(i) * 4 + 1] == (slots[std::size_t(i)] == g ? 1.0f : 0.0f));
        CHECK(got[std::size_t(i) * 4 + 2] == (slots[std::size_t(i)] == b ? 1.0f : 0.0f));
    }

    // A replaced texture (hot reload, streaming): the old slot is let go, the new view gets one of its own.
    t.dev->destroy_view(red);
    CHECK(t.dev->texture_table_index(red) == kNoBindlessIndex);
    const View white = t.texture(255, 255, 255);
    const std::uint32_t w = t.dev->texture_table_index(white);
    REQUIRE(w != kNoBindlessIndex);
    CHECK(w != r);  // the slot rests while frames in flight may read it
    const std::vector<float> after = t.run(std::vector<std::uint32_t>(kRows, w), {white});
    CHECK(after[0] == 1.0f);
    CHECK(after[1] == 1.0f);
    CHECK(after[2] == 1.0f);
}

TEST_CASE("metal texture table: what a texture2d cannot sample gets no slot, and a dispatch needs the table bound") {
    Table t;
    std::string skip;
    if (!t.open(skip)) {
        MESSAGE("skipped: " << skip);
        return;
    }
    CHECK(t.dev->texture_table_index(View{}) == kNoBindlessIndex);
    ImageDesc id;
    id.width = 2;
    id.height = 2;
    id.numSlices = 6;
    id.type = ImageType::Cube;
    std::vector<std::uint8_t> texels(2 * 2 * 4 * 6, 255);
    id.data.mipLevels[0] = Range{texels.data(), texels.size()};
    ViewDesc vd;
    vd.texture.image = t.dev->make_image(id);
    const View cube = t.dev->make_view(vd);
    CHECK(t.dev->texture_table_index(cube) == kNoBindlessIndex);

    // A kernel of the table dispatched without it is skipped (and logged): it writes nothing.
    const View white = t.texture(255, 255, 255);
    const std::uint32_t w = t.dev->texture_table_index(white);
    const std::vector<float> untouched = t.run(std::vector<std::uint32_t>(kRows, w), {white}, false);
    for (const float v : untouched) CHECK(v == -1.0f);
}

#else

TEST_CASE("metal texture table: skipped, this is not an Apple build") { MESSAGE("Metal only"); }

#endif
