// The rule evaluator and checker of Tilemap.rules (M102; declarations and the full contract in fa/scene/tile_rules.h).
// Everything works on Tilemap values: the logic layer is copied (zeros outside the map) into a padded window around the cells
// being looked at, so a pattern is a short list of (offset, value, negate) tests on that window with no bounds checks and no
// allocation per cell. Chance and variants come from autotile_hash only. A region is evaluated in bands so the memory of one
// call stays bounded whatever the map size is.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <set>
#include <utility>

#include "fa/core/strings.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tile_rules.h"

namespace fa {

namespace {

constexpr std::size_t kBandCells = std::size_t(1) << 22;  // cells of one band's window or output scratch, about 16 MB
constexpr std::size_t kMaxHiddenRules = 1024;  // the "hidden by an earlier rule" check compares pairs: capped

// ---- the logic window ----

// The logic values of the cells [col0 - pad, col1 + pad] x [row0 - pad, row1 + pad]; what is outside the map reads 0.
struct Window {
    int originCol = 0;  // the column of cells[0]
    int originRow = 0;
    std::ptrdiff_t stride = 0;
    std::vector<int> cells;
    const int* at(int col, int row) const {
        return cells.data() + std::ptrdiff_t(row - originRow) * stride + std::ptrdiff_t(col - originCol);
    }
};

void fill_window(const Tilemap& src, const TilemapSize& size, int col0, int row0, int col1, int row1, int pad,
                 Window& w) {
    w.originCol = col0 - pad;
    w.originRow = row0 - pad;
    const std::size_t cols = std::size_t(col1 - col0 + 1) + 2 * std::size_t(pad);
    const std::size_t rows = std::size_t(row1 - row0 + 1) + 2 * std::size_t(pad);
    w.stride = std::ptrdiff_t(cols);
    w.cells.assign(cols * rows, 0);
    if (src.logic.empty()) return;
    const int* logic = std::as_const(src.logic).data();
    const std::size_t count = src.logic.size();
    const int x0 = std::max(0, w.originCol);
    const int x1 = std::min(size.width - 1, col1 + pad);
    for (int y = std::max(0, w.originRow); y <= std::min(size.height - 1, row1 + pad); ++y) {
        const std::size_t base = std::size_t(y) * std::size_t(size.width) + std::size_t(x0);
        if (base >= count || x1 < x0) continue;
        const std::size_t n = std::min(std::size_t(x1 - x0 + 1), count - base);
        std::memcpy(w.cells.data() + std::ptrdiff_t(y - w.originRow) * w.stride + (x0 - w.originCol), logic + base,
                    n * sizeof(int));
    }
}

// ---- compiled rules ----

struct Cond {
    std::ptrdiff_t off = 0;
    int value = 0;
    bool negate = false;  // the cell matches when (cell == value) != negate
    bool operator<(const Cond& o) const {
        if (negate != o.negate) return negate < o.negate;
        if (off != o.off) return off < o.off;
        return value < o.value;
    }
    bool operator==(const Cond& o) const { return off == o.off && value == o.value && negate == o.negate; }
};
struct Variant {
    int sx = 1;  // -1 = the pattern is read mirrored in x
    int sy = 1;
    std::vector<Cond> conds;  // the centre first, then the "is" tests, then the "is not" tests
};
struct Compiled {
    const TileRule* rule = nullptr;
    int target = -1;  // index of the output layer, -1 = skipped
    std::uint64_t seed = 0;
    std::uint64_t threshold = 0;  // the cell passes `chance` when its hash is below this
    std::vector<Variant> variants;
    std::vector<double> cumulative;  // weights, summed
    double total = 0;
    std::size_t lastPositive = 0;
};

std::uint64_t mix_seed(const TileRules& rules, const TileRule& rule) {
    return std::uint64_t(rules.seed) * 0xD6E8FEB86659FD93ull + std::uint64_t(rule.seed) * 0xA24BAED4963EE407ull +
           0x9FB21C651E98DF25ull;
}

void compile_variants(const TileRule& rule, std::ptrdiff_t stride, std::vector<Variant>& out) {
    out.clear();
    const int half = rule.size / 2;
    std::vector<std::pair<int, int>> signs = {{1, 1}};
    if (rule.mirrorX) signs.push_back({-1, 1});
    if (rule.mirrorY) signs.push_back({1, -1});
    if (rule.mirrorX && rule.mirrorY) signs.push_back({-1, -1});
    for (const auto& [sx, sy] : signs) {
        Variant v;
        v.sx = sx;
        v.sy = sy;
        for (int py = 0; py < rule.size; ++py)
            for (int px = 0; px < rule.size; ++px) {
                const std::size_t i = std::size_t(py) * std::size_t(rule.size) + std::size_t(px);
                if (i >= rule.pattern.size()) continue;
                const PatternToken& t = rule.pattern[i];
                if (t.kind == PatternTokenKind::Any) continue;
                Cond c;
                c.off = std::ptrdiff_t(sx * (px - half)) + std::ptrdiff_t(sy * (py - half)) * stride;
                switch (t.kind) {
                    case PatternTokenKind::Empty: c.value = 0; break;
                    case PatternTokenKind::NotEmpty:
                        c.value = 0;
                        c.negate = true;
                        break;
                    case PatternTokenKind::Is: c.value = t.value; break;
                    default:
                        c.value = t.value;
                        c.negate = true;
                        break;
                }
                v.conds.push_back(c);
            }
        // The centre first (it rejects most cells), then the equalities, then the rest.
        std::stable_sort(v.conds.begin(), v.conds.end(), [](const Cond& a, const Cond& b) {
            if ((a.off == 0) != (b.off == 0)) return a.off == 0;
            return a.negate < b.negate;
        });
        // A mirrored reading that tests the same cells as one before it can never match when that one did not.
        bool dup = false;
        std::vector<Cond> key = v.conds;
        std::sort(key.begin(), key.end());
        for (const Variant& old : out) {
            std::vector<Cond> oldKey = old.conds;
            std::sort(oldKey.begin(), oldKey.end());
            if (oldKey == key) dup = true;
        }
        if (!dup) out.push_back(std::move(v));
    }
}

inline bool conds_match(const std::vector<Cond>& conds, const int* p) {
    for (const Cond& c : conds)
        if ((p[c.off] == c.value) == c.negate) return false;
    return true;
}

// The index of the first variant whose pattern matches around `p`, -1 when none does.
inline int match_variant(const Compiled& r, const int* p) {
    for (std::size_t i = 0; i < r.variants.size(); ++i)
        if (conds_match(r.variants[i].conds, p)) return int(i);
    return -1;
}

inline bool every_allows(const TileRule& r, int col, int row) {
    if (r.everyX > 1 && (std::int64_t(col) - r.everyOffsetX) % r.everyX != 0) return false;
    if (r.everyY > 1 && (std::int64_t(row) - r.everyOffsetY) % r.everyY != 0) return false;
    return true;
}

void compile_rule(const TileRules& rules, const TileRule& rule, Compiled& c) {
    c.rule = &rule;
    c.seed = mix_seed(rules, rule);
    const double chance = std::isnan(rule.chance) ? 1.0 : std::min(1.0, std::max(0.0, rule.chance));
    c.threshold = std::uint64_t(chance * 4294967296.0);  // exact: a power-of-two scale
    c.total = 0;
    c.cumulative.clear();
    c.lastPositive = 0;
    // A hand-built rule can list more weights than tiles: pick_tile never returns an index past the tiles.
    const std::size_t weighted = std::min(rule.weights.size(), rule.tiles.size());
    for (std::size_t i = 0; i < weighted; ++i) {
        const double w = std::max(0.0, rule.weights[i]);
        c.total += w;
        c.cumulative.push_back(c.total);
        if (w > 0) c.lastPositive = i;
    }
}

// Which of the rule's candidate tiles a cell gets (deterministic from the hash).
inline std::size_t pick_tile(const Compiled& c, int col, int row) {
    const std::size_t n = c.rule->tiles.size();
    if (n <= 1) return 0;
    const std::uint32_t h = autotile_hash(std::int64_t(c.seed ^ 0xC2B2AE3D27D4EB4Full), col, row);
    if (c.cumulative.empty()) return std::size_t((std::uint64_t(h) * n) >> 32);
    const double r = double(h) * (c.total / 4294967296.0);
    for (std::size_t i = 0; i < c.cumulative.size(); ++i)
        if (r < c.cumulative[i]) return i;
    return c.lastPositive;
}

inline bool chance_allows(const Compiled& c, int col, int row) {
    if (c.threshold >= 4294967296ull) return true;
    return std::uint64_t(autotile_hash(std::int64_t(c.seed), col, row)) < c.threshold;
}

// ---- apply ----

struct Output {
    std::string name;
    Tilemap* map = nullptr;
    TilemapSize size;
    int col0 = 0, row0 = 0, col1 = -1, row1 = -1;  // the cells of the current band this layer rewrites
    std::vector<int> scratch;
    std::vector<TileRuleChange> changes;
    int width() const { return col1 - col0 + 1; }
    bool contains(int c, int r) const { return c >= col0 && c <= col1 && r >= row0 && r <= row1; }
};

}  // namespace

TileRegion tile_rules_whole_region(const Tilemap& source) {
    const TilemapSize size = tilemap_size(source);
    TileRegion out;
    if (size.empty()) return out;
    out.col0 = 0;
    out.row0 = 0;
    out.col1 = size.width - 1;
    out.row1 = size.height - 1;
    return out;
}

TileRegion tile_rules_region_for_edits(std::span<const TileEdit> edits, const TileRulesReach& reach, int width,
                                       int height) {
    TileRegion out;
    if (width <= 0 || height <= 0) return out;
    for (const TileEdit& e : edits) {
        if (e.cell < 0) continue;
        const TileRegion r = tile_rules_region(reach.total(), e.cell % width, e.cell / width, width, height);
        if (r.empty()) continue;
        if (out.empty()) {
            out = r;
            continue;
        }
        out.col0 = std::min(out.col0, r.col0);
        out.row0 = std::min(out.row0, r.row0);
        out.col1 = std::max(out.col1, r.col1);
        out.row1 = std::max(out.row1, r.row1);
    }
    return out;
}

std::vector<TileRuleOutput> apply_tile_rules(const Tilemap& source, const TileRules& rules,
                                             std::span<const TileRuleTarget> targets, const TileRegion& region) {
    // The output layers: every target some rule names, in the order of `targets`.
    std::set<std::string> named;
    for (const TileRule& r : rules.rules) named.insert(r.target);
    std::vector<Output> outs;
    std::set<std::string> seen;
    for (const TileRuleTarget& t : targets) {
        if (!t.map || !named.count(t.name) || !seen.insert(t.name).second) continue;
        Output o;
        o.name = t.name;
        o.map = t.map;
        o.size = tilemap_size(*t.map);
        outs.push_back(std::move(o));
    }
    const auto result_of = [&outs]() {
        std::vector<TileRuleOutput> res;
        for (Output& o : outs) res.push_back({o.name, std::move(o.changes)});
        return res;
    };

    const TilemapSize size = tilemap_size(source);
    if (!tilemap_cells_ok(size)) return result_of();
    TileRegion area = region;
    area.col0 = std::max(area.col0, 0);
    area.row0 = std::max(area.row0, 0);
    area.col1 = std::min(area.col1, size.width - 1);
    area.row1 = std::min(area.row1, size.height - 1);
    if (size.empty() || area.empty() || outs.empty()) return result_of();

    std::vector<Compiled> compiled(rules.rules.size());
    for (std::size_t i = 0; i < rules.rules.size(); ++i) {
        compile_rule(rules, rules.rules[i], compiled[i]);
        for (std::size_t o = 0; o < outs.size(); ++o)
            if (outs[o].name == rules.rules[i].target) compiled[i].target = int(o);
    }
    const TileRulesReach reach = tile_rules_reach(rules);
    const int margin = reach.source_margin();
    const int pad = reach.window;
    std::vector<std::uint32_t> stopped(outs.size(), 0);
    std::uint32_t generation = 0;

    const std::size_t bandRows = std::max<std::size_t>(
        1, kBandCells / std::max<std::size_t>(1, std::size_t(area.col1 - area.col0 + 1) * (outs.size() + 1)));
    Window window;
    for (std::int64_t bandTop = area.row0; bandTop <= area.row1; bandTop += std::int64_t(bandRows)) {
        const int b0 = int(bandTop);
        const int b1 = int(std::min<std::int64_t>(area.row1, bandTop + std::int64_t(bandRows) - 1));
        for (Output& o : outs) {
            o.col0 = std::max(area.col0, 0);
            o.col1 = std::min(area.col1, o.size.width - 1);
            o.row0 = std::max(b0, 0);
            o.row1 = std::min(b1, o.size.height - 1);
            if (o.col1 < o.col0 || o.row1 < o.row0) {
                o.col1 = o.col0 - 1;
                o.scratch.clear();
                continue;
            }
            o.scratch.assign(std::size_t(o.width()) * std::size_t(o.row1 - o.row0 + 1), -1);
        }
        // The cells that can write into the band, and a window of the logic around them.
        const int sc0 = std::max(0, area.col0 - margin), sc1 = std::min(size.width - 1, area.col1 + margin);
        const int sr0 = std::max(0, b0 - margin), sr1 = std::min(size.height - 1, b1 + margin);
        fill_window(source, size, sc0, sr0, sc1, sr1, pad, window);
        for (Compiled& c : compiled) compile_variants(*c.rule, window.stride, c.variants);

        for (int row = sr0; row <= sr1; ++row) {
            for (int col = sc0; col <= sc1; ++col) {
                ++generation;
                const int* p = window.at(col, row);
                for (const Compiled& c : compiled) {
                    if (c.target < 0 || stopped[std::size_t(c.target)] == generation) continue;
                    const TileRule& rule = *c.rule;
                    if (!every_allows(rule, col, row)) continue;
                    const int v = match_variant(c, p);
                    if (v < 0 || !chance_allows(c, col, row)) continue;
                    const Variant& var = c.variants[std::size_t(v)];
                    Output& out = outs[std::size_t(c.target)];
                    const int flip = (var.sx < 0 ? kTileFlipX : 0) | (var.sy < 0 ? kTileFlipY : 0);
                    const int ox = col + var.sx * rule.offsetX;
                    const int oy = row + var.sy * rule.offsetY;
                    if (!rule.hasStamp) {
                        if (out.contains(ox, oy) && !rule.tiles.empty())
                            out.scratch[std::size_t(oy - out.row0) * std::size_t(out.width()) +
                                        std::size_t(ox - out.col0)] = rule.tiles[pick_tile(c, col, row)] ^ flip;
                    } else {
                        const TileStamp& s = rule.stamp;
                        for (int y = 0; y < s.h; ++y)
                            for (int x = 0; x < s.w; ++x) {
                                const std::size_t i = std::size_t(y) * std::size_t(s.w) + std::size_t(x);
                                if (i >= s.tiles.size() || s.tiles[i] < 0) continue;
                                const int dc = ox + var.sx * (x - rule.anchorX);
                                const int dr = oy + var.sy * (y - rule.anchorY);
                                if (out.contains(dc, dr))
                                    out.scratch[std::size_t(dr - out.row0) * std::size_t(out.width()) +
                                                std::size_t(dc - out.col0)] = s.tiles[i] ^ flip;
                            }
                    }
                    if (rule.stop) stopped[std::size_t(c.target)] = generation;
                }
            }
        }

        // Write what changed, row-major.
        for (Output& o : outs) {
            if (o.col1 < o.col0) continue;
            for (int r = o.row0; r <= o.row1; ++r)
                for (int c = o.col0; c <= o.col1; ++c) {
                    const int after =
                        o.scratch[std::size_t(r - o.row0) * std::size_t(o.width()) + std::size_t(c - o.col0)];
                    const int before = tilemap_tile_at(*o.map, o.size, c, r);
                    if (before == after) continue;
                    if (set_tilemap_tile(*o.map, c, r, after)) o.changes.push_back({c, r, before, after});
                }
        }
    }
    return result_of();
}

// ---- check ----

namespace {

bool token_covers(const PatternToken& a, const PatternToken& b) {
    using K = PatternTokenKind;
    switch (a.kind) {
        case K::Any: return true;
        case K::Empty: return b.kind == K::Empty;
        case K::NotEmpty: return b.kind == K::NotEmpty || b.kind == K::Is;
        case K::Is: return b.kind == K::Is && b.value == a.value;
        case K::IsNot:
            return b.kind == K::Empty || (b.kind == K::IsNot && b.value == a.value) ||
                   (b.kind == K::Is && b.value != a.value);
    }
    return false;
}

// The token a rule reads at (dx, dy) when its pattern is read mirrored by (sx, sy); Any outside the pattern.
PatternToken token_at(const TileRule& r, int sx, int sy, int dx, int dy) {
    const int half = r.size / 2;
    const int px = sx * dx + half, py = sy * dy + half;
    if (px < 0 || py < 0 || px >= r.size || py >= r.size) return {};
    const std::size_t i = std::size_t(py) * std::size_t(r.size) + std::size_t(px);
    return i < r.pattern.size() ? r.pattern[i] : PatternToken{};
}

std::vector<std::pair<int, int>> signs_of(const TileRule& r) {
    std::vector<std::pair<int, int>> s = {{1, 1}};
    if (r.mirrorX) s.push_back({-1, 1});
    if (r.mirrorY) s.push_back({1, -1});
    if (r.mirrorX && r.mirrorY) s.push_back({-1, -1});
    return s;
}

// True when `a` (an earlier rule) matches every cell `b` matches, in every reading of b.
bool pattern_covers(const TileRule& a, const TileRule& b) {
    const int reach = std::max(a.size, b.size) / 2;
    for (const auto& [bx, by] : signs_of(b)) {
        bool covered = false;
        for (const auto& [ax, ay] : signs_of(a)) {
            bool all = true;
            for (int dy = -reach; dy <= reach && all; ++dy)
                for (int dx = -reach; dx <= reach && all; ++dx)
                    all = token_covers(token_at(a, ax, ay, dx, dy), token_at(b, bx, by, dx, dy));
            if (all) {
                covered = true;
                break;
            }
        }
        if (!covered) return false;
    }
    return true;
}

std::string value_name(const TileRules& rules, int value) {
    for (const auto& [name, v] : rules.values)
        if (v == value) return "'" + name + "' (" + std::to_string(value) + ")";
    return std::to_string(value);
}

std::string at_rule(std::size_t i) { return "/rules/rules/" + std::to_string(i); }

}  // namespace

std::vector<TilemapIssue> check_tile_rules(const Tilemap& source, const TileRules& rules,
                                           std::span<const TileRuleTarget> targets) {
    std::vector<TilemapIssue> issues;
    std::size_t dropped = 0;
    const auto add = [&](bool error, std::string pointer, std::string message, std::string hint) {
        if (issues.size() >= std::size_t(kMaxTileRulesCheckIssues)) {
            ++dropped;
            return;
        }
        issues.push_back({error, std::move(pointer), std::move(message), std::move(hint)});
    };

    std::vector<std::string> names = {""};
    for (const TileRuleTarget& t : targets)
        if (!t.name.empty() && t.map) names.push_back(t.name);
    std::vector<std::string> nonEmptyNames(names.begin() + 1, names.end());
    const auto find_target = [&](const std::string& name) -> const TileRuleTarget* {
        for (const TileRuleTarget& t : targets)
            if (t.name == name && t.map) return &t;
        return nullptr;
    };

    const TilemapSize size = tilemap_size(source);
    if (!size.empty() && !tilemap_cells_ok(size)) {
        issues.push_back(
            {true, "",
             "the map is " + std::to_string(size.width) + " x " + std::to_string(size.height) +
                 " cells, more than the " + std::to_string(kMaxTypedArrayElements) + " a Tilemap can hold",
             "Set Tilemap.width and height to the size of `tiles` (width * height entries), or split the map "
             "into several Tilemap entities. The rules are not evaluated on this map."});
        return issues;
    }
    // The values the logic holds (0 always: a cell outside the map reads it).
    std::set<int> used = {0};
    if (!source.logic.empty()) {
        const int* logic = std::as_const(source.logic).data();
        const std::size_t n =
            std::min(source.logic.size(), std::size_t(size.empty() ? 0 : size.width) * std::size_t(size.height));
        for (std::size_t i = 0; i < n; ++i) used.insert(logic[i]);
    }

    const std::size_t count = rules.rules.size();
    std::vector<char> flagged(count, 0);  // a rule with a problem above never-fires: that one would only repeat it
    for (std::size_t i = 0; i < count; ++i) {
        const TileRule& rule = rules.rules[i];
        const std::string ruleAt = at_rule(i);
        const std::string label = "rule '" + rule.name + "': ";

        const TileRuleTarget* target = nullptr;
        if (rule.target.empty()) {
            target = find_target("");
            if (!target) {
                add(true, ruleAt + "/target",
                    label +
                        "it writes to the Tilemap that holds the rules (target \"\"), but that Tilemap is not in the "
                        "list of targets, so the rule is skipped",
                    "List the Tilemap itself as the target named \"\" when you evaluate or check the rules.");
                flagged[i] = 1;
            }
        } else {
            target = find_target(rule.target);
            if (!target) {
                add(true, ruleAt + "/target", label + "the target '" + rule.target + "' is not a Tilemap of this map",
                    nonEmptyNames.empty() ? "Target a sibling or child Tilemap entity by name, or \"\" for this one."
                                          : did_you_mean(rule.target, nonEmptyNames));
                flagged[i] = 1;
            }
        }
        const int tileCount = target ? target->tileCount : 0;
        if (tileCount > 0) {
            for (std::size_t j = 0; j < rule.tiles.size(); ++j)
                if (rule.tiles[j] >= 0 && tile_index(rule.tiles[j]) >= tileCount) {
                    add(true, ruleAt + "/tiles/" + std::to_string(j),
                        label + "tile " + std::to_string(tile_index(rule.tiles[j])) + " is outside the tileset (" +
                            std::to_string(tileCount) + " tiles)",
                        "Use a tile index below " + std::to_string(tileCount) + ", or change the target's tileset.");
                    flagged[i] = 1;
                }
            if (rule.hasStamp)
                for (std::size_t j = 0; j < rule.stamp.tiles.size(); ++j)
                    if (rule.stamp.tiles[j] >= 0 && tile_index(rule.stamp.tiles[j]) >= tileCount) {
                        add(true, ruleAt + "/stamp/tiles/" + std::to_string(j),
                            label + "stamp tile " + std::to_string(tile_index(rule.stamp.tiles[j])) +
                                " is outside the tileset (" + std::to_string(tileCount) + " tiles)",
                            "Use a tile index below " + std::to_string(tileCount) + ", or -1 to leave the cell.");
                        flagged[i] = 1;
                    }
        }
        if (rule.hasStamp &&
            (rule.anchorX < 0 || rule.anchorY < 0 || rule.anchorX >= rule.stamp.w || rule.anchorY >= rule.stamp.h)) {
            add(true, ruleAt + "/anchor",
                label + "the anchor [" + std::to_string(rule.anchorX) + ", " + std::to_string(rule.anchorY) +
                    "] is outside the " + std::to_string(rule.stamp.w) + "x" + std::to_string(rule.stamp.h) + " stamp",
                "The anchor is the cell of the stamp put on the matched cell: 0 <= x < w and 0 <= y < h.");
            flagged[i] = 1;
        }

        // A value no cell holds: the pattern cannot match on this map.
        std::set<int> reported;
        for (std::size_t k = 0; k < rule.pattern.size(); ++k) {
            const PatternToken& t = rule.pattern[k];
            if (t.kind != PatternTokenKind::Is || used.count(t.value) || !reported.insert(t.value).second) continue;
            add(false, ruleAt + "/pattern/" + std::to_string(rule.size > 0 ? k / std::size_t(rule.size) : 0),
                label + "the pattern needs " + value_name(rules, t.value) +
                    ", which no cell of the logic layer holds on the current map, so it matches nothing",
                "Paint some cells with that value, or check the name or number in the pattern.");
            flagged[i] = 1;
        }

        // Hidden by an earlier rule that stops the same target.
        if (count <= kMaxHiddenRules)
            for (std::size_t a = 0; a < i; ++a) {
                const TileRule& early = rules.rules[a];
                if (!early.stop || early.target != rule.target || early.chance < 1.0 || early.everyX != 1 ||
                    early.everyY != 1 || !pattern_covers(early, rule))
                    continue;
                add(false, ruleAt + "/pattern",
                    label + "hidden by the earlier rule '" + early.name +
                        "': it stops this target on every cell this one matches, so this rule never writes",
                    "Move this rule before '" + early.name +
                        "', narrow the earlier pattern, or set its stop to false.");
                flagged[i] = 1;
                break;
            }
    }
    if (count > kMaxHiddenRules)
        add(false, "/rules/rules",
            "more than " + std::to_string(kMaxHiddenRules) +
                " rules: the check for rules hidden by an earlier stop rule was skipped",
            "Split the rules between Tilemaps.");

    // Rules that match no cell of the current logic: band by band, a rule drops out of the list when it matches.
    const bool neverFiresTooBig = std::uint64_t(count) * tilemap_cell_count(size) > kMaxNeverFiresWork;
    if (neverFiresTooBig)
        add(false, "/rules/rules",
            "the map has " + std::to_string(tilemap_cell_count(size)) + " cells and " + std::to_string(count) +
                " rules: the check for rules that match no cell was skipped",
            "Check a smaller map, or split the rules between Tilemaps.");
    if (!size.empty() && count > 0 && !neverFiresTooBig) {
        std::vector<Compiled> compiled(count);
        std::vector<char> fired(count, 0);
        int pad = 0;
        for (std::size_t i = 0; i < count; ++i) {
            compile_rule(rules, rules.rules[i], compiled[i]);
            pad = std::max(pad, rules.rules[i].size / 2);
            fired[i] = flagged[i];
        }
        const std::size_t bandRows = std::max<std::size_t>(1, kBandCells / std::size_t(size.width + 2 * pad));
        Window window;
        for (std::int64_t top = 0; top < size.height; top += std::int64_t(bandRows)) {
            const int r0 = int(top);
            const int r1 = int(std::min<std::int64_t>(size.height - 1, top + std::int64_t(bandRows) - 1));
            fill_window(source, size, 0, r0, size.width - 1, r1, pad, window);
            for (std::size_t i = 0; i < count; ++i) {
                if (fired[i]) continue;
                compile_variants(rules.rules[i], window.stride, compiled[i].variants);
                for (int row = r0; row <= r1 && !fired[i]; ++row)
                    for (int col = 0; col < size.width; ++col)
                        if (every_allows(rules.rules[i], col, row) &&
                            match_variant(compiled[i], window.at(col, row)) >= 0) {
                            fired[i] = 1;
                            break;
                        }
            }
        }
        for (std::size_t i = 0; i < count; ++i)
            if (!fired[i])
                add(false, at_rule(i) + "/pattern",
                    "rule '" + rules.rules[i].name + "': the pattern matches no cell on the current map",
                    "This is a hint, not an error: it fires once the logic layer holds the cells it describes.");
    }
    if (dropped > 0)
        issues.push_back(
            {false, "/rules/rules", "... and " + std::to_string(dropped) + " more problems in the rules", ""});
    return issues;
}

}  // namespace fa
