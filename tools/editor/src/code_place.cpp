#include "code_place.h"

#include <algorithm>
#include <system_error>

#include "fa/core/fs.h"
#include "log_model.h"
#include "log_panel.h"

namespace fa::editor {

namespace {
constexpr std::uintmax_t kCodeBytes = 1 << 20;
}  // namespace

void CodePlace::clear() {
    code.set_text({});
    file.reset();
    shown = false;
    line = 0;
}

void CodePlace::show(const std::filesystem::path& root, const std::string& name, const std::string& pointer, int at,
                     int column) {
    clear();
    if (name.empty()) return;
    file = log_project_file(root, name);
    std::error_code ec;
    if (!file || std::filesystem::file_size(*file, ec) > kCodeBytes || ec) return;
    const Result<std::string> text = fs::read_text(fs::path_to_utf8(*file));
    if (!text) return;
    line = at > 0 ? at : !pointer.empty() ? json_pointer_line(text.value(), pointer) : 0;
    shown = code.set_text(text.value());
    if (shown && line > 0)
        code.go_to_line(static_cast<std::size_t>(line - 1), static_cast<std::size_t>(std::max(0, column - 1)));
}

}  // namespace fa::editor
