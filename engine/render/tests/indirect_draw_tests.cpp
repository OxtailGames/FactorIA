// Indirect draws and dispatches (gpu::CommandList::draw_indexed_indirect, dispatch_indirect): RecordingDevice's checks
// and CommandCapture's replay everywhere, and pictures on the test GPU (sokol: Metal, GL 4.3 or D3D11), on Direct3D 12
// (WARP) and on Vulkan where they run (skipped with a message elsewhere).
#if defined(FA_VULKAN_BACKEND)
#define FA_SHADERS_SPIRV 1  // the SPIR-V of the probe programs, for the Vulkan case
#endif

#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "command_capture.h"
#include "gpu/d3d12_device.h"
#include "gpu/device.h"
#include "gpu/recording_device.h"
#include "gpu/sokol_context.h"
#include "gpu/sokol_shaders.h"
#include "gpu/vulkan_device.h"
#include "shaders/indirect_probe.glsl.h"
#include "test_util.h"

#include "render_features.h"

namespace gpu = fa::gpu;
namespace render = fa::render;
using fa::Json;
using namespace fa::gpu;

namespace {

constexpr int kColumns = 40, kRows = 25, kDraws = kColumns * kRows;
constexpr int kWidth = 320, kHeight = 200;  // 8 x 8 pixels a cell
constexpr std::size_t kWords = 5024;        // the arguments of kDraws draws, rounded up to the kernels' 32 threads

// The mesh of one shape inside the shared vertex and index buffers.
struct Shape {
    std::uint32_t indexCount, firstIndex;
    std::int32_t baseVertex;
};

// The programs, the geometry of four shapes, the instances of a grid of kDraws cells and a target.
struct Probe {
    Device& dev;
    Buffer vertices, indices, instances;
    Shader draw, copy, mark;
    Pipeline drawPipe, copyPipe, markPipe;
    Image target;
    View color;
    std::vector<DrawIndexedIndirectArgs> args;
    std::vector<Buffer> buffers;
    std::vector<View> views;

    explicit Probe(Device& d, bool pipelines = true) : dev(d) {
        const float corners[] = {-1, -1, 1,     -1, 1,    1,  -1, 1,                      // square
                                 -1, -1, 1,     -1, 0,    1,                              // triangle
                                 0,  -1, 1,     0,  0,    1,  -1, 0,                      // diamond
                                 -1, 0,  -0.5f, -1, 0.5f, -1, 1,  0, 0.5f, 1, -0.5f, 1};  // hexagon
        const std::uint32_t order[] = {0, 1, 2, 0, 2, 3,                                  //
                                       0, 1, 2,                                           //
                                       0, 1, 2, 0, 2, 3,                                  //
                                       0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5};
        const Shape shapes[4] = {{6, 0, 0}, {3, 6, 4}, {6, 9, 7}, {12, 15, 11}};
        std::vector<float> perInstance;
        for (int i = 0; i < kDraws; ++i) {
            const float x = (float(i % kColumns) + 0.5f) / float(kColumns) * 2.0f - 1.0f;
            const float y = (float(i / kColumns) + 0.5f) / float(kRows) * 2.0f - 1.0f;
            const float row[8] = {
                x, y, 0.021f, 0.0f, float(i % 8) / 7.0f, float(i / 8 % 8) / 7.0f, float(i / 64) / 15.0f, 1.0f};
            perInstance.insert(perInstance.end(), row, row + 8);
            const Shape& s = shapes[(i * 7 + i / kColumns) % 4];
            // Every 11th draw has no instance: it draws nothing.
            args.push_back({s.indexCount, i % 11 == 5 ? 0u : 1u, s.firstIndex, s.baseVertex, std::uint32_t(i)});
        }
        vertices = buffer(corners, sizeof corners, {.vertexBuffer = true}, "probe vertices");
        indices = buffer(order, sizeof order, {.indexBuffer = true}, "probe indices");
        instances =
            buffer(perInstance.data(), perInstance.size() * sizeof(float), {.vertexBuffer = true}, "probe instances");

        draw = dev.make_shader(generated_shader_desc(dev, &indirect_probe_draw_shader_desc));
        PipelineDesc pd;
        pd.shader = draw;
        pd.layout.attrs[ATTR_indirect_probe_draw_pos].format = VertexFormat::Float2;
        for (const int attr : {ATTR_indirect_probe_draw_place, ATTR_indirect_probe_draw_tint}) {
            pd.layout.attrs[attr].format = VertexFormat::Float4;
            pd.layout.attrs[attr].bufferIndex = 1;
        }
        pd.layout.buffers[1].stepFunc = VertexStep::PerInstance;
        pd.indexType = IndexType::Uint32;
        pd.colors[0].pixelFormat = PixelFormat::Rgba8;
        pd.depth.pixelFormat = PixelFormat::None;
        pd.sampleCount = 1;
        pd.label = "indirect probe draw";
        drawPipe = dev.make_pipeline(pd);
        REQUIRE(dev.state(drawPipe) == ResourceState::Valid);
        if (pipelines) {
            copy = dev.make_shader(generated_shader_desc(dev, &indirect_probe_copy_shader_desc));
            mark = dev.make_shader(generated_shader_desc(dev, &indirect_probe_mark_shader_desc));
            copyPipe = compute(copy, "indirect probe copy");
            markPipe = compute(mark, "indirect probe mark");
        }

        ImageDesc id;
        id.width = kWidth;
        id.height = kHeight;
        id.usage.colorAttachment = true;
        id.pixelFormat = PixelFormat::Rgba8;
        id.label = "indirect probe target";
        target = dev.make_image(id);
        ViewDesc cv;
        cv.colorAttachment.image = target;
        color = dev.make_view(cv);
    }

