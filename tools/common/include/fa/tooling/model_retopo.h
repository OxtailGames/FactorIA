// Retopology: rebuilds a triangle mesh as a mesh of quads whose edges follow the shape (field-aligned remeshing).
//
// The method, in order: the input is welded and cleaned into a manifold surface; its hard edges, open borders, submesh
// (part and material) borders and the mirror plane become constraint lines; the surface is subdivided until it is finer
// than the target; a direction field (four-way symmetric) and a position field (a square lattice in each tangent plane)
// are smoothed over it from coarse to fine; edges whose two ends ask for the same lattice point are collapsed; pairs of
// triangles become quads; and, with `allQuads`, every face is split once so that no triangle is left. Edges are only
// ever collapsed, flipped or split where the surface stays manifold and no face turns over, so the result has the
// topology of the cleaned input: no new holes.
//
// Serial, no hash order, fa::det trigonometry, + - * / and sqrt on doubles: the same input and options give the same
// bytes on every platform. CPU only, no GPU, no files.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"

namespace fa {

inline constexpr std::size_t kRetopoMaxInputTriangles = 1'000'000;  // refused above this, before anything is built
// The most triangles the subdivided working surface may have (a memory bound; reached by a large target on a large
// mesh).
inline constexpr std::size_t kRetopoMaxWorkingTriangles = 4'000'000;
inline constexpr int kRetopoMinFaces = 4;
inline constexpr int kRetopoMaxFaces = 200'000;
// The face count asked for is reached within this share (0.25 = 25 %) when the constraints leave room for it: every
// corner, border and part border needs its own faces. Outside it the report has a warning.
inline constexpr double kRetopoFaceTolerance = 0.25;

enum class RetopoSymmetry : std::uint8_t { None, X, Y, Z };

struct RetopoOptions {
    int faces = 2000;  // faces wanted in the whole result (kRetopoMinFaces..kRetopoMaxFaces)
    double keepHard =
        40.0;  // edges whose two faces differ by more than this many degrees stay edges (0..180; 180 = none)
    // The half of the mesh on the POSITIVE side of the plane (axis = `symmetryAt`) is rebuilt and mirrored onto the
    // other; the vertices on the plane are exactly on it.
    RetopoSymmetry symmetry = RetopoSymmetry::None;
    double symmetryAt = 0.0;  // position of the mirror plane on its axis, metres
    // Split every face once more so that the result has quads only. false: triangles that found no partner stay
    // (reported).
    bool allQuads = true;
};

struct RetopoReport {
    // What the cleaning did to the input.
    std::size_t inputTriangles = 0;
    std::size_t degenerateRemoved = 0;  // triangles without area (their neighbours are re-joined)
    std::size_t duplicateRemoved = 0;   // second copies of a face, either way round
    std::size_t reoriented = 0;         // triangles turned to agree with their neighbours
    std::size_t nonManifoldCut = 0;     // edges of the input that had more than two faces: they are now borders
    // The result.
    std::size_t faces = 0, quads = 0, triangles = 0;  // faces = quads + triangles
    std::size_t vertices = 0;                         // of the surface (the mesh may repeat some at hard edges)
    std::size_t targetFaces = 0;
    double quadShare = 0;               // quads / faces, 0..1
    std::size_t irregularVertices = 0;  // inside the surface, with another number of faces than four
    double edgeLength = 0;              // the lattice spacing used, metres (before the all-quads split halves it)
    double hardEdgeLength = 0;          // total length of the input's hard edges, metres
    double hardEdgeKept = 1;            // share of that length that lies on an edge of the result, 0..1
    double maxDistance = 0;             // result to input: the largest and the mean distance, metres
    double meanDistance = 0;
    double maxMissing = 0;              // input to result: how far the worst input point is from the result, metres
    std::size_t boundaryLoopsIn = 0;    // open borders of the cleaned input
    std::size_t boundaryLoopsOut = 0;   // and of the result: more than in = holes (warned)
    std::size_t nonManifoldEdges = 0;   // of the result: 0 unless something went wrong (warned)
    std::size_t flippedFaces = 0;       // faces of the result that still look turned against the input (warned)
    std::vector<std::string> warnings;  // everything the caller should tell the user
};

struct RetopoResult {
    // One submesh per input submesh that still has faces, in the input order, with its material and part name.
    // Triangles come in pairs: submesh i starts with quads[i] quads, each as the two triangles (a, b, c) (a, c, d) of
    // the quad a b c d, followed by its leftover triangles. Normals are smooth except across hard edges; colours and
    // wind weights are taken from the input's surface; UVs are zero (the caller unwraps and bakes), and materials keep
    // their texture paths.
    MeshData mesh;
    std::vector<std::uint32_t> quads;  // per submesh of `mesh`
    RetopoReport report;
};

// Errors start with the JSON pointer of the option at fault ("/faces: ...", "/keepHard: ...", "/symmetry: ...").
// Progress is reported and the work stops when the running command is cancelled (fa/core/command.h). Time grows with
// the input's triangle count and with the target.
Result<RetopoResult> model_retopo(const MeshData& input, const RetopoOptions& options = {});

// The report as JSON with camelCase keys; lengths are rounded to micrometres and shares to four decimals.
Json retopo_report_json(const RetopoReport& report);

}  // namespace fa
