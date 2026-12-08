// SpringBones and SpringBones2D: the components register with their fields, defaults and doc strings, and the scene format keeps
// the runtime state out of the file. The step and the systems come with the packages that implement them.
#include <doctest.h>

#include <string>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {
const FieldInfo* field_of(const TypeInfo& t, const std::string& name) {
    for (const FieldInfo& f : t.fields)
        if (f.name == name) return &f;
    return nullptr;
}
}  // namespace

TEST_CASE("spring bones: both components are registered, every field has a doc string") {
    ensure_builtin_components();
    const std::vector<std::pair<const char*, std::vector<std::string>>> expected = {
        {"SpringBones", {"enabled", "stiffness", "damping", "gravity", "chains", "colliders", "status"}},
        {"SpringBones2D", {"enabled", "root", "stiffness", "damping", "gravity", "status"}},
    };
    for (const auto& [type, fields] : expected) {
        const TypeInfo* t = TypeRegistry::global().find(type);
        REQUIRE_MESSAGE(t != nullptr, type);
        CHECK_FALSE(t->doc.empty());
        CHECK(t->fields.size() == fields.size());  // nothing reflected that is not listed (the runtime state is not)
        for (const std::string& name : fields) {
            const FieldInfo* f = field_of(*t, name);
            const std::string label = std::string(type) + "." + name;
            REQUIRE_MESSAGE(f != nullptr, label);
            CHECK_MESSAGE(!f->doc.empty(), label);
        }
        const FieldInfo* status = field_of(*t, "status");
        REQUIRE(status != nullptr);
        CHECK_FALSE(status->serialized);
        CHECK(status->readOnly);
    }
}

TEST_CASE("spring bones: defaults, ranges and adding one to an entity") {
    ensure_builtin_components();
    const SpringBones d;
    CHECK(d.enabled);
    CHECK(d.stiffness == doctest::Approx(0.5f));
    CHECK(d.damping == doctest::Approx(0.2f));
    CHECK(d.gravity.y == doctest::Approx(-9.8f));
    CHECK(d.chains.is_array());
    CHECK(d.chains.empty());
    CHECK(d.colliders.empty());
    const SpringBones2D d2;
    CHECK(d2.gravity.y == doctest::Approx(-980.0f));
    CHECK(d2.root.empty());

    const TypeInfo* t = TypeRegistry::global().find("SpringBones");
    REQUIRE(t != nullptr);
    const FieldInfo* stiffness = field_of(*t, "stiffness");
    REQUIRE(stiffness != nullptr);
    CHECK(stiffness->minValue == doctest::Approx(0.0f));
    CHECK(stiffness->maxValue == doctest::Approx(1.0f));

    World w;
    Entity e = w.create("hero");
    w.add<SpringBones>(e);
    REQUIRE(w.has<SpringBones>(e));
    w.get<SpringBones>(e)->stiffness = 0.8f;
    CHECK(w.get<SpringBones>(e)->damping == doctest::Approx(0.2f));
}

TEST_CASE("spring bones: the step puts a fresh chain on the animated pose, the systems are callable") {
    SpringChainState state;
    SpringChainInput in;
    in.root = {0, 1, 0};
    in.rest = {{0, 0.9f, 0}, {0, 0.8f, 0}};
    in.length = {0.1f, 0.1f};
    step_spring_chain(state, in, 1.0f / 60.0f);
    CHECK(state.started);
    REQUIRE(state.position.size() == 2);
    CHECK(state.position[1].y == doctest::Approx(0.8f));

    World w;
    update_spring_bones(w, 1.0f / 60.0f);
    update_spring_bones2d(w, 1.0f / 60.0f);
}
