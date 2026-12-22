// Baking a model document: the .glb next to it (through the mesh.save path), its provenance and recipe in assets.json, and the status of a
// baked document. "Stale" is the recipe's, like every made asset (docs/ASSETS.md "Recipes").
#include <algorithm>
#include <cstring>
#include <filesystem>
#include <format>
#include <optional>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/render/fonts.h"
#include "fa/scene/model_game_ready.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_morph.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/style_guide.h"
#include "model_eval_cache.h"
#include "model_paint_bake.h"
#include "model_texture_bake.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;
using assets_detail::ProjectRootGuard;

constexpr const char* kBakeCommand = "model.bake";

std::string normalized(const std::string& rel) {
    auto norm = fs::normalize_checked(rel);
    return norm.ok() && !norm->empty() ? *norm : rel;
}

Json manifest_entry(const std::string& projectDir, const std::string& rel) {
    ProjectRootGuard root(projectDir);
    return assets::entry(rel);
}

// load_model_doc, which also answers the JSON it parsed: the same read, so both are of the same content.
Result<ModelDoc> load_doc(const std::string& rel, const ModelKnobValues* knobs, Json* content) {
    if (content) {
        if (const auto text = fs::read_text(rel)) {
            auto json = parse_json(*text, rel);
            if (!json) return json.error();
            auto doc = parse_model_doc(*json, rel, nullptr, knobs);
            if (doc.ok()) *content = std::move(*json);
            return doc;
        }
    }
    return load_model_doc(rel, nullptr, knobs);  // the error of a file that cannot be read
}

// The pictures and files a bake makes that were not there before it. When the bake stops half way they are on disk with no
// record, and the next one would take them for somebody else's: they get one that says whose they are.
struct UnfinishedBake {
    std::string projectDir, model;
    std::vector<std::string> fresh;  // emptied once the bake has recorded its files
    // (declared after the bake's ProjectRootGuard: the root is this project's while this runs)
    ~UnfinishedBake() {
        for (const std::string& file : fresh) {
            try {
                auto path = resolve_project_path(projectDir, file);
                std::error_code ec;
                if (!path.ok() || !stdfs::is_regular_file(*path, ec)) continue;
                const char* kind = ends_with(file, ".png") ? "image" : ends_with(file, ".glb") ? "model3d" : "prefab";
                (void)assets::update_entry(file, [&](Json& e) {
                    e["provenance"] = Json::object({{"origin", "original"},
                                                    {"ai", false},
                                                    {"kind", kind},
                                                    {"provider", "factoria model.bake"},
                                                    {"license", "CC0-1.0"},
                                                    {"author", "factoria"},
                                                    {"source", model},
                                                    {"notes", "Written by a model bake that did not finish."},
                                                    {"date", assets::today()}});
                });
            } catch (const std::exception&) {  // the bake's own error is the one to report
            }
        }
    }
};

bool load_for_bake(const std::string& projectDir, const std::string& rel, ModelDoc& doc, ModelBakeStatus& status,
                   const ModelKnobValues* knobs = nullptr, Json* content = nullptr) {
    ProjectRootGuard root(projectDir);
    auto loaded = load_doc(rel, knobs, content);
    if (!loaded.ok()) {
        status.state = ModelBakeState::Broken;
        status.reason = loaded.error().message;
        status.hint = loaded.error().hint;
        return false;
    }
    doc = std::move(*loaded);
    status.output = model_document_output(doc, rel);
    return true;
}

}  // namespace

ModelEvalOptions model_project_eval_options(const std::string& projectDir) {
    ModelEvalOptions options;
    options.importLimits =
        assets_detail::project_import_limits_or_default(projectDir);  // the glTF files a `mesh` node reads
    {
        const StyleParse style = load_style_guide(projectDir);
        if (style.guide.texelsPerUnit) options.defaultTexelsPerMeter = float(*style.guide.texelsPerUnit);
        if (style.guide.palette)
            for (const auto& c : *style.guide.palette)
                options.stylePalette.push_back(
                    Vec4{c[0] / 255.0f, c[1] / 255.0f, c[2] / 255.0f, 1.0f});  // the "style" palette of `vertexColors`
    }
    options.text = [](const ModelTextRequest& r) -> Result<ModelTextOutline> {
        const TextAnchor anchor = r.anchor == "start" ? TextAnchor::Start
                                  : r.anchor == "end" ? TextAnchor::End
                                                      : TextAnchor::Middle;
        auto outline = outline_text(r.text, r.font, 1.0f, anchor, r.letterSpacing, r.lineSpacing);
        if (!outline.ok()) return outline.error();
        ModelTextOutline out;
        out.cmds.reserve(outline->cmds.size());
        for (const TextOutlineCmd& c : outline->cmds) {
            ModelGlyphCmd m;
            m.kind = static_cast<ModelGlyphCmd::Kind>(c.kind);
            m.x = c.x;
            m.y = c.y;
            m.cx = c.cx;
            m.cy = c.cy;
            m.dx = c.dx;
            m.dy = c.dy;
            out.cmds.push_back(m);
        }
        out.glyphs = outline->glyphs;
        out.missing = outline->missing;
        return out;
    };
    return options;
}

