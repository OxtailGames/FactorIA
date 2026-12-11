// Tilemap.rules at run time (M102): resolving the targets of the rules, refusing maps the evaluator must not be given, the
// evaluation of one entity and the per-frame hook. The rules themselves are parsed and evaluated in fa/scene/tile_rules.h.
#include "fa/runtime/tile_rules_runtime.h"

#include <algorithm>
#include <span>
#include <utility>

#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"

namespace fa {

std::size_t TileRulesRun::changed() const {
    std::size_t n = 0;
    for (const TileRulesOutcome& o : outputs) n += o.changes.size();
    return n;
}

namespace {

bool has_rules(const Json& rules) { return (rules.is_object() || rules.is_array()) && !rules.empty(); }

// "" when `tm` can be given to the evaluator: `tiles` holds exactly width x height cells (so a map that claims a huge size with a
// short array is refused before anything is sized from the claim) and so does `logic`, when there is one.
std::string map_problem(const Tilemap& tm, const std::string& who) {
    const TilemapSize size = tilemap_size(tm);
    if (size.empty())
        return who +
               " has no tiles: the rules write into a width x height grid of `tiles` (all -1 is fine), so give it one.";
    const std::uint64_t cells = std::uint64_t(size.width) * std::uint64_t(size.height);
    if (std::uint64_t(tm.tiles.size()) != cells)
        return who + " has " + std::to_string(tm.tiles.size()) + " tiles but its width x height is " +
               std::to_string(size.width) + " x " + std::to_string(size.height) + " = " + std::to_string(cells) +
               ": make `tiles` hold width x height values.";
    if (!tm.logic.empty() && std::uint64_t(tm.logic.size()) != cells)
        return who + " has " + std::to_string(tm.logic.size()) + " logic values but its width x height is " +
               std::to_string(size.width) + " x " + std::to_string(size.height) + " = " + std::to_string(cells) +
               ": make `logic` the size of `tiles` (or empty).";
    return {};
}

// A rule set the evaluator can be given without reading out of a vector: what parse_tile_rules guarantees, checked again for a
// TileRules that somebody built by hand.
std::string rules_problem(const TileRules& rules) {
    for (std::size_t i = 0; i < rules.rules.size(); ++i) {
        const TileRule& r = rules.rules[i];
        const std::string where = "/rules/rules/" + std::to_string(i) + ": rule '" + r.name + "'";
        if (r.size < 1 || r.size > kMaxPatternSize || (r.size % 2) == 0 ||
            r.pattern.size() != std::size_t(r.size) * std::size_t(r.size))
            return where + " has a pattern that is not N x N with N odd 1..7.";
        if (!r.weights.empty() && r.weights.size() != r.tiles.size())
            return where + " has " + std::to_string(r.weights.size()) + " weights for " +
                   std::to_string(r.tiles.size()) + " tiles: give one weight per tile.";
        if (r.hasStamp &&
            (r.stamp.w < 1 || r.stamp.h < 1 || r.stamp.tiles.size() != std::size_t(r.stamp.w) * std::size_t(r.stamp.h)))
            return where + " has a stamp whose tiles are not w x h.";
        if (!r.hasStamp && r.tiles.empty()) return where + " writes no tiles.";
    }
    return {};
}

bool is_tilemap(World& world, Entity e) { return e && world.get<Tilemap>(e) != nullptr; }

// The Tilemap entity a rule's `target` names: a child of `self` first, then a sibling.
Entity find_target(World& world, Entity self, const std::string& name) {
    for (Entity c : world.children(self))
        if (c != self && world.info(c).name == name && is_tilemap(world, c)) return c;
    const Entity parent = world.parent(self);
    if (parent) {
        for (Entity c : world.children(parent))
            if (c != self && world.info(c).name == name && is_tilemap(world, c)) return c;
    } else {
        for (Entity c : world.roots())
            if (c != self && world.info(c).name == name && is_tilemap(world, c)) return c;
    }
    return {};
}

// Names a rule can target: the Tilemap children and siblings of `self`, in world order, without repeats.
std::vector<std::string> target_candidates(World& world, Entity self) {
    std::vector<std::string> out;
    auto add = [&](Entity c) {
        if (c == self || !is_tilemap(world, c)) return;
        const std::string& n = world.info(c).name;
        if (!n.empty() && std::find(out.begin(), out.end(), n) == out.end()) out.push_back(n);
    };
    for (Entity c : world.children(self)) add(c);
    const Entity parent = world.parent(self);
    if (parent) {
        for (Entity c : world.children(parent)) add(c);
    } else {
        for (Entity c : world.roots()) add(c);
    }
    return out;
}

struct Resolved {
    std::vector<TileRuleTarget> targets;  // in the order the rules first name them; "" is the entity's own Tilemap
    std::vector<Entity> entities;         // the entity of each target
    std::vector<std::string> skipped;     // not strict: the targets that were left out (missing, or not width x height)
};

// Resolves every target the rules name. A target that is not found is an error (strict) or left out (the rule is then skipped by
// the evaluator). A target whose tiles do not hold width x height cells is an error (strict) or left out.
Result<Resolved> resolve_targets(World& world, Entity self, Tilemap& tm, const TileRules& rules, bool strict) {
    Resolved out;
    std::vector<std::string> done;
    for (std::size_t i = 0; i < rules.rules.size(); ++i) {
        const std::string& name = rules.rules[i].target;
        if (std::find(done.begin(), done.end(), name) != done.end()) continue;
        done.push_back(name);
        if (name.empty()) {
            out.targets.push_back({"", &tm, 0});
            out.entities.push_back(self);
            continue;
        }
        const Entity found = find_target(world, self, name);
        if (!found) {
            if (!strict) {
                out.skipped.push_back(name);
                continue;
            }
            const std::vector<std::string> names = target_candidates(world, self);
            return Error{
                "/rules/rules/" + std::to_string(i) + "/target: rule '" + rules.rules[i].name +
                    "' writes to the Tilemap '" + name + "', but '" + world.info(self).name +
                    "' has no child or sibling Tilemap entity with that name. " + did_you_mean(name, names),
                "A `target` is the NAME of a Tilemap entity that is a child of the entity holding the rules or has "
                "the same parent; \"\" writes the rules' own Tilemap."};
        }
        Tilemap* t = world.get<Tilemap>(found);
        const std::string problem = map_problem(*t, "The target Tilemap '" + name + "'");
        if (!problem.empty()) {
            if (!strict) {
                out.skipped.push_back(name);
                continue;
            }
            return Error{"/rules/rules/" + std::to_string(i) + "/target: " + problem,
                         "Give the target the size of the map that holds the rules."};
        }
        out.targets.push_back({name, t, 0});
        out.entities.push_back(found);
    }
    return out;
}

// Which entity each non-empty target of `rules` resolves to now (0 = none, or one the evaluator would refuse). The hook compares it
// with the one of the last evaluation: a target that appears, is renamed or is destroyed makes the map be evaluated again.
std::vector<std::uint64_t> target_signature(World& world, Entity self, const TileRules& rules) {
    std::vector<std::string> done;
    std::vector<std::uint64_t> out;
    for (const TileRule& r : rules.rules) {
        if (r.target.empty() || std::find(done.begin(), done.end(), r.target) != done.end()) continue;
        done.push_back(r.target);
        const Entity found = find_target(world, self, r.target);
        const Tilemap* t = found ? world.get<Tilemap>(found) : nullptr;
        out.push_back(t && map_problem(*t, "target").empty() ? found.bits() : 0);
    }
    return out;
}

}  // namespace

Result<TileRules> parse_entity_tile_rules(const Tilemap& tm) {
    auto parsed = parse_tile_rules(tm.rules);
    if (!parsed.ok()) return parsed;
    const std::string problem = rules_problem(*parsed);
    if (!problem.empty())
        return Error{problem, "Fix the rule, or write it as JSON so Tilemap.rules is checked on load."};
    return parsed;
}

Result<TileRulesRun> apply_entity_tile_rules(World& world, Entity e, const TileRules& rules, const TileRegion* region,
                                             bool strict) {
    Tilemap* tm = world.get<Tilemap>(e);
    if (!tm)
        return Error{"Entity '" + world.id_of(e) + "' has no Tilemap component", "Pass the id of a Tilemap entity."};
    TileRulesRun run;
    if (const std::string problem = rules_problem(rules); !problem.empty()) return Error{problem, ""};
    if (const std::string problem = map_problem(*tm, "The Tilemap '" + world.info(e).name + "'"); !problem.empty())
        return Error{problem, "Tilemap.tiles and Tilemap.logic hold width x height cells, row 0 = top."};
    auto resolved = resolve_targets(world, e, *tm, rules, strict);
    if (!resolved.ok()) return resolved.error();
    run.skippedTargets = std::move(resolved->skipped);
    run.region = region ? *region : tile_rules_whole_region(*tm);
    if (run.region.empty()) return run;
    std::vector<TileRuleOutput> outputs = apply_tile_rules(*tm, rules, resolved->targets, run.region);
    for (TileRuleOutput& o : outputs) {
        TileRulesOutcome out;
        out.target = o.target;
        for (std::size_t i = 0; i < resolved->targets.size(); ++i)
            if (resolved->targets[i].name == o.target) out.entity = resolved->entities[i];
        out.changes = std::move(o.changes);
        run.outputs.push_back(std::move(out));
    }
    // The region the evaluator worked on is clipped to the map; report that one.
    const TilemapSize size = tilemap_size(*tm);
    run.region.col0 = std::max(run.region.col0, 0);
    run.region.row0 = std::max(run.region.row0, 0);
    run.region.col1 = std::min(run.region.col1, size.width - 1);
    run.region.row1 = std::min(run.region.row1, size.height - 1);
    return run;
}

Result<std::vector<TilemapIssue>> check_entity_tile_rules(World& world, Entity e, const TileRules& rules) {
    Tilemap* tm = world.get<Tilemap>(e);
    if (!tm)
        return Error{"Entity '" + world.id_of(e) + "' has no Tilemap component", "Pass the id of a Tilemap entity."};
    if (const std::string problem = rules_problem(rules); !problem.empty()) return Error{problem, ""};
    if (const std::string problem = map_problem(*tm, "The Tilemap '" + world.info(e).name + "'"); !problem.empty())
        return Error{problem, "Tilemap.tiles and Tilemap.logic hold width x height cells, row 0 = top."};
    auto tile_count = [](const Tilemap& t) {
        if (t.tileset.empty()) return 0;
        auto img = texture_size(t.tileset);
        return img.ok() ? tileset_tile_count(t, img->width, img->height) : 0;
    };
    std::vector<TileRuleTarget> targets;
    targets.push_back({"", tm, tile_count(*tm)});
    for (const std::string& name : target_candidates(world, e)) {
        const Entity found = find_target(world, e, name);
        if (!found) continue;
        Tilemap* t = world.get<Tilemap>(found);
        if (!map_problem(*t, "target").empty()) continue;  // a target the evaluator would refuse: reported as not found
        targets.push_back({name, t, tile_count(*t)});
    }
    return check_tile_rules(*tm, rules, targets);
}

int TileRulesRuntime::update(World& world) {
    ++pass_;
    int runs = 0;
    world.each<Tilemap>([&](Entity e, Tilemap& tm) {
        if (!has_rules(tm.rules)) return;
        State& st = states_[e.bits()];
        st.pass = pass_;
        if (!world.active_in_hierarchy(e)) return;
        bool whole = false;
        const std::uint64_t revision = world.entity_revision(e);
        if (!st.seen || revision != st.revision) {
            st.revision = revision;
            if (!st.seen || !(st.rulesJson == tm.rules)) {
                st.rulesJson = tm.rules;
                auto parsed = parse_entity_tile_rules(tm);
                st.valid = parsed.ok();
                st.rules = st.valid ? std::move(*parsed) : TileRules{};
                st.reach = tile_rules_reach(st.rules);
                if (!st.valid)
                    FA_WARN("tilemap", "Tilemap rules of '{}' are not used: {}", world.info(e).name,
                            parsed.error().to_string());
                whole = true;
            }
            st.seen = true;
        }
        const TilemapStamp now = tilemap_logic_stamp(tm);
        const TilemapStamp before = st.stamp;
        if (!st.valid || !st.rules.autoEvaluate) {
            st.stamp = now;
            return;
        }
        // A target that appeared, was renamed or was destroyed since the last evaluation: the rules that write to it run again.
        std::vector<std::uint64_t> signature = target_signature(world, e, st.rules);
        if (signature != st.targets) whole = true;
        if (st.retry) whole = true;
        if (!whole && now == before) return;
        st.stamp = now;
        if (tm.logic.empty()) return;
        TileRegion region;
        std::span<const TileEdit> edits;
        const TilemapSize size = tilemap_size(tm);
        const bool wholePass = whole || !tilemap_logic_edits_since(tm, before, edits);
        if (wholePass)
            region = tile_rules_whole_region(tm);
        else
            region = tile_rules_region_for_edits(edits, st.reach, size.width, size.height);
        // An empty region of a whole-map pass means a map with no size: apply says why (and the pass is tried again later).
        if (region.empty() && !wholePass) return;
        auto run = apply_entity_tile_rules(world, e, st.rules, &region, false);
        if (!run.ok()) {
            // A map under construction (logic set, tiles not yet width x height) is not evaluated, and not forgotten: the same
            // region is tried again once the map changes, and the reason is logged once, not every step.
            st.stamp = before;
            st.retry = true;
            const std::string message = run.error().to_string();
            if (message != st.lastError) {
                st.lastError = message;
                FA_WARN("tilemap", "Tilemap rules of '{}' did not run: {}", world.info(e).name, message);
            }
            return;
        }
        st.retry = false;
        st.lastError.clear();
        st.targets = std::move(signature);
        ++evaluations_;
        ++runs;
        if (!run->skippedTargets.empty()) {
            std::string names;
            for (const std::string& n : run->skippedTargets) names += (names.empty() ? "'" : ", '") + n + "'";
            if (names != st.lastSkipped) {
                FA_WARN("tilemap",
                        "Tilemap rules of '{}': the rules that write to {} are skipped (no child or sibling Tilemap of "
                        "that name with width x height tiles). They run once it exists.",
                        world.info(e).name, names);
            }
            st.lastSkipped = names;
        } else {
            st.lastSkipped.clear();
        }
    });
    for (auto it = states_.begin(); it != states_.end();) {
        if (it->second.pass != pass_)
            it = states_.erase(it);
        else
            ++it;
    }
    return runs;
}

}  // namespace fa
