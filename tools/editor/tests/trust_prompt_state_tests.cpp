// The editor's memory of "Not now" on the trust question (trust_prompt_state.h): one marker file per project, on a temp dir.
#include <cstdint>
#include <filesystem>
#include <fstream>

#include "doctest.h"
#include "fa/core/fs.h"
#include "trust_prompt_state.h"

using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

struct TempFolder {
    stdfs::path dir;
    TempFolder() {
        static int n = 0;
        dir = stdfs::temp_directory_path() / ("fa_trust_prompt_test_" + std::to_string(n++) + "_" +
                                              std::to_string(reinterpret_cast<std::uintptr_t>(this)));
        stdfs::remove_all(dir);
    }
    ~TempFolder() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::string folder() const { return (dir / "editor-trust-asked").string(); }
};

}  // namespace

TEST_CASE("trust prompt state: Not now is kept per project and cleared by a grant") {
    TempFolder t;
    const std::string a = "/projects/alpha", b = "/projects/beta";
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), a, ""));  // no folder yet

    REQUIRE(trust_prompt_set_dismissed(t.folder(), a, "", true).ok());
    CHECK(trust_prompt_dismissed(t.folder(), a, ""));
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), b, ""));             // another project is still asked
    REQUIRE(trust_prompt_set_dismissed(t.folder(), a, "", true).ok());  // twice is fine
    CHECK(trust_prompt_dismissed(t.folder(), a, ""));

    REQUIRE(trust_prompt_set_dismissed(t.folder(), a, "", false).ok());
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), a, ""));
    REQUIRE(trust_prompt_set_dismissed(t.folder(), a, "", false).ok());  // nothing to clear is fine
}

TEST_CASE("trust prompt state: a damaged marker, a marker of another key and no folder answer no") {
    TempFolder t;
    const std::string key = "/projects/alpha";
    CHECK_FALSE(trust_prompt_dismissed("", key, ""));
    const auto none = trust_prompt_set_dismissed("", key, "", true);  // nowhere to keep it: an error, not a silent no
    CHECK_FALSE(none.ok());
    CHECK_FALSE(none.error().hint.empty());  // and it says what to check

    REQUIRE(trust_prompt_set_dismissed(t.folder(), key, "", true).ok());
    const std::string file = trust_prompt_marker_file(t.folder(), key);
    std::ofstream(file, std::ios::trunc) << "{ not json";
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), key, ""));
    std::ofstream(file, std::ios::trunc) << R"({"project": "/projects/other"})";
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), key, ""));
}

TEST_CASE("trust prompt state: a different project at the same path is asked again") {
    TempFolder t;
    const std::string key = "/projects/alpha";
    REQUIRE(trust_prompt_set_dismissed(t.folder(), key, "com.example.one", true).ok());
    CHECK(trust_prompt_dismissed(t.folder(), key, "com.example.one"));
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), key, "com.example.two"));  // another id, same folder
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), key, ""));                 // one that has no id
    REQUIRE(trust_prompt_set_dismissed(t.folder(), key, "", true).ok());
    CHECK(trust_prompt_dismissed(t.folder(), key, ""));
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), key, "com.example.one"));
    // A marker written before the id existed answers for a project without one only.
    std::ofstream(trust_prompt_marker_file(t.folder(), key), std::ios::trunc) << R"({"project": "/projects/alpha"})";
    CHECK(trust_prompt_dismissed(t.folder(), key, ""));
    CHECK_FALSE(trust_prompt_dismissed(t.folder(), key, "com.example.one"));
}

TEST_CASE("trust prompt state: the marker folder is next to the record, absolute, and never inside the project") {
    TempFolder t;
    const stdfs::path project = t.dir / "project";
    const stdfs::path settings = t.dir / "settings";
    stdfs::create_directories(project);
    stdfs::create_directories(settings);
    const std::string proj = fa::fs::path_to_utf8(project);

    const std::string folder = trust_prompt_folder_for(fa::fs::path_to_utf8(settings / "project-trust.json"), proj);
    CHECK(folder == fa::fs::path_to_utf8(settings / "editor-trust-asked"));

    CHECK(trust_prompt_folder_for("", proj).empty());  // no record file: no folder
    // A relative record file (FACTORIA_AI_CONFIG with a relative path, no HOME): nothing is read from or written into the
    // working directory, which may be inside a downloaded project.
    CHECK(trust_prompt_folder_for("project-trust.json", proj).empty());
    CHECK(trust_prompt_folder_for("settings/project-trust.json", proj).empty());
    // A record inside the open project, or in a folder of it, gets no marker folder: the project could ship the answer.
    CHECK(trust_prompt_folder_for(fa::fs::path_to_utf8(project / "project-trust.json"), proj).empty());
    CHECK(trust_prompt_folder_for(fa::fs::path_to_utf8(project / "sub" / "project-trust.json"), proj).empty());
    // A sibling whose name only starts like the project's is not inside it.
    CHECK_FALSE(trust_prompt_folder_for(fa::fs::path_to_utf8(t.dir / "project2" / "project-trust.json"), proj).empty());
    // With no project open there is nothing to be inside of.
    CHECK_FALSE(trust_prompt_folder_for(fa::fs::path_to_utf8(settings / "project-trust.json"), "").empty());
}
