// The timed reveal of a Text: the plan (when does each character start), the look of a character while it appears and the
// system that advances Text.revealElapsed. See fa/render/text_reveal.h.
#include "fa/render/text_reveal.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <unordered_map>

#include "fa/core/utf8.h"
#include "fa/scene/rich_text.h"
#include "text_shaper.h"

namespace fa {
namespace {

bool is_space(char32_t c) {
    return c == U' ' || c == U'\t' || c == U'\n' || c == U'\r' || c == 0xA0 || c == 0x3000 ||
           (c >= 0x2000 && c <= 0x200A);
}
// Ideographs and kana: each is a word of its own (they are written without spaces).
bool is_ideograph(char32_t c) {
    return (c >= 0x3040 && c <= 0x30FF) || (c >= 0x3400 && c <= 0x4DBF) || (c >= 0x4E00 && c <= 0x9FFF) ||
           (c >= 0xF900 && c <= 0xFAFF) || (c >= 0x20000 && c <= 0x3FFFF);
}
// Marks written after an ideograph that stay with it as one word.
bool is_cjk_mark(char32_t c) {
    return (c >= 0x3001 && c <= 0x3003) || (c >= 0x3008 && c <= 0x3011) || (c >= 0xFF01 && c <= 0xFF0F) ||
           (c >= 0xFF1A && c <= 0xFF20);
}
bool is_closer(char32_t c) {
    switch (c) {
        case U'"':
        case U'\'':
        case U')':
        case U']':
        case U'}':
        case 0xBB:
        case 0x2019:
        case 0x201D:
        case 0x203A: return true;
        default: return false;
    }
}

}  // namespace

int TextRevealPlan::started(float elapsed) const {
    return int(std::upper_bound(start.begin(), start.end(), elapsed) - start.begin());
}

std::string TextRevealPlan::cluster_text(int c) const {
    std::string out;
    if (c < 0 || c >= clusters()) return out;
    const std::size_t from = first[std::size_t(c)];
    const std::size_t to = c + 1 < clusters() ? first[std::size_t(c) + 1] : text.size();
    for (std::size_t i = from; i < to && i < text.size(); ++i) utf8_append(out, text[i]);
    return out;
}

namespace {
// Every plan ends after a little time, also a text of one character or none: a saved `revealElapsed` of 0 then always means "not
// started", never "ended", so a loaded scene does not send "textRevealed" again for a text that had ended.
constexpr float kMinEnd = 0.001f;
}  // namespace

std::uint64_t text_reveal_hash(const std::string& text) {
    std::uint64_t h = 1469598103934665603ull;
    for (unsigned char c : text) {
        h ^= c;
        h *= 1099511628211ull;
    }
    return h == 0 ? 1 : h;
}

namespace {
TextRevealPlan compute_plan(const Text& t) {
    TextRevealPlan plan;
    plan.end = kMinEnd;
    plan.text = utf8_decode(t.text);
    if (t.markup) plan.text = parse_markup(plan.text).text;
    const std::vector<std::uint32_t> g = render::grapheme_index(plan.text);
    const std::size_t n = g.empty() ? 0 : std::size_t(g.back()) + 1;
    if (n == 0) return plan;
    // Per cluster: its first code point and whether it holds a line break.
    plan.first.assign(n, 0);
    std::vector<char> hasNewline(n, 0);
    for (std::size_t i = g.size(); i-- > 0;) {
        plan.first[g[i]] = std::uint32_t(i);
        if (plan.text[i] == U'\n') hasNewline[g[i]] = 1;
    }
    const auto cp = [&](std::size_t c) { return plan.text[plan.first[c]]; };
    const std::u32string pauseSet = utf8_decode(t.revealPauseChars);
    const auto is_pause = [&](std::size_t c) { return pauseSet.find(cp(c)) != std::u32string::npos; };
    std::vector<char> ws(n, 0);
    for (std::size_t c = 0; c < n; ++c) ws[c] = is_space(cp(c)) ? 1 : 0;

    // Where a sentence ends: after the last character of a word that ends in a pause mark (closers may follow it), and after any
    // non-ASCII pause mark (ideographic stops are not followed by a space).
    std::vector<char> pauseAfter(n, 0);
    for (std::size_t c = 0; c < n; ++c) {
        if (ws[c]) continue;
        if (cp(c) > 0x7F && is_pause(c)) pauseAfter[c] = !(c + 1 < n && cp(c + 1) > 0x7F && is_pause(c + 1));
        if (c + 1 == n || ws[c + 1]) {
            bool has = false;
            for (std::size_t r = c + 1; r-- > 0 && !ws[r] && (is_pause(r) || is_closer(cp(r)));)
                has = has || is_pause(r);
            if (has) pauseAfter[c] = 1;
        }
    }

    // Units, in the order of the text.
    std::vector<std::size_t> unitStart;  // the first cluster of each unit
    for (std::size_t c = 0; c < n; ++c) {
        bool begin = c == 0;
        if (c > 0) {
            switch (t.revealBy) {
                case TextRevealUnit::Character: begin = true; break;
                case TextRevealUnit::Word:
                    begin = !ws[c] &&
                            (ws[c - 1] || (is_ideograph(cp(c)) || (is_ideograph(cp(c - 1)) && !is_cjk_mark(cp(c)))));
                    break;
                case TextRevealUnit::Line: begin = hasNewline[c - 1] != 0; break;
            }
        }
        if (begin) unitStart.push_back(c);
    }
    const double speed = t.revealSpeed > 0 && std::isfinite(t.revealSpeed) ? double(t.revealSpeed) : 0.0;
    const double pause = t.revealPause > 0 && std::isfinite(t.revealPause) ? double(t.revealPause) : 0.0;
    plan.start.assign(n, 0.0f);
    if (speed > 0) {
        double pausesBefore = 0;
        for (std::size_t u = 0; u < unitStart.size(); ++u) {
            const std::size_t from = unitStart[u], to = u + 1 < unitStart.size() ? unitStart[u + 1] : n;
            const float at = float(double(u) / speed + pausesBefore * pause);
            for (std::size_t c = from; c < to; ++c) plan.start[c] = at;
            std::size_t last = to;  // the last character that is not a space: a sentence ends there or not at all
            while (last > from && ws[last - 1]) --last;
            if (last > from && pauseAfter[last - 1]) pausesBefore += 1;
        }
    }
    const double dur =
        t.revealStyle != TextRevealStyle::None && t.revealGlyphDuration > 0 && std::isfinite(t.revealGlyphDuration)
            ? double(t.revealGlyphDuration)
            : 0.0;
    plan.end = std::max(kMinEnd, float(double(plan.start.back()) + dur));
    return plan;
}

// The plan reads only these fields (font, size and wrap width do not change when a character starts), so they are its key. A
// cache hit compares them all, never only a hash: the result is the one compute_plan gives, bit for bit.
struct PlanKey {
    std::string text, pauseChars;
    bool markup = false;
    TextRevealUnit by = TextRevealUnit::Character;
    TextRevealStyle style = TextRevealStyle::None;
    float speed = 0, pause = 0, glyphDuration = 0;
    bool operator==(const PlanKey& o) const {
        const auto same = [](float a, float b) {
            return std::memcmp(&a, &b, sizeof a) == 0;
        };  // NaN keys equal themselves
        return markup == o.markup && by == o.by && style == o.style && same(speed, o.speed) && same(pause, o.pause) &&
               same(glyphDuration, o.glyphDuration) && text == o.text && pauseChars == o.pauseChars;
    }
};
PlanKey plan_key(const Text& t) {
    return PlanKey{t.text,        t.revealPauseChars, t.markup,      t.revealBy,
                   t.revealStyle, t.revealSpeed,      t.revealPause, t.revealGlyphDuration};
}

// The plans of the Texts that are revealing, kept between steps: a plan is rebuilt only when its Text changes. Bounded: past
// kMaxPlans the cache starts again (a changing text builds one plan per change, the same work as before).
const TextRevealPlan& cached_plan(const Text& t) {
    struct Entry {
        PlanKey key;
        TextRevealPlan plan;
    };
    constexpr std::size_t kMaxPlans = 256;
    thread_local std::unordered_map<std::uint64_t, Entry> cache;  // by a hash of the key; the key itself decides a hit
    std::uint64_t h = text_reveal_hash(t.text) ^ (text_reveal_hash(t.revealPauseChars) * 31);
    const PlanKey key = plan_key(t);
    h = h * 1099511628211ull ^ (std::uint64_t(key.markup) | std::uint64_t(key.by) << 1 | std::uint64_t(key.style) << 8);
    std::uint32_t bits[3];
    std::memcpy(&bits[0], &key.speed, 4);
    std::memcpy(&bits[1], &key.pause, 4);
    std::memcpy(&bits[2], &key.glyphDuration, 4);
    for (std::uint32_t b : bits) h = (h ^ b) * 1099511628211ull;
    auto it = cache.find(h);
    if (it != cache.end() && it->second.key == key) return it->second.plan;
    if (cache.size() >= kMaxPlans) cache.clear();
    Entry& e = cache[h];  // a hash collision with another key replaces it
    e.key = key;
    e.plan = compute_plan(t);
    return e.plan;
}
}  // namespace

TextRevealPlan text_reveal_plan(const Text& t) { return compute_plan(t); }

TextGlyphReveal text_reveal_glyph(TextRevealStyle style, float progress, bool reduceMotion) {
    TextGlyphReveal out;
    if (style == TextRevealStyle::None || !(progress < 1.0f)) return out;
    const float p = std::clamp(progress, 0.0f, 1.0f);
    out.alpha = p;
    if (reduceMotion || style == TextRevealStyle::Fade) return out;
    if (style == TextRevealStyle::Pop) {
        constexpr float c1 = 1.70158f, c3 = c1 + 1.0f;  // ease out back: overshoots 1 by about a tenth
        const float q = p - 1.0f;
        out.scale = 1.0f + c3 * q * q * q + c1 * q * q;
        out.alpha = std::min(1.0f, p * 3.0f);
        return out;
    }
    const float left = (1.0f - p) * (1.0f - p) * (1.0f - p);  // cubic ease out
    out.dy = (style == TextRevealStyle::SlideUp ? -0.5f : 0.5f) * left;
    return out;
}

bool text_reveal_draw_time(const Text& t, float& elapsed) {
    if (!(t.revealSpeed > 0)) return false;
    // No step has touched this Text (the editor's edit view runs none, a picture drawn outside the engine): the whole text.
    if (t.revealSeen == 0 && !(t.revealElapsed > 0)) return false;
    const std::uint64_t h = text_reveal_hash(t.text);
    const bool changed = t.revealSeen != 0 && t.revealSeen != h;
    elapsed = changed || !std::isfinite(t.revealElapsed) ? 0.0f : std::max(0.0f, t.revealElapsed);
    return !(!changed && t.revealEnded && elapsed >= t.revealEnd);
}

namespace {

void send(World& world, Entity e, const char* name, Json data) {
    world.events().game.push_back(GameEvent{name, std::move(data), e});
}

// One step of one Text: restart on a changed text, advance by `dt`, send the events.
void step(World& world, Entity e, Text& t, float dt) {
    if (!(t.revealSpeed > 0)) return;
    const std::uint64_t h = text_reveal_hash(t.text);
    if (!std::isfinite(t.revealElapsed) || t.revealElapsed < 0) t.revealElapsed = 0.0f;
    const bool adopt = t.revealSeen == 0;
    if (!adopt && t.revealSeen != h) {  // the text changed: from the first character again
        t.revealElapsed = 0.0f;
        t.revealAnnounced = 0;
        t.revealEnded = false;
    }
    t.revealSeen = h;
    if (t.revealEnded && t.revealElapsed >= t.revealEnd) {  // the usual case of a finished text: no plan, no work
        t.revealElapsed = t.revealEnd;                      // (a skip or a huge revealElapsed lands on the end)
        return;
    }
    const TextRevealPlan& plan = cached_plan(t);
    if (adopt) {  // a scene loaded in the middle of a line goes on from there without repeating what was announced
        t.revealAnnounced = t.revealElapsed > 0 ? plan.started(t.revealElapsed) : 0;
        t.revealEnded = t.revealElapsed > 0 && t.revealElapsed >= plan.end;
        t.revealEnd = plan.end;
    }
    t.revealEnded = t.revealEnded && t.revealElapsed >= plan.end;  // a revealElapsed set back replays it
    if (t.revealAnnounced > plan.started(t.revealElapsed)) t.revealAnnounced = 0;
    if (dt > 0 && std::isfinite(dt)) t.revealElapsed += dt;
    t.revealElapsed = std::min(t.revealElapsed, plan.end);
    const int started = plan.started(t.revealElapsed);
    if (started > t.revealAnnounced) {
        if (t.revealCharEvents)
            send(world, e, "textRevealChar",
                 Json::object({{"id", world.id_of(e)},
                               {"index", started - 1},
                               {"count", started - t.revealAnnounced},
                               {"char", plan.cluster_text(started - 1)}}));
        t.revealAnnounced = started;
    }
    if (!t.revealEnded && t.revealElapsed >= plan.end) {
        t.revealEnded = true;
        t.revealEnd = plan.end;
        send(world, e, "textRevealed", Json::object({{"id", world.id_of(e)}}));
    }
}

}  // namespace

void update_text_reveal(World& world, float dt, RenderSpace space) {
    world.each<Text>([&](Entity e, Text& t) {
        if (t.space != space || !(t.revealSpeed > 0)) return;
        if (!world.active_in_hierarchy(e) || world.pending_destroy(e)) return;
        step(world, e, t, dt);
    });
}

TextRevealInfo text_reveal_info(World& world, Entity e) {
    TextRevealInfo out;
    Text* t = world.get<Text>(e);
    if (!t || !(t->revealSpeed > 0)) return out;
    step(world, e, *t, 0.0f);
    const TextRevealPlan& plan = cached_plan(*t);
    out.enabled = true;
    out.elapsed = t->revealElapsed;
    out.duration = plan.end;
    out.total = plan.clusters();
    out.revealed = plan.started(t->revealElapsed);
    out.revealing = !t->revealEnded;
    return out;
}

bool text_reveal_skip(World& world, Entity e) {
    Text* t = world.get<Text>(e);
    if (!t || !(t->revealSpeed > 0)) return false;
    step(world, e, *t, 0.0f);   // a pending restart first
    t->revealElapsed = 1.0e9f;  // clamped to the end by the step
    step(world, e, *t, 0.0f);
    return true;
}

bool text_reveal_restart(World& world, Entity e) {
    Text* t = world.get<Text>(e);
    if (!t || !(t->revealSpeed > 0)) return false;
    t->revealElapsed = 0.0f;
    t->revealAnnounced = 0;
    t->revealEnded = false;
    t->revealSeen = text_reveal_hash(t->text);
    return true;
}

}  // namespace fa
