// The project trust record drops, by itself, the entries of projects that no longer exist, and never one whose folder may
// only be unreachable. Every test points the record at a file of its own: the user's real one is never touched.
#include <doctest.h>

#include <filesystem>
#include <string>
#include <vector>

#ifndef _WIN32
#include <unistd.h>
#endif

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/plugins.h"
#include "fa/tooling/project_trust.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct PruneRecord {
    testing::TempDir work;
    stdfs::path record;
    PruneRecord() {
        record = work.path / "config" / "project-trust.json";
        set_project_trust_file_for_test(fs::path_to_utf8(record));
    }
    ~PruneRecord() { set_project_trust_file_for_test(""); }

    // A project with a plugin, so that whether it is trusted depends on the record.
    stdfs::path project(const std::string& name) {
        const stdfs::path dir = work.path / name;
        testing::write_all(dir / "factoria.json",
                           R"({"format":"factoria.project/1","id":"com.test.prune.)" + name +
                               R"(","name":"Prune","plugins":{"demo":{"path":"plugins/demo"}}})");
        testing::write_all(dir / "plugins" / "demo" /
                               fs::path_from_utf8(plugin_library("demo", std::string(runtime_platform()))),
                           "library of " + name);
        return dir;
    }
    void trust(const stdfs::path& dir) {
        auto r = grant_project_trust(dir, TrustMode::Folder);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    }
    Json entries() const {
        const Json j = parse_json_lenient(testing::read_all(record));
        REQUIRE(j.is_object());
        REQUIRE(j.contains("projects"));
        return j["projects"];
    }
    // Adds entries by their key, as a record written long ago holds them.
    void add_entries(const std::vector<std::string>& keys) {
        Json j = stdfs::exists(record) ? parse_json_lenient(testing::read_all(record))
                                       : Json::object({{"version", 1}, {"projects", Json::object()}});
        for (const std::string& k : keys)
            j["projects"][k] = Json::object(
                {{"mode", "folder"}, {"when", "2025-01-01T00:00:00.000Z"}, {"projectId", "com.test.gone"}});
        testing::write_all(record, j.dump(2));
    }
    static std::string key(const stdfs::path& dir) { return project_trust_status(dir).projectKey; }
};

void delete_folder(const stdfs::path& dir) {
    std::error_code ec;
    fs::remove_tree(dir, ec);
    REQUIRE_FALSE(stdfs::exists(dir, ec));
}

}  // namespace

TEST_CASE("project trust prune: a grant drops the entry of a project that no longer exists and keeps the others") {
    PruneRecord t;
    const stdfs::path gone = t.project("gone"), kept = t.project("kept"), added = t.project("added");
    t.trust(gone);
    t.trust(kept);
    const std::string goneKey = PruneRecord::key(gone), keptKey = PruneRecord::key(kept);
    const Json keptEntry = t.entries()[keptKey];
    delete_folder(gone);
    t.trust(added);
    const Json after = t.entries();
    CHECK_FALSE(after.contains(goneKey));
    REQUIRE(after.contains(keptKey));
    CHECK(after[keptKey] == keptEntry);
    CHECK(after.contains(PruneRecord::key(added)));
    CHECK(project_trusted(kept));
    CHECK(project_trusted(added));
}

TEST_CASE("project trust prune: forgetting one project also drops the ones that no longer exist") {
    PruneRecord t;
    const stdfs::path gone = t.project("gone"), forgotten = t.project("forgotten"), kept = t.project("kept");
    t.trust(gone);
    t.trust(forgotten);
    t.trust(kept);
    const std::string goneKey = PruneRecord::key(gone), forgottenKey = PruneRecord::key(forgotten);
    delete_folder(gone);
    REQUIRE(forget_project_trust(forgotten).ok());
    const Json after = t.entries();
    CHECK_FALSE(after.contains(goneKey));
    CHECK_FALSE(after.contains(forgottenKey));
    CHECK(after.contains(PruneRecord::key(kept)));
}

TEST_CASE("project trust prune: a project deleted and put back after the record was written is asked about again") {
    PruneRecord t;
    const stdfs::path dir = t.project("again");
    t.trust(dir);
    delete_folder(dir);
    t.trust(t.project("other"));
    t.project("again");  // the same folder, the same id, the same files
    CHECK_FALSE(project_trusted(dir));
    CHECK(project_trust_status(dir).needsDecision);
}