std::string model_document_output(const ModelDoc& doc, const std::string& relIn) {
    if (!doc.outputPath.empty()) return normalized(doc.outputPath);
    const std::string rel = normalized(relIn);
    if (ends_with(rel, kModelDocSuffix)) return rel.substr(0, rel.size() - std::strlen(kModelDocSuffix)) + ".glb";
    const auto dot = rel.rfind('.');
    return (dot == std::string::npos ? rel : rel.substr(0, dot)) + ".glb";
}

const char* model_bake_state_name(ModelBakeState state) {
    switch (state) {
        case ModelBakeState::Fresh: return "fresh";
        case ModelBakeState::Missing: return "missing";
        case ModelBakeState::Stale: return "stale";
        case ModelBakeState::Unrecorded: return "unrecorded";
        case ModelBakeState::Broken: return "broken";
    }
    return "";
}

ModelBakeStatus model_bake_status(const std::string& projectDir, const std::string& relIn) {
    ModelBakeStatus status;
    const std::string rel = normalized(relIn);
    ModelDoc doc;
    if (!load_for_bake(projectDir, rel, doc, status)) return status;
    auto file = resolve_project_path(projectDir, status.output);
    std::error_code ec;
    if (!file.ok() || !stdfs::is_regular_file(*file, ec)) {
        status.state = ModelBakeState::Missing;
        status.reason = "'" + status.output + "' has not been baked yet.";
        return status;
    }
    {
        // the files the game-ready settings add: the ones they are sure to make, and the ones the last bake recorded
        std::set<std::string> extras;
        for (const std::string& e : model_expected_extras(doc, status.output)) extras.insert(e);
        for (const std::string& e : model_texture_detail::layer_files(doc, status.output)) extras.insert(e);
        const Json recorded = manifest_entry(projectDir, status.output);
        const Json list = recorded.is_object() && recorded.value("provenance", Json()).is_object()
                              ? recorded["provenance"].value("extras", Json())
                              : Json();
        if (list.is_array())
            for (const Json& e : list)
                if (e.is_string()) extras.insert(e.get<std::string>());
        for (const std::string& e : extras) {
            auto path = resolve_project_path(projectDir, e);
            if (!path.ok() || !stdfs::is_regular_file(*path, ec)) {
                status.state = ModelBakeState::Missing;
                status.reason = "'" + e + "' (made with '" + status.output +
                                "' by the gameReady or texturing settings) has not been baked yet.";
                return status;
            }
        }
    }
    const Json recipe = assets_detail::recipe_of(manifest_entry(projectDir, status.output));
    const auto recipeArgs = recipe.is_object() ? recipe.find("args") : recipe.end();
    if (recipe.is_null() || recipe.value("command", std::string()) != kBakeCommand || recipeArgs == recipe.end() ||
        !recipeArgs->is_object() || recipeArgs->value("path", std::string()) != rel) {
        status.state = ModelBakeState::Unrecorded;
        status.reason = "'" + status.output + "' exists, but assets.json does not say it was baked from '" + rel + "'.";
        return status;
    }
    const assets_detail::RecipeCheck check = assets_detail::check_recipe(projectDir, recipe);
    if (!check.changed.empty() || !check.missing.empty()) {
        status.state = ModelBakeState::Stale;
        status.reason = !check.changed.empty() ? "changed since the bake: " + join(check.changed, ", ")
                                               : "no longer readable: " + join(check.missing, ", ");
        return status;
    }
    if (doc.texturing) {
        // the picture the .glb draws is composed from the layers in the texture's image document: painted layers change it without changing the model
        const std::string texDoc = model_texture_detail::document_path(doc, status.output);
        const ImageBakeStatus tex = image_bake_status(projectDir, texDoc);
        if (tex.state != ImageBakeState::Fresh) {
            status.state = tex.state == ImageBakeState::Missing  ? ModelBakeState::Missing
                           : tex.state == ImageBakeState::Broken ? ModelBakeState::Broken
                                                                 : ModelBakeState::Stale;
            status.reason = "the texture '" + texDoc + "' is " + image_bake_state_name(tex.state) + ": " + tex.reason +
                            " model.bake draws it again.";
            if (status.state == ModelBakeState::Broken)
                status.hint = "Fix the texture document (image.* commands report its problems), or delete it: the next "
                              "model bake writes a new one.";
            return status;
        }
        // and the other painted channels: each one's picture is current, and the bake read it
        std::set<std::string> read;
        if (const auto inputs = recipe.find("inputs"); inputs != recipe.end() && inputs->is_array())
            for (const Json& input : *inputs)
                if (input.is_object()) read.insert(input.value("path", std::string()));
        for (const auto& [channel, channelDoc] : model_paint_detail::painted_channels(projectDir, doc, status.output)) {
            const ImageBakeStatus painted = image_bake_status(projectDir, channelDoc);
            if (painted.state == ImageBakeState::Fresh && read.contains(channelDoc)) continue;
            status.state = painted.state == ImageBakeState::Broken ? ModelBakeState::Broken : ModelBakeState::Stale;
            status.reason = painted.state == ImageBakeState::Fresh
                                ? "'" + channelDoc + "' is not in the .glb yet. model.bake adds it."
                                : "the painted " + std::string(paint_channel_name(channel)) + " channel '" +
                                      channelDoc + "' is " + image_bake_state_name(painted.state) + ": " +
                                      painted.reason + " model.bake draws it again.";
            if (status.state == ModelBakeState::Broken)
                status.hint = "Fix the channel's image document, or delete it: what was painted on it is lost with it.";
            return status;
        }
    }
    status.state = ModelBakeState::Fresh;
    status.reason = "'" + status.output + "' matches the document and the files it reads.";
    return status;
}

