// The 2D rig templates, the rig2d.templates and anim2d.generators catalogs and the Rig2D reader (M106 P0). The part builder,
// rig2d.create, rig2d.split and the clip generators have their own tests where they land.
#include <doctest.h>

#include <cmath>
#include <map>
#include <set>

#include "asset_test_helpers.h"
#include "rig2d_internal.h"
#include "anim2d_internal.h"

using namespace fa;
using namespace fa::testing;
using namespace fa::assets_detail;

namespace {

// A prefab of the template at height 10 world units: bones nested as the template says, IK2D on the template's chains, targets
// as children of the root.
Json prefab_of(const Rig2DTemplate& t, bool withIk = true) {
    const double H = 10.0, W = t.aspect * H;
    auto wx = [&](const Rig2DBoneDef& b) { return (b.x - 0.5) * W; };
    auto wy = [&](const Rig2DBoneDef& b) { return (1.0 - b.y) * H; };
    std::map<std::string, Json> nodes;
    for (const Rig2DBoneDef& b : t.bones) {
        double px = 0, py = 0, pa = 0;
        if (!b.parent.empty()) {
            const Rig2DBoneDef& p = *t.find(b.parent);
            px = wx(p);
            py = wy(p);
            pa = p.angle;
        }
        const double rad = pa * 3.14159265358979 / 180.0;
        const double dx = wx(b) - px, dy = wy(b) - py;
        const double lx = std::cos(rad) * dx + std::sin(rad) * dy, ly = -std::sin(rad) * dx + std::cos(rad) * dy;
        Json comps = Json::object(
            {{"Transform",
              Json::object({{"position", Json::array({lx, ly, 0})}, {"rotation", Json::array({0, 0, b.angle - pa})}})},
             {"Bone2D", Json::object({{"length", b.length * H}, {"minAngle", b.minAngle}, {"maxAngle", b.maxAngle}})}});
        if (withIk)
            for (const Rig2DIkDef& d : t.ik)
                if (d.bone == b.name && d.byDefault)
                    comps["IK2D"] =
                        Json::object({{"target", d.target}, {"bend", d.bendNegative ? "negative" : "positive"}});
        nodes[b.name] = Json::object({{"name", b.name}, {"components", comps}});
    }
    Json kids = Json::array();
    std::function<Json(const std::string&)> build = [&](const std::string& name) {
        Json n = nodes[name];
        Json c = Json::array();
        for (const Rig2DBoneDef& b : t.bones)
            if (b.parent == name) c.push_back(build(b.name));
        if (!c.empty()) n["children"] = c;
        return n;
    };
    Json root = Json::object(
        {{"name", "hero"},
         {"components", Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})}})}});
    for (const Rig2DBoneDef& b : t.bones)
        if (b.parent.empty()) kids.push_back(build(b.name));
    if (withIk)
        for (const Rig2DIkDef& d : t.ik)
            if (d.byDefault) {
                const Rig2DBoneDef& tip = *t.find(d.bone);
                kids.push_back(Json::object(
                    {{"name", d.target},
                     {"components",
                      Json::object({{"Transform", Json::object({{"position", Json::array({wx(tip), 0, 0})}})}})}}));
            }
    root["children"] = kids;
    return Json::object({{"format", "factoria.prefab/1"}, {"entity", root}});
}

}  // namespace

TEST_CASE("rig2d templates: each is one tree with unique names, real parents and words that do not collide") {
    const auto& all = rig2d_templates();
    CHECK(rig2d_template_ids() ==
          std::vector<std::string>{"humanoid_side", "humanoid_front", "quadruped", "bird", "chain"});
    for (const Rig2DTemplate& t : all) {
        CAPTURE(t.id);
        CHECK(find_rig2d_template(t.id) == &t);
        std::set<std::string> names;
        int roots = 0;
        std::map<std::string, std::string> wordOwner;  // word -> role
        for (const Rig2DBoneDef& b : t.bones) {
            CAPTURE(b.name);
            CHECK(names.insert(b.name).second);
            if (b.parent.empty()) {
                ++roots;
            } else {
                CHECK(names.count(b.parent) == 1);  // parents come first
            }
            CHECK_FALSE(b.words.empty());
            CHECK(b.minAngle <= b.maxAngle);
            CHECK(b.length > 0);
            for (const std::string& w : b.words) {
                auto [it, fresh] = wordOwner.emplace(w, b.role);
                CHECK_MESSAGE((fresh || it->second == b.role),
                              "word '" << w << "' means " << it->second << " and " << b.role);
            }
        }
        CHECK(roots == 1);
        for (const Rig2DIkDef& d : t.ik) {
            CHECK(t.find(d.bone) != nullptr);
            CHECK(names.count(d.target) == 0);
        }
    }
    CHECK(find_rig2d_template("humanoid") == nullptr);
}

