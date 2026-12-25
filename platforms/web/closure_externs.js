/**
 * @fileoverview Names the page (platforms/web/shell.html) and the engine's JS share, for Closure Compiler (the web-playable
 * preset, CMake option FA_WEB_SIZE): Closure renames every property it cannot see used from outside, and a renamed
 * property breaks the page. The names the page sets on the module object or reads from it, the file-system call of the
 * pack, and the IME state the page looks at (window.faText.el, engine/platform/src/ime_web.cpp). A name the page starts to
 * use needs a line here. Not part of the build of any other player.
 * @externs
 */

/** @type {!Object} */
var faPageContract;

faPageContract.faFatal;     // Module.faFatal(message): the game cannot start
faPageContract.faBlocked;   // Module.faBlocked(message, address): export.web does not let the game run
faPageContract.faReady;     // Module.faReady(): the game draws, the loading screen goes away
faPageContract.writeFile;   // mod.FS.writeFile('/game.pak', ...) in preRun
faPageContract.canOwn;      // the { canOwn: true } option of that call: the file system keeps the buffer instead of copying it
faPageContract.faText;      // window.faText: the hidden input of the engine IME
faPageContract.el;          // window.faText.el

// The wasm exports the engine's EM_JS code calls as Module._name (engine/platform/src/*_web.cpp, sokol_audio): the glue sets
// them under quoted names, so the unquoted reads must not be renamed.
faPageContract._fa_web_save_restored;
faPageContract._fa_web_http_done;
faPageContract._fa_web_ws_ready;
faPageContract._fa_web_ime_event;
faPageContract._fa_web_xr_frame;
faPageContract._fa_web_lifecycle;
faPageContract._fa_web_secret_done;
faPageContract._fa_web_audio_pull;

// WebXR (platforms/web/webxr.js): the browser's names, which Closure's own externs do not have.
faPageContract.xr;
faPageContract.isSessionSupported;
faPageContract.requestSession;
faPageContract.end;
faPageContract.userActivation;
faPageContract.isActive;
faPageContract.featurePolicy;
faPageContract.permissionsPolicy;
faPageContract.allowsFeature;
faPageContract.devicechange;
faPageContract.makeXRCompatible;
faPageContract.isContextLost;
faPageContract.XRWebGLLayer;
faPageContract.fixedFoveation;
faPageContract.framebuffer;
faPageContract.framebufferWidth;
faPageContract.framebufferHeight;
faPageContract.getViewport;
faPageContract.updateRenderState;
faPageContract.requestReferenceSpace;
faPageContract.requestAnimationFrame;
faPageContract.boundsGeometry;
faPageContract.frameRate;
faPageContract.visibilityState;
faPageContract.environmentBlendMode;
faPageContract.inputSources;
faPageContract.inputSource;
faPageContract.removed;
faPageContract.getViewerPose;
faPageContract.getPose;
faPageContract.getJointPose;
faPageContract.views;
faPageContract.eye;
faPageContract.transform;
faPageContract.position;
faPageContract.orientation;
faPageContract.emulatedPosition;
faPageContract.projectionMatrix;
faPageContract.handedness;
faPageContract.targetRayMode;
faPageContract.hand;
faPageContract.gamepad;
faPageContract.gripSpace;
faPageContract.targetRaySpace;
faPageContract.profiles;
faPageContract.radius;
faPageContract.buttons;
faPageContract.value;
faPageContract.pressed;
faPageContract.touched;
faPageContract.axes;
faPageContract.hapticActuators;
faPageContract.vibrationActuator;
faPageContract.reset;
faPageContract.pulse;
faPageContract.playEffect;
faPageContract.detectedPlanes;
faPageContract.detectedMeshes;
faPageContract.planeSpace;
faPageContract.meshSpace;
faPageContract.polygon;
faPageContract.lastChangedTime;
faPageContract.semanticLabel;
faPageContract.vertices;
faPageContract.indices;
faPageContract.enabledFeatures;
faPageContract.depthSensing;
faPageContract.usagePreference;
faPageContract.dataFormatPreference;
faPageContract.depthUsage;
faPageContract.getDepthInformation;
faPageContract.getDepthInMeters;
faPageContract.requestLightProbe;
faPageContract.getLightEstimate;
faPageContract.probeSpace;
faPageContract.sphericalHarmonicsCoefficients;
faPageContract.primaryLightDirection;
faPageContract.primaryLightIntensity;
faPageContract.createAnchor;
faPageContract.trackedAnchors;
faPageContract.anchorSpace;
faPageContract.requestPersistentHandle;
faPageContract.restorePersistentAnchor;
faPageContract.deletePersistentAnchor;
faPageContract.delete;
faPageContract.XRRigidTransform;
faPageContract.x;
faPageContract.y;
faPageContract.z;
faPageContract.w;
