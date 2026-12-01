// The Video player (update_videos) reads the project's importLimits from its World: a video whose picture is over them is
// refused with the message that names the setting, and the Video draws nothing instead of allocating the picture.
// engine/core/tests/data/colors.mpg is 64 x 64 pixels.
#include <doctest.h>

#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/scene/video.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// The messages of the "video" category logged while the object lives.
struct VideoLog {
    struct Lines {
        std::mutex mutex;
        std::vector<std::string> messages;
    };
    std::shared_ptr<Lines> lines = std::make_shared<Lines>();
    int id = 0;
    VideoLog() {
        id = add_log_sink([lines = lines](const LogEntry& e) {
            if (e.category != "video") return;
            std::lock_guard lock(lines->mutex);
            lines->messages.push_back(e.message);
        });
    }
    ~VideoLog() { remove_log_sink(id); }
    VideoLog(const VideoLog&) = delete;
    VideoLog& operator=(const VideoLog&) = delete;
    std::vector<std::string> messages() const {
        std::lock_guard lock(lines->mutex);
        return lines->messages;
    }
};

Video& add_video(World& w) {
    Entity e = w.create("clip", "clip");
    Video& v = w.add<Video>(e);
    v.path = FA_VIDEO_FIXTURE;
    return v;
}

}  // namespace

TEST_CASE("update_videos: a video over the project's import limits is refused with the setting that raises it") {
    VideoLog log;
    World w;
    ImportLimits lowered;
    lowered.maxImageSide = 32;  // the fixture is 64 x 64
    w.set_import_limits(lowered);
    Video& v = add_video(w);
    update_videos(w, 0.0f);
    CHECK_FALSE(static_cast<bool>(v.rt.decoder));  // nothing was opened, nothing is drawn
    CHECK(v.duration == 0.0f);
    const std::vector<std::string> lines = log.messages();
    REQUIRE(lines.size() == 1);
    CHECK(lines[0].find("importLimits.maxImageSide") != std::string::npos);  // what the user raises
    CHECK(lines[0].find("factoria.json") != std::string::npos);
    update_videos(w, 0.0f);  // the refusal is logged once, not every frame
    CHECK(log.messages().size() == 1);
}

TEST_CASE("update_videos: the same video plays under the default limits, and under limits it fits") {
    VideoLog log;
    World defaults;
    Video& a = add_video(defaults);
    update_videos(defaults, 0.0f);
    CHECK(static_cast<bool>(a.rt.decoder));
    CHECK(log.messages().empty());

    World fits;
    ImportLimits exact;
    exact.maxImageSide = 64;
    exact.maxImagePixels = 64 * 64;
    fits.set_import_limits(exact);
    Video& b = add_video(fits);
    update_videos(fits, 0.0f);
    CHECK(static_cast<bool>(b.rt.decoder));
    CHECK(log.messages().empty());
}
