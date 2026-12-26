// fa_toolui_windows [--stay] [--shots <dir>]: the windows of a dock layout on the real system (docs/design/TOOLUI_WINDOWS.md). Alone it
// floats a panel, then a second one, measures what a still window costs, how often two moving ones are drawn and what a
// window weighs, closes them and ends. With --stay it keeps the windows for a person to try: drag a tab out, drag it
// back, move between monitors. Exit 0: all held; 77: no windows of their own here, or nothing on screen to measure;
// 1: failed. --shots writes what each window showed as PNG files (Metal only). It asks for no permission and ends by
// itself within three quarters of a minute without --stay.
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <memory>
#include <optional>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/app.h"
#include "fa/platform/input.h"
#include "fa/render/fonts.h"
#include "fa/render/renderer.h"
#include "fa/render/ui_painter.h"
#include "fa/toolui/tool_windows_painter.h"
#include "fa/toolui/widgets/dock.h"
#include "fa/toolui/widgets/fields.h"
#include "tool_windows_capture.h"

#if defined(__APPLE__)
#include <mach/mach.h>
#include <malloc/malloc.h>
#endif

namespace {

using namespace fa;
using namespace fa::toolui;

// The memory the system counts as this process's own, in bytes; 0 where the program does not know how to ask.
std::uint64_t footprint() {
#if defined(__APPLE__)
    task_vm_info_data_t info{};
    mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
    if (task_info(mach_task_self(), TASK_VM_INFO, reinterpret_cast<task_info_t>(&info), &count) == KERN_SUCCESS)
        return info.phys_footprint;
#endif
    return 0;
}

// The bytes in use in every malloc zone of the process; 0 where the program does not know how to ask.
std::uint64_t heap_bytes() {
#if defined(__APPLE__)
    malloc_statistics_t stats{};
    malloc_zone_statistics(nullptr, &stats);
    return stats.size_in_use;
#else
    return 0;
#endif
}

double seconds() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

PanelDef panel_of(const char* id, DockPlace place, bool open) {
    PanelDef def;
    def.id = id;
    def.name = literal_text(id);
    def.place = place;
    def.openByDefault = open;
    return def;
}

struct Demo {
    Input input;
    Strings strings;
    Ui main{"main", strings};
    Theme theme = Theme::graphite();
    PanelRegistry panels;
    DockLayout layout;
    IconAtlas icons;
    render::UiGlyphAtlas glyphs;
    render::UiFont font = render::UiFont::system(SystemFontRole::Interface);
    DrawList list;
    std::vector<render::UiGlyphQuad> scratch;
    std::unique_ptr<render::UiPainter> painter;
    std::unique_ptr<ToolWindows> windows;
    std::unique_ptr<ToolWindowsPainter> others;
    std::string note;
    bool stay = false, pictures = false;
    std::filesystem::path shots;
    std::vector<std::pair<std::string, const void*>> taken;  // this frame's drawables to read, by panel title
    const void* queue = nullptr;
    int result = 0;
    Vec2 pointer{-1.0f, -1.0f};

    // The script of the run without --stay.
    int step = 0;
    double since = 0.0, started = 0.0;
    int mainFrames = 0, otherFrames = 0, framesAt = 0, othersAt = 0;
    std::uint64_t bytesAt = 0, bytesMoving = 0, firstCycle = 0, gpuAt = 0, heapAt = 0;
    int cycles = 0;
    bool asked = false;

    Demo() {
        PanelDef scene = panel_of("viewport", DockPlace::Centre, true);
        scene.permanent = true;
        scene.scrolls = false;
        for (const PanelDef& def :
             {scene, panel_of("hierarchy", DockPlace::Right, true), panel_of("console", DockPlace::Bottom, true),
              panel_of("profiler", DockPlace::Bottom, true)})
            if (!panels.add(def)) std::abort();
        layout = DockLayout::standard(panels);
    }