    ~Probe() {
        for (const View v : views) dev.destroy_view(v);
        dev.destroy_view(color);
        dev.destroy_image(target);
        for (const Pipeline p : {drawPipe, copyPipe, markPipe})
            if (p.id) dev.destroy_pipeline(p);
        for (const Shader s : {draw, copy, mark})
            if (s.id) dev.destroy_shader(s);
        for (const Buffer b : buffers) dev.destroy_buffer(b);
    }

    Pipeline compute(Shader shader, const char* label) {
        PipelineDesc pd;
        pd.compute = true;
        pd.shader = shader;
        pd.label = label;
        const Pipeline p = dev.make_pipeline(pd);
        REQUIRE(dev.state(p) == ResourceState::Valid);
        return p;
    }

    // A buffer of `size` bytes: with `data` as its contents, or without (the GPU writes it).
    Buffer buffer(const void* data, std::size_t size, BufferUsage usage, const char* label) {
        BufferDesc bd;
        bd.size = size;
        bd.usage = usage;
        if (data)
            bd.data = Range{data, size};
        else
            bd.usage.copyDst = true;
        bd.label = label;
        const Buffer b = dev.make_buffer(bd);
        REQUIRE(dev.state(b) == ResourceState::Valid);
        buffers.push_back(b);
        return b;
    }

    View storage(Buffer b) {
        ViewDesc vd;
        vd.storageBuffer.buffer = b;
        vd.storageBuffer.structureStride = 4;
        const View v = dev.make_view(vd);
        REQUIRE(dev.state(v) == ResourceState::Valid);
        views.push_back(v);
        return v;
    }

    // `words` in a buffer the arguments of a draw can be read from, `stride` bytes a draw, padded to kWords.
    std::vector<std::uint32_t> words(int stride = kDrawIndexedIndirectStride) const {
        std::vector<std::uint32_t> out(std::max(kWords, std::size_t(stride / 4) * kDraws), 0u);
        for (int i = 0; i < kDraws; ++i)
            std::memcpy(&out[std::size_t(i) * std::size_t(stride / 4)], &args[std::size_t(i)], sizeof args[0]);
        return out;
    }

    PassDesc pass() const {
        PassDesc p;
        p.label = "indirect probe";
        p.color = color;
        p.format.color = PixelFormat::Rgba8;
        p.format.depth = PixelFormat::None;
        p.colorLoad = LoadAction::Clear;
        p.clearColor = Color{0.0f, 0.0f, 0.0f, 1.0f};
        return p;
    }

    void bind(CommandList& cl) const {
        cl.set_pipeline(drawPipe);
        Bindings b;
        b.vertexBuffers[0] = vertices;
        b.vertexBuffers[1] = instances;
        b.indexBuffer = indices;
        cl.set_bindings(b);
    }

