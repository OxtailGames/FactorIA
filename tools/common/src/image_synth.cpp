// Textures from an example picture (fa/tooling/image_synth.h): quilting. Square pieces of the source are laid over the result,
// each chosen to agree with what is already there, and cut along the path where the two differ least (dynamic programming on
// squared differences). make_seamless shifts the picture by half, so its outer edges join, and lays pieces over the cross where
// the old edges now meet. Everything that decides a pixel is integer arithmetic and a PCG stream: the same bytes everywhere.
#include "fa/tooling/image_synth.h"

#include <algorithm>
#include <cstdlib>
#include <format>
#include <limits>

#include "fa/core/command.h"
#include "fa/core/math.h"
#include "fa/tooling/image_tile.h"

namespace fa {

namespace {

constexpr int kMinSide = 8;
constexpr int kMinPatch = 4;
constexpr int kMaxPatch = 512;
constexpr long long kMaxPatches = 100000;
constexpr long long kSearchBudget = 3'000'000'000;  // pixel comparisons, shared by the pieces of one picture
constexpr int kMinCandidates = 32, kMaxCandidates = 20000;

std::vector<std::uint8_t> premultiplied(const Image& img) {
    std::vector<std::uint8_t> out = img.rgba;
    for (std::size_t i = 0; i + 3 < out.size(); i += 4)
        for (int c = 0; c < 3; ++c) out[i + c] = std::uint8_t((out[i + c] * out[i + 3] + 127) / 255);
    return out;
}

long long squared_difference(const std::uint8_t* a, const std::uint8_t* b, std::size_t bytes) {
    std::uint32_t sum = 0;  // at most kMaxPatch * 4 * 255^2
    for (std::size_t i = 0; i < bytes; ++i) {
        const int d = int(a[i]) - int(b[i]);
        sum += std::uint32_t(d * d);
    }
    return sum;
}

// Straight-alpha pixels mixed premultiplied: a * (255 - m) + b * m.
void mix_pixel(const std::uint8_t* a, const std::uint8_t* b, int m, std::uint8_t* out) {
    const int wa = a[3] * (255 - m), wb = b[3] * m, sum = wa + wb;
    for (int c = 0; c < 3; ++c)
        out[c] =
            std::uint8_t(sum ? (a[c] * wa + b[c] * wb + sum / 2) / sum : (a[c] * (255 - m) + b[c] * m + 127) / 255);
    out[3] = std::uint8_t((sum + 127) / 255);
}

// The path through a band `depth` wide and `length` long that costs least: one position per step, neighbours at most 1 apart.
template <class Cost>
std::vector<int> min_cut(int depth, int length, const Cost& cost) {
    std::vector<int> path(std::size_t(length), 0);
    if (depth <= 1) return path;
    std::vector<long long> prev(std::size_t(depth), 0), next(prev);
    std::vector<std::int8_t> step(std::size_t(depth) * std::size_t(length), 0);
    for (int k = 0; k < depth; ++k) prev[std::size_t(k)] = cost(k, 0);
    for (int t = 1; t < length; ++t) {
        for (int k = 0; k < depth; ++k) {
            long long best = prev[std::size_t(k)];
            int move = 0;
            if (k > 0 && prev[std::size_t(k - 1)] < best) best = prev[std::size_t(k - 1)], move = -1;
            if (k + 1 < depth && prev[std::size_t(k + 1)] < best) best = prev[std::size_t(k + 1)], move = 1;
            next[std::size_t(k)] = best + cost(k, t);
            step[std::size_t(t) * std::size_t(depth) + std::size_t(k)] = std::int8_t(move);
        }
        prev.swap(next);
    }
    int k = int(std::min_element(prev.begin(), prev.end()) - prev.begin());
    for (int t = length - 1; t >= 0; --t) {
        path[std::size_t(t)] = k;
        k += step[std::size_t(t) * std::size_t(depth) + std::size_t(k)];
    }
    return path;
}

// The result while it is being made: where each pixel comes from, and its premultiplied colour. It is a torus: a piece that
// leaves one side comes back in on the other.
struct Quilt {
    int sw = 0, sh = 0, width = 0, height = 0, patch = 0, candidates = kMaxCandidates;
    std::vector<std::uint8_t> source;  // premultiplied
    std::vector<std::uint8_t> canvas;  // premultiplied
    std::vector<std::uint32_t> from;
    std::vector<std::uint8_t> filled;
    Rng rng;