TEST_CASE("rig2d templates: the right side mirrors the left in the front view and copies it in a side view") {
    const Rig2DTemplate& front = *find_rig2d_template("humanoid_front");
    const Rig2DTemplate& side = *find_rig2d_template("humanoid_side");
    CHECK(front.find("arm_upper_l")->x == doctest::Approx(1.0 - front.find("arm_upper_r")->x));
    CHECK(front.find("arm_lower_r")->minAngle == -front.find("arm_lower_l")->maxAngle);
    CHECK(side.find("arm_upper_l")->x == side.find("arm_upper_r")->x);
    CHECK(side.find("leg_upper_r")->parent == "hips");
    CHECK(side.find("arm_upper_r")->side == Rig2DSide::Right);
    CHECK(side.find("arm_upper_r")->role == "arm_upper");
}

TEST_CASE("rig2d templates: detect_rig2d_template finds each template from its own bone names") {
    for (const Rig2DTemplate& t : rig2d_templates()) {
        CAPTURE(t.id);
        std::vector<std::string> names;
        for (const Rig2DBoneDef& b : t.bones) names.push_back(b.name);
        auto d = detect_rig2d_template(names);
        REQUIRE(d.has_value());
        // the two humanoids share their names: the side one wins the tie, read_rig2d looks at the pose
        CHECK(*d == (t.id == "humanoid_front" ? "humanoid_side" : t.id));
    }
    CHECK_FALSE(detect_rig2d_template({}).has_value());
    CHECK_FALSE(detect_rig2d_template({"banana", "apple", "head"}).has_value());
    CHECK(detect_rig2d_template({"chain_1", "chain_2", "chain_3", "extra"}) == std::optional<std::string>("chain"));
    CHECK(detect_rig2d_template({"hips", "spine", "chest", "head", "tail_1", "tail_2", "tail_3", "ear_l", "ear_r"}) ==
          std::optional<std::string>("quadruped"));
}

TEST_CASE("rig2d templates: match_part_to_bone reads layer-like names") {
    const Rig2DTemplate& h = *find_rig2d_template("humanoid_front");
    auto bone = [&](const char* name) -> std::string {
        const Rig2DBoneDef* b = match_part_to_bone(h, name);
        return b ? b->name : "";
    };
    CHECK(bone("Upper Arm L") == "arm_upper_l");
    CHECK(bone("upperarm_r") == "arm_upper_r");
    CHECK(bone("forearmL") == "arm_lower_l");
    CHECK(bone("Left Hand") == "hand_l");
    CHECK(bone("leg_lower.R") == "leg_lower_r");
    CHECK(bone("Thigh-L") == "leg_upper_l");
    CHECK(bone("Head") == "head");
    CHECK(bone("hair back") == "hair_1");
    CHECK(bone("Torso") == "chest");
    CHECK(bone("arm") == "");  // a front view has two arms: which one?
    CHECK(bone("zzz") == "");
    const Rig2DTemplate& s = *find_rig2d_template("humanoid_side");
    const Rig2DBoneDef* near = match_part_to_bone(s, "Arm");  // a side view: the near limb
    REQUIRE(near != nullptr);
    CHECK(near->name == "arm_upper_l");
    CHECK(match_part_to_bone(s, "Arm R")->name == "arm_upper_r");
    const Rig2DTemplate& q = *find_rig2d_template("quadruped");
    CHECK(match_part_to_bone(q, "Front Leg Lower")->name == "arm_lower_l");
    CHECK(match_part_to_bone(q, "hind_leg_lower_r")->name == "leg_lower_r");
    CHECK(match_part_to_bone(q, "Tail 2")->name == "tail_2");
    CHECK(match_part_to_bone(q, "tail")->name == "tail_1");
}

