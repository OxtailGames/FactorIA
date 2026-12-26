#include "frame_strings.h"

#include "shell.h"

namespace fa::editor {

Json frame_strings() {
    return Json{{"editor",
                 {{"panel", frame_panel_strings(false)},
                  {"panelTip", frame_panel_strings(true)},
                  {"export", "Export"},
                  {"select", "Select"},
                  {"move", "Move"},
                  {"turn", "Turn"},
                  {"size", "Size"},
                  {"play", "Play"},
                  {"pause", "Pause"},
                  {"step", "Step"},
                  {"stop", "Stop"},
                  {"selectTip", "Select only: no handles in the viewport (Q)"},
                  {"moveTip", "Drag the arrows or the centre square to move the selection (W). Hold Ctrl to snap."},
                  {"turnTip", "Drag a ring to turn the selection (E). Hold Ctrl to snap to 15 degrees."},
                  {"sizeTip", "Drag a handle or the centre box to size the selection (R). Hold Ctrl to snap to 0.1."},
                  {"exportTip", "Package the game for Windows, macOS, Linux, Android or iOS"},
                  {"playTip", "Snapshot the scene and run the game (F5 toggles Play/Stop)"},
                  {"pauseTip", "Pause the simulation (F6)"},
                  {"stopTip", "Stop and restore the scene as it was before Play"},
                  {"scriptTip", "Show the script errors in the Console"},
                  {"panels", "Panels"},
                  {"panelsTip", "Open a panel, bring it to the front or close it"},
                  {"findPanel", "Find a panel"},
                  {"resetLayout", "Reset layout"},
                  {"resetLayoutTip", "Put every panel back where it was on the first start"},
                  {"more", "More"},
                  {"moreTip", "The buttons the window has no room for"},
                  {"ask",
                   {{"field", "Find or ask"},
                    {"placeholder", "Find anything or ask the AI ({keys})"},
                    {"tip", "Panels, actions, objects of the open scene and files of the project. The last row hands "
                            "what you typed to the AI Assistant, which sends it when you press Enter there."},
                    {"panels", "Panels"},
                    {"actions", "Actions"},
                    {"objects", "Objects in the scene"},
                    {"files", "Files"},
                    {"assistant", "AI Assistant"},
                    {"ai", "Ask the AI Assistant: {text}"},
                    {"goneObject", "That object is not in the scene any more."},
                    {"goneFile", "That file is not in the project any more."},
                    {"goneAction", "That action is not there any more."},
                    {"off", "It cannot be done right now."},
                    {"running", "The game is running already"},
                    {"notRunning", "The game is not running"},
                    {"toolbar", "Toolbar"}}},
                  {"view",
                   {{"button", "View"},
                    {"perspective", "Perspective"},
                    {"front", "Front"},
                    {"side", "Side"},
                    {"top", "Top"},
                    {"tip", "What the scene shows: helpers, camera presets, framing and views of the renderer"},
                    {"freeCamera", "Free camera"},
                    {"gameCamera", "Game camera"},
                    {"inPlay", "Play, paused too, always shows the game's camera. Stop gives the free camera back."},
                    {"freeTip", "You are looking through the editor's own camera. Click to go back to the game's."},
                    {"gameTip", "You are looking through the game's camera. Click for the editor's own, or just move: "
                                "right drag looks (WASD and Q/E fly, Shift faster, wheel sets the speed), middle drag "
                                "or Space+drag pans, Alt+drag orbits, the wheel zooms at the pointer, F frames the "
                                "selection."},
                    {"putCamera", "Put game camera here"},
                    {"putTip", "Move the game's camera to where you are looking (one Undo step)"},
                    {"putTipFollow", "Move the game's camera to where you are looking (one Undo step). It has a "
                                     "FollowCamera: when you Play it moves back to its target."},
                    {"frameSelection", "Frame selection"},
                    {"nothingSelected", "Nothing is selected"},
                    {"frameScene", "Frame scene"},
                    {"hud", "Game HUD over the free camera"},
                    {"hudTip", "The HUD is drawn flat over the free view, or left out"},
                    {"trackpad", "Two-finger scroll pans (trackpad)"},
                    {"trackpadTip", "Scroll pans the view and Ctrl+scroll zooms. Off: the scroll wheel zooms."},
                    {"colliders", "Show colliders"},
                    {"joints", "Show joints"},
                    {"probes", "Show light probes"},
                    {"probesTip", "Draws the probes of every LightProbeGroup in the 3D viewport (a sphere coloured by "
                                  "the light it baked, grey before a bake or after the group was edited, a red cross "
                                  "inside geometry); LightProbeGroup.showGizmo hides one group. The Lightmap panel's "
                                  "\"Show probes\" is the same switch"},
                    {"navmesh", "Show navmesh"},
                    {"navmeshTip", "Draws the walkable cells of every NavMesh3D (green; red where a moving obstacle "
                                   "blocks; blue on a walkable moving body) and its off-mesh links (yellow lines), the "
                                   "ground nav.findPath walks on"},
                    {"overlay", "Selection overlay"},
                    {"effects", "Animate effects in edit view"},
                    {"effectsTip", "SpriteFx's effects that move on their own (wave, wobble, glitch, hologram, wind) "
                                   "run in the edit view on the editor's own clock, so you see them while you tune "
                                   "them. Off: they stand at time 0 until you press Play. Nothing in the scene "
                                   "changes, and Play uses the game's clock. With the system's reduce motion on the "
                                   "moving effects stay still and this clock is not used."},
                    {"viewportView", "Viewport view"}}},
                  {"settings",
                   {{"title", "Interface settings"},
                    {"done", "Done"},
                    {"theme", "Theme"},
                    {"themeSystem", "As the system"},
                    {"themeDark", "Dark"},
                    {"themeLight", "Light"},
                    {"themeTip", "The colours of the toolbar, the tabs, the menus and the fields of the frame"},
                    {"themeNote", "The panels that are not redrawn yet stay dark."},
                    {"scale", "Scale"},
                    {"names", "Names beside icons"},
                    {"namesTip", "Off: Select, Move, Turn, Size, Export, Panels and the tabs behind show only an icon"},
                    {"motion", "Reduce motion"},
                    {"motionTip", "Nothing slides or fades in the interface. The system's own setting counts too."},
                    {"playFull", "Play takes the whole window"},
                    {"playFullTip", "Play shows the game alone, with Pause and Stop over it"},
                    {"onDemand", "Draw only when needed"},
                    {"onDemandTip", "The editor draws a frame when something changes: your input, a command of the "
                                    "AI, a running game, an animation. The rest of the time it sleeps, which saves "
                                    "battery. Off: a frame on every refresh of the display."}}},
                  {"quick",
                   {{"name", "Find or ask"},
                    {"placeholder", "Find a panel, an action, an object or a file, or ask the AI"},
                    {"panels", "Panels"},
                    {"actions", "Actions"},
                    {"objects", "Objects"},
                    {"files", "Files"},
                    {"askGroup", "Assistant"},
                    {"ask", "Ask the AI Assistant"}}}}}};
}

}  // namespace fa::editor