    Quilt(const Image& img, int w, int h, std::uint64_t seed)
        : sw(img.width), sh(img.height), width(w), height(h), source(premultiplied(img)),
          canvas(std::size_t(w) * std::size_t(h) * 4, 0), from(std::size_t(w) * std::size_t(h), 0),
          filled(std::size_t(w) * std::size_t(h), 0), rng(seed) {}

    void set(std::size_t at, std::uint32_t src) {
        from[at] = src;
        std::copy_n(&source[std::size_t(src) * 4], 4, &canvas[at * 4]);
        filled[at] = 1;
    }
    int below(int n) { return int(rng.next_u32() % std::uint32_t(n)); }

    struct Run {
        int u, v, length;
        std::size_t offset;  // bytes into `target`
    };

    // Lays one piece with its corner at (x0, y0). dl, dr, dt, db: how deep from each side of the piece the cut with what is
    // already there may run; 0 = no cut on that side. A pixel with nothing under it is always taken from the piece.
    void place(int x0, int y0, int dl, int dr, int dt, int db) {
        const int P = patch;
        std::vector<std::size_t> at(std::size_t(P) * std::size_t(P));
        std::vector<std::uint8_t> target;
        std::vector<Run> runs;
        for (int v = 0; v < P; ++v)
            for (int u = 0; u < P; ++u) {
                const std::size_t i =
                    std::size_t((y0 + v) % height) * std::size_t(width) + std::size_t((x0 + u) % width);
                at[std::size_t(v) * P + u] = i;
                if (!filled[i]) continue;
                if (runs.empty() || runs.back().v != v || runs.back().u + runs.back().length != u)
                    runs.push_back({u, v, 0, target.size()});
                ++runs.back().length;
                target.insert(target.end(), &canvas[i * 4], &canvas[i * 4] + 4);
            }

        const int nx = sw - P + 1, ny = sh - P + 1;
        int sx = 0, sy = 0;
        if (runs.empty()) {
            sx = below(nx);
            sy = below(ny);
        } else {
            choose(runs, target, nx, ny, sx, sy);
        }

        auto error = [&](int u, int v) -> long long {
            const std::size_t i = at[std::size_t(v) * P + u];
            if (!filled[i]) return 0;
            return squared_difference(&canvas[i * 4], &source[(std::size_t(sy + v) * sw + std::size_t(sx + u)) * 4], 4);
        };
        const std::vector<int> left = min_cut(dl, P, [&](int k, int v) { return error(k, v); });
        const std::vector<int> right = min_cut(dr, P, [&](int k, int v) { return error(P - 1 - k, v); });
        const std::vector<int> top = min_cut(dt, P, [&](int k, int u) { return error(u, k); });
        const std::vector<int> bottom = min_cut(db, P, [&](int k, int u) { return error(u, P - 1 - k); });
        for (int v = 0; v < P; ++v)
            for (int u = 0; u < P; ++u) {
                const std::size_t i = at[std::size_t(v) * P + u];
                if (!filled[i] || (u >= left[v] && P - 1 - u >= right[v] && v >= top[u] && P - 1 - v >= bottom[u]))
                    set(i, std::uint32_t((sy + v) * sw + sx + u));
            }
    }