    void declare(Ui& ui, std::uint32_t window) {
        DockProps props;
        props.window = window;
        props.canFloat = windows && windows->supported();
        props.body = [&](const PanelTab& tab) {
            if (tab.panel != "console") return;
            TextFieldProps field;
            field.name = literal_text("Type here");
            field.value = note;
            note = text_field(ui, "note", field).value;
        };
        const DockResult said = dock(ui, "dock", layout, panels, props);
        if (said.floatAsked) windows->float_out(said.floatAsked->panel, said.floatAsked->file, window);
    }

    void init() {
        std::string error;
        if (!Renderer::open_context(app_gfx_environment(), &error)) return stop(1, "graphics: " + error);
        painter = render::UiPainter::create(&error);
        if (!painter || !icons.create(*painter, &error)) return stop(1, "painter: " + error);
        main.set_font(font);
        main.set_wake([] { app_wake("main"); });
        std::string why;
        std::unique_ptr<ToolWindowSystem> system = make_tool_window_system(&why);
        if (!system) return stop(77, "no windows of their own here: " + why);
        ToolWindowsHooks hooks;
        hooks.declare = [this](Ui& ui, std::uint32_t window) { declare(ui, window); };
        hooks.setup = [this](Ui& ui) { ui.set_font(font); };
        hooks.failed = [this](const std::string& text) { stop(1, "no window: " + text); };
        windows = std::make_unique<ToolWindows>(layout, panels, strings, main, std::move(system), std::move(hooks));
        others = std::make_unique<ToolWindowsPainter>(icons, glyphs);
        if (!shots.empty())
            others->drawn = [this](const ToolPane& pane, const GfxSwapchain& swapchain) {
                const render::UiNativeHandles handles = render::native_window_handles(swapchain);
                queue = handles.metalQueue;
                if (pictures) taken.emplace_back(pane.title, handles.metalDrawable);
            };
        since = started = seconds();
    }

    void stop(int code, const std::string& why) {
        if (!why.empty()) std::printf("%s\n", why.c_str());
        result = code;
        app_request_quit();
    }

    // The main window's input, from the engine's state (the other windows have events of their own).
    void feed() {
        const double now = seconds();
        const std::uint8_t held = input.modifiers_down();
        const Vec2 at = input.mouse_position();
        if (at.x != pointer.x || at.y != pointer.y) {
            pointer = at;
            windows->feed_main(InputEvent::move(at.x, at.y, now, held));
        }
        if (input.mouse_pressed(MouseButton::Left))
            windows->feed_main(InputEvent::down(at.x, at.y, now, PointerButton::Primary, held));
        if (input.mouse_released(MouseButton::Left))
            windows->feed_main(InputEvent::up(at.x, at.y, now, PointerButton::Primary, held));
        if (input.mouse_pressed(MouseButton::Right))
            windows->feed_main(InputEvent::down(at.x, at.y, now, PointerButton::Secondary, held));
        if (input.mouse_released(MouseButton::Right))
            windows->feed_main(InputEvent::up(at.x, at.y, now, PointerButton::Secondary, held));
        for (int k = 0; k < int(Key::Count); ++k) {
            const std::optional<UiKey> key = ui_key_from_name(key_name(Key(k)));
            if (!key || *key == UiKey::None) continue;
            if (input.key_pressed(Key(k))) windows->feed_main(InputEvent::key_down(*key, held, now));
            if (input.key_released(Key(k))) windows->feed_main(InputEvent::key_up(*key, held, now));
        }
        if (!input.text_input().empty()) windows->feed_main(InputEvent::typed(input.text_utf8(), now));
        input.begin_frame();
    }

    FrameRequest needs() {
        FrameRequest request;
        if (!windows) return request;
        const double now = seconds();
        windows->pump(now);
        windows->request_frames(now, request);
        const bool moving = step == 4;  // both windows and the main one, every frame the display gives
        if (moving) request.animate = true;
        if (!stay && (request.wakeIn < 0.0 || request.wakeIn > 0.1)) request.wakeIn = 0.1;  // the script's clock
        return request;
    }

