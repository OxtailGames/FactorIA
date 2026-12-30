// World snapshots (fa/scene/world_snapshot.h): capture, restore and the full state hash. The first tests read the headers
// so that a component or a World member added later cannot be left out without somebody deciding it; the others run the
// scene systems, go back and run them again.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <string>
#include <vector>

#include "../../audio/tests/alloc_counter.h"
#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/components.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/dialogue_runner.h"
#include "fa/scene/feel.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/particles.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/spline.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/terrain.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/timeline.h"
#include "fa/scene/vfx.h"
#include "fa/scene/video.h"
#include "fa/scene/voxel_volume.h"
#include "fa/scene/water.h"
#include "fa/scene/weather.h"
#include "fa/scene/world.h"
#include "fa/scene/world_snapshot.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// ------------------------------------------------------------------------------------------- reading headers --
// Enough of a C++ reader for the engine's own headers: the data members of a struct or class, by name.

std::string read_source(const std::filesystem::path& file) {
    auto text = fs::read_text(file.generic_string());
    REQUIRE_MESSAGE(text.ok(), file.generic_string());
    const std::string& in = *text;
    std::string out;
    out.reserve(in.size());
    for (std::size_t i = 0; i < in.size(); ++i) {
        if (in.compare(i, 2, "//") == 0) {
            while (i < in.size() && in[i] != '\n') ++i;
            out += '\n';
        } else if (in.compare(i, 2, "/*") == 0) {
            const std::size_t end = in.find("*/", i + 2);
            i = end == std::string::npos ? in.size() : end + 1;
        } else if (in[i] == '"' ||
                   (in[i] == '\'' && (i == 0 || !std::isalnum(static_cast<unsigned char>(in[i - 1]))))) {
            const char quote = in[i];
            for (++i; i < in.size() && in[i] != quote; ++i)
                if (in[i] == '\\') ++i;
            out += "\"\"";
        } else if (in[i] == '#' && (i == 0 || in[i - 1] == '\n')) {
            while (i < in.size() && (in[i] != '\n' || in[i - 1] == '\\' || (in[i - 1] == '\r' && in[i - 2] == '\\')))
                ++i;
            out += '\n';
        } else {
            out += in[i];
        }
    }
    return out;
}

bool name_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; }

// The position of the '}' that closes the '{' at `open`.
std::size_t closing_brace(const std::string& s, std::size_t open) {
    int depth = 0;
    for (std::size_t i = open; i < s.size(); ++i) {
        if (s[i] == '{') ++depth;
        if (s[i] == '}' && --depth == 0) return i;
    }
    return s.size();
}

struct ClassText {
    std::string body;
    std::vector<std::string> bases;
    bool found = false;
};

// The definition of `struct name` / `class name` in `source` (a forward declaration is not one).
ClassText find_class(const std::string& source, const std::string& name) {
    for (std::size_t at = source.find(name); at != std::string::npos; at = source.find(name, at + 1)) {
        const std::size_t after = at + name.size();
        if (after >= source.size() || name_char(source[after])) continue;
        std::size_t before = at;
        while (before > 0 && std::isspace(static_cast<unsigned char>(source[before - 1]))) --before;
        const std::string lead = source.substr(before >= 6 ? before - 6 : 0, before >= 6 ? 6 : before);
        if (!lead.ends_with("struct") && !lead.ends_with("class")) continue;
        const std::size_t open = source.find_first_of("{;()", after);
        if (open == std::string::npos || source[open] != '{') continue;
        ClassText c;
        c.found = true;
        c.body = source.substr(open + 1, closing_brace(source, open) - open - 1);
        const std::string head = source.substr(after, open - after);
        if (const std::size_t colon = head.find(':'); colon != std::string::npos) {
            std::string word;
            for (const char ch : head.substr(colon + 1) + ",") {
                if (name_char(ch)) {
                    word += ch;
                    continue;
                }
                if (!word.empty() && word != "public" && word != "private" && word != "protected" && word != "final" &&
                    word != "fa")
                    c.bases.push_back(word);
                word.clear();
            }
        }
        return c;
    }
    return {};
}

std::string without_templates(std::string s) {
    for (std::size_t close = s.find('>'); close != std::string::npos; close = s.find('>')) {
        const std::size_t open = s.rfind('<', close);
        if (open == std::string::npos) break;
        s.erase(open, close - open + 1);
    }
    return s;
}

std::string trimmed(const std::string& s) {
    const std::size_t a = s.find_first_not_of(" \t\r\n"), b = s.find_last_not_of(" \t\r\n");
    return a == std::string::npos ? std::string() : s.substr(a, b - a + 1);
}

// The member a declarator names ("std::array<int, 2> a[3] = {}" -> "a"); "" when it declares none.
std::string declared_name(std::string d) {
    d = without_templates(d);
    for (std::size_t i = 0; i < d.size(); ++i)
        if (d[i] == '=') {
            d.resize(i);
            break;
        }
    for (std::size_t open = d.find('['); open != std::string::npos; open = d.find('[')) {
        const std::size_t close = d.find(']', open);
        d.erase(open, close == std::string::npos ? std::string::npos : close - open + 1);
    }
    for (std::size_t open = d.find('{'); open != std::string::npos; open = d.find('{'))
        d.erase(open, closing_brace(d, open) - open + 1);
    d = trimmed(d);
    std::size_t start = d.size();
    while (start > 0 && name_char(d[start - 1])) --start;
    return d.substr(start);
}

