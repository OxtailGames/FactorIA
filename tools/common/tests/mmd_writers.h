// Writers of the MikuMikuDance files the tests read, built from the reader's own Model (mmd_model.h). No file made by a
// real program is part of these tests.
#pragma once

#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <filesystem>
#include <map>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "mmd_model.h"

namespace fa::testing {

struct MmdBytes {
    std::string out;
    void u8(std::uint32_t v) { out.push_back(char(v & 0xFFu)); }
    void u16(std::uint32_t v) {
        u8(v);
        u8(v >> 8);
    }
    void u32(std::uint32_t v) {
        u16(v);
        u16(v >> 16);
    }
    void i32(std::int32_t v) { u32(std::bit_cast<std::uint32_t>(v)); }
    void f32(float v) { u32(std::bit_cast<std::uint32_t>(v)); }
    void vec3(Vec3 v) {
        f32(v.x);
        f32(v.y);
        f32(v.z);
    }
    // `size` bytes of a signed index (-1 = none).
    void index(int v, int size) {
        for (int k = 0; k < size; ++k) u8(std::bit_cast<std::uint32_t>(v) >> (8 * k));
    }
    void fixed(const std::string& s, std::size_t length) {
        std::string f = s.substr(0, length);
        f.resize(length, '\0');
        out += f;
    }
};

// The names the tests use, as code page 932 writes them (anything else must be ASCII).
inline std::string mmd_cp932(const std::string& utf8) {
    static const std::map<std::string, std::string> kNames{
        {"センター", "\x83\x5a\x83\x93\x83\x5e\x81\x5b"},
        {"下半身", "\x89\xba\x94\xbc\x90\x67"},
        {"上半身", "\x8f\xe3\x94\xbc\x90\x67"},
        {"首", "\x8e\xf1"},
        {"頭", "\x93\xaa"},
        {"左足", "\x8d\xb6\x91\xab"},
        {"左ひざ", "\x8d\xb6\x82\xd0\x82\xb4"},
        {"左足首", "\x8d\xb6\x91\xab\x8e\xf1"},
        {"右足", "\x89\x45\x91\xab"},
        {"右ひざ", "\x89\x45\x82\xd0\x82\xb4"},
        {"右足首", "\x89\x45\x91\xab\x8e\xf1"},
        {"左足ＩＫ", "\x8d\xb6\x91\xab\x82\x68\x82\x6a"},
        {"左目", "\x8d\xb6\x96\xda"},
        {"右目", "\x89\x45\x96\xda"},
        {"まばたき", "\x82\xdc\x82\xce\x82\xbd\x82\xab"},
        {"あ", "\x82\xa0"},
        {"笑い", "\x8f\xce\x82\xa2"},
        {"体", "\x91\xcc"},
        {"顔", "\x8a\xe7"},
    };
    const auto it = kNames.find(utf8);
    return it == kNames.end() ? utf8 : it->second;
}

struct PmxOptions {
    float version = 2.0f;
    bool utf8 = false;
    int indexSize = 1;  // every index size: 1, 2 or 4
    int extraUvs = 0;
    std::set<std::size_t> sdef, qdef;  // vertices written with those weight kinds
};

inline void pmx_text(MmdBytes& b, const std::string& utf8, bool asUtf8) {
    if (asUtf8) {
        b.i32(std::int32_t(utf8.size()));
        b.out += utf8;
        return;
    }
    const std::u16string wide = std::filesystem::path(std::u8string(utf8.begin(), utf8.end())).u16string();
    b.i32(std::int32_t(wide.size() * 2));
    for (const char16_t c : wide) b.u16(std::uint32_t(c));
}

inline std::string write_pmx(const mmd::Model& m, const PmxOptions& o = {}) {
    MmdBytes b;
    const int n = o.indexSize;
    b.out = "PMX ";
    b.f32(o.version);
    b.u8(8);
    b.u8(o.utf8 ? 1 : 0);
    b.u8(std::uint32_t(o.extraUvs));
    for (int k = 0; k < 6; ++k) b.u8(std::uint32_t(n));
    auto text = [&](const std::string& s) { pmx_text(b, s, o.utf8); };
    text(m.name);
    text(m.nameEnglish);
    text(m.comment);
    text(m.commentEnglish);

    b.i32(std::int32_t(m.vertices.size()));
    for (std::size_t i = 0; i < m.vertices.size(); ++i) {
        const mmd::Vertex& v = m.vertices[i];
        b.vec3(v.position);
        b.vec3(v.normal);
        b.f32(v.uv.x);
        b.f32(v.uv.y);
        for (int k = 0; k < o.extraUvs * 4; ++k) b.f32(0.5f);
        const bool four = v.bones[2] >= 0 || v.bones[3] >= 0;
        if (four) {
            b.u8(o.qdef.count(i) ? 4u : 2u);
            for (const int bone : v.bones) b.index(bone, n);
            for (const float w : v.weights) b.f32(w);
        } else if (v.bones[1] >= 0) {
            const bool spherical = o.sdef.count(i) != 0;
            b.u8(spherical ? 3u : 1u);
            b.index(v.bones[0], n);
            b.index(v.bones[1], n);
            b.f32(v.weights[0]);
            if (spherical)
                for (int k = 0; k < 9; ++k) b.f32(1.0f);
        } else {
            b.u8(0);
            b.index(v.bones[0], n);
        }
        b.f32(v.edge);
    }
    b.i32(std::int32_t(m.indices.size()));
    for (const std::uint32_t i : m.indices) b.index(int(i), n);

    std::vector<std::string> textures;
    auto texture = [&](const std::string& name) {
        if (name.empty()) return -1;
        const auto it = std::find(textures.begin(), textures.end(), name);
        if (it != textures.end()) return int(it - textures.begin());
        textures.push_back(name);
        return int(textures.size() - 1);
    };
    for (const mmd::Material& mat : m.materials) {
        texture(mat.texture);
        texture(mat.sphere);
        texture(mat.toon);
    }
    b.i32(std::int32_t(textures.size()));
    for (const std::string& t : textures) text(t);

    b.i32(std::int32_t(m.materials.size()));
    for (const mmd::Material& mat : m.materials) {
        text(mat.name);
        text(mat.nameEnglish);
        for (const float c : mat.diffuse) b.f32(c);
        b.vec3(mat.specular);
        b.f32(mat.shininess);
        b.vec3(mat.ambient);
        b.u8((mat.doubleSided ? 0x01u : 0u) | (mat.edge ? 0x10u : 0u));
        for (const float c : mat.edgeColor) b.f32(c);
        b.f32(mat.edgeSize);
        b.index(texture(mat.texture), n);
        b.index(texture(mat.sphere), n);
        b.u8(std::uint32_t(mat.sphereMode));
        if (mat.sharedToon >= 0) {
            b.u8(1);
            b.u8(std::uint32_t(mat.sharedToon));
        } else {
            b.u8(0);
            b.index(texture(mat.toon), n);
        }
        text("memo");
        b.i32(std::int32_t(mat.indexCount));
    }

    b.i32(std::int32_t(m.bones.size()));
    for (const mmd::Bone& bone : m.bones) {
        text(bone.name);
        text(bone.nameEnglish);
        b.vec3(bone.position);
        b.index(bone.parent, n);
        b.i32(bone.layer);
        const bool append = bone.appendSource >= 0 && (bone.appendRotate || bone.appendTranslate);
        std::uint32_t flags = 0;
        if (bone.translatable) flags |= 0x0004u;
        if (bone.afterPhysics) flags |= 0x1000u;
        if (append && bone.appendRotate) flags |= 0x0100u;
        if (append && bone.appendTranslate) flags |= 0x0200u;
        if (append && bone.appendLocal) flags |= 0x0080u;
        if (bone.ikTarget >= 0) flags |= 0x0020u;
        b.u16(flags);
        b.vec3({0.0f, 1.0f, 0.0f});  // the tail, as an offset
        if (append) {
            b.index(bone.appendSource, n);
            b.f32(bone.appendRatio);
        }
        if (bone.ikTarget >= 0) {
            b.index(bone.ikTarget, n);
            b.i32(bone.ikLoops);
            b.f32(bone.ikLimit);
            b.i32(std::int32_t(bone.links.size()));
            for (const mmd::IkLink& l : bone.links) {
                b.index(l.bone, n);
                b.u8(l.limited ? 1 : 0);
                if (l.limited) {
                    b.vec3(l.min);
                    b.vec3(l.max);
                }
            }
        }
    }

    b.i32(std::int32_t(m.morphs.size()));
    for (const mmd::Morph& morph : m.morphs) {
        text(morph.name);
        text(morph.nameEnglish);
        b.u8(1);
        b.u8(std::uint32_t(morph.type));
        if (morph.type == 0) {
            b.i32(std::int32_t(morph.group.size()));
            for (const mmd::GroupEntry& e : morph.group) {
                b.index(e.morph, n);
                b.f32(e.weight);
            }
        } else if (morph.type == 1) {
            b.i32(std::int32_t(morph.vertices.size()));
            for (const mmd::VertexOffset& v : morph.vertices) {
                b.index(v.vertex, n);
                b.vec3(v.offset);
            }
        } else if (morph.type == 2) {
            b.i32(std::int32_t(morph.bones.size()));
            for (const mmd::BoneOffset& v : morph.bones) {
                b.index(v.bone, n);
                b.vec3(v.translation);
                b.f32(v.rotation.x);
                b.f32(v.rotation.y);
                b.f32(v.rotation.z);
                b.f32(v.rotation.w);
            }
        } else {  // one offset of zeros of a kind the engine leaves out
            b.i32(1);
            const int size = morph.type == 8 ? n + 113 : morph.type == 9 ? n + 4 : morph.type == 10 ? n + 25 : n + 16;
            b.out.append(std::size_t(size), '\0');
        }
    }

    b.i32(1);  // one display frame with one bone
    text("Root");
    text("Root");
    b.u8(1);
    b.i32(1);
    b.u8(0);
    b.index(0, n);

    b.i32(std::int32_t(m.bodies.size()));
    for (const mmd::RigidBody& r : m.bodies) {
        text(r.name);
        text("");
        b.index(r.bone, n);
        b.u8(std::uint32_t(r.group));
        b.u16(std::uint32_t(r.mask));
        b.u8(std::uint32_t(r.shape));
        b.vec3(r.size);
        b.vec3(r.position);
        b.vec3(r.rotation);
        for (const float v : {r.mass, r.moveDamping, r.turnDamping, r.restitution, r.friction}) b.f32(v);
        b.u8(std::uint32_t(r.mode));
    }
    b.i32(std::int32_t(m.joints.size()));
    for (const mmd::Joint& j : m.joints) {
        text(j.name);
        text("");
        b.u8(std::uint32_t(j.type));
        b.index(j.a, n);
        b.index(j.b, n);
        for (const Vec3 v : {j.position, j.rotation, j.positionMin, j.positionMax, j.rotationMin, j.rotationMax,
                             j.positionSpring, j.rotationSpring})
            b.vec3(v);
    }
    if (o.version > 2.05f) b.i32(0);  // no soft bodies
    return b.out;
}

struct PmdOptions {
    bool english = true;
    bool toonNames = true;
    bool physics = true;
    std::array<std::string, 10> toons{};  // empty = the program's own name
};

// A .pmd has no appended translation, no group or bone morphs and no layers: what the model holds of those is not
// written (group morphs and bone morphs are left out).
inline std::string write_pmd(const mmd::Model& m, const PmdOptions& o = {}) {
    MmdBytes b;
    auto name = [&](const std::string& s, std::size_t length) { b.fixed(mmd_cp932(s), length); };
    b.out = "Pmd";
    b.f32(1.0f);
    name(m.name, 20);
    name(m.comment, 256);
    b.u32(std::uint32_t(m.vertices.size()));
    for (const mmd::Vertex& v : m.vertices) {
        b.vec3(v.position);
        b.vec3(v.normal);
        b.f32(v.uv.x);
        b.f32(v.uv.y);
        b.u16(v.bones[0] < 0 ? 0xFFFFu : std::uint32_t(v.bones[0]));
        b.u16(v.bones[1] < 0 ? 0xFFFFu : std::uint32_t(v.bones[1]));
        b.u8(std::uint32_t(v.weights[0] * 100.0f + 0.5f));
        b.u8(0);
    }
    b.u32(std::uint32_t(m.indices.size()));
    for (const std::uint32_t i : m.indices) b.u16(i);
    b.u32(std::uint32_t(m.materials.size()));
    for (const mmd::Material& mat : m.materials) {
        for (const float c : mat.diffuse) b.f32(c);
        b.f32(mat.shininess);
        b.vec3(mat.specular);
        b.vec3(mat.ambient);
        b.u8(mat.sharedToon < 0 ? 0xFFu : std::uint32_t(mat.sharedToon));
        b.u8(mat.edge ? 1 : 0);
        b.u32(mat.indexCount);
        std::string file = mat.texture;
        if (!mat.sphere.empty()) file += (file.empty() ? "" : "*") + mat.sphere;
        name(file, 20);
    }
    const std::uint32_t none = 0xFFFFu;
    b.u16(std::uint32_t(m.bones.size()));
    for (const mmd::Bone& bone : m.bones) {
        name(bone.name, 20);
        b.u16(bone.parent < 0 ? none : std::uint32_t(bone.parent));
        const bool append = bone.appendSource >= 0 && bone.appendRotate;
        const bool half = append && bone.appendRatio != 1.0f;
        // Type 9: the source in the tail field, the share (a signed percentage) in the IK parent field.
        b.u16(half ? std::uint32_t(bone.appendSource) : none);
        b.u8(half ? 9u : append ? 5u : bone.translatable ? 1u : 0u);
        b.u16(half     ? std::bit_cast<std::uint32_t>(int(bone.appendRatio * 100.0f))
              : append ? std::uint32_t(bone.appendSource)
                       : none);
        b.vec3(bone.position);
    }
    std::uint32_t chains = 0;
    for (const mmd::Bone& bone : m.bones) chains += bone.ikTarget >= 0 ? 1u : 0u;
    b.u16(chains);
    for (std::size_t i = 0; i < m.bones.size(); ++i) {
        const mmd::Bone& bone = m.bones[i];
        if (bone.ikTarget < 0) continue;
        b.u16(std::uint32_t(i));
        b.u16(std::uint32_t(bone.ikTarget));
        b.u8(std::uint32_t(bone.links.size()));
        b.u16(std::uint32_t(bone.ikLoops));
        b.f32(bone.ikLimit / 4.0f);
        for (const mmd::IkLink& l : bone.links) b.u16(std::uint32_t(l.bone));
    }
    std::vector<int> base;
    for (const mmd::Morph& morph : m.morphs)
        if (morph.type == 1)
            for (const mmd::VertexOffset& v : morph.vertices)
                if (std::find(base.begin(), base.end(), v.vertex) == base.end()) base.push_back(v.vertex);
    std::vector<const mmd::Morph*> morphs;
    for (const mmd::Morph& morph : m.morphs)
        if (morph.type == 1) morphs.push_back(&morph);
    b.u16(morphs.empty() ? 0u : std::uint32_t(morphs.size() + 1));
    if (!morphs.empty()) {
        name("base", 20);
        b.u32(std::uint32_t(base.size()));
        b.u8(0);
        for (const int v : base) {
            b.u32(std::uint32_t(v));
            b.vec3(m.vertices[std::size_t(v)].position);
        }
    }
    for (const mmd::Morph* morph : morphs) {
        name(morph->name, 20);
        b.u32(std::uint32_t(morph->vertices.size()));
        b.u8(1);
        for (const mmd::VertexOffset& v : morph->vertices) {
            b.u32(std::uint32_t(std::find(base.begin(), base.end(), v.vertex) - base.begin()));
            b.vec3(v.offset);
        }
    }
    b.u8(1);  // one morph in the display list
    b.u16(1);
    b.u8(1);  // one bone group
    b.fixed("group", 50);
    b.u32(1);
    b.u16(0);
    b.u8(1);
    if (!o.english) {
        if (!o.toonNames && !o.physics) return b.out;
    }
    b.u8(o.english ? 1 : 0);
    if (o.english) {
        b.fixed(m.nameEnglish, 20);
        b.fixed(m.commentEnglish, 256);
        for (const mmd::Bone& bone : m.bones) b.fixed(bone.nameEnglish, 20);
        for (const mmd::Morph* morph : morphs) b.fixed(morph->nameEnglish, 20);
        b.fixed("group", 50);
    }
    if (!o.toonNames) return b.out;
    for (std::size_t i = 0; i < o.toons.size(); ++i) {
        std::string own = o.toons[i];
        if (own.empty()) own = std::string("toon") + (i + 1 < 10 ? "0" : "") + std::to_string(i + 1) + ".bmp";
        b.fixed(own, 100);
    }
    if (!o.physics) return b.out;
    b.u32(std::uint32_t(m.bodies.size()));
    for (const mmd::RigidBody& r : m.bodies) {
        name(r.name, 20);
        b.u16(r.bone < 0 ? none : std::uint32_t(r.bone));
        b.u8(std::uint32_t(r.group));
        b.u16(std::uint32_t(r.mask));
        b.u8(std::uint32_t(r.shape));
        b.vec3(r.size);
        const std::size_t from = r.bone >= 0 ? std::size_t(r.bone) : 0;
        b.vec3(from < m.bones.size() ? r.position - m.bones[from].position : r.position);
        b.vec3(r.rotation);
        for (const float v : {r.mass, r.moveDamping, r.turnDamping, r.restitution, r.friction}) b.f32(v);
        b.u8(std::uint32_t(r.mode));
    }
    b.u32(std::uint32_t(m.joints.size()));
    for (const mmd::Joint& j : m.joints) {
        name(j.name, 20);
        b.u32(std::uint32_t(j.a));
        b.u32(std::uint32_t(j.b));
        for (const Vec3 v : {j.position, j.rotation, j.positionMin, j.positionMax, j.rotationMin, j.rotationMax,
                             j.positionSpring, j.rotationSpring})
            b.vec3(v);
    }
    return b.out;
}

// A small humanoid: センター, lower and upper body, neck, head, two legs, an IK bone for the left leg and two eyes; a
// few vertices with every weight kind, a vertex, a group, a bone and a material morph, and two materials.
inline mmd::Model mmd_character() {
    mmd::Model m;
    m.name = "テスト";
    m.nameEnglish = "Test";
    m.comment = "Line one\nLine two";
    auto bone = [&](const char* name, int parent, Vec3 at) {
        mmd::Bone b;
        b.name = name;
        b.parent = parent;
        b.position = at;
        m.bones.push_back(b);
    };
    bone("センター", -1, {0, 8, 0});         // 0
    bone("下半身", 0, {0, 11, 0});           // 1
    bone("上半身", 0, {0, 11, 0});           // 2
    bone("首", 2, {0, 15, 0});               // 3
    bone("頭", 3, {0, 16, 0});               // 4
    bone("左足", 1, {1, 10, 0});             // 5
    bone("左ひざ", 5, {1, 5.5f, -0.1f});     // 6
    bone("左足首", 6, {1, 1, 0});            // 7
    bone("右足", 1, {-1, 10, 0});            // 8
    bone("右ひざ", 8, {-1, 5.5f, -0.1f});    // 9
    bone("右足首", 9, {-1, 1, 0});           // 10
    bone("左足ＩＫ", -1, {1, 1, 0});         // 11
    bone("左目", 4, {0.5f, 16.5f, -0.8f});   // 12
    bone("右目", 4, {-0.5f, 16.5f, -0.8f});  // 13
    m.bones[0].translatable = true;
    mmd::Bone& ik = m.bones[11];
    ik.translatable = true;
    ik.ikTarget = 7;
    ik.ikLoops = 40;
    ik.ikLimit = 2.0f;
    mmd::IkLink knee;
    knee.bone = 6;
    knee.limited = true;
    knee.min = {-3.14159265f, 0, 0};
    knee.max = {-0.00872665f, 0, 0};
    mmd::IkLink hip;
    hip.bone = 5;
    ik.links = {knee, hip};

    auto vertex = [&](Vec3 at, std::array<int, 4> bones, std::array<float, 4> weights) {
        mmd::Vertex v;
        v.position = at;
        v.normal = {0, 0, -1};
        v.uv = {at.x * 0.25f, at.y * 0.0625f};
        v.bones = bones;
        v.weights = weights;
        m.vertices.push_back(v);
    };
    vertex({0, 16, -1}, {4, -1, -1, -1}, {1, 0, 0, 0});
    vertex({1, 16, -1}, {4, 3, -1, -1}, {0.75f, 0.25f, 0, 0});
    vertex({0, 17, -1}, {4, 3, -1, -1}, {0.5f, 0.5f, 0, 0});
    vertex({1, 5.5f, 0}, {6, 5, 7, 1}, {0.4f, 0.3f, 0.2f, 0.1f});
    m.indices = {0, 1, 2, 1, 3, 2};

    mmd::Material face;
    face.name = "顔";
    face.diffuse = {0.8f, 0.7f, 0.6f, 1.0f};
    face.ambient = {0.3f, 0.25f, 0.2f};
    face.edge = true;
    face.edgeSize = 1.0f;
    face.edgeColor = {0, 0, 0, 1};
    face.texture = "tex\\Face.PNG";
    face.sphere = "s.spa";
    face.sphereMode = 2;
    face.sharedToon = 0;
    face.indexCount = 3;
    mmd::Material body;
    body.name = "体";
    body.diffuse = {0.5f, 0.5f, 0.5f, 0.5f};
    body.ambient = {0.2f, 0.2f, 0.2f};
    body.doubleSided = true;
    body.texture = "missing.png";
    body.toon = "ramp.png";
    body.indexCount = 3;
    m.materials = {face, body};

    auto morph = [&](const char* name, int type) -> mmd::Morph& {
        mmd::Morph mo;
        mo.name = name;
        mo.type = type;
        m.morphs.push_back(mo);
        return m.morphs.back();
    };
    morph("まばたき", 1).vertices = {{2, {0, -0.5f, 0}}};
    morph("あ", 1).vertices = {{1, {0.1f, 0, -0.2f}}};
    morph("笑い", 0).group = {{0, 0.5f}, {1, 1.0f}};
    morph("lift", 2).bones = {{4, {0, 1, 0}, Quat{}}};
    morph("tint", 8);
    return m;
}

// ---- motions ------------------------------------------------------------------------------------------------------

struct VmdBone {
    std::string name;
    std::uint32_t frame = 0;
    Vec3 translation{};
    Quat rotation{};
    // x1, y1, x2, y2 of the X, Y, Z and rotation curves: a straight line unless a test bends one.
    std::array<std::array<std::uint8_t, 4>, 4> curve{
        {{20, 20, 107, 107}, {20, 20, 107, 107}, {20, 20, 107, 107}, {20, 20, 107, 107}}};
    bool physicsOff = false;
};
struct VmdMorph {
    std::string name;
    std::uint32_t frame = 0;
    float weight = 0.0f;
};
struct VmdCamera {
    std::uint32_t frame = 0;
    float distance = -45.0f;
    Vec3 center{}, rotation{};
    std::uint32_t fov = 30;
    bool perspective = true;
};
struct VmdSwitch {
    std::uint32_t frame = 0;
    std::vector<std::pair<std::string, bool>> iks;
};
struct VmdFile {
    std::string model = "テスト";
    std::vector<VmdBone> bones;
    std::vector<VmdMorph> morphs;
    std::vector<VmdCamera> camera;
    std::size_t lights = 0, shadows = 0;
    std::vector<VmdSwitch> switches;
};

inline std::string write_vmd(const VmdFile& f) {
    MmdBytes b;
    b.fixed("Vocaloid Motion Data 0002", 30);
    b.fixed(mmd_cp932(f.model), 20);
    b.u32(std::uint32_t(f.bones.size()));
    for (const VmdBone& k : f.bones) {
        b.fixed(mmd_cp932(k.name), 15);
        b.u32(k.frame);
        b.vec3(k.translation);
        for (const float c : {k.rotation.x, k.rotation.y, k.rotation.z, k.rotation.w}) b.f32(c);
        std::array<std::uint8_t, 16> row{};
        for (std::size_t axis = 0; axis < 4; ++axis)
            for (std::size_t c = 0; c < 4; ++c) row[c * 4 + axis] = k.curve[axis][c];
        // Over the first row's bytes 2 and 3 the program writes its physics switch: 0, 0 (on) or 99, 15 (off).
        for (std::size_t r = 0; r < 4; ++r)
            for (std::size_t i = 0; i < 16; ++i) {
                std::uint32_t v = i + r < 16 ? row[i + r] : 0u;
                if (r == 0 && i == 2) v = k.physicsOff ? 99u : 0u;
                if (r == 0 && i == 3) v = k.physicsOff ? 15u : 0u;
                b.u8(v);
            }
    }
    b.u32(std::uint32_t(f.morphs.size()));
    for (const VmdMorph& k : f.morphs) {
        b.fixed(mmd_cp932(k.name), 15);
        b.u32(k.frame);
        b.f32(k.weight);
    }
    b.u32(std::uint32_t(f.camera.size()));
    for (const VmdCamera& k : f.camera) {
        b.u32(k.frame);
        b.f32(k.distance);
        b.vec3(k.center);
        b.vec3(k.rotation);
        for (int c = 0; c < 6; ++c)
            for (const std::uint32_t v : {20u, 107u, 20u, 107u}) b.u8(v);  // x1, x2, y1, y2: a straight line
        b.u32(k.fov);
        b.u8(k.perspective ? 0u : 1u);
    }
    b.u32(std::uint32_t(f.lights));
    b.out.append(f.lights * 28, '\0');
    b.u32(std::uint32_t(f.shadows));
    b.out.append(f.shadows * 9, '\0');
    b.u32(std::uint32_t(f.switches.size()));
    for (const VmdSwitch& k : f.switches) {
        b.u32(k.frame);
        b.u8(1);
        b.u32(std::uint32_t(k.iks.size()));
        for (const auto& [name, on] : k.iks) {
            b.fixed(mmd_cp932(name), 20);
            b.u8(on ? 1u : 0u);
        }
    }
    return b.out;
}

}  // namespace fa::testing