ModelKnobValues model_paint_detail::recorded_knobs(const std::string& projectDir, const std::string& rel, ModelDoc& doc,
                                                   ModelBakeStatus& status, std::string& dropped, Json* content) {
    // a document baked with knob values keeps them when it is baked again (a stale bake, an edit): the recipe has them
    const Json recipe = assets_detail::recipe_of(manifest_entry(projectDir, status.output));
    // (only the recipe of THIS document: another document baked with overwrite onto the same .glb has other knobs)
    const Json* args = nullptr;
    if (recipe.is_object() && recipe.value("command", std::string()) == kBakeCommand) {
        const auto it = recipe.find("args");
        if (it != recipe.end() && it->is_object()) args = &*it;
    }
    const auto knobsIt = args ? args->find("knobs") : Json::const_iterator();
    if (args && knobsIt != args->end() && args->value("path", std::string()) == rel) {
        const Json& values = *knobsIt;
        ModelDoc withKnobs;
        ModelBakeStatus withStatus;
        auto recorded = model_knob_values_from_json(values);
        if (recorded.ok() && !recorded->empty() &&
            load_for_bake(projectDir, rel, withKnobs, withStatus, &*recorded, content)) {
            doc = std::move(withKnobs);
            status = std::move(withStatus);
            return std::move(*recorded);
        }
        if (!recorded.ok() || !recorded->empty()) dropped = values.dump();
    }
    return {};
}

Result<std::vector<std::string>> model_bake_footprint(const std::string& projectDir, const std::string& relIn,
                                                      const ModelKnobValues& knobs) {
    const std::string rel = normalized(relIn);
    ModelDoc doc;
    ModelBakeStatus status;
    if (!load_for_bake(projectDir, rel, doc, status, knobs.empty() ? nullptr : &knobs))
        return make_error(status.reason, status.hint);
    std::vector<std::string> files = {status.output};
    const auto add = [&files](const std::string& file) {
        if (!file.empty() && std::find(files.begin(), files.end(), file) == files.end()) files.push_back(file);
    };
    for (const std::string& e : model_expected_extras(doc, status.output)) add(e);
    for (const std::string& e : model_texture_detail::layer_files(doc, status.output)) add(e);
    if (doc.texturing) {
        const std::string texDoc = model_texture_detail::document_path(doc, status.output);
        add(texDoc);
        add(model_texture_detail::output_stem(status.output) + ".paint.png");
        auto loaded = load_image_document(projectDir, texDoc);
        add(image_document_output(loaded.ok() ? *loaded : ImageDocument{}, texDoc));
        const auto channels = model_paint_detail::painted_channels(projectDir, doc, status.output);
        for (const auto& [channel, channelDoc] : channels) {
            add(channelDoc);
            auto painted = load_image_document(projectDir, channelDoc);
            add(image_document_output(painted.ok() ? *painted : ImageDocument{}, channelDoc));
        }
        if (!channels.empty())
            for (const std::string& e : model_paint_detail::derived_files(status.output)) add(e);
    }
    const Json recorded = manifest_entry(projectDir, status.output);
    const Json list = recorded.is_object() && recorded.value("provenance", Json()).is_object()
                          ? recorded["provenance"].value("extras", Json())
                          : Json();
    if (list.is_array())
        for (const Json& e : list)
            if (e.is_string()) add(e.get<std::string>());
    return files;
}