std::vector<std::string> data_members(const std::string& body) {
    std::vector<std::string> statements;
    std::string current;
    for (std::size_t i = 0; i < body.size(); ++i) {
        const char c = body[i];
        if (c == '{') {
            const std::size_t end = closing_brace(body, i);
            const std::string head = without_templates(current);
            if (head.substr(0, head.find('=')).find('(') != std::string::npos) {  // a function body
                current.clear();
                i = end;
                const std::size_t next = body.find_first_not_of(" \t\r\n", i + 1);
                if (next != std::string::npos && body[next] == ';') i = next;
                continue;
            }
            current += "{}";
            i = end;
        } else if (c == ';') {
            statements.push_back(current);
            current.clear();
        } else {
            current += c;
        }
    }
    std::vector<std::string> members;
    for (std::string s : statements) {
        s = trimmed(s);
        for (const char* access : {"public", "private", "protected"})
            if (s.starts_with(access)) {
                const std::size_t colon = s.find(':', std::string(access).size());
                if (colon != std::string::npos) s = trimmed(s.substr(colon + 1));
            }
        const auto starts = [&](std::string_view word) {
            return s.starts_with(word) && (s.size() == word.size() || !name_char(s[word.size()]));
        };
        if (starts("static") || starts("using") || starts("friend") || starts("typedef") || starts("template") ||
            starts("constexpr") || starts("enum") || starts("[[noreturn]]"))
            continue;
        if (starts("struct") || starts("class")) {  // a nested type, maybe with a member of it after its body
            const std::size_t braces = s.find("{}");
            if (braces == std::string::npos) continue;
            s = trimmed(s.substr(braces + 2));
            if (s.empty()) continue;
            s = "Nested " + s;
        }
        std::string part;
        int depth = 0;
        bool function = false;
        for (const char c : s + ",") {
            if (c == '<' || c == '(' || c == '{' || c == '[') ++depth;
            if (c == '>' || c == ')' || c == '}' || c == ']') --depth;
            if (c != ',' || depth != 0) {
                part += c;
                continue;
            }
            const std::string flat = without_templates(part);
            if (flat.substr(0, flat.find('=')).find('(') != std::string::npos ||
                part.find("operator") != std::string::npos)
                function = true;
            if (!function)
                if (const std::string n = declared_name(part); !n.empty()) members.push_back(n);
            part.clear();
        }
    }
    return members;
}

std::string scene_headers() {
    std::vector<std::filesystem::path> files;
    for (const auto& f :
         std::filesystem::directory_iterator(std::filesystem::path(FA_REPO_ROOT) / "engine/scene/include/fa/scene"))
        if (f.path().extension() == ".h") files.push_back(f.path());
    std::sort(files.begin(), files.end());
    std::string all;
    for (const auto& f : files) all += read_source(f);
    return all;
}

void all_members(const std::string& source, const std::string& name, std::vector<std::string>& out) {
    const ClassText c = find_class(source, name);
    for (const std::string& base : c.bases) all_members(source, base, out);
    if (c.found)
        for (std::string& m : data_members(c.body)) out.push_back(std::move(m));
}

// The struct a registration `add<Struct>("name", ...)` of the module's sources names a component with (most are the same;
// "Terrain" is Terrain3D).
std::map<std::string, std::string> registered_structs() {
    std::map<std::string, std::string> structs;
    for (const auto& f :
         std::filesystem::directory_iterator(std::filesystem::path(FA_REPO_ROOT) / "engine/scene/src")) {
        if (f.path().extension() != ".cpp") continue;
        const auto text = fs::read_text(f.path().generic_string());
        REQUIRE(text.ok());
        for (std::size_t at = text->find(".add<"); at != std::string::npos; at = text->find(".add<", at + 1)) {
            const std::size_t close = text->find(">(", at);
            if (close == std::string::npos) continue;
            const std::size_t quote = text->find_first_not_of(" \r\n", close + 2);
            if (quote == std::string::npos || (*text)[quote] != '"') continue;
            const std::size_t end = text->find('"', quote + 1);
            structs[text->substr(quote + 1, end - quote - 1)] = text->substr(at + 5, close - at - 5);
        }
    }
    return structs;
}

}  // namespace

