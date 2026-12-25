// A small software rasterizer of a DrawList's frame, so the tests can measure what the triangles cover without a GPU.
// It samples pixel centres with the top-left rule, cuts to the command's scissor as render::UiPainter computes it and
// blends by alpha; textures are white.
#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <vector>

#include "fa/toolui/draw_list.h"

namespace toolui_test {

struct Canvas {
    int width = 0, height = 0;
    std::vector<std::array<float, 3>> pixels;  // red, green, blue over black

    float red(int x, int y) const { return pixels[std::size_t(y) * std::size_t(width) + std::size_t(x)][0]; }
    float green(int x, int y) const { return pixels[std::size_t(y) * std::size_t(width) + std::size_t(x)][1]; }
    float blue(int x, int y) const { return pixels[std::size_t(y) * std::size_t(width) + std::size_t(x)][2]; }
    // The area a white shape covers, in pixels.
    float area() const {
        float sum = 0;
        for (const auto& p : pixels) sum += p[0];
        return sum;
    }
};

inline Canvas raster(const fa::render::UiFrame& frame) {
    Canvas out;
    out.width = int(frame.displayWidth * frame.scaleX);
    out.height = int(frame.displayHeight * frame.scaleY);
    out.pixels.assign(std::size_t(out.width) * std::size_t(out.height), {0, 0, 0});
    for (int l = 0; l < frame.listCount; ++l) {
        const fa::render::UiDrawList& list = frame.lists[l];
        for (int c = 0; c < list.commandCount; ++c) {
            const fa::render::UiDrawCommand& cmd = list.commands[c];
            const int sx = std::max(0, int(cmd.clipMinX * frame.scaleX));
            const int sy = std::max(0, int(cmd.clipMinY * frame.scaleY));
            const int ex = std::min(out.width, sx + int((cmd.clipMaxX - cmd.clipMinX) * frame.scaleX));
            const int ey = std::min(out.height, sy + int((cmd.clipMaxY - cmd.clipMinY) * frame.scaleY));
            for (std::size_t t = 0; t + 2 < cmd.indexCount; t += 3) {
                double x[3], y[3];
                std::array<float, 4> col[3];
                for (int k = 0; k < 3; ++k) {
                    const auto& v =
                        list.vertices[cmd.vertexOffset + list.indices[cmd.indexOffset + t + std::size_t(k)]];
                    x[k] = double(v.x) * frame.scaleX;
                    y[k] = double(v.y) * frame.scaleY;
                    for (int i = 0; i < 4; ++i) col[k][std::size_t(i)] = float((v.color >> (8 * i)) & 255u) / 255.0f;
                }
                double area = (x[1] - x[0]) * (y[2] - y[0]) - (y[1] - y[0]) * (x[2] - x[0]);
                if (std::fabs(area) < 1e-9) continue;
                if (area < 0) {
                    std::swap(x[1], x[2]);
                    std::swap(y[1], y[2]);
                    std::swap(col[1], col[2]);
                    area = -area;
                }
                const int x0 = std::max(sx, int(std::floor(std::min({x[0], x[1], x[2]}))));
                const int x1 = std::min(ex, int(std::ceil(std::max({x[0], x[1], x[2]}))));
                const int y0 = std::max(sy, int(std::floor(std::min({y[0], y[1], y[2]}))));
                const int y1 = std::min(ey, int(std::ceil(std::max({y[0], y[1], y[2]}))));
                for (int py = y0; py < y1; ++py) {
                    for (int px = x0; px < x1; ++px) {
                        double w[3];
                        bool in = true;
                        for (int k = 0; k < 3 && in; ++k) {
                            const int a = (k + 1) % 3, b = (k + 2) % 3;
                            const double dx = x[b] - x[a], dy = y[b] - y[a];
                            w[k] = dx * (py + 0.5 - y[a]) - dy * (px + 0.5 - x[a]);
                            const bool topLeft = dy < 0 || (dy == 0 && dx > 0);
                            in = w[k] > 1e-7 || (w[k] > -1e-7 && topLeft);
                        }
                        if (!in) continue;
                        std::array<float, 4> src{};
                        for (int i = 0; i < 4; ++i)
                            for (int k = 0; k < 3; ++k)
                                src[std::size_t(i)] += float(w[k] / area) * col[k][std::size_t(i)];
                        auto& dst = out.pixels[std::size_t(py) * std::size_t(out.width) + std::size_t(px)];
                        for (std::size_t i = 0; i < 3; ++i) dst[i] = src[i] * src[3] + dst[i] * (1 - src[3]);
                    }
                }
            }
        }
    }
    return out;
}

}  // namespace toolui_test