    // A source position among those that agree best (within a tenth of the best) with the pixels under the piece.
    void choose(const std::vector<Run>& runs, const std::vector<std::uint8_t>& target, int nx, int ny, int& sx,
                int& sy) {
        struct Found {
            long long error;
            int x, y;
        };
        std::vector<Found> found;
        long long best = std::numeric_limits<long long>::max();
        int bx = 0, by = 0;
        auto limit = [&] { return best == std::numeric_limits<long long>::max() ? best : best + best / 10; };
        auto consider = [&](int x, int y) {
            const long long most = limit();
            long long sum = 0;
            for (const Run& r : runs) {
                sum += squared_difference(&target[r.offset],
                                          &source[(std::size_t(y + r.v) * sw + std::size_t(x + r.u)) * 4],
                                          std::size_t(r.length) * 4);
                if (sum > most) return;
            }
            found.push_back({sum, x, y});
            if (sum < best) best = sum, bx = x, by = y;
        };
        if (static_cast<long long>(nx) * ny <= candidates) {
            for (int y = 0; y < ny; ++y)
                for (int x = 0; x < nx; ++x) consider(x, y);
        } else {
            for (int n = 0; n < candidates; ++n) {
                const int x = below(nx);
                const int y = below(ny);
                consider(x, y);
            }
            // Walk from the best sample towards a better neighbour: aligns bricks, planks and other regular shapes.
            for (int stride : {4, 2, 1}) {
                const int cx = bx, cy = by;
                for (int dy = -1; dy <= 1; ++dy)
                    for (int dx = -1; dx <= 1; ++dx) {
                        const int x = cx + dx * stride, y = cy + dy * stride;
                        if ((dx || dy) && x >= 0 && y >= 0 && x < nx && y < ny) consider(x, y);
                    }
            }
        }
        const long long most = limit();
        std::erase_if(found, [&](const Found& f) { return f.error > most; });
        const Found& pick = found[std::size_t(below(int(found.size())))];
        sx = pick.x;
        sy = pick.y;
    }
};

struct Piece {
    int x, y, left, right, top, bottom;
};

Error cancelled_error() { return make_error("Cancelled: no picture was made.", "Run the command again to make it."); }

// Lays the pieces in order; false when the command was cancelled.
bool lay(Quilt& q, const std::vector<Piece>& pieces, const char* what) {
    const long long count = static_cast<long long>(pieces.size());
    const long long area = std::max<long long>(1, 2LL * q.patch * std::max(1, q.patch / 4));
    q.candidates = int(
        std::clamp<long long>(kSearchBudget / std::max<long long>(1, count * area), kMinCandidates, kMaxCandidates));
    const std::size_t every = std::max<std::size_t>(1, pieces.size() / 10);
    for (std::size_t i = 0; i < pieces.size(); ++i) {
        if (command_cancelled()) return false;
        if (i % every == 0) report_command_progress(std::format("{}: piece {} of {}", what, i + 1, pieces.size()));
        const Piece& p = pieces[i];
        q.place(p.x, p.y, p.left, p.right, p.top, p.bottom);
    }
    return true;
}

Image picture_of(const Image& source, const std::vector<std::uint32_t>& from, int width, int height) {
    Image out;
    out.width = width;
    out.height = height;
    out.rgba.resize(from.size() * 4);
    for (std::size_t i = 0; i < from.size(); ++i)
        std::copy_n(&source.rgba[std::size_t(from[i]) * 4], 4, &out.rgba[i * 4]);
    return out;
}

// Where the picture (a torus) is opened into a rectangle: the column (`axis` 0) or row (1) it starts at. `preferred`, unless the one
// with the fewest facing pairs further apart than `tolerance` has at most half as many: the picture only moves when that pays.
int best_opening(const Image& img, int axis, int tolerance, int preferred) {
    const int length = axis == 0 ? img.width : img.height, across = axis == 0 ? img.height : img.width;
    auto px = [&](int along, int other) {
        const int x = axis == 0 ? along : other, y = axis == 0 ? other : along;
        return &img.rgba[(std::size_t(y) * img.width + std::size_t(x)) * 4];
    };
    int best = preferred, bestCount = std::numeric_limits<int>::max(), preferredCount = 0;
    for (int d = 0; d < length && bestCount > 0; ++d) {
        // preferred, +1, -1, +2, -2...
        const int offset = d % 2 ? (d + 1) / 2 : -(d / 2);
        const int at = tile_wrap(preferred + offset, 0, length);
        const int before = tile_wrap(at - 1, 0, length);
        int count = 0;
        for (int i = 0; i < across && count < bestCount; ++i)
            if (tile_pixel_distance(px(before, i), px(at, i)) > tolerance) ++count;
        if (d == 0) preferredCount = count;
        if (count < bestCount) best = at, bestCount = count;
    }
    return bestCount * 2 <= preferredCount ? best : preferred;
}

// Makes the facing pixels of the edges agree within `target`: the right column moves towards the left one and the bottom row
// towards the top one, no further than needed. Returns how many pixels changed.
int join_edges(const Image& source, ImageRemap& r, int target, bool exact) {
    const int W = r.width, H = r.height;
    auto at = [&](int x, int y) { return std::size_t(y) * W + std::size_t(x); };
    auto rgba = [&](std::size_t i) { return &source.rgba[std::size_t(r.from[i]) * 4]; };
    auto far = [&](std::size_t a, std::size_t b) { return tile_pixel_distance(rgba(a), rgba(b)) > target; };
    int changed = 0;
    auto move_towards = [&](std::size_t pixel, std::size_t partner) {
        if (!far(partner, pixel)) return;
        ++changed;
        int low = 0, high = 255;  // `high` always satisfies: all the way is the partner itself
        while (!exact && high - low > 1) {
            const int mid = (low + high) / 2;
            std::uint8_t mixed[4];
            mix_pixel(rgba(pixel), rgba(partner), mid, mixed);
            (tile_pixel_distance(rgba(partner), mixed) > target ? low : high) = mid;
        }
        if (high == 255) {
            r.from[pixel] = r.other[pixel] = r.from[partner];
        } else {
            r.other[pixel] = r.from[partner];
            r.mix[pixel] = std::uint8_t(high);
        }
    };
    // The four corners face each other both ways: when any pair differs they all become the top-left pixel.
    const std::size_t c00 = at(0, 0), c10 = at(W - 1, 0), c01 = at(0, H - 1), c11 = at(W - 1, H - 1);
    if (far(c00, c10) || far(c01, c11) || far(c00, c01) || far(c10, c11))
        for (std::size_t c : {c10, c01, c11})
            if (r.from[c] != r.from[c00]) {
                r.from[c] = r.other[c] = r.from[c00];
                ++changed;
            }
    for (int y = 1; y < H - 1; ++y) move_towards(at(W - 1, y), at(0, y));
    for (int x = 1; x < W - 1; ++x) move_towards(at(x, H - 1), at(x, 0));
    return changed;
}

// Turns the finished torus into a rectangle that passes the seam check: opens it (best_opening), then joins the pairs that are still too far apart.
Result<ImageSynthResult> finish_tile(const Image& source, const Quilt& q, int preferredX, int preferredY, bool exact) {
    const int W = q.width, H = q.height;
    const Image torus = picture_of(source, q.from, W, H);
    int target = tile_automatic_tolerance(tile_interior_difference(torus, W, H), exact);
    const int ox = best_opening(torus, 0, target, preferredX), oy = best_opening(torus, 1, target, preferredY);
    ImageRemap base;
    base.width = W;
    base.height = H;
    base.sourceWidth = source.width;
    base.sourceHeight = source.height;
    base.from.resize(q.from.size());
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x)
            base.from[std::size_t(y) * W + x] = q.from[std::size_t((y + oy) % H) * W + std::size_t((x + ox) % W)];