TEST_CASE("snapshot: every member of a component is reflected or registered for snapshots") {
    ensure_builtin_components();
    const std::string source = scene_headers();
    const std::map<std::string, std::string> structs = registered_structs();
    int checked = 0;
    for (const TypeInfo* type : TypeRegistry::global().all()) {
        if (type->category == "Test") continue;  // other test files of this binary register their own
        const auto named = structs.find(type->name);
        const std::string name = named == structs.end() ? type->name : named->second;
        std::vector<std::string> members;
        all_members(source, name, members);
        const bool declared = find_class(source, name).found;
        CHECK_MESSAGE(declared, "component ", type->name, ": no `struct ", name,
                      "` in engine/scene/include, so its members cannot be checked");
        const std::vector<std::string> registered = snapshot_members(type->name);
        for (const std::string& m : members) {
            const bool reflected =
                std::any_of(type->fields.begin(), type->fields.end(), [&](const FieldInfo& f) { return f.name == m; });
            const bool listed = std::find(registered.begin(), registered.end(), m) != registered.end();
            CHECK_MESSAGE(
                (reflected || listed), "component ", type->name, " has a member `", m,
                "` that a World snapshot would lose: add Registration<", name, ">(s, \"", type->name, "\").member<&",
                name, "::", m, ">(\"", m,
                "\") (or .reset<> / .keep<>) to register_states() in engine/scene/src/snapshot_components.cpp");
            ++checked;
        }
    }
    CHECK(checked > 500);  // the reader found the structs
}

TEST_CASE("snapshot: the member reader sees the members of a struct") {
    const ClassText c = find_class(
        "struct B { int base = 0; }; struct X; struct X : public B { enum E { A }; std::array<int, (2 + 1)> a[2] = "
        "{};\n"
        "  std::shared_ptr<int> p, q; void f(int x) { int local; } static int s; bool operator==(const X&) const;\n"
        "  struct N { int inner; } nested; float g{1.0f}; };",
        "X");
    REQUIRE(c.found);
    CHECK(c.bases == std::vector<std::string>{"B"});
    CHECK(data_members(c.body) == std::vector<std::string>{"a", "p", "q", "nested", "g"});
}

// A new member of World (or of its Impl) is state a snapshot may have to copy: whoever adds one says which here, after
// adding it to Access<World> (src/snapshot_world.h, src/world.cpp) or to the stores of src/world_snapshot.cpp.
TEST_CASE("snapshot: every member of World is one a snapshot knows about") {
    const std::filesystem::path root = std::filesystem::path(FA_REPO_ROOT) / "engine/scene";
    const std::vector<std::string> world = {
        // copied
        "impl_", "settings_", "events_", "rng_", "feel_", "interp_", "boneTargets_", "frame_", "time_", "scenePath_",
        "sceneGeneration_", "vfxLive_", "meshes_", "particles_", "puppets2d_", "weather_", "waterRipples_",
        "characterAppearances_", "terrain_", "tooltip_", "origin_", "rebaseCount_",
        // cut back to the past, not copied
        "groundFx_",
        // the machine's or the watcher's, not the simulation's
        "importLimits_", "importLimitsGeneration_", "displacementTriangles_", "terrainReliefTriangles_",
        "exportedGame_", "safeInsets_", "uiScale_", "tooltipSettings_", "warnedSpriteClips_", "rtl_", "uiMirrorRtl_",
        "language_", "originObservers_", "nextOriginObserver_", "lifetime_", "netPeer_",
        // of the picture only: a headset's frame sets it again before anything is drawn (World::set_drawn_pose)
        "drawnPoses_",
        // the reliefs a job is making for the pointer and the probes of a game being played: they follow the scene
        // on their own (mesh_relief.cpp)
        "reliefs_"};
    const std::vector<std::string> impl = {// copied
                                           "slots", "freeIndices", "aliveCount", "pools", "ids", "autoId", "pending",
                                           "layoutOffsets", "motionPoses", "boneFrames", "boneDependents",
                                           // caches and their locks
                                           "revClock", "listClock", "hstate", "hworld", "hlock", "hchain", "hversion",
                                           "infoPool", "transformPool",
                                           // whoever watches the World
                                           "observers", "removalObservers", "nextObserver", "flushing",
                                           // set only while World::unedited runs, never when a snapshot is taken
                                           "unedited",
                                           // how new entities take slots, set by a rollback or lockstep match
                                           "slotFloor", "slotFloorFresh"};
    const auto check = [](const std::vector<std::string>& found, const std::vector<std::string>& known,
                          const char* of) {
        REQUIRE(found.size() > 10);
        for (const std::string& m : found)
            CHECK_MESSAGE(std::find(known.begin(), known.end(), m) != known.end(), of, "::", m,
                          " is new: copy it in a World snapshot (or say why not) and add it to this test");
    };
    check(data_members(find_class(read_source(root / "include/fa/scene/world.h"), "World").body), world, "World");
    check(data_members(find_class(read_source(root / "src/world.cpp"), "World::Impl").body), impl, "World::Impl");
}

namespace {

constexpr float kDt = 1.0f / 60.0f;

const char* kTalk = R"(@start hello
@speakers elder
@var count = 0

== hello
elder: One. #id:a00001
elder: Two. #id:a00002
elder: Three. #id:a00003
* Again #id:c00001
    set $count += 1
    -> hello
* Stop #id:c00002
)";

