// foliage.pack_atlas (M111.3, docs/BIG_WORLDS_TERRAIN.md "Foliage atlas"): the leaf and grass textures of the Foliage species of a
// scene go into ONE atlas picture, so the meshes that used several textures draw with one material per mesh and level. The
// command reads the meshes, never a frame: the draw calls it reports are the (mesh, level, material) batches the foliage renderer
// makes (renderer_foliage.h: one bucket per mesh and LOD level, split by material in the mesh pipeline).
//
// A model that a `*.model.json` bakes is edited through its document (the material's `texture` becomes the atlas and its
// `textureRect` says which part) and baked again by `model.bake`; any other .glb is only reported. The rectangle packer of
// assets.pack_atlas lives in fa_tooling, which this module cannot include (authoring is below tooling), so a small shelf packer is
// here: the pages are tiny (a few leaf pictures) and the result only has to be deterministic.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <map>
#include <optional>
#include <set>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/components_world.h"
#include "fa/scene/gltf_mesh.h"

namespace fa {

namespace {

constexpr int kMinSide = 64;
constexpr int kMaxSide = 8192;
constexpr int kBlock = 4;  // pages are a whole number of 4x4 blocks (compressed textures need it)
constexpr double kUvSlack = 0.001;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    throw CommandError("invalid_argument", what + " (at " + pointer + ")", hint);
}

std::string lower(std::string s) {
    for (char& c : s)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return s;
}
bool ends_with_ci(const std::string& s, const std::string& suffix) {
    return s.size() >= suffix.size() && lower(s.substr(s.size() - suffix.size())) == lower(suffix);
}

// "<dir>/<name>.lod1.<ext>" for "<dir>/<name>.<ext>" (the file model.generate_lods writes), "" for any other path.
std::string lod1_of(const std::string& mesh) {
    const std::string l = lower(mesh);
    if (!l.ends_with(".glb") && !l.ends_with(".gltf")) return {};
    const std::size_t dot = mesh.rfind('.');
    return mesh.substr(0, dot) + ".lod1" + l.substr(dot);
}
bool is_gltf_path(const std::string& p) {
    const std::string l = lower(p);
    return l.ends_with(".glb") || l.ends_with(".gltf");
}

// What makes two materials one batch: the renderer sorts by the base picture and the state of the material.
std::string batch_key(const MeshMaterial& m, const std::string& texture) {
    std::string key = std::format("{}|{},{},{},{}|{},{}|{}|{}|{}", texture, m.color.r, m.color.g, m.color.b, m.color.a,
                                  m.metallic.value_or(-1), m.roughness.value_or(-1),
                                  int(m.doubleSided) * 4 + int(m.blend) * 2 + int(m.clip), m.alphaCutoff,
                                  m.emissive.r + m.emissive.g * 7 + m.emissive.b * 13);
    for (MeshMap map : kMeshMaps)
        if (map != MeshMap::BaseColor) key += "|" + mesh_map_path(m, map);
    return key;
}

// One material of one mesh file.
struct Use {
    MeshMaterial material;
    bool tiled = false;  // some uv of its triangles lies outside 0..1
};
struct MeshInfo {
    bool readable = false;
    std::string error;
    std::vector<Use> uses;
};

MeshInfo read_mesh(const std::string& path) {
    MeshInfo info;
    auto g = read_gltf_mesh(path);
    if (!g.ok()) {
        info.error = g.error().message;
        return info;
    }
    info.readable = true;
    std::vector<bool> tiled(g->materials.size(), false);
    std::vector<bool> used(g->materials.size(), false);
    bool plain = false;
    const MeshData& d = g->data;
    for (std::size_t s = 0; s < d.submeshes.size(); ++s) {
        const std::size_t mi = s < g->submeshMaterial.size() ? g->submeshMaterial[s] : SIZE_MAX;
        if (mi >= g->materials.size()) {
            plain = true;
            continue;
        }
        used[mi] = true;
        const MeshSubmesh& sm = d.submeshes[s];
        const std::size_t end = std::min<std::size_t>(d.indices.size(), std::size_t(sm.start) + sm.count);
        for (std::size_t i = sm.start; i < end; ++i) {
            const std::size_t v = d.indices[i];
            if (v * 2 + 1 >= d.uvs.size()) continue;
            for (int k = 0; k < 2; ++k) {
                const double t = d.uvs[v * 2 + std::size_t(k)];
                if (t < -kUvSlack || t > 1 + kUvSlack) tiled[mi] = true;
            }
        }
    }
    for (std::size_t i = 0; i < g->materials.size(); ++i)
        if (used[i]) info.uses.push_back({g->materials[i], bool(tiled[i])});
    if (plain) info.uses.push_back({MeshMaterial{}, false});
    return info;
}

// A leaf or grass picture: a material with cut-out or blended alpha, or named for one.
bool is_candidate(const MeshMaterial& m) {
    if (m.texture.empty()) return false;
    const std::string l = lower(m.texture) + " " + lower(m.name);
    return m.clip || m.blend || l.find("leaf") != std::string::npos || l.find("grass") != std::string::npos ||
           l.find("leaves") != std::string::npos;
}

// ---- the model documents that bake the meshes ----------------------------------------------------------------------------------

struct DocInfo {
    std::string path;  // project-relative
    Json json;
    std::string text;  // the file as it was (restored when the bake fails)
};

std::string doc_output(const Json& j, const std::string& rel) {
    if (j.is_object() && j.contains("output") && j["output"].is_object() && j["output"].contains("path") &&
        j["output"]["path"].is_string())
        return j["output"]["path"].get<std::string>();
    return rel.substr(0, rel.size() - std::string(".model.json").size()) + ".glb";
}

// Every model document of the project by the lower-case path of the .glb it bakes.
std::map<std::string, DocInfo> find_documents() {
    std::map<std::string, DocInfo> out;
    for (const std::string& rel : fs::list("", true, ".json")) {
        if (!ends_with_ci(rel, ".model.json") || rel.starts_with(".") || rel.starts_with("build/") ||
            rel.find("/.") != std::string::npos || rel.find("node_modules/") != std::string::npos)
            continue;
        auto text = fs::read_text(rel);
        if (!text.ok()) continue;
        auto j = parse_json(*text, rel);
        if (!j.ok() || !j->is_object()) continue;
        out[lower(doc_output(*j, rel))] = DocInfo{rel, *j, *text};
    }
    return out;
}

// Why the material `name` of document `d` cannot take part of an atlas, or "" when it can.
std::string document_refuses(const DocInfo& d, const std::string& name, const std::string& texture) {
    if (d.json.contains("texturing"))
        return "its document has a `texturing` section, which bakes its own picture (remove it or use the atlas as a "
               "texture of "
               "your own)";
    const Json* mats = d.json.contains("materials") ? &d.json["materials"] : nullptr;
    if (!mats || !mats->is_object() || !mats->contains(name) || !(*mats)[name].is_object())
        return "the document has no material '" + name + "' (the .glb's materials come from somewhere else)";
    const Json& m = (*mats)[name];
    if (!m.contains("texture") || !m["texture"].is_string())
        return "the texture of material '" + name + "' is not a plain path (a knob reference?)";
    if (m["texture"].get<std::string>() != texture)
        return "the document's material '" + name + "' names '" + m["texture"].get<std::string>() + "', not '" +
               texture + "'";
    if (m.contains("mapping") && !m["mapping"].is_string())
        return "the mapping of material '" + name +
               "' is not a plain string, so the command cannot tell that its uvs are used";
    if (m.contains("mapping") && m["mapping"].get<std::string>() != "uv")
        return "material '" + name + "' is mapped triplanar, so its uvs are not used";
    if (m.contains("textureRect")) return "material '" + name + "' already uses part of a picture (textureRect)";
    for (MeshMap map : kMeshMaps)
        if (map != MeshMap::BaseColor && m.contains(mesh_map_key(map)))
            return "material '" + name + "' has a `" + mesh_map_key(map) +
                   "`, which follows the same uvs and would not move into the atlas with the base colour";
    return {};
}

// ---- the packer --------------------------------------------------------------------------------------------------------------------

struct Cell {
    std::string texture;
    Image image;
    int x = 0, y = 0;  // the picture's own top-left inside the page
};

// Shelf packing, tallest first, in the smallest square power-of-two page up to maxSide. Returns the used size (a whole number of
// blocks) or {0, 0} when it does not fit.
std::pair<int, int> pack(std::vector<Cell>& cells, int pad, int maxSide) {
    std::vector<Cell*> order;
    for (Cell& c : cells) order.push_back(&c);
    std::sort(order.begin(), order.end(), [](const Cell* a, const Cell* b) {
        if (a->image.height != b->image.height) return a->image.height > b->image.height;
        if (a->image.width != b->image.width) return a->image.width > b->image.width;
        return a->texture < b->texture;
    });
    for (int side = kMinSide;; side = std::min(side * 2, maxSide)) {
        int x = 0, y = 0, rowH = 0, usedW = 0;
        bool fits = true;
        for (Cell* c : order) {
            const int w = c->image.width + 2 * pad, h = c->image.height + 2 * pad;
            if (w > side || h > side) {
                fits = false;
                break;
            }
            if (x + w > side) {
                y += rowH;
                x = 0;
                rowH = 0;
            }
            if (y + h > side) {
                fits = false;
                break;
            }
            c->x = x + pad;
            c->y = y + pad;
            x += w;
            rowH = std::max(rowH, h);
            usedW = std::max(usedW, x);
        }
        if (fits) {
            const int usedH = y + rowH;
            return {(usedW + kBlock - 1) / kBlock * kBlock, (usedH + kBlock - 1) / kBlock * kBlock};
        }
        if (side >= maxSide) return {0, 0};
    }
}

Image draw_page(const std::vector<Cell>& cells, int w, int h, int pad) {
    Image page;
    page.width = w;
    page.height = h;
    page.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 0);
    for (const Cell& c : cells)
        for (int py = -pad; py < c.image.height + pad; ++py)
            for (int px = -pad; px < c.image.width + pad;
                 ++px) {  // the edge pixels repeat in the margin (no bleeding of mips)
                const int sx = std::clamp(px, 0, c.image.width - 1), sy = std::clamp(py, 0, c.image.height - 1);
                const int dx = c.x + px, dy = c.y + py;
                if (dx < 0 || dy < 0 || dx >= w || dy >= h) continue;
                const std::uint8_t* s =
                    &c.image.rgba[(std::size_t(sy) * std::size_t(c.image.width) + std::size_t(sx)) * 4];
                std::uint8_t* d = &page.rgba[(std::size_t(dy) * std::size_t(w) + std::size_t(dx)) * 4];
                std::copy(s, s + 4, d);
            }
    return page;
}