    void direct(CommandList& cl) const {
        for (const DrawIndexedIndirectArgs& a : args)
            if (a.instanceCount)
                cl.draw_ex(int(a.firstIndex), int(a.indexCount), int(a.instanceCount), a.baseVertex,
                           int(a.firstInstance));
    }

    // One frame: `before` records what comes ahead of the render pass, `draws` what is in it.
    std::vector<std::uint8_t> picture(const std::function<void(CommandList&)>& draws,
                                      const std::function<void(CommandList&)>& before = {}) {
        CommandList& cl = dev.begin_commands("indirect probe");
        if (before) before(cl);
        cl.begin_pass(pass());
        bind(cl);
        draws(cl);
        cl.end_pass();
        dev.submit(cl);
        dev.commit();
        std::vector<std::uint8_t> px;
        const auto read = dev.read_image_rgba8(target, kWidth, kHeight, px);
        REQUIRE_MESSAGE(read, (read ? "" : read.error().message));
        return px;
    }

    // A compute pass that copies `src` (kWords words or more) into `dst`.
    void copy_words(CommandList& cl, View src, View dst, std::size_t count) const {
        cl.set_pipeline(copyPipe);
        Bindings b;
        b.views[VIEW_indirect_probe_probe_src] = src;
        b.views[VIEW_indirect_probe_probe_dst] = dst;
        cl.set_bindings(b);
        cl.dispatch(int(count / 32), 1, 1);
    }
};

int differing(const std::vector<std::uint8_t>& a, const std::vector<std::uint8_t>& b) {
    if (a.size() != b.size()) return -1;
    int n = 0;
    for (std::size_t i = 0; i < a.size(); i += 4) n += std::memcmp(&a[i], &b[i], 4) != 0;
    return n;
}

// Whether the centre of a cell of the 40x25 grid was left as the clear colour.
bool cell_is_clear(const std::vector<std::uint8_t>& px, int column, int row) {
    const std::size_t at = (std::size_t(row * 8 + 4) * kWidth + std::size_t(column * 8 + 4)) * 4;
    return px[at] == 0 && px[at + 1] == 0 && px[at + 2] == 0;
}

void check_indirect_pictures(Device& dev) {
    if (!dev.features().drawIndirect) {
        MESSAGE("no indirect draws on this device: skipped");
        return;
    }
    Probe p(dev);
    CHECK(dev.limits().maxDrawIndirectCount == kMaxDrawIndirectCount);
    if (!dev.features().drawIndirectFirstInstance) {
        MESSAGE("no first instance in indirect draws on this device: the pictures are skipped");
        return;
    }
    const std::vector<std::uint8_t> direct = p.picture([&](CommandList& cl) { p.direct(cl); });
    // The reference draws what it should: a colour in most cells, nothing in cell 5 (no instance), and the draws after
    // the first take their own instance.
    int drawn = 0;
    for (std::size_t i = 0; i < direct.size(); i += 4) drawn += direct[i] || direct[i + 1] || direct[i + 2];
    CHECK(drawn > kDraws * 8);
    // Column 5 of the first grid row is a draw without instances and column 5 of the last one is not. Which of the
    // two is the top of the picture depends on the backend's origin, so exactly one of the two cells is clear.
    CHECK(cell_is_clear(direct, 5, 0) != cell_is_clear(direct, 5, kRows - 1));

    const BufferUsage argsUsage{.storageBuffer = true, .indirect = true};
    const std::vector<std::uint32_t> words = p.words();
    const Buffer fixed = p.buffer(words.data(), words.size() * 4, argsUsage, "fixed arguments");
    const auto indirect = p.picture([&](CommandList& cl) { cl.draw_indexed_indirect(fixed, 0, kDraws); });
    CHECK(differing(direct, indirect) == 0);

    // A buffer with no other usage, and two calls that each take half through the offset.
    const Buffer only = p.buffer(words.data(), words.size() * 4, {.indirect = true}, "indirect only");
    const auto halves = p.picture([&](CommandList& cl) {
        cl.draw_indexed_indirect(only, 0, 500);
        cl.draw_indexed_indirect(only, 500 * 20, kDraws - 500);
        cl.draw_indexed_indirect(only, 0, 0);
    });
    CHECK(differing(direct, halves) == 0);

    // A stride wider than the five words.
    const std::vector<std::uint32_t> wide = p.words(32);
    const Buffer spaced = p.buffer(wide.data(), wide.size() * 4, argsUsage, "spaced arguments");
    const auto strided = p.picture([&](CommandList& cl) { cl.draw_indexed_indirect(spaced, 0, kDraws, 32); });
    CHECK(differing(direct, strided) == 0);

    // Arguments a kernel writes in the same list, then the same buffer again in the next frame.
    const Buffer source = p.buffer(words.data(), words.size() * 4, {.storageBuffer = true}, "source");
    const Buffer written = p.buffer(nullptr, words.size() * 4, argsUsage, "written arguments");
    const View from = p.storage(source), to = p.storage(written);
    const auto kernel = p.picture([&](CommandList& cl) { cl.draw_indexed_indirect(written, 0, kDraws); },
                                  [&](CommandList& cl) {
                                      cl.begin_compute_pass("write arguments");
                                      p.copy_words(cl, from, to, words.size());
                                      cl.end_pass();
                                  });
    CHECK(differing(direct, kernel) == 0);
    const auto again = p.picture([&](CommandList& cl) { cl.draw_indexed_indirect(written, 0, kDraws); });
    CHECK(differing(direct, again) == 0);
}

// A kernel writes group counts and, in the same compute pass, dispatch_indirect runs with them.
void check_indirect_dispatch(Device& dev) {
    if (!dev.features().dispatchIndirect) {
        MESSAGE("no indirect dispatch on this device: skipped");
        return;
    }
    Probe p(dev);
    std::vector<std::uint32_t> counts(32, 0u);
    counts[0] = 3, counts[1] = 1, counts[2] = 1;
    counts[4] = 0, counts[5] = 1, counts[6] = 1;  // at 16 bytes: no group
    const Buffer source = p.buffer(counts.data(), 128, {.storageBuffer = true}, "counts source");
    const Buffer args = p.buffer(nullptr, 128, {.storageBuffer = true, .indirect = true}, "counts");
    const Buffer marks = p.buffer(nullptr, 128 * 4, {.storageBuffer = true}, "marks");
    const Buffer none = p.buffer(nullptr, 128 * 4, {.storageBuffer = true}, "no marks");
    const std::vector<std::uint32_t> zero(128, 0u);
    const Buffer zeros = p.buffer(zero.data(), 128 * 4, {.storageBuffer = true}, "zeros");
    const View from = p.storage(source), to = p.storage(args), marked = p.storage(marks), untouched = p.storage(none),
               empty = p.storage(zeros);

    CommandList& cl = dev.begin_commands("indirect dispatch");
    cl.begin_compute_pass("counts");
    p.copy_words(cl, empty, marked, 128);
    p.copy_words(cl, empty, untouched, 128);
    p.copy_words(cl, from, to, 32);
    const auto dispatch = [&](View into, std::size_t offset) {
        cl.set_pipeline(p.markPipe);
        Bindings b;
        b.views[VIEW_indirect_probe_mark_dst] = into;
        cl.set_bindings(b);
        cl.dispatch_indirect(args, offset);
    };
    dispatch(marked, 0);
    dispatch(untouched, 16);
    cl.end_pass();
    dev.submit(cl);
    dev.commit();

    std::vector<std::uint8_t> bytes;
    auto read = dev.read_buffer(marks, 0, 128 * 4, bytes);
    REQUIRE_MESSAGE(read, (read ? "" : read.error().message));
    std::vector<std::uint32_t> got(128);
    std::memcpy(got.data(), bytes.data(), 128 * 4);
    CHECK(got[0] == 1);
    CHECK(got[95] == 96);
    CHECK(got[96] == 0);
    read = dev.read_buffer(none, 0, 128 * 4, bytes);
    REQUIRE_MESSAGE(read, (read ? "" : read.error().message));
    std::memcpy(got.data(), bytes.data(), 128 * 4);
    CHECK(got == zero);
}

std::string joined(const std::vector<std::string>& errors) {
    std::string s;
    for (const std::string& e : errors) s += e + "\n";
    return s;
}

bool said(const std::vector<std::string>& errors, const char* part) {
    return joined(errors).find(part) != std::string::npos;
}

}  // namespace

