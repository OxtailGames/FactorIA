// The dock's layout kept in a file of the person's folder, one per project (docs/design/TOOLUI_DOCK.md, "The layout
// file"): versioned JSON written in one step, a while after a change and away from the main thread; named layouts and
// reset; a damaged file gives the default and is kept under another name; the first start takes over which panels the
// ImGui editor had open.
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/toolui/dock_layout.h"

namespace fa::toolui {

inline constexpr int kLayoutVersion = 1;
inline constexpr std::size_t kMaxLayoutBytes = 1u << 20;
inline constexpr std::size_t kMaxNamedLayouts = 32;
inline constexpr std::size_t kMaxLayoutName = 64;  // bytes

struct NamedLayout {
    std::string name;
    std::vector<DockWindow> windows;
};

// What a layout file holds.
struct LayoutData {
    std::vector<DockWindow> windows;
    std::vector<NamedLayout> named;
    Json settings = Json::object();  // the host's own switches, kept as they are
};

// The text of a file, and the file of a text. Reading refuses what is no layout (a message says why and where); inside a
// layout, a part that makes no sense is left out and the rest is read. A file of a newer version is refused too.
std::string layout_to_text(const LayoutData& data);
Result<LayoutData> layout_from_text(std::string_view text);

// Where the layout of a project is kept: <userFolder>/layouts/<a name made from the project's folder>.json
std::filesystem::path layout_file(const std::filesystem::path& userFolder, const std::filesystem::path& project);

// What the ImGui editor's layout file says of its panels and switches (the section "[FactorIAEditor][Panels]"). The
// panels are by the ids of the new ones; `settings` has "drawOnDemand", "aiInputHeight", "viewportView", "rewind".
struct ImguiSwitches {
    std::vector<std::pair<std::string, bool>> panels;  // id, open
    Json settings = Json::object();
};
std::optional<ImguiSwitches> read_imgui_switches(std::string_view ini);

enum class LayoutSource : std::uint8_t {
    File,      // the layout file
    Default,   // there was none
    Migrated,  // there was none: the default, with what the ImGui editor had open
    Damaged,   // the file could not be read and is kept under another name: the default
};

struct LayoutLoad {
    LayoutSource source = LayoutSource::Default;
    std::string message;           // what happened to a damaged file
    std::filesystem::path keptAs;  // where it is now
};

class LayoutStore {
public:
    static constexpr double kSaveDelay = 1.0;     // seconds without another change before the file is written
    static constexpr double kSaveAtLatest = 5.0;  // ... and no longer than this after the first of them
    static constexpr double kRetryDelay = 10.0;   // after a write that failed

    // `panels` outlives the store. With an empty `file` nothing is read or written.
    LayoutStore(const PanelRegistry& panels, std::filesystem::path file);
    ~LayoutStore();  // flush()
    LayoutStore(const LayoutStore&) = delete;
    LayoutStore& operator=(const LayoutStore&) = delete;

    // Before load(), by a host that opens other windows: theirs are kept. Without it their panels become tabs of the
    // main one.
    void keep_windows() { keepWindows_ = true; }
    // Reads the file, once, when the window starts. `imguiIni` is read only when there is no layout file.
    LayoutLoad load(const std::filesystem::path& imguiIni = {});
    DockLayout& layout() { return layout_; }
    const PanelRegistry& panels() const { return panels_; }

    // Once per build of the window, with the time of its clock: writes when a change is old enough. The answer is in how
    // many seconds to call again (for Ui::wake_in); none while there is nothing to write.
    std::optional<double> tick(double now);
    // Writes now and waits for it (the window closes). A layout whose file would be over kMaxLayoutBytes, which load()
    // would not read, is not written: the file stays as it was.
    Result<void> flush();
    // Why the last write failed, once.
    std::string take_error();

    std::vector<std::string> names() const;
    // Keeps the layout as it is now under `name` (the one of that name is replaced). Refused: an empty or too long
    // name, a control character, too many layouts, one that would make the file over kMaxLayoutBytes.
    Result<void> save_as(std::string_view name);
    bool apply(std::string_view name);
    bool remove(std::string_view name);
    void reset() { layout_.reset(panels_); }

    const Json& settings() const { return settings_; }
    void set_setting(std::string_view key, Json value);

private:
    struct Writing;                    // shared with the job that writes
    Result<std::string> text() const;  // what goes to the file; an error when it would be too large to read back
    std::uint64_t stamp() const { return layout_.revision() + changes_; }
    void start_write();
    void set_aside(const std::string& why, LayoutLoad& out);

    const PanelRegistry& panels_;
    std::filesystem::path file_;
    DockLayout layout_;
    std::vector<NamedLayout> named_;
    Json settings_ = Json::object();
    std::uint64_t changes_ = 0;                                     // of the named layouts and the settings
    static constexpr std::uint64_t kUnwritten = ~std::uint64_t{0};  // no stamp: the file is behind
    std::uint64_t written_ = 0, seen_ = 0;
    std::uint64_t refused_ = kUnwritten;  // the stamp of what was too large to write: not tried again as it is
    std::optional<double> firstChange_, lastChange_;
    double retryAt_ = 0.0;
    bool keepWindows_ = false;
    bool readOnly_ = false;  // a file that could not be moved out of the way is never written over
    std::shared_ptr<Writing> writing_;
    jobs::Handle job_;
};

}  // namespace fa::toolui