TEST_CASE("project trust prune: a project on a volume that is not there now keeps its entry") {
    PruneRecord t;
    const stdfs::path gone = t.project("gone");
    t.trust(gone);
    const std::string goneKey = PruneRecord::key(gone);
    std::vector<std::string> unreachable;
#ifdef _WIN32
    for (char letter = 'z'; letter >= 'd'; --letter) {
        std::error_code ec;
        if (!stdfs::exists(stdfs::path(std::string{letter, ':', '\\'}), ec)) {
            unreachable.push_back(std::string{letter, ':'} + "/fa-not-there-7c1d/game");
            break;
        }
    }
    unreachable.push_back("//fa-no-such-host-7c1d/share/game");
#else
    // Keys are lower case where the file system ignores case (macOS), as typed elsewhere.
#ifdef __APPLE__
    unreachable.push_back("/volumes/fa-not-mounted-7c1d/game");
#else
    unreachable.push_back("/Volumes/fa-not-mounted-7c1d/game");
#endif
    unreachable.push_back("/media/fa-not-mounted-7c1d/game");
    unreachable.push_back("/mnt/fa-not-mounted-7c1d/game");
#endif
    t.add_entries(unreachable);
    delete_folder(gone);
    t.trust(t.project("added"));  // writes the record
    const Json after = t.entries();
    for (const std::string& k : unreachable) CHECK_MESSAGE(after.contains(k), k);
    CHECK_FALSE(after.contains(goneKey));  // the record was pruned, and only of what is certainly gone
}

#ifndef _WIN32
TEST_CASE("project trust prune: a folder that cannot be looked at keeps its entry") {
    if (geteuid() == 0) {
        MESSAGE("running as root: every folder can be looked at, so this case is not checked");
        return;
    }
    PruneRecord t;
    const stdfs::path gone = t.project("gone");
    const stdfs::path locked = t.project("locked/game");
    t.trust(gone);
    t.trust(locked);
    const std::string goneKey = PruneRecord::key(gone), lockedKey = PruneRecord::key(locked);
    delete_folder(gone);
    struct Unlock {
        stdfs::path dir;
        ~Unlock() {
            std::error_code ec;
            stdfs::permissions(dir, stdfs::perms::owner_all, stdfs::perm_options::add, ec);
        }
    } unlock{t.work.path / "locked"};
    stdfs::permissions(unlock.dir, stdfs::perms::none);  // a stat below it now fails with "permission denied"
    t.trust(t.project("added"));
    const Json after = t.entries();
    CHECK(after.contains(lockedKey));
    CHECK_FALSE(after.contains(goneKey));
}
#endif

// Before the next case: a program may prune on a read only once.
TEST_CASE("project trust prune: a read that finds many entries of projects that are gone drops them") {
    PruneRecord t;
    const stdfs::path dir = t.project("kept");
    t.trust(dir);
    const std::string keptKey = PruneRecord::key(dir);
    std::vector<std::string> stale;
    for (int i = 0; i < 300; ++i) stale.push_back(keptKey + "-gone-" + std::to_string(i));
    t.add_entries(stale);
    CHECK(project_trusted(dir));  // a read
    const Json after = t.entries();
    CHECK(after.size() == 1);
    CHECK(after.contains(keptKey));
    CHECK(project_trusted(dir));
#ifndef _WIN32
    // Rewritten as the record always is: private to its owner.
    const stdfs::perms perms = stdfs::status(t.record).permissions();
    CHECK((perms & (stdfs::perms::group_all | stdfs::perms::others_all)) == stdfs::perms::none);
#endif
}

TEST_CASE("project trust prune: a record that cannot be written does not fail a read") {
    PruneRecord t;
    const stdfs::path dir = t.project("kept");
    t.trust(dir);
    std::vector<std::string> stale;
    for (int i = 0; i < 300; ++i) stale.push_back(PruneRecord::key(dir) + "-gone-" + std::to_string(i));
    t.add_entries(stale);
    struct Writable {
        stdfs::path record;
        ~Writable() {
            std::error_code ec;
            stdfs::permissions(record.parent_path(), stdfs::perms::owner_all, stdfs::perm_options::add, ec);
            stdfs::permissions(record, stdfs::perms::owner_write, stdfs::perm_options::add, ec);
        }
    } writable{t.record};
    const std::string before = testing::read_all(t.record);
    stdfs::permissions(t.record, stdfs::perms::owner_write | stdfs::perms::group_write | stdfs::perms::others_write,
                       stdfs::perm_options::remove);
#ifndef _WIN32
    stdfs::permissions(t.record.parent_path(), stdfs::perms::owner_write, stdfs::perm_options::remove);
#endif
    bool trusted = false;
    CHECK_NOTHROW(trusted = project_trusted(dir));
    CHECK(trusted);
#ifndef _WIN32
    if (geteuid() != 0) CHECK(testing::read_all(t.record) == before);
#endif
}