    ImageSynthResult result;
    for (;;) {
        ImageRemap r = base;
        r.other = r.from;
        r.mix.assign(r.from.size(), 0);
        result.edgeAdjusted = join_edges(source, r, target, exact);
        if (std::all_of(r.mix.begin(), r.mix.end(), [](std::uint8_t m) { return m == 0; })) {
            r.other.clear();
            r.mix.clear();
        }
        auto image = apply_image_remap(r, source);
        if (!image.ok()) return image.error();
        const TileSeamReport check = check_tile_opposites(*image, W, H, -1, exact);
        result.image = std::move(*image);
        result.remap = std::move(r);
        // The join changes the pixels the automatic tolerance is worked out from: aim lower and join again when it shrank.
        if (check.seamless() || target == 0) return result;
        target = std::max(0, std::min(target - 1, check.tolerance));
    }
}

Result<void> check_sides(const char* pointer, const char* what, int width, int height) {
    if (width < kMinSide || height < kMinSide || width > kImageSynthMaxSize || height > kImageSynthMaxSize)
        return make_error(std::format("{}: {} is {} x {} pixels; a side must be {} to {}.", pointer, what, width,
                                      height, kMinSide, kImageSynthMaxSize),
                          width < kMinSide || height < kMinSide
                              ? "Use a bigger picture (image.resize or image.edit can make one)."
                              : "Use a smaller size, or make it in parts.");
    return {};
}

Result<void> check_source(const char* pointer, const Image& source) {
    if (auto ok = check_sides(pointer, "the picture", source.width, source.height); !ok.ok()) return ok;
    if (source.rgba.size() != std::size_t(source.width) * std::size_t(source.height) * 4)
        return make_error(std::string(pointer) + ": the picture has no pixels.", "Pass a decoded RGBA picture.");
    return {};
}

int default_patch(int side) { return std::min(std::clamp(side / 4, 8, 96), std::max(kMinPatch, side * 2 / 3)); }

// The mean luma of the opaque pixels of a box, 0..255 (-1 with none).
int mean_luma(const Image& img, int x0, int y0, int x1, int y1) {
    long long sum = 0, count = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + std::size_t(x)) * 4];
            if (!p[3]) continue;
            sum += (p[0] * 54 + p[1] * 183 + p[2] * 19) >> 8;
            ++count;
        }
    return count ? int(sum / count) : -1;
}

