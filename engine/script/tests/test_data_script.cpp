// The `data` script API (data.table(name).get / rows / query / find / column, data.get, data.tables) on top of the data.* commands.
// This executable has no fa_runtime, so the commands are stand-ins that record their arguments and answer what the real ones answer
// (engine/runtime/tests/data_commands_tests.cpp tests the real commands and the scripts together): what is tested here is what the
// wrapper sends and how it reads the answers and mistakes.
#include <doctest.h>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

Json ev(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    if (!r.ok()) FAIL(r.error().to_string());
    return *r;
}
std::string ev_err(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    return r.ok() ? std::string() : r.error().message;
}

const char* kRows = R"([
  {"id":"sword","price":120,"tags":["a","b"],"rarity":"common"},
  {"id":"potion","price":25,"tags":[],"rarity":"rare"}])";

struct Fake {
    Json calls = Json::array();  // {name, args}, in order
    Json rows = Json::parse(kRows);
};

void install(TestHost& h, const std::shared_ptr<Fake>& fake) {
    auto schema = [](const char* props) {
        return Json::parse(std::string(R"({"type":"object","properties":{)") + props + "}}");
    };
    h.cmds.add({"data.list", "List.", "Example: data.list {}", schema(R"("table":{"type":"string","description":"t"})"),
                true, "game"},
               [fake](const Json& a) {
                   fake->calls.push_back(Json::object({{"name", "data.list"}, {"args", a}}));
                   if (!a.contains("table"))
                       return Json::object(
                           {{"tables", Json::parse(R"([{"name":"items","path":"assets/data/items.table.json"}])")},
                            {"count", 1}});
                   if (a["table"] != "items")
                       throw CommandError("not_found",
                                          "data.list: there is no table named '" + a["table"].get<std::string>() + "'",
                                          "Tables: items.");
                   Json ids = Json::array();
                   for (const Json& r : fake->rows) ids.push_back(r["id"]);
                   return Json::object({{"table", "items"}, {"ids", ids}, {"count", ids.size()}});
               });
    h.cmds.add(
        {"data.get", "Get.", "Example: data.get {}",
         schema(
             R"("table":{"type":"string","description":"t"},"row":{"type":"string","description":"r"},"column":{"type":"string","description":"c"},"orNull":{"type":"boolean","description":"o"})"),
         true, "game"},
        [fake](const Json& a) {
            fake->calls.push_back(Json::object({{"name", "data.get"}, {"args", a}}));
            for (const Json& r : fake->rows)
                if (r["id"] == a["row"]) {
                    if (a.contains("column"))
                        return Json::object({{"table", "items"},
                                             {"row", a["row"]},
                                             {"column", a["column"]},
                                             {"value", r[a["column"].get<std::string>()]}});
                    return Json::object({{"table", "items"}, {"row", r}});
                }
            if (a.value("orNull", false)) return Json::object({{"table", "items"}, {"row", nullptr}});
            throw CommandError("not_found", "data.get: table 'items' has no row '" + a["row"].get<std::string>() + "'",
                               "");
        });
    h.cmds.add(
        {"data.query", "Query.", "Example: data.query {}",
         schema(
             R"("table":{"type":"string","description":"t"},"where":{"type":"string","description":"w"},"sort":{"description":"s"},"limit":{"type":"integer","description":"l"},"raw":{"type":"boolean","description":"r"})"),
         true, "game"},
        [fake](const Json& a) {
            fake->calls.push_back(Json::object({{"name", "data.query"}, {"args", a}}));
            return Json::object({{"table", "items"},
                                 {"rows", fake->rows},
                                 {"count", fake->rows.size()},
                                 {"matched", fake->rows.size()}});
        });
}

}  // namespace

TEST_CASE("data API: table() looks the table up at once and the handle reads through the commands") {
    TestHost h("data_handle");
    auto fake = std::make_shared<Fake>();
    install(h, fake);
    REQUIRE(h.start());
    CHECK(
        ev(h,
           "const t = data.table('items'); [t.name, t.count, t.ids().join(), t.has('potion'), t.has('x')].join('|')") ==
        "items|2|sword,potion|true|false");
    CHECK(ev(h, "data.table('items').get('sword').price") == 120);
    CHECK(ev(h, "data.table('items').get('nope')").is_null());  // orNull: a missing row is null, not an error
    CHECK(ev(h, "data.table('items').rows().length") == 2);
    CHECK(ev(h, "data.get('items', 'sword', 'price')") == 120);
    CHECK(ev(h, "data.get('items', 'potion').rarity") == "rare");
    CHECK(ev(h, "data.tables()[0].name") == "items");
    // The arguments the commands got.
    fake->calls = Json::array();
    ev(h, "data.table('items').query({ where: 'price > 50', sort: ['-price'], limit: 3 }); "
          "data.table('items').where('price < 5');");
    const Json& calls = fake->calls;
    bool sawQuery = false, sawWhere = false;
    for (const Json& c : calls) {
        if (c["name"] != "data.query") continue;
        if (c["args"].contains("sort")) {
            sawQuery = true;
            CHECK(c["args"] == Json::parse(R"({"table":"items","where":"price > 50","sort":["-price"],"limit":3})"));
        } else if (c["args"].value("where", std::string()) == "price < 5") {
            sawWhere = true;
        }
    }
    CHECK(sawQuery);
    CHECK(sawWhere);
}

TEST_CASE("data API: find and column compare in the script and check the column") {
    TestHost h("data_find");
    auto fake = std::make_shared<Fake>();
    install(h, fake);
    REQUIRE(h.start());
    CHECK(ev(h, "data.table('items').find('rarity', 'rare').id") == "potion");
    CHECK(ev(h, "data.table('items').find('tags', ['a', 'b']).id") == "sword");
    CHECK(ev(h, "data.table('items').find('price', 1)").is_null());
    CHECK(ev(h, "data.table('items').column('price').join()") == "120,25");
    const std::string e = ev_err(h, "data.table('items').find('prise', 120)");
    CHECK(e.find("has no column \"prise\"") != std::string::npos);
    CHECK(e.find("did you mean \"price\"") != std::string::npos);
    CHECK(ev_err(h, "data.table('items').column('')").find("name of a column") != std::string::npos);
}

TEST_CASE("data API: wrong arguments and unknown tables throw at once") {
    TestHost h("data_errors");
    auto fake = std::make_shared<Fake>();
    install(h, fake);
    REQUIRE(h.start());
    CHECK(ev_err(h, "data.table('itms')").find("there is no table named 'itms'") != std::string::npos);
    CHECK(ev_err(h, "data.table(3)").find("name of a data table") != std::string::npos);
    CHECK(ev_err(h, "data.table('items').get(3)").find("row's id") != std::string::npos);
    CHECK(ev_err(h, "data.table('items').where(3)").find("condition") != std::string::npos);
    CHECK(ev_err(h, "data.table('items').query('price')").find("options is an object") != std::string::npos);
    CHECK(ev_err(h, "data.get('items', 7)").find("row's id") != std::string::npos);
    CHECK(ev_err(h, "data.get('items', 'nope')").find("has no row 'nope'") !=
          std::string::npos);  // data.get throws for a missing row
}
