// model_paint_tool.h: the paint mode of the Model panel without a window.
#include "model_paint_tool.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <exception>
#include <filesystem>
#include <format>
#include <utility>

#include "fa/core/fs.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

std::string error_text(const Error& e) { return e.hint.empty() ? e.message : e.message + " " + e.hint; }

std::string command_text(const Json& error) {
    if (!error.is_object()) return "The command failed.";
    const auto text = [&](const char* key) {
        const auto it = error.find(key);
        return it != error.end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    const std::string hint = text("hint");
    return hint.empty() ? text("message") : text("message") + " " + hint;
}

std::string hex_of(const std::array<float, 3>& c) {
    const auto byte = [](float v) { return int(std::lround(std::clamp(v, 0.0f, 1.0f) * 255.0f)); };
    return std::format("#{:02x}{:02x}{:02x}", byte(c[0]), byte(c[1]), byte(c[2]));
}

Json triple(Vec3 v) { return Json::array({v.x, v.y, v.z}); }

constexpr const char* kStrokeCommand = "model.paint.stroke";
constexpr const char* kHeld = "The model is being saved: try again when that is done.";

}  // namespace

float& ModelPaintSettings::grey_value(PaintChannel channel) {
    return channel == PaintChannel::Metal ? metal : channel == PaintChannel::Height ? height : roughness;
}

Json ModelPaintSettings::brush_args() const {
    Json args = Json::object({{"radius", radius}, {"hardness", hardness}, {"opacity", opacity}, {"layer", layer}});
    Json mirror = Json::array();
    if (mirrorX) mirror.push_back("x");
    if (mirrorY) mirror.push_back("y");
    if (mirrorZ) mirror.push_back("z");
    if (!mirror.empty()) args["mirror"] = mirror;

    const bool keepsColours = stencil && !stencilTint;  // a white brush leaves the picture's own colours
    Json paint = Json::object(), erased = Json::array();
    for (std::size_t i = 0; i < kPaintChannels.size(); ++i) {
        if (!on[i]) continue;
        const PaintChannel c = kPaintChannels[i];
        const char* name = paint_channel_name(c);
        if (erase)
            erased.push_back(name);
        else if (c == PaintChannel::Base)
            paint[name] = keepsColours ? std::string("#ffffff") : hex_of(baseColor);
        else if (c == PaintChannel::Emission)
            paint[name] = keepsColours ? std::string("#ffffff") : hex_of(emissionColor);
        else
            paint[name] = std::clamp(c == PaintChannel::Metal    ? metal
                                     : c == PaintChannel::Height ? height
                                                                 : roughness,
                                     0.0f, 1.0f);
    }
    if (!paint.empty()) args["paint"] = paint;
    if (!erased.empty()) args["erase"] = erased;
    if (stencil && stencilPlaced)
        args["stencil"] = Json::object({{"image", stencilImage},
                                        {"position", triple(stencilPosition)},
                                        {"normal", triple(stencilNormal)},
                                        {"size", stencilSize},
                                        {"rotation", stencilRotation}});
    return args;
}

ModelPaintTool::ModelPaintTool(std::string projectDir, ModelerCommandFn call)
    : projectDir_(std::move(projectDir)), call_(std::move(call)) {}

ModelPaintTool::~ModelPaintTool() {
    if (job_.valid()) job_.wait();
}

// ---- the session ----------------------------------------------------------------------------------------------------------

void ModelPaintTool::start_job() {
    const std::string dir = projectDir_;
    const Key key = wanted();
    const std::shared_ptr<const ModelPaintSession> previous = sessionKey_.rel == key.rel ? session_ : nullptr;
    // Fonts and textures are read through the VFS: off the UI thread only while the VFS is already on this project.
    const bool inline_ = !async_ || fs::project_root() != fs::path_from_utf8(dir);
    auto work = [dir, key, previous, copies = std::exchange(wantCopies_, false)]() -> Opened {
        Opened out;
        try {
            auto session = ModelPaintSession::open(dir, key.rel, key.channel, previous);
            if (!session.ok()) {
                out.error = error_text(session.error());
                return out;
            }
            const auto composed = (*session)->compose("", nullptr, {}, out.picture);
            if (!composed.ok()) {
                out.error = error_text(composed.error());
                return out;
            }
            out.session = std::move(*session);
            if (copies)
                for (std::shared_ptr<Image>& copy : out.copies) copy = std::make_shared<Image>(out.picture);
        } catch (const std::exception& e) {
            out.error = std::string("The model could not be prepared for painting: ") + e.what();
        }
        return out;
    };
    jobKey_ = key;
    job_ = std::async(inline_ ? std::launch::deferred : std::launch::async, [work = std::move(work)]() mutable {
        const AppWakeOnExit wake("paint");
        return work();
    });
}

