// The logic of the Timeline panel (timeline_model.h): rows and their groups, clips, selection and the commands an edit makes.
#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/tooling.h"
#include "timeline_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;

// Two tracks of the entity "cam" (a group), one of the Timeline's own entity, a card track and a sound track.
const char* const kDoc = R"({"format":"factoria.timeline/1","duration":10,"markers":[{"t":1,"name":"start"}],"tracks":[
 {"kind":"property","name":"camPos","entity":"cam","field":"position","keys":[{"t":0,"value":[0,0,0]},{"t":2,"value":[1,0,0]},{"t":4,"value":[2,0,0]}]},
 {"kind":"property","name":"own","field":"scale","keys":[{"t":1,"value":[1,1,1]}]},
 {"kind":"card","name":"titles","items":[{"at":1,"duration":2,"text":"One"},{"at":5,"duration":1,"text":"Two"}]},
 {"kind":"property","name":"camRot","entity":"cam","field":"rotation","keys":[{"t":3,"value":[0,0,0]}]},
 {"kind":"sound","name":"sfx","items":[{"at":2.5,"sound":"assets/a.wav"}]}]})";

struct Project {
    stdfs::path dir;
    std::unique_ptr<Engine> engine;
    CutsceneModel model;

    Project() {
        dir = stdfs::temp_directory_path() / ("fa_cutscene_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "assets" / "timelines");
        std::ofstream(dir / "factoria.json") << R"({"format":"factoria.project/1","name":"T","id":"com.example.t"})";
        std::ofstream(dir / "assets" / "timelines" / "a.timeline.json") << kDoc;
        engine = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(engine->init(c, nullptr, &err), err);
        register_project_commands(*engine, dir.generic_string());
        model.path = "assets/timelines/a.timeline.json";
        reload();
    }
    ~Project() {
        engine->shutdown();
        engine.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void reload() { model.take(read_cutscene(model.path)); }
    // Runs the calls of one edit; the undo of the first one, which undoes them all.
    Json run(const std::vector<ModelCall>& calls) {
        Json undo;
        for (const auto& [name, args] : calls) {
            const CommandResult r = engine->commands().call(name, args);
            REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
            if (undo.is_null() && r.result.contains("undo")) undo = r.result["undo"]["args"];
        }
        reload();
        return undo;
    }
    void undo(const Json& args) { run({{"timeline.restore", args}}); }
    std::vector<std::string> row_keys() const {
        std::vector<std::string> out;
        for (std::size_t i = 0; i < model.track_count(); ++i) out.push_back(model.track(i).key);
        return out;
    }
    std::vector<double> times(int track) const {
        std::vector<double> out;
        const TimelineTrack& t = model.doc()->tracks[std::size_t(track)];
        if (t.kind == TimelineTrackKind::Property)
            for (const ClipKey& k : t.property.keys) out.push_back(double(k.t));
        else
            for (const TimelineItem& it : t.items) out.push_back(it.at);
        return out;
    }
};

using Keys = std::vector<std::string>;
using Times = std::vector<double>;

}  // namespace

TEST_CASE("cutscene model: the tracks of one entity sit under a row that folds") {
    Project p;
    REQUIRE_MESSAGE(p.model.doc(), p.model.error);
    CHECK(p.row_keys() == Keys{"g:cam", "t0", "t3", "t1", "t2", "t4"});
    CHECK(p.model.clip_count(0) == 0);
    CHECK(p.model.row_of(3) == 2);

    const std::uint64_t before = p.model.revision();
    p.model.set_folded("cam", true);
    CHECK(p.model.revision() != before);
    CHECK(p.row_keys() == Keys{"g:cam", "t1", "t2", "t4"});
    CHECK(p.model.row_of(3) == -1);
    REQUIRE(p.model.clip_count(0) == 4);  // the keys of both tracks, as marks nothing moves
    const toolui::TimelineClip mark = p.model.clip(0, 3);
    CHECK(mark.start == doctest::Approx(3.0));
    CHECK_FALSE(mark.movable);
    CHECK_FALSE(p.model.ref(mark.key).has_value());
    CHECK(p.model.move({mark.key}, 1.0).empty());
    p.model.set_folded("cam", false);
    CHECK(p.model.track_count() == 6);
}

TEST_CASE("cutscene model: clips, markers and what a clip key names") {
    Project p;
    const toolui::TimelineClip key = p.model.clip(1, 1);
    CHECK(key.key == "k/0/20000");
    CHECK(key.length == 0.0);
    CHECK_FALSE(key.trimmable);
    const toolui::TimelineClip card = p.model.clip(4, 0);
    CHECK(card.key == "i/2/0");
    CHECK(card.name == "One");
    CHECK(card.length == doctest::Approx(2.0));
    CHECK(card.trimmable);
    CHECK_FALSE(p.model.clip(5, 0).trimmable);  // a sound is a moment
    REQUIRE(p.model.marker_count() == 1);
    CHECK(p.model.marker(0).name == "start");
    CHECK(p.model.duration() == doctest::Approx(10.0));
    for (const char* bad : {"", "k/", "k/0/1", "k/9/0", "i/0/0", "k/2/10000", "i/2/7", "k/0/20000x", "t0"})
        CHECK_MESSAGE(!p.model.ref(bad).has_value(), bad);
    // a clip goes to no other track
    CHECK(p.model.refuses("k/0/20000", "t0") == std::nullopt);
    CHECK(p.model.refuses("k/0/20000", "t3").has_value());
    CHECK(p.model.refuses("i/2/0", "g:cam").has_value());
}

TEST_CASE("cutscene model: what is selected says the track and the item") {
    Project p;
    p.model.select_clip("i/2/1");
    CHECK(p.model.selectedTrack == 2);
    CHECK(p.model.selectedItem == 1);
    p.model.selection.keys = {"k/0/0", "k/0/40000", "k/3/30000"};
    p.model.selection.cursor = "k/0/40000";
    p.model.selection_changed();
    CHECK(p.model.selectedTrack == 0);
    CHECK(p.model.selectedItem == -1);
    CHECK(p.model.selected_key_times(0) == Times{0.0, 4.0});
    p.model.select_track(4);
    CHECK(p.model.selection.size() == 0);
    CHECK(p.model.selectedTrack == 4);
    // a key that is gone leaves the selection, a track that is gone is not selected
    p.model.select_clip("k/0/20000");
    p.run({{"timeline.remove_keys", Json{{"path", p.model.path}, {"track", 0}, {"times", Json::array({2.0})}}}});
    CHECK(p.model.selection.size() == 0);
}

TEST_CASE("cutscene model: keys of one track move with one move_keys, clamped to the document") {
    Project p;
    Keys moved;
    const std::vector<ModelCall> calls = p.model.move({"k/0/20000", "k/0/40000"}, 1.5, &moved);
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.move_keys");
    CHECK(moved == Keys{"k/0/35000", "k/0/55000"});
    const Json undo = p.run(calls);
    CHECK(p.times(0) == Times{0.0, 3.5, 5.5});
    p.undo(undo);
    CHECK(p.times(0) == Times{0.0, 2.0, 4.0});

    // the clamp: nothing goes before 0 nor past the end
    CHECK(p.model.move({"k/0/0"}, -3.0).empty());
    const std::vector<ModelCall> far = p.model.move({"k/0/40000"}, 100.0);
    REQUIRE(far.size() == 1);
    CHECK(far[0].second["offset"] == doctest::Approx(6.0));
    CHECK(p.model.move({"k/0/40000"}, 0.0).empty());
}

TEST_CASE("cutscene model: one item moves with set_item, clips of several tracks with one restore") {
    Project p;
    Keys moved;
    std::vector<ModelCall> calls = p.model.move({"i/2/0"}, 6.0, &moved);
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.set_item");
    CHECK(moved == Keys{"i/2/1"});  // past the other card: the file is written in the order of time
    Json undo = p.run(calls);
    CHECK(p.times(2) == Times{5.0, 7.0});
    CHECK(p.model.ref(moved[0]).has_value());
    p.undo(undo);

    // the whole of a card is kept inside the document
    calls = p.model.move({"i/2/1"}, 100.0);
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].second["set"]["at"] == doctest::Approx(9.0));

    moved.clear();
    calls = p.model.move({"k/0/20000", "k/3/30000", "i/2/1", "i/4/0"}, 0.5, &moved);
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.restore");
    undo = p.run(calls);
    CHECK(p.times(0) == Times{0.0, 2.5, 4.0});
    CHECK(p.times(3) == Times{3.5});
    CHECK(p.times(2) == Times{1.0, 5.5});
    CHECK(p.times(4) == Times{3.0});
    CHECK(moved.size() == 4);
    for (const std::string& k : moved) CHECK_MESSAGE(p.model.ref(k).has_value(), k);
    p.undo(undo);
    CHECK(p.times(0) == Times{0.0, 2.0, 4.0});
    CHECK(p.times(4) == Times{2.5});
}

