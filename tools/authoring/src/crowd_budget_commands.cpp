// crowd.budget: what the Crowd components of a scene cost on each graphics preset, with the fix for each item over budget (M115.2,
// docs/performance/PERFORMANCE_BUDGETS.md, "Crowds and animation rates"). It reads: the scene is loaded into a scratch world (or the open world is read), the
// models are read for their joints and clips, nothing is baked, drawn or changed, so the same scene and arguments always give the same numbers.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <format>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/render/graphics_preset.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// The palette image of a camera job: kPrevPaletteWidth x kPrevPaletteMaxRows RGBA32F texels (render_internal.h). Palettes past it are drawn in bind pose.
constexpr std::uint64_t kPaletteImageTexels = 1024ull * 1024ull;
// The cells per side the spawn area of a crowd is sampled with: 16 x 16 cells, each one a share of the area's agents.
constexpr int kAreaGrid = 16;

constexpr std::array<const char*, 4> kPresetNames = {"low", "medium", "high", "ultra"};
constexpr std::array<render::GraphicsPreset, 4> kPresets = {render::GraphicsPreset::Low, render::GraphicsPreset::Medium,
                                                            render::GraphicsPreset::High,
                                                            render::GraphicsPreset::Ultra};

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

struct ClipCost {
    std::string name;
    int frames = 0;
    std::uint64_t texels = 0;
};

// What one Crowd of the scene is, as far as the budget needs it.
struct CrowdInfo {
    std::string id;
    std::string model;
    std::string impostor;
    std::int64_t count = 0;           // Crowd.count clamped to 0..kMaxCrowdAgents
    int bones = 0;                    // joints of all skins (what a pose costs), 0 when the model could not be read
    std::uint64_t paletteTexels = 0;  // texels of one palette of the model (all skins)
    std::vector<ClipCost> clips;      // the clips Crowd.clips names that the model has
    bool modelOk = false;
    Vec3 lo{0, 0, 0}, hi{0, 0, 0};  // the spawn area (a point when the crowd has none)
    // Agents per tier on the preset being measured (CrowdTier order Full, Baked, Impostor), after the preset's cap.
    std::array<std::int64_t, 3> tier{0, 0, 0};
};

bool read_vec3(const Json& v, Vec3& out) {
    if (!v.is_array() || v.size() != 3) return false;
    double n[3];
    for (int i = 0; i < 3; ++i) {
        if (!v[std::size_t(i)].is_number()) return false;
        n[i] = v[std::size_t(i)].get<double>();
        if (!std::isfinite(n[i])) return false;
    }
    out = {float(n[0]), float(n[1]), float(n[2])};
    return true;
}

// The spawn area as {lo, hi}; the entity's own position when the crowd has no box.
void read_area(const World& world, Entity e, const Crowd& c, CrowdInfo& out) {
    const Vec3 at = world.world_matrix(e).translation();
    out.lo = out.hi = at;
    Vec3 lo, hi;
    if (c.spawnArea.is_object() && c.spawnArea.contains("min") && c.spawnArea.contains("max") &&
        read_vec3(c.spawnArea["min"], lo) && read_vec3(c.spawnArea["max"], hi)) {
        out.lo = {std::min(lo.x, hi.x), std::min(lo.y, hi.y), std::min(lo.z, hi.z)};
        out.hi = {std::max(lo.x, hi.x), std::max(lo.y, hi.y), std::max(lo.z, hi.z)};
    }
}