namespace assets_detail {

SourceRights joined_rights(const std::string& projectDir, const std::vector<std::string>& inputs) {
    SourceRights out;
    std::set<std::string> licenses, authors;
    for (const std::string& input : inputs) {
        const Json entry = manifest_entry(projectDir, input);
        const Json prov = entry.is_object() ? entry.value("provenance", Json()) : Json();
        if (!prov.is_object()) continue;
        if (const auto ai = prov.find("ai"); ai != prov.end() && ai->is_boolean()) out.ai = out.ai || ai->get<bool>();
        auto text = [&](const char* key) {
            const auto it = prov.find(key);
            return it != prov.end() && it->is_string() ? it->get<std::string>() : std::string();
        };
        std::string license = text("license");
        if (license.empty()) license = text("licenseId");
        if (!license.empty()) licenses.insert(license);
        if (const std::string author = text("author"); !author.empty()) authors.insert(author);
    }
    out.license = join(std::vector<std::string>(licenses.begin(), licenses.end()), "; ");
    out.author = join(std::vector<std::string>(authors.begin(), authors.end()), "; ");
    return out;
}

}  // namespace assets_detail

Result<ModelBakeResult> bake_model_document(const std::string& projectDir, const std::string& relIn,
                                            const ModelBakeOptions& options) {
    const std::string rel = normalized(relIn);
    if (!ends_with(rel, kModelDocSuffix))
        return make_error("'" + rel + "' is not a model document (its name must end in " + kModelDocSuffix + ").",
                          "Name it like \"assets/models/door.model.json\".");
    ModelDoc doc;
    ModelBakeStatus status;
    ModelKnobValues knobs = options.knobs;
    std::string droppedKnobs;
    Json content;  // of the document, as `doc` was read from it
    if (!load_for_bake(projectDir, rel, doc, status, knobs.empty() ? nullptr : &knobs, &content))
        return make_error(status.reason, status.hint);
    if (knobs.empty() && options.keepRecordedKnobs && !status.output.empty())
        knobs = model_paint_detail::recorded_knobs(projectDir, rel, doc, status, droppedKnobs, &content);
    ModelBakeResult result;
    result.document = rel;
    result.output = status.output;
    result.knobs = knobs;
    if (!droppedKnobs.empty())
        result.warnings.push_back("The knob values the last bake of '" + rel + "' used (" + droppedKnobs +
                                  ") no longer fit the document, so it was baked with the defaults.");
    if (options.onlyIfNeeded && model_bake_status(projectDir, rel).state == ModelBakeState::Fresh) return result;
    if (!starts_with(result.output, "assets/"))
        return make_error(rel + ": the model would be written to '" + result.output + "', outside assets/.",
                          "Put it under assets/, e.g. \"output\": {\"path\": \"assets/models/door.glb\"}.");

    auto outPath = assets_detail::project_write_path(projectDir, result.output);
    if (!outPath.ok()) return make_error(outPath.error().message, outPath.error().hint);
    if (!options.overwrite) {
        std::error_code ec;
        if (stdfs::exists(*outPath, ec)) {
            const Json recipe = assets_detail::recipe_of(manifest_entry(projectDir, result.output));
            if (recipe.is_null() || recipe.value("command", std::string()) != kBakeCommand)
                return make_error(
                    "'" + result.output + "' already exists and was not baked by a model document.",
                    "Pass overwrite: true to replace it, or set another \"output\": {\"path\"} in the document.");
        }
    }

    ProjectRootGuard root(projectDir);
    Result<ModelBuild> build = options.build ? Result<ModelBuild>(*options.build)
                                             : model_eval_cache::evaluate(projectDir, rel, content, knobs, doc);
    if (!build.ok()) return make_error(rel + ": " + build.error().message, build.error().hint);
    // before anything is written: what the bake would write over is the model's, and its image documents can be read
    UnfinishedBake unfinished{projectDir, rel, {}};
    try {
        std::vector<std::string> expected = model_expected_extras(doc, result.output);
        // how many files a lodChain or a decomposed collider makes is only known once they are made: that work is done
        // twice only when a file of somebody else's has one of the names they could take
        if (doc.texturing && !options.overwrite) {
            const std::vector<std::string> possible = model_possible_extras(doc, result.output);
            if (possible.size() > expected.size() &&
                model_texture_detail::any_foreign_file(projectDir, rel, result.output, possible)) {
                auto made = model_game_ready_files(doc, *build, result.output);
                if (!made.ok()) return make_error(rel + ": " + made.error().message, made.error().hint);
                for (const auto& g : made->glbs) expected.push_back(g.first);
                if (!made->prefabPath.empty()) expected.push_back(made->prefabPath);
            }
        }
        if (doc.texturing || !expected.empty()) assets_detail::require_usable_manifest(projectDir);
        auto fresh = model_texture_detail::check_outputs(projectDir, doc, rel, result.output, expected,
                                                         options.overwrite, options.keepTextureLayers);
        if (!fresh.ok()) return make_error(rel + ": " + fresh.error().message, fresh.error().hint);
        unfinished.fresh = std::move(*fresh);
    } catch (const CommandError& e) {
        return make_error(rel + ": " + e.what(), e.hint);
    }

    // texturing: the layer pictures, the image document they are composed in, and the material every submesh (and LOD) shares
    std::optional<model_texture_detail::TextureBake> texture;
    model_paint_detail::PaintedMaps painted;  // the maps of what was painted on the model
    if (doc.texturing) {
        try {
            assets_detail::require_usable_manifest(projectDir);
            const Json before = manifest_entry(projectDir, result.output);
            const Json beforeProv = before.is_object() ? before.value("provenance", Json()) : Json();
            std::string layout;
            if (beforeProv.is_object() && beforeProv.value("texture", Json()).is_object())
                layout = beforeProv["texture"].value("layout", std::string());
            std::vector<std::string> read;
            if (options.keepTextureLayers && before.is_object()) {
                const Json recipe = assets_detail::recipe_of(before);
                if (const auto inputs = recipe.is_object() ? recipe.find("inputs") : recipe.end();
                    inputs != recipe.end() && inputs->is_array())
                    for (const Json& input : *inputs)
                        if (input.is_object()) read.push_back(input.value("path", std::string()));
            }
            auto tb = options.keepTextureLayers
                          ? model_texture_detail::current_model_texture(projectDir, doc, *build, result.output, read)
                          : model_texture_detail::bake_model_texture(projectDir, doc, *build, result.output, layout);
            if (!tb.ok()) return make_error(rel + ": " + tb.error().message, tb.error().hint);
            texture = std::move(*tb);
        } catch (const CommandError& e) {
            return make_error(rel + ": " + e.what(), e.hint);
        }
        for (const std::string& w : texture->warnings) result.warnings.push_back(w);
        for (std::string& w : model_texture_detail::apply_texture(build->data, doc, texture->png))
            result.warnings.push_back(std::move(w));
        // the painted maps go in after apply_texture, which removes every map made for other uvs
        try {
            const Json before = manifest_entry(projectDir, result.output);
            const Json beforeProv = before.is_object() ? before.value("provenance", Json()) : Json();
            const Json last = beforeProv.is_object() ? beforeProv.value("texture", Json()) : Json();
            const std::string layout = last.is_object() ? last.value("layout", std::string()) : std::string();
            auto maps =
                model_paint_detail::apply_paint(projectDir, doc, build->data, result.output, texture->size,
                                                texture->report.bleed, !layout.empty() && layout != texture->layout);
            if (!maps.ok()) return make_error(rel + ": " + maps.error().message, maps.error().hint);
            painted = std::move(*maps);
        } catch (const CommandError& e) {
            return make_error(rel + ": " + e.what(), e.hint);
        }
        for (const std::string& w : painted.warnings) result.warnings.push_back(w);
    }
    // textureRect (foliage.pack_atlas): the uvs of a material that uses part of an atlas picture are mapped into that part
    for (const auto& [name, mt] : doc.materialTexturing) {
        if (!mt.rect || doc.texturing) continue;
        std::vector<char> done(build->data.vertex_count(), 0);
        for (const MeshSubmesh& sm : build->data.submeshes) {
            if (sm.material.name != name) continue;
            const std::size_t end = std::min<std::size_t>(build->data.indices.size(), std::size_t(sm.start) + sm.count);
            for (std::size_t i = sm.start; i < end; ++i) {
                const std::uint32_t v = build->data.indices[i];
                if (v >= done.size() || done[v]) continue;
                done[v] = 1;
                float& u = build->data.uvs[std::size_t(v) * 2];
                float& w = build->data.uvs[std::size_t(v) * 2 + 1];
                u = mt.rect->x + u * mt.rect->z;
                w = mt.rect->y + w * mt.rect->w;
            }
        }
    }
    auto ready = model_game_ready_files(doc, *build, result.output);
    if (!ready.ok()) return make_error(rel + ": " + ready.error().message, ready.error().hint);
    result.gameReady = ready->report;
    // the morph targets (the document's `morphs`): deltas computed on the evaluated model, which the game-ready origin only translates
    std::optional<ModelMorphEvaluation> morphEval;
    if (!doc.morphs.empty()) {
        auto me = evaluate_model_morphs(projectDir, rel, doc, *build, knobs);
        if (!me.ok()) return make_error(me.error().message, me.error().hint);
        if (ready->mesh.vertex_count() != build->data.vertex_count())
            return make_error(
                rel + ": the morph targets cannot be written: the gameReady settings changed the vertex count from " +
                    std::to_string(build->data.vertex_count()) + " to " + std::to_string(ready->mesh.vertex_count()),
                "`merge` welds vertices and a morph target has one delta per vertex: set \"merge\": false in "
                "gameReady, or remove "
                "the morphs (model.morph.remove).");
        morphEval = std::move(*me);
    }
    auto bytes = mesh_to_glb(ready->mesh, result.output, morphEval ? &morphEval->morphs : nullptr);
    if (!bytes.ok())
        return make_error(rel + ": cannot write '" + result.output + "': " + bytes.error().message, bytes.error().hint);
    result.sha256 = sha256_hex(bytes->data(), bytes->size());
    result.bytes = bytes->size();
    // (without `texturing` nothing is written yet, and the levels of a lodChain are only known now)
    if (!options.overwrite) {
        std::vector<std::string> files;
        for (const auto& g : ready->glbs) files.push_back(g.first);
        if (!ready->prefabPath.empty()) files.push_back(ready->prefabPath);
        try {
            model_texture_detail::require_own_files(projectDir, rel, result.output, files);
        } catch (const CommandError& e) {
            return make_error(rel + ": " + e.what(), e.hint);
        }
    }
    if (options.beforeWrite) {
        std::vector<std::string> files = {result.output};
        for (const auto& g : ready->glbs) files.push_back(g.first);
        if (!ready->prefabPath.empty()) files.push_back(ready->prefabPath);
        options.beforeWrite(files);
    }

    std::vector<std::string> inputs = {rel};
    for (const std::string& s : build->inputs)  // sorted, unique
        if (s != rel) inputs.push_back(s);
    if (texture)
        for (const std::string& s : texture->inputs)
            if (s != rel && std::find(inputs.begin(), inputs.end(), s) == inputs.end()) inputs.push_back(s);
    for (const std::string& s : painted.inputs)
        if (std::find(inputs.begin(), inputs.end(), s) == inputs.end()) inputs.push_back(s);
    if (morphEval)  // the documents and glTF files the morph sources read are inputs of the recipe: a change makes the .glb stale
        for (const std::string& s : morphEval->inputs)
            if (std::find(inputs.begin(), inputs.end(), s) == inputs.end()) inputs.push_back(s);
    result.inputs = inputs;

    // who made the pieces: AI-made textures or fonts make the model AI-made, and their licenses travel
    const assets_detail::SourceRights rights = assets_detail::joined_rights(projectDir, build->inputs);
    const bool ai = rights.ai;

    try {
        assets_detail::require_usable_manifest(projectDir);
        const Json previous = manifest_entry(projectDir, result.output);
        const Json previousProv = previous.is_object() ? previous.value("provenance", Json()) : Json();
        std::string err;
        bool same = false;
        const std::string_view view(reinterpret_cast<const char*>(bytes->data()), bytes->size());
        same = assets_detail::file_holds_bytes_but_source(*outPath, view);
        if (!same && !tooling_detail::write_file(*outPath, view, &err))
            return make_error("Cannot write '" + result.output + "': " + err, "Check that the folder is writable.");
        result.written = true;

        // the extra files: written only when their bytes changed, recorded like the main one, and the ones the last bake made that this one
        // does not (fewer LODs, another collider) are removed
        std::vector<std::pair<std::string, std::string>> extraFiles;  // path, text
        for (auto& g : ready->glbs)
            extraFiles.emplace_back(g.first,
                                    std::string(reinterpret_cast<const char*>(g.second.data()), g.second.size()));
        if (!ready->prefabPath.empty()) extraFiles.emplace_back(ready->prefabPath, ready->prefabText);
        std::set<std::string> now;
        for (const auto& f : extraFiles) now.insert(f.first);
        if (texture)
            for (const std::string& f : texture->files) now.insert(f);
        for (const std::string& f : painted.files) now.insert(f);
        std::vector<std::string> oldExtras;
        if (previousProv.is_object() && previousProv.value("extras", Json()).is_array())
            for (const Json& e : previousProv["extras"])
                if (e.is_string()) oldExtras.push_back(e.get<std::string>());
        for (const auto& f : extraFiles) {
            auto path = assets_detail::project_write_path(projectDir, f.first);
            if (!path.ok()) return make_error(path.error().message, path.error().hint);
            bool unchanged = false;
            if (auto old = tooling_detail::read_file(*path)) unchanged = *old == f.second;
            if (!unchanged && !tooling_detail::write_file(*path, f.second, &err))
                return make_error("Cannot write '" + f.first + "': " + err, "Check that the folder is writable.");
            result.extras.push_back(f.first);
        }
        if (texture)
            for (const std::string& f : texture->files) result.extras.push_back(f);  // written by the texture bake
        for (const std::string& f : painted.files) result.extras.push_back(f);
        // the files to remove: not one that somebody else's record claims, nor one an image document still names
        std::set<std::string> gone;
        const std::set<std::string> recorded(oldExtras.begin(), oldExtras.end());
        for (const std::string& old : oldExtras) {
            if (now.count(old)) continue;
            if (model_texture_detail::is_own_file(rel, recorded, old))
                gone.insert(old);
            else
                result.warnings.push_back("'" + old + "' was kept: assets.json says something else made it since.");
        }
        if (const Json last = previousProv.is_object() ? previousProv.value("texture", Json()) : Json();
            last.is_object() && !gone.empty()) {
            const std::string stem = model_texture_detail::output_stem(result.output);
            std::vector<std::string> documents = {last.value("document", std::string()),
                                                  stem + ".texture" + kImageDocSuffix};
            if (texture) documents.push_back(texture->document);
            for (const PaintChannel c : kPaintChannels) {
                if (c == PaintChannel::Base) continue;
                const std::string channelDoc = model_paint_detail::channel_document(doc, result.output, c);
                if (model_paint_detail::is_paint_document(projectDir, channelDoc, c)) documents.push_back(channelDoc);
            }
            std::sort(documents.begin(), documents.end());
            documents.erase(std::unique(documents.begin(), documents.end()), documents.end());
            for (const std::string& used :
                 model_texture_detail::release_files(projectDir, documents, stem, gone, result.warnings)) {
                gone.erase(used);
                result.warnings.push_back("'" + used +
                                          "' was kept: an image document of the model still uses it in something of "
                                          "yours.");
            }
        }
        for (const std::string& old : gone) {
            auto path = assets_detail::project_write_path(projectDir, old);
            if (path.ok() && starts_with(old, "assets/")) {
                std::error_code rec;
                stdfs::remove(*path, rec);
            }
            auto cleared = assets::update_entry(old, [](Json& e) { e = Json::object(); });
            (void)cleared;
        }

        const bool madeHere =
            previousProv.is_object() && previousProv.value("provider", std::string()) == "factoria model.bake";
        std::string license = rights.license.empty() ? "CC0-1.0" : rights.license;
        if (madeHere && previousProv.contains("license") && previousProv["license"].is_string())
            license = previousProv["license"].get<std::string>();
        std::string author = rights.author.empty() ? "factoria" : rights.author;
        if (madeHere && previousProv.contains("author") && previousProv["author"].is_string())
            author = previousProv["author"].get<std::string>();
        std::vector<std::string> partNames;
        for (const ModelPartInfo& p : build->parts)
            if (!p.part.empty() && std::find(partNames.begin(), partNames.end(), p.part) == partNames.end())
                partNames.push_back(p.part);
        std::string notes =
            std::format("Built from the model document '{}': {} triangles, {} submesh{}", rel, build->stats.triangles,
                        build->parts.size(), build->parts.size() == 1 ? "" : "es");
        if (!partNames.empty()) notes += "; parts: " + join(partNames, ", ");
        notes += ".";
        Json prov = Json::object({{"origin", ai ? "generated" : "original"},
                                  {"ai", ai},
                                  {"kind", "model3d"},
                                  {"provider", "factoria model.bake"},
                                  {"license", license},
                                  {"author", author},
                                  {"source", rel},
                                  {"notes", notes},
                                  {"date", assets::today()}});
        // the knob values this bake used are part of the recipe: assets.regenerate and a later bake of a stale document repeat them
        Json recipeArgs = Json::object({{"path", rel}});
        if (!knobs.empty()) {
            Json used = Json::object();
            for (const auto& [name, value] : knobs) used[name] = value;
            recipeArgs["knobs"] = used;
        }
        prov["recipe"] = assets_detail::make_recipe(projectDir, kBakeCommand, recipeArgs, inputs);
        // a `uv` section that leaves the texel density to the style guide depends on it: the bake is stale when the style changes it
        if (doc.uv && !doc.uv->texelsPerUnit)
            assets_detail::add_style_texels_context(prov["recipe"], assets_detail::style_texels_per_unit(projectDir));
        if (doc.vertexColors && doc.vertexColors->style)
            assets_detail::add_style_palette_context(prov["recipe"], assets_detail::style_palette_colors(projectDir));
        if (texture) {
            prov["texture"] = Json::object({{"document", texture->document},
                                            {"image", texture->png},
                                            {"size", texture->size},
                                            {"layout", texture->layout}});
            result.texture = Json::object({{"document", texture->document},
                                           {"image", texture->png},
                                           {"layers", texture->files},
                                           {"created", texture->documentCreated},
                                           {"report", model_texture_detail::report_json(texture->report)}});
        }
        if (!result.extras.empty()) {
            Json list = Json::array();
            for (const std::string& e : result.extras) list.push_back(e);
            prov["extras"] = list;
        }
        result.provenance = prov;
        for (const std::string& e : result.extras) {
            Json extraProv = prov;
            extraProv.erase("extras");
            const bool picture = ends_with(e, ".png");
            extraProv["notes"] =
                picture
                    ? "A layer or map of the texture of '" + result.output + "', made from the model document '" + rel +
                          "' (texturing settings). The texture's image document composes the layers."
                    : "Made with '" + result.output + "' from the model document '" + rel + "' (gameReady settings).";
            extraProv.erase("texture");
            if (picture)
                extraProv["kind"] = "image";
            else if (!ends_with(e, ".glb"))
                extraProv["kind"] = "prefab";
            auto done = assets::update_entry(e, [&](Json& en) {
                en.erase("analysis");
                en["provenance"] = extraProv;
            });
            if (!done.ok())
                return make_error("'" + e + "' was written, but assets.json was not updated: " + done.error().message,
                                  done.error().hint);
        }
        auto updated = assets::update_entry(result.output, [&](Json& e) {
            e.erase("analysis");
            e["provenance"] = prov;
        });
        if (!updated.ok())
            return make_error("The model was written, but assets.json was not updated: " + updated.error().message,
                              updated.error().hint);
        // the file carries its provenance too (a copy out of the project keeps it): its bytes and hash are the file's now
        if (const std::uintmax_t n = assets_detail::embed_recorded_source(projectDir, result.output)) {
            result.bytes = static_cast<decltype(result.bytes)>(n);
            if (auto h = sha256_file_hex(*outPath); h.ok()) result.sha256 = *h;
        }
    } catch (const CommandError& e) {
        return make_error(e.what(), e.hint);
    }
    unfinished.fresh.clear();
    result.build = std::move(*build);
    return result;
}

std::vector<std::string> list_model_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    const stdfs::path root(projectDir);
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = it->path().filename().string();
        const std::string rel = it->path().lexically_relative(root).generic_string();
        std::error_code e2;
        if (it->is_directory(e2)) {
            if ((!name.empty() && name[0] == '.') || name == "node_modules" || rel == "build")
                it.disable_recursion_pending();
            continue;
        }
        if (ends_with(name, kModelDocSuffix)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

Result<std::vector<ModelBakeResult>> bake_model_documents_if_needed(const std::string& projectDir) {
    std::vector<ModelBakeResult> baked;
    for (const std::string& rel : list_model_documents(projectDir)) {
        if (model_bake_status(projectDir, rel).state == ModelBakeState::Fresh) continue;
        auto r = bake_model_document(projectDir, rel, {false, false});
        if (!r.ok()) return make_error(r.error().message, r.error().hint);
        baked.push_back(std::move(*r));
    }
    return baked;
}

}  // namespace fa
