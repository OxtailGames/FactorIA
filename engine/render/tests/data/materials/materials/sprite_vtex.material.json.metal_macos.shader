{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "c3bc46b53327944aca6d6f09486c3359dafcd9a822b64afdd90f1996a2c43c68",
  "slang": "metal_macos",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, texture2d<float> fa_vs_mask, sampler fa_vs_mask_smp)\n{\n    v.world_pos.x += (fa_vs_mask.sample(fa_vs_mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125), level(0.0)).x * 40.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _96 [[buffer(0)]], texture2d<float> fa_vs_mask [[texture(0)]], sampler fa_vs_mask_smp [[sampler(7)]])\n{\n    main0_out out = {};\n    float3 _198 = in.position;\n    float2 _199 = in.texcoord0;\n    float4 _200 = in.color0;\n    if (_96.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex{ _198, _199, _200 };\n    vertex0(param_1, fa_vs_mask, fa_vs_mask_smp);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    out.gl_Position = _96.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _96.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _176 = mod(in.params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 3.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = in.shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    out.fa_fx_v = _191;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1109 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1119 = _1109 + float3(dot(_1109, _1109.yzx + float3(33.3300018310546875)));\n    return fract((_1119.x + _1119.y) * _1119.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1204 = int(fa_fx_v + 0.5);\n    int t = _1204;\n    int param = _1204;\n    float4 _1208 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    float4 h0 = _1208;\n    fa_fx_glyph = _1208.x < (-0.5);\n    float4 gframe = float4(0.0);\n    float2 gcell = float2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1235 = t;\n        int _1236 = _1235 + int(h0.x - 0.5);\n        t = _1236;\n        int param_2 = _1236;\n        h0 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    }\n    int param_3 = t + 1;\n    float4 _1244 = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n    int param_4 = t + 2;\n    float4 _1249 = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1256 = int(h0.x + 0.5);\n    fa_fx_mask = _1256;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1249.xy;\n    float2 cell = gcell;\n    float2 _1271;\n    if (fa_fx_glyph)\n    {\n        _1271 = gframe.xy;\n    }\n    else\n    {\n        _1271 = _1244.xy;\n    }\n    float2 lo = _1271;\n    float2 _1282;\n    if (fa_fx_glyph)\n    {\n        _1282 = gframe.zw;\n    }\n    else\n    {\n        _1282 = _1244.zw;\n    }\n    float2 hi = _1282;\n    if (h0.y > 0.5)\n    {\n        float2 _1298 = _1244.xy;\n        float2 _1301 = _1244.zw;\n        float2 _1305 = floor(((uv - _1298) / _1301) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1305;\n        float2 _1312 = _1298 + (_1305 * _1301);\n        lo = _1312;\n        hi = _1312 + _1249.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1256 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1256 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1256 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1256 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1256 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1256 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1256 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1256 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1460 = (_1256 & 256) != 0;\n    if (_1460)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1256 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1484 = (_1256 & 1024) != 0;\n    if (_1484)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1496 = (_1256 & 2048) != 0;\n    if (_1496)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1508 = (_1256 & 4096) != 0;\n    if (_1508)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1256 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1256 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1256 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1256 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1587 = (_1256 & 131072) != 0;\n    if (_1587)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1256 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1616 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1496)\n        {\n            float _1630 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            float2 _1635 = (lo + hi) * 0.5;\n            p = _1635 + ((p - _1635) * float2(1.0 / _1630, _1630));\n        }\n        if (_1587)\n        {\n            float _1655;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1655 = 1.0 - _1616.y;\n            }\n            else\n            {\n                _1655 = _1616.y;\n            }\n            float _1665 = fast::clamp(_1655, 0.0, 1.0);\n            float2 _4563 = p;\n            _4563.x = _4563.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1665) * _1665) * fa_fx_upp.x);\n            p = _4563;\n        }\n        if (_1484)\n        {\n            float2 _1699 = (p - lo) / fa_fx_upp;\n            float _1704 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _1708 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1699.y * _1704) + _1708), fa_fx_wave.y * sin((_1699.x * _1704) + _1708)) * fa_fx_upp);\n        }\n        if (_1460)\n        {\n            float _1753 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float2 param_33 = float2(_1753, fa_fx_glitch.w);\n            float2 param_34 = float2(_1753 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4572 = p;\n                _4572.x = _4572.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4572;\n            }\n        }\n        if (_1508)\n        {\n            float2 _1802 = (p - lo) / fa_fx_upp;\n            float2 _1808 = (hi - lo) / fa_fx_upp;\n            float2 _1827 = lo + ((floor((floor(_1802 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _1830 = _1802.x;\n            bool _1831 = _1830 >= 0.0;\n            bool _1837;\n            if (_1831)\n            {\n                _1837 = _1802.y >= 0.0;\n            }\n            else\n            {\n                _1837 = _1831;\n            }\n            bool _1845;\n            if (_1837)\n            {\n                _1845 = _1830 <= _1808.x;\n            }\n            else\n            {\n                _1845 = _1837;\n            }\n            bool _1853;\n            if (_1845)\n            {\n                _1853 = _1802.y <= _1808.y;\n            }\n            else\n            {\n                _1853 = _1845;\n            }\n            float2 _1855;\n            if (_1853)\n            {\n                float2 _1861 = fa_fx_upp * 0.5;\n                _1855 = fast::clamp(_1827, lo + _1861, hi - _1861);\n            }\n            else\n            {\n                _1855 = _1827;\n            }\n            p = _1855;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform, thread bool& fa_fx_glyph)\n{\n    float4 _1877 = tex.sample(smp, p, level(0.0));\n    if (fa_fx_glyph)\n    {\n        return float4(1.0, 1.0, 1.0, _1877.x);\n    }\n    float3 param = _1877.xyz;\n    float param_1 = xform.y;\n    float3 _1891 = fa_tex_fix(param, param_1);\n    return float4(_1891, _1877.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _1903 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1909 = _1903.x;\n    bool _1911 = p.x >= (fa_fx_lo.x - _1909);\n    bool _1922;\n    if (_1911)\n    {\n        _1922 = p.y >= (fa_fx_lo.y - _1903.y);\n    }\n    else\n    {\n        _1922 = _1911;\n    }\n    bool _1933;\n    if (_1922)\n    {\n        _1933 = p.x <= (fa_fx_hi.x + _1909);\n    }\n    else\n    {\n        _1933 = _1922;\n    }\n    bool _1944;\n    if (_1933)\n    {\n        _1944 = p.y <= (fa_fx_hi.y + _1903.y);\n    }\n    else\n    {\n        _1944 = _1933;\n    }\n    return _1944;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_fx_recolor(thread float3& c, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1958;\n        if (xform.x > 0.5)\n        {\n            float3 param = fast::max(c, float3(0.0));\n            float3 _1964 = fa_linear_to_srgb(param);\n            _1958 = _1964;\n        }\n        else\n        {\n            _1958 = c;\n        }\n        float3 res = c;\n        int _1977 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1977; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2001 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n            float3 param_3 = _2001.xyz;\n            float3 _2016 = scene_rgb(param_3, xform);\n            res = mix(res, _2016, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1958, fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp).xyz))) * _2001.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = fast::max(((c * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), float3(0.0));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform, fa_fx_glyph);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4588 = t;\n        _4588.w = 0.0;\n        t = _4588;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2086 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2090 = fa_fx_p - _2086;\n        float2 param_2 = _2090;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform, fa_fx_glyph);\n        float2 _2096 = fa_fx_p + _2086;\n        float2 param_3 = _2096;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform, fa_fx_glyph);\n        float2 param_4 = _2090;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4590 = tr;\n            _4590.w = 0.0;\n            tr = _4590;\n        }\n        float2 param_5 = _2096;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4592 = tb;\n            _4592.w = 0.0;\n            tb = _4592;\n        }\n        float _2125 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _2146;\n        if (_2125 > 9.9999997473787516355514526367188e-06)\n        {\n            _2146 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_2125);\n        }\n        else\n        {\n            _2146 = t.xyz;\n        }\n        t = float4(_2146, _2125);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2169 = fa_fx_recolor(param_6, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n        float4 _4603 = t;\n        _4603.x = _2169.x;\n        _4603.y = _2169.y;\n        _4603.z = _2169.z;\n        t = _4603;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _709 = tex.sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2181;\n    if (fa_fx_v > 0.5)\n    {\n        _2181 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2181 = tex_color(param, tex, smp, xform);\n    }\n    return _2181;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _753, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _3002 = (world_xy * _753.gi_xf.xy) + _753.gi_xf.zw;\n    float4 _3009 = fx_gi_tex.sample(light_smp, _3002, level(0.0));\n    float _3012 = _3002.x;\n    bool _3013 = _3012 >= 0.0;\n    bool _3019;\n    if (_3013)\n    {\n        _3019 = _3002.y >= 0.0;\n    }\n    else\n    {\n        _3019 = _3013;\n    }\n    bool _3025;\n    if (_3019)\n    {\n        _3025 = _3012 <= 1.0;\n    }\n    else\n    {\n        _3025 = _3019;\n    }\n    bool _3031;\n    if (_3025)\n    {\n        _3031 = _3002.y <= 1.0;\n    }\n    else\n    {\n        _3031 = _3025;\n    }\n    bool _3038;\n    if (_3031)\n    {\n        _3038 = _3009.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3038 = _3031;\n    }\n    float3 _3039;\n    if (_3038)\n    {\n        _3039 = (_3009.xyz / float3(_3009.w)) * _753.gi_p.x;\n    }\n    else\n    {\n        _3039 = float3(0.0);\n    }\n    return _3039;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _200 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = precise::atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = fast::min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = precise::atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = fast::min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    float2 c = float2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = fast::clamp(_594, float2(0.001953125), float2(0.998046875));\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _753, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_753.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _753.light_cookie[i];\n    float4 param_1 = _753.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2976 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2976.xy, level(0.0));\n    return cookie_value(param_3) * _2976.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _3061 = _753.lit.y > 0.5;\n    if (_3061)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _753.normal_uv.xy) + _753.normal_uv.zw), gradient2d(fa_fx_ddx * _753.normal_uv.xy, fa_fx_ddy * _753.normal_uv.xy)).xyz;\n        float param_1 = xform.z;\n        float3 _3097 = fa_tex_fix(param, param_1);\n        float3 _3100 = (_3097 * 2.0) - float3(1.0);\n        float _3107 = cos(params.y);\n        float _3109 = sin(params.y);\n        n = fast::normalize(float3((float2(_3107, _3109) * _3100.x) + ((float2(-_3109, _3107) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3100.y), fast::max(_3100.z, 0.0500000007450580596923828125)));\n    }\n    bool _3142 = !_3061;\n    bool _3148;\n    if (_3142)\n    {\n        _3148 = _753.lit.z > 0.5;\n    }\n    else\n    {\n        _3148 = _3142;\n    }\n    float3 _3151;\n    if (_3148)\n    {\n        _3151 = _753.flat_ambient.xyz;\n    }\n    else\n    {\n        _3151 = _753.ambient.xyz;\n    }\n    float3 total = _3151;\n    if (_753.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_753, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _3176;\n    if (_3148)\n    {\n        _3176 = _753.lit.z < 1.5;\n    }\n    else\n    {\n        _3176 = _3148;\n    }\n    if (_3176)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _753.light_map.xy), level(0.0)).xyz * _753.light_map.z);\n    }\n    float3 l;\n    float _3302;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3213;\n        if (!_3148)\n        {\n            _3213 = float(i) >= _753.lit.x;\n        }\n        else\n        {\n            _3213 = _3148;\n        }\n        if (_3213)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_753.light_pos[i].w < 0.0)\n        {\n            l = _753.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3239 = _753.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3239) / fast::max(_753.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _753.light_color[i].w);\n            float3 _3258 = float3(_3239, _753.light_pos[i].z);\n            l = _3258 / float3(fast::max(length(_3258), 9.9999997473787516355514526367188e-05));\n            if (_753.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _753.light_shadow_v[i].x;\n                float param_3 = _753.light_shadow_v[i].y;\n                float2 param_4 = -_3239;\n                float param_5 = _753.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3239;\n            att *= cookie_att(param_6, param_7, _753, fx_cookie_tex, light_smp);\n        }\n        if (_3061)\n        {\n            _3302 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3302 = 1.0;\n        }\n        total += (_753.light_color[i].xyz * (att * _3302));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3560 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3564 = uv * _3560;\n    float _3570 = _3560.x;\n    float _3572 = _3560.y;\n    float _3574 = fast::clamp(shape_rs.x, 0.0, fast::min(_3570, _3572));\n    float2 _3585 = (abs(_3564) - _3560) + float2(_3574);\n    float d = (length(fast::max(_3585, float2(0.0))) + fast::min(fast::max(_3585.x, _3585.y), 0.0)) - _3574;\n    float ax = params.y;\n    bool _3606 = params.y > 15.0;\n    if (_3606)\n    {\n        ax -= 20.0;\n    }\n    float _3617;\n    if (ax <= (-1.5))\n    {\n        _3617 = (-2.0) - ax;\n    }\n    else\n    {\n        _3617 = 0.0;\n    }\n    if (_3617 > 0.0)\n    {\n        float _3631 = _3617 * 0.5;\n        d = abs(d + _3631) - _3631;\n    }\n    float _3639 = fwidth(d);\n    float _3640 = fast::max(_3639, 9.9999997473787516355514526367188e-05);\n    float _3650 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3640)), 0.0, 1.0);\n    float _3655;\n    if (shape_rs.y > _3640)\n    {\n        _3655 = (_3650 * _3650) * (3.0 - (2.0 * _3650));\n    }\n    else\n    {\n        _3655 = _3650;\n    }\n    float4 c = color;\n    bool _3675 = (_3617 <= 0.0) && (ax > (-0.5));\n    if (_3675)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3689 = cos(ax);\n            float _3691 = sin(ax);\n            g = ((dot(_3564, float2(_3689, _3691)) / fast::max((abs(_3689) * _3570) + (abs(_3691) * _3572), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3606)\n        {\n            float4 _3734 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _3734;\n            float3 param = _3734.xyz;\n            float param_1 = xform.y;\n            float3 _3741 = fa_tex_fix(param, param_1);\n            float4 _4668 = c;\n            _4668.x = _3741.x;\n            _4668.y = _3741.y;\n            _4668.z = _3741.z;\n            c = _4668;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3753 = scene_rgb(param_2, xform);\n            float4 _3778 = mix(float4(color.xyz * color.w, color.w), float4(_3753 * color2.w, color2.w), float4(g));\n            float _3780 = _3778.w;\n            float3 _3782;\n            if (_3780 > 9.9999997473787516355514526367188e-06)\n            {\n                _3782 = _3778.xyz / float3(_3780);\n            }\n            else\n            {\n                _3782 = color.xyz;\n            }\n            c = float4(_3782, _3780);\n        }\n    }\n    float4 _4677 = c;\n    _4677.w = _4677.w * _3655;\n    c = _4677;\n    if (_3675 || (shape_rs.y > 0.0))\n    {\n        float _3823 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3832 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3832 + float3(_3823 * 0.0039215688593685626983642578125);\n            float3 _3838 = fa_srgb_to_linear(param_4);\n            float4 _4680 = c;\n            _4680.x = _3838.x;\n            _4680.y = _3838.y;\n            _4680.z = _3838.z;\n            c = _4680;\n        }\n        else\n        {\n            float4 _3848 = c;\n            float3 _3851 = _3848.xyz + float3(_3823 * 0.0039215688593685626983642578125);\n            float4 _4687 = _3848;\n            _4687.x = _3851.x;\n            _4687.y = _3851.y;\n            _4687.z = _3851.z;\n            c = _4687;\n        }\n        float4 _4692 = c;\n        _4692.w = fast::clamp(_4692.w + ((_3823 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4692.w)), 0.0, 1.0);\n        c = _4692;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _753, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params)\n{\n    float2 _3339 = float2(_753.fx_rim_uv.x, 0.0);\n    float4 _3343 = tex.sample(smp, (fa_fx_p - _3339), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3344 = _3343.w;\n    float4 _3356 = tex.sample(smp, (fa_fx_p + _3339), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3357 = _3356.w;\n    float2 _3365 = float2(0.0, _753.fx_rim_uv.y);\n    float4 _3369 = tex.sample(smp, (fa_fx_p - _3365), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3370 = _3369.w;\n    float4 _3382 = tex.sample(smp, (fa_fx_p + _3365), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3383 = _3382.w;\n    float _3398 = _3344 - _3357;\n    float _3401 = _3383 - _3370;\n    float _3411 = cos(params.y);\n    float _3413 = sin(params.y);\n    float2 _3439 = ((float2(_3411, _3413) * _3398) + ((float2(-_3413, _3411) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3401)) / float2(fast::max(length(float2(_3398, _3401)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_753.light_pos[i].w < 0.0)\n        {\n            to_l = _753.light_pos[i].xy / float2(fast::max(length(_753.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3485 = _753.light_pos[i].xy - world_xy;\n            float _3488 = length(_3485);\n            att = powr(fast::clamp(1.0 - (_3488 / fast::max(_753.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _753.light_color[i].w);\n            to_l = _3485 / float2(fast::max(_3488, 9.9999997473787516355514526367188e-05));\n            if (_753.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _753.light_shadow_v[i].x;\n                float param_1 = _753.light_shadow_v[i].y;\n                float2 param_2 = -_3485;\n                float param_3 = _753.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3485;\n            att *= cookie_att(param_4, param_5, _753, fx_cookie_tex, light_smp);\n        }\n        sum += (_753.light_color[i].xyz * (att * fast::max(dot(_3439, to_l), 0.0)));\n    }\n    return (sum * _753.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3344, _3357), fast::min(_3370, _3383))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _753)\n{\n    float2 _759 = gl_FragCoord.xy * _753.fa_target.xy;\n    float _763 = _759.y;\n    return float2(_759.x, mix(_763, 1.0 - _763, _753.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _801 = base_mode < 0.5;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _753), _753.fa_time.x, base_mode, float4(0.0), _813 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _833 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _833.x;\n    s.color.y = _833.y;\n    s.color.z = _833.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float4 _866 = tex.sample(smp, fast::clamp(p, lo, hi), level(0.0));\n    float _871;\n    if (fa_fx_glyph)\n    {\n        _871 = _866.x;\n    }\n    else\n    {\n        _871 = _866.w;\n    }\n    bool _884 = p.x >= lo.x;\n    bool _892;\n    if (_884)\n    {\n        _892 = p.y >= lo.y;\n    }\n    else\n    {\n        _892 = _884;\n    }\n    bool _900;\n    if (_892)\n    {\n        _900 = p.x <= hi.x;\n    }\n    else\n    {\n        _900 = _892;\n    }\n    bool _908;\n    if (_900)\n    {\n        _908 = p.y <= hi.y;\n    }\n    else\n    {\n        _908 = _900;\n    }\n    return _908 ? _871 : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1133 = floor(p);\n    float2 _1136 = fract(p);\n    float2 _1145 = (_1136 * _1136) * (float2(3.0) - (_1136 * 2.0));\n    float2 param = _1133;\n    float2 param_1 = _1133 + float2(1.0, 0.0);\n    float _1156 = _1145.x;\n    float2 param_2 = _1133 + float2(0.0, 1.0);\n    float2 param_3 = _1133 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1156), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1156), _1145.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _917 = float((i % 3) - 1);\n    float2 d = float2(_917, float((i / 3) - 1));\n    bool _925 = _917 != 0.0;\n    bool _931;\n    if (_925)\n    {\n        _931 = d.y != 0.0;\n    }\n    else\n    {\n        _931 = _925;\n    }\n    if (_931 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float m = float(lowest);\n    float _961;\n    float _1013;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _961 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _961 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _961;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _961) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1011 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n            if (lowest)\n            {\n                _1013 = fast::min(m, _1011);\n            }\n            else\n            {\n                _1013 = fast::max(m, _1011);\n            }\n            m = _1013;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float s = 0.0;\n    float _1034 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1050 = (radius * float(k)) / _1034;\n        float _1057 = 1.0 - (float(k - 1) / _1034);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1050) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1057 * fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph));\n        }\n    }\n    return (s / (4.0 * (_1034 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread bool& fa_fx_glyph, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2205 = fa_fx_p - fa_fx_lo;\n    float2 _2210 = _2205 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2214 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2215 = fa_fx_lo - _2214;\n    float2 _2220 = fa_fx_hi + _2214;\n    bool _2226 = fa_fx_p.x >= _2215.x;\n    bool _2234;\n    if (_2226)\n    {\n        _2234 = fa_fx_p.y >= _2215.y;\n    }\n    else\n    {\n        _2234 = _2226;\n    }\n    bool _2242;\n    if (_2234)\n    {\n        _2242 = fa_fx_p.x <= _2220.x;\n    }\n    else\n    {\n        _2242 = _2234;\n    }\n    bool _2250;\n    if (_2242)\n    {\n        _2250 = fa_fx_p.y <= _2220.y;\n    }\n    else\n    {\n        _2250 = _2242;\n    }\n    bool inside = _2250;\n    bool _2252 = !_2250;\n    bool _2258;\n    if (_2252)\n    {\n        _2258 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2258 = _2252;\n    }\n    if (_2258)\n    {\n        float2 _2265 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2265;\n        bool _2270 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2279;\n        if (!_2270)\n        {\n            float2 param_1 = fa_fx_p + _2265;\n            _2279 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2279 = _2270;\n        }\n        inside = _2279;\n    }\n    float _2282;\n    if (inside)\n    {\n        _2282 = c.w;\n    }\n    else\n    {\n        _2282 = 0.0;\n    }\n    float alpha = _2282;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2215;\n    float2 param_4 = _2220;\n    float _2299 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2205) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2342 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2349 = smoothstep(_2342, _2342 + 0.0199999995529651641845703125, n);\n        float _2353 = _2342 + fa_fx_dis_b.x;\n        alpha *= _2349;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2373 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2373, float3(((1.0 - smoothstep(_2353, _2353 + 0.0199999995529651641845703125, n)) * _2349) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2412 = ((dot(_2210 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2423 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2429 = smoothstep(_2423, _2423 + 0.0199999995529651641845703125, _2412);\n        float _2433 = _2423 + fa_fx_burn_c.x;\n        alpha *= _2429;\n        float3 _2472 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2476 = scene_rgb(param_7, xform);\n        float3 _2479 = mix(_2472, _2476, float3((((1.0 - smoothstep(_2433, _2433 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2412)) * _2429) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2479;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2484 = scene_rgb(param_8, xform);\n        rgb = mix(_2479, _2484, float3(((1.0 - smoothstep(_2433, _2433 + 0.0199999995529651641845703125, _2412)) * _2429) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2501 = cos(fa_fx_grad_b.w);\n        float _2504 = sin(fa_fx_grad_b.w);\n        float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2210 - float2(0.5), float2(_2501, _2504)) / ((abs(_2501) + abs(_2504)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        float3 _2532 = scene_rgb(param_9, xform);\n        rgb = mix(rgb, _2532, float3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2567 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n        float2 param_10 = float2(fa_fx_holo_b.w, 7.0);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2583 = scene_rgb(param_11, xform);\n        rgb = mix(rgb, ((_2583 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2567))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2567), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2215;\n        float2 param_14 = _2220;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2641 = scene_rgb(param_19, xform);\n        rgb = mix(rgb, _2641, float3((_2299 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp, fa_fx_glyph))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2660 = scene_rgb(param_20, xform);\n        rgb = mix(rgb, _2660, float3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2693 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2698 = 0.5 * _2693;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2716 = scene_rgb(param_21, xform);\n        rgb = mix(rgb, _2716, float3((1.0 - smoothstep(0.0, _2698, abs(((dot(_2210 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2693, 1.0 + _2698, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2726;\n    if (fa_fx_pass == 2)\n    {\n        _2726 = 0.0;\n    }\n    else\n    {\n        _2726 = color.w * fade;\n    }\n    float4 acc = float4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2753 = int(fa_fx_shad_b.w + 0.5);\n        float2 _2757 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2757;\n        float2 param_23 = _2215;\n        float2 param_24 = _2220;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp, fa_fx_glyph);\n        for (int i = 0; i < _2753; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            float2 param_27 = _2757 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2215;\n            float2 param_29 = _2220;\n            s += fa_fx_a(param_27, param_28, param_29, tex, smp, fa_fx_glyph);\n        }\n        float _2809 = ((s / (2.0 + float(_2753))) * fa_fx_shad_a.w) * _2726;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2813 = scene_rgb(param_30, xform);\n        acc = float4(_2813 * _2809, _2809);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2215;\n        float2 param_33 = _2220;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2849 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp, fa_fx_glyph) * fa_fx_glow_a.w, 0.0, 1.0) * _2726;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2853 = scene_rgb(param_37, xform);\n        acc = float4(_2853 * _2849, _2849) + (acc * (1.0 - _2849));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2215;\n        float2 param_40 = _2220;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2898 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp, fa_fx_glyph) * (1.0 - _2299)) * fa_fx_outl_a.w) * _2726;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2902 = scene_rgb(param_45, xform);\n        acc = float4(_2902 * _2898, _2898) + (acc * (1.0 - _2898));\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    float4 _2927 = acc;\n    float4 _2931 = float4(rgb * alpha, alpha) + (_2927 * (1.0 - alpha));\n    acc = _2931;\n    float3 _2935;\n    if (_2931.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2935 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _2935 = rgb;\n    }\n    return float4(_2935, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _753 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> mask [[texture(4)]], texture2d<float> fx_emissive_tex [[texture(5)]], texture2d<float> fx_cookie_tex [[texture(6)]], texture2d<float> fx_gi_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler mask_smp [[sampler(3)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float2 fa_fx_ddx = dfdx(in.uv);\n    float2 fa_fx_ddy = dfdy(in.uv);\n    bool fa_fx_glyph = false;\n    int fa_fx_pass = 0;\n    bool _3877 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_3877)\n    {\n        fa_fx_begin(in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _3889 = in.params.x > 31.5;\n    if (_3889)\n    {\n        mode -= 32.0;\n    }\n    float _3897 = mode;\n    bool _3899 = _3897 > 15.5;\n    if (_3899)\n    {\n        mode -= 16.0;\n    }\n    float _3907 = mode;\n    bool _3909 = _3907 > 7.5;\n    if (_3909)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_3899)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_3899)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _3967 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _3969 = _3967 * in.color;\n                float4 param_4 = _3969;\n                float param_5 = mode;\n                float _3976 = _3969.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), _3976);\n                if (_753.fx_rim.w > 0.5)\n                {\n                    float param_6 = _3976;\n                    float param_7 = mode;\n                    float4 _3992 = out.frag_color;\n                    float3 _3994 = _3992.xyz + rim_color(param_6, param_7, shadow_tex, shadow_smp, tex, smp, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fa_fx_ddx, fa_fx_ddy, in.params);\n                    out.frag_color.x = _3994.x;\n                    out.frag_color.y = _3994.y;\n                    out.frag_color.z = _3994.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3877)\n                    {\n                        float4 _4011 = fa_fx_picture(tex, smp, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                        float3 param_8 = in.color.xyz;\n                        float3 _4015 = fa_fx_recolor(param_8, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                        out.frag_color = float4(_4015 * _4011.xyz, in.color.w * _4011.w);\n                    }\n                    else\n                    {\n                        out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                    }\n                }\n                else\n                {\n                    float _4047 = length(in.uv);\n                    float _4050 = fwidth(_4047);\n                    float _4051 = fast::max(_4050, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _4047) / _4051) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _4047) / _4051) + 0.5, 0.0, 1.0) * fast::clamp(((_4047 - in.params.y) / _4051) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4091 = fast::clamp(1.0 - _4047, 0.0, 1.0);\n                            cov = (_4091 * _4091) * (3.0 - (2.0 * _4091));\n                        }\n                    }\n                    float3 _4100;\n                    if (_3899)\n                    {\n                        float4 param_9 = in.color;\n                        float param_10 = 5.0;\n                        _4100 = lit_color(param_9, param_10, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _4100 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_4100, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753.fx_emit.w > 0.5)\n    {\n        float3 e = _753.fx_emit.xyz;\n        if (_753.fx_emit.w > 1.5)\n        {\n            float3 param_11 = fx_emissive_tex.sample(smp, ((fa_fx_p * _753.fx_emit_uv.xy) + _753.fx_emit_uv.zw), gradient2d(fa_fx_ddx * _753.fx_emit_uv.xy, fa_fx_ddy * _753.fx_emit_uv.xy)).xyz;\n            float param_12 = _753.fx_emit.w - 2.0;\n            float3 _4165 = fa_tex_fix(param_11, param_12);\n            e *= _4165;\n        }\n        float4 _4169 = out.frag_color;\n        float3 _4171 = _4169.xyz + e;\n        out.frag_color.x = _4171.x;\n        out.frag_color.y = _4171.y;\n        out.frag_color.z = _4171.z;\n    }\n    float param_13 = mode;\n    QuadInput _4181 = fa_quad_input(param_13, gl_FragCoord, _753, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4506 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput{ fa_fx_p, _4181.color, _4181.world_pos, _4181.screen_uv, _4181.time, _4181.mode, _4181.custom, _4181.life };\n    QuadSurface param_15 = QuadSurface{ _4506 };\n    fragment0(param_14, param_15, mask, mask_smp);\n    _4506 = param_15.color;\n    out.frag_color = param_15.color;\n    if (_3877)\n    {\n        float4 param_16 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_16, tex, smp, in.xform, in.color, fa_fx_glyph, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_3889)\n    {\n        float4 _4206 = out.frag_color;\n        float3 param_17 = in.color2.xyz;\n        float3 _4211 = scene_rgb(param_17, in.xform);\n        float3 _4215 = mix(_4206.xyz, _4211, float3(in.color2.w));\n        out.frag_color.x = _4215.x;\n        out.frag_color.y = _4215.y;\n        out.frag_color.z = _4215.z;\n    }\n    if (_3909)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4238 = _753.fog_col.w > 0.0;\n    bool _4246;\n    if (!_4238)\n    {\n        _4246 = _753.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4246 = _4238;\n    }\n    if (_4246)\n    {\n        float3 _4260 = float3(in.world_xy, in.world_z) - _753.fog_eye.xyz;\n        float _4266 = dot(_4260, _753.fog_c.xyz);\n        bool _4270 = _753.fog_c.w > 0.5;\n        float _4271;\n        if (_4270)\n        {\n            _4271 = _4266;\n        }\n        else\n        {\n            _4271 = length(_4260);\n        }\n        float _4283 = _4271 - _753.fog_b.x;\n        if (_4283 > 0.0)\n        {\n            float _4292 = _753.fog_col.w * _4283;\n            float tau = _4292 * _4292;\n            if (_753.fog_b.y > 0.0)\n            {\n                float _4308;\n                if (_4270)\n                {\n                    _4308 = in.world_xy.y - (_753.fog_c.y * _4266);\n                }\n                else\n                {\n                    _4308 = _753.fog_eye.y;\n                }\n                float _4329 = mix(_4308, in.world_xy.y, fast::clamp(_753.fog_b.x / _4271, 0.0, 1.0));\n                float _4333 = in.world_xy.y - _4329;\n                float _4338 = _4329 - _753.fog_b.z;\n                float _4343 = in.world_xy.y - _753.fog_b.z;\n                bool _4346 = _4338 <= 0.0;\n                bool _4347 = !_4346;\n                bool _4353;\n                if (_4347)\n                {\n                    _4353 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4353 = _4346;\n                }\n                float _4354;\n                if (_4353)\n                {\n                    _4354 = _753.fog_b.y;\n                }\n                else\n                {\n                    _4354 = _753.fog_b.y * exp(-fast::min(_753.fog_b.w * _4338, 80.0));\n                }\n                bool _4381;\n                if (_4347)\n                {\n                    _4381 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4381 = _4346;\n                }\n                float _4382;\n                if (_4381)\n                {\n                    _4382 = _753.fog_b.y * _4338;\n                }\n                else\n                {\n                    _4382 = (_753.fog_b.y * (1.0 - exp(-fast::min(_753.fog_b.w * _4338, 80.0)))) / _753.fog_b.w;\n                }\n                bool _4407 = _4343 <= 0.0;\n                bool _4414;\n                if (!_4407)\n                {\n                    _4414 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4414 = _4407;\n                }\n                float _4415;\n                if (_4414)\n                {\n                    _4415 = _753.fog_b.y * _4343;\n                }\n                else\n                {\n                    _4415 = (_753.fog_b.y * (1.0 - exp(-fast::min(_753.fog_b.w * _4343, 80.0)))) / _753.fog_b.w;\n                }\n                float _4442;\n                if (abs(_4333) < 0.001000000047497451305389404296875)\n                {\n                    _4442 = _4354;\n                }\n                else\n                {\n                    _4442 = (_4415 - _4382) / _4333;\n                }\n                tau += (_4283 * fast::max(_4442, 0.0));\n            }\n            float4 _4465 = out.frag_color;\n            float3 _4473 = mix(_4465.xyz, _753.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4473.x;\n            out.frag_color.y = _4473.y;\n            out.frag_color.z = _4473.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_753",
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