TEST_CASE("indirect draw: the argument range is checked in one place") {
    CHECK(draw_indirect_problem(100, 0, 5, 20) == nullptr);
    CHECK(draw_indirect_problem(100, 80, 1, 20) == nullptr);
    CHECK(draw_indirect_problem(100, 100, 0, 20) == nullptr);
    CHECK(draw_indirect_problem(100, 2, 1, 20) != nullptr);   // offset
    CHECK(draw_indirect_problem(100, 0, 1, 16) != nullptr);   // stride under the five words
    CHECK(draw_indirect_problem(100, 0, 1, 22) != nullptr);   // stride not a multiple of 4
    CHECK(draw_indirect_problem(100, 0, -1, 20) != nullptr);  // count
    CHECK(draw_indirect_problem(100, 0, kMaxDrawIndirectCount + 1, 20) != nullptr);
    CHECK(draw_indirect_problem(100, 0, 6, 20) != nullptr);
    CHECK(draw_indirect_problem(100, 84, 1, 20) != nullptr);
    CHECK(draw_indirect_problem(100, 104, 0, 20) != nullptr);
    // The last draw of a wide stride needs its 20 bytes only.
    CHECK(draw_indirect_problem(84, 0, 3, 32) == nullptr);
    CHECK(draw_indirect_problem(80, 0, 3, 32) != nullptr);
}

