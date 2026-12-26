// Running the rule layers of Tilemaps (M102): the glue between a Tilemap entity, its `rules` and the pure evaluator of
// fa/scene/tile_rules.h. Three users share it: the commands tilemap.apply_rules / tilemap.check_rules, the script calls
// entity.tilemap.applyRules / checkRules (both go through the commands) and the per-frame hook (TileRulesRuntime).
//
// TARGETS. A rule's `target` is the NAME of another Tilemap entity: a child of the entity that holds the rules, or a sibling
// (same parent; a root's siblings are the other roots). Children come first. "" is the entity's own Tilemap.
//
// THE HOOK. Engine::Impl::run_frame calls TileRulesRuntime::update() after the scripts' fixed update and before the physics
// step, so 2D colliders and navigation see the dressed tiles in the same step. Engine::update_tile_rules() runs the same pass
// for a caller that edits a world without playing (the editor after a command). Zero cost for a Tilemap without rules.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/tile_rules.h"
#include "fa/scene/world.h"

namespace fa {

// What an evaluation wrote into one output layer.
struct TileRulesOutcome {
    std::string target;                   // the rules' `target` ("" = the entity's own Tilemap)
    Entity entity;                        // the Tilemap entity that was written
    std::vector<TileRuleChange> changes;  // row-major; `before` is the value to put back
};

struct TileRulesRun {
    TileRegion region;                        // the cells that were evaluated (clipped to the map)
    std::vector<TileRulesOutcome> outputs;    // one per output layer, in the order the rules first name them
    std::vector<std::string> skippedTargets;  // not strict only: targets that were left out, so their rules did not run
    std::size_t changed() const;
};

// Parses entity `e`'s Tilemap.rules (an error names the JSON pointer of the first problem). No rules is an empty TileRules.
Result<TileRules> parse_entity_tile_rules(const Tilemap& tm);

// Evaluates `rules` of the Tilemap on entity `e` over `region` (nullptr = the whole map), writing the output layers through
// set_tilemap_tile. Refuses, before any work, a map whose `tiles` or `logic` do not hold width x height cells (a map that
// claims 100000 x 100000 cells with an empty array costs nothing) and, when `strict`, a target that is not a Tilemap child or
// sibling (with did-you-mean). Not strict (the hook): such a rule is skipped and a target with an unsound size is left out.
Result<TileRulesRun> apply_entity_tile_rules(World& world, Entity e, const TileRules& rules, const TileRegion* region,
                                             bool strict);

// check_tile_rules for the Tilemap on `e`, with its targets resolved as above and the tile counts read from the tilesets.
Result<std::vector<TilemapIssue>> check_entity_tile_rules(World& world, Entity e, const TileRules& rules);

// The per-frame system. Keeps, per Tilemap entity that has non-empty `rules`, the parsed rules (parsed again when the `rules`
// Json differs) and the stamp of the logic layer it last looked at. update() evaluates, for each Tilemap whose rules are
// `auto`, only the region around the logic edits since then (tilemap_logic_edits_since + the rules' reach); a whole-array
// change (load, set_component, a new logic layer, a resize), changed rules or a Tilemap seen for the first time evaluate the
// whole map. A Tilemap whose logic layer is empty is not evaluated. Deterministic: the order is the world's, the result a
// function of the logic and the rules.
class EngineSnapshot;

class TileRulesRuntime {
public:
    // One pass over the world; returns the number of evaluations it ran.
    int update(World& world);
    // Evaluations run since construction (clear() keeps it): tests use it to check that an unchanged map costs nothing.
    std::uint64_t evaluations() const { return evaluations_; }
    // Forgets every entity (a world was replaced); the next update() dresses every Tilemap with auto rules once.
    void clear() { states_.clear(); }

private:
    friend class EngineSnapshot;  // fa/runtime/snapshot.h

    struct State {
        Json rulesJson;
        TileRules rules;
        TileRulesReach reach;  // tile_rules_reach(rules)
        bool valid = false;    // the rules parsed and are sound
        bool seen = false;
        std::uint64_t revision = 0;  // World::entity_revision when rulesJson was compared
        TilemapStamp stamp;          // of the logic layer, when it was last looked at
        std::uint64_t pass = 0;
        std::vector<std::uint64_t>
            targets;              // the entity each non-empty target resolved to at the last evaluation (0 = none)
        bool retry = false;       // the last evaluation was refused (the map is not width x height yet): try again
        std::string lastError;    // logged once per distinct message
        std::string lastSkipped;  // skipped targets already logged
    };
    std::unordered_map<std::uint64_t, State> states_;  // by Entity::bits()
    std::uint64_t pass_ = 0;
    std::uint64_t evaluations_ = 0;
};

}  // namespace fa
