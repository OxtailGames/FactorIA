#include <doctest.h>

#include <cmath>
#include <string>
#include <string_view>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/net_codec.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::net;

namespace {

NetField field_of(const std::string& name) {
    ensure_builtin_components();
    const auto fields = resolve_net_fields(Json::array({name}), Json::object());
    REQUIRE(fields.size() == 1);
    return fields[0];
}

}  // namespace

TEST_CASE("net codec: bits and numbers read back, and a reader past its end stays failed") {
    BitWriter w;
    w.bits(5, 3);
    w.flag(true);
    w.varuint(300);
    w.varint(-70000);
    w.f32(1.5f);
    w.f64(-2.25);
    w.str("hola");
    BitReader r(w.data());
    CHECK(r.bits(3) == 5);
    CHECK(r.flag());
    CHECK(r.varuint() == 300);
    CHECK(r.varint() == -70000);
    CHECK(r.f32() == 1.5f);
    CHECK(r.f64() == -2.25);
    CHECK(r.str(16) == "hola");
    CHECK(r.ok());
    r.bits(32);
    CHECK_FALSE(r.ok());
    CHECK(r.bits(1) == 0);
}

TEST_CASE("net codec: text that is not UTF-8 is read as text of the same length") {
    BitWriter w;
    w.str("a\xFF\xC3z");
    w.u8(7);
    BitReader r(w.data());
    CHECK(r.str(16) == "a??z");
    CHECK(r.u8() == 7);
    CHECK(r.ok());
}

TEST_CASE("net codec: hostile values are refused") {
    BitWriter huge;
    huge.varuint(1u << 30);  // a string that claims a gigabyte
    BitReader a(huge.data());
    CHECK(a.str(kMaxNetString).empty());
    CHECK_FALSE(a.ok());

    BitWriter nan;
    nan.f32(std::nanf(""));
    BitReader b(nan.data());
    CHECK(b.f32() == 0.0f);
    CHECK_FALSE(b.ok());

    BitWriter badEnum;
    badEnum.varuint(99);
    BitReader c(badEnum.data());
    NetValue value;
    CHECK_FALSE(decode_value(c, field_of("Sprite.space"), value));

    BitWriter layout;
    layout.varuint(1);
    layout.str("EntityInfo");
    layout.str("id");
    layout.f32(0.0f);
    BitReader d(layout.data());
    std::vector<NetField> fields;
    CHECK_FALSE(decode_layout(d, fields));
    CHECK(fields.empty());
}

TEST_CASE("net codec: fields travel through the component's memory") {
    ensure_builtin_components();
    Transform from;
    from.position = {12.3456f, -7.0f, 0.001f};
    from.rotation = {0.0f, 0.0f, 270.0f};
    Sprite sprite;
    sprite.texture = "assets/a.png";
    sprite.color = {0.5f, 0.25f, 1.0f, 1.0f};
    const std::vector<NetField> fields = {field_of("Transform.position"), field_of("Transform.rotation"),
                                          field_of("Sprite.texture"), field_of("Sprite.color"),
                                          field_of("Sprite.space")};
    const void* sources[] = {&from, &from, &sprite, &sprite, &sprite};
    BitWriter w;
    encode_layout(w, fields);
    for (std::size_t i = 0; i < fields.size(); ++i)
        REQUIRE(encode_field(w, fields[i], sources[i], {}, DVec3{1000.0, 0.0, 0.0}, nullptr));

    BitReader r(w.data());
    std::vector<NetField> decoded;
    REQUIRE(decode_layout(r, decoded));
    REQUIRE(decoded.size() == fields.size());
    Transform to;
    Sprite spriteTo;
    void* targets[] = {&to, &to, &spriteTo, &spriteTo, &spriteTo};
    for (std::size_t i = 0; i < decoded.size(); ++i) {
        NetValue value;
        REQUIRE(decode_value(r, decoded[i], value));
        CHECK(apply_field(decoded[i], targets[i], value, {}, DVec3{1000.0, 0.0, 0.0}));
    }
    CHECK(to.position.x == doctest::Approx(from.position.x).epsilon(0.001));
    CHECK(to.position.y == doctest::Approx(-7.0f));
    CHECK(std::fabs(to.position.z - from.position.z) < 0.002f);
    CHECK(to.rotation.z == doctest::Approx(270.0f).epsilon(0.001));
    CHECK(spriteTo.texture == "assets/a.png");
    CHECK(spriteTo.color.g == doctest::Approx(0.25f).epsilon(0.02));
    CHECK(spriteTo.space == sprite.space);
}

TEST_CASE("net codec: a reference to an entity that is not known yet is not applied") {
    ensure_builtin_components();
    World world;
    const Entity hero = world.create("hero", "hero");
    const NetField target = field_of("Joint2D.connected");
    Joint2D from;
    from.connected = hero;
    BitWriter w;
    REQUIRE(encode_field(w, target, &from, [](Entity) { return NetRef{7, {}}; }, DVec3{}, nullptr));
    BitReader r(w.data());
    NetValue value;
    REQUIRE(decode_value(r, target, value));
    CHECK(value.ref.netId == 7);
    Joint2D to;
    CHECK_FALSE(apply_field(target, &to, value, [](const NetRef&, Entity&) { return false; }, DVec3{}));
    CHECK(to.connected.is_null());
    CHECK(apply_field(
        target, &to, value,
        [hero](const NetRef& ref, Entity& out) {
            out = hero;
            return ref.netId == 7;
        },
        DVec3{}));
    CHECK(to.connected == hero);
}