    void frame() {
        if (!windows || result != 0) return;
        const double now = seconds();
        if (stay) feed();
        if (step == 4) {
            main.invalidate();
            windows->invalidate();
        }
        const DrawSize size{app_framebuffer_width(), app_framebuffer_height(), app_dpi_scale()};
        const FrameNeed need = main.next_frame(now, size);
        const bool draws = need.build || need.draw;
        if (draws) {
            main.begin(size, theme);
            declare(main, 0);
            main.end();
            icons.begin_frame();
            glyphs.begin_frame();
            list.begin(size, icons.white());
            paint(main, list, icons, glyphs, scratch);
            std::string error;
            icons.flush(*painter, &error);
            glyphs.flush(*painter, &error);
            list.resolve_pages([&](int page) { return glyphs.view(page); });
            const render::UiFrame shown = list.frame();
            painter->upload(shown, &error);
            const GfxSwapchain swapchain = app_gfx_swapchain();
            Renderer::begin_window_pass(swapchain, theme.color(ColorRole::Surface));
            painter->draw(swapchain, shown);
            Renderer::end_window_pass();
            ++mainFrames;
        }
        std::string error;
        if (!others->draw(*windows, now, theme, draws, &error)) return stop(1, "draw: " + error);
        Renderer::commit_context();
        for (const auto& [title, drawable] : taken) save(title, drawable);
        taken.clear();
        pictures = false;
        otherFrames += others->present(draws);
        if (!stay) script(now);
    }

    void save(const std::string& title, const void* drawable) {
        Image picture;
        if (!toolui_demo::read_drawable(drawable, queue, picture)) return;
        const std::filesystem::path file = shots / ("window_" + title + ".png");
        if (const Result<void> done = save_png(picture, fs::path_to_utf8(file)); !done)
            std::printf("%s\n", done.error().message.c_str());
    }

    bool shown(const char* panel) {
        const ToolPane* pane = windows->pane(layout.window_of(panel));
        if (!pane) return false;
        const ToolWindowState state = pane->window->state();
        return !state.covered && !state.minimized && pane->size.width > 0;
    }

    void next() {
        ++step;
        since = seconds();
        framesAt = mainFrames;
        othersAt = otherFrames;
    }

    void script(double now) {
        const double held = now - since;
        if (now - started > 32.0)
            return stop(app_window_hidden() || step < 2 ? 77 : 1,
                        "gave up at step " + std::to_string(step) + " (is the display asleep?)");
        switch (step) {
            case 0:
                if (held < 4.0) return;  // the program's own memory has settled
                std::printf("before any window: footprint %.1f MB\n", double(footprint()) / (1024.0 * 1024.0));
                bytesAt = footprint();
                gpuAt = toolui_demo::gpu_bytes();
                heapAt = heap_bytes();
                counters();
                windows->float_out("console", "", 0);
                return next();
            case 1:
                if (held < 1.5) return;
                if (!shown("console")) return;
                report("one window", bytesAt);
                windows->float_out("profiler", "", 0);
                return next();
            case 2:
                if (held < 1.5 || !shown("profiler")) return;
                if (!shots.empty() && !asked) {
                    // Both painted again into surfaces that can be read; step 3 starts after that frame.
                    toolui_demo::allow_capture();
                    windows->invalidate();
                    asked = pictures = true;
                    since = now - 1.0;  // one more turn of this step
                    return;
                }
                report("two windows", bytesAt);
                return next();
            case 3:
                // Nothing changes: no window is painted again.
                if (held < 3.0) return;
                std::printf("still for %.1f s: main %d frames, other windows %d\n", held, mainFrames - framesAt,
                            otherFrames - othersAt);
                if (otherFrames != othersAt) return stop(1, "a still window was painted");
                return next();
            case 4:
                if (held < 1.0) return;
                if (bytesMoving == 0) bytesMoving = footprint();
                if (held < 3.0) return;
                // A frame must not keep anything: the same memory after two more seconds of frames.
                std::printf("moving: footprint %+.1f MB between its first and third second\n",
                            (double(footprint()) - double(bytesMoving)) / (1024.0 * 1024.0));
                std::printf("all moving for %.1f s: main %.1f frames/s, each other window %.1f\n", held,
                            (mainFrames - framesAt) / held, (otherFrames - othersAt) / held / 2.0);
                for (const char* panel : {"console", "profiler"}) layout.join(panels, panel);
                main.invalidate();
                return next();
            case 5:
                if (held < (cycles == 0 ? 6.0 : 1.0)) return;  // the system frees a surface when it sees fit
                if (!windows->panes().empty()) return stop(1, "a window stayed open");
                report("closed again", bytesAt);
                return next();
            case 6:
            case 7:
                // Opened and closed six times over: nothing of a window is left behind.
                if (held < 0.4) return;
                if (step == 6) {
                    for (const char* panel : {"console", "profiler"}) windows->float_out(panel, "", 0);
                    return next();
                }
                for (const char* panel : {"console", "profiler"}) layout.join(panels, panel);
                main.invalidate();
                if (++cycles == 1) firstCycle = footprint();
                if (cycles < 6) {
                    step = 5;
                    return next();
                }
                return next();
            case 8:
                if (held < 1.0) return;
                if (!windows->panes().empty()) return stop(1, "a window stayed open");
                std::printf("five more times: footprint %+.1f MB since the first of them\n",
                            (double(footprint()) - double(firstCycle)) / (1024.0 * 1024.0));
                counters();
                windows->float_out("console", "", 0);
                return next();
            case 9:
                // The program closes with another window open: it must end all the same.
                if (held < 1.0 || !shown("console")) return;
                return stop(0, "done, closing with a window open");
            default: return;
        }
    }

