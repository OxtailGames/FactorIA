#include "mmd_names.h"

#include <format>
#include <vector>

namespace fa::mmd {

namespace {

struct Name {
    const char* japanese;
    const char* ascii;
};

// Bones without a side.
constexpr Name kBones[] = {
    {"全ての親", "root"},        {"操作中心", "view_center"}, {"センター", "center"},
    {"グルーブ", "groove"},      {"腰", "waist"},             {"下半身", "lower_body"},
    {"上半身", "upper_body"},    {"上半身2", "upper_body2"},  {"上半身3", "upper_body3"},
    {"首", "neck"},              {"頭", "head"},              {"両目", "eyes"},
};
// Bones that start with 左 or 右: "_l" or "_r" follows the name.
constexpr Name kSided[] = {
    {"肩", "shoulder"},        {"肩P", "shoulder_p"},      {"肩C", "shoulder_c"},  {"腕", "arm"},
    {"ひじ", "elbow"},         {"手首", "wrist"},          {"腕捩", "arm_twist"},  {"手捩", "wrist_twist"},
    {"目", "eye"},             {"足", "leg"},              {"ひざ", "knee"},       {"足首", "ankle"},
    {"つま先", "toe"},         {"足IK", "leg_ik"},         {"足IK親", "leg_ik_parent"},
    {"つま先IK", "toe_ik"},    {"足D", "leg_d"},           {"ひざD", "knee_d"},    {"足首D", "ankle_d"},
    {"足先EX", "toe_ex"},      {"親指0", "thumb0"},        {"親指1", "thumb1"},    {"親指2", "thumb2"},
    {"人指1", "index1"},       {"人指2", "index2"},        {"人指3", "index3"},    {"人差指1", "index1"},
    {"人差指2", "index2"},     {"人差指3", "index3"},      {"中指1", "middle1"},   {"中指2", "middle2"},
    {"中指3", "middle3"},      {"薬指1", "ring1"},         {"薬指2", "ring2"},     {"薬指3", "ring3"},
    {"小指1", "pinky1"},       {"小指2", "pinky2"},        {"小指3", "pinky3"},    {"ダミー", "dummy"},
};
// The mouth shapes and the blinks take the names LipSync and Face drive.
constexpr Name kMorphs[] = {
    {"あ", "aa"},           {"い", "ih"},             {"う", "ou"},              {"え", "ee"},
    {"お", "oh"},           {"まばたき", "blink"},    {"ウィンク", "blinkLeft"}, {"ウィンク右", "blinkRight"},
    {"怒り", "angry"},      {"困る", "sad"},          {"びっくり", "surprised"}, {"笑い", "eyes_smile"},
    {"ウィンク2", "wink2_l"}, {"ｳｨﾝｸ2右", "wink2_r"},  {"はぅ", "eyes_squeeze"},  {"なごみ", "eyes_calm"},
    {"じと目", "eyes_narrow"}, {"瞳小", "pupil_small"}, {"にこり", "brow_happy"}, {"真面目", "brow_serious"},
    {"上", "brow_up"},      {"下", "brow_down"},      {"ワ", "mouth_wide"},      {"∧", "mouth_frown"},
    {"ω", "mouth_omega"},   {"▲", "mouth_triangle"},  {"にやり", "mouth_grin"},
};

// U+FF10-FF19, U+FF21-FF3A and U+FF41-FF5A as ASCII.
std::string narrow(std::string_view s) {
    std::string out;
    for (std::size_t i = 0; i < s.size();) {
        if (std::uint8_t(s[i]) == 0xEF && i + 2 < s.size()) {
            const unsigned c = 0xF000u | (unsigned(std::uint8_t(s[i + 1]) & 0x3F) << 6) |
                               unsigned(std::uint8_t(s[i + 2]) & 0x3F);
            if ((c >= 0xFF10 && c <= 0xFF19) || (c >= 0xFF21 && c <= 0xFF3A) || (c >= 0xFF41 && c <= 0xFF5A)) {
                out += char(c - 0xFEE0u);
                i += 3;
                continue;
            }
        }
        out += s[i++];
    }
    return out;
}

bool plain(std::string_view s) {
    if (s.empty()) return false;
    for (const char c : s)
        if (std::uint8_t(c) < 0x20 || std::uint8_t(c) > 0x7E) return false;
    return true;
}

std::string fallback(const std::string& own, const std::string& english, const char* kind, std::size_t index) {
    if (plain(english)) return english;
    const std::string ascii = narrow(own);
    if (plain(ascii)) return ascii;
    return std::format("{}_{}", kind, index);
}

}  // namespace

std::string known_bone_name(std::string_view japanese) {
    const std::string n = narrow(japanese);
    for (const Name& b : kBones)
        if (n == b.japanese) return b.ascii;
    const bool left = n.starts_with("左"), right = n.starts_with("右");
    if (!left && !right) return {};
    const std::string_view rest = std::string_view(n).substr(std::string_view("左").size());
    for (const Name& b : kSided)
        if (rest == b.japanese) return std::string(b.ascii) + (left ? "_l" : "_r");
    return {};
}

std::string known_morph_name(std::string_view japanese) {
    const std::string n = narrow(japanese);
    for (const Name& m : kMorphs)
        if (n == narrow(m.japanese)) return m.ascii;
    return {};
}

std::string engine_bone_name(const Bone& bone, std::size_t index) {
    const std::string known = known_bone_name(bone.name);
    return known.empty() ? fallback(bone.name, bone.nameEnglish, "bone", index) : known;
}

std::string engine_morph_name(const Morph& morph, std::size_t index) {
    const std::string known = known_morph_name(morph.name);
    return known.empty() ? fallback(morph.name, morph.nameEnglish, "morph", index) : known;
}

std::map<std::string, int> humanoid_bones(const Model& model) {
    std::map<std::string, int> found;  // the table's name -> the first bone with it
    for (std::size_t i = 0; i < model.bones.size(); ++i)
        if (const std::string n = known_bone_name(model.bones[i].name); !n.empty()) found.try_emplace(n, int(i));
    auto get = [&](const std::string& n) {
        const auto it = found.find(n);
        return it == found.end() ? -1 : it->second;
    };
    const int upper = get("upper_body");
    const int leftLeg = get("leg_l"), rightLeg = get("leg_r");
    if (upper < 0 || leftLeg < 0 || rightLeg < 0) return {};
    // The hips: the nearest bone over both a leg and the upper body.
    std::vector<char> over(model.bones.size(), 0);
    for (int b = model.bones[std::size_t(upper)].parent; b >= 0; b = model.bones[std::size_t(b)].parent)
        over[std::size_t(b)] = 1;
    int hips = model.bones[std::size_t(leftLeg)].parent;
    while (hips >= 0 && !over[std::size_t(hips)]) hips = model.bones[std::size_t(hips)].parent;
    if (hips < 0) return {};

    std::map<std::string, int> out{{"hips", hips}, {"spine", upper}};
    auto put = [&](const char* role, int bone) {
        if (bone >= 0 && bone != hips) out.emplace(role, bone);
    };
    put("chest", get("upper_body2"));
    put("upperChest", get("upper_body3"));
    put("neck", get("neck"));
    put("head", get("head"));
    for (const auto& [side, suffix] : {std::pair<std::string, std::string>{"left", "_l"}, {"right", "_r"}}) {
        auto sided = [&](const char* role, const std::string& bone) {
            put((side + role).c_str(), get(bone + suffix));
        };
        sided("Eye", "eye");
        sided("Shoulder", "shoulder");
        sided("UpperArm", "arm");
        sided("LowerArm", "elbow");
        sided("Hand", "wrist");
        auto leg = [&](const char* role, const std::string& bone) {
            const int d = get(bone + "_d" + suffix);
            sided(role, d >= 0 ? bone + "_d" : bone);
        };
        leg("UpperLeg", "leg");
        leg("LowerLeg", "knee");
        leg("Foot", "ankle");
        sided("Toes", get("toe_ex" + suffix) >= 0 ? "toe_ex" : "toe");
    }
    return out;
}

}  // namespace fa::mmd