TEST_CASE("net codec: script values keep their type") {
    ensure_builtin_components();
    const NetField score = field_of("Script.score");
    for (const Json& value : {Json(nullptr), Json(true), Json(-5), Json(1.25), Json("text"), Json::array({1, 2})}) {
        BitWriter w;
        REQUIRE(encode_script_value(w, value, 0.0f, nullptr));
        BitReader r(w.data());
        NetValue out;
        REQUIRE(decode_value(r, score, out));
        CHECK(out.json == value);
    }
    std::string why;
    BitWriter w;
    CHECK_FALSE(encode_script_value(w, Json(std::string(kMaxNetString + 1, 'x')), 0.0f, &why));
    CHECK(why.find("4096") != std::string::npos);
    CHECK(w.bit_size() == 0);
}

TEST_CASE("net codec: angles blend the short way") {
    const NetField rotation = field_of("Transform.rotation");
    NetValue a, b;
    a.num = {0.0, 0.0, 350.0};
    b.num = {0.0, 0.0, 10.0};
    CHECK(blend_values(rotation, a, b, 0.5).num[2] == doctest::Approx(360.0));
}

TEST_CASE("net codec: the schema names what two builds disagree about") {
    ensure_builtin_components();
    const Schema mine = build_schema();
    Schema theirs = mine;
    CHECK(schema_differences(mine, theirs).empty());
    for (SchemaComponent& c : theirs.components)
        if (c.name == "Transform") c.hash ^= 1;
    CHECK(schema_differences(mine, theirs) == std::vector<std::string>{"Transform"});
    const std::string text = describe_signature_difference("a:int,b:float,", "a:float,c:int,");
    CHECK(text.find("a is int here and float there") != std::string::npos);
    CHECK(text.find("b only here") != std::string::npos);
    CHECK(text.find("c only there") != std::string::npos);
}

TEST_CASE("net codec: a path from another machine stays inside the project") {
    for (const char* good : {"", "assets/hero.png", "scripts/a..b.js", "builtin:pixel", "target:book", "cube",
                             "assets/my file.png", "a/.../b"})
        CHECK_MESSAGE(net_path_problem(good).empty(), good);
    for (const char* bad :
         {"/etc/passwd", "//host/share/a.png", "\\\\host\\share", "assets\\a.png", "C:/Windows/win.ini", "c:a.png",
          "file:///etc/passwd", "http://example.org/a.js", "../a.png", "assets/../../a", "assets/.. /a", ".."})
        CHECK_MESSAGE(!net_path_problem(bad).empty(), bad);
    CHECK(!net_path_problem(std::string_view("a\0b", 3)).empty());
}

TEST_CASE("net codec: a path field or a Json field with a foreign path is read but not applied") {
    for (const char* name :
         {"Sprite.texture", "Script.path", "AudioSource.clip", "MeshRenderer.mesh", "Script.props", "Animator.clips"}) {
        // A playable has no 3D meshes.
        if (std::string_view(name) == "MeshRenderer.mesh" && !World::type_of_or_null<MeshRenderer>()) continue;
        const NetField field = field_of(name);
        const bool json = field.field->kind == FieldKind::Json;
        const std::string bad = "/elsewhere/x.js";
        BitWriter w;
        w.str(json ? "{\"walk\":[\"" + bad + "\"]}" : bad);
        BitReader r(w.data());
        NetValue value;
        REQUIRE_MESSAGE(decode_value(r, field, value), name);
        CHECK_MESSAGE(value.refused.find(name) != std::string::npos, value.refused);
        World world;
        const Entity e = world.create();
        void* component = world.add(e, *field.type);
        CHECK_FALSE(apply_field(field, component, value, {}, {}));
        CHECK(field.field->ptr(component) != nullptr);
        if (!json) CHECK(*static_cast<std::string*>(field.field->ptr(component)) != bad);
    }
    // Text inside a Json field is anything a game puts there; what reads as a file outside the project is refused.
    const NetField props = field_of("Script.props");
    const auto problem = [&](const char* text) {
        return net_field_problem(props.component, *props.field, Json{{"value", text}});
    };
    for (const char* good : {"", "/help", "/", "A: hello", "b:12", "https://example.org/a?b=1", "line\\nbreak",
                             "wait...", "either/or", "assets\\a.png", "see file://x"})
        CHECK_MESSAGE(problem(good).empty(), good);
    for (const char* bad : {"/etc/passwd", "/secret.txt", "\\\\host\\share", "C:/Windows/win.ini", "c:a.png",
                            "FILE:///etc/passwd", "content://x/y", "../a.png", "assets\\..\\..\\a", ".."})
        CHECK_MESSAGE(!problem(bad).empty(), bad);
    // What a player reads may say anything.
    const NetField text = field_of("Text.text");
    BitWriter w;
    w.str("/help: see http://example.org");
    BitReader r(w.data());
    NetValue value;
    REQUIRE(decode_value(r, text, value));
    CHECK(value.refused.empty());
}

TEST_CASE("net codec: a position too large for a float is held in range") {
    ensure_builtin_components();
    BitWriter w;
    w.f64(1e300);
    w.f64(-1e300);
    w.f64(2);
    BitReader r(w.data());
    NetValue value;
    NetField exact = field_of("Transform.position");
    exact.step = 0;  // a precision of 0: the numbers travel as they are
    REQUIRE(decode_value(r, exact, value));
    CHECK(value.num == std::vector<double>{kMaxNetCoordinate, -kMaxNetCoordinate, 2.0});
}
