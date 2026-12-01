// Five small readers of text and JSON that other people write, in one target (each is a few hundred lines at most, and they
// share the way the input is cut): the world index (parse_world_index), the rig document (parse_rig_doc), a localization table
// (parse_string_table) and the dates of `--date`, `game.setDate` and the telemetry logs (parse_calendar_date, parse_iso_utc_ms).
//
// Input: byte 0 picks the reader (0 world index, 1 rig document, 2 string table, 3 dates; the others are the dates too), bit 7
// of byte 0 on a world index also checks that the cell scenes exist (the target's own empty project: none does, so the "did you
// mean" path runs). The rest is the JSON text (the readers that take a document) or the date text. Properties: a reader that
// says no gives a message; a date that parses prints and parses again to the same date; a time that parses prints and parses
// again to the same millisecond.
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/date.h"
#include "fa/core/i18n.h"
#include "fa/core/json.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/world_index.h"
#include "fuzz_support.h"

namespace {

void fuzz_dates(std::string_view text) {
    auto date = fa::parse_calendar_date(text, "fuzz");
    if (!date.ok()) {
        if (date.error().message.empty()) fa::fuzz::fail("parse_calendar_date failed without saying why");
    } else {
        auto again = fa::parse_calendar_date(date->iso_datetime(), "again");
        if (!again.ok()) fa::fuzz::fail("a date that parsed does not parse again from iso_datetime");
        if (again->iso_datetime() != date->iso_datetime())
            fa::fuzz::fail("a date changed when printed and parsed again");
        (void)date->weekday();
        (void)date->utc();
        (void)date->days_since_epoch();
    }
    std::int64_t ms = 0;
    if (fa::parse_iso_utc_ms(text, ms)) {
        std::int64_t back = 0;
        if (!fa::parse_iso_utc_ms(fa::iso_utc_ms(ms), back)) fa::fuzz::fail("a time that parsed does not parse again");
        if (back != ms) fa::fuzz::fail("a time changed by a millisecond count or more when printed and parsed again");
    }
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), fa::fuzz::empty_project(), true);
    (void)once;
    if (size == 0) return 0;
    const std::uint8_t mode = data[0];
    const std::string_view text = fa::fuzz::as_text(data + 1, size - 1);
    const std::uint8_t reader = mode & 0x7f;
    if (reader >= 3) {
        fuzz_dates(text);
        return 0;
    }
    auto json = fa::parse_json(std::string(text), "fuzz.json");
    if (!json.ok()) return 0;
    if (reader == 0) {
        fa::WorldIndexOptions options;
        options.checkFiles = (mode & 0x80) != 0;
        std::vector<fa::WorldIndexIssue> issues;
        auto index = fa::parse_world_index(*json, "worlds/fuzz.world.json", options, &issues);
        if (!index.ok() && index.error().message.empty()) fa::fuzz::fail("parse_world_index failed without saying why");
        if (index.ok()) {
            // Everything the readers of a loaded index call.
            (void)fa::world_index_to_json(*index);
            for (const fa::WorldCell& cell : index->cells) {
                (void)index->distance_to(cell, 1.5, -2.5);
                (void)fa::world_cell_corner(*index, cell);
            }
            std::int64_t i = 0, j = 0;
            index->cell_of(12.5, -30.0, i, j);
        }
    } else if (reader == 1) {
        std::vector<fa::RigIssue> issues;
        auto rig = fa::parse_rig_doc(*json, "fuzz.rig.json", &issues);
        if (!rig.ok() && rig.error().message.empty()) fa::fuzz::fail("parse_rig_doc failed without saying why");
        if (rig.ok()) (void)fa::rig_doc_to_json(*rig);
    } else {
        auto table = fa::parse_string_table(*json, "es", "locales/es.json");
        if (!table.ok() && table.error().message.empty())
            fa::fuzz::fail("parse_string_table failed without saying why");
    }
    return 0;
}
