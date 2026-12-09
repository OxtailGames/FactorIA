#include "assets_bake_shared.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/process.h"
#include "fa/tooling/self_update.h"
#include "util.h"

namespace fa::assets_detail {

void tight_crop(const Image& img, Crop& out) {
    int x0 = img.width, y0 = img.height, x1 = 0, y1 = 0;
    for (int y = 0; y < img.height; ++y) {
        const std::uint8_t* row = &img.rgba[std::size_t(y) * img.width * 4];
        for (int x = 0; x < img.width; ++x) {
            const std::uint8_t* p = row + x * 4;
            if (p[3] == 0 && p[0] == 0 && p[1] == 0 && p[2] == 0) continue;
            x0 = std::min(x0, x);
            x1 = std::max(x1, x + 1);
            y0 = std::min(y0, y);
            y1 = std::max(y1, y + 1);
        }
    }
    if (x1 <= x0 || y1 <= y0) return;
    out.x0 = x0;
    out.y0 = y0;
    out.w = x1 - x0;
    out.h = y1 - y0;
    out.rgba.resize(std::size_t(out.w) * out.h * 4);
    for (int y = 0; y < out.h; ++y)
        std::copy_n(&img.rgba[(std::size_t(y0 + y) * img.width + x0) * 4], std::size_t(out.w) * 4,
                    &out.rgba[std::size_t(y) * out.w * 4]);
}

TempScene::~TempScene() {
    std::error_code ec;
    if (!file.empty()) stdfs::remove(file, ec);
}

void unpremultiply(const std::uint8_t* in, std::uint8_t* out) {
    const int r = in[0], g = in[1], b = in[2], a0 = in[3];
    const int a = std::max({a0, r, g, b});
    if (a == 0) {
        out[0] = out[1] = out[2] = out[3] = 0;
        return;
    }
    out[0] = std::uint8_t(std::min(255, (r * 255 + a / 2) / a));
    out[1] = std::uint8_t(std::min(255, (g * 255 + a / 2) / a));
    out[2] = std::uint8_t(std::min(255, (b * 255 + a / 2) / a));
    out[3] = std::uint8_t(a);
}

void bleed_colour(Image& img) {
    const Image src = img;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + x) * 4];
            if (p[3] >= kBleedAlpha) continue;
            long sumR = 0, sumG = 0, sumB = 0, sumW = 0;
            for (int dy = -2; dy <= 2; ++dy)
                for (int dx = -2; dx <= 2; ++dx) {
                    const int nx = x + dx, ny = y + dy;
                    if (nx < 0 || ny < 0 || nx >= img.width || ny >= img.height) continue;
                    const std::uint8_t* q = &src.rgba[(std::size_t(ny) * img.width + nx) * 4];
                    if (q[3] < kBleedAlpha) continue;
                    sumR += long(q[0]) * q[3];
                    sumG += long(q[1]) * q[3];
                    sumB += long(q[2]) * q[3];
                    sumW += q[3];
                }
            if (sumW == 0) continue;
            p[0] = std::uint8_t((sumR + sumW / 2) / sumW);
            p[1] = std::uint8_t((sumG + sumW / 2) / sumW);
            p[2] = std::uint8_t((sumB + sumW / 2) / sumW);
        }
}

double round6(double v) { return std::round(v * 1e6) / 1e6; }

Json bake_in_child(const std::string& projectDir, const Json& args, const char* command) {
    stdfs::path exe = executable_path();
    if (!exe.empty() && exe.stem() != "factoria") {  // the editor or a game: the command line tool sits next to it
        stdfs::path sibling = exe.parent_path() / ("factoria" + exe.extension().string());
        std::error_code ec;
        exe = stdfs::exists(sibling, ec) ? sibling : stdfs::path();
    }
    if (exe.empty())
        fail("gpu_busy",
             "This process already uses the graphics card (the editor, a window or a session with graphics), and "
             "baking needs a second device; the factoria executable could not be located to run it in a child process.",
             std::string("Run it from a terminal: factoria call ") + command + " '{...}'.");
    ProcessOptions po;
    po.argv = {fs::path_to_utf8(exe), "call", "--project", projectDir, "--no-graphics", "--json", command, args.dump()};
    po.workingDir = projectDir;
    po.timeoutSeconds = 900;
    auto run = run_process(po);
    if (!run.ok())
        fail("failed", "Cannot start " + fs::path_to_utf8(exe) + " to bake in a child process: " + run.error().message,
             run.error().hint);
    auto out = parse_json(run->stdoutText, std::string("<") + command + " in a child process>");
    if (!out.ok()) {
        const std::string tail =
            run->stderrText.size() > 600 ? run->stderrText.substr(run->stderrText.size() - 600) : run->stderrText;
        fail("failed",
             std::format(
                 "The child process that bakes (exit code {}) printed no result. Its error output ended with: {}",
                 run->exitCode, tail),
             std::string("Run the command from a terminal to see it: factoria call ") + command + " '{...}'.");
    }
    if (out->is_object() && out->contains("ok") && (*out)["ok"] == false) {
        const Json err = out->value("error", Json::object());
        throw CommandError(err.value("code", std::string("failed")),
                           err.value("message", std::string("The child process failed.")),
                           err.value("hint", std::string()));
    }
    return *out;
}

}  // namespace fa::assets_detail
