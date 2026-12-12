#include <doctest.h>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/table.h"
#include "fa/scene/world.h"

using namespace fa;

TEST_CASE("dialogue: the DialogueRunner component is registered, documented, and its state is saved with the scene") {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("DialogueRunner");
    REQUIRE(t != nullptr);
    CHECK_FALSE(t->doc.empty());
    for (const char* f :
         {"file", "startNode", "autostart", "state", "node", "lineId", "cursor", "variables", "visits", "chosen"}) {
        const FieldInfo* fi = t->field(f);
        REQUIRE_MESSAGE(fi != nullptr, f);
        CHECK_MESSAGE(!fi->doc.empty(), f);
        // A saved game resumes on the same line: nothing of the run is runtime-only.
        CHECK_MESSAGE(fi->serialized, f);
    }
    World w;
    Entity e = w.create("elder", "elder");
    DialogueRunner& d = w.add<DialogueRunner>(e);
    CHECK(d.state == DialogueRunState::Idle);
    CHECK(d.variables.is_object());
    CHECK(d.visits.is_object());
    CHECK(d.cursor.is_array());
}

TEST_CASE("dialogue and table: the shared model headers compile and their defaults are empty") {
    DialogueParse p;
    CHECK(p.ok());
    CHECK(p.doc.nodes.empty());

    TableDoc t;
    CHECK(t.rows.empty());
    CHECK(std::string(kDialogueSuffix) == ".dialogue");
    CHECK(std::string(kTableSuffix) == ".table.json");
}
