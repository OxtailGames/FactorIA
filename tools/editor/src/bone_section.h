#pragma once

// The bone tools as a section of the Inspector (a sprite, a skin, a bone or an IK chain is selected, or the entity the
// menu entry was opened on): the three viewport modes, the chain being drawn, binding a sprite to bones, the weight
// brush and the IK chains, over the editor's own toolkit. The clicks and drags in the viewport are bone_tools.cpp. What
// the section asks of the editor (or of a test) is BoneHost.

#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "anim_ui.h"
#include "tool_parts.h"

namespace fa::editor {

// A bone as a list offers it.
struct BoneChoice {
    std::string key, name;
};

struct BoneHost {
    BoneUi* state = nullptr;  // the mode, the chain and the brush, shared with the viewport tool
    bool playing = false;
    bool flat = true;  // the view is the 2D one, where the tools draw
    bool rig = false;  // the selected entity is a skin, a bone or an IK chain, or the tools were opened on it
    bool boneSelected = false;
    std::string parentName;             // what the chain hangs from; empty: nothing
    std::string spriteName;             // the sprite that would be bound; empty: none
    std::vector<BoneChoice> bones;      // every bone of the scene: entity id, path of names
    std::string skinName;               // the skin whose weights are shown; empty: none
    std::vector<BoneChoice> skinBones;  // of it: index in SpriteSkin.bones as text, name
    std::vector<std::string> chains;    // the IK2D chains with a target: "bone -> target"
    std::function<void(BoneTool)> setTool;
    std::function<void()> finish, cancel, useSelected, bind, autoWeights, autorig;
    ToolNamed named;
};

class BoneSection {
public:
    void declare(toolui::Ui& ui, const BoneHost& host);
    void open() { open_ = spriteOpen_ = true; }

    static constexpr std::size_t kChains = 16;  // IK chains listed; the rest are counted

private:
    void declare_chain(toolui::Ui& ui, const BoneHost& host);
    void declare_bind(toolui::Ui& ui, const BoneHost& host);
    void declare_weights(toolui::Ui& ui, const BoneHost& host);
    void declare_chains(toolui::Ui& ui, const BoneHost& host);

    bool open_ = true;
    bool spriteOpen_ = false;  // a sprite with no rig starts folded: most sprites are never bound
};

}  // namespace fa::editor
