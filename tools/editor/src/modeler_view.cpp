// modeler_view.h: the pictures of the Model panel, on a thread.
#include "modeler_view.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <thread>
#include <unordered_map>

#include "fa/scene/mesh_store.h"

namespace fa::editor {

namespace {

double now_ms() {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// The clusters of `mesh` on a grid of `cells` along its longest side, and the triangles that still have three.
MeshData clustered(const MeshData& mesh, int cells) {
    MeshData out;
    const std::size_t n = mesh.vertex_count();
    if (n == 0) return out;
    Vec3 lo{mesh.positions[0], mesh.positions[1], mesh.positions[2]}, hi = lo;
    for (std::size_t i = 1; i < n; ++i) {
        const float* p = &mesh.positions[i * 3];
        lo = {std::min(lo.x, p[0]), std::min(lo.y, p[1]), std::min(lo.z, p[2])};
        hi = {std::max(hi.x, p[0]), std::max(hi.y, p[1]), std::max(hi.z, p[2])};
    }
    const float side = std::max({hi.x - lo.x, hi.y - lo.y, hi.z - lo.z, 1e-6f});
    const float scale = float(cells) / side;
    const bool normals = mesh.normals.size() == n * 3, uvs = mesh.uvs.size() == n * 2;
    const bool colors = mesh.colors.size() == n * 4;
    out.hasUvs = mesh.hasUvs;
    out.bmin = lo;
    out.bmax = hi;
    // One vertex per cell and submesh: the first one found stands for them all.
    std::unordered_map<std::uint64_t, std::uint32_t> found;
    std::vector<std::uint32_t> remap(n);
    for (const MeshSubmesh& s : mesh.submeshes) {
        MeshSubmesh kept = s;
        kept.start = std::uint32_t(out.indices.size());
        found.clear();
        std::vector<char> done(n, 0);
        const std::size_t end = std::min<std::size_t>(std::size_t(s.start) + s.count, mesh.indices.size());
        for (std::size_t i = s.start; i + 2 < end; i += 3) {
            std::uint32_t corner[3];
            bool inside = true;
            for (int c = 0; c < 3; ++c) {
                const std::uint32_t v = mesh.indices[i + std::size_t(c)];
                if (v >= n) {
                    inside = false;
                    break;
                }
                if (!done[v]) {
                    const float* p = &mesh.positions[std::size_t(v) * 3];
                    const auto cell = [&](float value, float from) {
                        return std::uint64_t(std::max(0.0f, std::min(float(cells), (value - from) * scale)));
                    };
                    const std::uint64_t key = (cell(p[0], lo.x) << 40) | (cell(p[1], lo.y) << 20) | cell(p[2], lo.z);
                    const auto [it, added] = found.try_emplace(key, std::uint32_t(out.positions.size() / 3));
                    if (added) {
                        out.positions.insert(out.positions.end(), p, p + 3);
                        if (normals) {
                            const float* from = &mesh.normals[std::size_t(v) * 3];
                            out.normals.insert(out.normals.end(), from, from + 3);
                        }
                        if (uvs) {
                            const float* from = &mesh.uvs[std::size_t(v) * 2];
                            out.uvs.insert(out.uvs.end(), from, from + 2);
                        }
                        if (colors) {
                            const float* from = &mesh.colors[std::size_t(v) * 4];
                            out.colors.insert(out.colors.end(), from, from + 4);
                        }
                    }
                    remap[v] = it->second;
                    done[v] = 1;
                }
                corner[c] = remap[v];
            }
            if (!inside || corner[0] == corner[1] || corner[1] == corner[2] || corner[0] == corner[2]) continue;
            out.indices.insert(out.indices.end(), corner, corner + 3);
        }
        kept.count = std::uint32_t(out.indices.size()) - kept.start;
        kept.quads = false;
        out.submeshes.push_back(std::move(kept));
    }
    return out;
}

}  // namespace

std::shared_ptr<const MeshData> model_coarse_mesh(const MeshData& mesh, std::size_t target) {
    MeshData out;
    for (int cells = 160; cells >= 10; cells = cells * 2 / 3) {
        out = clustered(mesh, cells);
        if (out.triangle_count() <= target) break;
    }
    return std::make_shared<const MeshData>(std::move(out));
}

ModelPicture draw_model_picture(const ModelPictureRequest& request, const std::atomic<bool>* cancel) {
    const double start = now_ms();
    ModelPicture out;
    out.key = request.key;
    out.subject = request.subject;
    out.hold = request.hold;
    out.mesh = request.mesh;
    out.proxy = request.proxy;
    out.coarse = request.coarse;
    out.options = request.options;
    const MeshData* drawn = request.mesh;
    if (drawn && request.coarse && drawn->triangle_count() > kModelCoarseAbove) {
        if (!out.proxy) out.proxy = model_coarse_mesh(*request.mesh);
        drawn = out.proxy.get();
    }
    std::vector<ModelViewItem> items;
    ModelViewAtlas atlas{request.atlas.get(), request.under, request.grey, request.lit};
    if (drawn && !drawn->indices.empty()) {
        ModelViewItem item;
        item.mesh = drawn;
        item.highlightPart = request.highlight;
        if (request.atlas) item.atlas = &atlas;
        items.push_back(std::move(item));
    }
    if (request.figure && !items.empty()) {
        const ModelViewFrame bounds = frame_model_items(items);
        Vec3 lo = drawn->bmin, hi = drawn->bmax;
        if (!(hi.x > lo.x || hi.y > lo.y || hi.z > lo.z)) {  // a mesh that carries no bounds
            const float r = float(bounds.radius);
            lo = bounds.center - Vec3{r, r, r};
            hi = bounds.center + Vec3{r, r, r};
        }
        ModelViewItem figure;
        figure.mesh = &model_reference_figure();
        figure.offset = reference_figure_offset(lo, hi);
        figure.flat = true;
        figure.wire = false;
        items.push_back(std::move(figure));
    }
    if (request.options.radius > 0) {
        out.frame = {request.options.center, request.options.radius};
    } else if (!items.empty()) {
        out.frame = frame_model_items(items);
        out.options.center = out.frame.center;
        out.options.radius = out.frame.radius;
    }
    const auto unwanted = [&] { return cancel && cancel->load(std::memory_order_relaxed); };
    if (unwanted()) return out;
    out.image = render_model_view(items, out.options, cancel);
    // The coarse copy is made with the first full picture, so the first movement does not wait for it.
    if (!unwanted() && !request.coarse && !out.proxy && request.mesh &&
        request.mesh->triangle_count() > kModelCoarseAbove)
        out.proxy = model_coarse_mesh(*request.mesh);
    out.ms = now_ms() - start;
    return out;
}

void ModelPictureMaker::want(ModelPictureRequest request) {
    if (request.subject != subject_) {
        subject_ = request.subject;
        picture_.reset();
    }
    if (job_.valid() && request.key == running_) {
        next_.reset();
        return;
    }
    if (!job_.valid() && picture_ && picture_->key == request.key) {
        next_.reset();
        return;
    }
    next_ = std::move(request);
    if (!job_.valid()) start();
}

void ModelPictureMaker::start() {
    ModelPictureRequest request = std::move(*next_);
    next_.reset();
    running_ = request.key;
    // the coarse copy of the same mesh goes on with it
    if (!request.proxy && picture_ && picture_->mesh == request.mesh && picture_->hold == request.hold)
        request.proxy = picture_->proxy;
    if (!threaded_) {
        picture_ = draw_model_picture(request);
        ++drawn_;
        return;
    }
    job_.start("model view", [request = std::move(request)](const std::atomic<bool>& cancel) {
        return draw_model_picture(request, &cancel);
    });
}

bool ModelPictureMaker::pump() {
    if (job_.ready()) {
        ModelPicture done = job_.take();
        if (done.subject == subject_) {
            picture_ = std::move(done);
            ++drawn_;
        }
    }
    if (next_ && !job_.valid()) start();
    // also a picture want() drew in place (no thread)
    const bool arrived = drawn_ != seen_ && picture_.has_value();
    seen_ = drawn_;
    return arrived;
}

void ModelPictureMaker::settle() {
    while (busy()) {
        if (job_.running()) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        pump();
    }
}

void ModelPictureMaker::clear() {
    job_.cancel();
    next_.reset();
    picture_.reset();
    subject_ = running_ = 0;
}

}  // namespace fa::editor