TEST_CASE("indirect draw: RecordingDevice records it and refuses what a GPU cannot do") {
    RecordingDevice dev;
    {
        Probe p(dev);
        const BufferUsage argsUsage{.storageBuffer = true, .indirect = true};
        const std::vector<std::uint32_t> words = p.words();
        const Buffer args = p.buffer(words.data(), words.size() * 4, argsUsage, "arguments");
        const Buffer plain = p.buffer(words.data(), words.size() * 4, {.storageBuffer = true}, "plain");
        REQUIRE_MESSAGE(dev.errors().empty(), joined(dev.errors()));

        dev.clear_commands();
        CommandList& cl = dev.begin_commands("good");
        cl.begin_pass(p.pass());
        p.bind(cl);
        cl.draw_indexed_indirect(args, 20, 7);
        cl.end_pass();
        dev.submit(cl);
        CHECK_MESSAGE(dev.errors().empty(), joined(dev.errors()));
        CHECK(dev.stream_text().find("draw_indexed_indirect 20 7 20\n") != std::string::npos);
        bool found = false;
        for (const RecordedCommand& c : dev.commands())
            if (c.kind == CommandKind::DrawIndexedIndirect) {
                found = true;
                CHECK(c.args[0] == int(args.id));
                CHECK(c.args[1] == 20);
                CHECK(c.args[2] == 7);
                CHECK(c.args[3] == 20);
            }
        CHECK(found);

        const auto refused = [&](const std::function<void(CommandList&)>& record, const char* part) {
            dev.take_errors();
            CommandList& list = dev.begin_commands("bad");
            record(list);
            dev.submit(list);
            const std::vector<std::string> errors = dev.take_errors();
            INFO(part << ": " << joined(errors));
            CHECK(errors.size() == 1);
            CHECK(said(errors, part));
        };
        const auto in_pass = [&](Buffer buffer, std::size_t offset, int count, int stride) {
            return [&, buffer, offset, count, stride](CommandList& list) {
                list.begin_pass(p.pass());
                p.bind(list);
                list.draw_indexed_indirect(buffer, offset, count, stride);
                list.end_pass();
            };
        };
        refused(in_pass(plain, 0, 1, 20), "was not made with usage.indirect");
        refused(in_pass(Buffer{}, 0, 1, 20), "was not made with usage.indirect");
        refused(in_pass(args, 2, 1, 20), "offset is not a multiple of 4");
        refused(in_pass(args, 0, 1, 18), "stride is not a multiple of 4");
        refused(in_pass(args, 0, -1, 20), "drawCount is outside");
        refused(in_pass(args, words.size() * 4 - 16, 1, 20), "past the end of the buffer");
        refused(in_pass(args, 0, int(words.size() / 5) + 1, 20), "past the end of the buffer");
        refused([&](CommandList& list) { list.draw_indexed_indirect(args, 0, 1); }, "outside a pass");
        refused(
            [&](CommandList& list) {
                list.begin_pass(p.pass());
                p.bind(list);
                Bindings b;
                b.vertexBuffers[0] = p.vertices;
                b.vertexBuffers[1] = p.instances;
                b.indexBuffer = p.indices;
                b.indexBufferOffset = 12;
                list.set_bindings(b);
                list.draw_indexed_indirect(args, 0, 1);
                list.end_pass();
            },
            "indexBufferOffset is 12");
    }
}