// A project folder with the two-bone rig, two clips, an effect and a timeline, as the project root while it lives.
struct Project {
    std::filesystem::path dir, old;
    Project() {
        ensure_builtin_components();
        old = fs::project_root();
        dir = fs::make_temp_dir("fa_snapshot").value();
        fs::set_project_root(dir);
        clear_anim3d_cache();
        clear_anim_graph_cache();
        clear_vfx_cache();
        clear_timeline_cache();
        std::error_code ec;
        std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) /
                                       "engine/render/tests/data/skinned_two_bone.gltf",
                                   dir / "rig.gltf", ec);
        REQUIRE_FALSE(ec);
        write("base.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[
            {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":0.5,"value":[0,0,60]},
                                                       {"t":1,"value":[0,0,0]}]}],
            "events":[{"t":0.25,"name":"base.quarter"}]})");
        write("aim.anim.json", R"({"format":"factoria.anim3d/1","duration":0.7,"loop":true,"tracks":[
            {"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":0.35,"value":[0,40,0]},
                                                        {"t":0.7,"value":[0,0,0]}]}]})");
        write("hit.vfx.json", R"({"format":"factoria.vfx/1","doc":"A hit","parts":[
            {"type":"emitter","name":"sparks","emitter":{"burst":12,"lifetime":0.3,"speed":90,"maxParticles":40}},
            {"type":"light","name":"flash","duration":0.4,"offset":[0,4],"light":{"intensity":2,"radius":120}}]})");
        write("show.timeline.json", R"({"format":"factoria.timeline/1","duration":4,"tracks":[
            {"kind":"property","name":"move","entity":"mover","component":"Transform","field":"position",
             "keys":[{"t":0,"value":[0,0,0]},{"t":4,"value":[40,0,0]}]},
            {"kind":"event","name":"cues","items":[{"at":0.5,"name":"cue"}]}]})");
    }
    ~Project() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
        clear_vfx_cache();
        clear_timeline_cache();
        clear_anim3d_cache();
    }
    Project(const Project&) = delete;
    Project& operator=(const Project&) = delete;
    static void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }
};

template <class T>
void patch(T& component, const char* type, const std::string& json) {
    auto r = object_patch_from_json(*TypeRegistry::global().find(type), &component, Json::parse(json));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
}

// One World with everything a scene system keeps between steps.
struct Stage {
    Project project;
    World world;
    Entity hero, child, bone0, bone2, puppet, sprite, sky, talk, show, mover, camera, ground, blocks, soft, counter,
        emitter, crowd, cart;
    std::string mesh;
    DialogueHost talkHost;
    VfxHost vfxHost;
    TimelineHost timelineHost;

    Stage() {
        talkHost.load = [](const std::string& path) -> Result<std::shared_ptr<const DialogueDoc>> {
            DialogueParse p = parse_dialogue(kTalk, path);
            if (!p.ok()) return make_error("bad dialogue");
            return std::shared_ptr<const DialogueDoc>(std::make_shared<const DialogueDoc>(std::move(p.doc)));
        };
        talkHost.send_event = [](const std::string&, const Json&, Entity) {};
        vfxHost.play_sound = [](const std::string&, float, float, const std::string&) { return true; };
        vfxHost.call = [](const std::string&, const Json&) { return std::string(); };
        timelineHost.play_sound = [](const std::string&, float, const std::string&) { return true; };

        hero = world.create("hero", "hero");
        world.add<MeshRenderer>(hero).mesh = "rig.gltf";
        patch(world.add<Animator>(hero), "Animator",
              R"({"clips":{"base":"base.anim.json","aim":"aim.anim.json"},"clip":"base",
                  "layers":[{"name":"arms","clip":"aim","weight":0.5,"mask":{"bones":["Tip"]}}]})");
        world.add<SpringBones>(hero).stiffness = 0.3f;
        world.add<IK3D>(hero);
        child = world.create("child", "child");
        world.set_parent(child, hero);
        world.add<BoneAttachment>(child).bone = "Tip";

        bone0 = world.create("b0", "b0");
        world.add<Bone2D>(bone0).length = 20;
        Entity parent = bone0;
        for (int i = 1; i < 3; ++i) {
            bone2 = world.create("b" + std::to_string(i), "b" + std::to_string(i));
            world.add<Bone2D>(bone2).length = 20;
            world.get<Transform>(bone2)->position = {20, 0, 0};
            world.set_parent(bone2, parent);
            parent = bone2;
        }
        world.add<SpringBones2D>(bone0).stiffness = 0.1f;

        puppet = world.create("puppet", "puppet");
        const Entity head = world.create("head", "head");
        world.add<Bone2D>(head).length = 10;
        world.set_parent(head, puppet);
        patch(world.add<Puppet2D>(puppet), "Puppet2D",
              R"({"deformations":[{"param":"breath","bone":"head","at":[{"value":1,"rotation":30}]}]})");

        sprite = world.create("sprite", "sprite");
        world.add<Sprite>(sprite);
        patch(world.add<SpriteAnimator>(sprite), "SpriteAnimator",
              R"({"columns":4,"rows":1,"firstFrame":0,"lastFrame":3,"fps":13,"playing":true})");

        sky = world.create("sky", "sky");
        world.add<Weather>(sky);
        world.add<TimeOfDay>(sky);

        talk = world.create("elder", "elder");
        world.add<DialogueRunner>(talk).file = "talk.dialogue";

        mover = world.create("mover", "mover");
        show = world.create("show", "show");
        patch(world.add<Timeline>(show), "Timeline", R"({"path":"show.timeline.json","autoplay":true,"loop":true})");

