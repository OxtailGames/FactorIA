// The project side of a model document's `texturing` section: layer pictures, the image document they are composed in, the material. See
// model_texture_bake.h and docs/MODELING.md, "Texturing".
#include "model_texture_bake.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/jobs.h"
#include "fa/core/strings.h"
#include "fa/scene/model_texture.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/material_graph_eval.h"
#include "fa/tooling/project_fs.h"
#include "model_paint_bake.h"
#include "util.h"

namespace fa::model_texture_detail {

namespace {

namespace stdfs = std::filesystem;
using assets_detail::fail;
using assets_detail::project_file;

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

bool write_png_if_changed(const std::string& projectDir, const std::string& rel, const Image& image) {
    const std::vector<std::uint8_t> png = encode_png(image);
    const std::string_view bytes(reinterpret_cast<const char*>(png.data()), png.size());
    const stdfs::path file = assets_detail::project_write_file(projectDir, rel);
    if (auto old = tooling_detail::read_file(file); old && *old == bytes) return false;
    std::string err;
    if (!tooling_detail::write_file(file, bytes, &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    return true;
}

// The layers the bake owns, bottom first, with the picture each shows.
struct Reserved {
    std::string name;
    std::string file;
    const char* blend;
    bool visible;
    float opacity;
};

std::string layer_name(const Json& layer) {
    const auto it = layer.is_object() ? layer.find("name") : layer.end();
    return it != layer.end() && it->is_string() ? it->get<std::string>() : std::string();
}

Json layer_json(const Reserved& r) {
    Json l = Json::object({{"kind", "pixels"}, {"name", r.name}, {"source", r.file}});
    if (std::string(r.blend) != "normal") l["blend"] = r.blend;
    if (!r.visible) l["visible"] = false;
    if (r.opacity != 1.0f) l["opacity"] = r.opacity;
    return l;
}

bool is_reserved_name(const std::string& name) {
    return name == kLayerBase || name == kLayerDecals || name == kLayerWear || name == kLayerOcclusion ||
           name == kLayerUv || starts_with(name, kLayerFill);
}

// A layer people made: has it anything drawn on it? (A blank paint layer, the one the first bake adds, has not.)
bool layer_has_content(const std::string& projectDir, const Json& layer, const ImportLimits& limits) {
    const std::string kind = layer.is_object() ? layer.value("kind", std::string()) : std::string();
    if (kind == "pixels" || kind == "provider") {
        if (!layer.contains("source") || !layer["source"].is_string()) return false;
        auto img = load_image(project_file(projectDir, layer["source"].get<std::string>()).string(), limits);
        if (!img.ok()) return true;  // cannot tell: assume it matters
        for (std::size_t i = 3; i < img->rgba.size(); i += 4)
            if (img->rgba[i] != 0) return true;
        return false;
    }
    return true;
}

// The uv of every triangle corner, in triangle order: splitting vertices (vertexColors "flat") does not change it, moving a chart does.
std::string layout_fingerprint(const MeshData& mesh) {
    std::string bytes;
    bytes.reserve(mesh.indices.size() * 8);
    for (std::uint32_t index : mesh.indices) {
        for (std::size_t k = 0; k < 2; ++k) {
            const std::size_t at = std::size_t(index) * 2 + k;
            const std::int32_t q = at < mesh.uvs.size() ? std::int32_t(std::lround(mesh.uvs[at] * 4096.0f)) : 0;
            bytes.append(reinterpret_cast<const char*>(&q), sizeof q);
        }
    }
    return sha256_hex(bytes).substr(0, 16);
}

// The picture of what the wear entries paint on `channel`. No painted layer's picture can have this name.
std::string wear_file(const std::string& stem, PaintChannel channel) {
    return stem + ".wear_" + paint_channel_name(channel) + ".png";
}
std::string mask_file(const std::string& stem, std::size_t index) {
    return stem + ".mask_" + std::to_string(index + 1) + ".png";
}
std::string fill_file(const std::string& stem, std::size_t index, const std::string& channel) {
    return stem + ".fill_" + std::to_string(index + 1) + "_" + channel + ".png";
}
bool fills(const ModelTexturing& t, PaintChannel channel) {
    for (const ModelFillSpec& f : t.fills)
        if (std::find(f.channels.begin(), f.channels.end(), paint_channel_name(channel)) != f.channels.end())
            return true;
    return false;
}
// The wear entries paint `channel`.
bool drives(const ModelTexturing& t, PaintChannel channel) {
    for (const ModelWearSpec& w : t.wear)
        if ((channel == PaintChannel::Roughness && w.roughness) || (channel == PaintChannel::Metal && w.metal) ||
            (channel == PaintChannel::Height && w.height))
            return true;
    return false;
}
// What the bake paints on a channel other than the base colour, bottom first: the fills that list it, then the wear.
std::vector<Reserved> channel_layers(const ModelTexturing& t, const std::string& stem, PaintChannel channel) {
    std::vector<Reserved> out;
    const std::string name = paint_channel_name(channel);
    for (std::size_t i = 0; i < t.fills.size(); ++i) {
        const ModelFillSpec& f = t.fills[i];
        if (std::find(f.channels.begin(), f.channels.end(), name) != f.channels.end())
            out.push_back({kLayerFill + f.name, fill_file(stem, i, name), "normal", true, 1.0f});
    }
    if (drives(t, channel)) out.push_back({kLayerWear, wear_file(stem, channel), "normal", true, 1.0f});
    return out;
}
bool all_there(const std::string& projectDir, const std::vector<Reserved>& layers);

// `layers` with the bake's own layers (`bakes` says which names are) brought to `wanted`, bottom first: those not wanted
// are taken off, those there keep their place and settings and show the new picture, the missing ones go above the
// nearest wanted one below them (else at the bottom), and the fills follow the order of `wanted` among their places.
// `dropRepeats`: only the first layer of a name stays.
Json arrange_layers(const Json& layers, const std::vector<Reserved>& wanted,
                    const std::function<bool(const std::string&)>& bakes, bool dropRepeats) {
    const auto rank = [&wanted](const std::string& name) {
        std::size_t k = 0;
        while (k < wanted.size() && wanted[k].name != name) ++k;
        return k;
    };
    std::vector<Json> out;
    std::set<std::string> seen;
    for (const Json& l : layers) {
        const std::string name = layer_name(l);
        if (bakes(name) && (rank(name) == wanted.size() || (!seen.insert(name).second && dropRepeats))) continue;
        out.push_back(l);
    }
    const auto find_layer = [&out](const std::string& name) {
        std::size_t i = 0;
        while (i < out.size() && layer_name(out[i]) != name) ++i;
        return i;
    };
    for (std::size_t k = 0; k < wanted.size(); ++k) {
        if (const std::size_t at = find_layer(wanted[k].name); at < out.size()) {
            out[at]["source"] = wanted[k].file;
            continue;
        }
        std::size_t pos = 0;
        for (std::size_t j = k; j-- > 0;)
            if (const std::size_t p = find_layer(wanted[j].name); p < out.size()) {
                pos = p + 1;
                break;
            }
        out.insert(out.begin() + std::ptrdiff_t(pos), layer_json(wanted[k]));
    }
    std::vector<std::size_t> places;
    std::vector<Json> fillLayers;
    for (std::size_t i = 0; i < out.size(); ++i)
        if (starts_with(layer_name(out[i]), kLayerFill)) {
            places.push_back(i);
            fillLayers.push_back(out[i]);
        }
    std::stable_sort(fillLayers.begin(), fillLayers.end(),
                     [&rank](const Json& a, const Json& b) { return rank(layer_name(a)) < rank(layer_name(b)); });
    for (std::size_t i = 0; i < places.size(); ++i) out[places[i]] = fillLayers[i];
    Json result = Json::array();
    for (Json& l : out) result.push_back(std::move(l));
    return result;
}

// A mask the bake attached: a pixels mask showing one of this model's mask pictures.
bool is_model_mask(const Json& mask, const std::string& stem) {
    if (!mask.is_object()) return false;
    const auto source = mask.find("source");
    if (source == mask.end() || !source->is_string()) return false;
    const std::string s = source->get<std::string>(), head = stem + ".mask_";
    if (!starts_with(s, head) || !ends_with(s, ".png") || s.size() <= head.size() + 4) return false;
    return s.find_first_not_of("0123456789", head.size()) == s.size() - 4;
}
bool has_file(const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    return stdfs::is_regular_file(project_file(projectDir, rel), ec);
}

bool all_there(const std::string& projectDir, const std::vector<Reserved>& layers) {
    return std::all_of(layers.begin(), layers.end(),
                       [&projectDir](const Reserved& r) { return has_file(projectDir, r.file); });
}

// Who paints a channel, for the messages about its document: {what paints it, what to take out}.
std::pair<std::string, std::string> channel_painter(const ModelTexturing& t, PaintChannel channel) {
    const std::string name = paint_channel_name(channel);
    if (drives(t, channel)) return {"texturing.wear", ", or take `" + name + "` out of the wear entries"};
    return {"texturing.fills", ", or take \"" + name + "\" out of the channels of the fills"};
}
const char* channel_painters(const ModelTexturing& t, PaintChannel channel) {
    return fills(t, channel) ? "model.paint.*, texturing.fills, texturing.wear" : "model.paint.*, texturing.wear";
}

// Puts each layer mask on the layer of that name of an image document and takes off the ones no longer wanted; the other
// masks of a layer, and its pixels, are left as they are.
void set_layer_masks(const std::string& projectDir, Json& document, const ModelTexturing& t, const std::string& stem) {
    const auto layers = document.find("layers");
    if (layers == document.end() || !layers->is_array()) return;
    for (Json& layer : *layers) {
        if (!layer.is_object() || starts_with(layer_name(layer), "model:")) continue;
        std::vector<std::string> wanted;
        for (std::size_t i = 0; i < t.layerMasks.size(); ++i)
            if (t.layerMasks[i].layer == layer_name(layer) && has_file(projectDir, mask_file(stem, i)))
                wanted.push_back(mask_file(stem, i));
        const auto old = layer.find("masks");
        if (old != layer.end() && !old->is_array()) continue;  // the document's own error
        Json masks = Json::array();
        bool removed = false;
        if (old != layer.end())
            for (const Json& m : *old) {
                if (is_model_mask(m, stem)) {
                    const auto at = std::find(wanted.begin(), wanted.end(), m["source"].get<std::string>());
                    if (at == wanted.end()) {
                        removed = true;
                        continue;
                    }
                    wanted.erase(at);
                }
                masks.push_back(m);
            }
        for (const std::string& file : wanted) masks.push_back(Json::object({{"type", "pixels"}, {"source", file}}));
        if (!masks.empty())
            layer["masks"] = masks;
        else if (removed)
            layer.erase("masks");
    }
}

Result<Json> read_document_json(const std::string& projectDir, const std::string& rel) {
    const auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) return make_error("Cannot read '" + rel + "'.", "Check the file.");
    auto json = parse_json(*text, rel);
    if (!json.ok() || !json->is_object())
        return make_error(rel + ": " + (json.ok() ? std::string("not an object") : json.error().message),
                          "Fix the JSON, or delete the file: what was painted in it is lost with it.");
    return std::move(*json);
}

Result<void> save_document(const std::string& projectDir, const std::string& rel, const Json& json) {
    auto saved = save_image_document(projectDir, rel, json, true);
    if (!saved.ok()) return make_error(rel + ": " + saved.error().message, saved.error().hint);
    return {};
}

std::string text_of(const Json& object, const char* key) {
    const auto it = object.is_object() ? object.find(key) : object.end();
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool anything_there(const std::string& projectDir, const std::string& rel) {
    auto path = resolve_project_path(projectDir, rel);
    std::error_code ec;
    return path.ok() && stdfs::exists(*path, ec);
}

// the files the last bake that wrote `output` recorded with it
std::set<std::string> recorded_extras(const std::string& output) {
    std::set<std::string> out;
    const Json entry = assets::entry(output);
    const Json prov = entry.is_object() ? entry.value("provenance", Json()) : Json();
    const Json list = prov.is_object() ? prov.value("extras", Json()) : Json();
    if (list.is_array())
        for (const Json& e : list)
            if (e.is_string()) out.insert(e.get<std::string>());
    return out;
}

// Every picture an image document names, at any depth, but those of the model's own layers and masks: the bake rewrites or
// takes off those.
void user_sources(const Json& value, const std::string& stem, bool top, std::set<std::string>& out) {
    if (value.is_array()) {
        for (const Json& v : value) user_sources(v, stem, top, out);
        return;
    }
    if (!value.is_object() || (top && is_reserved_name(text_of(value, "name"))) || is_model_mask(value, stem)) return;
    for (const auto& [key, v] : value.items()) {
        if (key == "source" && v.is_string())
            out.insert(v.get<std::string>());
        else if (v.is_structured())
            user_sources(v, stem, false, out);
    }
}

// An image document the bake is about to change can be read, is well formed and finds the user's own pictures.
Result<void> check_document_readable(const std::string& projectDir, const std::string& rel, const std::string& stem) {
    auto json = read_document_json(projectDir, rel);
    if (!json.ok()) return json.error();
    if (!json->contains("layers") || !(*json)["layers"].is_array())
        return make_error(rel + ": the document is not an image document with a `layers` list. Nothing was written.",
                          "Fix it, or delete the file: what was painted in it is lost with it.");
    if (auto parsed = parse_image_document(*json, rel, ""); !parsed.ok())
        return make_error(rel + ": " + parsed.error().message + " Nothing was written.", parsed.error().hint);
    std::set<std::string> sources;
    user_sources((*json)["layers"], stem, true, sources);
    for (const std::string& source : sources)
        if (!starts_with(source, stem + ".") && !has_file(projectDir, source))
            return make_error(rel + ": a layer of yours names '" + source +
                                  "', which is not in the project. Nothing was written.",
                              "Put the file back, or take it out of the document.");
    return {};
}

// Brings a channel's document up to the texturing section: its fill and "model: wear" layers (made with the document when
// a fill or a wear entry paints the channel and there is none, taken off when nothing does) and the layer masks. The base
// colour's document only gets the masks here.
Result<void> update_channel(const std::string& projectDir, const ModelDoc& doc, const std::string& output,
                            PaintChannel channel, int size) {
    const ModelTexturing& t = *doc.texturing;
    const std::string stem = output_stem(output);
    const std::string rel = model_paint_detail::channel_document(doc, output, channel);
    const bool base = channel == PaintChannel::Base;
    // (no picture: a bake that keeps the last one's layers, after the entry was added; the next full bake makes it)
    const std::vector<Reserved> mine = base ? std::vector<Reserved>() : channel_layers(t, stem, channel);
    const bool driven = !mine.empty();
    const bool wanted = driven && all_there(projectDir, mine);
    Json json, before;
    if (base || model_paint_detail::is_paint_document(projectDir, rel, channel)) {
        auto read = read_document_json(projectDir, rel);
        if (!read.ok()) return read.error();
        json = std::move(*read);
        before = json;
    } else if (wanted) {
        const auto [painter, otherwise] = channel_painter(t, channel);
        json = model_paint_detail::new_channel_document(projectDir, rel, channel, output, size,
                                                        painter + " paints " + paint_channel_name(channel) +
                                                            ", so the bake would write",
                                                        otherwise, channel_painters(t, channel));
    } else {
        return {};
    }
    const auto layers = json.find("layers");
    if (layers == json.end() || !layers->is_array())
        return make_error(rel + ": not an image document with a `layers` list.",
                          "Delete the file: the next model bake writes a new one.");
    if (!base && wanted == driven) {  // (new ones at the bottom: what is painted by hand goes over them)
        Json arranged = arrange_layers(
            *layers, mine, [](const std::string& name) { return name == kLayerWear || starts_with(name, kLayerFill); },
            true);
        json["layers"] = std::move(arranged);
    }
    set_layer_masks(projectDir, json, t, stem);
    return json == before ? Result<void>{} : save_document(projectDir, rel, json);
}

// The output of the graph each channel of a fill is painted from.
constexpr std::pair<const char*, const char*> kFillOutputs[] = {
    {"base", "albedo"}, {"roughness", "roughness"}, {"metal", "metallic"}, {"emission", "emission"}};

Result<std::vector<GraphEvaluator>> load_fills(const std::string& projectDir, const ModelTexturing& t,
                                               const GraphEvaluator::ImageSource& images,
                                               std::vector<std::string>& warnings) {
    std::vector<GraphEvaluator> out;
    for (std::size_t i = 0; i < t.fills.size(); ++i) {
        const ModelFillSpec& f = t.fills[i];
        const std::string where = std::format("/texturing/fills/{} (\"{}\")", i, f.name);
        auto graph = GraphEvaluator::load(projectDir, f.material, f.params, images);
        if (!graph.ok()) return make_error(where + ": " + graph.error().message, graph.error().hint);
        for (const auto& [channel, output] : kFillOutputs) {
            const bool listed = std::find(f.channels.begin(), f.channels.end(), channel) != f.channels.end();
            if (listed && !graph->sets(output))
                return make_error(std::format("{} paints \"{}\", and the graph of {} does not set \"{}\" on its "
                                              "output node.",
                                              where, channel, f.material, output),
                                  std::format("Link or set \"{}\" on the node \"output\", or take \"{}\" out of the "
                                              "fill's channels.",
                                              output, channel));
            if (!listed && graph->sets(output))
                warnings.push_back(std::format("fill \"{}\": the graph sets {}, which the fill does not paint (add "
                                               "\"{}\" to its channels to paint it).",
                                               f.name, output, channel));
        }
        for (const std::string& ignored : graph->ignored())
            warnings.push_back(
                std::format("fill \"{}\": the graph sets {}, which a fill does not paint.", f.name, ignored));
        out.push_back(std::move(*graph));
    }
    return out;
}

std::uint8_t byte_of(float v) { return std::uint8_t(std::clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f); }

// The pictures of one fill, one per channel: the graph at every texel `coverage` reaches, with the coverage times the
// graph's alpha as alpha. The uv is the atlas's; position and normal are the model's own.
Result<std::vector<Image>> paint_fill(const MeshData& mesh, const ModelTexelMap& map,
                                      const std::vector<std::uint8_t>& coverage, const GraphEvaluator& graph,
                                      const ModelFillSpec& f, std::vector<std::string>& warnings) {
    const std::size_t total = map.triangle.size();
    Image blank;
    blank.width = blank.height = map.size;
    blank.rgba.assign(total * 4, 0);
    std::vector<Image> out(f.channels.size(), blank);
    const bool colored = mesh.colors.size() == mesh.vertex_count() * 4;
    std::vector<std::atomic<bool>> cut(f.channels.size());  // the channel had a value a picture cannot hold
    auto done = jobs::parallel_for("model.fill", total, 4096, [&](const jobs::Chunk& chunk) {
        for (std::size_t i = chunk.begin; i < chunk.end; ++i) {
            const std::uint8_t covers = coverage[i];
            if (!covers || !map.has(i)) continue;
            const std::size_t t = std::size_t(map.triangle[i]);
            const std::array<float, 3> w = {1.0f - map.b1[i] - map.b2[i], map.b1[i], map.b2[i]};
            GraphPoint point;
            point.position = map.point(i);
            point.normal = map.normal(i);
            Vec4 color{0, 0, 0, 0};
            for (std::size_t k = 0; k < 3; ++k) {
                const std::size_t v = mesh.indices[t * 3 + k];
                point.uv.x += mesh.uvs[v * 2] * w[k];
                point.uv.y += mesh.uvs[v * 2 + 1] * w[k];
                if (colored)
                    color = color + Vec4{mesh.colors[v * 4], mesh.colors[v * 4 + 1], mesh.colors[v * 4 + 2],
                                         mesh.colors[v * 4 + 3]} *
                                        w[k];
            }
            if (colored) point.vertexColor = color;
            const GraphSample s = graph.sample(point);
            const std::uint8_t alpha = byte_of(float(covers) / 255.0f * std::clamp(s.alpha, 0.0f, 1.0f));
            if (!alpha) continue;
            for (std::size_t c = 0; c < f.channels.size(); ++c) {
                Vec3 value = s.albedo;
                if (f.channels[c] == "roughness")
                    value = Vec3{s.roughness, s.roughness, s.roughness};
                else if (f.channels[c] == "metal")
                    value = Vec3{s.metallic, s.metallic, s.metallic};
                else if (f.channels[c] == "emission")
                    value = s.emission;
                if (std::max({value.x, value.y, value.z}) > 1.002f) cut[c].store(true, std::memory_order_relaxed);
                std::uint8_t* const to = out[c].rgba.data() + i * 4;
                to[0] = byte_of(value.x);
                to[1] = byte_of(value.y);
                to[2] = byte_of(value.z);
                to[3] = alpha;
            }
        }
    });
    if (!done.ok()) return done.error();
    for (std::size_t c = 0; c < f.channels.size(); ++c)
        if (cut[c].load(std::memory_order_relaxed))
            warnings.push_back(
                std::format("fill \"{}\": the graph gives {} values over 1, and a picture holds 0 to 1, so "
                            "they were cut to 1.",
                            f.name, f.channels[c]));
    return out;
}

}  // namespace

bool user_painted(const std::string& projectDir, const std::string& document) {
    auto json = read_document_json(projectDir, document);
    if (!json.ok()) return true;
    const auto layers = json->find("layers");
    if (layers == json->end() || !layers->is_array()) return true;
    const ImportLimits limits = assets_detail::project_import_limits(projectDir);
    bool models = false;
    for (const Json& l : *layers) models = models || starts_with(layer_name(l), "model:");
    if (!models) return true;
    for (const Json& l : *layers)
        if (!starts_with(layer_name(l), "model:") && layer_has_content(projectDir, l, limits)) return true;
    return false;
}

std::string output_stem(const std::string& output) {
    return output.size() > 4 && to_lower(output.substr(output.size() - 4)) == ".glb"
               ? output.substr(0, output.size() - 4)
               : output;
}

std::string document_path(const ModelDoc& doc, const std::string& output) {
    if (doc.texturing && !doc.texturing->document.empty()) {
        auto norm = fs::normalize_checked(doc.texturing->document);
        return norm.ok() && !norm->empty() ? *norm : doc.texturing->document;
    }
    return output_stem(output) + ".texture" + kImageDocSuffix;
}

std::vector<std::string> layer_files(const ModelDoc& doc, const std::string& output) {
    std::vector<std::string> out;
    if (!doc.texturing) return out;
    const ModelTexturing& t = *doc.texturing;
    const std::string stem = output_stem(output);
    out.push_back(stem + ".base.png");
    for (std::size_t i = 0; i < t.fills.size(); ++i)
        for (const std::string& channel : t.fills[i].channels) out.push_back(fill_file(stem, i, channel));
    if (!t.decals.empty()) out.push_back(stem + ".decals.png");
    if (!t.wear.empty()) out.push_back(stem + ".wear.png");
    for (const PaintChannel c : kPaintChannels)
        if (drives(t, c)) out.push_back(wear_file(stem, c));
    for (std::size_t i = 0; i < t.layerMasks.size(); ++i) out.push_back(mask_file(stem, i));
    if (t.aoStrength) out.push_back(stem + ".occlusion.png");
    out.push_back(stem + ".uv.png");
    for (const char* map : {"ao", "curvature", "thickness", "position", "normal"})
        if (std::find(t.maps.write.begin(), t.maps.write.end(), map) != t.maps.write.end())
            out.push_back(stem + "." + map + ".png");
    return out;
}

bool is_own_file(const std::string& modelRel, const std::set<std::string>& recorded, const std::string& file) {
    const Json entry = assets::entry(file);
    const Json prov = entry.is_object() ? entry.value("provenance", Json()) : Json();
    if (!prov.is_object()) return recorded.contains(file);
    return text_of(prov, "provider") == "factoria model.bake" &&
           (text_of(prov, "source") == modelRel || recorded.contains(file));
}

void require_own_files(const std::string& projectDir, const std::string& modelRel, const std::string& output,
                       const std::vector<std::string>& files) {
    const std::set<std::string> recorded = recorded_extras(output);
    for (const std::string& file : files)
        if (anything_there(projectDir, file) && !is_own_file(modelRel, recorded, file))
            assets_detail::fail("invalid_argument",
                                "'" + file + "' already exists and assets.json does not say a bake of '" + modelRel +
                                    "' made it, so this bake would replace it (and a later one delete it). Nothing was "
                                    "written.",
                                "Move or rename that file, or run model.bake with overwrite: true to replace it.");
}

bool any_foreign_file(const std::string& projectDir, const std::string& modelRel, const std::string& output,
                      const std::vector<std::string>& files) {
    const std::set<std::string> recorded = recorded_extras(output);
    return std::any_of(files.begin(), files.end(), [&](const std::string& file) {
        return anything_there(projectDir, file) && !is_own_file(modelRel, recorded, file);
    });
}

Result<std::vector<std::string>> check_outputs(const std::string& projectDir, const ModelDoc& doc,
                                               const std::string& modelRel, const std::string& output,
                                               const std::vector<std::string>& extras, bool overwrite,
                                               bool keepLayers) {
    std::vector<std::string> files = extras;
    const std::string stem = output_stem(output);
    if (doc.texturing) {
        const ModelTexturing& t = *doc.texturing;
        const std::string docPath = document_path(doc, output);
        if (!starts_with(docPath, "assets/") || !ends_with(docPath, kImageDocSuffix))
            return make_error("texturing.document '" + docPath + "' must be under assets/ and end in " +
                                  kImageDocSuffix + ".",
                              "Example: \"assets/models/door.texture.image.json\".");
        const std::vector<std::string> layers = layer_files(doc, output);
        files.insert(files.end(), layers.begin(), layers.end());
        if (anything_there(projectDir, docPath)) {
            if (auto ok = check_document_readable(projectDir, docPath, stem); !ok.ok()) return ok.error();
        } else if (!overwrite) {
            // the picture a new document bakes to
            const std::string png = image_document_output(ImageDocument{}, docPath);
            const Json recipe = assets_detail::recipe_of(assets::entry(png));
            const Json args = recipe.is_object() ? recipe.value("args", Json()) : Json();
            if (anything_there(projectDir, png) &&
                (text_of(recipe, "command") != "image.bake" || text_of(args, "path") != docPath))
                assets_detail::fail("invalid_argument",
                                    "The texture's document '" + docPath + "' would bake to '" + png +
                                        "', which already exists and was not made by it. Nothing was written.",
                                    "Move or rename that file, or run model.bake with overwrite: true to replace it.");
        }
        const std::vector<std::string> derived = model_paint_detail::derived_files(output);
        for (const PaintChannel c : kPaintChannels) {
            if (c == PaintChannel::Base) continue;
            const std::string rel = model_paint_detail::channel_document(doc, output, c);
            const bool painted = model_paint_detail::is_paint_document(projectDir, rel, c);
            const std::vector<Reserved> mine = channel_layers(t, stem, c);
            const bool wanted = !mine.empty() && (!keepLayers || all_there(projectDir, mine));
            if (painted) {
                if (auto ok = check_document_readable(projectDir, rel, stem); !ok.ok()) return ok.error();
            } else if (wanted) {
                const auto [painter, otherwise] = channel_painter(t, c);
                (void)model_paint_detail::new_channel_document(
                    projectDir, rel, c, output, 1,
                    painter + " paints " + paint_channel_name(c) + ", so the bake would write", otherwise);
            }
            if (!painted && !wanted) continue;
            // the map the bake derives from this channel
            const std::size_t at = c == PaintChannel::Height ? 1u : c == PaintChannel::Emission ? 2u : 0u;
            if (std::find(files.begin(), files.end(), derived[at]) == files.end()) files.push_back(derived[at]);
        }
    }
    if (!overwrite) require_own_files(projectDir, modelRel, output, files);
    std::vector<std::string> fresh;
    for (const std::string& file : files)
        if (!anything_there(projectDir, file)) fresh.push_back(file);
    return fresh;
}

std::set<std::string> release_files(const std::string& projectDir, const std::vector<std::string>& documents,
                                    const std::string& stem, const std::set<std::string>& gone,
                                    std::vector<std::string>& warnings) {
    std::set<std::string> used;
    const auto goes = [&gone](const Json& object) { return gone.contains(text_of(object, "source")); };
    for (const std::string& rel : documents) {
        if (!has_file(projectDir, rel)) continue;
        auto read = read_document_json(projectDir, rel);
        if (!read.ok() || !read->contains("layers") || !(*read)["layers"].is_array()) {
            warnings.push_back("'" + rel +
                               "' could not be read, so it may still name pictures of the model that this "
                               "bake removed.");
            continue;
        }
        Json json = *read;
        Json kept = Json::array();
        for (Json layer : (*read)["layers"]) {
            if (layer.is_object() && is_reserved_name(text_of(layer, "name")) && goes(layer)) continue;
            if (const auto masks = layer.is_object() ? layer.find("masks") : layer.end();
                masks != layer.end() && masks->is_array()) {
                Json left = Json::array();
                for (const Json& m : *masks)
                    if (!is_model_mask(m, stem) || !goes(m)) left.push_back(m);
                if (left.size() != masks->size()) {
                    if (left.empty())
                        layer.erase("masks");
                    else
                        layer["masks"] = left;
                }
            }
            kept.push_back(std::move(layer));
        }
        json["layers"] = kept;
        // whatever is left and names one of the files keeps it in the project
        std::vector<const Json*> stack = {&json["layers"]};
        while (!stack.empty()) {
            const Json& value = *stack.back();
            stack.pop_back();
            if (value.is_object() && goes(value)) used.insert(text_of(value, "source"));
            if (value.is_structured())
                for (const Json& v : value) stack.push_back(&v);
        }
        if (json != *read)
            if (auto saved = save_document(projectDir, rel, json); !saved.ok())
                warnings.push_back("The model's layers could not be taken off a document: " + saved.error().message);
    }
    return used;
}

void atlas_size(const ModelDoc& doc, const ModelBuild& build, int& size, int& bleed) {
    // the rule of bake_model_textures (engine/scene/src/model_texture_paint.cpp)
    const ModelTexturing& T = *doc.texturing;
    size = T.size > 0 ? T.size : (build.uv && build.uv->textureSize > 0 ? build.uv->textureSize : 1024);
    bleed = T.bleed >= 0 ? T.bleed : (doc.uv ? doc.uv->padding : 2);
}

Result<TextureBake> current_model_texture(const std::string& projectDir, const ModelDoc& doc, const ModelBuild& build,
                                          const std::string& output, const std::vector<std::string>& lastInputs) {
    TextureBake out;
    atlas_size(doc, build, out.size, out.report.bleed);
    out.report.size = out.size;
    out.layout = layout_fingerprint(build.data);
    out.files = layer_files(doc, output);
    out.document = document_path(doc, output);
    // a layer added since the last bake gets its masks; the wear pictures and the masks themselves are that bake's
    for (const PaintChannel c : kPaintChannels)
        if (auto done = update_channel(projectDir, doc, output, c, out.size); !done.ok()) return done.error();
    auto loaded = load_image_document(projectDir, out.document);
    if (!loaded.ok()) return make_error(loaded.error().message, loaded.error().hint);
    out.png = image_document_output(*loaded, out.document);
    auto baked = bake_image_document(projectDir, out.document, {true});
    if (!baked.ok()) return make_error(out.document + ": " + baked.error().message, baked.error().hint);
    for (const std::string& input : lastInputs) {
        std::error_code ec;
        if (stdfs::is_regular_file(project_file(projectDir, input), ec)) out.inputs.push_back(input);
    }
    out.inputs.push_back(out.document);
    std::sort(out.inputs.begin(), out.inputs.end());
    out.inputs.erase(std::unique(out.inputs.begin(), out.inputs.end()), out.inputs.end());
    return out;
}

Json report_json(const ModelTextureReport& r) {
    auto stats = [](const std::vector<ModelMapStats>& list) {
        Json a = Json::array();
        for (const ModelMapStats& m : list)
            a.push_back(Json::object({{"name", m.name},
                                      {"mean", round_to(m.mean, 4)},
                                      {"min", round_to(m.min, 4)},
                                      {"max", round_to(m.max, 4)},
                                      {"coverage", round_to(m.coverage, 4)}}));
        return a;
    };
    Json out = Json::object({{"size", r.size},
                             {"bleed", r.bleed},
                             {"texels", r.texels},
                             {"utilization", round_to(r.utilization, 4)},
                             {"overlap", round_to(r.overlap, 4)}});
    out["maps"] = stats(r.maps);
    out["wear"] = stats(r.wear);
    if (!r.fills.empty()) out["fills"] = stats(r.fills);
    if (!r.masks.empty()) out["layerMasks"] = stats(r.masks);
    Json decals = Json::array();
    for (const auto& d : r.decals)
        decals.push_back(Json::object({{"name", d.name}, {"texels", d.texels}, {"triangles", d.triangles}}));
    out["decals"] = decals;
    Json parts = Json::array();
    for (const auto& p : r.parts) {
        Json one =
            Json::object({{"part", p.part}, {"material", p.material}, {"mapping", p.mapping}, {"texels", p.texels}});
        if (!p.texture.empty()) one["texture"] = p.texture;
        parts.push_back(one);
    }
    out["parts"] = parts;
    if (!r.warnings.empty()) out["warnings"] = r.warnings;
    return out;
}

std::vector<std::string> apply_texture(MeshData& mesh, const ModelDoc& doc, const std::string& png) {
    std::vector<std::string> warnings;
    for (MeshSubmesh& sm : mesh.submeshes) {
        std::string lost;
        for (const MeshMap map : kMeshMaps)
            if (map != MeshMap::BaseColor && !mesh_map_path(sm.material, map).empty())
                lost += (lost.empty() ? "" : ", ") + std::string(mesh_map_key(map));
        if (!lost.empty()) {
            std::string text = std::format("material '{}': its {} was made for the uvs that the texturing atlas "
                                           "replaces, so the .glb leaves it out",
                                           sm.material.name, lost);
            if (!sm.material.metalRoughTexture.empty())
                text += "; `metallic` and `roughness` hold for the whole material now: set them (they are often 1 next "
                        "to a map)";
            if (std::find(warnings.begin(), warnings.end(), text) == warnings.end())
                warnings.push_back(std::move(text));
        }
        clear_mesh_textures(sm.material);
        sm.material.texture = png;
        sm.material.color = Color{1, 1, 1, 1};
    }
    if (doc.texturing && doc.texturing->vertexColors == "bake") mesh.colors.clear();
    return warnings;
}

Result<TextureBake> bake_model_texture(const std::string& projectDir, const ModelDoc& doc, const ModelBuild& build,
                                       const std::string& output, const std::string& previousLayout) {
    TextureBake out;
    const ImportLimits limits = assets_detail::project_import_limits(projectDir);
    const ModelTexturing& T = *doc.texturing;
    ModelTextureInput in;
    in.mesh = &build.data;
    in.settings = &T;
    for (const auto& [name, m] : doc.materialTexturing) in.mappings.emplace_back(name, m);
    in.images = [limits](const std::string& path) -> Result<Image> { return load_image(path, limits); };
    if (build.uv) in.uvTextureSize = build.uv->textureSize;
    if (doc.uv) in.uvPadding = doc.uv->padding;
    // the graphs of the fills first: nothing is written when one cannot be painted
    std::vector<std::string> fillNotes;
    auto graphs = load_fills(projectDir, T, in.images, fillNotes);
    if (!graphs.ok()) return graphs.error();
    auto baked = bake_model_textures(in);
    if (!baked.ok()) return baked.error();
    const ModelTextureLayers& L = *baked;
    out.size = L.size;
    out.report = L.report;
    out.layout = layout_fingerprint(build.data);
    out.warnings = L.report.warnings;
    out.warnings.insert(out.warnings.end(), fillNotes.begin(), fillNotes.end());
    out.report.warnings = out.warnings;
    out.inputs = L.inputs;
    for (const GraphEvaluator& graph : *graphs)
        out.inputs.insert(out.inputs.end(), graph.files().begin(), graph.files().end());

    // ---- the pictures
    const std::string stem = output_stem(output);
    const std::vector<std::string> wanted = layer_files(doc, output);
    auto file_of = [&](const char* tag) { return stem + "." + tag + ".png"; };
    struct Out {
        std::string file;
        const Image* image;
    };
    std::vector<Out> pictures = {{file_of("base"), &L.base}, {file_of("uv"), &L.uvWire}};
    if (L.hasDecals) pictures.push_back({file_of("decals"), &L.decals});
    if (L.hasWear) pictures.push_back({file_of("wear"), &L.wear});
    if (!L.occlusion.empty()) pictures.push_back({file_of("occlusion"), &L.occlusion});
    if (!L.ao.empty()) pictures.push_back({file_of("ao"), &L.ao});
    if (!L.curvature.empty()) pictures.push_back({file_of("curvature"), &L.curvature});
    if (!L.thickness.empty()) pictures.push_back({file_of("thickness"), &L.thickness});
    if (!L.position.empty()) pictures.push_back({file_of("position"), &L.position});
    if (!L.normal.empty()) pictures.push_back({file_of("normal"), &L.normal});
    if (!L.wearRoughness.empty()) pictures.push_back({file_of("wear_roughness"), &L.wearRoughness});
    if (!L.wearMetal.empty()) pictures.push_back({file_of("wear_metal"), &L.wearMetal});
    if (!L.wearHeight.empty()) pictures.push_back({file_of("wear_height"), &L.wearHeight});
    for (std::size_t i = 0; i < L.layerMasks.size(); ++i) pictures.push_back({mask_file(stem, i), &L.layerMasks[i]});
    for (const Out& p : pictures) {
        write_png_if_changed(projectDir, p.file, *p.image);
        out.files.push_back(p.file);
    }
    if (!T.fills.empty()) {
        auto map = model_texel_map(build.data, L.size, L.report.bleed);
        if (!map.ok()) return map.error();
        for (std::size_t i = 0; i < T.fills.size(); ++i) {  // one at a time: each holds a picture per channel
            auto painted = paint_fill(build.data, *map, L.fills[i], (*graphs)[i], T.fills[i], out.warnings);
            if (!painted.ok()) return painted.error();
            for (std::size_t c = 0; c < painted->size(); ++c) {
                const std::string file = fill_file(stem, i, T.fills[i].channels[c]);
                write_png_if_changed(projectDir, file, (*painted)[c]);
                out.files.push_back(file);
            }
        }
    }
    // the files the document says it makes must be the ones made: a mismatch would leave the model "missing" for ever
    {
        std::set<std::string> a(wanted.begin(), wanted.end()), b(out.files.begin(), out.files.end());
        if (a != b)
            return make_error("Internal error: the texture bake wrote other pictures than the document asks for.",
                              "Report this as an engine bug.");
    }

    // ---- the image document
    const std::string docPath = document_path(doc, output);
    out.document = docPath;

    std::vector<Reserved> reserved;
    reserved.push_back({kLayerBase, file_of("base"), "normal", true, 1.0f});
    for (std::size_t i = 0; i < T.fills.size(); ++i)
        if (std::find(T.fills[i].channels.begin(), T.fills[i].channels.end(), "base") != T.fills[i].channels.end())
            reserved.push_back({kLayerFill + T.fills[i].name, fill_file(stem, i, "base"), "normal", true, 1.0f});
    if (L.hasDecals) reserved.push_back({kLayerDecals, file_of("decals"), "normal", true, 1.0f});
    if (L.hasWear) reserved.push_back({kLayerWear, file_of("wear"), "normal", true, 1.0f});
    if (!L.occlusion.empty()) reserved.push_back({kLayerOcclusion, file_of("occlusion"), "multiply", true, 1.0f});
    reserved.push_back({kLayerUv, file_of("uv"), "normal", false, 1.0f});

    const stdfs::path docFile = project_file(projectDir, docPath);
    std::optional<std::string> existing = tooling_detail::read_file(docFile);
    Json json;
    bool changed = false;
    if (!existing) {
        out.documentCreated = true;
        json = Json::object({{"format", kImageDocFormat}, {"width", L.size}, {"height", L.size}});
        json["description"] =
            "The texture of the model " + output +
            ". The layers named \"model: ...\" are the model's: every model bake rewrites their pictures. "
            "Paint on layers of your own above them; a bake never touches those.";
        Json layers = Json::array();
        for (const Reserved& r : reserved) layers.push_back(layer_json(r));
        // a blank layer to paint on. A picture of that name that is not blank is somebody's: it stays as it is
        Image blank;
        blank.width = blank.height = L.size;
        blank.rgba.assign(std::size_t(L.size) * std::size_t(L.size) * 4, 0);
        const std::vector<std::uint8_t> empty = encode_png(blank);
        const auto taken = [&](const std::string& rel) {
            if (!anything_there(projectDir, rel)) return false;
            const auto bytes = tooling_detail::read_file(project_file(projectDir, rel));
            return !bytes || *bytes != std::string_view(reinterpret_cast<const char*>(empty.data()), empty.size());
        };
        std::string paintFile = stem + ".paint.png";
        for (int n = 2; taken(paintFile) && n < 1000; ++n) paintFile = stem + ".paint_" + std::to_string(n) + ".png";
        if (paintFile != stem + ".paint.png")
            out.warnings.push_back(std::format(
                "'{}.paint.png' already exists and was left as it is: the new paint layer uses '{}'. To have that "
                "picture as the layer again, set the layer's `source` to it in '{}'.",
                stem, paintFile, docPath));
        write_png_if_changed(projectDir, paintFile, blank);
        layers.push_back(Json::object({{"kind", "pixels"}, {"name", "paint"}, {"source", paintFile}}));
        json["layers"] = layers;
        changed = true;
    } else {
        auto parsed = parse_json(*existing, docPath);
        if (!parsed.ok())
            return make_error(docPath + ": " + parsed.error().message,
                              "Fix the JSON, or delete the file: the next model bake writes a new texture document "
                              "(painted layers are lost with it).");
        json = std::move(*parsed);
        if (!json.is_object() || !json.contains("layers") || !json["layers"].is_array())
            return make_error(docPath + ": the texture document is not an image document with a `layers` list.",
                              "Delete the file: the next model bake writes a new one.");
        const Json before = json;
        const bool layoutMoved = !previousLayout.empty() && previousLayout != out.layout;
        const int oldW = json.value("width", 0), oldH = json.value("height", 0);
        Json layers = json["layers"];
        // the layers people painted (anything that is not the model's)
        bool painted = false;
        if (layoutMoved || oldW != L.size || oldH != L.size)
            for (const Json& l : layers)
                if (l.is_object() && !is_reserved_name(l.value("name", std::string())) &&
                    layer_has_content(projectDir, l, limits))
                    painted = true;
        if (oldW != L.size || oldH != L.size) {
            json["width"] = L.size;
            json["height"] = L.size;
            if (painted)
                out.warnings.push_back(std::format(
                    "The texture is {0}x{0} now (it was {1}x{2}): the layers you painted keep their pixels, which no "
                    "longer cover the same spots. Paint them again, or change texturing.size / uv.textureSize back.",
                    L.size, oldW, oldH));
        } else if (layoutMoved && painted) {
            out.warnings.push_back("The uv layout changed since the last bake: the layers you painted in '" + docPath +
                                   "' keep their pixels, which no longer line up with the model. "
                                   "Paint them again; keep a uv change for before you start painting.");
        }
        // the model's layers this bake does not make go, the others stay where they are and show its pictures (their
        // other settings, such as opacity, are the user's), and the missing ones are added
        layers = arrange_layers(layers, reserved, is_reserved_name, false);
        json["layers"] = layers;
        set_layer_masks(projectDir, json, T, stem);
        changed = json != before;
    }
    if (out.documentCreated) set_layer_masks(projectDir, json, T, stem);
    for (std::size_t i = 0; i < T.layerMasks.size(); ++i) {
        const std::string& name = T.layerMasks[i].layer;
        bool found = false;
        for (const Json& l : json["layers"]) found = found || layer_name(l) == name;
        if (!found)
            out.warnings.push_back(
                std::format("layer mask \"{}\": '{}' has no layer \"{}\" yet; the mask applies as soon as there is one "
                            "(model.paint.layer op \"add\").",
                            T.layerMasks[i].name, docPath, name));
    }

    // saving checks the document and bakes it; an unchanged one is only baked when its picture is not current
    std::string pngPath;
    {
        if (changed) {
            auto saved = save_image_document(projectDir, docPath, json, true);
            if (!saved.ok()) return make_error(docPath + ": " + saved.error().message, saved.error().hint);
            pngPath = saved->output;
        } else {
            auto loaded = load_image_document(projectDir, docPath);
            if (!loaded.ok()) return make_error(loaded.error().message, loaded.error().hint);
            pngPath = image_document_output(*loaded, docPath);
            auto b = bake_image_document(projectDir, docPath, {true});
            if (!b.ok()) return make_error(docPath + ": " + b.error().message, b.error().hint);
        }
    }
    for (const PaintChannel c : kPaintChannels)
        if (c != PaintChannel::Base)
            if (auto done = update_channel(projectDir, doc, output, c, L.size); !done.ok()) return done.error();
    out.png = pngPath;
    out.inputs.push_back(docPath);
    std::sort(out.inputs.begin(), out.inputs.end());
    out.inputs.erase(std::unique(out.inputs.begin(), out.inputs.end()), out.inputs.end());
    return out;
}

}  // namespace fa::model_texture_detail