    void report(const char* when, std::uint64_t before) {
        const double megabyte = 1024.0 * 1024.0;
        std::printf("%s: %.1f MB of surfaces, footprint %+.1f MB\n", when,
                    double(others->surface_bytes(*windows)) / megabyte,
                    (double(footprint()) - double(before)) / megabyte);
        counters();
        for (const std::unique_ptr<ToolPane>& pane : windows->panes()) {
            const ToolWindowState state = pane->window->state();
            std::printf("  window %u \"%s\": %dx%d pixels at %.2f, %s\n", pane->id, pane->title.c_str(),
                        state.framebufferWidth, state.framebufferHeight, double(state.scale),
                        state.covered ? "covered" : "on screen");
        }
    }

    // What holds the footprint, as far as the program can count it.
    void counters() {
        const double megabyte = 1024.0 * 1024.0;
        std::printf("  Metal %+.1f MB (%.1f), heap %+.1f MB, windows the system lists %d, ids the main Ui holds %zu\n",
                    (double(toolui_demo::gpu_bytes()) - double(gpuAt)) / megabyte,
                    double(toolui_demo::gpu_bytes()) / megabyte, (double(heap_bytes()) - double(heapAt)) / megabyte,
                    toolui_demo::system_windows(), main.retained());
    }

    void cleanup() {
        others.reset();
        windows.reset();
        if (painter) {
            icons.release(*painter);
            glyphs.release(*painter);
        }
        painter.reset();
        Renderer::close_context();
        std::printf("closed down\n");
    }
};

}  // namespace

int main(int argc, char** argv) {
    Demo demo;
    for (int i = 1; i < argc; ++i) {
        if (std::strcmp(argv[i], "--stay") == 0) demo.stay = true;
        if (std::strcmp(argv[i], "--shots") == 0 && i + 1 < argc)
            demo.shots = fs::path_from_utf8(argv[++i]);  // on Windows argv is not UTF-8: no pictures there anyway
    }
    std::setvbuf(stdout, nullptr, _IONBF, 0);
    if (!demo.stay)
        std::thread([] {
            // A loop that stopped turning (no display at all) cannot run the script's own limit.
            std::this_thread::sleep_for(std::chrono::seconds(40));
            std::printf("nothing ran the frames for 40 s\n");
            std::_Exit(77);
        }).detach();
    AppDesc desc;
    desc.title = "ToolUI windows";
    desc.width = 900;
    desc.height = 600;
    desc.input = &demo.input;
    desc.init = [&] { demo.init(); };
    desc.frame = [&](double) { demo.frame(); };
    desc.needs_frame = [&] { return demo.needs(); };
    desc.cleanup = [&] { demo.cleanup(); };
    desc.exit_code = [&] { return demo.result; };
    return run_app(desc);
}