        camera = world.create("cam", "cam");
        world.add<Camera>(camera);
        ground = world.create("ground", "ground");
        world.add<Terrain3D>(ground);
        auto heights = std::make_shared<TerrainHeights>();
        heights->samples = 17;
        heights->data.assign(17 * 17, 1000);
        world.terrain().adopt(ground, "", heights);

        blocks = world.create("blocks", "blocks");
        VoxelVolume& voxels = world.add<VoxelVolume>(blocks);
        REQUIRE(voxel_volume_create(voxels, {40, 8, 8}).ok());
        REQUIRE(voxel_volume_box(voxels, {0, 0, 0}, {39, 1, 7}, 1).ok());

        soft = world.create("soft", "soft");
        world.add<SoftBody2D>(soft);
        counter = world.create("counter", "counter");
        world.add<NumberCounter>(counter);
        world.add<UiMeter>(counter);

        emitter = world.create("smoke", "smoke");
        patch(world.add<ParticleEmitter>(emitter), "ParticleEmitter",
              R"({"rate":90,"lifetime":0.5,"speed":40,"maxParticles":100,"spread":180})");

        crowd = world.create("crowd", "crowd");
        world.add<Crowd>(crowd);
        cart = world.create("cart", "cart");
        world.add<SplineFollower>(cart).speed = 3.0f;

        MeshInput triangle;
        triangle.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
        mesh = world.meshes().create(triangle).value();
        world.flush();
    }

    void step() {
        world.events().clear();
        const auto frame = world.frame();
        const float dt = kDt;
        if (frame == 6) REQUIRE(animator_play(world, hero, "aim", 0.2f).ok());
        if (frame == 30) REQUIRE(animator_play(world, hero, "base", 0.3f).ok());
        if (frame == 3) REQUIRE(dialogue_start(world, talk, talkHost).ok());
        if (frame % 9 == 0 && frame > 3) {
            const DialogueRunner& r = *world.get<DialogueRunner>(talk);
            if (r.state == DialogueRunState::Line) REQUIRE(dialogue_advance(world, talk, talkHost).ok());
            if (r.state == DialogueRunState::Choices) REQUIRE(dialogue_choose(world, talk, talkHost, 0).ok());
        }
        if (frame % 17 == 2) {
            VfxPlayOptions at;
            at.position = Vec3{float(world.rng().range(-5.0, 5.0)), 0, 0};
            REQUIRE(vfx_play(world, "hit.vfx.json", at).ok());
        }
        if (frame % 25 == 1) REQUIRE(feel_shake(world, camera, ShakeOptions{}).ok());

        feel_begin_frame(world, dt, false);
        update_animators(world, dt);
        update_puppets2d(world, dt);
        update_spring_bones2d(world, dt);
        update_ik3d(world, dt, {});
        update_bone_constraints(world);
        update_spring_bones(world, dt);
        update_bone_attachments(world);
        update_vfx(world, dt, vfxHost);
        update_sprite_animators(world, dt);
        world.particles().update(world, dt);
        update_timeline(world, dt, timelineHost);
        update_time_of_day(world, dt);
        update_weather(world, dt);
        update_precipitation(world, {1280, 720});
        update_dialogue(world, talkHost);
        feel_fixed_update(world, dt);
        feel_update(world, dt, dt);

        // What physics, the UI and scripts write between steps, from nothing but the World and its own generator.
        std::vector<Entity> spawned;
        world.each<Tint>([&](Entity e, Tint&) { spawned.push_back(e); });
        if (frame % 3 == 0) {
            const Entity e = world.create("spawned");
            world.add<Tint>(e);
            world.get<Transform>(e)->position.x = float(world.rng().range(0.0, 10.0));
            if (!spawned.empty() && frame % 2 == 0) world.set_parent(e, spawned.back());
        }
        if (frame % 5 == 0 && !spawned.empty()) world.destroy(spawned[spawned.size() / 2]);
        if (frame == 20) world.set_active(child, false);
        if (frame == 26) world.set_active(child, true);

        SoftBody2D& body = *world.get<SoftBody2D>(soft);
        if (body.rt.points.empty()) body.rt.points.assign(4, Vec2{0, 0});
        for (Vec2& p : body.rt.points) p.y -= float(world.rng().range(0.0, 1.0));
        NumberCounter& n = *world.get<NumberCounter>(counter);
        n.elapsed += dt;
        n.shown = n.shown + 3;
        world.get<UiMeter>(counter)->shownFill += dt;

        // The systems of crowds and spline followers live above this module: what they keep is written the same way.
        CrowdRuntime& agents = world.get<Crowd>(crowd)->rt;
        if (frame % 7 == 0 && agents.position.size() < 12) {
            agents.position.push_back({float(world.rng().range(-5.0, 5.0)), 0, 0});
            agents.velocity.push_back({});
            agents.alive.push_back(1);
            ++agents.version;
        }
        for (std::size_t i = 0; i < agents.position.size(); ++i) {
            agents.velocity[i].x += float(world.rng().range(-1.0, 1.0));
            agents.position[i].x += agents.velocity[i].x * dt;
        }
        SplineFollower& follower = *world.get<SplineFollower>(cart);
        follower.distance += float(follower.direction) * follower.speed * dt;
        if (follower.distance > 1.0f || follower.distance < 0.0f) follower.direction = -follower.direction;

        auto heights = world.terrain().heights(world, ground);
        REQUIRE(heights);
        if (frame % 11 == 4) {
            const int c = world.rng().range_int(0, 15);
            heights->set(c, 3, std::uint16_t(2000 + c));
            heights->mark_dirty({c, 3, c, 3});
        }
        VoxelVolume& voxels = *world.get<VoxelVolume>(blocks);
        if (frame % 4 == 1)
            REQUIRE(voxel_volume_set(voxels, {world.rng().range_int(0, 39), 3, 2}, std::uint8_t(1 + frame % 3)).ok());
        if (frame % 6 == 2) {
            MeshInput triangle;
            triangle.positions = {0, 0, 0, 1, 0, 0, 0, float(1 + world.rng().range_int(0, 8)), 0};
            REQUIRE(world.meshes().update(mesh, triangle).ok());
        }
        if (frame % 13 == 5) {
            WaterRippleRequest ripple;
            ripple.x = double(frame);
            water_ripple_queue(world).push(ripple);
        }
        world.advance_clock(dt);
        world.flush();
    }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) step();
    }
};

