{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "metal_macos",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, texture2d<float> fa_vs_mask, sampler fa_vs_mask_smp)\n{\n    v.world_pos.x += (fa_vs_mask.sample(fa_vs_mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125), level(0.0)).x * 40.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _96 [[buffer(0)]], texture2d<float> fa_vs_mask [[texture(0)]], sampler fa_vs_mask_smp [[sampler(7)]])\n{\n    main0_out out = {};\n    float3 _198 = in.position;\n    float2 _199 = in.texcoord0;\n    float4 _200 = in.color0;\n    if (_96.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex{ _198, _199, _200 };\n    vertex0(param_1, fa_vs_mask, fa_vs_mask_smp);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    out.gl_Position = _96.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _96.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _176 = mod(in.params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 4.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = in.shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    out.fa_fx_v = _191;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1075 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1085 = _1075 + float3(dot(_1075, _1075.yzx + float3(33.3300018310546875)));\n    return fract((_1085.x + _1085.y) * _1085.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, thread float2& world_xy, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float& fa_fx_time, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1170 = int(fa_fx_v + 0.5);\n    int t = _1170;\n    int param = _1170;\n    float4 _1174 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1179 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1184 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1191 = int(_1174.x + 0.5);\n    fa_fx_mask = _1191;\n    fa_fx_grain = _1174.z;\n    fa_fx_time = _1174.w;\n    fa_fx_upp = _1184.xy;\n    float2 cell = float2(0.0);\n    float2 _1210 = _1179.xy;\n    float2 lo = _1210;\n    float2 _1213 = _1179.zw;\n    float2 hi = _1213;\n    if (_1174.y > 0.5)\n    {\n        float2 _1228 = floor(((uv - _1210) / _1213) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1228;\n        float2 _1235 = _1210 + (_1228 * _1213);\n        lo = _1235;\n        hi = _1235 + _1184.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1191 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1191 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1191 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1191 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1191 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1191 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1191 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1191 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1383 = (_1191 & 256) != 0;\n    if (_1383)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1191 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1407 = (_1191 & 1024) != 0;\n    if (_1407)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1419 = (_1191 & 2048) != 0;\n    if (_1419)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1431 = (_1191 & 4096) != 0;\n    if (_1431)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1191 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1191 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1191 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1191 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1510 = (_1191 & 131072) != 0;\n    if (_1510)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1191 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1539 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1419)\n        {\n            float _1557 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            float2 _1562 = (lo + hi) * 0.5;\n            p = _1562 + ((p - _1562) * float2(1.0 / _1557, _1557));\n        }\n        if (_1510)\n        {\n            float _1582;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1582 = 1.0 - _1539.y;\n            }\n            else\n            {\n                _1582 = _1539.y;\n            }\n            float _1592 = fast::clamp(_1582, 0.0, 1.0);\n            float2 _4428 = p;\n            _4428.x = _4428.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1592) * _1592) * fa_fx_upp.x);\n            p = _4428;\n        }\n        if (_1407)\n        {\n            float2 _1632 = (p - lo) / fa_fx_upp;\n            float _1637 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _1643 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1632.y * _1637) + _1643), fa_fx_wave.y * sin((_1632.x * _1637) + _1643)) * fa_fx_upp);\n        }\n        if (_1383)\n        {\n            float _1688 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1695 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            float2 param_31 = float2(_1688, _1695);\n            float2 param_32 = float2(_1688 + 37.0, _1695 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4437 = p;\n                _4437.x = _4437.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4437;\n            }\n        }\n        if (_1431)\n        {\n            float2 _1741 = (p - lo) / fa_fx_upp;\n            float2 _1747 = (hi - lo) / fa_fx_upp;\n            float2 _1766 = lo + ((floor((floor(_1741 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _1769 = _1741.x;\n            bool _1770 = _1769 >= 0.0;\n            bool _1776;\n            if (_1770)\n            {\n                _1776 = _1741.y >= 0.0;\n            }\n            else\n            {\n                _1776 = _1770;\n            }\n            bool _1784;\n            if (_1776)\n            {\n                _1784 = _1769 <= _1747.x;\n            }\n            else\n            {\n                _1784 = _1776;\n            }\n            bool _1792;\n            if (_1784)\n            {\n                _1792 = _1741.y <= _1747.y;\n            }\n            else\n            {\n                _1792 = _1784;\n            }\n            float2 _1794;\n            if (_1792)\n            {\n                float2 _1800 = fa_fx_upp * 0.5;\n                _1794 = fast::clamp(_1766, lo + _1800, hi - _1800);\n            }\n            else\n            {\n                _1794 = _1766;\n            }\n            p = _1794;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _1816 = tex.sample(smp, p, level(0.0));\n    float3 param = _1816.xyz;\n    float param_1 = xform.y;\n    float3 _1823 = fa_tex_fix(param, param_1);\n    return float4(_1823, _1816.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _1835 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1841 = _1835.x;\n    bool _1843 = p.x >= (fa_fx_lo.x - _1841);\n    bool _1854;\n    if (_1843)\n    {\n        _1854 = p.y >= (fa_fx_lo.y - _1835.y);\n    }\n    else\n    {\n        _1854 = _1843;\n    }\n    bool _1865;\n    if (_1854)\n    {\n        _1865 = p.x <= (fa_fx_hi.x + _1841);\n    }\n    else\n    {\n        _1865 = _1854;\n    }\n    bool _1876;\n    if (_1865)\n    {\n        _1876 = p.y <= (fa_fx_hi.y + _1835.y);\n    }\n    else\n    {\n        _1876 = _1865;\n    }\n    return _1876;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4451 = t;\n        _4451.w = 0.0;\n        t = _4451;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1903 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1907 = fa_fx_p - _1903;\n        float2 param_2 = _1907;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform);\n        float2 _1913 = fa_fx_p + _1903;\n        float2 param_3 = _1913;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform);\n        float2 param_4 = _1907;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4453 = tr;\n            _4453.w = 0.0;\n            tr = _4453;\n        }\n        float2 param_5 = _1913;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4455 = tb;\n            _4455.w = 0.0;\n            tb = _4455;\n        }\n        float _1942 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _1963;\n        if (_1942 > 9.9999997473787516355514526367188e-06)\n        {\n            _1963 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_1942);\n        }\n        else\n        {\n            _1963 = t.xyz;\n        }\n        t = float4(_1963, _1942);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1988;\n        if (xform.x > 0.5)\n        {\n            float3 param_6 = fast::max(t.xyz, float3(0.0));\n            float3 _1995 = fa_linear_to_srgb(param_6);\n            _1988 = _1995;\n        }\n        else\n        {\n            _1988 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2010 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2010; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2034 = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n            float3 param_9 = _2034.xyz;\n            float3 _2049 = scene_rgb(param_9, xform);\n            res = mix(res, _2049, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1988, fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp).xyz))) * _2034.w) * fa_fx_pal_h.x));\n        }\n        float4 _4467 = t;\n        _4467.x = res.x;\n        _4467.y = res.y;\n        _4467.z = res.z;\n        t = _4467;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2076 = t;\n        float3 _2099 = ((_2076.xyz * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), _2076.xyz) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), _2076.xyz) * (1.0 - fa_fx_hue.x)));\n        float4 _4474 = _2076;\n        _4474.x = _2099.x;\n        _4474.y = _2099.y;\n        _4474.z = _2099.z;\n        t = _4474;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _706 = tex.sample(smp, p);\n    float3 param = _706.xyz;\n    float param_1 = xform.y;\n    float3 _716 = fa_tex_fix(param, param_1);\n    return float4(_716, _706.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2111;\n    if (fa_fx_v > 0.5)\n    {\n        _2111 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2111 = tex_color(param, tex, smp, xform);\n    }\n    return _2111;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _750, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _2929 = (world_xy * _750.gi_xf.xy) + _750.gi_xf.zw;\n    float4 _2936 = fx_gi_tex.sample(light_smp, _2929, level(0.0));\n    float _2939 = _2929.x;\n    bool _2940 = _2939 >= 0.0;\n    bool _2946;\n    if (_2940)\n    {\n        _2946 = _2929.y >= 0.0;\n    }\n    else\n    {\n        _2946 = _2940;\n    }\n    bool _2952;\n    if (_2946)\n    {\n        _2952 = _2939 <= 1.0;\n    }\n    else\n    {\n        _2952 = _2946;\n    }\n    bool _2958;\n    if (_2952)\n    {\n        _2958 = _2929.y <= 1.0;\n    }\n    else\n    {\n        _2958 = _2952;\n    }\n    bool _2965;\n    if (_2958)\n    {\n        _2965 = _2936.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    float3 _2966;\n    if (_2965)\n    {\n        _2966 = (_2936.xyz / float3(_2936.w)) * _750.gi_p.x;\n    }\n    else\n    {\n        _2966 = float3(0.0);\n    }\n    return _2966;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _197 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_197.x * 255.0) + 0.5) * 256.0) + floor((_197.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0 * floor(_299 * 0.0009765625));\n    float _312 = _309 + 1.0;\n    float i1 = _312;\n    if (_312 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _299);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _349 = length(d);\n    float result = 1.0;\n    if (_349 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _360 = precise::atan2(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0)\n        {\n            _363 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875;\n        float _382 = fast::min((size * 10.0) / _349, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0 * floor(_408 * 0.0009765625));\n            float _422 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _454 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _349)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _478 = 1.0 - (0.800000011920928955078125 * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _234 = precise::atan2(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0)\n    {\n        _237 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875;\n    float _254 = fast::min(floor(_249), 1023.0);\n    float _261 = _254 + 1.0;\n    float i1 = _261;\n    if (_261 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _221) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _221) + 0.5, 0.0, 1.0), _249 - _254);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _559 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5;\n    float2 c = float2(_563, 0.5 - _559.y);\n    bool _571 = _563 >= 0.0;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    float2 _591 = c;\n    float2 _596 = fast::clamp(_591, float2(0.001953125), float2(0.998046875));\n    c = _596;\n    return float3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _750, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_750.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _750.light_cookie[i];\n    float4 param_1 = _750.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2903 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2903.xy, level(0.0));\n    return cookie_value(param_3) * _2903.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _750, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2988 = _750.lit.y > 0.5;\n    if (_2988)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _750.normal_uv.xy) + _750.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _3012 = fa_tex_fix(param, param_1);\n        float3 _3015 = (_3012 * 2.0) - float3(1.0);\n        float _3022 = cos(params.y);\n        float _3024 = sin(params.y);\n        n = fast::normalize(float3((float2(_3022, _3024) * _3015.x) + ((float2(-_3024, _3022) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3015.y), fast::max(_3015.z, 0.0500000007450580596923828125)));\n    }\n    bool _3057 = !_2988;\n    bool _3063;\n    if (_3057)\n    {\n        _3063 = _750.lit.z > 0.5;\n    }\n    else\n    {\n        _3063 = _3057;\n    }\n    float3 _3066;\n    if (_3063)\n    {\n        _3066 = _750.flat_ambient.xyz;\n    }\n    else\n    {\n        _3066 = _750.ambient.xyz;\n    }\n    float3 total = _3066;\n    if (_750.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_750, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _3091;\n    if (_3063)\n    {\n        _3091 = _750.lit.z < 1.5;\n    }\n    else\n    {\n        _3091 = _3063;\n    }\n    if (_3091)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _750.light_map.xy), level(0.0)).xyz * _750.light_map.z);\n    }\n    float3 l;\n    float _3217;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3128;\n        if (!_3063)\n        {\n            _3128 = float(i) >= _750.lit.x;\n        }\n        else\n        {\n            _3128 = _3063;\n        }\n        if (_3128)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_750.light_pos[i].w < 0.0)\n        {\n            l = _750.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3154 = _750.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3154) / fast::max(_750.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _750.light_color[i].w);\n            float3 _3173 = float3(_3154, _750.light_pos[i].z);\n            l = _3173 / float3(fast::max(length(_3173), 9.9999997473787516355514526367188e-05));\n            if (_750.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _750.light_shadow_v[i].x;\n                float param_3 = _750.light_shadow_v[i].y;\n                float2 param_4 = -_3154;\n                float param_5 = _750.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3154;\n            att *= cookie_att(param_6, param_7, _750, fx_cookie_tex, light_smp);\n        }\n        if (_2988)\n        {\n            _3217 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3217 = 1.0;\n        }\n        total += (_750.light_color[i].xyz * (att * _3217));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3467 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3471 = uv * _3467;\n    float _3477 = _3467.x;\n    float _3479 = _3467.y;\n    float _3481 = fast::clamp(shape_rs.x, 0.0, fast::min(_3477, _3479));\n    float2 _3492 = (abs(_3471) - _3467) + float2(_3481);\n    float d = (length(fast::max(_3492, float2(0.0))) + fast::min(fast::max(_3492.x, _3492.y), 0.0)) - _3481;\n    float ax = params.y;\n    bool _3513 = params.y > 15.0;\n    if (_3513)\n    {\n        ax -= 20.0;\n    }\n    float _3524;\n    if (ax <= (-1.5))\n    {\n        _3524 = (-2.0) - ax;\n    }\n    else\n    {\n        _3524 = 0.0;\n    }\n    if (_3524 > 0.0)\n    {\n        float _3538 = _3524 * 0.5;\n        d = abs(d + _3538) - _3538;\n    }\n    float _3546 = fwidth(d);\n    float _3547 = fast::max(_3546, 9.9999997473787516355514526367188e-05);\n    float _3557 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3547)), 0.0, 1.0);\n    float _3562;\n    if (shape_rs.y > _3547)\n    {\n        _3562 = (_3557 * _3557) * (3.0 - (2.0 * _3557));\n    }\n    else\n    {\n        _3562 = _3557;\n    }\n    float4 c = color;\n    bool _3582 = (_3524 <= 0.0) && (ax > (-0.5));\n    if (_3582)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3596 = cos(ax);\n            float _3598 = sin(ax);\n            g = ((dot(_3471, float2(_3596, _3598)) / fast::max((abs(_3596) * _3477) + (abs(_3598) * _3479), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3513)\n        {\n            float4 _3641 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _3641;\n            float3 param = _3641.xyz;\n            float param_1 = xform.y;\n            float3 _3648 = fa_tex_fix(param, param_1);\n            float4 _4538 = c;\n            _4538.x = _3648.x;\n            _4538.y = _3648.y;\n            _4538.z = _3648.z;\n            c = _4538;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3660 = scene_rgb(param_2, xform);\n            float4 _3685 = mix(float4(color.xyz * color.w, color.w), float4(_3660 * color2.w, color2.w), float4(g));\n            float _3687 = _3685.w;\n            float3 _3689;\n            if (_3687 > 9.9999997473787516355514526367188e-06)\n            {\n                _3689 = _3685.xyz / float3(_3687);\n            }\n            else\n            {\n                _3689 = color.xyz;\n            }\n            c = float4(_3689, _3687);\n        }\n    }\n    float4 _4547 = c;\n    _4547.w = _4547.w * _3562;\n    c = _4547;\n    if (_3582 || (shape_rs.y > 0.0))\n    {\n        float _3730 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3739 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3739 + float3(_3730 * 0.0039215688593685626983642578125);\n            float3 _3745 = fa_srgb_to_linear(param_4);\n            float4 _4550 = c;\n            _4550.x = _3745.x;\n            _4550.y = _3745.y;\n            _4550.z = _3745.z;\n            c = _4550;\n        }\n        else\n        {\n            float4 _3755 = c;\n            float3 _3758 = _3755.xyz + float3(_3730 * 0.0039215688593685626983642578125);\n            float4 _4557 = _3755;\n            _4557.x = _3758.x;\n            _4557.y = _3758.y;\n            _4557.z = _3758.z;\n            c = _4557;\n        }\n        float4 _4562 = c;\n        _4562.w = fast::clamp(_4562.w + ((_3730 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4562.w)), 0.0, 1.0);\n        c = _4562;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _750, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _3254 = float2(_750.fx_rim_uv.x, 0.0);\n    float4 _3256 = tex.sample(smp, (fa_fx_p - _3254));\n    float _3257 = _3256.w;\n    float4 _3267 = tex.sample(smp, (fa_fx_p + _3254));\n    float _3268 = _3267.w;\n    float2 _3276 = float2(0.0, _750.fx_rim_uv.y);\n    float4 _3278 = tex.sample(smp, (fa_fx_p - _3276));\n    float _3279 = _3278.w;\n    float4 _3289 = tex.sample(smp, (fa_fx_p + _3276));\n    float _3290 = _3289.w;\n    float _3305 = _3257 - _3268;\n    float _3308 = _3290 - _3279;\n    float _3318 = cos(params.y);\n    float _3320 = sin(params.y);\n    float2 _3346 = ((float2(_3318, _3320) * _3305) + ((float2(-_3320, _3318) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3308)) / float2(fast::max(length(float2(_3305, _3308)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _750.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_750.light_pos[i].w < 0.0)\n        {\n            to_l = _750.light_pos[i].xy / float2(fast::max(length(_750.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3392 = _750.light_pos[i].xy - world_xy;\n            float _3395 = length(_3392);\n            att = powr(fast::clamp(1.0 - (_3395 / fast::max(_750.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _750.light_color[i].w);\n            to_l = _3392 / float2(fast::max(_3395, 9.9999997473787516355514526367188e-05));\n            if (_750.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _750.light_shadow_v[i].x;\n                float param_1 = _750.light_shadow_v[i].y;\n                float2 param_2 = -_3392;\n                float param_3 = _750.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3392;\n            att *= cookie_att(param_4, param_5, _750, fx_cookie_tex, light_smp);\n        }\n        sum += (_750.light_color[i].xyz * (att * fast::max(dot(_3346, to_l), 0.0)));\n    }\n    return (sum * _750.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3257, _3268), fast::min(_3279, _3290))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _750)\n{\n    float2 _756 = gl_FragCoord.xy * _750.fa_target.xy;\n    float _760 = _756.y;\n    return float2(_756.x, mix(_760, 1.0 - _760, _750.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _750, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _798 = base_mode < 0.5;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _750), _750.fa_time.x, base_mode, float4(0.0), _810 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _830 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _830.x;\n    s.color.y = _830.y;\n    s.color.z = _830.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _869 = p.x >= lo.x;\n    bool _877;\n    if (_869)\n    {\n        _877 = p.y >= lo.y;\n    }\n    else\n    {\n        _877 = _869;\n    }\n    bool _885;\n    if (_877)\n    {\n        _885 = p.x <= hi.x;\n    }\n    else\n    {\n        _885 = _877;\n    }\n    bool _893;\n    if (_885)\n    {\n        _893 = p.y <= hi.y;\n    }\n    else\n    {\n        _893 = _885;\n    }\n    return _893 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1099 = floor(p);\n    float2 _1102 = fract(p);\n    float2 _1111 = (_1102 * _1102) * (float2(3.0) - (_1102 * 2.0));\n    float2 param = _1099;\n    float2 param_1 = _1099 + float2(1.0, 0.0);\n    float _1122 = _1111.x;\n    float2 param_2 = _1099 + float2(0.0, 1.0);\n    float2 param_3 = _1099 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1122), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1122), _1111.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _902 = float((i % 3) - 1);\n    float2 d = float2(_902, float((i / 3) - 1));\n    bool _910 = _902 != 0.0;\n    bool _916;\n    if (_910)\n    {\n        _916 = d.y != 0.0;\n    }\n    else\n    {\n        _916 = _910;\n    }\n    if (_916 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _979;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _947 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _947;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _947) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _977 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _979 = fast::min(m, _977);\n            }\n            else\n            {\n                _979 = fast::max(m, _977);\n            }\n            m = _979;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    float _1000 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1016 = (radius * float(k)) / _1000;\n        float _1023 = 1.0 - (float(k - 1) / _1000);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1016) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1023 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return (s / (4.0 * (_1000 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float& fa_fx_time, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2135 = fa_fx_p - fa_fx_lo;\n    float2 _2140 = _2135 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2144 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2145 = fa_fx_lo - _2144;\n    float2 _2150 = fa_fx_hi + _2144;\n    bool _2158 = fa_fx_p.x >= _2145.x;\n    bool _2166;\n    if (_2158)\n    {\n        _2166 = fa_fx_p.y >= _2145.y;\n    }\n    else\n    {\n        _2166 = _2158;\n    }\n    bool _2174;\n    if (_2166)\n    {\n        _2174 = fa_fx_p.x <= _2150.x;\n    }\n    else\n    {\n        _2174 = _2166;\n    }\n    bool _2182;\n    if (_2174)\n    {\n        _2182 = fa_fx_p.y <= _2150.y;\n    }\n    else\n    {\n        _2182 = _2174;\n    }\n    bool inside = _2182;\n    bool _2184 = !_2182;\n    bool _2190;\n    if (_2184)\n    {\n        _2190 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2190 = _2184;\n    }\n    if (_2190)\n    {\n        float2 _2197 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2197;\n        bool _2202 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2211;\n        if (!_2202)\n        {\n            float2 param_1 = fa_fx_p + _2197;\n            _2211 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2211 = _2202;\n        }\n        inside = _2211;\n    }\n    float _2214;\n    if (inside)\n    {\n        _2214 = c.w;\n    }\n    else\n    {\n        _2214 = 0.0;\n    }\n    float alpha = _2214;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2145;\n    float2 param_4 = _2150;\n    float _2231 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2135) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2274 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2281 = smoothstep(_2274, _2274 + 0.0199999995529651641845703125, n);\n        float _2285 = _2274 + fa_fx_dis_b.x;\n        alpha *= _2281;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2305 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2305, float3(((1.0 - smoothstep(_2285, _2285 + 0.0199999995529651641845703125, n)) * _2281) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2344 = ((dot(_2140 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2355 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2361 = smoothstep(_2355, _2355 + 0.0199999995529651641845703125, _2344);\n        float _2365 = _2355 + fa_fx_burn_c.x;\n        alpha *= _2361;\n        float3 _2404 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2408 = scene_rgb(param_7, xform);\n        float3 _2411 = mix(_2404, _2408, float3((((1.0 - smoothstep(_2365, _2365 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2344)) * _2361) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2411;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2416 = scene_rgb(param_8, xform);\n        rgb = mix(_2411, _2416, float3(((1.0 - smoothstep(_2365, _2365 + 0.0199999995529651641845703125, _2344)) * _2361) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2433 = cos(fa_fx_grad_b.w);\n        float _2436 = sin(fa_fx_grad_b.w);\n        float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2140 - float2(0.5), float2(_2433, _2436)) / ((abs(_2433) + abs(_2436)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        float3 _2464 = scene_rgb(param_9, xform);\n        rgb = mix(rgb, _2464, float3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2501 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2520 = scene_rgb(param_11, xform);\n        rgb = mix(rgb, ((_2520 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2501))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2501), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2145;\n        float2 param_14 = _2150;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2578 = scene_rgb(param_19, xform);\n        rgb = mix(rgb, _2578, float3((_2231 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2597 = scene_rgb(param_20, xform);\n        rgb = mix(rgb, _2597, float3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2630 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2636 = 0.5 * _2630;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2654 = scene_rgb(param_21, xform);\n        rgb = mix(rgb, _2654, float3((1.0 - smoothstep(0.0, _2636, abs(((dot(_2140 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2630, 1.0 + _2636, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2665 = color.w * fade;\n    float4 acc = float4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2684 = int(fa_fx_shad_b.w + 0.5);\n        float2 _2688 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2688;\n        float2 param_23 = _2145;\n        float2 param_24 = _2150;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp);\n        for (int i = 0; i < _2684; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            float2 param_27 = _2688 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2145;\n            float2 param_29 = _2150;\n            s += fa_fx_a(param_27, param_28, param_29, tex, smp);\n        }\n        float _2740 = ((s / (2.0 + float(_2684))) * fa_fx_shad_a.w) * _2665;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2744 = scene_rgb(param_30, xform);\n        acc = float4(_2744 * _2740, _2740);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2145;\n        float2 param_33 = _2150;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2780 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp) * fa_fx_glow_a.w, 0.0, 1.0) * _2665;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2784 = scene_rgb(param_37, xform);\n        acc = float4(_2784 * _2780, _2780) + (acc * (1.0 - _2780));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2145;\n        float2 param_40 = _2150;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2829 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp) * (1.0 - _2231)) * fa_fx_outl_a.w) * _2665;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2833 = scene_rgb(param_45, xform);\n        acc = float4(_2833 * _2829, _2829) + (acc * (1.0 - _2829));\n    }\n    float4 _2854 = acc;\n    float4 _2858 = float4(rgb * alpha, alpha) + (_2854 * (1.0 - alpha));\n    acc = _2858;\n    float3 _2862;\n    if (_2858.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2862 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _2862 = rgb;\n    }\n    return float4(_2862, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _750 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> mask [[texture(4)]], texture2d<float> fx_emissive_tex [[texture(5)]], texture2d<float> fx_cookie_tex [[texture(6)]], texture2d<float> fx_gi_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler mask_smp [[sampler(3)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    bool _3780 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float fa_fx_time;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_3780)\n    {\n        fa_fx_begin(in.uv, in.world_xy, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_grain, fa_fx_time, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _3792 = in.params.x > 31.5;\n    if (_3792)\n    {\n        mode -= 32.0;\n    }\n    float _3800 = mode;\n    bool _3802 = _3800 > 15.5;\n    if (_3802)\n    {\n        mode -= 16.0;\n    }\n    float _3810 = mode;\n    bool _3812 = _3810 > 7.5;\n    if (_3812)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_3802)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_3802)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _3870 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _3872 = _3870 * in.color;\n                float4 param_4 = _3872;\n                float param_5 = mode;\n                float _3879 = _3872.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _3879);\n                if (_750.fx_rim.w > 0.5)\n                {\n                    float param_6 = _3879;\n                    float param_7 = mode;\n                    float4 _3895 = out.frag_color;\n                    float3 _3897 = _3895.xyz + rim_color(param_6, param_7, shadow_tex, shadow_smp, tex, smp, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _3897.x;\n                    out.frag_color.y = _3897.y;\n                    out.frag_color.z = _3897.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _3927 = length(in.uv);\n                    float _3930 = fwidth(_3927);\n                    float _3931 = fast::max(_3930, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _3927) / _3931) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _3927) / _3931) + 0.5, 0.0, 1.0) * fast::clamp(((_3927 - in.params.y) / _3931) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3971 = fast::clamp(1.0 - _3927, 0.0, 1.0);\n                            cov = (_3971 * _3971) * (3.0 - (2.0 * _3971));\n                        }\n                    }\n                    float3 _3980;\n                    if (_3802)\n                    {\n                        float4 param_8 = in.color;\n                        float param_9 = 5.0;\n                        _3980 = lit_color(param_8, param_9, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3980 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3980, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_750.fx_emit.w > 0.5)\n    {\n        float3 e = _750.fx_emit.xyz;\n        if (_750.fx_emit.w > 1.5)\n        {\n            float3 param_10 = fx_emissive_tex.sample(smp, ((fa_fx_p * _750.fx_emit_uv.xy) + _750.fx_emit_uv.zw)).xyz;\n            float param_11 = _750.fx_emit.w - 2.0;\n            float3 _4035 = fa_tex_fix(param_10, param_11);\n            e *= _4035;\n        }\n        float4 _4039 = out.frag_color;\n        float3 _4041 = _4039.xyz + e;\n        out.frag_color.x = _4041.x;\n        out.frag_color.y = _4041.y;\n        out.frag_color.z = _4041.z;\n    }\n    float param_12 = mode;\n    QuadInput _4051 = fa_quad_input(param_12, gl_FragCoord, _750, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4376 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput{ fa_fx_p, _4051.color, _4051.world_pos, _4051.screen_uv, _4051.time, _4051.mode, _4051.custom, _4051.life };\n    QuadSurface param_14 = QuadSurface{ _4376 };\n    fragment0(param_13, param_14, mask, mask_smp);\n    _4376 = param_14.color;\n    out.frag_color = param_14.color;\n    if (_3780)\n    {\n        float4 param_15 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_15, tex, smp, in.xform, in.color, fa_fx_mask, fa_fx_grain, fa_fx_time, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_3792)\n    {\n        float4 _4076 = out.frag_color;\n        float3 param_16 = in.color2.xyz;\n        float3 _4081 = scene_rgb(param_16, in.xform);\n        float3 _4085 = mix(_4076.xyz, _4081, float3(in.color2.w));\n        out.frag_color.x = _4085.x;\n        out.frag_color.y = _4085.y;\n        out.frag_color.z = _4085.z;\n    }\n    if (_3812)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4108 = _750.fog_col.w > 0.0;\n    bool _4116;\n    if (!_4108)\n    {\n        _4116 = _750.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4116 = _4108;\n    }\n    if (_4116)\n    {\n        float3 _4130 = float3(in.world_xy, in.world_z) - _750.fog_eye.xyz;\n        float _4136 = dot(_4130, _750.fog_c.xyz);\n        bool _4140 = _750.fog_c.w > 0.5;\n        float _4141;\n        if (_4140)\n        {\n            _4141 = _4136;\n        }\n        else\n        {\n            _4141 = length(_4130);\n        }\n        float _4153 = _4141 - _750.fog_b.x;\n        if (_4153 > 0.0)\n        {\n            float _4162 = _750.fog_col.w * _4153;\n            float tau = _4162 * _4162;\n            if (_750.fog_b.y > 0.0)\n            {\n                float _4178;\n                if (_4140)\n                {\n                    _4178 = in.world_xy.y - (_750.fog_c.y * _4136);\n                }\n                else\n                {\n                    _4178 = _750.fog_eye.y;\n                }\n                float _4199 = mix(_4178, in.world_xy.y, fast::clamp(_750.fog_b.x / _4141, 0.0, 1.0));\n                float _4203 = in.world_xy.y - _4199;\n                float _4208 = _4199 - _750.fog_b.z;\n                float _4213 = in.world_xy.y - _750.fog_b.z;\n                bool _4216 = _4208 <= 0.0;\n                bool _4217 = !_4216;\n                bool _4223;\n                if (_4217)\n                {\n                    _4223 = _750.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4223 = _4216;\n                }\n                float _4224;\n                if (_4223)\n                {\n                    _4224 = _750.fog_b.y;\n                }\n                else\n                {\n                    _4224 = _750.fog_b.y * exp(-fast::min(_750.fog_b.w * _4208, 80.0));\n                }\n                bool _4251;\n                if (_4217)\n                {\n                    _4251 = _750.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4251 = _4216;\n                }\n                float _4252;\n                if (_4251)\n                {\n                    _4252 = _750.fog_b.y * _4208;\n                }\n                else\n                {\n                    _4252 = (_750.fog_b.y * (1.0 - exp(-fast::min(_750.fog_b.w * _4208, 80.0)))) / _750.fog_b.w;\n                }\n                bool _4277 = _4213 <= 0.0;\n                bool _4284;\n                if (!_4277)\n                {\n                    _4284 = _750.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4284 = _4277;\n                }\n                float _4285;\n                if (_4284)\n                {\n                    _4285 = _750.fog_b.y * _4213;\n                }\n                else\n                {\n                    _4285 = (_750.fog_b.y * (1.0 - exp(-fast::min(_750.fog_b.w * _4213, 80.0)))) / _750.fog_b.w;\n                }\n                float _4312;\n                if (abs(_4203) < 0.001000000047497451305389404296875)\n                {\n                    _4312 = _4224;\n                }\n                else\n                {\n                    _4312 = (_4285 - _4252) / _4203;\n                }\n                tau += (_4153 * fast::max(_4312, 0.0));\n            }\n            float4 _4335 = out.frag_color;\n            float3 _4343 = mix(_4335.xyz, _750.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4343.x;\n            out.frag_color.y = _4343.y;\n            out.frag_color.z = _4343.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_96",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_750",
            "msl_buffer_n": 1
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 5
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
              "msl_texture_n": 6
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
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 7
          },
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
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 1
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _226 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _226.x;\n    s.color.y = _226.y;\n    s.color.z = _226.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> mask [[texture(1)]], sampler smp [[sampler(0)]], sampler mask_smp [[sampler(3)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _241 = tex.sample(smp, in.uv);\n    float3 param = _241.xyz;\n    float param_1 = in.xform.y;\n    float3 _252 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_252, _241.w) * in.color;\n    float param_2 = 0.0;\n    float4 _308 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _308 };\n    fragment0(param_3, param_4, mask, mask_smp);\n    _308 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "inst_name": "_96",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_131",
            "msl_buffer_n": 1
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 7
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