void ModelPaintTool::prepare_stroke() {
    if (!async_ || !session_) return;
    if (spareJob_.valid()) {
        if (spareJob_.wait_for(std::chrono::seconds(0)) != std::future_status::ready) return;
        spare_ = spareJob_.get();
    }
    if (spare_ && spare_->session == session_ && spare_->layer == settings.layer) return;
    spare_.reset();
    // Reads only what the session holds in memory, which never changes.
    spareJob_ = std::async(std::launch::async, [session = session_, layer = settings.layer] {
        Spare out;
        out.session = session;
        out.layer = layer;
        try {
            auto picture = session->layer_picture(layer);
            if (!picture.ok()) return out;
            out.work = *picture;
            out.amount.assign(std::size_t(session->size()) * std::size_t(session->size()), 0.0f);
            out.original = std::move(*picture);
        } catch (const std::exception&) {  // no memory aside: begin() tries, and reports
            out.original = Image{};
        }
        return out;
    });
}

void ModelPaintTool::collect() {
    if (!job_.valid() || job_.wait_for(std::chrono::seconds(0)) == std::future_status::timeout) return;
    Opened opened = job_.get();
    if (!(jobKey_ == wanted())) return;  // something changed while it ran: the next tick opens again
    sessionKey_ = jobKey_;
    session_ = std::move(opened.session);
    picture_ = std::move(opened.picture);
    copies_ = std::move(opened.copies);
    replaced_ = true;
    error_ = std::move(opened.error);
    ++revision_;
}

bool ModelPaintTool::aside() const {
    return written_ && async_ && fs::project_root() == fs::path_from_utf8(projectDir_);
}

void ModelPaintTool::take_write(FileCommandDone done) {
    written_(done.name, done.args, done.result);
    ModelPaintOutcome out = outcome_of(done.result, done.args, std::move(done.files));
    if (pending_) {  // the stroke that was being written
        wrote_stroke(std::move(out), writeCurrent_);
    } else {
        invalidate();
        outcome_ = std::move(out);
    }
}

void ModelPaintTool::finish_write() {
    if (auto done = write_.finish()) take_write(std::move(*done));
}

void ModelPaintTool::tick(const std::string& rel, std::uint64_t docRevision) {
    rel_ = rel;
    docRevision_ = docRevision;
    if (write_.running()) {  // no session is opened while the files are being written
        if (auto done = write_.take()) take_write(std::move(*done));
        return;
    }
    if (stroking_) {  // the session stays as it is under the mouse
        if (rel_ != sessionKey_.rel) cancel();
        return;
    }
    collect();
    if (pending_) {
        // one frame shows "Painting..." first, and no worker may be reading the files the command writes
        if (++pendingTicks_ >= 2 && !job_.valid() && !held()) write_stroke();
        return;
    }
    if (job_.valid()) return;
    if (rel_.empty()) {
        spare_.reset();
        // (assigning over a running std::async waits for it: what is being prepared is dropped once it is there)
        if (spareJob_.valid() && spareJob_.wait_for(std::chrono::seconds(0)) == std::future_status::ready)
            (void)spareJob_.get();
        session_.reset();
        sessionKey_ = {};
        picture_ = Image{};
        copies_ = {};
        replaced_ = true;
        error_.clear();
        return;
    }
    // something else may have painted on the files (another process): asked twice a second or so
    if (sessionKey_ == wanted() && session_ && ++staleTicks_ >= 30) {
        staleTicks_ = 0;
        if (session_->stale()) invalidate();
    }
    if (sessionKey_ == wanted()) {
        prepare_stroke();
        return;
    }
    spare_.reset();  // of a session about to be replaced
    if (sessionKey_.rel != rel_) {
        session_.reset();
        picture_ = Image{};
        copies_ = {};
        replaced_ = true;
        error_.clear();
        message_.clear();
        ++revision_;
    }
    start_job();
}