std::string difference(const World& world, const WorldSnapshot& expected) {
    WorldSnapshot now;
    capture(world, now);
    return first_difference(expected, now);
}

}  // namespace

TEST_CASE("snapshot: a restored World runs the same steps again, state for state") {
    Stage s;
    for (const int lead : {1, 24, 33}) {  // before the dialogue, inside a cross fade, later
        INFO("lead ", lead);
        s.run(lead);
        WorldSnapshot snap;
        capture(s.world, snap);
        const std::uint64_t at = world_full_hash(snap);
        CHECK(world_full_hash(s.world) == at);

        std::vector<WorldSnapshot> ahead(40);
        std::uint64_t previous = at;
        for (WorldSnapshot& a : ahead) {
            s.step();
            capture(s.world, a);
            CHECK(world_full_hash(a) != previous);
            previous = world_full_hash(a);
        }

        for (int again = 0; again < 2; ++again) {
            INFO("replay ", again);
            const auto back = restore(snap, s.world);
            REQUIRE(back.ok());
            REQUIRE(difference(s.world, snap) == "");
            CHECK(world_full_hash(s.world) == at);
            for (std::size_t i = 0; i < ahead.size(); ++i) {
                s.step();
                INFO("step ", i);
                REQUIRE(difference(s.world, ahead[i]) == "");
                REQUIRE(world_full_hash(s.world) == world_full_hash(ahead[i]));
            }
        }
        REQUIRE(restore(snap, s.world).ok());
    }
    // The stage did what it is there for.
    CHECK(s.world.get<DialogueRunner>(s.talk)->state != DialogueRunState::Idle);
    CHECK(s.world.get<Animator>(s.hero)->rt.skeleton != nullptr);
    CHECK(s.world.particles().particle_count() > 0);
}

TEST_CASE("snapshot: the full hash sees runtime state, and the first difference names it") {
    Stage s;
    s.run(30);
    WorldSnapshot before;
    capture(s.world, before);
    const std::uint64_t h = world_full_hash(before);
    World& w = s.world;

    const auto changed = [&](const char* expected, const auto& change) {
        REQUIRE(restore(before, w).ok());
        REQUIRE(difference(w, before) == "");
        change();
        const std::string d = difference(w, before);
        INFO("expected ", std::string(expected), ", got: ", d);
        CHECK(d.find(expected) != std::string::npos);
        CHECK(world_full_hash(w) != h);
    };
    changed("Animator.rt.", [&] { w.get<Animator>(s.hero)->rt.pose.translation.at(1).x += 0.5f; });
    changed("SpriteAnimator", [&] { w.get<SpriteAnimator>(s.sprite)->eventStep += 1; });
    changed("NumberCounter.elapsed", [&] { w.get<NumberCounter>(s.counter)->elapsed += 1; });
    changed("Puppet2D.rt", [&] { w.get<Puppet2D>(s.puppet)->rt->sinceBuild += 1; });
    changed("SoftBody2D.rt.points", [&] { w.get<SoftBody2D>(s.soft)->rt.points[0].x += 1; });
    changed("Crowd.rt.velocity", [&] { w.get<Crowd>(s.crowd)->rt.velocity.at(0).z += 1; });
    changed("SplineFollower.direction",
            [&] { w.get<SplineFollower>(s.cart)->direction = -w.get<SplineFollower>(s.cart)->direction; });
    changed("rng", [&] { w.rng().next_u32(); });
    changed("frame", [&] { w.advance_clock(kDt); });
    changed("Transform.position", [&] { w.get<Transform>(s.mover)->position.y += 1; });
    changed("terrain", [&] {
        auto heights = w.terrain().heights(w, s.ground);
        heights->set(0, 0, 7);
        heights->mark_dirty({0, 0, 0, 0});
    });
    changed("VoxelVolume", [&] { REQUIRE(voxel_volume_set(*w.get<VoxelVolume>(s.blocks), {5, 5, 5}, 2).ok()); });
    changed("mesh", [&] { REQUIRE(w.meshes().destroy(s.mesh).ok()); });
    changed("particle", [&] { w.particles().update(w, 0.05f); });
    changed("waterRipples", [&] { water_ripple_queue(w).push(WaterRippleRequest{}); });
    changed("child", [&] { w.set_parent(s.child, s.mover); });
}

