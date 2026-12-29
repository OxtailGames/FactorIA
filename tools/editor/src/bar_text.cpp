#include "bar_text.h"

#include <cstdio>

#include "fa/core/fs.h"

namespace fa::editor {

const toolui::Text& BarText::said(toolui::Text& slot, std::string_view now) {
    if (slot.empty() || slot.value() != now) slot = toolui::Text::kept(std::string(now));
    return slot;
}

const toolui::Text& BarText::title(std::string_view project, std::string_view scenePath, bool unsaved) {
    if (!title_.is(project, scenePath, unsaved)) {
        title_.a = project;
        title_.b = scenePath;
        title_.flag = unsaved;
        const std::string level = fs::path_to_utf8(fs::path_from_utf8(title_.b).stem());
        title_.text = toolui::Text::kept(title_.a + "  /  " + level + (unsaved ? " *" : ""));
    }
    return title_.text;
}

const toolui::Text& BarText::scene(std::string_view shown, std::string_view edited, bool unsaved) {
    if (!scene_.is(shown, edited, unsaved)) {
        scene_.a = shown;
        scene_.b = edited;
        scene_.flag = unsaved;
        const char* const mark = unsaved ? " *" : "";
        if (shown == edited)
            scene_.text = toolui::Text::kept(scene_.a + mark);
        else
            scene_.text = toolui::Text("editor.bar.sceneWhileEditing"_k,
                                       Json{{"shown", scene_.a}, {"edited", scene_.b + mark}});
    }
    return scene_.text;
}

const toolui::Text& BarText::fps(float fps) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.0f FPS", double(fps));
    return said(fps_, buf);
}

const toolui::Text& BarText::entities(std::size_t count) {
    if (count != entityCount_) {
        entityCount_ = count;
        entities_ = toolui::Text("editor.bar.entities"_k, Json{{"count", count}});
    }
    return entities_;
}

const toolui::Text& BarText::errors(int count) {
    if (count != errorCount_) {
        errorCount_ = count;
        errors_ = toolui::Text("editor.bar.errors"_k, Json{{"count", count}});
    }
    return errors_;
}

const toolui::Text& BarText::view(int width, int height, float scale) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%dx%d  %.0f%%", width, height, double(scale) * 100.0);
    return said(view_, buf);
}

}  // namespace fa::editor
