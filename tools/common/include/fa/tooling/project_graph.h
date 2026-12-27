// Who uses what in a project (`project.graph`): every project file is a node; an edge is a place that names another file.
//
// Edges come from scenes and prefabs (the reflected asset fields of each component, the prefab an entity instantiates, any
// other string that is a project path), scripts (static and dynamic imports of other scripts, string literals that are project
// paths), factoria.json (start scene, icons, fonts, the locale file of each language), assets.json (weak: it describes a file,
// it does not use it), and the other JSON documents (materials, timelines, songs, locale tables, ...: every string that is a
// project path). Paths are project-relative with forward slashes and compared case-sensitively; a reference that matches a
// file only in another case is an edge with `caseOnly` (it works on Windows and macOS, and breaks on Linux).
#pragma once

#include <atomic>
#include <cstddef>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct GraphEdge {
    std::string from;     // the file that holds the reference
    std::string to;       // the file it names (the written text when `exists` is false)
    std::string written;  // the text as written in `from`
    std::string kind;  // "texture", "script", "material"... (an asset field), "prefab", "import", "literal", "string",
                       // "project", "localization", "manifest", "buffer" and "image" (a .gltf), "mtllib" (an .obj),
                       // "map" (an .mtl); "outgoing" only in the breaks of a move (graph_breaks_if_moved)
    std::string pointer;    // JSON pointer inside `from` (documents)
    int line = 0;           // 1-based line in `from` (scripts)
    bool exists = true;     // `to` is a project file
    bool caseOnly = false;  // `to` matches the written text only when case is ignored
    bool weak = false;      // does not keep `to` alive (assets.json)
    bool relative =
        false;  // a script path written relative to the script ("./lib/x.js", "../assets/a.png"): it breaks when the script moves
    std::string
        spec;  // script imports and literals: the path exactly as the script wrote it (`written` is where it lands)
};

struct ProjectGraph {
    std::vector<std::string>
        files;  // every project file, sorted (folders starting with '.', node_modules and top-level build/ left out)
    std::vector<GraphEdge> edges;
    std::vector<std::string> skipped;  // files too big to read, with the reason
    bool truncated = false;            // more than kMaxGraphFiles files: the rest are not in the graph
    std::string cut;  // the first file with more references than the limit: the rest of its references are missing
};

inline constexpr std::size_t kMaxGraphFiles = 200000;
inline constexpr std::size_t kMaxGraphEdgesPerFile = 20000;

// Reads every file of the project that can name another (JSON documents up to 32 MiB, scripts up to 1 MiB, .gltf, .obj and .mtl
// models). A JSON document over 4 MiB is read as text for its quoted strings, with no document tree in memory. Never writes.
// `cancel`, when given, is checked between files: once it is true the scan stops and returns an error (the editor's Delete
// dialog sets it when the project changes or the editor closes, so nobody waits for the scan).
Result<ProjectGraph> build_project_graph(const std::string& projectDir, const std::atomic<bool>* cancel = nullptr,
                                         std::size_t maxEdgesPerFile = kMaxGraphEdgesPerFile);

// What counts as a root for `unused` (human text, also returned by project.graph).
std::vector<std::string> graph_root_descriptions();
// Files (assets, scenes, prefabs, timelines, songs, locale tables) that no root reaches through non-weak edges.
std::vector<std::string> graph_unused_files(const ProjectGraph& graph);

// The edges that name `path` (a file, or a folder: everything under it), existing references only.
std::vector<GraphEdge> graph_used_by(const ProjectGraph& graph, const std::string& path);
std::vector<GraphEdge> graph_uses(const ProjectGraph& graph, const std::string& path);

// What would point nowhere if `path` (file or folder) went away: references to it from files that stay, strong and weak ones.
std::vector<GraphEdge> graph_breaks_if_removed(const ProjectGraph& graph, const std::string& path);

// The same for moving `from` to `to` (a rename): the references to it, plus the relative paths (script imports and "./x" literals)
// of the files that move and name a file that stays, when the move changes their folder: those entries have kind "outgoing" and
// `to` names the file the relative path no longer reaches.
std::vector<GraphEdge> graph_breaks_if_moved(const ProjectGraph& graph, const std::string& from, const std::string& to);

// The result of project.graph's `delete` for the editor: the references that would break, as one line each
// ("scenes/main.scene.json /entities/0/components/Sprite/texture (texture)").
std::vector<std::string> graph_break_lines(const std::vector<GraphEdge>& breaks);

// Registers project.graph.
class CommandRegistry;
void register_project_graph_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