double round6(double v) { return std::round(v * 1e6) / 1e6; }

std::string scene_stem(const std::string& scene) {
    if (scene.empty()) return "foliage";
    const std::size_t slash = scene.find_last_of('/');
    std::string name = slash == std::string::npos ? scene : scene.substr(slash + 1);
    const std::size_t dot = name.find('.');
    if (dot != std::string::npos && dot > 0) name = name.substr(0, dot);
    return name.empty() ? "foliage" : name;
}

// ---- the command -------------------------------------------------------------------------------------------------------------------

Json do_pack_atlas(Engine::Impl& I, const Json& a) {
    for (auto it = a.begin(); it != a.end(); ++it)
        if (it.key() != "out" && it.key() != "maxSize" && it.key() != "padding" && it.key() != "dryRun")
            bad("/" + it.key(), "'" + it.key() + "' is not a parameter of foliage.pack_atlas",
                did_you_mean(it.key(), std::vector<std::string>{"out", "maxSize", "padding", "dryRun"}));
    int maxSide = 2048, pad = 8;
    bool dryRun = false;
    if (a.contains("maxSize")) {
        if (!a["maxSize"].is_number_integer() || a["maxSize"].get<std::int64_t>() < kMinSide ||
            a["maxSize"].get<std::int64_t>() > kMaxSide)
            bad("/maxSize",
                "maxSize must be an integer from " + std::to_string(kMinSide) + " to " + std::to_string(kMaxSide),
                "2048 is what every phone samples, 4096 what desktops do.");
        maxSide = int(a["maxSize"].get<std::int64_t>());
    }
    if (a.contains("padding")) {
        if (!a["padding"].is_number_integer() || a["padding"].get<std::int64_t>() < 0 ||
            a["padding"].get<std::int64_t>() > 64)
            bad("/padding", "padding must be an integer from 0 to 64 pixels",
                "The edge pixels of each picture are repeated that far around it; 8 keeps the first 3 mip levels "
                "clean.");
        pad = int(a["padding"].get<std::int64_t>());
    }
    if (a.contains("dryRun")) {
        if (!a["dryRun"].is_boolean()) bad("/dryRun", "dryRun must be true or false", "Write true to only report.");
        dryRun = a["dryRun"].get<bool>();
    }
    std::string atlasPath = "assets/atlases/" + scene_stem(I.currentScene) + "_foliage.png";
    if (a.contains("out")) {
        if (!a["out"].is_string() || !ends_with_ci(a["out"].get<std::string>(), ".png"))
            bad("/out", "out must be a project-relative .png path",
                "For example \"assets/atlases/forest_foliage.png\".");
        atlasPath = a["out"].get<std::string>();
    }
    {
        auto r = fs::resolve_for_write(atlasPath, fs::WriteRoot::Project,
                                       caller_capabilities().has(Capability::WriteAnywhere));
        if (!r.ok())
            throw CommandError(
                "invalid_argument", "'" + atlasPath + "' (at /out) cannot be written: " + r.error().message,
                "Use a path inside the project, such as assets/atlases/forest_foliage.png. " + r.error().hint);
        atlasPath = fs::project_spelling(r.value());
    }

    // ---- the Foliage entities and their meshes
    struct Species {
        std::string id;
        std::vector<std::string> meshes;
    };
    std::vector<Species> species;
    I.world.each<Foliage>([&](Entity e, Foliage& f) { species.push_back({I.world.id_of(e), f.meshes}); });
    if (species.empty())
        throw CommandError(
            "not_found", "The scene has no Foliage entity.",
            "Make one first: foliage.scatter {\"entity\":\"grass\"} (the entity needs a Foliage component with "
            "`meshes` naming the .glb models of the species).");
    std::sort(species.begin(), species.end(), [](const Species& l, const Species& r) { return l.id < r.id; });

    std::map<std::string, MeshInfo> infos;  // by mesh path, the LOD level 1 files too
    std::set<std::string> models;           // the mesh paths of the species, glTF only
    for (const Species& s : species)
        for (const std::string& m : s.meshes) {
            if (!is_gltf_path(m)) continue;
            models.insert(m);
            if (!infos.contains(m)) infos[m] = read_mesh(m);
            const std::string lod = lod1_of(m);
            if (!lod.empty() && fs::exists(lod) && !infos.contains(lod)) infos[lod] = read_mesh(lod);
        }
    const std::map<std::string, DocInfo> documents = find_documents();

    // A leaf or grass picture that is not the atlas itself: a second run finds the materials pointing at the atlas (alpha clip)
    // and must not pack the page into a page.
    const std::string atlasLower = lower(atlasPath);
    auto candidate = [&](const MeshMaterial& m) { return is_candidate(m) && lower(m.texture) != atlasLower; };

    // ---- which pictures go in, which models change
    struct TextureInfo {
        bool tiled = false;
        std::set<std::string> tiledIn;
    };
    std::map<std::string, TextureInfo> textures;
    for (const std::string& m : models)
        for (const std::string& file : {m, lod1_of(m)}) {
            auto it = infos.find(file);
            if (file.empty() || it == infos.end()) continue;
            for (const Use& u : it->second.uses)
                if (candidate(u.material)) {
                    TextureInfo& t = textures[u.material.texture];
                    if (u.tiled) {
                        t.tiled = true;
                        t.tiledIn.insert(file);
                    }
                }
        }
    Json rejected = Json::array();
    std::map<std::string, Image> loaded;  // the pictures that can be packed (read, drawn once)
    for (const auto& [tex, t] : textures) {
        if (t.tiled) {
            std::string where;
            for (const std::string& f : t.tiledIn) where += (where.empty() ? "" : ", ") + f;
            rejected.push_back(Json::object({{"texture", tex},
                                             {"reason", "tiling: its uvs go outside 0..1 in " + where +
                                                            ", so it repeats and cannot share a page. Use a texture "
                                                            "drawn once over the leaf, or leave it out"}}));
            continue;
        }
        auto img = load_image(tex);
        if (!img.ok()) {
            rejected.push_back(Json::object({{"texture", tex}, {"reason", "cannot be read: " + img.error().message}}));
            continue;
        }
        loaded.emplace(tex, std::move(*img));
    }

    // ---- the models: edited through their document, or only reported
    struct Plan {
        std::string model;
        const DocInfo* doc = nullptr;
        Json edited;                         // the document with the new materials
        std::vector<std::string> materials;  // the document materials that change
        std::set<std::string> textures;      // the pictures of those materials
        std::string reason;                  // why it is only reported
    };
    std::map<std::string, Json> unit;  // texture -> [x, y, w, h] in 0..1 (filled once the page is packed)
    // The plan of one model. `unit` is empty on the first pass, which only finds the pictures an edited model uses.
    auto make_plan = [&](const std::string& m) -> std::optional<Plan> {
        Plan p;
        p.model = m;
        const MeshInfo& info = infos[m];
        std::set<std::string>
            wanted;  // the candidate materials of the model (and of its LOD 1) that can go in the atlas
        std::vector<std::pair<std::string, std::string>> perMaterial;
        for (const std::string& file : {m, lod1_of(m)}) {
            auto it = infos.find(file);
            if (file.empty() || it == infos.end()) continue;
            for (const Use& u : it->second.uses)
                if (candidate(u.material) && loaded.contains(u.material.texture) &&
                    wanted.insert(u.material.name + "\n" + u.material.texture).second)
                    perMaterial.emplace_back(u.material.name, u.material.texture);
        }
        if (!info.readable) {
            p.reason = "the model cannot be read: " + info.error;
        } else if (perMaterial.empty()) {
            return std::nullopt;  // nothing of this model goes into the atlas
        } else if (auto d = documents.find(lower(m)); d == documents.end()) {
            p.reason = "an imported model with no *.model.json: its uvs and materials are in the .glb, so it is only "
                       "reported. "
                       "Re-make it as a model document, or set the atlas and the uvs in your modeling tool";
        } else {
            p.doc = &d->second;
            p.edited = d->second.json;
            for (const auto& [name, tex] : perMaterial) {
                const std::string why = document_refuses(*p.doc, name, tex);
                if (!why.empty()) {
                    p.reason = why;
                    break;
                }
                Json& mat = p.edited["materials"][name];
                mat["texture"] = atlasPath;
                if (auto u = unit.find(tex); u != unit.end()) mat["textureRect"] = u->second;
                p.materials.push_back(name);
                p.textures.insert(tex);
            }
            if (!p.reason.empty()) p.doc = nullptr;
        }
        return p;
    };
    // Only the pictures of the models that are edited go into the page: a picture that only a model that is merely reported
    // uses would take room and change nothing.
    std::set<std::string> editedTextures;
    for (const std::string& m : models)
        if (auto p = make_plan(m); p && p->doc) editedTextures.insert(p->textures.begin(), p->textures.end());
    std::vector<Cell> cells;
    for (auto& [tex, img] : loaded)
        if (editedTextures.contains(tex)) cells.push_back({tex, std::move(img), 0, 0});
    std::pair<int, int> size{0, 0};
    if (!cells.empty()) {
        size = pack(cells, pad, maxSide);
        if (size.first == 0) {
            long area = 0;
            for (const Cell& c : cells) area += long(c.image.width + 2 * pad) * long(c.image.height + 2 * pad);
            throw CommandError(
                "failed",
                std::format("The {} leaf and grass pictures need about {} pixels and do not fit one {}x{} page.",
                            cells.size(), area, maxSide, maxSide),
                "Raise maxSize (up to 8192; 4096 is fine on desktop), lower padding, or scale the pictures down.");
        }
    }
    std::map<std::string, Json> rects;  // texture -> [x, y, w, h] in pixels
    for (const Cell& c : cells) {
        rects[c.texture] = Json::array({c.x, c.y, c.image.width, c.image.height});
        unit[c.texture] =
            Json::array({round6(double(c.x) / size.first), round6(double(c.y) / size.second),
                         round6(double(c.image.width) / size.first), round6(double(c.image.height) / size.second)});
    }

    std::vector<Plan> plans;
    std::set<std::string> editedModels;
    for (const std::string& m : models) {
        auto made = make_plan(m);
        if (!made) continue;
        Plan p = std::move(*made);
        if (p.doc) editedModels.insert(m);
        plans.push_back(std::move(p));
    }

    // ---- the draw calls: the (mesh, level, material) batches of every species, before and after
    auto count = [&](bool after) {
        long total = 0;
        for (const Species& s : species)
            for (const std::string& m : s.meshes) {
                const bool changes = after && editedModels.contains(m);
                for (const std::string& file : {m, lod1_of(m)}) {
                    if (file.empty()) {
                        if (file == m) ++total;  // a primitive: one batch
                        continue;
                    }
                    auto it = infos.find(file);
                    if (it == infos.end() || !it->second.readable) {
                        if (file == m) ++total;  // unreadable: counted as one batch, it draws something or nothing
                        continue;
                    }
                    std::set<std::string> keys;
                    for (const Use& u : it->second.uses) {
                        const bool inAtlas = changes && candidate(u.material) && rects.contains(u.material.texture);
                        keys.insert(batch_key(u.material, inAtlas ? atlasPath : u.material.texture));
                    }
                    total += long(std::max<std::size_t>(keys.size(), 1));
                }
            }
        return total;
    };
    const long before = count(false), after = count(true);

    // ---- write
    bool written = false;
    Json modelsJson = Json::array();
    if (!dryRun && !cells.empty() && !editedModels.empty()) {
        const Image page = draw_page(cells, size.first, size.second, pad);
        const std::vector<std::uint8_t> png = encode_png(page);
        if (auto w = fs::write_bytes(atlasPath, png.data(), png.size()); !w.ok())
            throw CommandError("write_failed", atlasPath + ": " + w.error().message,
                               w.error().hint.empty()
                                   ? "Check that the folder is writable and the file is not open elsewhere."
                                   : w.error().hint);
        written = true;
        for (const Plan& p : plans) {
            if (!p.doc) continue;
            const std::string text = p.edited.dump(2) + "\n";
            if (auto w = fs::write_text(p.doc->path, text); !w.ok())
                throw CommandError("write_failed", p.doc->path + ": " + w.error().message,
                                   "Check that the file is not open elsewhere. The atlas '" + atlasPath +
                                       "' was written; run the command again once the document can be written.");
            CommandResult r = I.commands.call("model.bake", Json::object({{"path", p.doc->path}}));
            if (!r.ok) {
                (void)fs::write_text(p.doc->path, p.doc->text);  // the document as it was: never a half-applied model
                throw CommandError(
                    "failed",
                    "model.bake of '" + p.doc->path + "' failed after the atlas was set: " +
                        r.error.value("message", std::string("see the command's error")) +
                        " (the document was put back as it was)",
                    r.error.value("hint", std::string("Fix the document and run foliage.pack_atlas again.")));
            }
        }
    }
    for (const Plan& p : plans) {
        Json j = Json::object({{"model", p.model}});
        if (p.doc) {
            j["action"] = dryRun ? "would_edit" : "edited";
            j["document"] = p.doc->path;
            j["materials"] = Json(p.materials);
        } else {
            j["action"] = "report_only";
            j["reason"] = p.reason;
        }
        modelsJson.push_back(j);
    }

    Json entries = Json::array();
    for (const Cell& c : cells) entries.push_back(Json::object({{"texture", c.texture}, {"rect", rects[c.texture]}}));
    Json result = Json::object({{"atlas", atlasPath},
                                {"size", Json::array({size.first, size.second})},
                                {"entries", entries},
                                {"rejected", rejected},
                                {"models", modelsJson},
                                {"drawCallsBefore", before},
                                {"drawCallsAfter", after},
                                {"saved", before - after},
                                {"dryRun", dryRun},
                                {"written", written}});
    if (cells.empty())
        result["note"] =
            "No leaf or grass texture to pack: the meshes of the species have no texture with alpha clip or blend, "
            "or named leaf or grass, or every one repeats (see `rejected`).";
    else if (editedModels.empty())
        result["note"] = "No model could take the atlas (see `models`): nothing was written.";
    return result;
}

}  // namespace