bool ModelPaintTool::ready() const {
    return session_ && !stroking_ && !pending_ && !write_.running() && sessionKey_ == wanted();
}

std::vector<Color> ModelPaintTool::under_colors() const {
    std::vector<Color> out;
    if (!session_) return out;
    const auto encoded = [](float linear) { return std::sqrt(std::clamp(linear, 0.0f, 1.0f)); };
    for (const MeshSubmesh& s : session_->mesh().submeshes) {
        const MeshMaterial& m = s.material;
        float grey = 0.5f;
        switch (session_->channel()) {
            case PaintChannel::Base:
                out.push_back({encoded(m.color.r), encoded(m.color.g), encoded(m.color.b), 1});
                continue;
            case PaintChannel::Emission:
                out.push_back({encoded(m.emissive.r), encoded(m.emissive.g), encoded(m.emissive.b), 1});
                continue;
            case PaintChannel::Roughness: grey = m.roughness.value_or(0.6f); break;
            case PaintChannel::Metal: grey = m.metallic.value_or(0.0f); break;
            case PaintChannel::Height: break;
        }
        out.push_back({grey, grey, grey, 1});
    }
    return out;
}

// ---- a stroke -------------------------------------------------------------------------------------------------------------

bool ModelPaintTool::begin(Vec3 point) {
    message_.clear();
    if (!ready()) {
        message_ = write_.running() ? "The last change is still being written."
                                    : "The model is still being prepared for painting.";
        return false;
    }
    if (settings.stencil && (!settings.stencilPlaced || settings.stencilImage.empty())) {
        message_ = "Pick the stencil's picture and place it on the model first.";
        return false;
    }
    Json args = settings.brush_args();
    if (!args.contains("paint") && !args.contains("erase")) {
        message_ = "Tick a channel to paint.";
        return false;
    }
    auto brush = read_paint_brush(projectDir_, args);
    if (!brush.ok()) {
        message_ = error_text(brush.error());
        return false;
    }
    if (spareJob_.valid()) spare_ = spareJob_.get();  // (no longer than making it here)
    const bool prepared = stroke_prepared() && spare_->layer == brush->layer;
    Image picture;
    if (!prepared) {
        auto layer = session_->layer_picture(brush->layer);
        if (!layer.ok()) {
            message_ = error_text(layer.error());
            return false;
        }
        picture = std::move(*layer);
    }
    if (session_->stale()) {  // never paint a preview over old files
        invalidate();
        message_ = "The painted files changed on disk and are being read again: paint once more.";
        return false;
    }
    PaintStroke dot = brush->stroke;
    dot.points = {point};
    const auto coverage = session_->canvas().stroke(dot);
    if (!coverage.ok()) {
        message_ = error_text(coverage.error());
        return false;
    }
    brush_ = std::move(*brush);
    const std::size_t texels = std::size_t(session_->size()) * std::size_t(session_->size());
    if (prepared) {
        original_ = std::move(spare_->original);
        work_ = std::move(spare_->work);
        amount_ = std::move(spare_->amount);
        spare_.reset();
    } else {
        original_ = std::move(picture);
        work_ = original_;
        amount_.assign(texels, 0.0f);
    }
    colors_.clear();
    if (brush_.stroke.stencil) colors_.assign(texels, {});
    work_done_ = 0;
    pairs_done_ = 0;
    full_ = false;
    points_ = {point};
    strokeLayer_ = brush_.layer;
    strokeArgs_ = std::move(args);
    strokeArgs_["path"] = sessionKey_.rel;
    stroking_ = true;
    merge(*coverage);
    return true;
}

void ModelPaintTool::add(Vec3 point) {
    // (model.paint.stroke thins points closer than a sixteenth of the radius: these stay further apart than that)
    if (!stroking_ || full_ || length(point - points_.back()) < brush_.stroke.radius / 12) return;
    const char* const fullText = "The stroke holds as much as one model.paint.stroke takes: let go and start another.";
    if (points_.size() >= std::size_t(kPaintMaxPoints)) {
        full_ = true;
        message_ = fullText;
        return;
    }
    PaintStroke segment = brush_.stroke;
    segment.points = {points_.back(), point};
    const auto coverage = session_->canvas().stroke(segment);
    // The command counts the whole polyline: the segments add up to it, and the first dot is part of the first segment.
    if (!coverage.ok() || work_done_ + coverage->work > kPaintMaxWork ||
        pairs_done_ + coverage->pairs > kPaintMaxPairs) {
        full_ = true;
        message_ = coverage.ok() ? std::string(fullText) : error_text(coverage.error());
        return;
    }
    work_done_ += coverage->work;
    pairs_done_ += coverage->pairs;
    points_.push_back(point);
    merge(*coverage);
}

