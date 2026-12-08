// Fixing a sprite sheet: one pivot (feet on a baseline, the body on one column), one uniform grid, one timing and one facing
// (M81.2, fa/tooling/sheet_tools.h `fix_sheet`, command image.sheet_fix). Deterministic: the same frames and options give the same
// pixels; floats are used for medians only, every offset is a rounded integer, and the flip decision is a ratio of two
// differences with a wide margin.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <optional>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/tooling/sheet_tools.h"
#include "image_edit.h"
#include "sheet_checks.h"
#include "util.h"

namespace fa {

namespace {

constexpr int kMaxSide = 16384;                // a texture side
constexpr std::size_t kMaxFrames = 4096;       // frames in the result, repeats included
constexpr std::size_t kMaxPixels = 64u << 20;  // pixels of all the new frames together (256 MB)
constexpr int kMaxHold = 64;
constexpr int kAlphaMin = 8;  // as ink_box: a pixel with less alpha is not ink

struct Measure {
    bool empty = true;
    assets_detail::InkBox box;
    double anchorX = 0;  // the column the body stands on, measured
    int refY = 0;        // the row of the baseline (feet) or the middle of the ink (center), measured
};

double median(std::vector<double> v) {
    if (v.empty()) return 0;
    std::sort(v.begin(), v.end());
    const std::size_t n = v.size();
    return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2.0;
}

Measure measure(const Image& im, bool feet) {
    Measure m;
    m.box = assets_detail::ink_box(im);
    if (m.box.empty) return m;
    m.empty = false;
    const auto& b = m.box;
    auto ink = [&](int x, int y) { return im.rgba[(std::size_t(y) * im.width + x) * 4 + 3] > kAlphaMin; };
    if (!feet) {
        m.anchorX = (b.x0 + b.x1) / 2.0;
        m.refY = (b.y0 + b.y1) / 2;
        return m;
    }
    std::vector<int> count(std::size_t(b.height()), 0);
    int widest = 0;
    for (int y = b.y0; y <= b.y1; ++y) {
        int c = 0;
        for (int x = b.x0; x <= b.x1; ++x) c += ink(x, y) ? 1 : 0;
        count[std::size_t(y - b.y0)] = c;
        widest = std::max(widest, c);
    }
    // The feet: the lowest row with enough ink that a stray pixel below the character does not count as the ground.
    const int need = std::max(1, std::min(widest, std::max(2, widest / 8)));
    int feetRow = b.y1;
    for (int y = b.y1; y >= b.y0; --y)
        if (count[std::size_t(y - b.y0)] >= need) {
            feetRow = y;
            break;
        }
    m.refY = feetRow;
    // The column: the centre of mass of the ink in the bottom quarter of the body, ending at the feet.
    const int span = std::max(1, (feetRow - b.y0 + 1) / 4);
    double sum = 0;
    long total = 0;
    for (int y = std::max(b.y0, feetRow - span + 1); y <= feetRow; ++y)
        for (int x = b.x0; x <= b.x1; ++x)
            if (ink(x, y)) {
                sum += x;
                ++total;
            }
    m.anchorX = total > 0 ? sum / double(total) : (b.x0 + b.x1) / 2.0;
    return m;
}

Image flipped(const Image& im) {
    Image out = im;
    for (int y = 0; y < im.height; ++y)
        for (int x = 0; x < im.width; ++x)
            std::copy_n(&im.rgba[(std::size_t(y) * im.width + (im.width - 1 - x)) * 4], 4,
                        &out.rgba[(std::size_t(y) * im.width + x) * 4]);
    return out;
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

Error bad(const std::string& pointer, const std::string& what, const std::string& fix) {
    return make_error(pointer + ": " + what, fix);
}

}  // namespace

Result<SheetFixResult> fix_sheet(std::span<const Image> frames, const SheetFixOptions& o) {
    const std::size_t n = frames.size();
    if (n == 0)
        return bad("/frames", "there are no frames to fix.",
                   "Give at least one frame (a sheet with a `sheet` entry, or columns and rows).");
    static const std::vector<std::string> pivots = {"feet", "center", "keep"};
    if (std::find(pivots.begin(), pivots.end(), o.pivot) == pivots.end())
        return bad("/pivot", "unknown pivot '" + o.pivot + "'.", did_you_mean(o.pivot, pivots));
    if (o.padding < 0 || o.padding > 256)
        return bad("/padding", std::format("{} is outside 0..256.", o.padding),
                   "Use a small gutter such as 0, 1 or 2 pixels.");
    if (!(o.fps >= 0) || o.fps > 1000)
        return bad("/fps", "must be 0 (keep the speed) or a number up to 1000.",
                   "Use frames per second, such as 8 or 12.");
    if (!o.durations.empty() && !o.holdFrames.empty())
        return bad("/holdFrames", "`durations` and `holdFrames` both give the timing.",
                   "Pass one: durations in milliseconds per frame, or holdFrames as repeat counts.");
    const double fps = o.fps > 0 ? o.fps : (o.baseFps > 0 ? o.baseFps : 10.0);
    std::vector<int> hold(n, 1);
    if (!o.durations.empty()) {
        if (o.durations.size() != n)
            return bad("/durations", std::format("has {} values but there are {} frames.", o.durations.size(), n),
                       "Give one duration in milliseconds per frame.");
        for (std::size_t i = 0; i < n; ++i) {
            const double ms = o.durations[i];
            if (!(ms > 0) || ms > 60000)
                return bad("/durations/" + std::to_string(i), "must be above 0 and at most 60000 milliseconds.",
                           "A frame that shows for a tenth of a second is 100.");
            hold[i] = int(std::clamp(std::lround(ms * fps / 1000.0), 1L, long(kMaxHold)));
        }
    } else if (!o.holdFrames.empty()) {
        if (o.holdFrames.size() != n)
            return bad("/holdFrames", std::format("has {} values but there are {} frames.", o.holdFrames.size(), n),
                       "Give one repeat count (1.." + std::to_string(kMaxHold) + ") per frame.");
        for (std::size_t i = 0; i < n; ++i) {
            if (o.holdFrames[i] < 1 || o.holdFrames[i] > kMaxHold)
                return bad("/holdFrames/" + std::to_string(i),
                           std::format("{} is outside 1..{}.", o.holdFrames[i], kMaxHold),
                           "1 plays the frame once; 2 holds it for two ticks.");
            hold[i] = o.holdFrames[i];
        }
    }
    // The clip of every frame: the first range that holds it; frames in no range share one clip of their own.
    std::vector<int> group(n, -1);
    for (std::size_t c = 0; c < o.clips.size(); ++c) {
        const auto [first, last] = o.clips[c];
        if (first < 0 || last < first || std::size_t(last) >= n)
            return bad("/clips/" + std::to_string(c),
                       std::format("the range {}..{} is outside the {} frames.", first, last, n),
                       "A clip is {first, last} with 0 <= first <= last < the number of frames.");
        for (int i = first; i <= last; ++i)
            if (group[std::size_t(i)] < 0) group[std::size_t(i)] = int(c);
    }
    std::vector<int> groupSize(o.clips.size() + 1, 0);  // the last slot is the frames of no clip
    auto slot = [&](std::size_t i) { return std::size_t(group[i] < 0 ? int(o.clips.size()) : group[i]); };
    for (std::size_t i = 0; i < n; ++i) ++groupSize[slot(i)];
    std::size_t outFrames = 0;
    for (int h : hold) outFrames += std::size_t(h);
    if (outFrames > kMaxFrames)
        return bad("/holdFrames", std::format("the repeats make {} frames; the most is {}.", outFrames, kMaxFrames),
                   "Hold fewer frames or use a lower fps with durations.");

    const bool feet = o.pivot == "feet";
    const bool keep = o.pivot == "keep";
    std::vector<Measure> m(n);
    std::vector<double> anchors, refs;
    int srcW = 0, srcH = 0;
    for (std::size_t i = 0; i < n; ++i) {
        srcW = std::max(srcW, frames[i].width);
        srcH = std::max(srcH, frames[i].height);
        m[i] = measure(frames[i], feet);
        if (!m[i].empty) {
            anchors.push_back(m[i].anchorX);
            refs.push_back(m[i].refY);
        }
    }
    if (anchors.empty())
        return bad("/frames", "every frame is empty (no pixel with alpha above 8).",
                   "Check the sheet's grid (assets.preview_sheet) or that the image has a transparent background.");

    SheetFixResult res;
    SheetFixReport& rep = res.report;
    rep.pivot = o.pivot;
    rep.sourceCellWidth = srcW;
    rep.sourceCellHeight = srcH;
    rep.fps = fps;
    rep.frames.resize(n);

    // The offsets: how far each picture moves to stand on the common anchor and baseline.
    // The anchor is a column or the line between two (the median of the clip is often a half pixel): `anchor2` is twice its
    // position, `refX` the column at or left of it and `half` 1 when it is between two columns.
    const double anchorMedian = keep ? 0.0 : median(anchors);
    const long anchor2 = std::lround(2.0 * anchorMedian);
    const int refX = int(anchor2 / 2);
    const long half = anchor2 - 2L * refX;
    const int refY = keep ? 0 : int(std::lround(median(refs)));
    std::vector<double> target(n, anchorMedian);
    if (o.keepMotion && !keep) {
        // The real path of the body: a median of three neighbours, so a one-frame jitter goes and a walk across the cell stays.
        std::vector<std::size_t> live;
        for (std::size_t i = 0; i < n; ++i)
            if (!m[i].empty) live.push_back(i);
        for (std::size_t k = 0; k < live.size(); ++k) {
            std::vector<double> w;
            for (std::size_t j = (k ? k - 1 : 0); j <= std::min(live.size() - 1, k + 1); ++j)
                if (slot(live[j]) == slot(live[k])) w.push_back(m[live[j]].anchorX);  // never across a clip border
            target[live[k]] = median(w);
        }
    }
    std::vector<int> offX(n, 0), offY(n, 0);
    long minL = 0, maxR = 0, minT = 0, maxB = 0, reach = 0;
    bool firstInk = true;
    for (std::size_t i = 0; i < n; ++i) {
        SheetFixFrame& f = rep.frames[i];
        f.index = int(i);
        f.hold = hold[i];
        f.empty = m[i].empty;
        if (m[i].empty) continue;
        f.inkWidth = m[i].box.width();
        f.inkHeight = m[i].box.height();
        if (!keep) {
            offX[i] = int(std::lround(target[i] - m[i].anchorX));
            offY[i] = refY - m[i].refY;
        }
        f.offsetX = offX[i];
        f.offsetY = offY[i];
        const long l = long(m[i].box.x0) + offX[i] - refX, r = long(m[i].box.x1) + offX[i] - refX;
        const long t = long(m[i].box.y0) + offY[i] - refY, b = long(m[i].box.y1) + offY[i] - refY;
        if (firstInk) {
            minL = l, maxR = r, minT = t, maxB = b;
            firstInk = false;
        } else {
            minL = std::min(minL, l);
            maxR = std::max(maxR, r);
            minT = std::min(minT, t);
            maxB = std::max(maxB, b);
        }
        reach = std::max(
            reach, std::max(std::labs(2 * l - half), std::labs(2 * r - half)));  // twice the distance to the anchor
    }
    // The cell: the biggest ink of every frame after the move, plus the gutter; as wide on both sides of the anchor, so a flip
    // around the anchor stays inside it ("keep" has no anchor: the cell is the box of all the ink).
    long cellW, shiftX;
    const long shiftY = long(o.padding) - minT;
    if (keep) {
        cellW = maxR - minL + 1 + 2L * o.padding;
        shiftX = long(o.padding) - minL;
    } else {
        cellW = reach + 2L * o.padding + 1;  // the anchor is the middle of the cell, so a flip stays inside it
        shiftX = (reach + 2L * o.padding - half) / 2;
    }
    const long cellH = maxB - minT + 1 + 2L * o.padding;
    if (cellW > kMaxSide || cellH > kMaxSide)
        return bad("/padding",
                   std::format("the new cell would be {}x{} px; a texture side is at most {}.", cellW, cellH, kMaxSide),
                   "A frame has stray pixels far from the body: clean them (image.edit) or crop the frames first.");
    if (std::size_t(cellW) * std::size_t(cellH) * outFrames > kMaxPixels)
        return bad("/frames",
                   std::format("{} frames of {}x{} px are more than the {} million pixels this tool builds.", outFrames,
                               cellW, cellH, kMaxPixels >> 20),
                   "Fewer frames, smaller frames, or no repeats (holdFrames / durations).");
    rep.cellWidth = int(cellW);
    rep.cellHeight = int(cellH);
    rep.anchorX = int((cellW - 1) / 2);
    rep.baselineY = int(shiftY);

    // The aligned cells.
    std::vector<Image> cells(n);
    for (std::size_t i = 0; i < n; ++i) {
        Image& c = cells[i];
        c.width = rep.cellWidth;
        c.height = rep.cellHeight;
        c.rgba.assign(std::size_t(c.width) * c.height * 4, 0);
        if (m[i].empty) continue;
        const Image& s = frames[i];
        for (int y = 0; y < s.height; ++y) {
            const long ny = y + offY[i] - refY + shiftY;
            if (ny < 0 || ny >= cellH) continue;
            for (int x = 0; x < s.width; ++x) {
                const long nx = x + offX[i] - refX + shiftX;
                if (nx < 0 || nx >= cellW) continue;
                std::copy_n(&s.rgba[(std::size_t(y) * s.width + x) * 4], 4,
                            &c.rgba[(std::size_t(ny) * c.width + std::size_t(nx)) * 4]);
            }
        }
    }

    // The facing: a frame much closer to its neighbours when flipped faces the wrong way.
    bool facingChecked = false;
    if (o.mirrorAuto && n >= 3) {
        std::vector<bool> flip(n, false);
        for (std::size_t i = 0; i < n; ++i) {
            if (m[i].empty || groupSize[slot(i)] < 3) continue;  // a clip of under 3 frames has nothing to compare with
            facingChecked = true;
            std::vector<std::size_t> nb;
            if (i > 0 && !m[i - 1].empty && slot(i - 1) == slot(i)) nb.push_back(i - 1);
            if (i + 1 < n && !m[i + 1].empty && slot(i + 1) == slot(i)) nb.push_back(i + 1);
            if (nb.empty()) continue;
            const Image mirror = flipped(cells[i]);
            double d = 0, dm = 0;
            for (std::size_t j : nb) {
                d += frame_difference(cells[i], cells[j]);
                dm += frame_difference(mirror, cells[j]);
            }
            d /= double(nb.size());
            dm /= double(nb.size());
            if (d > 0 && dm < 0.6 * d && d - dm >= 0.002) {
                flip[i] = true;
                rep.frames[i].mirrorGain = round3(d - dm);
            }
        }
        for (std::size_t i = 0; i < n; ++i)
            if (flip[i]) {
                cells[i] = flipped(cells[i]);
                rep.frames[i].mirrored = true;
                rep.mirrored.push_back(int(i));
            }
    }

    // Already clean: nothing moves, nothing flips, one size, no repeats and no gutter asked for.
    bool clean = rep.mirrored.empty() && o.padding == 0 && outFrames == n;
    for (std::size_t i = 0; i < n && clean; ++i)
        if (frames[i].width != srcW || frames[i].height != srcH || offX[i] != 0 || offY[i] != 0) clean = false;
    if (clean) {
        rep.changed = false;
        rep.cellWidth = srcW;
        rep.cellHeight = srcH;
        rep.anchorX = refX;
        rep.baselineY = refY;
        for (std::size_t i = 0; i < n; ++i) {
            res.frames.push_back(frames[i]);
            rep.firstOutput.push_back(int(i));
        }
        rep.notes.push_back(
            "The frames are already on one baseline and one column in one cell size: nothing was changed.");
        return res;
    }
    rep.changed = true;
    int empties = 0;
    for (const Measure& e : m) empties += e.empty ? 1 : 0;
    if (empties > 0)
        rep.notes.push_back(std::format("{} frame(s) have no visible pixel and were left empty.", empties));
    if (!facingChecked && o.mirrorAuto)
        rep.notes.push_back(
            "Facing was not checked: it compares each frame with its neighbours in its clip and needs a "
            "clip of 3 frames or more.");
    for (std::size_t i = 0; i < n; ++i) {
        rep.firstOutput.push_back(int(res.frames.size()));
        for (int h = 0; h < hold[i]; ++h) res.frames.push_back(cells[i]);
    }
    return res;
}

}  // namespace fa

namespace fa::imgedit {

namespace {

constexpr const char* kCommand = "image.sheet_fix";

struct SheetSource {
    std::string path;
    Image image;
    int columns = 1, rows = 1, frameW = 0, frameH = 0, frames = 0, padding = 0;
    Json clips = Json::array();
    Json pivot;                   // the sheet's pivot, or null
    bool discardedEntry = false;  // columns / rows were passed and replaced an existing sheet entry
};

std::vector<Image> cut_frames(const SheetSource& s) {
    std::vector<Image> out;
    const int strideX = s.frameW + 2 * s.padding, strideY = s.frameH + 2 * s.padding;
    for (int f = 0; f < s.frames; ++f) {
        Image im;
        im.width = s.frameW;
        im.height = s.frameH;
        im.rgba.assign(std::size_t(s.frameW) * s.frameH * 4, 0);
        const int x0 = (f % s.columns) * strideX + s.padding, y0 = (f / s.columns) * strideY + s.padding;
        for (int y = 0; y < s.frameH; ++y)
            std::copy_n(&s.image.rgba[(std::size_t(y0 + y) * s.image.width + x0) * 4], std::size_t(s.frameW) * 4,
                        &im.rgba[std::size_t(y) * s.frameW * 4]);
        out.push_back(std::move(im));
    }
    return out;
}

int int_arg(const Json& a, const char* key, int def, int lo, int hi) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return def;
    if (!it->is_number_integer() || it->get<long long>() < lo || it->get<long long>() > hi)
        fail("invalid_argument", std::format("/{}: must be an integer from {} to {}.", key, lo, hi),
             "Check the value in the call.");
    return int(it->get<long long>());
}

SheetSource read_source(const std::string& projectDir, const Json& a, const std::string& rel) {
    SheetSource s;
    s.path = rel;
    const stdfs::path file = assets_detail::project_file(projectDir, rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec))
        fail("not_found", "/path: '" + rel + "' does not exist.",
             "Use assets.list to see the images of the project, or assets.slice_sheet to make a sheet first.");
    auto image = assets_detail::load_image(file, assets_detail::project_import_limits(projectDir));
    if (!image.ok()) fail("invalid_argument", "/path: '" + rel + "': " + image.error().message, image.error().hint);
    s.image = std::move(*image);
    Json entry;
    {
        assets_detail::ProjectRootGuard root(projectDir);
        entry = assets::entry(rel);
    }
    const bool givenGrid = a.contains("columns") || a.contains("rows");
    if (entry.is_object() && entry.contains("sheet") && entry["sheet"].is_object() && !givenGrid) {
        const Json& sh = entry["sheet"];
        // Read the numbers bounded, so the products below cannot overflow.
        auto bounded = [&](const char* key, long long def, long long lo, long long hi) -> int {
            auto it = sh.find(key);
            if (it == sh.end() || !it->is_number()) return int(def);
            const double v = it->get<double>();
            if (!(v >= double(lo) && v <= double(hi)))
                fail("invalid_argument",
                     std::format("/path: the sheet entry of '{}' has {} = {}, outside {} to {}.", rel, key, v, lo, hi),
                     "Fix the entry with assets.slice_sheet, or pass columns and rows to this command.");
            return int(v);
        };
        s.columns = std::max(1, bounded("columns", 1, 0, 16384));
        s.rows = std::max(1, bounded("rows", 1, 0, 16384));
        s.frameW = bounded("frameWidth", 0, 0, 16384);
        s.frameH = bounded("frameHeight", 0, 0, 16384);
        s.padding = bounded("padding", 0, 0, 4096);
        s.frames = bounded("frames", (long long)s.columns * s.rows, 0, (long long)s.columns * s.rows);
        // frameWidth / frameHeight 0 means: the cell is the image divided by the grid.
        if (s.frameW == 0) s.frameW = s.image.width / s.columns - 2 * s.padding;
        if (s.frameH == 0) s.frameH = s.image.height / s.rows - 2 * s.padding;
        if (sh.contains("clips") && sh["clips"].is_array()) s.clips = sh["clips"];
        if (sh.contains("pivot")) s.pivot = sh["pivot"];
    } else {
        if (!givenGrid)
            fail("invalid_argument",
                 "/path: '" + rel +
                     "' has no `sheet` entry in assets.json and no columns / rows were given, so the frames are "
                     "unknown.",
                 "Make the grid first: assets.slice_sheet {\"path\":\"" + rel +
                     "\",\"columns\":6,\"rows\":1} (or auto: true for uneven frames), or pass columns and rows to this "
                     "command.");
        s.columns = int_arg(a, "columns", 1, 1, 1024);
        s.rows = int_arg(a, "rows", 1, 1, 1024);
        s.discardedEntry = entry.is_object() && entry.contains("sheet") && entry["sheet"].is_object();
        if (s.image.width % s.columns != 0)
            fail("invalid_argument",
                 std::format("/columns: {} does not divide the image width ({} px).", s.columns, s.image.width),
                 "Pass a number of columns that divides the width, or cut the sheet with assets.slice_sheet auto: "
                 "true.");
        if (s.image.height % s.rows != 0)
            fail("invalid_argument",
                 std::format("/rows: {} does not divide the image height ({} px).", s.rows, s.image.height),
                 "Pass a number of rows that divides the height, or cut the sheet with assets.slice_sheet auto: true.");
        s.frameW = s.image.width / s.columns;
        s.frameH = s.image.height / s.rows;
        s.frames = int_arg(a, "frames", s.columns * s.rows, 1, s.columns * s.rows);
    }
    const long long needW = (long long)s.columns * (s.frameW + 2 * s.padding);
    const long long needH = (long long)s.rows * (s.frameH + 2 * s.padding);
    if (s.frameW < 1 || s.frameH < 1 || s.frames < 1 || s.frames > (long long)s.columns * s.rows ||
        needW > s.image.width || needH > s.image.height)
        fail("invalid_argument",
             std::format(
                 "/path: the sheet entry of '{}' ({} x {} cells of {}x{}, {} frames, padding {}) does not fit the "
                 "{}x{} image.",
                 rel, s.columns, s.rows, s.frameW, s.frameH, s.frames, s.padding, s.image.width, s.image.height),
             "Fix the entry with assets.slice_sheet, or pass columns and rows.");
    return s;
}

Json fix_sheet_command(const std::string& projectDir, const Json& a) {
    static const std::vector<std::string> keys = {"path",   "pivot",      "fps",    "durations", "holdFrames",
                                                  "mirror", "out",        "dryRun", "columns",   "rows",
                                                  "frames", "keepMotion", "padding"};
    for (auto it = a.begin(); it != a.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            fail("invalid_argument", "/" + it.key() + ": unknown argument '" + it.key() + "'.",
                 did_you_mean(it.key(), keys));
    const std::string pathArg = tooling_detail::arg_string(a, "path", true);
    auto rel = fs::normalize_checked(pathArg);
    if (!rel.ok() || rel->empty())
        fail("invalid_argument", "/path: invalid path '" + pathArg + "'.",
             "Use a project-relative path such as \"assets/hero_walk.png\".");
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    assets_detail::require_usable_manifest(projectDir);

    SheetFixOptions o;
    o.pivot = a.value("pivot", std::string("feet"));
    const std::string mirror = a.value("mirror", std::string("auto"));
    if (mirror != "auto" && mirror != "off")
        fail("invalid_argument", "/mirror: unknown value '" + mirror + "'.",
             did_you_mean(mirror, std::vector<std::string>{"auto", "off"}));
    o.mirrorAuto = mirror == "auto";
    o.keepMotion = tooling_detail::arg_bool(a, "keepMotion", false);
    o.padding = int_arg(a, "padding", 0, 0, 256);
    if (a.contains("fps")) {
        if (!a["fps"].is_number() || a["fps"].get<double>() <= 0 || a["fps"].get<double>() > 1000)
            fail("invalid_argument", "/fps: must be a number above 0 and up to 1000.",
                 "Use frames per second, such as 8 or 12.");
        o.fps = a["fps"].get<double>();
    }
    for (const auto& [key, isMs] : {std::pair{"durations", true}, std::pair{"holdFrames", false}}) {
        if (!a.contains(key)) continue;
        if (!a[key].is_array())
            fail("invalid_argument", std::string("/") + key + ": must be an array with one number per frame.",
                 "For example [100,100,200,100].");
        for (std::size_t i = 0; i < a[key].size(); ++i) {
            const Json& v = a[key][i];
            if (!v.is_number())
                fail("invalid_argument", std::format("/{}/{}: must be a number.", key, i),
                     "For example [100,100,200,100].");
            if (isMs) {
                o.durations.push_back(v.get<double>());
            } else {
                if (!v.is_number_integer())
                    fail("invalid_argument",
                         std::format("/{}/{}: must be an integer (a repeat count), got {}.", key, i, v.dump()),
                         "Use whole numbers from 1 to 64, such as [1,1,3,1]; for times in milliseconds use "
                         "`durations`.");
                o.holdFrames.push_back(int(std::clamp(v.get<double>(), -1.0, 100000.0)));
            }
        }
    }

    const SheetSource src = read_source(projectDir, a, *rel);
    if (!src.clips.empty() && src.clips[0].is_object()) o.baseFps = src.clips[0].value("fps", 10.0);
    for (const Json& c : src.clips) {
        if (!c.is_object()) continue;
        const int first = std::clamp(c.value("firstFrame", 0), 0, src.frames - 1);
        const int last = std::clamp(c.value("lastFrame", src.frames - 1), first, src.frames - 1);
        o.clips.emplace_back(first, last);
    }
    Json warnings = Json::array();
    if (!o.durations.empty() && o.fps <= 0) {
        bool differ = false;
        for (const Json& c : src.clips)
            if (c.is_object() && std::fabs(c.value("fps", 10.0) - o.baseFps) > 1e-9) differ = true;
        if (differ)
            warnings.push_back(
                std::format("The clips have different fps; `durations` were measured against the first clip's fps "
                            "({}). Pass `fps` to measure them against one speed for every clip.",
                            o.baseFps));
    }
    if (src.discardedEntry)
        warnings.push_back("columns / rows were passed, so the clips and pivot of the sheet entry were not used and "
                           "are not kept. Leave columns and rows out to keep them.");
    const std::vector<Image> frames = cut_frames(src);
    auto fixed = fix_sheet(frames, o);
    if (!fixed.ok()) fail("invalid_argument", fixed.error().message, fixed.error().hint);
    const SheetFixReport& rep = fixed->report;
    const std::vector<Image>& out = fixed->frames;

    // The new sheet: the old column count when it fits, the new cells with the old gutter.
    const int columns = std::max(1, std::min(src.columns, int(out.size())));
    const int rows = (int(out.size()) + columns - 1) / columns;
    const int cellW = rep.cellWidth, cellH = rep.cellHeight, gutter = src.padding;
    const long long sheetW = (long long)columns * (cellW + 2 * gutter);
    const long long sheetH = (long long)rows * (cellH + 2 * gutter);
    if (sheetW > 16384 || sheetH > 16384)
        fail("invalid_argument",
             std::format("The fixed sheet would be {}x{} px, more than the 16384 px a texture can have.", sheetW,
                         sheetH),
             "Lower padding, hold fewer frames, or fix the clips as separate sheets.");

    for (const std::string& note : rep.notes) warnings.push_back(note);
    // Clips keep their names; their ranges follow the frames when some were repeated.
    std::vector<assets_detail::SheetClip> clips;
    for (const Json& c : src.clips) {
        assets_detail::SheetClip sc;
        sc.name = c.value("name", std::string());
        const int first = std::clamp(c.value("firstFrame", 0), 0, src.frames - 1);
        const int last = std::clamp(c.value("lastFrame", src.frames - 1), first, src.frames - 1);
        sc.firstFrame = rep.firstOutput[std::size_t(first)];
        sc.lastFrame = rep.firstOutput[std::size_t(last)] + rep.frames[std::size_t(last)].hold - 1;
        sc.fps = o.fps > 0 ? o.fps : c.value("fps", 10.0);
        sc.loop = c.value("loop", true);
        if (c.contains("pivot")) {
            if (rep.changed)
                warnings.push_back(
                    "Clip \"" + sc.name +
                    "\" had its own pivot; the cell changed, so it was dropped. Set it again for the new cell.");
            else if (c["pivot"].is_array() && c["pivot"].size() == 2)
                sc.pivot = std::array<double, 2>{c["pivot"][0].get<double>(), c["pivot"][1].get<double>()};
        }
        clips.push_back(sc);
    }
    std::optional<std::array<double, 2>> pivot;
    if (src.pivot.is_array() && src.pivot.size() == 2) {
        if (rep.changed)
            warnings.push_back(
                std::format("The sheet had a pivot; the cell changed, so it was dropped. The anchor now sits at "
                            "column {}, row {} of the {}x{} cell.",
                            rep.anchorX, rep.baselineY, cellW, cellH));
        else
            pivot = std::array<double, 2>{src.pivot[0].get<double>(), src.pivot[1].get<double>()};
    }
    const Json sheet = assets_detail::sheet_entry(columns, rows, cellW, cellH, int(out.size()), clips, gutter, pivot);

    std::string target = *rel;
    bool written = false;
    if (rep.changed || a.contains("out")) {
        const stdfs::path sheetPath = fs::path_from_utf8(*rel);
        const std::string defaultOut = fs::path_to_utf8(
            sheetPath.parent_path() / fs::path_from_utf8(fs::path_to_utf8(sheetPath.stem()) + "_fixed.png"));
        auto outPath = fs::normalize_checked(tooling_detail::arg_string(a, "out", false, defaultOut));
        if (!outPath.ok() || outPath->empty() || to_lower(fs::extension(*outPath)) != ".png")
            fail("invalid_argument", "/out: must be a project-relative .png path.",
                 "For example \"assets/hero_walk_fixed.png\".");
        check_write_target(projectDir, *outPath, kCommand, "out");
        if (rep.changed) target = *outPath;
    }
    if (!dryRun && rep.changed) {
        Image packed;
        packed.width = int(sheetW);
        packed.height = int(sheetH);
        packed.rgba.assign(std::size_t(packed.width) * packed.height * 4, 0);
        for (std::size_t f = 0; f < out.size(); ++f) {
            const int x0 = int(f) % columns * (cellW + 2 * gutter) + gutter;
            const int y0 = int(f) / columns * (cellH + 2 * gutter) + gutter;
            for (int y = 0; y < cellH; ++y)
                std::copy_n(&out[f].rgba[std::size_t(y) * cellW * 4], std::size_t(cellW) * 4,
                            &packed.rgba[(std::size_t(y0 + y) * packed.width + x0) * 4]);
        }
        const auto png = encode_png(packed);
        std::string err;
        if (!tooling_detail::write_file(assets_detail::project_write_file(projectDir, target),
                                        std::string_view(reinterpret_cast<const char*>(png.data()), png.size()), &err))
            fail("failed", err);
        written = true;
    }
    // The entry follows the pixels; a speed change alone rewrites only the entry (clip fps).
    const bool entryChanged = rep.changed || o.fps > 0;
    if (!dryRun && entryChanged) {
        assets_detail::ProjectRootGuard root(projectDir);
        const Json provenance = target == *rel ? Json() : assets::entry(*rel).value("provenance", Json());
        if (target != *rel && !provenance.is_object())
            warnings.push_back("'" + *rel + "' has no provenance record, so '" + target +
                               "' got none and no recipe. Record where it came from with assets.set_provenance and "
                               "fix the sheet again.");
        auto r = assets::update_entry(target, [&](Json& e) {
            e["sheet"] = sheet;
            if (target != *rel && provenance.is_object()) {
                Json copy = provenance;
                const std::string note = "Fixed from " + *rel + " by image.sheet_fix.";
                copy["notes"] = copy.contains("notes") && copy["notes"].is_string()
                                    ? Json(copy["notes"].get<std::string>() + " " + note)
                                    : Json(note);
                copy.erase("recipe");
                e["provenance"] = copy;
            } else if (target == *rel && rep.changed && e.contains("provenance") && e["provenance"].is_object()) {
                e["provenance"].erase(
                    "recipe");  // the file is now the fixed version: the recipe no longer gives these bytes
            }
        });
        if (!r.ok()) fail("failed", r.error().message, r.error().hint);
    }

    Json frameList = Json::array();
    for (const SheetFixFrame& f : rep.frames) {
        Json j = Json::object({{"index", f.index}, {"offset", Json::array({f.offsetX, f.offsetY})}});
        if (f.empty) j["empty"] = true;
        if (f.mirrored) {
            j["mirrored"] = true;
            j["mirrorGain"] = f.mirrorGain;
        }
        if (f.hold > 1) j["hold"] = f.hold;
        frameList.push_back(j);
    }
    Json mirrored = Json::array();
    for (int i : rep.mirrored) mirrored.push_back(i);
    Json result = Json::object({{"path", target},
                                {"source", *rel},
                                {"changed", rep.changed},
                                {"written", written},
                                {"dryRun", dryRun},
                                {"pivot", rep.pivot},
                                {"cell", Json::array({cellW, cellH})},
                                {"sourceCell", Json::array({rep.sourceCellWidth, rep.sourceCellHeight})},
                                {"anchor", Json::object({{"x", rep.anchorX}, {"baselineY", rep.baselineY}})},
                                {"fps", rep.fps},
                                {"mirrored", mirrored},
                                {"frames", frameList},
                                {"sheet", sheet}});
    if (!warnings.empty()) result["warnings"] = warnings;
    Json next = Json::array();
    if (dryRun)
        next.push_back("Nothing was written (dryRun). Run it again without dryRun to write the fixed sheet.");
    else if (entryChanged)
        next.push_back("Check the result: assets.preview_sheet {\"path\":\"" + target +
                       "\"} draws every frame and flags a seam or a frame cut by its cell.");
    else
        next.push_back("The sheet needed no change. assets.preview_sheet {\"path\":\"" + target +
                       "\"} shows it frame by frame.");
    if (!rep.mirrored.empty())
        next.push_back(
            "Frames were flipped: check in the preview that they face the way the others do; if a symmetric pose "
            "was flipped by mistake, run it again with mirror \"off\".");
    result["nextSteps"] = next;
    return result;
}

}  // namespace

void register_sheet_fix_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Fix a rough sprite sheet: feet on one baseline with no jitter, one uniform cell, retimed, "
                   "wrong-facing frames flipped.";
    info.description =
        "Cuts the sheet into frames (the `sheet` entry of the asset, or `columns` and `rows` for a plain PNG), then: "
        "(1) pivot: \"feet\" (default) puts the lowest row with real ink on one baseline and the body on one column, "
        "so the character does not wobble; \"center\" lines up the middle of each ink box; \"keep\" moves nothing. "
        "(2) one uniform cell: the biggest ink after lining up, plus `padding`. (3) timing: `fps` for every clip, "
        "`durations` (ms per frame) or `holdFrames` (repeat counts); repeated frames move the clips' ranges. "
        "(4) facing: mirror \"auto\" (default) flips a frame that is much closer to its neighbours mirrored "
        "(clips of 3 frames or more). A clean sheet is not rewritten. The result lists the offset of each frame, "
        "the frames flipped, the new cell and the new `sheet` entry; clip names are kept. Check it with "
        "assets.preview_sheet. Example: "
        "{\"path\":\"assets/hero_walk.png\",\"pivot\":\"feet\",\"fps\":10}." FA_COMMAND_DETAILS
        "keepMotion true keeps a real walk across the cell and removes only one-frame jitter. Two wrong frames side "
        "by side are not found. The fixed sheet is `out` (default <name>_fixed.png next to the image; the source is "
        "kept; `out` equal to `path` replaces it); dryRun reports the same result, with the destination as `path`, "
        "and writes nothing. Neighbours and keepMotion windows stay inside one clip. Docs: "
        "docs/images/IMAGES_FRAMES_TILES.md, \"Fixing a rough sheet\".";
    info.inputSchema = Json::parse(R"({
      "type":"object","required":["path"],
      "properties":{
        "path":{"type":"string","description":"Project-relative sheet image with a `sheet` entry in assets.json (assets.slice_sheet makes one), or a plain PNG with columns and rows."},
        "pivot":{"type":"string","enum":["feet","center","keep"],"description":"What every frame is lined up on: feet (default: the lowest real ink row on one baseline, the body on one column), center (the middle of the ink box) or keep (nothing moves; only the cell is unified)."},
        "keepMotion":{"type":"boolean","description":"false (default): the character stands on one column. true: it keeps its real path across the cell and only one-frame jitter is removed."},
        "padding":{"type":"integer","minimum":0,"maximum":256,"description":"Transparent pixels added on every side of the biggest ink to make the cell (default 0)."},
        "mirror":{"type":"string","enum":["auto","off"],"description":"auto (default): flip frames that face the other way than their neighbours. off: never flip."},
        "fps":{"type":"number","exclusiveMinimum":0,"maximum":1000,"description":"New playback speed of every clip, in frames per second. With durations it is also the speed the durations are measured against (default: the first clip's fps, or 10)."},
        "durations":{"type":"array","items":{"type":"number","exclusiveMinimum":0,"maximum":60000},"description":"Milliseconds each frame shows, one per frame: a frame is repeated round(ms * fps / 1000) times, at least once. Not with holdFrames."},
        "holdFrames":{"type":"array","items":{"type":"integer","minimum":1,"maximum":64},"description":"How many times each frame is repeated, one per frame. Not with durations."},
        "columns":{"type":"integer","minimum":1,"description":"For a PNG without a sheet entry: frames per row. Given, it replaces the sheet entry: its clips and pivot are dropped (a warning says so)."},
        "rows":{"type":"integer","minimum":1,"description":"For a PNG without a sheet entry: number of rows."},
        "frames":{"type":"integer","minimum":1,"description":"With columns / rows: how many cells are used, row by row (default all)."},
        "out":{"type":"string","x-fa-path":"write","description":"PNG to write (default <name>_fixed.png next to the image). Not written when the sheet needed no change."},
        "dryRun":{"type":"boolean","description":"Report what would change and write nothing (default false)."}
      }})");
    add_image_command(
        registry, info, [projectDir](const Json& args) { return fix_sheet_command(projectDir, args); }, false);
}

}  // namespace fa::imgedit
