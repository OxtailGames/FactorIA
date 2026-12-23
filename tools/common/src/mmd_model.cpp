// What the .pmx and .pmd readers share (mmd_model.h).
#include "mmd_model.h"

#include <format>

#include "fa/core/types.h"

namespace fa::mmd {

std::string cut_text(std::string text, std::size_t max) {
    if (text.size() <= max) return text;
    std::size_t end = max;
    while (end > 0 && (std::uint8_t(text[end]) & 0xC0) == 0x80) --end;
    text.resize(end);
    return text;
}

std::string clean_name(std::string_view text) {
    std::string out;
    for (const char c : text) {
        if (std::uint8_t(c) < 0x20 || c == 0x7F) continue;
        out += (c == '"' || c == '\\') ? '_' : c;
    }
    return cut_text(std::move(out), kMaxNameBytes);
}

std::string clean_text(std::string_view text, std::size_t max) {
    std::string out;
    for (const char c : text) {
        if ((std::uint8_t(c) < 0x20 && c != '\n') || c == 0x7F) continue;
        out += c;
    }
    return cut_text(std::move(out), max);
}

Result<void> finish_model(Model& m, std::string_view file, std::size_t badNumbers) {
    const int vertices = int(m.vertices.size());
    const int bones = int(m.bones.size());
    const int morphs = int(m.morphs.size());
    for (std::size_t i = 0; i < m.indices.size(); ++i)
        if (m.indices[i] >= m.vertices.size())
            return make_error(std::format("{}: triangle {} names vertex {} of {}.", file, i / 3, m.indices[i], vertices),
                              "The file is damaged: export the model again.");
    std::size_t dropped = 0;
    auto bone_ref = [&](int& b) {
        if (b >= -1 && b < bones) return;
        b = -1;
        ++dropped;
    };
    for (Vertex& v : m.vertices)
        for (int& b : v.bones) bone_ref(b);
    for (int i = 0; i < bones; ++i) {
        Bone& b = m.bones[std::size_t(i)];
        bone_ref(b.parent);
        bone_ref(b.appendSource);
        bone_ref(b.ikTarget);
        if (b.parent == i) b.parent = -1;
        if (b.appendSource == i) b.appendSource = -1;
        std::erase_if(b.links, [&](const IkLink& l) {
            const bool bad = l.bone < 0 || l.bone >= bones;
            dropped += bad ? 1 : 0;
            return bad;
        });
        if (b.links.empty() || b.ikTarget < 0) {
            b.ikTarget = -1;
            b.links.clear();
        }
    }
    // Parents must lead to a root: the bone that closes a cycle loses its parent.
    std::vector<int> state(m.bones.size(), 0);  // 0 not seen, 1 on the way up, 2 leads to a root
    std::size_t cycles = 0;
    std::vector<int> path;
    for (int i = 0; i < bones; ++i) {
        path.clear();
        int b = i;
        while (b >= 0 && state[std::size_t(b)] == 0) {
            state[std::size_t(b)] = 1;
            path.push_back(b);
            b = m.bones[std::size_t(b)].parent;
        }
        if (b >= 0 && state[std::size_t(b)] == 1) {
            m.bones[std::size_t(path.back())].parent = -1;
            ++cycles;
        }
        for (const int p : path) state[std::size_t(p)] = 2;
    }
    for (Morph& morph : m.morphs) {
        dropped += std::erase_if(morph.vertices, [&](const VertexOffset& o) {
            return o.vertex < 0 || o.vertex >= vertices;
        });
        dropped += std::erase_if(morph.group, [&](const GroupEntry& e) { return e.morph < 0 || e.morph >= morphs; });
        dropped += std::erase_if(morph.bones, [&](const BoneOffset& o) { return o.bone < 0 || o.bone >= bones; });
    }
    for (RigidBody& body : m.bodies) bone_ref(body.bone);
    const int bodies = int(m.bodies.size());
    dropped += std::erase_if(m.joints, [&](const Joint& j) {
        return j.a < 0 || j.a >= bodies || j.b < 0 || j.b >= bodies;
    });

    if (dropped)
        m.warnings.push_back(std::format("{} references to bones, vertices, morphs or bodies the model does not have "
                                         "were dropped.",
                                         dropped));
    if (cycles) m.warnings.push_back(std::format("{} cycles among the bones' parents were cut.", cycles));
    if (badNumbers)
        m.warnings.push_back(std::format("{} numbers were not finite or absurdly large and read as 0.", badNumbers));
    if (m.replacedText)
        m.warnings.push_back(
            std::format("{} bytes of the model's text are not text and were replaced.", m.replacedText));
    return {};
}

}  // namespace fa::mmd