void ModelPaintTool::merge(const PaintCoverage& coverage) {
    PaintCoverage delta;
    delta.size = coverage.size;
    const std::size_t size = std::size_t(coverage.size);
    for (std::size_t k = 0; k < coverage.texels.size(); ++k) {
        const std::size_t t = coverage.texels[k];
        if (t >= amount_.size() || !(coverage.amount[k] > amount_[t])) continue;
        amount_[t] = coverage.amount[k];
        if (!colors_.empty() && k < coverage.colors.size()) colors_[t] = coverage.colors[k];
        delta.texels.push_back(coverage.texels[k]);
        delta.amount.push_back(amount_[t]);
        if (!colors_.empty()) delta.colors.push_back(colors_[t]);
    }
    const auto& value = brush_.values[std::size_t(sessionKey_.channel)];
    if (delta.texels.empty() || !value) return;  // the channel in view is not one the brush paints
    for (const std::uint32_t t : delta.texels)
        std::copy_n(&original_.rgba[std::size_t(t) * 4], 4, &work_.rgba[std::size_t(t) * 4]);
    const auto applied = paint_apply(work_, delta, *value);
    if (!applied.ok()) {
        message_ = error_text(applied.error());
        return;
    }
    for (const std::uint32_t t : delta.texels)
        uncomposed_.mark(coverage.size, static_cast<int>(t % size), static_cast<int>(t / size));
    ++revision_;
}

void ModelPaintTool::compose_stroke() {
    if (uncomposed_.empty() || !session_ || work_.empty()) return;
    copies_ = {};
    const auto draw = [&](const PaintRect& rect) {
        const auto composed = session_->compose(strokeLayer_, &work_, rect, picture_);
        if (!composed.ok()) message_ = error_text(composed.error());
    };
    if (session_->composes_by_rect()) {
        changed_.add(uncomposed_);
        uncomposed_.each(draw);
    } else {  // every call composes the whole picture: one call, and what it wrote is one rectangle
        const PaintRect bounds = uncomposed_.bounds();
        changed_.mark(session_->size(), bounds);
        draw(bounds);
    }
    uncomposed_.clear();
}

void ModelPaintTool::end_stroke() {
    stroking_ = false;
    pending_ = false;
    uncomposed_.clear();
    points_.clear();
    original_ = Image{};
    work_ = Image{};
    amount_ = std::vector<float>();
    colors_ = std::vector<std::array<std::uint8_t, 4>>();
}

void ModelPaintTool::release() {
    if (!stroking_) return;
    stroking_ = false;
    pending_ = true;
    pendingTicks_ = 0;
}

void ModelPaintTool::cancel() {
    if (write_.running() || (!stroking_ && !pending_)) return;  // what is being written is not taken back here
    end_stroke();
    if (session_) {
        const auto composed = session_->compose("", nullptr, {}, picture_);
        if (!composed.ok()) message_ = error_text(composed.error());
        copies_ = {};
        replaced_ = true;
        ++revision_;
    }
}

void ModelPaintTool::write_stroke() {
    Json args = strokeArgs_;
    Json points = Json::array();
    for (const Vec3 p : points_) points.push_back(triple(p));
    args["points"] = std::move(points);
    if (overwrite) args["overwrite"] = true;
    // Nothing changed the files since the stroke began (the command itself does, and bumps the generation too).
    const bool current = sessionKey_ == wanted() && session_ && session_->textured() && !session_->stale();
    compose_stroke();
    if (aside()) {  // pending_ stays: "Painting..." until it has ended
        writeCurrent_ = current;
        write_.start(projectDir_, kStrokeCommand, std::move(args));
        return;
    }
    wrote_stroke(run(kStrokeCommand, args), current);
}