TEST_CASE("snapshot: slots, handles and the free list come back as they were") {
    ensure_builtin_components();
    World w;
    const Entity a = w.create("a", "a"), b = w.create("b", "b"), c = w.create("c", "c");
    w.add<Tint>(a);
    w.set_parent(c, a);
    w.destroy_immediate(b);
    WorldSnapshot snap;
    capture(w, snap);
    const Entity next = w.create("next");  // the handle the free list hands out now
    w.destroy_immediate(next);
    REQUIRE(restore(snap, w).ok());

    w.destroy_immediate(a);  // and c with it
    const Entity d = w.create("d", "d");
    w.add<Sprite>(d);
    REQUIRE_FALSE(w.alive(c));
    REQUIRE(restore(snap, w).ok());

    CHECK(w.alive(a));
    CHECK(w.alive(c));
    CHECK_FALSE(w.alive(b));
    CHECK_FALSE(w.alive(d));
    CHECK(w.has<Tint>(a));
    CHECK(w.parent(c) == a);
    CHECK(w.find("a") == a);
    CHECK(w.find("d").is_null());
    CHECK(w.entity_count() == 2);
    CHECK(w.create("next") == next);  // the same calls give the same handles

    REQUIRE(restore(snap, w).ok());
    w.remove<Tint>(a);
    w.add<Sprite>(c);
    REQUIRE(restore(snap, w).ok());
    CHECK(w.has<Tint>(a));
    CHECK_FALSE(w.has<Sprite>(c));
    CHECK(difference(w, snap) == "");
}

TEST_CASE("snapshot: what was unloaded, deleted or cleared since the capture comes back") {
    Stage s;
    s.run(30);
    WorldSnapshot snap;
    capture(s.world, snap);
    std::vector<WorldSnapshot> ahead(10);
    for (WorldSnapshot& a : ahead) {
        s.step();
        capture(s.world, a);
    }
    s.world.clear();  // the scene is gone: its meshes, terrain and particles with it
    clear_anim3d_cache();
    clear_vfx_cache();
    clear_timeline_cache();
    REQUIRE(restore(snap, s.world).ok());
    REQUIRE(difference(s.world, snap) == "");
    for (std::size_t i = 0; i < ahead.size(); ++i) {
        s.step();
        INFO("step ", i);
        REQUIRE(difference(s.world, ahead[i]) == "");
    }
}

TEST_CASE("snapshot: terrain goes back to the version it had, and the next edits take numbers nobody saw") {
    Stage s;
    s.run(1);
    World& w = s.world;
    const auto dig = [&](int c, std::uint16_t raw) {
        auto h = w.terrain().heights(w, s.ground);
        h->set(c, 2, raw);
        h->mark_dirty({c, 2, c, 2});
        return h->version;
    };
    const std::uint64_t first = dig(1, 100);
    const std::uint64_t kept = dig(2, 200);
    WorldSnapshot snap;
    capture(w, snap);
    const auto live = w.terrain().heights(w, s.ground);
    const std::uint64_t id = live->id;
    const std::uint64_t undone = dig(3, 300);
    live->mark_holes_dirty({1, 1, 1, 1});
    const std::uint64_t undoneHoles = live->holesVersion;
    CHECK(undone > kept);

    REQUIRE(restore(snap, w).ok());
    CHECK(w.terrain().heights(w, s.ground) == live);  // the same object: nobody has to look it up again
    CHECK(live->id == id);
    CHECK(live->version == kept);
    CHECK(live->at(3, 2) != 300);
    TerrainRect r;
    CHECK_FALSE(live->dirty_since(undone, r));  // what that reader has is gone
    CHECK_FALSE(live->holes_dirty_since(undoneHoles, r));
    REQUIRE(live->dirty_since(first, r));  // the edits before the capture are still known one by one
    CHECK(r.c0 == 2);
    CHECK(r.c1 == 2);
    REQUIRE(live->dirty_since(kept, r));
    CHECK(r.empty());

    const std::uint64_t other = dig(5, 500);
    CHECK(other > undone);
    CHECK_FALSE(live->dirty_since(undone, r));
    REQUIRE(live->dirty_since(kept, r));
    CHECK(r.c0 == 5);
    CHECK(r.c1 == 5);
    live->mark_holes_dirty({2, 2, 2, 2});
    CHECK(live->holesVersion > undoneHoles);
    REQUIRE(live->holes_dirty_since(0, r));
    CHECK(r.c0 == 2);

    // Back to a later capture and from there to the first one.
    WorldSnapshot later;
    capture(w, later);
    dig(6, 600);
    REQUIRE(restore(later, w).ok());
    CHECK(live->version == other);
    CHECK_FALSE(live->dirty_since(undone, r));  // undone by the restore before the last one
    REQUIRE(live->dirty_since(other, r));
    CHECK(r.empty());
    REQUIRE(restore(snap, w).ok());
    CHECK(live->version == kept);
    CHECK_FALSE(live->dirty_since(other, r));
    CHECK(live->at(5, 2) != 500);

    // Another mask file after a restore takes a number no reader saw, as a brush does.
    w.get<Terrain3D>(s.ground)->holes = "missing_b.png";
    const std::uint64_t undoneMask = w.terrain().heights(w, s.ground)->holesVersion;
    REQUIRE(restore(snap, w).ok());
    w.get<Terrain3D>(s.ground)->holes = "missing_c.png";
    CHECK(w.terrain().heights(w, s.ground)->holesVersion > undoneMask);
    REQUIRE(restore(snap, w).ok());

    // Forgotten and restored: other memory, the same identity.
    w.terrain().clear();
    REQUIRE(restore(snap, w).ok());
    const auto again = w.terrain().heights(w, s.ground);
    CHECK(again->id == id);
    CHECK(again->version == kept);
    CHECK(again->at(2, 2) == 200);
    CHECK(dig(7, 700) > other);
}

