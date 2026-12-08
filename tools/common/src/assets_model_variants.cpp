// model.variants: draws sets of knob values of a model kit from a seed and writes each as its own small document, with a preview
// picture (docs/MODELING.md, "Variants"). The drawing is fa/tooling/model_variants.h; review.sheet shows the variants as `model` items.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_variants.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "model.variants";

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

bool whole_in(const Json& v, double lo, double hi, long long& out) {
    if (!v.is_number()) return false;
    const double d = v.get<double>();
    if (!(d >= lo && d <= hi) || d != std::floor(d)) return false;
    out = static_cast<long long>(d);
    return true;
}

std::string document_arg(const Json& a) {
    if (!a.contains("path") || !a["path"].is_string())
        bad("/path", "missing: the model document to draw variants of.",
            "Example: {\"path\":\"assets/models/house.model.json\",\"count\":6,\"seed\":3}.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || !ends_with(to_lower(*norm), kModelDocSuffix))
        bad("/path", "'" + a["path"].get<std::string>() + "' is not a model document under assets/.",
            "Example: \"assets/models/house.model.json\".");
    return *norm;
}

Json knob_values_json(const ModelKnobValues& values) {
    Json out = Json::object();
    for (const auto& [name, value] : values) out[name] = value;
    return out;
}

std::string label_of(const ModelKnobValues& values) {
    std::string label;
    for (const auto& [name, value] : values) {
        std::string text = value.is_string() ? value.get<std::string>() : value.dump();
        if (value.is_number() && !value.is_number_integer()) {
            char buf[32];
            std::snprintf(buf, sizeof buf, "%.3g", value.get<double>());
            text = buf;
        }
        label += (label.empty() ? "" : ", ") + name + " " + text;
    }
    return label;
}

Json model_variants_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"path", "count", "vary", "ranges", "seed", "out", "preview", "dryRun", "overwrite"});
    const std::string rel = document_arg(a);
    ModelVariantRequest request;
    long long n = 0;
    if (a.contains("count") && !a["count"].is_null()) {
        if (!whole_in(a["count"], 1, kModelVariantsMax, n))
            bad("/count", std::format("expected a whole number from 1 to {}.", kModelVariantsMax),
                "Draw fewer variants, or call again with another seed for more.");
        request.count = int(n);
    }
    if (a.contains("seed") && !a["seed"].is_null()) {
        if (!whole_in(a["seed"], 0, 4294967295.0, n))
            bad("/seed", "expected a whole number from 0 to 4294967295.",
                "The same seed always gives the same variants; another seed gives others.");
        request.seed = std::uint64_t(n);
    }
    if (a.contains("vary") && !a["vary"].is_null()) {
        if (!a["vary"].is_array())
            bad("/vary", "expected a list of knob names.",
                "Example: [\"width\", \"palette\"]. Leave it out to vary them all.");
        for (std::size_t i = 0; i < a["vary"].size(); ++i) {
            if (!a["vary"][i].is_string())
                bad("/vary/" + std::to_string(i), "expected a knob name (text).",
                    "model.info {\"path\":\"" + rel + "\"} lists them.");
            request.vary.push_back(a["vary"][i].get<std::string>());
        }
    }
    if (a.contains("ranges") && !a["ranges"].is_null()) {
        if (!a["ranges"].is_object())
            bad("/ranges", "expected an object {knob: [min, max]}.", "Example: {\"width\": [3, 5]}.");
        for (auto it = a["ranges"].begin(); it != a["ranges"].end(); ++it) {
            const Json& r = it.value();
            if (!r.is_array() || r.size() != 2 || !r[0].is_number() || !r[1].is_number())
                bad("/ranges/" + it.key(), "expected [min, max], two numbers.", "Example: [3, 5].");
            request.ranges[it.key()] = {r[0].get<double>(), r[1].get<double>()};
        }
    }
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false),
               preview = tooling_detail::arg_bool(a, "preview", true),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    const std::string name =
        rel.substr(rel.rfind('/') + 1, rel.size() - rel.rfind('/') - 1 - std::string(kModelDocSuffix).size());
    std::string folder = rel.substr(0, rel.rfind('/'));
    if (a.contains("out") && !a["out"].is_null()) {
        auto norm = a["out"].is_string() ? fs::normalize_checked(a["out"].get<std::string>())
                                         : Result<std::string>(Error{"", ""});
        if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/"))
            bad("/out", "expected a folder under assets/.",
                "Example: \"assets/models/house_variants\". Leave it out to write next to the document.");
        folder = *norm;
    }

    // read and check the document (every issue with its pointer)
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        const std::vector<std::string> all = list_model_documents(projectDir);
        fail("not_found", "'" + rel + "' does not exist.",
             all.empty() ? "Make one with model.create {\"path\":\"" + rel + "\"}."
                         : did_you_mean(rel, all) + " Model documents: " + join(all, ", ") + ".");
    }
    auto json = parse_json(*text, rel);
    if (!json.ok()) fail("invalid_document", json.error().message, json.error().hint);
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(*json, rel, &issues);
    if (!doc.ok()) {
        Json list = Json::array();
        for (const ModelIssue& i : issues)
            list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
        throw CommandError("invalid_document", doc.error().message,
                           doc.error().hint.empty() ? "model.info {\"path\":\"" + rel + "\"} lists every issue."
                                                    : doc.error().hint,
                           Json::object({{"path", rel}, {"issues", list}}));
    }

    std::vector<std::string> warnings;
    auto drawn = draw_model_variants(*doc, request, warnings);
    if (!drawn.ok()) {
        const std::string& message = drawn.error().message;
        throw CommandError(message.rfind("/", 0) == 0 ? "invalid_argument" : "failed",
                           std::string(kCommand) + ": " + message, drawn.error().hint);
    }

    struct Planned {
        int k = 0;
        std::string document, picture;
        ModelKnobValues values;
        Json json;
    };
    std::vector<Planned> planned;
    std::vector<std::string> existing;
    for (std::size_t i = 0; i < drawn->size(); ++i) {
        Planned p;
        p.k = int(i) + 1;
        p.document = std::format("{}/{}.v{}{}", folder, name, p.k, kModelDocSuffix);
        p.picture = std::format("{}/{}.v{}.preview.png", folder, name, p.k);
        p.values = (*drawn)[i];
        p.json = model_variant_document(*json, p.values);
        // every variant must read as a document before anything is written
        std::vector<ModelIssue> variantIssues;
        auto check = parse_model_doc(p.json, p.document, &variantIssues);
        if (!check.ok())
            fail("failed",
                 "Variant " + std::to_string(p.k) + " (" + label_of(p.values) +
                     ") is not a valid document: " + check.error().message,
                 "Narrow the knob's min and max, or `ranges`, so every value the draw can give is one the nodes "
                 "accept.");
        std::error_code ec;
        // only the documents count: a preview left by a discarded variant is drawn again over (it is a picture of the document)
        if (std::filesystem::exists(project_file(projectDir, p.document), ec)) existing.push_back(p.document);
        planned.push_back(std::move(p));
    }
    if (!existing.empty() && !overwrite && !dryRun)
        fail("exists",
             std::to_string(existing.size()) +
                 " variant document(s) of an earlier run are there: " + join(existing, ", ") + ".",
             "Pass overwrite: true to replace them, or `out` for another folder (a variant you kept may have been "
             "edited).");

    Json items = Json::array(), sheetItems = Json::array();
    std::vector<std::string> failedPreviews;
    for (Planned& p : planned) {
        Json item = Json::object({{"n", p.k}, {"document", p.document}, {"knobs", knob_values_json(p.values)}});
        if (preview) item["preview"] = p.picture;
        if (!dryRun) {
            std::string err;
            if (!tooling_detail::write_file(project_write_file(projectDir, p.document), dump_json(p.json), &err))
                fail("failed", "Cannot write '" + p.document + "': " + err, "Check that the folder is writable.");
            if (preview) {
                try {
                    Json shown = model_preview_json(projectDir, Json::object({{"path", p.document},
                                                                              {"out", p.picture},
                                                                              {"overwrite", true},
                                                                              {"views", 4},
                                                                              {"cell", 192}}));
                    item["stats"] = shown["stats"];
                } catch (const CommandError& e) {
                    item.erase("preview");
                    item["previewError"] = e.what();
                    failedPreviews.push_back(p.document);
                }
            }
        }
        items.push_back(item);
        sheetItems.push_back(Json::object({{"model", p.document},
                                           {"label", "v" + std::to_string(p.k) + ": " + label_of(p.values)},
                                           {"candidate", true},
                                           {"knobs", knob_values_json(p.values)}}));
    }
    if (!failedPreviews.empty())
        warnings.push_back("No preview could be drawn for " + join(failedPreviews, ", ") +
                           " (see `previewError`); the documents were written.");

    Json varied = Json::array();
    if (!planned.empty())
        for (const auto& [knob, value] : planned.front().values) varied.push_back(knob);
    Json result = Json::object({{"document", rel},
                                {"seed", request.seed},
                                {"count", planned.size()},
                                {"varied", varied},
                                {"variants", items},
                                {"reviewSheet", Json::object({{"items", sheetItems}})}});
    if (dryRun) result["dryRun"] = true;
    if (!warnings.empty()) result["warnings"] = warnings;
    Json steps = Json::array();
    if (dryRun)
        steps.push_back("Call again without dryRun to write the documents" +
                        std::string(preview ? " and their previews." : "."));
    else {
        steps.push_back("Look at them side by side: review.sheet with the `reviewSheet` of this result (model items, "
                        "each a candidate), "
                        "then review.pick {\"n\": N} keeps one: it is baked as an asset (the knob values go into its "
                        "recipe) and the "
                        "other variant documents move to the review drop folder.");
        steps.push_back("Or bake one yourself: model.bake {\"path\":\"" +
                        (planned.empty() ? rel : planned.front().document) +
                        "\"}. The variant documents are ordinary *.model.json files: factoria export bakes every one "
                        "that is left, so "
                        "delete the ones you do not want.");
    }
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_model_variants_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Draw `count` variants of a model kit from a seed: each is its own small model document with the knob "
        "values set, plus a preview picture.";
    info.description =
        "A model document with `knobs` (docs/MODELING.md, \"Knobs\") is a kit. This draws `count` sets of knob values "
        "from `seed` (the same seed gives the same variants) and writes each as <name>.v<k>.model.json next to the "
        "document (or in `out`), with <name>.v<k>.preview.png: a document a game can bake as it is. Numbers are drawn "
        "between min and max (or `ranges`) and snapped to the step, choices uniformly, a colour from its choices or as "
        "a hue and brightness jitter of its default; a switch only varies when it is in `vary`. Duplicates are "
        "skipped. The result lists each variant's knob values and a ready `reviewSheet` for review.sheet. "
        "Example: {\"path\":\"assets/models/house.model.json\",\"count\":6,\"seed\":3}" FA_COMMAND_DETAILS
        "`vary` (knob names) limits what changes; `ranges` ({knob: [min, max]}) narrows a number knob inside its "
        "declared "
        "range. A number knob whose default, min and max are whole numbers and has no `step` steps by 1. At most 24 "
        "variants a call; files of an earlier run are replaced only with overwrite true; dryRun writes nothing. The "
        "variant documents are ordinary model documents, so `factoria export` bakes the ones you leave: review.sheet "
        "with `candidate` items and review.pick keep one (baked, its knobs recorded in the recipe) and move the rest "
        "away.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"path"})},
         {"properties",
          Json::object(
              {{"path",
                Json::object({{"type", "string"},
                              {"description", "The model document (with knobs), project-relative, under assets/, "
                                              "ending in .model.json."}})},
               {"count", Json::object({{"type", "integer"},
                                       {"minimum", 1},
                                       {"maximum", kModelVariantsMax},
                                       {"default", 4},
                                       {"description", "How many variants to draw."}})},
               {"vary", Json::object({{"type", "array"},
                                      {"items", Json::object({{"type", "string"}})},
                                      {"description", "Names of the knobs to vary. Left out: every number, choice and "
                                                      "colour knob (switches only when named)."}})},
               {"ranges", Json::object({{"type", "object"},
                                        {"description", "{knob: [min, max]}: narrows a number knob inside its declared "
                                                        "range for this draw."}})},
               {"seed",
                Json::object({{"type", "integer"},
                              {"minimum", 0},
                              {"maximum", 4294967295.0},
                              {"default", 1},
                              {"description", "The seed of the draw: the same seed gives the same variants."}})},
               {"out", Json::object({{"type", "string"},
                                     {"x-fa-path", "write"},
                                     {"description", "Folder under assets/ for the variant files. Left out: the "
                                                     "document's own folder."}})},
               {"preview", Json::object({{"type", "boolean"},
                                         {"default", true},
                                         {"description", "Draw a preview picture (model.preview, 4 views) next to "
                                                         "each variant."}})},
               {"dryRun", Json::object({{"type", "boolean"},
                                        {"default", false},
                                        {"description", "Only list the variants that would be written."}})},
               {"overwrite", Json::object({{"type", "boolean"},
                                           {"default", false},
                                           {"description", "Replace the files of an earlier run."}})}})}});
    mark_paths(info.inputSchema, "read", {"path"});
    registry.add(info, [projectDir](const Json& args) {
        return model_variants_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