// The agents of `info` in each tier for a viewer at `viewer`: the spawn area is sampled on a kAreaGrid x kAreaGrid grid (its middle height), each
// cell is a share of the agents, and the shares go to the tier of the cell's distance. Integer shares by the largest remainder, so the three add
// up to the count and the same inputs always give the same split.
std::array<std::int64_t, 3> split_tiers(const CrowdInfo& info, Vec3 viewer, const render::QualityLimits& q) {
    std::array<std::int64_t, 3> cells{0, 0, 0};
    const float y = 0.5f * (info.lo.y + info.hi.y);
    for (int iz = 0; iz < kAreaGrid; ++iz) {
        for (int ix = 0; ix < kAreaGrid; ++ix) {
            const float fx = (float(ix) + 0.5f) / float(kAreaGrid), fz = (float(iz) + 0.5f) / float(kAreaGrid);
            const Vec3 p{info.lo.x + (info.hi.x - info.lo.x) * fx, y, info.lo.z + (info.hi.z - info.lo.z) * fz};
            const float d = length(p - viewer);
            ++cells[d < q.animationFullRateDistance ? 0 : (d < q.animatedImpostorDistance ? 1 : 2)];
        }
    }
    const std::int64_t total = std::int64_t(kAreaGrid) * kAreaGrid;
    std::array<std::int64_t, 3> out{0, 0, 0}, rem{0, 0, 0};
    std::int64_t given = 0;
    for (int t = 0; t < 3; ++t) {
        out[std::size_t(t)] = info.count * cells[std::size_t(t)] / total;
        rem[std::size_t(t)] = info.count * cells[std::size_t(t)] % total;
        given += out[std::size_t(t)];
    }
    for (std::int64_t left = info.count - given; left > 0; --left) {
        int best = 0;
        for (int t = 1; t < 3; ++t)
            if (rem[std::size_t(t)] > rem[std::size_t(best)]) best = t;
        ++out[std::size_t(best)];
        rem[std::size_t(best)] = -1;
    }
    return out;
}

Json vec_json(Vec3 v) { return Json::array({round3(v.x), round3(v.y), round3(v.z)}); }

Json finding(const char* kind, const std::string& preset, const std::string& crowd, const std::string& message,
             const std::string& hint, Json fix) {
    return Json::object({{"kind", kind},
                         {"preset", preset},
                         {"crowd", crowd},
                         {"message", message},
                         {"hint", hint},
                         {"fix", std::move(fix)}});
}

}  // namespace