// A cut hides an edge, not a change of light across the picture: say so, with the numbers.
void warn_lighting(const Image& img, std::vector<std::string>& warnings) {
    const int W = img.width, H = img.height;
    auto compare = [&](int a, int b, const char* first, const char* second) {
        if (a < 0 || b < 0 || std::abs(a - b) <= 24) return;
        warnings.push_back(std::format(
            "The {} quarter of the picture is on average {} levels (of 255) from the {} quarter. Cuts hide edges, not "
            "a "
            "change of light or colour across the picture, so the repeat may still show: even out the lighting first "
            "(image.edit), or crop to a more uniform area.",
            first, std::abs(a - b), second));
    };
    compare(mean_luma(img, 0, 0, W / 4, H), mean_luma(img, W - W / 4, 0, W, H), "left", "right");
    compare(mean_luma(img, 0, 0, W, H / 4), mean_luma(img, 0, H - H / 4, W, H), "top", "bottom");
}

void warn_edges(ImageSynthResult& r, bool exact) {
    if (!r.edgeAdjusted) return;
    const int pairs = r.image.width + r.image.height;
    std::string text = std::format(
        "{} of the {} pixels of the right column and bottom row were {} the facing pixel so that the edges match.",
        r.edgeAdjusted, pairs - 1,
        exact ? "copied (exact colours: facing pixels must be equal) from" : "mixed towards");
    if (r.edgeAdjusted > pairs / 4)
        text +=
            " That is much of the edge, so a line may show when it repeats: try another `seed`, or a picture with a "
            "more regular pattern.";
    r.warnings.push_back(std::move(text));
}

}  // namespace

Result<Image> apply_image_remap(const ImageRemap& remap, const Image& source) {
    if (source.width != remap.sourceWidth || source.height != remap.sourceHeight ||
        source.rgba.size() != std::size_t(source.width) * std::size_t(source.height) * 4)
        return make_error(std::format("The picture is {} x {} pixels, and this cut was made from one of {} x {}.",
                                      source.width, source.height, remap.sourceWidth, remap.sourceHeight),
                          "Resize the picture to the size of the one the cut was made from.");
    const std::size_t pixels = std::size_t(remap.width) * std::size_t(remap.height);
    const std::size_t sources = std::size_t(source.width) * std::size_t(source.height);
    const bool mixed = !remap.mix.empty();
    auto outside = [&](std::uint32_t i) { return i >= sources; };
    if (remap.width < 0 || remap.height < 0 || remap.from.size() != pixels ||
        (mixed && (remap.mix.size() != pixels || remap.other.size() != pixels)) ||
        std::any_of(remap.from.begin(), remap.from.end(), outside) ||
        std::any_of(remap.other.begin(), remap.other.end(), outside))
        return make_error("The cut does not fit its own sizes.", "Make it again with the function that made it.");
    Image out = picture_of(source, remap.from, remap.width, remap.height);
    if (mixed)
        for (std::size_t i = 0; i < pixels; ++i)
            if (remap.mix[i])
                mix_pixel(&source.rgba[std::size_t(remap.from[i]) * 4], &source.rgba[std::size_t(remap.other[i]) * 4],
                          remap.mix[i], &out.rgba[i * 4]);
    return out;
}