TEST_CASE("rig2d.templates and anim2d.generators are read-only catalogs that teach on a mistake") {
    AssetsProject p;
    const Json all = p.ok("rig2d.templates", Json::object());
    CHECK(all["templates"].size() == 5);
    CHECK(all["templates"][0]["id"] == "humanoid_side");
    const Json one = p.ok("rig2d.templates", {{"template", "quadruped"}});
    CHECK(one["template"]["id"] == "quadruped");
    bool sawTail = false;
    for (const Json& b : one["template"]["bones"])
        if (b["name"] == "tail_1") {
            sawTail = true;
            CHECK(b["spring"] == true);
            CHECK(b["partWords"].size() >= 2);
        }
    CHECK(sawTail);
    CHECK(one["template"]["ik"].size() == 4);
    const CommandResult bad = p.call("rig2d.templates", {{"template", "humanoid"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("humanoid_side") != std::string::npos);

    const Json gen = p.ok("anim2d.generators", Json::object());
    std::set<std::string> kinds;
    for (const Json& g : gen["generators"]) {
        kinds.insert(g["kind"].get<std::string>());
        CHECK_FALSE(g["doc"].get<std::string>().empty());
        CHECK(g["params"].size() >= 1);
    }
    CHECK(kinds == std::set<std::string>{"idle", "breath", "blink", "walk", "run", "jump", "attack", "hit", "death"});
    CHECK_FALSE(p.call("anim2d.generators", {{"kind", "walk"}}).ok);

    for (const char* cmd : {"rig2d.templates", "rig2d.create", "rig2d.split", "anim2d.generators", "anim2d.generate"}) {
        REQUIRE(p.registry.has(cmd));
        CHECK_FALSE(p.registry.info(cmd)->description.empty());
        CHECK(p.registry.info(cmd)->capabilitiesDeclared);
    }
    for (const char* cmd : {"rig2d.create", "rig2d.split", "anim2d.generate"}) {
        const CommandResult r = p.call(cmd, Json::object());
        CHECK_FALSE(r.ok);
    }
}

TEST_CASE("anim2d scaffold: params are checked against the kind's docs and make_clip2d writes rounded, stable bytes") {
    const Anim2DKind* walk = find_anim2d_kind("walk");
    REQUIRE(walk != nullptr);
    auto ok = resolve_anim2d_params(*walk, Json::object({{"duration", 0.123456789}}));
    REQUIRE(ok.ok());
    CHECK((*ok)["duration"].get<double>() == doctest::Approx(0.1234568));
    auto unknown = resolve_anim2d_params(*walk, Json::object({{"duraton", 1}}));
    REQUIRE_FALSE(unknown.ok());
    CHECK(unknown.error().message.find("/params/duraton") != std::string::npos);
    CHECK(unknown.error().hint.find("duration") != std::string::npos);
    CHECK_FALSE(resolve_anim2d_params(*walk, Json::object({{"duration", 100000}})).ok());
    CHECK_FALSE(resolve_anim2d_params(*walk, Json::object({{"duration", "fast"}})).ok());

    Anim2DTrack t;
    t.path = "hips/spine";
    t.component = "Transform";
    t.field = "rotation.z";
    t.keys = {{0, 1.0 / 3.0, ""}, {0.55555555, 2, "quadOut"}};
    const Json clip = make_clip2d(0.8000001, true, {t}, Json::object({{"kind", "walk"}}));
    CHECK(clip["format"] == "factoria.anim/1");
    CHECK(clip["duration"].get<double>() == 0.8);
    CHECK(clip["tracks"][0]["keys"][0]["value"].get<double>() == 0.3333);
    CHECK(clip["tracks"][0]["keys"][1]["t"].get<double>() == 0.5556);
    CHECK_FALSE(clip["tracks"][0]["keys"][0].contains("interp"));
    CHECK(clip["tracks"][0]["keys"][1]["interp"] == "quadOut");
    CHECK(clip["generated"]["kind"] == "walk");
    CHECK(clip.dump() == make_clip2d(0.8000001, true, {t}, Json::object({{"kind", "walk"}})).dump());

    const Rig2DTemplate& tmpl = *find_rig2d_template("humanoid_side");
    Rig2D rig;
    const auto made = generate_anim2d("walk", rig, tmpl, Json::object());
    REQUIRE_FALSE(made.ok());
    CHECK(made.error().message.find("not generated yet") != std::string::npos);
    const auto missing = generate_anim2d("wak", rig, tmpl, Json::object());
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().hint.find("walk") != std::string::npos);
}

TEST_CASE("read_rig2d reads bones, IK chains and the template from a prefab, and says what is missing") {
    AssetsProject p;
    for (const char* id : {"humanoid_side", "humanoid_front", "quadruped", "bird", "chain"}) {
        CAPTURE(id);
        const Rig2DTemplate& t = *find_rig2d_template(id);
        write_all(p.file(std::string("prefabs/") + id + ".prefab.json"), prefab_of(t).dump(2));
        auto rig = read_rig2d(p.dir, std::string("prefabs/") + id + ".prefab.json", std::nullopt);
        REQUIRE_MESSAGE(rig.ok(), rig.error().message);
        CHECK(rig->templateId == id);  // the front humanoid by where its shoulders are
        CHECK(rig->templateDetected);
        CHECK(rig->bones.size() == t.bones.size());
        CHECK(rig->rootName == "hero");
        CHECK(rig->height() > 3.0);  // the figure box is an estimate: a quadruped or a bird is lower than it is wide
        CHECK(rig->height() < 11.0);
        std::size_t ik = 0;
        for (const Rig2DIkDef& d : t.ik) ik += d.byDefault ? 1 : 0;
        CHECK(rig->ik.size() == ik);
        // world rest positions follow the template
        const Rig2DBoneDef& last = t.bones.back();
        const int i = rig->find_bone(last.name);
        REQUIRE(i >= 0);
        CHECK(rig->bones[std::size_t(i)].worldY == doctest::Approx((1.0 - last.y) * 10.0).epsilon(0.01));
        CHECK(rig->bones[std::size_t(i)].length == doctest::Approx(last.length * 10.0));
        CHECK(rig->bones[std::size_t(i)].role == last.role);
    }
    auto side = read_rig2d(p.dir, "prefabs/humanoid_side.prefab.json", std::string("humanoid_side"));
    REQUIRE(side.ok());
    CHECK_FALSE(side->templateDetected);
    const int leg = side->find_bone("leg_lower_l");
    REQUIRE(leg >= 0);
    CHECK(side->bones[std::size_t(leg)].path == "hips/leg_upper_l/leg_lower_l");
    CHECK(side->bones[std::size_t(leg)].parent == "leg_upper_l");
    const Rig2DIkChain* chain = side->find_ik("leg_lower_l");
    REQUIRE(chain != nullptr);
    CHECK(chain->target == "ik_foot_l");
    CHECK(chain->targetPath == "ik_foot_l");
    CHECK(chain->bendNegative);
    CHECK(chain->kind == "foot");

    // a rig that lacks a bone its template needs
    Json broken = prefab_of(*find_rig2d_template("humanoid_side"), false);
    std::function<void(Json&)> rename = [&](Json& n) {
        if (n.value("name", "") == "head") n["name"] = "heed";
        if (n.contains("children"))
            for (Json& c : n["children"]) rename(c);
    };
    rename(broken["entity"]);
    write_all(p.file("prefabs/broken.prefab.json"), broken.dump(2));
    auto missing = read_rig2d(p.dir, "prefabs/broken.prefab.json", std::string("humanoid_side"));
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("'head'") == std::string::npos);
    CHECK(missing.error().message.find("head") != std::string::npos);
    CHECK(missing.error().hint.find("heed") != std::string::npos);  // did you mean

    // errors: no file, no template, an IK target that is not there
    CHECK_FALSE(read_rig2d(p.dir, "prefabs/none.prefab.json", std::nullopt).ok());
    CHECK_FALSE(read_rig2d(p.dir, "../outside.prefab.json", std::nullopt).ok());
    auto wrong = read_rig2d(p.dir, "prefabs/bird.prefab.json", std::string("birb"));
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().hint.find("bird") != std::string::npos);
    write_all(
        p.file("prefabs/odd.prefab.json"),
        Json::object(
            {{"format", "factoria.prefab/1"},
             {"entity",
              Json::object(
                  {{"name", "x"},
                   {"children",
                    Json::array(
                        {Json::object({{"name", "banana"},
                                       {"components", Json::object({{"Bone2D", Json::object({{"length", 1}})}})}}),
                         Json::object(
                             {{"name", "apple"},
                              {"components", Json::object({{"Bone2D", Json::object({{"length", 1}})}})}})})}})}})
            .dump());
    auto odd = read_rig2d(p.dir, "prefabs/odd.prefab.json", std::nullopt);
    REQUIRE_FALSE(odd.ok());
    CHECK(odd.error().message.find("match no 2D rig template") != std::string::npos);
    Json noTarget = prefab_of(*find_rig2d_template("humanoid_side"));
    Json& kids = noTarget["entity"]["children"];
    kids.erase(kids.size() - 1);  // the last target entity
    kids.erase(kids.size() - 1);
    write_all(p.file("prefabs/notarget.prefab.json"), noTarget.dump(2));
    auto nt = read_rig2d(p.dir, "prefabs/notarget.prefab.json", std::nullopt);
    REQUIRE_FALSE(nt.ok());
    CHECK(nt.error().message.find("ik_foot") != std::string::npos);
}