TEST_CASE("indirect draw: a command capture replays it") {
    RecordingDevice dev;
    Probe p(dev);
    const std::vector<std::uint32_t> words = p.words();
    const Buffer args = p.buffer(words.data(), words.size() * 4, {.indirect = true}, "arguments");
    fa::render::CommandCapture capture;
    capture.begin_pass(p.pass());
    p.bind(capture);
    capture.draw_indexed_indirect(args, 40, 3, 24);
    capture.end_pass();
    dev.clear_commands();
    CommandList& cl = dev.begin_commands("replay");
    capture.replay(cl);
    dev.submit(cl);
    CHECK_MESSAGE(dev.errors().empty(), joined(dev.errors()));
    CHECK(dev.stream_text().find("draw_indexed_indirect 40 3 24\n") != std::string::npos);
}

TEST_CASE("indirect draw: on the test GPU, 1000 draws from a buffer are the same picture as 1000 direct ones") {
    auto& g = fa::test::gfx();
    if (!g.ok) {
        MESSAGE("no GPU here (" << g.error << "): skipped");
        return;
    }
    auto made = make_device(built_sokol_backend());
    REQUIRE_MESSAGE(made, (made ? "" : made.error().message));
    check_indirect_pictures(*made.value());
    check_indirect_dispatch(*made.value());
    made.value()->reset_state_cache();
}

#if defined(_WIN32)
TEST_CASE("indirect draw: on Direct3D 12 (WARP)") {
    d3d12::D3d12Options o;
    o.warp = true;
    o.debugLayer = true;
    auto d = d3d12::D3d12Device::create(o);
    if (!d) {
        MESSAGE("d3d12: skipped, no WARP device: " << d.error().to_string());
        return;
    }
    check_indirect_pictures(*d.value());
    check_indirect_dispatch(*d.value());
    CHECK_MESSAGE(d.value()->errors().empty(), joined(d.value()->errors()));
}
#endif

#if defined(FA_VULKAN_BACKEND)
TEST_CASE("indirect draw: on Vulkan") {
    VulkanOptions o;
    o.validation = true;
    o.synchronizationValidation = true;
    auto d = make_vulkan_device(o);
    if (!d) {
        // vulkan_device_tests.cpp fails a machine that must run Vulkan (FA_VULKAN_REQUIRE=1) and cannot.
        MESSAGE("vulkan: skipped, " << d.error().to_string());
        return;
    }
    auto& dev = static_cast<vk::VulkanDevice&>(*d.value());
    check_indirect_pictures(dev);
    check_indirect_dispatch(dev);
    CHECK_MESSAGE(dev.errors().empty(), joined(dev.errors()));
}
#endif

TEST_CASE("indirect draw: render.supports indirectDraws is the device's answer") {
    const int row = render::find_feature("indirectDraws");
    REQUIRE(row >= 0);
    render::FeatureEnv env;
    env.backend = render::FeatureBackend::Metal;
    env.gpuBackend = gpu::Backend::Metal;
    std::string why;
    CHECK_FALSE(render::feature_supported(env, row, &why));
    CHECK(why.find("compute shaders") != std::string::npos);
    env.drawIndirect = true;
    CHECK(render::feature_supported(env, row));
    // D3D12 and Vulkan are no column of the table and have it all the same.
    env.backend = render::FeatureBackend::Headless;
    env.gpuBackend = gpu::Backend::Vulkan;
    CHECK(render::feature_supported(env, row));
    env.gpuBackend = gpu::Backend::Recording;
    CHECK_FALSE(render::feature_supported(env, row, &why));
    CHECK(why.find("no GPU") != std::string::npos);
    const Json report = render::feature_report(env, "vulkan");
    for (const Json& f : report["features"])
        if (f["name"] == "indirectDraws") {
            CHECK(f["backends"]["D3D12"] == true);
            CHECK(f["backends"]["Vulkan"] == true);
            CHECK(f["backends"]["GLES3"] == false);
        }
}