Result<ImageSynthResult> make_seamless(const Image& source, const ImageSeamlessOptions& options) {
    if (auto ok = check_source("/path", source); !ok.ok()) return ok.error();
    const int W = source.width, H = source.height, side = std::min(W, H);
    const int largest = std::min(std::max(kMinPatch, side * 2 / 3), kMaxPatch);
    const int mostOverlap = largest / 2 - 1;
    if (options.overlap < 0 || options.overlap > mostOverlap)
        return make_error(std::format("/overlap: {} is out of range: a picture of {} x {} takes an overlap of 1 to {}.",
                                      options.overlap, W, H, mostOverlap),
                          "Leave `overlap` out to have it chosen from the size.");

    if (check_tile_opposites(source, W, H, -1, options.exact).seamless()) {
        ImageSynthResult same;
        same.image = source;
        same.remap.width = same.remap.sourceWidth = W;
        same.remap.height = same.remap.sourceHeight = H;
        same.remap.from.resize(std::size_t(W) * std::size_t(H));
        for (std::size_t i = 0; i < same.remap.from.size(); ++i) same.remap.from[i] = std::uint32_t(i);
        same.warnings.push_back("The picture already passes the seam check, so it is returned unchanged.");
        return same;
    }

    int patch = std::min(default_patch(side), largest);
    if (options.overlap) patch = std::min(largest, std::max(patch, 4 * options.overlap));
    const int overlap = options.overlap ? options.overlap : std::max(1, patch / 4);
    const int hole = std::max(1, std::min(overlap, patch / 2 - overlap));  // half the width of what must be replaced

    Quilt q(source, W, H, options.seed);
    q.patch = patch;
    // Shifted by half: the outer edges are neighbours in the source, and the old edges meet at column cx and row cy.
    const int ox = W / 2, oy = H / 2, cx = W - ox, cy = H - oy;
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x) {
            const std::size_t i = std::size_t(y) * W + std::size_t(x);
            q.set(i, std::uint32_t(((y + oy) % H) * W + (x + ox) % W));
            if (tile_wrap(x - cx + hole, 0, W) < 2 * hole || tile_wrap(y - cy + hole, 0, H) < 2 * hole) q.filled[i] = 0;
        }

    std::vector<Piece> pieces;
    // One line of pieces over each old edge, all the way round the torus.
    auto line = [&](int length, bool vertical, int fixed) {
        const int step = patch - overlap, n = (length + step - 1) / step;
        auto pos = [&](int i) { return int(static_cast<long long>(i) * length / n); };
        for (int i = 0; i < n; ++i) {
            const int before = i > 0 ? std::max(overlap, pos(i - 1) + patch - pos(i)) : overlap;
            const int after = std::max(overlap, pos(i) + patch - length);
            if (vertical)
                pieces.push_back({fixed, pos(i), overlap, overlap, before, after});
            else
                pieces.push_back({pos(i), fixed, before, after, overlap, overlap});
        }
    };
    line(H, true, tile_wrap(cx - patch / 2, 0, W));
    line(W, false, tile_wrap(cy - patch / 2, 0, H));
    if (!lay(q, pieces, "image.make_seamless")) return cancelled_error();

    // Prefer to open the torus where the source was, so the picture stays in place.
    auto result = finish_tile(source, q, cx % W, cy % H, options.exact);
    if (!result.ok()) return result;
    warn_lighting(source, result->warnings);
    warn_edges(*result, options.exact);
    return result;
}

namespace {

int auto_overlap(int patch) { return std::max(1, patch / 4); }

// The largest piece: it fits in the example and in the result; in one that tiles, two thirds of it at most, so that no piece
// meets itself.
int largest_patch(int side, const ImageSynthesizeOptions& o) {
    return std::min({side, o.tile ? std::min(o.width, o.height) * 2 / 3 : std::min(o.width, o.height), kMaxPatch});
}

// How many pieces of `patch` lie along `length` pixels.
int pieces_along(int length, int patch, int overlap, bool tile) {
    const int step = patch - overlap;
    return tile ? (length + step - 1) / step : (length - patch + step - 1) / step + 1;
}

long long piece_count(int patch, int overlap, const ImageSynthesizeOptions& o) {
    return static_cast<long long>(pieces_along(o.width, patch, overlap, o.tile)) *
           pieces_along(o.height, patch, overlap, o.tile);
}

}  // namespace

