// The visionOS app of a game: SwiftUI's part, which only the app can do. A flat game gets a window and a game for the
// headset an immersive space; Info.plist says which one opens (UIApplicationPreferredDefaultSceneSessionRole). The game
// itself is the engine's (engine/platform/src/app_visionos.mm, through fa/platform/visionos_shell.h).
import CompositorServices
import GameController
import SwiftUI

struct FactoriaLayerConfiguration: CompositorLayerConfiguration {
    func makeConfiguration(capabilities: LayerRenderer.Capabilities,
                           configuration: inout LayerRenderer.Configuration) {
        let foveation = fa_visionos_foveation() && capabilities.supportsFoveation
        configuration.isFoveationEnabled = foveation
        let options: LayerRenderer.Capabilities.SupportedLayoutsOptions = foveation ? [.foveationEnabled] : []
        // One texture with a slice an eye where the device can, else one texture an eye: the eyes' copy does both.
        let layouts = capabilities.supportedLayouts(options: options)
        configuration.layout = layouts.contains(.layered) ? .layered : .dedicated
        configuration.colorFormat = .bgra8Unorm_srgb
        configuration.depthFormat = .depth32Float
    }
}

struct FactoriaGameView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { fa_visionos_make_view() }
    func updateUIView(_ view: UIView, context: Context) {}
}

@main
struct FactoriaApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var immersion: any ImmersionStyle

    init() {
        fa_visionos_start()
        _immersion = State(initialValue: fa_visionos_mixed() ? .mixed : .full)
    }

    var body: some Scene {
        WindowGroup {
            // Without this the system turns a controller's presses into pinches at whatever the player looks at. Only a
            // view can declare it, so it covers the window: an immersive space's CompositorLayer is not a view, and a
            // headset game opens that space alone (docs/EXPORTING.md says so).
            FactoriaGameView().ignoresSafeArea().handlesGameControllerEvents(matching: .gamepad)
        }
        .defaultSize(width: CGFloat(fa_visionos_window_width()), height: CGFloat(fa_visionos_window_height()))
        .onChange(of: scenePhase) { _, phase in
            fa_visionos_scene_phase(phase == .background ? 0 : phase == .inactive ? 1 : 2)
        }

        ImmersiveSpace(id: "game") {
            CompositorLayer(configuration: FactoriaLayerConfiguration()) { renderer in
                fa_visionos_render(renderer)
            }
        }
        .immersionStyle(selection: $immersion, in: .mixed, .full)
    }
}