void ModelPaintTool::wrote_stroke(ModelPaintOutcome out, bool current) {
    std::shared_ptr<const ModelPaintSession> next;
    if (out.ok && current && session_ && sessionKey_.rel == rel_)
        next = session_->with_layer(strokeLayer_, std::move(work_));
    end_stroke();
    if (next) {  // the preview is what was written: the next stroke starts at once
        session_ = std::move(next);
        sessionKey_.generation = generation_;
        ++revision_;
    } else {
        invalidate();
    }
    outcome_ = std::move(out);
}

std::optional<ModelPaintOutcome> ModelPaintTool::take_outcome() { return std::exchange(outcome_, std::nullopt); }

// ---- commands and undo ----------------------------------------------------------------------------------------------------

ModelPaintOutcome ModelPaintTool::run(const std::string& name, const Json& args) {
    PaintRecorder recorder;
    const CommandResult r = call_(name, args);
    return outcome_of(r, args, std::move(recorder.files()));
}

ModelPaintOutcome ModelPaintTool::outcome_of(const CommandResult& r, const Json& args,
                                             std::vector<PaintFileChange> files) {
    ModelPaintOutcome out;
    if (!r.ok) {
        out.ok = false;
        out.error = command_text(r.error);
        return out;
    }
    if (r.result.is_object() && r.result.contains("warnings") && r.result["warnings"].is_array())
        for (const Json& w : r.result["warnings"])
            if (w.is_string()) out.warnings.push_back(w.get<std::string>());
    for (const PaintFileChange& file : files) out.files.push_back(file.path);
    if (!files.empty()) record({args.value("path", std::string()), std::move(files)}, out);
    return out;
}

void ModelPaintTool::record(Step step, ModelPaintOutcome& out) {
    // What a file held before is what the last step that wrote it left: held once.
    for (PaintFileChange& file : step.files) {
        if (!file.before) continue;
        bool found = false;
        for (auto it = steps_.rbegin(); it != steps_.rend() && !found; ++it)
            for (const PaintFileChange& old : it->second.files)
                if (old.path == file.path) {
                    if (old.after && *old.after == *file.before) file.before = old.after;
                    found = true;
                    break;
                }
    }
    out.step = nextStep_++;
    steps_[out.step] = std::move(step);
    while (steps_.size() > 1 && history_bytes() > historyCap_) steps_.erase(steps_.begin());
}

std::size_t ModelPaintTool::history_bytes() const {
    std::set<const std::string*> seen;
    std::size_t bytes = 0;
    for (const auto& [id, step] : steps_)
        for (const PaintFileChange& file : step.files)
            for (const std::string* blob : {file.before.get(), file.after.get()})
                if (blob && seen.insert(blob).second) bytes += blob->size();
    return bytes;
}

ModelPaintOutcome ModelPaintTool::stamp() {
    ModelPaintOutcome out;
    out.ok = false;
    if (!ready()) {
        out.error = "The model is still being prepared for painting.";
        return out;
    }
    if (!settings.stencil || !settings.stencilPlaced || settings.stencilImage.empty()) {
        out.error = "Pick the stencil's picture and place it on the model first.";
        return out;
    }
    if (held()) {
        out.error = kHeld;
        return out;
    }
    Json args = settings.brush_args();
    args["path"] = sessionKey_.rel;
    if (overwrite) args["overwrite"] = true;
    if (aside()) {
        write_.start(projectDir_, kStrokeCommand, std::move(args));
        out.ok = out.later = true;
        return out;
    }
    out = run(kStrokeCommand, args);
    invalidate();
    return out;
}

ModelPaintOutcome ModelPaintTool::layer_edit(Json args) {
    if (rel_.empty() || stroking_ || pending_ || write_.running() || held()) {
        ModelPaintOutcome out;
        out.ok = false;
        out.error = rel_.empty()       ? "No model is open."
                    : write_.running() ? "The last change is still being written."
                    : held()           ? kHeld
                                       : "Finish the stroke first.";
        return out;
    }
    args["path"] = rel_;
    if (overwrite) args["overwrite"] = true;
    if (aside()) {
        write_.start(projectDir_, "model.paint.layer", std::move(args));
        ModelPaintOutcome out;
        out.later = true;
        return out;
    }
    ModelPaintOutcome out = run("model.paint.layer", args);
    invalidate();
    return out;
}

