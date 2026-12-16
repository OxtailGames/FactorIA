// foliage.cut_cards (M111.4a, docs/BIG_WORLDS_TERRAIN.md "Foliage", docs/modeling/MODELING_GAME.md "Foliage cards cut to the picture"):
// replaces the quads of the foliage cards of a .glb by the polygon of fa/scene/card_cut.h, so the GPU stops shading their
// transparent corners. A card is a connected pair of triangles (a quad) whose material has a base color texture with alpha and draws it
// (alphaMode clip or blend), with an axis-aligned rectangle of uvs inside 0..1. Everything else is copied untouched and reported.
// The new vertices take position, normal, uv and color from the quad (an affine fit of the quad's four corners in uv space), so a card
// that is bent (not planar) is left alone.
//
// A model document (*.model.json) is not changed here: its leaf cards carry `cut: {budget, alpha}` (the `tree` op's `leaves.cut`),
// which the bake of that op reads with the same kernel. The command validates the file and answers with what the field would hold.
#include <algorithm>
#include <cmath>
#include <map>
#include <array>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/card_cut.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_store.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void fail(const std::string& code, const std::string& what, const std::string& hint) {
    throw CommandError(code, what, hint);
}

double round1(double v) { return std::floor(v * 10.0 + 0.5) / 10.0; }

bool ends_with_ci(const std::string& s, const std::string& suffix) {
    if (s.size() < suffix.size()) return false;
    for (std::size_t i = 0; i < suffix.size(); ++i) {
        char a = s[s.size() - suffix.size() + i], b = suffix[i];
        if (a >= 'A' && a <= 'Z') a = char(a - 'A' + 'a');
        if (a != b) return false;
    }
    return true;
}