void register_foliage_atlas_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"foliage.pack_atlas",
         "Pack the leaf and grass textures of the scene's Foliage species into one atlas and report the draw calls "
         "saved.",
         "Reads every Foliage entity of the scene (its `meshes` and their LOD 1 files, materials and base textures) "
         "and packs the "
         "textures with alpha clip or blend, or `leaf`/`grass` in the name, into ONE picture, "
         "`assets/atlases/<scene>_foliage.png`, "
         "with `padding` pixels of edge repeated around each against mip bleeding. A texture that repeats is refused "
         "and named in "
         "`rejected`. A model baked from a `*.model.json` is edited (material `texture` and `textureRect`) and baked "
         "again; an "
         "imported .glb is only reported. Draw calls are counted from the meshes (mesh, LOD level, material batches), "
         "not from a "
         "frame. `dryRun` writes nothing. Result: {atlas, size, entries: [{texture, rect}], rejected, models, "
         "drawCallsBefore, "
         "drawCallsAfter, saved, dryRun, written, note?}. Details: docs/BIG_WORLDS_TERRAIN.md, \"Foliage atlas\". "
         "Example: "
         "foliage.pack_atlas {\"dryRun\":true}",
         parse_schema(R"({"type":"object","properties":{
               "out":{"type":"string","x-fa-path":"write","description":"Project-relative .png to write. Default assets/atlases/<scene file name>_foliage.png. Replaced if it exists."},
               "maxSize":{"type":"integer","minimum":64,"maximum":8192,"default":2048,"description":"Largest side of the atlas page in pixels (2048 is what every phone samples, 4096 what desktops do). Pictures that do not fit are an error."},
               "padding":{"type":"integer","minimum":0,"maximum":64,"default":8,"description":"Pixels of each picture's own edge repeated around it, against mipmap bleeding. 8 keeps the first three mip levels clean."},
               "dryRun":{"type":"boolean","default":false,"description":"Only report the entries, the models that would change and the draw calls: no atlas, document or model is written."}}})"),
         false, "world",
         "A model with a document: its `materials.<name>.texture` becomes the atlas and `textureRect` ([x, y, w, h] as "
         "fractions of "
         "the picture) the part it uses; model.bake maps the uvs into it, in the .glb and its LOD files. Writes the "
         "atlas PNG, the model documents (`materials.<name>.texture` and `textureRect`) and, through model.bake, "
         "their .glb and LOD files. A document whose bake fails is put back as it was and the command stops with the "
         "error "
         "(documents done before it stay done). A model with its own `texturing` section, a triplanar material, a "
         "texture given "
         "by a knob, or a .glb with no document is not changed. Edits no scene field: Foliage.meshes keep their paths, "
         "the renderer "
         "reloads the changed files. Run `dryRun` first."},
        [&I](const Json& a) { return do_pack_atlas(I, a); });
    declare_command_capabilities(I.commands, {{"foliage.pack_atlas", capability_sets::edits_project()}});
}

}  // namespace fa