TEST_CASE("cutscene model: the ends of an item trim it") {
    Project p;
    Keys moved;
    std::vector<ModelCall> calls = p.model.trim("i/2/0", 0.5, 2.5, &moved);
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.set_item");
    CHECK(moved == Keys{"i/2/0"});
    p.run(calls);
    CHECK(p.model.item_at(2, 0)->at == doctest::Approx(0.5));
    CHECK(p.model.item_at(2, 0)->duration == doctest::Approx(2.5));
    calls = p.model.trim("i/2/0", 0.5, 0.0);
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].second["set"]["duration"] == doctest::Approx(0.05));
    CHECK(calls[0].second["set"].size() == 1);
    CHECK(p.model.trim("i/2/0", 0.5, 2.5).empty());      // as it is
    CHECK(p.model.trim("i/4/0", 1.0, 2.0).empty());      // a sound has no length
    CHECK(p.model.trim("k/0/20000", 1.0, 2.0).empty());  // nor a key
}

TEST_CASE("cutscene model: removing clips, and the last key of a track stays") {
    Project p;
    std::string why;
    CHECK(p.model.remove({"k/1/10000"}, &why).empty());
    CHECK(why.find("at least one key") != std::string::npos);
    CHECK(p.model.remove({"k/0/20000", "k/1/10000"}).empty());

    std::vector<ModelCall> calls = p.model.remove({"k/0/20000", "k/0/40000"});
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.remove_keys");
    calls = p.model.remove({"i/2/1"});
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.remove_item");
    calls = p.model.remove({"k/0/20000", "i/2/0", "i/2/1", "i/4/0"});
    REQUIRE(calls.size() == 1);
    CHECK(calls[0].first == "timeline.restore");
    const Json undo = p.run(calls);
    CHECK(p.times(0) == Times{0.0, 4.0});
    CHECK(p.times(2).empty());
    CHECK(p.times(4).empty());
    p.undo(undo);
    CHECK(p.times(2) == Times{1.0, 5.0});
}