double number_arg(const Json& a, const char* key, double def, double lo, double hi) {
    if (!a.contains(key)) return def;
    if (!a[key].is_number())
        fail("invalid_argument", std::string("'") + key + "' must be a number (at /" + key + ").",
             std::string("Pass a number from ") + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const double v = a[key].get<double>();
    if (!(v >= lo && v <= hi))
        fail("invalid_argument",
             std::string("'") + key + "' is " + std::to_string(v) + ", outside " + std::to_string(lo) + ".." +
                 std::to_string(hi) + " (at /" + key + ").",
             "Pass a value inside that range.");
    return v;
}

struct Skipped {
    std::size_t submesh = 0;
    std::string material, reason;
    std::size_t triangles = 0;
};

Json do_cut(Engine::Impl& I, const Json& a) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        fail("invalid_argument", "Missing 'path' (at /path).",
             "Pass a .glb file or a *.model.json document, e.g. {\"path\":\"assets/models/fern.glb\"}.");
    const std::string path = a["path"].get<std::string>();
    const int budget = int(number_arg(a, "budget", 16, kCardCutMinBudget, kCardCutMaxBudget));
    const bool alphaGiven = a.contains("alpha");
    const double alpha = number_arg(a, "alpha", 0.5, 0.0, 1.0);
    bool strips = false;
    if (a.contains("strips")) {
        if (!a["strips"].is_boolean())
            fail("invalid_argument", "'strips' must be true or false (at /strips).", "Pass true for a tall plant.");
        strips = a["strips"].get<bool>();
    }
    bool dryRun = false;
    if (a.contains("dryRun")) {
        if (!a["dryRun"].is_boolean())
            fail("invalid_argument", "'dryRun' must be true or false (at /dryRun).", "Pass true to only report.");
        dryRun = a["dryRun"].get<bool>();
    }

    if (ends_with_ci(path, ".model.json")) {
        auto text = fs::read_text(path);
        if (!text.ok()) fail("not_found", text.error().message, text.error().hint);
        auto doc = parse_json(*text, path);
        if (!doc.ok()) fail("invalid_argument", doc.error().message, doc.error().hint);
        return Json::object({{"path", path},
                             {"kind", "model"},
                             {"written", false},
                             {"cut", Json::object({{"budget", budget}, {"alpha", alpha}})},
                             {"note", "A model document is not edited: its leaf cards take this field, `leaves.cut: "
                                      "{budget, alpha}` of the `tree` op, "
                                      "and the bake cuts them with the same kernel. Run foliage.cut_cards on the .glb "
                                      "the bake wrote to cut cards there."}});
    }
    if (!ends_with_ci(path, ".glb"))
        fail("invalid_argument", "'path' must end in .glb or .model.json, got \"" + path + "\" (at /path).",
             "Name the model file with the foliage cards, e.g. \"assets/models/fern.glb\".");

    const bool anywhere = caller_capabilities().has(Capability::WriteAnywhere);
    auto norm = mesh_glb_path(path, anywhere);
    if (!norm.ok()) {
        const std::string code(fs::path_error_code(norm.error()));
        fail(code.empty() ? "invalid_argument" : code, norm.error().message, norm.error().hint);
    }
    if (!dryRun)
        require_capability(Capability::WriteProject, "foliage.cut_cards", "writing the cut model back to `path`");

    auto gltf = read_gltf_mesh(*norm, I.world.import_limits());
    if (!gltf.ok()) fail("invalid_argument", gltf.error().message, gltf.error().hint);
    if (!gltf->embedded.empty())
        fail("invalid_argument",
             "\"" + *norm + "\" embeds " + std::to_string(gltf->embedded.size()) +
                 " image(s) in the file: the cut model would be written with no texture.",
             "Save the textures as project files first (re-export the model with its images as separate files).");
    const MeshData& src = gltf->data;
    const std::size_t nv = src.vertex_count();

    MeshInput out;
    out.hasIndices = true;
    const bool hasColors = src.colors.size() == nv * 4 && nv > 0;
    std::vector<std::int64_t> remap(nv, -1);
    auto pull = [&](std::uint32_t old) -> std::uint32_t {  // copies a source vertex into the output once
        if (remap[old] < 0) {
            remap[old] = std::int64_t(out.positions.size() / 3);
            for (int k = 0; k < 3; ++k) out.positions.push_back(src.positions[std::size_t(old) * 3 + std::size_t(k)]);
            for (int k = 0; k < 3; ++k) out.normals.push_back(src.normals[std::size_t(old) * 3 + std::size_t(k)]);
            for (int k = 0; k < 2; ++k) out.uvs.push_back(src.uvs[std::size_t(old) * 2 + std::size_t(k)]);
            if (hasColors)
                for (int k = 0; k < 4; ++k) out.colors.push_back(src.colors[std::size_t(old) * 4 + std::size_t(k)]);
        }
        return std::uint32_t(remap[old]);
    };

    std::map<std::string, Image> images;  // by texture path; an unreadable one is an empty Image with its reason below
    std::map<std::string, std::string> imageErrors;
    auto image_of = [&](const std::string& tex) -> const Image* {
        auto it = images.find(tex);
        if (it != images.end()) return it->second.empty() ? nullptr : &it->second;
        auto img = load_image(tex, I.world.import_limits());
        if (!img.ok()) {
            imageErrors[tex] = img.error().message;
            images[tex] = Image{};
            return nullptr;
        }
        return &(images[tex] = std::move(*img));
    };

    Json cards = Json::array();
    std::vector<Skipped> skipped;
    double quadTotal = 0, cutTotal = 0;
    std::size_t cardsCut = 0, trianglesBefore = src.indices.size() / 3;

    for (std::size_t si = 0; si < src.submeshes.size(); ++si) {
        const MeshSubmesh& sm = src.submeshes[si];
        const MeshMaterial& mat = sm.material;
        MeshSubmesh nsm;
        nsm.material = mat;
        nsm.part = sm.part;
        nsm.start = std::uint32_t(out.indices.size());
        const std::size_t triCount = sm.count / 3;
        auto copy_triangle = [&](std::size_t t) {
            for (int k = 0; k < 3; ++k) out.indices.push_back(pull(src.indices[sm.start + t * 3 + std::size_t(k)]));
        };
        auto copy_all = [&](const std::string& why) {
            for (std::size_t t = 0; t < triCount; ++t) copy_triangle(t);
            skipped.push_back({si, mat.name, why, triCount});
        };
        const Image* img = nullptr;
        std::string why;
        if (mat.texture.empty())
            why = "the material has no base color texture";
        else if (!mat.clip && !mat.blend)
            why = "the material is opaque (alphaMode OPAQUE): it draws no alpha, so the corners are not transparent";
        else if (!(img = image_of(mat.texture)))
            why = "the texture \"" + mat.texture + "\" cannot be read: " + imageErrors[mat.texture];
        if (!why.empty()) {
            copy_all(why);
            nsm.count = std::uint32_t(out.indices.size()) - nsm.start;
            out.submeshes.push_back(nsm);
            continue;
        }

        // The quads: triangles that share an EDGE (two positions) make one group. Cards that only touch at a point, like the
        // tufts of a tree's leaves around one pivot, stay separate groups of two triangles each.
        using Key = std::array<std::int64_t, 3>;
        std::map<Key, int> ids;
        std::vector<std::array<int, 3>> corner(triCount);
        for (std::size_t t = 0; t < triCount; ++t)
            for (int k = 0; k < 3; ++k) {
                const std::uint32_t vi = src.indices[sm.start + t * 3 + std::size_t(k)];
                Key key;
                for (int c = 0; c < 3; ++c)
                    key[std::size_t(c)] =
                        std::llround(double(src.positions[std::size_t(vi) * 3 + std::size_t(c)]) * 1e5);
                auto [it, fresh] = ids.try_emplace(key, int(ids.size()));
                corner[t][std::size_t(k)] = it->second;
            }
        std::vector<int> parent(triCount);
        for (std::size_t t = 0; t < triCount; ++t) parent[t] = int(t);
        auto find = [&](int x) {
            while (parent[std::size_t(x)] != x)
                x = parent[std::size_t(x)] = parent[std::size_t(parent[std::size_t(x)])];
            return x;
        };
        std::map<std::pair<int, int>, int> edgeOwner;  // an edge (sorted corner ids) -> the first triangle that has it
        for (std::size_t t = 0; t < triCount; ++t)
            for (int k = 0; k < 3; ++k) {
                const int ca = corner[t][std::size_t(k)], cb = corner[t][std::size_t((k + 1) % 3)];
                if (ca == cb) continue;
                auto [it, fresh] = edgeOwner.try_emplace({std::min(ca, cb), std::max(ca, cb)}, int(t));
                if (!fresh) parent[std::size_t(find(int(t)))] = find(it->second);
            }
        std::map<int, std::vector<std::size_t>>
            groups;  // by root; the order of the map is the order of the ids, so deterministic
        std::vector<int> groupOrder;
        for (std::size_t t = 0; t < triCount; ++t) {
            const int r = find(int(t));
            if (!groups.count(r)) groupOrder.push_back(r);
            groups[r].push_back(t);
        }

        CardCutParams params;
        params.budget = budget;
        const double cutoff = alphaGiven ? alpha : (mat.clip ? double(mat.alphaCutoff) : 0.05);
        params.alpha = std::clamp(int(std::ceil(cutoff * 255.0 - 1e-6)), 0, 255);
        std::size_t notQuads = 0, other = 0;
        std::string otherWhy;
        for (int root : groupOrder) {
            const std::vector<std::size_t>& g = groups[root];
            auto leave = [&](const std::string& reason) {
                for (std::size_t t : g) copy_triangle(t);
                ++other;
                if (otherWhy.empty()) otherWhy = reason;
            };
            if (g.size() != 2) {
                for (std::size_t t : g) copy_triangle(t);
                ++notQuads;
                continue;
            }
            // the four corners: the three of triangle 0 and the one of triangle 1 that is not among them
            std::uint32_t v[4];
            for (int k = 0; k < 3; ++k) v[k] = src.indices[sm.start + g[0] * 3 + std::size_t(k)];
            int extra = -1, fresh = 0;
            for (int k = 0; k < 3; ++k) {
                const int id = corner[g[1]][std::size_t(k)];
                if (id != corner[g[0]][0] && id != corner[g[0]][1] && id != corner[g[0]][2]) extra = k, ++fresh;
            }
            if (fresh != 1) {
                for (std::size_t t : g) copy_triangle(t);
                ++notQuads;  // two triangles on the same three corners, or sharing an edge but not forming a quad
                continue;
            }
            v[3] = src.indices[sm.start + g[1] * 3 + std::size_t(extra)];
            auto P = [&](int k, int c) { return double(src.positions[std::size_t(v[k]) * 3 + std::size_t(c)]); };
            auto UV = [&](int k, int c) { return double(src.uvs[std::size_t(v[k]) * 2 + std::size_t(c)]); };
            double umin = 1e30, umax = -1e30, vmin = 1e30, vmax = -1e30;
            for (int k = 0; k < 4; ++k) {
                umin = std::min(umin, UV(k, 0)), umax = std::max(umax, UV(k, 0));
                vmin = std::min(vmin, UV(k, 1)), vmax = std::max(vmax, UV(k, 1));
            }
            const double eps = 1e-4;
            bool corners[4] = {false, false, false, false};  // (u min/max, v min/max) each once
            bool rect = umax - umin > eps && vmax - vmin > eps;
            for (int k = 0; k < 4 && rect; ++k) {
                const bool uHi = std::fabs(UV(k, 0) - umax) <= eps, uLo = std::fabs(UV(k, 0) - umin) <= eps;
                const bool vHi = std::fabs(UV(k, 1) - vmax) <= eps, vLo = std::fabs(UV(k, 1) - vmin) <= eps;
                if (!(uHi || uLo) || !(vHi || vLo))
                    rect = false;
                else if (corners[(uHi ? 1 : 0) + (vHi ? 2 : 0)])
                    rect = false;
                else
                    corners[(uHi ? 1 : 0) + (vHi ? 2 : 0)] = true;
            }
            if (!rect) {
                leave("a card whose uvs are not an axis-aligned rectangle");
                continue;
            }
            if (umin < -eps || vmin < -eps || umax > 1 + eps || vmax > 1 + eps) {
                leave("a card whose uvs leave 0..1 (a tiled texture)");
                continue;
            }
            // The affine map of the quad: (u, v) -> attribute, from triangle 0's corners; the fourth corner must agree.
            const double du1 = UV(1, 0) - UV(0, 0), dv1 = UV(1, 1) - UV(0, 1), du2 = UV(2, 0) - UV(0, 0),
                         dv2 = UV(2, 1) - UV(0, 1);
            const double det = du1 * dv2 - du2 * dv1;
            if (std::fabs(det) < 1e-9) {
                leave("a card whose first triangle has no area in uv space");
                continue;
            }
            auto affine = [&](const float* base0, const float* base1, const float* base2, int n, double u, double w,
                              double* res) {
                for (int c = 0; c < n; ++c) {
                    const double d1 = double(base1[c]) - base0[c], d2 = double(base2[c]) - base0[c];
                    const double gu = (d1 * dv2 - d2 * dv1) / det, gv = (d2 * du1 - d1 * du2) / det;
                    res[c] = base0[c] + gu * (u - UV(0, 0)) + gv * (w - UV(0, 1));
                }
            };
            const float* pos = src.positions.data();
            const float* nor = src.normals.data();
            const float* col = hasColors ? src.colors.data() : nullptr;
            const float* p0 = pos + std::size_t(v[0]) * 3;
            const float* p1 = pos + std::size_t(v[1]) * 3;
            const float* p2 = pos + std::size_t(v[2]) * 3;
            double extent = 0;
            for (int c = 0; c < 3; ++c)
                extent = std::max({extent, std::fabs(P(1, c) - P(0, c)), std::fabs(P(2, c) - P(0, c))});
            double chk[3];
            affine(p0, p1, p2, 3, UV(3, 0), UV(3, 1), chk);
            bool planar = true;
            for (int c = 0; c < 3; ++c) planar = planar && std::fabs(chk[c] - P(3, c)) <= 1e-3 * (1.0 + extent);
            if (!planar) {
                leave(
                    "a card that is not a flat parallelogram (its fourth corner is off the plane of the other three)");
                continue;
            }
            const int W = img->width, H = img->height;
            const int x0 = std::clamp(int(std::floor(umin * W + 1e-4)), 0, W),
                      x1 = std::clamp(int(std::ceil(umax * W - 1e-4)), 0, W);
            const int y0 = std::clamp(int(std::floor(vmin * H + 1e-4)), 0, H),
                      y1 = std::clamp(int(std::ceil(vmax * H - 1e-4)), 0, H);
            if (x1 <= x0 || y1 <= y0) {
                leave("a card smaller than one texel of its texture");
                continue;
            }
            CardCutParams cp = params;
            cp.strips = 1;
            if (strips) {
                const double aspect = double(y1 - y0) / double(x1 - x0);
                cp.strips = std::clamp(int(std::floor(aspect + 0.5)), 2, 8);
                cp.strips = std::max(1, std::min(cp.strips, budget / kCardCutMinBudget));
            }
            auto cut = cut_card(img->rgba.data(), W, H, cp, x0, y0, x1, y1);
            if (!cut.ok()) fail("invalid_argument", cut.error().message, cut.error().hint);
            if (cut->empty()) {
                leave("a card with no texel of alpha >= " + std::to_string(cp.alpha) +
                      "/255 (left as it is: nothing to cut to)");
                continue;
            }
            const std::uint32_t first = std::uint32_t(out.positions.size() / 3);
            for (std::size_t k = 0; k < cut->vertex_count(); ++k) {
                const double u = std::clamp(double(cut->positions[k * 2]) / W, umin, umax);
                const double w = std::clamp(double(cut->positions[k * 2 + 1]) / H, vmin, vmax);
                double r[4];
                affine(p0, p1, p2, 3, u, w, r);
                for (int c = 0; c < 3; ++c) out.positions.push_back(float(r[c]));
                affine(nor + std::size_t(v[0]) * 3, nor + std::size_t(v[1]) * 3, nor + std::size_t(v[2]) * 3, 3, u, w,
                       r);
                const double len = std::sqrt(r[0] * r[0] + r[1] * r[1] + r[2] * r[2]);
                for (int c = 0; c < 3; ++c) out.normals.push_back(float(len > 1e-9 ? r[c] / len : r[c]));
                out.uvs.push_back(float(u));
                out.uvs.push_back(float(w));
                if (col) {
                    affine(col + std::size_t(v[0]) * 4, col + std::size_t(v[1]) * 4, col + std::size_t(v[2]) * 4, 4, u,
                           w, r);
                    for (int c = 0; c < 4; ++c) out.colors.push_back(float(std::clamp(r[c], 0.0, 1.0)));
                }
            }
            // The quad's winding is kept: the polygon is counter-clockwise in the numbers of (u, v); a quad whose first triangle is
            // clockwise in them (det < 0) is drawn the other way round.
            const bool flip = det < 0;
            for (std::size_t k = 0; k + 2 < cut->indices.size(); k += 3) {
                out.indices.push_back(first + cut->indices[k]);
                out.indices.push_back(first + cut->indices[k + (flip ? 2 : 1)]);
                out.indices.push_back(first + cut->indices[k + (flip ? 1 : 2)]);
            }
            const double quadT = cut->quadAreaTexels, polyT = cut->areaTexels;
            quadTotal += quadT;
            cutTotal += polyT;
            ++cardsCut;
            cards.push_back(Json::object({{"submesh", si},
                                          {"material", mat.name},
                                          {"texture", mat.texture},
                                          {"texels", Json::array({x0, y0, x1, y1})},
                                          {"alphaMin", cp.alpha},
                                          {"strips", cp.strips},
                                          {"polygons", cut->polygons},
                                          {"vertices", cut->vertex_count()},
                                          {"triangles", cut->indices.size() / 3},
                                          {"quadTexels", round1(quadT)},
                                          {"polygonTexels", round1(polyT)},
                                          {"savedTexels", round1(quadT - polyT)}}));
        }
        if (notQuads > 0)
            skipped.push_back({si, mat.name,
                               std::to_string(notQuads) + " triangle group(s) that are not a quad (copied as they are)",
                               0});
        if (other > 0) skipped.push_back({si, mat.name, std::to_string(other) + " card(s): " + otherWhy, 0});
        nsm.count = std::uint32_t(out.indices.size()) - nsm.start;
        out.submeshes.push_back(nsm);
    }

    Json skippedJson = Json::array();
    for (const Skipped& s : skipped)
        skippedJson.push_back(Json::object(
            {{"submesh", s.submesh}, {"material", s.material}, {"reason", s.reason}, {"triangles", s.triangles}}));
    Json warnings = Json::array();
    for (const std::string& w : gltf->warnings) warnings.push_back(w);

    bool written = false;
    std::size_t trianglesAfter = out.indices.size() / 3;
    if (cardsCut > 0 && !dryRun) {
        auto data = build_mesh_data(out);
        if (!data.ok()) fail("invalid_argument", data.error().message, data.error().hint);
        auto saved = save_mesh_glb_at(*data, *norm);
        if (!saved.ok()) fail("invalid_argument", saved.error().message, saved.error().hint);
        written = true;
    }
    return Json::object({{"path", *norm},
                         {"kind", "glb"},
                         {"dryRun", dryRun},
                         {"written", written},
                         {"cardsCut", cardsCut},
                         {"cards", cards},
                         {"quadTexels", round1(quadTotal)},
                         {"polygonTexels", round1(cutTotal)},
                         {"savedTexels", round1(quadTotal - cutTotal)},
                         {"trianglesBefore", trianglesBefore},
                         {"trianglesAfter", trianglesAfter},
                         {"skipped", skippedJson},
                         {"warnings", warnings}});
}

}  // namespace

