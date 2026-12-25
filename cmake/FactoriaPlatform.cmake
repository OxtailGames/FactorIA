# Detects the target platform and picks the sokol graphics backend.
#   FA_PLATFORM      windows | macos | ios | android | linux | web
#   FA_VISIONOS      ON for visionOS (-DCMAKE_SYSTEM_NAME=visionOS), which builds as "ios" (UIKit, Metal, the same
#                    files and settings) plus the `_visionos` sources (docs/EXPORTING.md, "Apple Vision Pro")
#   FA_DESKTOP       ON for windows/macos/linux
#   FA_SOKOL_BACKEND SOKOL_D3D11 | SOKOL_METAL | SOKOL_GLCORE | SOKOL_GLES3 | SOKOL_WGPU
# Override the backend with -DFA_GFX_BACKEND=GLCORE (etc.) for debugging.

set(FA_VISIONOS OFF)
if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
    set(FA_PLATFORM ios)
elseif(CMAKE_SYSTEM_NAME STREQUAL "visionOS")
    set(FA_PLATFORM ios)
    set(FA_VISIONOS ON)
elseif(APPLE)
    set(FA_PLATFORM macos)
elseif(ANDROID)
    set(FA_PLATFORM android)
elseif(WIN32)
    set(FA_PLATFORM windows)
elseif(EMSCRIPTEN)
    set(FA_PLATFORM web)
else()
    set(FA_PLATFORM linux)
endif()

if(FA_PLATFORM STREQUAL "windows" OR FA_PLATFORM STREQUAL "macos" OR FA_PLATFORM STREQUAL "linux")
    set(FA_DESKTOP ON)
else()
    set(FA_DESKTOP OFF)
endif()

if(DEFINED FA_GFX_BACKEND)
    set(FA_SOKOL_BACKEND SOKOL_${FA_GFX_BACKEND})
elseif(FA_PLATFORM STREQUAL "windows")
    set(FA_SOKOL_BACKEND SOKOL_D3D11)
elseif(FA_PLATFORM STREQUAL "macos" OR FA_PLATFORM STREQUAL "ios")
    set(FA_SOKOL_BACKEND SOKOL_METAL)
elseif(FA_PLATFORM STREQUAL "android" OR FA_PLATFORM STREQUAL "web")
    set(FA_SOKOL_BACKEND SOKOL_GLES3)
else()
    set(FA_SOKOL_BACKEND SOKOL_GLCORE)
endif()

if(FA_PLATFORM STREQUAL "web")
    # The engine throws fa::CommandError inside command handlers: WebAssembly exceptions (native, fast, in every current
    # browser) instead of Emscripten's default of none. Compile and link flags have to agree, for the externals too.
    add_compile_options(-fwasm-exceptions)
    add_link_options(-fwasm-exceptions)
endif()

if(FA_PLATFORM STREQUAL "windows")
    # Executables reserve 8 MB of stack for the main thread (and for threads started without a size), as Linux and macOS
    # give it, instead of Windows's 1 MB: a game script then recurses as deep on every desktop (a script runtime's call
    # stack limit fits the stack of its thread, fa/core/thread_stack.h). Only the reservation grows; Windows commits the
    # pages as the stack reaches them.
    if(MSVC)
        add_link_options($<$<STREQUAL:$<TARGET_PROPERTY:TYPE>,EXECUTABLE>:/STACK:8388608>)
    else()
        add_link_options($<$<STREQUAL:$<TARGET_PROPERTY:TYPE>,EXECUTABLE>:-Wl,--stack,8388608>)
    endif()
endif()

message(STATUS "FactorIA: platform=${FA_PLATFORM} visionos=${FA_VISIONOS} gfx=${FA_SOKOL_BACKEND} desktop=${FA_DESKTOP}")
