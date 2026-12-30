// What the Image panel asks of an image provider (Inpaint selection, Generate layer): the price worked out on a thread,
// the request on another, and the picture added to the document it was asked for. It draws nothing (image_panel.cpp).
#pragma once

#include <atomic>
#include <functional>
#include <memory>
#include <string>
#include <thread>

#include "fa/ai/config.h"
#include "fa/toolui/text.h"
#include "image_model.h"

namespace fa::editor {

// The asset run the Image panel's calls count into (ai::AssetRunScope): its own total for limits.maxAssetCostUsd.perRun,
// not the process's run "" that the CLI and external MCP clients share. A new project starts it again (Editor::ai_stop).
inline constexpr const char* kImagePanelRun = "image-panel";

struct ImageProviderHooks {
    std::function<std::string()> projectDir;
    // The project's AI settings merged with the editor's (Editor::ai_project_config). `fresh`: read now, a run starts.
    std::function<Result<ai::AiConfig>(bool fresh)> projectConfig;
    std::function<ai::AiConfig()> editorConfig;
    std::function<bool()> due;  // it is time to look at the configuration again
    std::function<double()> now;
    std::function<void(const toolui::Text& message, int level)> notify;
    std::function<void(const ImageEditOutcome&)> edited;
    std::function<void()> filesChanged;
};

class ImageProvider {
public:
    explicit ImageProvider(ImageProviderHooks hooks);
    ~ImageProvider();
    ImageProvider(const ImageProvider&) = delete;
    ImageProvider& operator=(const ImageProvider&) = delete;

    // Why the two actions are off (empty: they are not), looked up when it is time.
    void refresh();
    const std::string& no_generate() const { return noGenerate_; }
    const std::string& no_inpaint() const { return noInpaint_; }

    // Opens the request: the price is worked out on a thread.
    void ask(ImageModel& model, bool inpaint);
    bool inpaint() const { return inpaint_; }
    bool estimating() const { return estimate_ != nullptr; }
    const std::string& estimate() const { return estimateText_; }
    const std::string& estimate_error() const { return estimateError_; }
    std::string prompt;
    // Sends it (the click is the yes to the price).
    void start(ImageModel& model);

    bool busy() const { return job_ != nullptr; }
    std::string job_layer() const;  // of the request under way, once it is known
    int seconds() const;
    bool job_inpaint() const;
    void cancel();
    const std::string& error() const { return error_; }
    void dismiss() { error_.clear(); }
    // Takes what the threads finished. A picture is added only while `editable` and to the document it was asked for.
    // True: what the panel shows changed.
    bool poll(ImageModel& model, bool editable);

private:
    struct Job;
    struct Estimate;

    ImageProviderHooks hooks_;
    bool inpaint_ = false;
    std::string noGenerate_, noInpaint_, estimateText_, estimateError_, error_;
    std::unique_ptr<Job> job_;
    std::unique_ptr<Estimate> estimate_;
};

}  // namespace fa::editor