TEST_CASE("snapshot: voxel chunks go back to the version they had, and the next ones take numbers nobody saw") {
    Stage s;
    s.run(1);
    World& w = s.world;
    const auto place = [&](int x, std::uint8_t id) {
        VoxelVolume& v = *w.get<VoxelVolume>(s.blocks);
        REQUIRE(voxel_volume_set(v, {x, 3, 2}, id).ok());
        voxel_volume_build_all(v);
        return voxel_volume_chunks(*w.get<VoxelVolume>(s.blocks))[0].version;
    };
    place(1, 1);
    const std::uint32_t kept = place(2, 1);
    const VoxelVolumeInfo at = voxel_volume_info(*w.get<VoxelVolume>(s.blocks));
    WorldSnapshot snap;
    capture(w, snap);
    const std::uint32_t undone = place(3, 1);
    CHECK(undone > kept);
    for (int i = 0; i < 2; ++i) {
        INFO("round ", i);
        if (i == 1) w.destroy_immediate(s.blocks);
        REQUIRE(restore(snap, w).ok());
        const VoxelVolumeInfo now = voxel_volume_info(*w.get<VoxelVolume>(s.blocks));
        CHECK(now.id == at.id);
        CHECK(now.epoch == at.epoch);
        CHECK(voxel_volume_chunks(*w.get<VoxelVolume>(s.blocks))[0].version == kept);
        CHECK(place(4 + i, 2) > undone);
    }
}

TEST_CASE("snapshot: a Video that changed file since the capture opens the one it had") {
    ensure_builtin_components();
    World w;
    const Entity e = w.create("clip", "clip");
    w.add<Video>(e).path = FA_VIDEO_FIXTURE;
    update_videos(w, 0.1f);
    REQUIRE(w.get<Video>(e)->rt.decoder);
    WorldSnapshot snap;
    capture(w, snap);
    const VideoDecoder* first = w.get<Video>(e)->rt.decoder.get();
    update_videos(w, 0.1f);
    REQUIRE(restore(snap, w).ok());
    CHECK(w.get<Video>(e)->rt.decoder.get() == first);  // the same file: the open decoder seeks

    const std::shared_ptr<VideoDecoder> held = w.get<Video>(e)->rt.decoder;
    w.get<Video>(e)->path = FA_REPO_ROOT "/engine/core/tests/data/long_gop.mpg";
    update_videos(w, 0.1f);
    REQUIRE(w.get<Video>(e)->rt.decoder);
    const std::shared_ptr<VideoDecoder> other = w.get<Video>(e)->rt.decoder;
    CHECK(other != held);
    REQUIRE(restore(snap, w).ok());
    update_videos(w, 0.1f);
    REQUIRE(w.get<Video>(e)->rt.decoder);
    CHECK(w.get<Video>(e)->rt.decoder != other);
    CHECK(w.get<Video>(e)->duration == doctest::Approx(1.2f).epsilon(0.05));
}

TEST_CASE("snapshot: restoring needs a snapshot of this World") {
    ensure_builtin_components();
    World w, other;
    WorldSnapshot snap;
    CHECK(snap.empty());
    CHECK_FALSE(restore(snap, w).ok());
    capture(other, snap);
    CHECK_FALSE(snap.empty());
    CHECK_FALSE(restore(snap, w).ok());
    CHECK(restore(snap, other).ok());
}

TEST_CASE("snapshot: a warm capture of a World that did not grow allocates nothing") {
    if (!audio_test::AllocCounter::available) return;
    Stage s;
    s.run(40);
    WorldSnapshot snap;
    capture(s.world, snap);
    capture(s.world, snap);
    {
        audio_test::AllocCounter::Scope scope;
        capture(s.world, snap);
        CHECK(scope.count() == 0);
    }
    const auto ground = s.world.terrain().heights(s.world, s.ground);
    ground->set(4, 4, 1234);
    ground->mark_dirty({4, 4, 4, 4});
    {
        audio_test::AllocCounter::Scope scope;
        capture(s.world, snap);
        CHECK(scope.count() == 0);
    }
}
