// What the objects of an Alembic archive mean (abc_archive.h reads the archive): the hierarchy of transforms, the meshes
// with their attributes and face sets, visibility, and the value of each at a time.
#pragma once

#include <array>
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include "abc_archive.h"

namespace fa::abc {

// An attribute of a mesh ("uv", "N", a colour set): values, optionally reached through an index list, and what one
// element belongs to: "con" the whole mesh, "uni" a face, "var"/"vtx" a point, "fvr" a corner of a face, "" not said.
struct GeomParam {
    Property values;
    std::optional<Property> indices;
    std::string scope;
};

struct FaceSet {
    std::string name;
    Property faces;  // face numbers
};

struct Mesh {
    int node = -1;
    std::uint64_t source = 0;  // of the object that holds the data: instances of one mesh have the same number
    Property positions, faceIndices, faceCounts;
    std::optional<Property> velocities;
    std::optional<GeomParam> normals, uvs, colors;
    std::vector<FaceSet> faceSets;
};

struct XformOp {
    int type = 0;  // 0 scale, 1 translate, 2 rotate (axis, degrees), 3 matrix, 4-6 rotate about x, y, z (degrees)
    int channels = 0;
};

struct Xform {
    std::vector<XformOp> ops;  // empty: identity
    std::optional<Property> values;
    std::optional<Property> inherits;  // false: the transform is from the world, not from the parent
    int channels = 0;                  // of all ops
};

struct Node {
    std::string name;
    int parent = -1;  // parents come before their children
    int xform = -1;   // index in Scene::xforms
    int mesh = -1;    // index in Scene::meshes
    std::optional<Property> visibility;
};

struct Scene {
    std::vector<Node> nodes;
    std::vector<Xform> xforms;
    std::vector<Mesh> meshes;
    std::vector<std::string> warnings;
};

Result<Scene> read_scene(Archive& archive);

// The two samples of a property around a time: blend `first` to `second` by `alpha` (0: just `first`).
struct SampleAt {
    std::uint64_t first = 0, second = 0;
    double alpha = 0.0;
};
SampleAt sample_at(const Archive& archive, const Property& property, double time);

// Column-major 4x4, column vectors (like Mat4, in doubles).
using Matrix = std::array<double, 16>;
Matrix identity_matrix();
Matrix multiply(const Matrix& a, const Matrix& b);  // a after b

// The transform of an xform at a time, and whether it is relative to the parent.
Result<Matrix> local_matrix(Archive& archive, const Xform& xform, double time, bool& inherits);
// -1 the parent decides, 0 hidden, 1 visible.
Result<int> visibility_at(Archive& archive, const Property& property, double time);

}  // namespace fa::abc
