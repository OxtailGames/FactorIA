{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "metal_macos",
  "params": [
    "reflection",
    "refraction",
    "size",
    "strength",
    "tint",
    "waveAmplitude",
    "waveLength",
    "waveSpeed"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _174 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _174;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float reflection;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float refraction;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float2 size;\n    float fa_pad6;\n    float fa_pad7;\n    float strength;\n    float fa_pad8;\n    float fa_pad9;\n    float fa_pad10;\n    float4 tint;\n    float waveAmplitude;\n    float fa_pad11;\n    float fa_pad12;\n    float fa_pad13;\n    float waveLength;\n    float fa_pad14;\n    float fa_pad15;\n    float fa_pad16;\n    float waveSpeed;\n    float fa_pad17;\n    float fa_pad18;\n    float fa_pad19;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1161 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1171 = _1161 + float3(dot(_1161, _1161.yzx + float3(33.3300018310546875)));\n    return fract((_1171.x + _1171.y) * _1171.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, thread float2& world_xy, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float& fa_fx_time, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1255 = int(fa_fx_v + 0.5);\n    int t = _1255;\n    int param = _1255;\n    float4 _1259 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1264 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1269 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1276 = int(_1259.x + 0.5);\n    fa_fx_mask = _1276;\n    fa_fx_grain = _1259.z;\n    fa_fx_time = _1259.w;\n    fa_fx_upp = _1269.xy;\n    float2 cell = float2(0.0);\n    float2 _1294 = _1264.xy;\n    float2 lo = _1294;\n    float2 _1297 = _1264.zw;\n    float2 hi = _1297;\n    if (_1259.y > 0.5)\n    {\n        float2 _1312 = floor(((uv - _1294) / _1297) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1312;\n        float2 _1319 = _1294 + (_1312 * _1297);\n        lo = _1319;\n        hi = _1319 + _1269.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1276 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1276 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1276 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1276 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1276 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1276 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1276 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1276 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1467 = (_1276 & 256) != 0;\n    if (_1467)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1276 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1491 = (_1276 & 1024) != 0;\n    if (_1491)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1503 = (_1276 & 2048) != 0;\n    if (_1503)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1515 = (_1276 & 4096) != 0;\n    if (_1515)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1276 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1276 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1276 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1276 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1594 = (_1276 & 131072) != 0;\n    if (_1594)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1276 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1623 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1503)\n        {\n            float _1641 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            float2 _1646 = (lo + hi) * 0.5;\n            p = _1646 + ((p - _1646) * float2(1.0 / _1641, _1641));\n        }\n        if (_1594)\n        {\n            float _1666;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1666 = 1.0 - _1623.y;\n            }\n            else\n            {\n                _1666 = _1623.y;\n            }\n            float _1676 = fast::clamp(_1666, 0.0, 1.0);\n            float2 _4514 = p;\n            _4514.x = _4514.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1676) * _1676) * fa_fx_upp.x);\n            p = _4514;\n        }\n        if (_1491)\n        {\n            float2 _1717 = (p - lo) / fa_fx_upp;\n            float _1722 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _1728 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1717.y * _1722) + _1728), fa_fx_wave.y * sin((_1717.x * _1722) + _1728)) * fa_fx_upp);\n        }\n        if (_1467)\n        {\n            float _1773 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1780 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            float2 param_31 = float2(_1773, _1780);\n            float2 param_32 = float2(_1773 + 37.0, _1780 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4523 = p;\n                _4523.x = _4523.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4523;\n            }\n        }\n        if (_1515)\n        {\n            float2 _1826 = (p - lo) / fa_fx_upp;\n            float2 _1832 = (hi - lo) / fa_fx_upp;\n            float2 _1851 = lo + ((floor((floor(_1826 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _1854 = _1826.x;\n            bool _1855 = _1854 >= 0.0;\n            bool _1861;\n            if (_1855)\n            {\n                _1861 = _1826.y >= 0.0;\n            }\n            else\n            {\n                _1861 = _1855;\n            }\n            bool _1869;\n            if (_1861)\n            {\n                _1869 = _1854 <= _1832.x;\n            }\n            else\n            {\n                _1869 = _1861;\n            }\n            bool _1877;\n            if (_1869)\n            {\n                _1877 = _1826.y <= _1832.y;\n            }\n            else\n            {\n                _1877 = _1869;\n            }\n            float2 _1879;\n            if (_1877)\n            {\n                float2 _1885 = fa_fx_upp * 0.5;\n                _1879 = fast::clamp(_1851, lo + _1885, hi - _1885);\n            }\n            else\n            {\n                _1879 = _1851;\n            }\n            p = _1879;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _1901 = tex.sample(smp, p, level(0.0));\n    float3 param = _1901.xyz;\n    float param_1 = xform.y;\n    float3 _1908 = fa_tex_fix(param, param_1);\n    return float4(_1908, _1901.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _1920 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1926 = _1920.x;\n    bool _1928 = p.x >= (fa_fx_lo.x - _1926);\n    bool _1939;\n    if (_1928)\n    {\n        _1939 = p.y >= (fa_fx_lo.y - _1920.y);\n    }\n    else\n    {\n        _1939 = _1928;\n    }\n    bool _1950;\n    if (_1939)\n    {\n        _1950 = p.x <= (fa_fx_hi.x + _1926);\n    }\n    else\n    {\n        _1950 = _1939;\n    }\n    bool _1961;\n    if (_1950)\n    {\n        _1961 = p.y <= (fa_fx_hi.y + _1920.y);\n    }\n    else\n    {\n        _1961 = _1950;\n    }\n    return _1961;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4537 = t;\n        _4537.w = 0.0;\n        t = _4537;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1988 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1992 = fa_fx_p - _1988;\n        float2 param_2 = _1992;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform);\n        float2 _1998 = fa_fx_p + _1988;\n        float2 param_3 = _1998;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform);\n        float2 param_4 = _1992;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4539 = tr;\n            _4539.w = 0.0;\n            tr = _4539;\n        }\n        float2 param_5 = _1998;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4541 = tb;\n            _4541.w = 0.0;\n            tb = _4541;\n        }\n        float _2027 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _2048;\n        if (_2027 > 9.9999997473787516355514526367188e-06)\n        {\n            _2048 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_2027);\n        }\n        else\n        {\n            _2048 = t.xyz;\n        }\n        t = float4(_2048, _2027);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2073;\n        if (xform.x > 0.5)\n        {\n            float3 param_6 = fast::max(t.xyz, float3(0.0));\n            float3 _2080 = fa_linear_to_srgb(param_6);\n            _2073 = _2080;\n        }\n        else\n        {\n            _2073 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2095 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2095; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2119 = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n            float3 param_9 = _2119.xyz;\n            float3 _2134 = scene_rgb(param_9, xform);\n            res = mix(res, _2134, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2073, fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp).xyz))) * _2119.w) * fa_fx_pal_h.x));\n        }\n        float4 _4553 = t;\n        _4553.x = res.x;\n        _4553.y = res.y;\n        _4553.z = res.z;\n        t = _4553;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2161 = t;\n        float3 _2184 = ((_2161.xyz * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), _2161.xyz) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), _2161.xyz) * (1.0 - fa_fx_hue.x)));\n        float4 _4560 = _2161;\n        _4560.x = _2184.x;\n        _4560.y = _2184.y;\n        _4560.z = _2184.z;\n        t = _4560;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _709 = tex.sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2196;\n    if (fa_fx_v > 0.5)\n    {\n        _2196 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2196 = tex_color(param, tex, smp, xform);\n    }\n    return _2196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _748, sampler light_smp, thread float2& world_xy, texture2d<float> fx_gi_tex)\n{\n    float2 _3014 = (world_xy * _748.gi_xf.xy) + _748.gi_xf.zw;\n    float4 _3021 = fx_gi_tex.sample(light_smp, _3014, level(0.0));\n    float _3024 = _3014.x;\n    bool _3025 = _3024 >= 0.0;\n    bool _3031;\n    if (_3025)\n    {\n        _3031 = _3014.y >= 0.0;\n    }\n    else\n    {\n        _3031 = _3025;\n    }\n    bool _3037;\n    if (_3031)\n    {\n        _3037 = _3024 <= 1.0;\n    }\n    else\n    {\n        _3037 = _3031;\n    }\n    bool _3043;\n    if (_3037)\n    {\n        _3043 = _3014.y <= 1.0;\n    }\n    else\n    {\n        _3043 = _3037;\n    }\n    bool _3050;\n    if (_3043)\n    {\n        _3050 = _3021.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3050 = _3043;\n    }\n    float3 _3051;\n    if (_3050)\n    {\n        _3051 = (_3021.xyz / float3(_3021.w)) * _748.gi_p.x;\n    }\n    else\n    {\n        _3051 = float3(0.0);\n    }\n    return _3051;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _200 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = precise::atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = fast::min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = precise::atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = fast::min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    float2 c = float2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = fast::clamp(_594, float2(0.001953125), float2(0.998046875));\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _748, sampler light_smp, texture2d<float> fx_cookie_tex)\n{\n    if (_748.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _748.light_cookie[i];\n    float4 param_1 = _748.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2989 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2989.xy, level(0.0));\n    return cookie_value(param_3) * _2989.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, constant quad_fs_params& _748, sampler light_smp, thread float4& gl_FragCoord, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _3073 = _748.lit.y > 0.5;\n    if (_3073)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _748.normal_uv.xy) + _748.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _3097 = fa_tex_fix(param, param_1);\n        float3 _3100 = (_3097 * 2.0) - float3(1.0);\n        float _3107 = cos(params.y);\n        float _3109 = sin(params.y);\n        n = fast::normalize(float3((float2(_3107, _3109) * _3100.x) + ((float2(-_3109, _3107) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3100.y), fast::max(_3100.z, 0.0500000007450580596923828125)));\n    }\n    bool _3142 = !_3073;\n    bool _3148;\n    if (_3142)\n    {\n        _3148 = _748.lit.z > 0.5;\n    }\n    else\n    {\n        _3148 = _3142;\n    }\n    float3 _3151;\n    if (_3148)\n    {\n        _3151 = _748.flat_ambient.xyz;\n    }\n    else\n    {\n        _3151 = _748.ambient.xyz;\n    }\n    float3 total = _3151;\n    if (_748.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_748, light_smp, world_xy, fx_gi_tex);\n    }\n    bool _3176;\n    if (_3148)\n    {\n        _3176 = _748.lit.z < 1.5;\n    }\n    else\n    {\n        _3176 = _3148;\n    }\n    if (_3176)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _748.light_map.xy), level(0.0)).xyz * _748.light_map.z);\n    }\n    float3 l;\n    float _3302;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3213;\n        if (!_3148)\n        {\n            _3213 = float(i) >= _748.lit.x;\n        }\n        else\n        {\n            _3213 = _3148;\n        }\n        if (_3213)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_748.light_pos[i].w < 0.0)\n        {\n            l = _748.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3239 = _748.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3239) / fast::max(_748.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _748.light_color[i].w);\n            float3 _3258 = float3(_3239, _748.light_pos[i].z);\n            l = _3258 / float3(fast::max(length(_3258), 9.9999997473787516355514526367188e-05));\n            if (_748.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _748.light_shadow_v[i].x;\n                float param_3 = _748.light_shadow_v[i].y;\n                float2 param_4 = -_3239;\n                float param_5 = _748.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3239;\n            att *= cookie_att(param_6, param_7, _748, light_smp, fx_cookie_tex);\n        }\n        if (_3073)\n        {\n            _3302 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3302 = 1.0;\n        }\n        total += (_748.light_color[i].xyz * (att * _3302));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3552 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3556 = uv * _3552;\n    float _3562 = _3552.x;\n    float _3564 = _3552.y;\n    float _3566 = fast::clamp(shape_rs.x, 0.0, fast::min(_3562, _3564));\n    float2 _3577 = (abs(_3556) - _3552) + float2(_3566);\n    float d = (length(fast::max(_3577, float2(0.0))) + fast::min(fast::max(_3577.x, _3577.y), 0.0)) - _3566;\n    float ax = params.y;\n    bool _3598 = params.y > 15.0;\n    if (_3598)\n    {\n        ax -= 20.0;\n    }\n    float _3609;\n    if (ax <= (-1.5))\n    {\n        _3609 = (-2.0) - ax;\n    }\n    else\n    {\n        _3609 = 0.0;\n    }\n    if (_3609 > 0.0)\n    {\n        float _3623 = _3609 * 0.5;\n        d = abs(d + _3623) - _3623;\n    }\n    float _3631 = fwidth(d);\n    float _3632 = fast::max(_3631, 9.9999997473787516355514526367188e-05);\n    float _3642 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3632)), 0.0, 1.0);\n    float _3647;\n    if (shape_rs.y > _3632)\n    {\n        _3647 = (_3642 * _3642) * (3.0 - (2.0 * _3642));\n    }\n    else\n    {\n        _3647 = _3642;\n    }\n    float4 c = color;\n    bool _3667 = (_3609 <= 0.0) && (ax > (-0.5));\n    if (_3667)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3681 = cos(ax);\n            float _3683 = sin(ax);\n            g = ((dot(_3556, float2(_3681, _3683)) / fast::max((abs(_3681) * _3562) + (abs(_3683) * _3564), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3598)\n        {\n            float4 _3726 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _3726;\n            float3 param = _3726.xyz;\n            float param_1 = xform.y;\n            float3 _3733 = fa_tex_fix(param, param_1);\n            float4 _4624 = c;\n            _4624.x = _3733.x;\n            _4624.y = _3733.y;\n            _4624.z = _3733.z;\n            c = _4624;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3745 = scene_rgb(param_2, xform);\n            float4 _3770 = mix(float4(color.xyz * color.w, color.w), float4(_3745 * color2.w, color2.w), float4(g));\n            float _3772 = _3770.w;\n            float3 _3774;\n            if (_3772 > 9.9999997473787516355514526367188e-06)\n            {\n                _3774 = _3770.xyz / float3(_3772);\n            }\n            else\n            {\n                _3774 = color.xyz;\n            }\n            c = float4(_3774, _3772);\n        }\n    }\n    float4 _4633 = c;\n    _4633.w = _4633.w * _3647;\n    c = _4633;\n    if (_3667 || (shape_rs.y > 0.0))\n    {\n        float _3815 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3824 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3824 + float3(_3815 * 0.0039215688593685626983642578125);\n            float3 _3830 = fa_srgb_to_linear(param_4);\n            float4 _4636 = c;\n            _4636.x = _3830.x;\n            _4636.y = _3830.y;\n            _4636.z = _3830.z;\n            c = _4636;\n        }\n        else\n        {\n            float4 _3840 = c;\n            float3 _3843 = _3840.xyz + float3(_3815 * 0.0039215688593685626983642578125);\n            float4 _4643 = _3840;\n            _4643.x = _3843.x;\n            _4643.y = _3843.y;\n            _4643.z = _3843.z;\n            c = _4643;\n        }\n        float4 _4648 = c;\n        _4648.w = fast::clamp(_4648.w + ((_3815 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4648.w)), 0.0, 1.0);\n        c = _4648;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _748, sampler light_smp, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, thread float2& params)\n{\n    float2 _3339 = float2(_748.fx_rim_uv.x, 0.0);\n    float4 _3341 = tex.sample(smp, (fa_fx_p - _3339));\n    float _3342 = _3341.w;\n    float4 _3352 = tex.sample(smp, (fa_fx_p + _3339));\n    float _3353 = _3352.w;\n    float2 _3361 = float2(0.0, _748.fx_rim_uv.y);\n    float4 _3363 = tex.sample(smp, (fa_fx_p - _3361));\n    float _3364 = _3363.w;\n    float4 _3374 = tex.sample(smp, (fa_fx_p + _3361));\n    float _3375 = _3374.w;\n    float _3390 = _3342 - _3353;\n    float _3393 = _3375 - _3364;\n    float _3403 = cos(params.y);\n    float _3405 = sin(params.y);\n    float2 _3431 = ((float2(_3403, _3405) * _3390) + ((float2(-_3405, _3403) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3393)) / float2(fast::max(length(float2(_3390, _3393)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _748.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_748.light_pos[i].w < 0.0)\n        {\n            to_l = _748.light_pos[i].xy / float2(fast::max(length(_748.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3477 = _748.light_pos[i].xy - world_xy;\n            float _3480 = length(_3477);\n            att = powr(fast::clamp(1.0 - (_3480 / fast::max(_748.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _748.light_color[i].w);\n            to_l = _3477 / float2(fast::max(_3480, 9.9999997473787516355514526367188e-05));\n            if (_748.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _748.light_shadow_v[i].x;\n                float param_1 = _748.light_shadow_v[i].y;\n                float2 param_2 = -_3477;\n                float param_3 = _748.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3477;\n            att *= cookie_att(param_4, param_5, _748, light_smp, fx_cookie_tex);\n        }\n        sum += (_748.light_color[i].xyz * (att * fast::max(dot(_3431, to_l), 0.0)));\n    }\n    return (sum * _748.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3342, _3353), fast::min(_3364, _3375))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(constant quad_fs_params& _748, thread float4& gl_FragCoord)\n{\n    float2 _799 = gl_FragCoord.xy * _748.fa_target.xy;\n    float _803 = _799.y;\n    return float2(_799.x, mix(_803, 1.0 - _803, _748.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, constant quad_fs_params& _748, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _839 = base_mode < 0.5;\n    bool _850;\n    if (!_839)\n    {\n        _850 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _850 = _839;\n    }\n    float _851;\n    if (_850)\n    {\n        _851 = shape_half.x;\n    }\n    else\n    {\n        _851 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(_748, gl_FragCoord), _748.fa_time.x, base_mode, float4(0.0), _851 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_scene_color(thread const float2& uv, constant quad_fs_params& _748, texture2d<float> fa_scene_tex, sampler light_smp)\n{\n    if (_748.fa_scene.x <= 0.0)\n    {\n        return float4(0.0);\n    }\n    float2 _768 = (uv * _748.fa_scene.xy) + _748.fa_scene.zw;\n    float _770 = _768.y;\n    _768.y = mix(_770, 1.0 - _770, _748.fa_target.z);\n    return fa_scene_tex.sample(light_smp, fast::clamp(_768, float2(0.0), float2(1.0)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, constant quad_fs_params& _748, texture2d<float> fa_scene_tex, sampler light_smp, constant fa_material& _866)\n{\n    float2 param = i.screen_uv + (float2(_866.refraction + _866.strength, 0.0) * _748.fa_target.xy);\n    s.color = float4(mix(fa_scene_color(param, _748, fa_scene_tex, light_smp).xyz, _866.tint.xyz, float3(_866.tint.w)), 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _956 = p.x >= lo.x;\n    bool _964;\n    if (_956)\n    {\n        _964 = p.y >= lo.y;\n    }\n    else\n    {\n        _964 = _956;\n    }\n    bool _972;\n    if (_964)\n    {\n        _972 = p.x <= hi.x;\n    }\n    else\n    {\n        _972 = _964;\n    }\n    bool _980;\n    if (_972)\n    {\n        _980 = p.y <= hi.y;\n    }\n    else\n    {\n        _980 = _972;\n    }\n    return _980 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1185 = floor(p);\n    float2 _1188 = fract(p);\n    float2 _1197 = (_1188 * _1188) * (float2(3.0) - (_1188 * 2.0));\n    float2 param = _1185;\n    float2 param_1 = _1185 + float2(1.0, 0.0);\n    float _1208 = _1197.x;\n    float2 param_2 = _1185 + float2(0.0, 1.0);\n    float2 param_3 = _1185 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1208), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1208), _1197.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _989 = float((i % 3) - 1);\n    float2 d = float2(_989, float((i / 3) - 1));\n    bool _997 = _989 != 0.0;\n    bool _1003;\n    if (_997)\n    {\n        _1003 = d.y != 0.0;\n    }\n    else\n    {\n        _1003 = _997;\n    }\n    if (_1003 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _1065;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1034 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1034;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1034) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1063 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _1065 = fast::min(m, _1063);\n            }\n            else\n            {\n                _1065 = fast::max(m, _1063);\n            }\n            m = _1065;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    float _1086 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1102 = (radius * float(k)) / _1086;\n        float _1109 = 1.0 - (float(k - 1) / _1086);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1102) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1109 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return (s / (4.0 * (_1086 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float& fa_fx_time, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2220 = fa_fx_p - fa_fx_lo;\n    float2 _2225 = _2220 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2229 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2230 = fa_fx_lo - _2229;\n    float2 _2235 = fa_fx_hi + _2229;\n    bool _2243 = fa_fx_p.x >= _2230.x;\n    bool _2251;\n    if (_2243)\n    {\n        _2251 = fa_fx_p.y >= _2230.y;\n    }\n    else\n    {\n        _2251 = _2243;\n    }\n    bool _2259;\n    if (_2251)\n    {\n        _2259 = fa_fx_p.x <= _2235.x;\n    }\n    else\n    {\n        _2259 = _2251;\n    }\n    bool _2267;\n    if (_2259)\n    {\n        _2267 = fa_fx_p.y <= _2235.y;\n    }\n    else\n    {\n        _2267 = _2259;\n    }\n    bool inside = _2267;\n    bool _2269 = !_2267;\n    bool _2275;\n    if (_2269)\n    {\n        _2275 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2275 = _2269;\n    }\n    if (_2275)\n    {\n        float2 _2282 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2282;\n        bool _2287 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2296;\n        if (!_2287)\n        {\n            float2 param_1 = fa_fx_p + _2282;\n            _2296 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2296 = _2287;\n        }\n        inside = _2296;\n    }\n    float _2299;\n    if (inside)\n    {\n        _2299 = c.w;\n    }\n    else\n    {\n        _2299 = 0.0;\n    }\n    float alpha = _2299;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2230;\n    float2 param_4 = _2235;\n    float _2316 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2220) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2359 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2366 = smoothstep(_2359, _2359 + 0.0199999995529651641845703125, n);\n        float _2370 = _2359 + fa_fx_dis_b.x;\n        alpha *= _2366;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2390 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2390, float3(((1.0 - smoothstep(_2370, _2370 + 0.0199999995529651641845703125, n)) * _2366) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2429 = ((dot(_2225 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2440 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2446 = smoothstep(_2440, _2440 + 0.0199999995529651641845703125, _2429);\n        float _2450 = _2440 + fa_fx_burn_c.x;\n        alpha *= _2446;\n        float3 _2489 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2493 = scene_rgb(param_7, xform);\n        float3 _2496 = mix(_2489, _2493, float3((((1.0 - smoothstep(_2450, _2450 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2429)) * _2446) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2496;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2501 = scene_rgb(param_8, xform);\n        rgb = mix(_2496, _2501, float3(((1.0 - smoothstep(_2450, _2450 + 0.0199999995529651641845703125, _2429)) * _2446) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2518 = cos(fa_fx_grad_b.w);\n        float _2521 = sin(fa_fx_grad_b.w);\n        float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2225 - float2(0.5), float2(_2518, _2521)) / ((abs(_2518) + abs(_2521)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        float3 _2549 = scene_rgb(param_9, xform);\n        rgb = mix(rgb, _2549, float3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2586 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2605 = scene_rgb(param_11, xform);\n        rgb = mix(rgb, ((_2605 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2586))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2586), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2230;\n        float2 param_14 = _2235;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2664 = scene_rgb(param_19, xform);\n        rgb = mix(rgb, _2664, float3((_2316 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2683 = scene_rgb(param_20, xform);\n        rgb = mix(rgb, _2683, float3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2716 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2722 = 0.5 * _2716;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2740 = scene_rgb(param_21, xform);\n        rgb = mix(rgb, _2740, float3((1.0 - smoothstep(0.0, _2722, abs(((dot(_2225 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2716, 1.0 + _2722, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2751 = color.w * fade;\n    float4 acc = float4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2770 = int(fa_fx_shad_b.w + 0.5);\n        float2 _2774 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2774;\n        float2 param_23 = _2230;\n        float2 param_24 = _2235;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp);\n        for (int i = 0; i < _2770; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            float2 param_27 = _2774 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2230;\n            float2 param_29 = _2235;\n            s += fa_fx_a(param_27, param_28, param_29, tex, smp);\n        }\n        float _2826 = ((s / (2.0 + float(_2770))) * fa_fx_shad_a.w) * _2751;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2830 = scene_rgb(param_30, xform);\n        acc = float4(_2830 * _2826, _2826);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2230;\n        float2 param_33 = _2235;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2866 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp) * fa_fx_glow_a.w, 0.0, 1.0) * _2751;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2870 = scene_rgb(param_37, xform);\n        acc = float4(_2870 * _2866, _2866) + (acc * (1.0 - _2866));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2230;\n        float2 param_40 = _2235;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2915 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp) * (1.0 - _2316)) * fa_fx_outl_a.w) * _2751;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2919 = scene_rgb(param_45, xform);\n        acc = float4(_2919 * _2915, _2915) + (acc * (1.0 - _2915));\n    }\n    float4 _2940 = acc;\n    float4 _2944 = float4(rgb * alpha, alpha) + (_2940 * (1.0 - alpha));\n    acc = _2944;\n    float3 _2948;\n    if (_2944.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2948 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _2948 = rgb;\n    }\n    return float4(_2948, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _748 [[buffer(1)]], constant fa_material& _866 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_scene_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    bool _3865 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float fa_fx_time;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_3865)\n    {\n        fa_fx_begin(in.uv, in.world_xy, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_grain, fa_fx_time, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _3877 = in.params.x > 31.5;\n    if (_3877)\n    {\n        mode -= 32.0;\n    }\n    float _3885 = mode;\n    bool _3887 = _3885 > 15.5;\n    if (_3887)\n    {\n        mode -= 16.0;\n    }\n    float _3895 = mode;\n    bool _3897 = _3895 > 7.5;\n    if (_3897)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_3887)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_tex, shadow_smp, smp, in.xform, _748, light_smp, gl_FragCoord, in.world_xy, fa_fx_p, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_3887)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_tex, shadow_smp, smp, in.xform, _748, light_smp, gl_FragCoord, in.world_xy, fa_fx_p, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _3955 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _3957 = _3955 * in.color;\n                float4 param_4 = _3957;\n                float param_5 = mode;\n                float _3964 = _3957.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_tex, shadow_smp, smp, in.xform, _748, light_smp, gl_FragCoord, in.world_xy, fa_fx_p, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), _3964);\n                if (_748.fx_rim.w > 0.5)\n                {\n                    float param_6 = _3964;\n                    float param_7 = mode;\n                    float4 _3980 = out.frag_color;\n                    float3 _3982 = _3980.xyz + rim_color(param_6, param_7, shadow_tex, shadow_smp, tex, smp, _748, light_smp, in.world_xy, fa_fx_p, fx_cookie_tex, in.params);\n                    out.frag_color.x = _3982.x;\n                    out.frag_color.y = _3982.y;\n                    out.frag_color.z = _3982.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _4012 = length(in.uv);\n                    float _4015 = fwidth(_4012);\n                    float _4016 = fast::max(_4015, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _4012) / _4016) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _4012) / _4016) + 0.5, 0.0, 1.0) * fast::clamp(((_4012 - in.params.y) / _4016) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4056 = fast::clamp(1.0 - _4012, 0.0, 1.0);\n                            cov = (_4056 * _4056) * (3.0 - (2.0 * _4056));\n                        }\n                    }\n                    float3 _4065;\n                    if (_3887)\n                    {\n                        float4 param_8 = in.color;\n                        float param_9 = 5.0;\n                        _4065 = lit_color(param_8, param_9, shadow_tex, shadow_smp, smp, in.xform, _748, light_smp, gl_FragCoord, in.world_xy, fa_fx_p, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _4065 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_4065, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_748.fx_emit.w > 0.5)\n    {\n        float3 e = _748.fx_emit.xyz;\n        if (_748.fx_emit.w > 1.5)\n        {\n            float3 param_10 = fx_emissive_tex.sample(smp, ((fa_fx_p * _748.fx_emit_uv.xy) + _748.fx_emit_uv.zw)).xyz;\n            float param_11 = _748.fx_emit.w - 2.0;\n            float3 _4119 = fa_tex_fix(param_10, param_11);\n            e *= _4119;\n        }\n        float4 _4123 = out.frag_color;\n        float3 _4125 = _4123.xyz + e;\n        out.frag_color.x = _4125.x;\n        out.frag_color.y = _4125.y;\n        out.frag_color.z = _4125.z;\n    }\n    float param_12 = mode;\n    QuadInput _4135 = fa_quad_input(param_12, _748, gl_FragCoord, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4458 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput{ fa_fx_p, _4135.color, _4135.world_pos, _4135.screen_uv, _4135.time, _4135.mode, _4135.custom, _4135.life };\n    QuadSurface param_14 = QuadSurface{ _4458 };\n    fragment0(param_13, param_14, _748, fa_scene_tex, light_smp, _866);\n    _4458 = param_14.color;\n    out.frag_color = param_14.color;\n    if (_3865)\n    {\n        float4 param_15 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_15, tex, smp, in.xform, in.color, fa_fx_mask, fa_fx_grain, fa_fx_time, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_3877)\n    {\n        float4 _4160 = out.frag_color;\n        float3 param_16 = in.color2.xyz;\n        float3 _4165 = scene_rgb(param_16, in.xform);\n        float3 _4169 = mix(_4160.xyz, _4165, float3(in.color2.w));\n        out.frag_color.x = _4169.x;\n        out.frag_color.y = _4169.y;\n        out.frag_color.z = _4169.z;\n    }\n    if (_3897)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4192 = _748.fog_col.w > 0.0;\n    bool _4200;\n    if (!_4192)\n    {\n        _4200 = _748.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4200 = _4192;\n    }\n    if (_4200)\n    {\n        float3 _4213 = float3(in.world_xy, in.world_z) - _748.fog_eye.xyz;\n        float _4219 = dot(_4213, _748.fog_c.xyz);\n        bool _4223 = _748.fog_c.w > 0.5;\n        float _4224;\n        if (_4223)\n        {\n            _4224 = _4219;\n        }\n        else\n        {\n            _4224 = length(_4213);\n        }\n        float _4236 = _4224 - _748.fog_b.x;\n        if (_4236 > 0.0)\n        {\n            float _4245 = _748.fog_col.w * _4236;\n            float tau = _4245 * _4245;\n            if (_748.fog_b.y > 0.0)\n            {\n                float _4261;\n                if (_4223)\n                {\n                    _4261 = in.world_xy.y - (_748.fog_c.y * _4219);\n                }\n                else\n                {\n                    _4261 = _748.fog_eye.y;\n                }\n                float _4282 = mix(_4261, in.world_xy.y, fast::clamp(_748.fog_b.x / _4224, 0.0, 1.0));\n                float _4286 = in.world_xy.y - _4282;\n                float _4291 = _4282 - _748.fog_b.z;\n                float _4296 = in.world_xy.y - _748.fog_b.z;\n                bool _4299 = _4291 <= 0.0;\n                bool _4300 = !_4299;\n                bool _4306;\n                if (_4300)\n                {\n                    _4306 = _748.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4306 = _4299;\n                }\n                float _4307;\n                if (_4306)\n                {\n                    _4307 = _748.fog_b.y;\n                }\n                else\n                {\n                    _4307 = _748.fog_b.y * exp(-fast::min(_748.fog_b.w * _4291, 80.0));\n                }\n                bool _4334;\n                if (_4300)\n                {\n                    _4334 = _748.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4334 = _4299;\n                }\n                float _4335;\n                if (_4334)\n                {\n                    _4335 = _748.fog_b.y * _4291;\n                }\n                else\n                {\n                    _4335 = (_748.fog_b.y * (1.0 - exp(-fast::min(_748.fog_b.w * _4291, 80.0)))) / _748.fog_b.w;\n                }\n                bool _4360 = _4296 <= 0.0;\n                bool _4367;\n                if (!_4360)\n                {\n                    _4367 = _748.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4367 = _4360;\n                }\n                float _4368;\n                if (_4367)\n                {\n                    _4368 = _748.fog_b.y * _4296;\n                }\n                else\n                {\n                    _4368 = (_748.fog_b.y * (1.0 - exp(-fast::min(_748.fog_b.w * _4296, 80.0)))) / _748.fog_b.w;\n                }\n                float _4395;\n                if (abs(_4286) < 0.001000000047497451305389404296875)\n                {\n                    _4395 = _4307;\n                }\n                else\n                {\n                    _4395 = (_4368 - _4335) / _4286;\n                }\n                tau += (_4236 * fast::max(_4395, 0.0));\n            }\n            float4 _4418 = out.frag_color;\n            float3 _4426 = mix(_4418.xyz, _748.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4426.x;\n            out.frag_color.y = _4426.y;\n            out.frag_color.z = _4426.z;\n        }\n    }\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_748",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_866",
            "msl_buffer_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 12,
              "stage": "fragment",
              "name": "fx_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 13,
              "stage": "fragment",
              "name": "fx_cookie_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fx_gi_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "fragment",
              "name": "fa_fx_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "shadow_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 1
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float reflection;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float refraction;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float2 size;\n    float fa_pad6;\n    float fa_pad7;\n    float strength;\n    float fa_pad8;\n    float fa_pad9;\n    float fa_pad10;\n    float4 tint;\n    float waveAmplitude;\n    float fa_pad11;\n    float fa_pad12;\n    float fa_pad13;\n    float waveLength;\n    float fa_pad14;\n    float fa_pad15;\n    float fa_pad16;\n    float waveSpeed;\n    float fa_pad17;\n    float fa_pad18;\n    float fa_pad19;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(constant quad_fs_params& _130, thread float4& gl_FragCoord)\n{\n    float2 _191 = gl_FragCoord.xy * _130.fa_target.xy;\n    float _195 = _191.y;\n    return float2(_191.x, mix(_195, 1.0 - _195, _130.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, constant quad_fs_params& _130, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(_130, gl_FragCoord), _130.fa_time.x, base_mode, float4(0.0), _247 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_scene_color(thread const float2& uv, constant quad_fs_params& _130, texture2d<float> fa_scene_tex, sampler light_smp)\n{\n    if (_130.fa_scene.x <= 0.0)\n    {\n        return float4(0.0);\n    }\n    float2 _152 = (uv * _130.fa_scene.xy) + _130.fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, _130.fa_target.z);\n    return fa_scene_tex.sample(light_smp, fast::clamp(_152, float2(0.0), float2(1.0)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, constant quad_fs_params& _130, texture2d<float> fa_scene_tex, sampler light_smp, constant fa_material& _263)\n{\n    float2 param = i.screen_uv + (float2(_263.refraction + _263.strength, 0.0) * _130.fa_target.xy);\n    s.color = float4(mix(fa_scene_color(param, _130, fa_scene_tex, light_smp).xyz, _263.tint.xyz, float3(_263.tint.w)), 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _130 [[buffer(1)]], constant fa_material& _263 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> fa_scene_tex [[texture(1)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _330 = tex.sample(smp, in.uv);\n    float3 param = _330.xyz;\n    float param_1 = in.xform.y;\n    float3 _341 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_341, _330.w) * in.color;\n    float param_2 = 0.0;\n    float4 _395 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, _130, gl_FragCoord, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _395 };\n    fragment0(param_3, param_4, _130, fa_scene_tex, light_smp, _263);\n    _395 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_263",
            "msl_buffer_n": 5
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