TEST_CASE("cutscene model: tracks, keys, items and markers as commands") {
    Project p;
    p.run(p.model.set_track(1, "name", "scale"));
    CHECK(p.model.doc()->tracks[1].name == "scale");
    p.run(p.model.set_track(1, "muted", true));
    CHECK(p.model.doc()->tracks[1].muted);
    p.run(p.model.set_key(0, Json{{"t", 6.0}, {"value", Json::array({3, 0, 0})}}));
    CHECK(p.times(0) == Times{0.0, 2.0, 4.0, 6.0});
    CHECK(p.model.move_key(0, 6.0, 6.0).empty());
    p.run(p.model.move_key(0, 6.0, 12.0));
    CHECK(p.times(0).back() == doctest::Approx(10.0));
    CHECK(p.model.key_near(0, 10.0) != nullptr);
    p.run(p.model.add_item(2, Json{{"at", 9.5}, {"duration", 2.0}, {"text", "End"}}));
    CHECK(p.model.duration() == doctest::Approx(11.5));
    p.run(p.model.set_item(2, 2, Json{{"text", "Fin"}}));
    CHECK(p.model.item_at(2, 2)->text == "Fin");
    p.run(p.model.set_duration(20.0));
    CHECK(p.model.duration() == doctest::Approx(20.0));
    p.run(p.model.remove_track(4));
    CHECK(p.model.doc()->tracks.size() == 4);

    Json undo = p.run(p.model.add_marker(5.0, "middle"));
    REQUIRE(p.model.marker_count() == 2);
    CHECK(p.model.marker(1).name == "middle");
    p.run(p.model.rename_marker(1, "half"));
    CHECK(p.model.marker(1).name == "half");
    CHECK(p.model.rename_marker(1, "half").empty());
    p.run(p.model.move_marker(1, 0.25));
    CHECK(p.model.marker(0).name == "half");
    p.run(p.model.remove_marker(0));
    CHECK(p.model.marker_count() == 1);
    CHECK(p.model.remove_marker(4).empty());
    p.undo(undo);
    CHECK(p.model.marker_count() == 1);
}

TEST_CASE("cutscene model: a file that does not load says why, and nothing is left of the one before") {
    Project p;
    p.model.select_clip("i/2/0");
    std::ofstream(p.dir / "assets" / "timelines" / "a.timeline.json") << "{";
    clear_timeline_cache();
    p.reload();
    CHECK(p.model.doc() == nullptr);
    CHECK_FALSE(p.model.error.empty());
    CHECK(p.model.track_count() == 0);
    CHECK(p.model.selection.size() == 0);
    CHECK(p.model.move({"i/2/0"}, 1.0).empty());
    CHECK(p.model.add_marker(1.0, "x").empty());
}

