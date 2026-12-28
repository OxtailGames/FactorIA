#pragma once

// Dress-up as a section of the Inspector (an entity with a CharacterAppearance is selected, or Dress-up was opened for
// one that wears nothing yet): the kit's slots, the pieces of the picked slot with their pictures, the colour ramps,
// Random and Bake, over the editor's own toolkit. The rules are dressup_model.h; the bake on its thread, the pictures
// and the undo steps are dressup_edit.cpp. What the section asks of the editor (or of a test) is DressupHost.

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "dressup_model.h"
#include "fa/toolui/widgets/lists.h"
#include "tool_parts.h"

namespace fa::editor {

struct DressupUi;

struct DressupHost {
    DressupUi* state = nullptr;  // the view of the character, refreshed before the section is declared
    bool playing = false;
    std::string_view id;                             // of the selected entity
    const CharacterAppearance* worn = nullptr;       // null: the entity has no CharacterAppearance
    const std::vector<std::string>* kits = nullptr;  // the *.kit.json files of the project
    bool baking = false, cancelling = false;
    // scene.set_component on the CharacterAppearance, one undo step; `held`: a key that repeats is still the step its
    // press made. False: refused (the reason is in state->message).
    std::function<bool(const std::string& what, const Json& fields, bool held)> write;
    std::function<void(const std::string& kit)> dress;  // adds a CharacterAppearance with that kit
    // The picture of an item of the kit; none while it is being read, and none for a picture that cannot be shown.
    std::function<std::optional<toolui::Thumbnail>(const std::string& item)> picture;
    std::function<void()> bake, cancelBake;
    ToolNamed named;
};

class DressupSection final : public toolui::ThumbnailSource {
public:
    static constexpr float kTile = 56.0f;     // the side of a piece's picture, logical units
    static constexpr float kSwatch = 28.0f;   // the picture beside a slot
    static constexpr float kPieces = 240.0f;  // the pieces' grid is no taller than this: it scrolls

    void declare(toolui::Ui& ui, const DressupHost& host);
    void open() { open_ = true; }
    std::optional<toolui::Thumbnail> thumbnail(const std::string& key) override;

private:
    // The pieces of one slot as the grid's rows: "none" first where the slot may be empty.
    class Pieces final : public toolui::ListModel {
    public:
        void set(const DressupSlot* slot, std::uint64_t serial);
        std::size_t count() const override;
        std::string key(std::size_t row) const override;
        std::optional<std::size_t> index_of(std::string_view key) const override;
        std::string text(std::size_t row) const override;
        std::string tip(std::size_t row) const override;
        std::uint64_t revision() const override { return revision_; }
        static std::string key_of(const std::string& item) { return item.empty() ? "-" : "i:" + item; }

    private:
        const DressupChoice* choice(std::size_t row) const;  // null: the "none" row
        const DressupSlot* slot_ = nullptr;
        std::string id_;
        std::uint64_t serial_ = 0, revision_ = 1;
        std::unordered_map<std::string, std::size_t> rows_;
    };

    void declare_bare(toolui::Ui& ui, const DressupHost& host);
    void declare_worn(toolui::Ui& ui, const DressupHost& host);
    void declare_slots(toolui::Ui& ui, const DressupHost& host, const CharacterAppearance& cur);
    void declare_pieces(toolui::Ui& ui, const DressupHost& host, const CharacterAppearance& cur,
                        const DressupSlot& slot);
    void declare_bake(toolui::Ui& ui, const DressupHost& host, const CharacterAppearance& cur);

    bool open_ = true;
    const DressupHost* host_ = nullptr;  // only while declaring: the grid asks for pictures then
    Pieces pieces_;
    toolui::Selection picked_;
    std::string revealed_;  // the slot and piece the grid was last scrolled to
};

}  // namespace fa::editor
