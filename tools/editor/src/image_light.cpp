#include "image_light.h"

#include <algorithm>
#include <cmath>
#include <optional>

#include "fa/tooling/image_paint.h"
#include "image_model.h"

namespace fa::editor {

namespace {

// The nearest pixels of `source` at `scale`, the ones light_with_normal_map() takes for a picture of that size.
Image sampled(const Image& source, double scale) {
    Image out;
    out.width = std::max(1, int(std::lround(double(source.width) * scale)));
    out.height = std::max(1, int(std::lround(double(source.height) * scale)));
    out.rgba.resize(std::size_t(out.width) * std::size_t(out.height) * 4);
    for (int y = 0; y < out.height; ++y) {
        const int sy = std::min(source.height - 1, int(std::floor((double(y) + 0.5) / scale)));
        for (int x = 0; x < out.width; ++x) {
            const int sx = std::min(source.width - 1, int(std::floor((double(x) + 0.5) / scale)));
            std::copy_n(&source.rgba[(std::size_t(sy) * source.width + sx) * 4], 4,
                        &out.rgba[(std::size_t(y) * out.width + x) * 4]);
        }
    }
    return out;
}

}  // namespace

void ImageLight::clear() {
    job_.cancel();
    asked_.clear();
    baseKey_.clear();
    normalKey_.clear();
    normalError_.clear();
    why_.clear();
    base_.reset();
    normal_.reset();
    if (!lit_.empty()) {
        lit_ = Image{};
        ++revision_;
    }
}

void ImageLight::fail(const std::string& why) {
    why_ = why;
    if (!lit_.empty()) {
        lit_ = Image{};
        ++revision_;
    }
}

void ImageLight::take(Made made) {
    normalKey_ = made.normalKey;
    normal_ = std::move(made.normal);
    normalError_ = made.error;
    if (!normalError_.empty()) return fail(normalError_);
    lit_ = std::move(made.lit);
    why_.clear();
    ++revision_;
}

void ImageLight::update(ImageModel& model, const std::string& normalLayer, const NormalLight& light, int maxSide,
                        std::uint64_t painted) {
    if (job_.ready()) take(job_.take());
    std::string why;
    if (!model.valid())
        why = "The document does not load.";
    else if (!model.layer(normalLayer))
        why = "Pick the layer that holds the normal map.";
    if (!why.empty()) {
        job_.cancel();
        asked_.clear();
        fail(why);
        return;
    }
    const Image& shown = model.shown_picture();
    if (shown.empty() || job_.running()) return;  // the canvas picture is on its way, or this one is

    const std::string normalKey = model.path() + ":" + std::to_string(model.doc_revision()) + ":" + normalLayer + ":" +
                                  std::to_string(model.frame());
    const std::string baseKey = model.path() + ":" + std::to_string(model.revision()) + ":" +
                                std::to_string(painted) + ":" + std::to_string(maxSide);
    std::string key = normalKey + "|" + baseKey;
    for (const double v : {light.x, light.y, light.height, light.azimuth, light.elevation, light.intensity,
                           double(light.point), double(light.flipGreen)})
        key += "," + std::to_string(v);
    if (key == asked_) return;
    asked_ = key;

    const int longest = std::max(shown.width, shown.height);
    const double scale = maxSide > 0 && longest > maxSide ? double(maxSide) / double(longest) : 1.0;
    if (baseKey != baseKey_) {
        baseKey_ = baseKey;
        base_ = std::make_shared<const Image>(sampled(shown, scale));
    }
    NormalLight small = light;  // the lamp in the sampled picture's pixels
    small.x *= scale;
    small.y *= scale;
    small.height *= scale;

    std::optional<ImageDocument> alone;  // the normal layer, when it has to be drawn again
    ImageRenderOptions options;
    if (normalKey != normalKey_) {
        alone = model.layer_alone(normalLayer);
        options = model.render_options(*alone);
        options.onion.reset();
    }
    const bool here = !threaded_ || (alone && !options.keepProjectRoot);
    auto make = [normalKey, base = base_, kept = normal_, keptError = normalError_, alone = std::move(alone), options,
                 small, scale](const std::atomic<bool>& cancel) {
        Made made;
        made.normalKey = normalKey;
        made.normal = kept;
        made.error = keptError;
        if (alone) {
            ImageRenderOptions o = options;
            o.cancel = &cancel;
            auto r = composite_image_document(*alone, o);
            made.normal.reset();
            made.error.clear();
            if (r.ok())
                made.normal = std::make_shared<const Image>(sampled(r->image, scale));
            else
                made.error = r.error().message;
        }
        if (!made.normal || made.normal->empty()) {
            if (made.error.empty()) made.error = "The normal layer does not draw.";
            return made;
        }
        made.lit = light_with_normal_map(*base, *made.normal, small, 0);
        return made;
    };
    // A worker may compose only while the project root is this project (ImageModel::render_options).
    if (here) {
        const std::atomic<bool> never{false};
        take(make(never));
    } else {
        job_.start("image light", std::move(make));
    }
}

}  // namespace fa::editor