TEST_CASE("cutscene model: check issues name their track, item or key") {
    const Json result = Json::parse(R"({"errors":[{"pointer":"/tracks/2/items/1/at","message":"m","fix":"f"},
        {"pointer":"/tracks/0/keys/12","message":"k"},{"pointer":"/duration","message":"d"}],
        "warnings":[{"pointer":"/tracks/999999999999/x","message":"w"},{"pointer":"/tracks/1","message":"t"}]})");
    const std::vector<CutsceneIssue> issues = cutscene_issues(result);
    REQUIRE(issues.size() == 5);
    CHECK(issues[0].error);
    CHECK((issues[0].track == 2 && issues[0].item == 1 && issues[0].key == -1));
    CHECK((issues[1].track == 0 && issues[1].key == 12));
    CHECK(issues[2].track == -1);
    CHECK((!issues[3].error && issues[3].track == -1));
    CHECK(issues[4].track == 1);
    CHECK(cutscene_issues(Json()).empty());
}

TEST_CASE("cutscene model: 2,000 tracks and 20,000 clips are all there") {
    Json tracks = Json::array();
    for (int t = 0; t < 2000; ++t) {
        Json keys = Json::array();
        for (int k = 0; k < 10; ++k)
            keys.push_back(Json{{"t", k * 0.5}, {"value", t % 4 == 3 ? Json(k) : Json(Json::array({k, 0, 0}))}});
        tracks.push_back(Json{{"kind", "property"},
                              {"name", "t" + std::to_string(t)},
                              {"entity", "n" + std::to_string(t / 4)},
                              {"field", t % 4 == 0   ? "position"
                                        : t % 4 == 1 ? "rotation"
                                        : t % 4 == 2 ? "scale"
                                                     : "position.z"},
                              {"keys", keys}});
    }
    // Past what a file may hold: the document is made here, as the parser gives it, track by track.
    auto big = std::make_shared<TimelineDoc>();
    big->duration = 100.0;
    for (std::size_t t = 0; t < tracks.size(); ++t) {
        auto one = parse_timeline(
            Json{{"format", "factoria.timeline/1"}, {"duration", 100}, {"tracks", Json::array({tracks[t]})}}, "");
        REQUIRE_MESSAGE(one.ok(), one.error().message);
        big->tracks.push_back((*one)->tracks[0]);
    }
    CutsceneModel model;
    model.take({big, Json::object(), ""});
    CHECK(model.track_count() == 2500);  // 500 groups of four
    std::size_t clips = 0;
    for (std::size_t r = 0; r < model.track_count(); ++r) clips += model.clip_count(r);
    CHECK(clips == 20000);
    Keys all;
    for (std::size_t r = 0; r < model.track_count(); ++r)
        for (std::size_t k = 0; k < model.clip_count(r); ++k) all.push_back(model.clip(r, k).key);
    model.selection.keys = toolui::KeySet::Set(all.begin(), all.end());
    model.selection_changed();
    CHECK(model.selection.size() == 20000);
    model.set_folded("n0", true);
    CHECK(model.track_count() == 2496);
    CHECK(model.clip_count(0) == 40);
}

TEST_CASE("cutscene model: a file that did not change is not read a second time") {
    const std::filesystem::path dir = fa::fs::make_temp_dir("fa_cutscene_again").value();
    const std::string path = fa::fs::path_to_utf8(dir / "a.timeline.json");
    REQUIRE(fa::fs::write_text(path, R"({"format":"factoria.timeline/1","duration":4,"tracks":[]})").ok());
    CutsceneModel model;
    model.path = path;
    REQUIRE(model.take(fa::editor::read_cutscene(path)));
    fa::editor::CutsceneFile again = fa::editor::read_cutscene(path, model.shared());
    CHECK(again.unchanged);
    CHECK(again.raw.is_null());
    CHECK_FALSE(model.take(std::move(again)));
    CHECK(model.raw().is_object());
    REQUIRE(fa::fs::write_text(path, R"({"format":"factoria.timeline/1","duration":5.5,"tracks":[]})").ok());
    fa::editor::CutsceneFile other = fa::editor::read_cutscene(path, model.shared());
    CHECK_FALSE(other.unchanged);
    CHECK(model.take(std::move(other)));
    CHECK(model.duration() == 5.5);
    std::error_code ec;
    std::filesystem::remove_all(dir, ec);
}