void register_crowd_budget_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"crowd.budget",
         "What the crowds of a scene cost on each graphics preset: agents per tier, baked texels, draw calls, palette "
         "texels, with the fixes.",
         "Reads the `scene` (a project scene file; default the open world) and, for each graphics preset (`preset`; "
         "default all four), works "
         "out how many agents of every Crowd stand in the three tiers (full: their own pose; baked: a baked clip; "
         "impostor: an animated card, "
         "or still baked when the Crowd has no `impostor`) and what that costs. The agents are taken to be spread "
         "evenly over the spawnArea "
         "and seen from `viewer` (default: the main camera). Nothing is baked, drawn or changed. Returns {ok, source, "
         "viewer, crowds, "
         "presets: [{preset, limits, agents, bakedTexels, bakedTexelsBudget, drawCalls, paletteTexelsPerFrame, "
         "paletteTexelsCap, findings, "
         "ok}], findings, notes}; a finding is {kind, preset, crowd, message, hint, fix} and `fix` is a "
         "scene.set_component call or null. "
         "Example: crowd.budget {\"preset\":\"low\"}. Docs: docs/performance/PERFORMANCE_BUDGETS.md, \"Crowds and "
         "animation rates\"." FA_COMMAND_DETAILS
         "The tiers: full up to animationFullRateDistance metres from the viewer, baked up to "
         "animatedImpostorDistance, impostor beyond. "
         "The viewer is the position of the active primary Camera with the lowest depth; with no camera, the middle of "
         "the first crowd's "
         "area (and a note says so). `crowds` lists {id, model, count, bones, paletteTexels, clips: [{name, frames, "
         "texels}], impostor}; "
         "`limits` the five QualityLimits of the preset; `agents` {requested, drawn, full, baked, impostor}. "
         "`drawCalls` counts one instanced "
         "call per tier and clip for each crowd and per atlas (the cards of a crowd share one), and every mesh part of "
         "the model is one more "
         "call of each. `paletteTexelsPerFrame` is at most what one camera's frame uploads: 3 texels per joint for "
         "every full agent plus "
         "every distinct baked frame used (the agents of a crowd's baked clips share frames); `paletteTexelsCap` is "
         "what the palette image "
         "of a camera holds (palettes past it are drawn in bind pose). `bakedTexels` is the RGBA32F texels the baked "
         "clips of the preset keep "
         "(16 bytes each) against `bakedTexelsBudget`. `findings` are what is over a preset's budget; `fix` is "
         "non-null only when one edit "
         "of a single crowd of the open world helps (the distances and caps are the preset's: the hint says what to "
         "change). Clips are baked "
         "at 30 samples a second (a clip of 2 s has 60 frames). A model or clip that cannot be read is a finding of "
         "kind \"model\" or "
         "\"clip\" with the reason. The agents the preset's maxCrowdAgents drops are the farthest ones, and a crowd "
         "with no agent in a tier "
         "costs nothing in it.",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "scene":{"type":"string","x-fa-path":"read","description":"Project scene file to measure, e.g. \"scenes/town.scene.json\". Default: the open world."},
               "preset":{"type":"string","enum":["low","medium","high","ultra"],"description":"One graphics preset. Default: all four."},
               "viewer":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"[x, y, z] metres the distances are measured from. Default: the main camera."}}})"),
         true, "game"},
        [&I](const Json& a) {
            std::vector<std::size_t> which;
            if (a.contains("preset") && !a["preset"].is_null()) {
                const std::string name = a["preset"].is_string() ? a["preset"].get<std::string>() : std::string();
                const auto it =
                    std::find_if(kPresetNames.begin(), kPresetNames.end(), [&](const char* n) { return name == n; });
                if (it == kPresetNames.end())
                    throw CommandError("invalid_argument", std::format("`preset` '{}' is not a graphics preset.", name),
                                       "Use \"low\", \"medium\", \"high\" or \"ultra\", or leave it out for all four.");
                which.push_back(std::size_t(it - kPresetNames.begin()));
            } else {
                for (std::size_t i = 0; i < kPresets.size(); ++i) which.push_back(i);
            }
            bool haveViewer = false;
            Vec3 viewer{0, 0, 0};
            if (a.contains("viewer") && !a["viewer"].is_null()) {
                if (!read_vec3(a["viewer"], viewer))
                    throw CommandError("invalid_argument", "`viewer` must be [x, y, z], three finite numbers.",
                                       "Example: \"viewer\": [0, 1.7, 0].");
                haveViewer = true;
            }

            // The world to read: the open one, or a scratch one loaded from the scene file.
            World scratch;
            World* world = &I.world;
            std::string source = "open world";
            const bool fromFile = a.contains("scene") && !a["scene"].is_null();
            if (fromFile) {
                if (!a["scene"].is_string())
                    throw CommandError("invalid_argument", "`scene` must be a project path.",
                                       "Use a path such as scenes/town.scene.json.");
                auto scenePath = fs::normalize_checked(a["scene"].get<std::string>());
                if (!scenePath.ok() || fs::is_absolute(scenePath.value()))
                    throw CommandError("invalid_argument",
                                       "`scene` '" + a["scene"].get<std::string>() +
                                           "' is not a project-relative path.",
                                       "Use a path such as scenes/town.scene.json.");
                auto text = fs::read_text(scenePath.value());
                if (!text.ok())
                    throw CommandError("not_found",
                                       "Cannot read scene '" + scenePath.value() + "': " + text.error().message,
                                       text.error().hint);
                auto parsed = parse_json(text.value(), scenePath.value());
                if (!parsed.ok()) throw CommandError("invalid_argument", parsed.error().message, parsed.error().hint);
                LoadReport report = load_scene(scratch, parsed.value(), scenePath.value());
                if (report.error_count() > 0) {
                    std::string detail;
                    std::size_t shown = 0;
                    for (const LoadMessage& m : report.messages)
                        if (m.severity == LoadMessage::Severity::Error && ++shown <= 5)
                            detail += "\n  " + m.to_string();
                    throw CommandError(
                        "invalid_argument",
                        "Cannot measure '" + scenePath.value() + "': it has " + std::to_string(report.error_count()) +
                            " load error(s):" + detail,
                        "Fix the file first (project.validate lists every problem with its JSON pointer).");
                }
                world = &scratch;
                source = scenePath.value();
            }

            // The crowds, in entity order, and the viewer.
            std::vector<CrowdInfo> crowds;
            std::set<std::string> modelProblems;
            Json findings = Json::array();
            std::map<std::string, std::shared_ptr<const SkeletonAsset>> skeletons;
            world->each<Crowd>([&](Entity e, Crowd& c) {
                if (!world->active_in_hierarchy(e)) return;
                CrowdInfo info;
                info.id = world->id_of(e);
                info.model = c.model;
                info.impostor = c.impostor;
                info.count = std::clamp<std::int64_t>(c.count, 0, kMaxCrowdAgents);
                read_area(*world, e, c, info);
                if (!c.model.empty()) {
                    auto sk = skeletons.find(c.model);
                    if (sk == skeletons.end()) {
                        auto loaded = load_skeleton(c.model);
                        if (!loaded.ok()) {
                            findings.push_back(
                                finding("model", "", info.id,
                                        "Crowd '" + info.id + "' model '" + c.model +
                                            "' cannot be read: " + loaded.error().message,
                                        loaded.error().hint.empty()
                                            ? "Check Crowd.model (a skinned .glb or .gltf of the project)."
                                            : loaded.error().hint,
                                        Json()));
                        }
                        sk = skeletons.emplace(c.model, loaded.ok() ? loaded.value() : nullptr).first;
                    }
                    if (sk->second) {
                        const SkeletonAsset& s = *sk->second;
                        info.modelOk = true;
                        info.paletteTexels = bake_texel_count(s, 1);
                        info.bones = int(info.paletteTexels / 3);
                        std::set<std::string> seen;
                        if (c.clips.is_object()) {
                            for (auto it = c.clips.begin(); it != c.clips.end(); ++it) {
                                if (!it.value().is_string() || it.value().get<std::string>().empty()) continue;
                                const std::string clip = it.value().get<std::string>();
                                if (!seen.insert(clip).second) continue;
                                const int index = s.find_clip(clip);
                                if (index < 0) {
                                    const std::vector<std::string> names = s.clip_names();
                                    findings.push_back(finding("clip", "", info.id,
                                                               "Crowd '" + info.id + "' clip '" + clip + "' (" +
                                                                   it.key() + ") is not a clip of '" + c.model + "'.",
                                                               "Use one of its clips." + did_you_mean(clip, names),
                                                               Json()));
                                    continue;
                                }
                                ClipCost cost;
                                cost.name = clip;
                                cost.frames =
                                    bake_frame_count(s.clips[std::size_t(index)].duration, kBakeDefaultFps, true);
                                cost.texels = cost.frames > 0 ? bake_texel_count(s, cost.frames) : 0;
                                if (cost.frames == 0)
                                    findings.push_back(
                                        finding("clip", "", info.id,
                                                std::format("Crowd '{}' clip '{}' is {} s long: more than {} frames at "
                                                            "{} samples a second, so it cannot be baked.",
                                                            info.id, clip, round3(s.clips[std::size_t(index)].duration),
                                                            kBakeMaxFrames, kBakeDefaultFps),
                                                "Cut the clip shorter (anim.create_clip, or a shorter take) before the "
                                                "crowd plays it.",
                                                Json()));
                                else
                                    info.clips.push_back(std::move(cost));
                            }
                        }
                    }
                }
                crowds.push_back(std::move(info));
            });

            std::string viewerSource = "given";
            if (!haveViewer) {
                Entity best = kNullEntity;
                int bestDepth = 0;
                world->each<Camera>([&](Entity e, Camera& c) {
                    if (!c.primary || !c.renderTarget.empty() || !world->active_in_hierarchy(e)) return;
                    if (best == kNullEntity || c.depth < bestDepth) {
                        best = e;
                        bestDepth = c.depth;
                    }
                });
                if (best != kNullEntity) {
                    viewer = world->world_matrix(best).translation();
                    viewerSource = "camera '" + world->id_of(best) + "'";
                } else if (!crowds.empty()) {
                    viewer = 0.5f * (crowds[0].lo + crowds[0].hi);
                    viewerSource = "none: the middle of the first crowd's area";
                } else {
                    viewerSource = "none";
                }
            }

            Json notes = Json::array();
            if (crowds.empty())
                notes.push_back("The scene has no active Crowd component: there is nothing to measure.");
            if (viewerSource.rfind("none", 0) == 0 && !crowds.empty())
                notes.push_back("The scene has no camera and no `viewer` was given: the viewer stands in the middle of "
                                "the first crowd, so most of its agents count as near. Pass `viewer`.");
            notes.push_back("Draw calls count one call per tier and clip of each crowd; every mesh part of the model "
                            "draws once more in each.");

            Json crowdsOut = Json::array();
            for (const CrowdInfo& c : crowds) {
                Json clips = Json::array();
                for (const ClipCost& k : c.clips)
                    clips.push_back(Json::object({{"name", k.name}, {"frames", k.frames}, {"texels", k.texels}}));
                crowdsOut.push_back(Json::object({{"id", c.id},
                                                  {"model", c.model},
                                                  {"count", c.count},
                                                  {"bones", c.bones},
                                                  {"paletteTexels", c.paletteTexels},
                                                  {"clips", clips},
                                                  {"impostor", c.impostor}}));
            }

            // Findings that do not depend on a preset (a model or clip that cannot be read) are listed once, at the top.
            Json presetsOut = Json::array();
            bool allOk = findings.empty();
            for (const std::size_t pi : which) {
                const std::string presetName = kPresetNames[pi];
                const render::QualityLimits q = render::graphics_preset_table(kPresets[pi]).limits;
                Json pf = Json::array();
                std::int64_t requested = 0;
                for (CrowdInfo& c : crowds) {
                    c.tier = split_tiers(c, viewer, q);
                    if (c.impostor.empty()) {  // no atlas: the far agents stay baked
                        c.tier[1] += c.tier[2];
                        c.tier[2] = 0;
                    }
                    requested += c.count;
                }
                // maxCrowdAgents: the nearest agents stay, so the far tier loses its agents first, then the baked one, then the full one,
                // and the last crowd of the scene first inside a tier.
                std::int64_t drop = std::max<std::int64_t>(0, requested - std::int64_t(q.maxCrowdAgents));
                const std::int64_t dropped = drop;
                for (int t = 2; t >= 0 && drop > 0; --t) {
                    for (std::size_t i = crowds.size(); i-- > 0 && drop > 0;) {
                        const std::int64_t d = std::min(drop, crowds[i].tier[std::size_t(t)]);
                        crowds[i].tier[std::size_t(t)] -= d;
                        drop -= d;
                    }
                }
                std::array<std::int64_t, 3> total{0, 0, 0};
                std::uint64_t paletteTexels = 0;
                std::map<std::pair<std::string, std::string>, std::pair<const ClipCost*, std::int64_t>> bakedClips;
                std::set<std::string> atlases;
                std::array<std::int64_t, 3> calls{0, 0, 0};
                for (const CrowdInfo& c : crowds) {
                    for (int t = 0; t < 3; ++t) total[std::size_t(t)] += c.tier[std::size_t(t)];
                    if (c.tier[0] > 0) {
                        calls[0] += 1;
                        paletteTexels += std::uint64_t(c.tier[0]) * c.paletteTexels;
                    }
                    if (c.tier[1] > 0) {
                        const std::int64_t groups =
                            std::max<std::int64_t>(1, std::min<std::int64_t>(std::int64_t(c.clips.size()), c.tier[1]));
                        calls[1] += groups;
                        for (const ClipCost& k : c.clips) {
                            auto& entry = bakedClips[{c.model, k.name}];
                            entry.first = &k;
                            entry.second += c.tier[1];
                        }
                    }
                    if (c.tier[2] > 0) atlases.insert(c.impostor);
                }
                calls[2] = std::int64_t(atlases.size());
                std::uint64_t bakedTexels = 0;
                for (const auto& [key, entry] : bakedClips) {
                    bakedTexels += entry.first->texels;
                    // Every agent of the clip may be at another frame: at most one frame per agent is in use.
                    paletteTexels +=
                        std::uint64_t(std::min<std::int64_t>(entry.second, entry.first->frames)) *
                        (entry.first->frames > 0 ? entry.first->texels / std::uint64_t(entry.first->frames) : 0);
                }
                const std::uint64_t bakedBudget = std::uint64_t(std::max(q.bakedAnimationTexels, 0));

                const bool single = crowds.size() == 1 && !fromFile;
                if (dropped > 0) {
                    Json fix;
                    const std::int64_t keep = std::max<std::int64_t>(0, std::int64_t(q.maxCrowdAgents));
                    if (single)
                        fix = Json::object({{"command", "scene.set_component"},
                                            {"args", Json::object({{"id", crowds[0].id},
                                                                   {"component", "Crowd"},
                                                                   {"fields", Json::object({{"count", keep}})}})}});
                    pf.push_back(
                        finding("agents", presetName, "",
                                std::format("{} asks for {} agents and draws {}: {} are dropped (the farthest first).",
                                            presetName, requested, requested - dropped, dropped),
                                std::format("Make the crowds of the scene add up to at most {} agents (Crowd.count), "
                                            "or lower the density on this preset.",
                                            keep),
                                fix));
                }
                if (bakedTexels > bakedBudget)
                    pf.push_back(
                        finding("bakedTexels", presetName, "",
                                std::format("{} keeps {} baked texels ({} MB) and its budget is {} ({} MB): the clips "
                                            "that do not fit are not baked and their agents are drawn skinned.",
                                            presetName, bakedTexels, round3(double(bakedTexels) * 16.0 / 1048576.0),
                                            bakedBudget, round3(double(bakedBudget) * 16.0 / 1048576.0)),
                                "Name fewer clips in Crowd.clips, use a model with fewer joints, or shorten the clips "
                                "(a texel is a quarter of a joint's row of the pose, 30 frames a second).",
                                Json()));
                if (paletteTexels > kPaletteImageTexels)
                    pf.push_back(finding(
                        "paletteTexels", presetName, "",
                        std::format("{} uploads up to {} palette texels a frame and a camera's palette image holds {}: "
                                    "the agents past it are drawn in bind pose.",
                                    presetName, paletteTexels, kPaletteImageTexels),
                        std::format("Fewer agents must be skinned by their own pose: lower animationFullRateDistance "
                                    "(now {} m) in the preset's limits, or have fewer agents near the camera.",
                                    round3(q.animationFullRateDistance)),
                        Json()));
                if (pf.size() > 0) allOk = false;
                presetsOut.push_back(Json::object(
                    {{"preset", presetName},
                     {"limits", Json::object({{"animationFullRateDistance", round3(q.animationFullRateDistance)},
                                              {"animationBakedDistance", round3(q.animationBakedDistance)},
                                              {"animatedImpostorDistance", round3(q.animatedImpostorDistance)},
                                              {"maxCrowdAgents", q.maxCrowdAgents},
                                              {"bakedAnimationTexels", q.bakedAnimationTexels}})},
                     {"agents", Json::object({{"requested", requested},
                                              {"drawn", requested - dropped},
                                              {"full", total[0]},
                                              {"baked", total[1]},
                                              {"impostor", total[2]}})},
                     {"bakedTexels", bakedTexels},
                     {"bakedTexelsBudget", bakedBudget},
                     {"drawCalls", Json::object({{"full", calls[0]},
                                                 {"baked", calls[1]},
                                                 {"impostor", calls[2]},
                                                 {"total", calls[0] + calls[1] + calls[2]}})},
                     {"paletteTexelsPerFrame", paletteTexels},
                     {"paletteTexelsCap", kPaletteImageTexels},
                     {"findings", pf},
                     {"ok", pf.empty()}}));
            }

            Json out =
                Json::object({{"ok", allOk},
                              {"source", source},
                              {"viewer", Json::object({{"position", vec_json(viewer)}, {"source", viewerSource}})},
                              {"crowds", crowdsOut},
                              {"presets", presetsOut},
                              {"findings", findings},
                              {"notes", notes}});
            return out;
        });
    // Capabilities (capability.h): it reads project files (the scene, the models) and changes nothing.
    declare_command_capabilities(I.commands, {{"crowd.budget", capability_sets::reads()}});
}

}  // namespace fa