std::string ModelPaintTool::step_document(int id) const {
    const auto it = steps_.find(id);
    return it == steps_.end() ? std::string() : it->second.rel;
}

ModelPaintOutcome ModelPaintTool::apply_step(int id, bool forward) {
    ModelPaintOutcome out;
    out.ok = false;
    const auto it = steps_.find(id);
    if (it == steps_.end()) {
        out.error = "That paint edit is no longer remembered.";
        return out;
    }
    finish_write();
    cancel();
    if (job_.valid()) job_.wait();  // it reads the files this writes
    auto applied = apply_paint_step(projectDir_, it->second.rel, it->second.files, forward);
    invalidate();
    if (!applied.ok()) {
        out.error = error_text(applied.error());
        return out;
    }
    out.ok = true;
    out.step = id;
    for (const PaintFileChange& file : it->second.files) out.files.push_back(file.path);
    out.warnings = std::move(*applied);
    return out;
}

void ModelPaintTool::retain_steps(const std::set<int>& keep) {
    std::erase_if(steps_, [&](const auto& entry) { return !keep.contains(entry.first); });
}

// ---- picking --------------------------------------------------------------------------------------------------------------

std::optional<PaintHit> ModelPaintTool::raycast(Vec3 origin, Vec3 direction) const {
    if (!session_) return std::nullopt;
    return session_->canvas().raycast(origin, direction);
}

bool ModelPaintTool::pick(const PaintHit& hit) {
    message_.clear();
    if (!session_ || hit.triangle < 0) return false;
    const MeshData& mesh = session_->mesh();
    const std::size_t first = std::size_t(hit.triangle) * 3;
    if (first + 2 >= mesh.indices.size() || mesh.uvs.size() != mesh.positions.size() / 3 * 2) return false;
    Vec3 p[3];
    Vec2 uv[3];
    for (int c = 0; c < 3; ++c) {
        const std::size_t i = mesh.indices[first + std::size_t(c)];
        if (i * 3 + 2 >= mesh.positions.size()) return false;
        p[c] = {mesh.positions[i * 3], mesh.positions[i * 3 + 1], mesh.positions[i * 3 + 2]};
        uv[c] = {mesh.uvs[i * 2], mesh.uvs[i * 2 + 1]};
    }
    const Vec3 n = cross(p[1] - p[0], p[2] - p[0]);
    const float area = dot(n, n);
    if (!(area > 0) || picture_.width <= 0 || picture_.height <= 0) return false;
    const float w1 = std::clamp(dot(cross(hit.point - p[0], p[2] - p[0]), n) / area, 0.0f, 1.0f);
    const float w2 = std::clamp(dot(cross(p[1] - p[0], hit.point - p[0]), n) / area, 0.0f, 1.0f);
    const float u = uv[0].x + (uv[1].x - uv[0].x) * w1 + (uv[2].x - uv[0].x) * w2;
    const float v = uv[0].y + (uv[1].y - uv[0].y) * w1 + (uv[2].y - uv[0].y) * w2;
    const int x = int(std::clamp(u * float(picture_.width), 0.0f, float(picture_.width - 1)));
    const int y = int(std::clamp(v * float(picture_.height), 0.0f, float(picture_.height - 1)));
    const std::uint8_t* px = &picture_.rgba[(std::size_t(y) * std::size_t(picture_.width) + std::size_t(x)) * 4];
    const std::vector<Color> under = under_colors();
    Color below{};
    for (std::size_t s = 0; s < mesh.submeshes.size() && s < under.size(); ++s)
        if (first >= mesh.submeshes[s].start && first - mesh.submeshes[s].start < mesh.submeshes[s].count)
            below = under[s];
    const float a = float(px[3]) / 255.0f;
    const std::array<float, 3> seen = {float(px[0]) / 255.0f * a + below.r * (1 - a),
                                       float(px[1]) / 255.0f * a + below.g * (1 - a),
                                       float(px[2]) / 255.0f * a + below.b * (1 - a)};
    const PaintChannel channel = session_->channel();
    if (channel == PaintChannel::Base)
        settings.baseColor = seen;
    else if (channel == PaintChannel::Emission)
        settings.emissionColor = seen;
    else
        settings.grey_value(channel) = seen[0];
    settings.on[std::size_t(channel)] = true;
    settings.erase = false;
    return true;
}

}  // namespace fa::editor