void register_foliage_cut_commands(Engine&, Engine::Impl& I) {
    I.commands.add({"foliage.cut_cards",
                    "Replace the quads of the foliage cards of a .glb by a mesh cut to the picture's alpha.",
                    "Rewrites the quads of the foliage cards of the .glb `path` as polygons of at most `budget` "
                    "vertices (4..256) that cover "
                    "every texel with alpha >= `alpha` (0..1), so no visible texel is lost. `strips` cuts a tall plant "
                    "in bands; `dryRun` "
                    "only reports; a *.model.json is not changed (it answers `cut: {budget, alpha}`). Reports the "
                    "texels saved per card and in "
                    "total. Example: foliage.cut_cards {\"path\":\"assets/models/fern.glb\",\"budget\":12}. Docs: "
                    "docs/BIG_WORLDS_TERRAIN.md, "
                    "\"Cards cut to the picture\"." FA_COMMAND_DETAILS
                    "A card is two triangles that share an edge and make a flat quad, whose material has a base color "
                    "texture, draws its alpha (alphaMode clip "
                    "or blend) and whose uvs are an axis-aligned rectangle inside 0..1. `alpha` omitted: the "
                    "material's alphaCutoff for clip, "
                    "0.05 for blend. The polygon has uvs = positions; the new vertices take position, normal and color "
                    "from the quad. `strips` "
                    "makes 2 to 8 bands (about one per card width of height, never fewer than 2, fewer when the budget "
                    "has no room), each with its own polygon and a share of the budget. Other triangles, other "
                    "materials and cards that do not fit (bent, rotated uvs, tiled, no visible texel) are copied as "
                    "they are and listed in "
                    "`skipped` with the reason. The file is rewritten in place (like model.import_clean: skins, "
                    "animations, morph targets and the node hierarchy are not kept, so "
                    "cut a static model); a .glb with embedded images is refused. savedTexels = the card's rectangle "
                    "in texels minus the "
                    "polygon's area. Result: {path, kind, dryRun, written, cardsCut, cards: [{submesh, material, "
                    "texture, texels, alphaMin, "
                    "strips, polygons, vertices, triangles, quadTexels, polygonTexels, savedTexels}], quadTexels, "
                    "polygonTexels, savedTexels, "
                    "trianglesBefore, trianglesAfter, skipped, warnings}. There is no backup: keep the source in "
                    "version control. A card with no "
                    "visible texel and a texture the project cannot read are left as they are.",
                    parse_schema(R"({"type":"object","required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"A .glb with foliage cards (rewritten in place), or a *.model.json (not changed)."},
               "budget":{"type":"integer","minimum":4,"maximum":256,"default":16,"description":"Most vertices of one card (4 = the quad)."},
               "alpha":{"type":"number","minimum":0,"maximum":1,"description":"A texel with alpha >= this is visible and stays inside the polygon. Omitted: the material's alphaCutoff (clip) or 0.05 (blend)."},
               "strips":{"type":"boolean","default":false,"description":"Cut a tall card in 2 to 8 bands (about one per card width of height), each with its own polygon."},
               "dryRun":{"type":"boolean","default":false,"description":"Only report the cards and the texels saved: nothing is written."}}})"),
                    false, "world"},
                   [&I](const Json& a) { return do_cut(I, a); });
    declare_command_capabilities(I.commands, {{"foliage.cut_cards", capability_sets::edits_project()}});
}

}  // namespace fa