int synthesize_patch(int exampleWidth, int exampleHeight, const ImageSynthesizeOptions& options) {
    if (options.patch) return options.patch;
    const int side = std::min(exampleWidth, exampleHeight), fits = largest_patch(side, options);
    int patch = std::max(kMinPatch, std::min(default_patch(side), fits));
    // A small example and a large result: bigger pieces, so that there are not too many of them.
    while (patch < fits &&
           piece_count(patch, options.overlap ? std::min(options.overlap, patch / 2) : auto_overlap(patch), options) >
               kMaxPatches)
        ++patch;
    return patch;
}

Result<ImageSynthResult> synthesize_image(const Image& example, const ImageSynthesizeOptions& options) {
    if (auto ok = check_source("/example", example); !ok.ok()) return ok.error();
    const int W = options.width, H = options.height;
    if (auto ok = check_sides("/size", "the result", W, H); !ok.ok()) return ok.error();
    const int side = std::min(example.width, example.height);
    const int fits = largest_patch(side, options);
    if (options.patch && (options.patch < kMinPatch || options.patch > fits))
        return make_error(
            std::format("/patch: {} is out of range: with an example of {} x {} and a result of {} x {}{} "
                        "a patch is {} to {} pixels.",
                        options.patch, example.width, example.height, W, H, options.tile ? " that tiles" : "",
                        kMinPatch, fits),
            "Leave `patch` out to have it chosen from the example.");
    const int patch = synthesize_patch(example.width, example.height, options);
    if (options.overlap < 0 || options.overlap > patch / 2)
        return make_error(std::format("/overlap: {} is out of range: with a patch of {} an overlap is 1 to {}.",
                                      options.overlap, patch, patch / 2),
                          "Leave `overlap` out, or use a bigger `patch`.");
    const int overlap = options.overlap ? options.overlap : auto_overlap(patch);

    const int nx = pieces_along(W, patch, overlap, options.tile), ny = pieces_along(H, patch, overlap, options.tile);
    if (const long long pieces = piece_count(patch, overlap, options); pieces > kMaxPatches) {
        const bool biggerWorks = piece_count(fits, auto_overlap(fits), options) <= kMaxPatches;
        return make_error(std::format("{}: {} x {} pixels from pieces of {} with an overlap of {} takes {} pieces, "
                                      "more than {}.",
                                      options.patch     ? "/patch"
                                      : options.overlap ? "/overlap"
                                                        : "/size",
                                      W, H, patch, overlap, pieces, kMaxPatches),
                          biggerWorks
                              ? std::format("Leave `patch` and `overlap` out, or use a bigger `patch` (up to {} "
                                            "here) or a smaller `overlap`.",
                                            fits)
                              : "The example is too small for a result of this size: use a smaller `size` or a "
                                "larger example.");
    }
    auto pos = [&](int i, int n, int length) {
        if (options.tile) return int(static_cast<long long>(i) * length / n);
        return n > 1 ? int(static_cast<long long>(i) * (length - patch) / (n - 1)) : 0;
    };

    Quilt q(example, W, H, options.seed);
    q.patch = patch;
    std::vector<Piece> pieces;
    pieces.reserve(std::size_t(nx) * std::size_t(ny));
    for (int j = 0; j < ny; ++j)
        for (int i = 0; i < nx; ++i) {
            const int x = pos(i, nx, W), y = pos(j, ny, H);
            const int left = i ? pos(i - 1, nx, W) + patch - x : 0, top = j ? pos(j - 1, ny, H) + patch - y : 0;
            // the last pieces of a result that tiles reach round to the first ones
            const int right = options.tile && i ? std::max(0, x + patch - W) : 0;
            const int bottom = options.tile && j ? std::max(0, y + patch - H) : 0;
            pieces.push_back({x, y, left, right, top, bottom});
        }
    if (!lay(q, pieces, "image.synthesize")) return cancelled_error();

    if (options.tile) {
        auto result = finish_tile(example, q, 0, 0, options.exact);
        if (result.ok()) warn_edges(*result, options.exact);
        return result;
    }
    ImageSynthResult result;
    result.remap.width = W;
    result.remap.height = H;
    result.remap.sourceWidth = example.width;
    result.remap.sourceHeight = example.height;
    result.remap.from = std::move(q.from);
    result.image = picture_of(example, result.remap.from, W, H);
    return result;
}

}  // namespace fa
