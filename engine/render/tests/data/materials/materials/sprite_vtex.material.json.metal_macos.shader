{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "metal_macos",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, texture2d<float> fa_vs_mask, sampler fa_vs_mask_smp)\n{\n    v.world_pos.x += (fa_vs_mask.sample(fa_vs_mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125), level(0.0)).x * 40.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _96 [[buffer(0)]], texture2d<float> fa_vs_mask [[texture(0)]], sampler fa_vs_mask_smp [[sampler(7)]])\n{\n    main0_out out = {};\n    float3 _198 = in.position;\n    float2 _199 = in.texcoord0;\n    float4 _200 = in.color0;\n    if (_96.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex{ _198, _199, _200 };\n    vertex0(param_1, fa_vs_mask, fa_vs_mask_smp);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    out.gl_Position = _96.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _96.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _176 = mod(in.params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 3.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = in.shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    out.fa_fx_v = _191;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n    float4 fa_fg_eye;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1403 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1413 = _1403 + float3(dot(_1403, _1403.yzx + float3(33.3300018310546875)));\n    return fract((_1413.x + _1413.y) * _1413.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1498 = int(fa_fx_v + 0.5);\n    int t = _1498;\n    int param = _1498;\n    float4 _1502 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    float4 h0 = _1502;\n    fa_fx_glyph = _1502.x < (-0.5);\n    float4 gframe = float4(0.0);\n    float2 gcell = float2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1528 = t;\n        int _1529 = _1528 + int(h0.x - 0.5);\n        t = _1529;\n        int param_2 = _1529;\n        h0 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    }\n    int param_3 = t + 1;\n    float4 _1537 = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n    int param_4 = t + 2;\n    float4 _1542 = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1549 = int(h0.x + 0.5);\n    fa_fx_mask = _1549;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1542.xy;\n    float2 cell = gcell;\n    float2 _1564;\n    if (fa_fx_glyph)\n    {\n        _1564 = gframe.xy;\n    }\n    else\n    {\n        _1564 = _1537.xy;\n    }\n    float2 lo = _1564;\n    float2 _1575;\n    if (fa_fx_glyph)\n    {\n        _1575 = gframe.zw;\n    }\n    else\n    {\n        _1575 = _1537.zw;\n    }\n    float2 hi = _1575;\n    if (h0.y > 0.5)\n    {\n        float2 _1591 = _1537.xy;\n        float2 _1594 = _1537.zw;\n        float2 _1598 = floor(((uv - _1591) / _1594) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1598;\n        float2 _1605 = _1591 + (_1598 * _1594);\n        lo = _1605;\n        hi = _1605 + _1542.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1549 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1549 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1549 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1549 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1549 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1549 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1549 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1549 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1753 = (_1549 & 256) != 0;\n    if (_1753)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1549 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1777 = (_1549 & 1024) != 0;\n    if (_1777)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1789 = (_1549 & 2048) != 0;\n    if (_1789)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1801 = (_1549 & 4096) != 0;\n    if (_1801)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1549 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1549 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1549 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1549 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1880 = (_1549 & 131072) != 0;\n    if (_1880)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1549 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1909 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1789)\n        {\n            float _1923 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            float2 _1928 = (lo + hi) * 0.5;\n            p = _1928 + ((p - _1928) * float2(1.0 / _1923, _1923));\n        }\n        if (_1880)\n        {\n            float _1948;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1948 = 1.0 - _1909.y;\n            }\n            else\n            {\n                _1948 = _1909.y;\n            }\n            float _1958 = fast::clamp(_1948, 0.0, 1.0);\n            float2 _4956 = p;\n            _4956.x = _4956.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1958) * _1958) * fa_fx_upp.x);\n            p = _4956;\n        }\n        if (_1777)\n        {\n            float2 _1992 = (p - lo) / fa_fx_upp;\n            float _1997 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _2001 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1992.y * _1997) + _2001), fa_fx_wave.y * sin((_1992.x * _1997) + _2001)) * fa_fx_upp);\n        }\n        if (_1753)\n        {\n            float _2046 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float2 param_33 = float2(_2046, fa_fx_glitch.w);\n            float2 param_34 = float2(_2046 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4965 = p;\n                _4965.x = _4965.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4965;\n            }\n        }\n        if (_1801)\n        {\n            float2 _2095 = (p - lo) / fa_fx_upp;\n            float2 _2101 = (hi - lo) / fa_fx_upp;\n            float2 _2120 = lo + ((floor((floor(_2095 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _2123 = _2095.x;\n            bool _2124 = _2123 >= 0.0;\n            bool _2130;\n            if (_2124)\n            {\n                _2130 = _2095.y >= 0.0;\n            }\n            else\n            {\n                _2130 = _2124;\n            }\n            bool _2138;\n            if (_2130)\n            {\n                _2138 = _2123 <= _2101.x;\n            }\n            else\n            {\n                _2138 = _2130;\n            }\n            bool _2146;\n            if (_2138)\n            {\n                _2146 = _2095.y <= _2101.y;\n            }\n            else\n            {\n                _2146 = _2138;\n            }\n            float2 _2148;\n            if (_2146)\n            {\n                float2 _2154 = fa_fx_upp * 0.5;\n                _2148 = fast::clamp(_2120, lo + _2154, hi - _2154);\n            }\n            else\n            {\n                _2148 = _2120;\n            }\n            p = _2148;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform, thread bool& fa_fx_glyph)\n{\n    float4 _2170 = tex.sample(smp, p, level(0.0));\n    if (fa_fx_glyph)\n    {\n        return float4(1.0, 1.0, 1.0, _2170.x);\n    }\n    float3 param = _2170.xyz;\n    float param_1 = xform.y;\n    float3 _2184 = fa_tex_fix(param, param_1);\n    return float4(_2184, _2170.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _2196 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2202 = _2196.x;\n    bool _2204 = p.x >= (fa_fx_lo.x - _2202);\n    bool _2215;\n    if (_2204)\n    {\n        _2215 = p.y >= (fa_fx_lo.y - _2196.y);\n    }\n    else\n    {\n        _2215 = _2204;\n    }\n    bool _2226;\n    if (_2215)\n    {\n        _2226 = p.x <= (fa_fx_hi.x + _2202);\n    }\n    else\n    {\n        _2226 = _2215;\n    }\n    bool _2237;\n    if (_2226)\n    {\n        _2237 = p.y <= (fa_fx_hi.y + _2196.y);\n    }\n    else\n    {\n        _2237 = _2226;\n    }\n    return _2237;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_fx_recolor(thread float3& c, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2251;\n        if (xform.x > 0.5)\n        {\n            float3 param = fast::max(c, float3(0.0));\n            float3 _2257 = fa_linear_to_srgb(param);\n            _2251 = _2257;\n        }\n        else\n        {\n            _2251 = c;\n        }\n        float3 res = c;\n        int _2270 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2270; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2294 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n            float3 param_3 = _2294.xyz;\n            float3 _2309 = scene_rgb(param_3, xform);\n            res = mix(res, _2309, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2251, fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp).xyz))) * _2294.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = fast::max(((c * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), float3(0.0));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform, fa_fx_glyph);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4981 = t;\n        _4981.w = 0.0;\n        t = _4981;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2379 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2383 = fa_fx_p - _2379;\n        float2 param_2 = _2383;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform, fa_fx_glyph);\n        float2 _2389 = fa_fx_p + _2379;\n        float2 param_3 = _2389;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform, fa_fx_glyph);\n        float2 param_4 = _2383;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4983 = tr;\n            _4983.w = 0.0;\n            tr = _4983;\n        }\n        float2 param_5 = _2389;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4985 = tb;\n            _4985.w = 0.0;\n            tb = _4985;\n        }\n        float _2418 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _2439;\n        if (_2418 > 9.9999997473787516355514526367188e-06)\n        {\n            _2439 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_2418);\n        }\n        else\n        {\n            _2439 = t.xyz;\n        }\n        t = float4(_2439, _2418);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2462 = fa_fx_recolor(param_6, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n        float4 _4996 = t;\n        _4996.x = _2462.x;\n        _4996.y = _2462.y;\n        _4996.z = _2462.z;\n        t = _4996;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _1001 = tex.sample(smp, p);\n    float3 param = _1001.xyz;\n    float param_1 = xform.y;\n    float3 _1011 = fa_tex_fix(param, param_1);\n    return float4(_1011, _1001.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2474;\n    if (fa_fx_v > 0.5)\n    {\n        _2474 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2474 = tex_color(param, tex, smp, xform);\n    }\n    return _2474;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _1045, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _3296 = (world_xy * _1045.gi_xf.xy) + _1045.gi_xf.zw;\n    float4 _3303 = fx_gi_tex.sample(light_smp, _3296, level(0.0));\n    float _3306 = _3296.x;\n    bool _3307 = _3306 >= 0.0;\n    bool _3313;\n    if (_3307)\n    {\n        _3313 = _3296.y >= 0.0;\n    }\n    else\n    {\n        _3313 = _3307;\n    }\n    bool _3319;\n    if (_3313)\n    {\n        _3319 = _3306 <= 1.0;\n    }\n    else\n    {\n        _3319 = _3313;\n    }\n    bool _3325;\n    if (_3319)\n    {\n        _3325 = _3296.y <= 1.0;\n    }\n    else\n    {\n        _3325 = _3319;\n    }\n    bool _3332;\n    if (_3325)\n    {\n        _3332 = _3303.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3332 = _3325;\n    }\n    float3 _3333;\n    if (_3332)\n    {\n        _3333 = (_3303.xyz / float3(_3303.w)) * _1045.gi_p.x;\n    }\n    else\n    {\n        _3333 = float3(0.0);\n    }\n    return _3333;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, sampler shadow_smp, texture2d<float> shadow_tex)\n{\n    float4 _501 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_501.x * 255.0) + 0.5) * 256.0) + floor((_501.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, sampler shadow_smp, texture2d<float> shadow_tex)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0 * floor(_598 * 0.0009765625));\n    float _611 = _608 + 1.0;\n    float i1 = _611;\n    if (_611 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_smp, shadow_tex) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_smp, shadow_tex) * radius) - dist) + 0.5, 0.0, 1.0), tt - _598);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, sampler shadow_smp, texture2d<float> shadow_tex)\n{\n    float _648 = length(d);\n    float result = 1.0;\n    if (_648 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _659 = precise::atan2(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0)\n        {\n            _662 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875;\n        float _681 = fast::min((size * 10.0) / _648, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0 * floor(_706 * 0.0009765625));\n            float _720 = shadow_texel(param, param_1, shadow_smp, shadow_tex) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _751 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _648)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _775 = 1.0 - (0.800000011920928955078125 * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_smp, shadow_tex));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, sampler shadow_smp, texture2d<float> shadow_tex)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _533 = precise::atan2(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0)\n    {\n        _536 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875;\n    float _553 = fast::min(floor(_548), 1023.0);\n    float _560 = _553 + 1.0;\n    float i1 = _560;\n    if (_560 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_smp, shadow_tex) * radius) - _522) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_smp, shadow_tex) * radius) - _522) + 0.5, 0.0, 1.0), _548 - _553);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, sampler shadow_smp, texture2d<float> shadow_tex)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_smp, shadow_tex);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_smp, shadow_tex);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _855 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5;\n    float2 c = float2(_859, 0.5 - _855.y);\n    bool _867 = _859 >= 0.0;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    float2 _887 = c;\n    float2 _892 = fast::clamp(_887, float2(0.001953125), float2(0.998046875));\n    c = _892;\n    return float3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _1045, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_1045.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _1045.light_cookie[i];\n    float4 param_1 = _1045.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3270 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _3270.xy, level(0.0));\n    return cookie_value(param_3) * _3270.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, sampler shadow_smp, texture2d<float> shadow_tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _1045, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _3355 = _1045.lit.y > 0.5;\n    if (_3355)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _1045.normal_uv.xy) + _1045.normal_uv.zw), gradient2d(fa_fx_ddx * _1045.normal_uv.xy, fa_fx_ddy * _1045.normal_uv.xy)).xyz;\n        float param_1 = xform.z;\n        float3 _3391 = fa_tex_fix(param, param_1);\n        float3 _3394 = (_3391 * 2.0) - float3(1.0);\n        float _3401 = cos(params.y);\n        float _3403 = sin(params.y);\n        n = fast::normalize(float3((float2(_3401, _3403) * _3394.x) + ((float2(-_3403, _3401) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3394.y), fast::max(_3394.z, 0.0500000007450580596923828125)));\n    }\n    bool _3436 = !_3355;\n    bool _3442;\n    if (_3436)\n    {\n        _3442 = _1045.lit.z > 0.5;\n    }\n    else\n    {\n        _3442 = _3436;\n    }\n    float3 _3445;\n    if (_3442)\n    {\n        _3445 = _1045.flat_ambient.xyz;\n    }\n    else\n    {\n        _3445 = _1045.ambient.xyz;\n    }\n    float3 total = _3445;\n    if (_1045.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_1045, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _3470;\n    if (_3442)\n    {\n        _3470 = _1045.lit.z < 1.5;\n    }\n    else\n    {\n        _3470 = _3442;\n    }\n    if (_3470)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _1045.light_map.xy), level(0.0)).xyz * _1045.light_map.z);\n    }\n    float3 l;\n    float _3596;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3507;\n        if (!_3442)\n        {\n            _3507 = float(i) >= _1045.lit.x;\n        }\n        else\n        {\n            _3507 = _3442;\n        }\n        if (_3507)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_1045.light_pos[i].w < 0.0)\n        {\n            l = _1045.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3533 = _1045.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3533) / fast::max(_1045.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _1045.light_color[i].w);\n            float3 _3552 = float3(_3533, _1045.light_pos[i].z);\n            l = _3552 / float3(fast::max(length(_3552), 9.9999997473787516355514526367188e-05));\n            if (_1045.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _1045.light_shadow_v[i].x;\n                float param_3 = _1045.light_shadow_v[i].y;\n                float2 param_4 = -_3533;\n                float param_5 = _1045.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_smp, shadow_tex);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3533;\n            att *= cookie_att(param_6, param_7, _1045, fx_cookie_tex, light_smp);\n        }\n        if (_3355)\n        {\n            _3596 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3596 = 1.0;\n        }\n        total += (_1045.light_color[i].xyz * (att * _3596));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _1045, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3855 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3859 = uv * _3855;\n    float _3865 = _3855.x;\n    float _3867 = _3855.y;\n    float _3869 = fast::clamp(shape_rs.x, 0.0, fast::min(_3865, _3867));\n    float2 _3880 = (abs(_3859) - _3855) + float2(_3869);\n    float d = (length(fast::max(_3880, float2(0.0))) + fast::min(fast::max(_3880.x, _3880.y), 0.0)) - _3869;\n    float ax = params.y;\n    bool _3901 = params.y > 15.0;\n    if (_3901)\n    {\n        ax -= 20.0;\n    }\n    float _3912;\n    if (ax <= (-1.5))\n    {\n        _3912 = (-2.0) - ax;\n    }\n    else\n    {\n        _3912 = 0.0;\n    }\n    if (_3912 > 0.0)\n    {\n        float _3926 = _3912 * 0.5;\n        d = abs(d + _3926) - _3926;\n    }\n    float _3934 = fwidth(d);\n    float _3935 = fast::max(_3934, 9.9999997473787516355514526367188e-05);\n    float _3945 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3935)), 0.0, 1.0);\n    float _3950;\n    if (shape_rs.y > _3935)\n    {\n        _3950 = (_3945 * _3945) * (3.0 - (2.0 * _3945));\n    }\n    else\n    {\n        _3950 = _3945;\n    }\n    float4 c = color;\n    bool _3970 = (_3912 <= 0.0) && (ax > (-0.5));\n    if (_3970)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3984 = cos(ax);\n            float _3986 = sin(ax);\n            g = ((dot(_3859, float2(_3984, _3986)) / fast::max((abs(_3984) * _3865) + (abs(_3986) * _3867), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3901)\n        {\n            float4 _4029 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _4029;\n            float3 param = _4029.xyz;\n            float param_1 = xform.y;\n            float3 _4036 = fa_tex_fix(param, param_1);\n            float4 _5061 = c;\n            _5061.x = _4036.x;\n            _5061.y = _4036.y;\n            _5061.z = _4036.z;\n            c = _5061;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _4048 = scene_rgb(param_2, xform);\n            float4 _4073 = mix(float4(color.xyz * color.w, color.w), float4(_4048 * color2.w, color2.w), float4(g));\n            float _4075 = _4073.w;\n            float3 _4077;\n            if (_4075 > 9.9999997473787516355514526367188e-06)\n            {\n                _4077 = _4073.xyz / float3(_4075);\n            }\n            else\n            {\n                _4077 = color.xyz;\n            }\n            c = float4(_4077, _4075);\n        }\n    }\n    float4 _5070 = c;\n    _5070.w = _5070.w * _3950;\n    c = _5070;\n    if (_3970 || (shape_rs.y > 0.0))\n    {\n        float _4122 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1045.fa_target.w, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _4131 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _4131 + float3(_4122 * 0.0039215688593685626983642578125);\n            float3 _4137 = fa_srgb_to_linear(param_4);\n            float4 _5073 = c;\n            _5073.x = _4137.x;\n            _5073.y = _4137.y;\n            _5073.z = _4137.z;\n            c = _5073;\n        }\n        else\n        {\n            float4 _4147 = c;\n            float3 _4150 = _4147.xyz + float3(_4122 * 0.0039215688593685626983642578125);\n            float4 _5080 = _4147;\n            _5080.x = _4150.x;\n            _5080.y = _4150.y;\n            _5080.z = _4150.z;\n            c = _5080;\n        }\n        float4 _5085 = c;\n        _5085.w = fast::clamp(_5085.w + ((_4122 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5085.w)), 0.0, 1.0);\n        c = _5085;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, sampler shadow_smp, texture2d<float> shadow_tex, texture2d<float> tex, sampler smp, constant quad_fs_params& _1045, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params)\n{\n    float2 _3633 = float2(_1045.fx_rim_uv.x, 0.0);\n    float4 _3637 = tex.sample(smp, (fa_fx_p - _3633), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3638 = _3637.w;\n    float4 _3650 = tex.sample(smp, (fa_fx_p + _3633), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3651 = _3650.w;\n    float2 _3659 = float2(0.0, _1045.fx_rim_uv.y);\n    float4 _3663 = tex.sample(smp, (fa_fx_p - _3659), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3664 = _3663.w;\n    float4 _3676 = tex.sample(smp, (fa_fx_p + _3659), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3677 = _3676.w;\n    float _3692 = _3638 - _3651;\n    float _3695 = _3677 - _3664;\n    float _3705 = cos(params.y);\n    float _3707 = sin(params.y);\n    float2 _3733 = ((float2(_3705, _3707) * _3692) + ((float2(-_3707, _3705) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3695)) / float2(fast::max(length(float2(_3692, _3695)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _1045.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_1045.light_pos[i].w < 0.0)\n        {\n            to_l = _1045.light_pos[i].xy / float2(fast::max(length(_1045.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3779 = _1045.light_pos[i].xy - world_xy;\n            float _3782 = length(_3779);\n            att = powr(fast::clamp(1.0 - (_3782 / fast::max(_1045.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _1045.light_color[i].w);\n            to_l = _3779 / float2(fast::max(_3782, 9.9999997473787516355514526367188e-05));\n            if (_1045.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _1045.light_shadow_v[i].x;\n                float param_1 = _1045.light_shadow_v[i].y;\n                float2 param_2 = -_3779;\n                float param_3 = _1045.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_smp, shadow_tex);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3779;\n            att *= cookie_att(param_4, param_5, _1045, fx_cookie_tex, light_smp);\n        }\n        sum += (_1045.light_color[i].xyz * (att * fast::max(dot(_3733, to_l), 0.0)));\n    }\n    return (sum * _1045.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3638, _3651), fast::min(_3664, _3677))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _1045)\n{\n    float2 _1056 = (gl_FragCoord.xy - float2(_1045.fa_target.w, 0.0)) * _1045.fa_target.xy;\n    float _1060 = _1056.y;\n    return float2(_1056.x, mix(_1060, 1.0 - _1060, _1045.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _1045, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _1096 = base_mode < 0.5;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _1045), _1045.fa_time.x, base_mode, float4(0.0), _1108 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _1128 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _1128.x;\n    s.color.y = _1128.y;\n    s.color.z = _1128.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float4 _1160 = tex.sample(smp, fast::clamp(p, lo, hi), level(0.0));\n    float _1165;\n    if (fa_fx_glyph)\n    {\n        _1165 = _1160.x;\n    }\n    else\n    {\n        _1165 = _1160.w;\n    }\n    bool _1178 = p.x >= lo.x;\n    bool _1186;\n    if (_1178)\n    {\n        _1186 = p.y >= lo.y;\n    }\n    else\n    {\n        _1186 = _1178;\n    }\n    bool _1194;\n    if (_1186)\n    {\n        _1194 = p.x <= hi.x;\n    }\n    else\n    {\n        _1194 = _1186;\n    }\n    bool _1202;\n    if (_1194)\n    {\n        _1202 = p.y <= hi.y;\n    }\n    else\n    {\n        _1202 = _1194;\n    }\n    return _1202 ? _1165 : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1427 = floor(p);\n    float2 _1430 = fract(p);\n    float2 _1439 = (_1430 * _1430) * (float2(3.0) - (_1430 * 2.0));\n    float2 param = _1427;\n    float2 param_1 = _1427 + float2(1.0, 0.0);\n    float _1450 = _1439.x;\n    float2 param_2 = _1427 + float2(0.0, 1.0);\n    float2 param_3 = _1427 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1450), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1450), _1439.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _1211 = float((i % 3) - 1);\n    float2 d = float2(_1211, float((i / 3) - 1));\n    bool _1219 = _1211 != 0.0;\n    bool _1225;\n    if (_1219)\n    {\n        _1225 = d.y != 0.0;\n    }\n    else\n    {\n        _1225 = _1219;\n    }\n    if (_1225 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float m = float(lowest);\n    float _1255;\n    float _1307;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1255 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1255 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1255;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1255) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1305 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n            if (lowest)\n            {\n                _1307 = fast::min(m, _1305);\n            }\n            else\n            {\n                _1307 = fast::max(m, _1305);\n            }\n            m = _1307;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float s = 0.0;\n    float _1328 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1344 = (radius * float(k)) / _1328;\n        float _1351 = 1.0 - (float(k - 1) / _1328);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1344) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1351 * fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph));\n        }\n    }\n    return (s / (4.0 * (_1328 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread bool& fa_fx_glyph, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2498 = fa_fx_p - fa_fx_lo;\n    float2 _2503 = _2498 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2507 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2508 = fa_fx_lo - _2507;\n    float2 _2513 = fa_fx_hi + _2507;\n    bool _2519 = fa_fx_p.x >= _2508.x;\n    bool _2527;\n    if (_2519)\n    {\n        _2527 = fa_fx_p.y >= _2508.y;\n    }\n    else\n    {\n        _2527 = _2519;\n    }\n    bool _2535;\n    if (_2527)\n    {\n        _2535 = fa_fx_p.x <= _2513.x;\n    }\n    else\n    {\n        _2535 = _2527;\n    }\n    bool _2543;\n    if (_2535)\n    {\n        _2543 = fa_fx_p.y <= _2513.y;\n    }\n    else\n    {\n        _2543 = _2535;\n    }\n    bool inside = _2543;\n    bool _2545 = !_2543;\n    bool _2551;\n    if (_2545)\n    {\n        _2551 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2551 = _2545;\n    }\n    if (_2551)\n    {\n        float2 _2558 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2558;\n        bool _2563 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2572;\n        if (!_2563)\n        {\n            float2 param_1 = fa_fx_p + _2558;\n            _2572 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2572 = _2563;\n        }\n        inside = _2572;\n    }\n    float _2575;\n    if (inside)\n    {\n        _2575 = c.w;\n    }\n    else\n    {\n        _2575 = 0.0;\n    }\n    float alpha = _2575;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2508;\n    float2 param_4 = _2513;\n    float _2592 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2498) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2635 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2642 = smoothstep(_2635, _2635 + 0.0199999995529651641845703125, n);\n        float _2646 = _2635 + fa_fx_dis_b.x;\n        alpha *= _2642;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2666 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2666, float3(((1.0 - smoothstep(_2646, _2646 + 0.0199999995529651641845703125, n)) * _2642) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2705 = ((dot(_2503 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2716 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2722 = smoothstep(_2716, _2716 + 0.0199999995529651641845703125, _2705);\n        float _2726 = _2716 + fa_fx_burn_c.x;\n        alpha *= _2722;\n        float3 _2765 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2769 = scene_rgb(param_7, xform);\n        float3 _2772 = mix(_2765, _2769, float3((((1.0 - smoothstep(_2726, _2726 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2705)) * _2722) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2772;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2777 = scene_rgb(param_8, xform);\n        rgb = mix(_2772, _2777, float3(((1.0 - smoothstep(_2726, _2726 + 0.0199999995529651641845703125, _2705)) * _2722) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2798 = cos(fa_fx_grad_b.w);\n            float _2801 = sin(fa_fx_grad_b.w);\n            float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2503 - float2(0.5), float2(_2798, _2801)) / ((abs(_2798) + abs(_2801)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            float3 _2829 = scene_rgb(param_9, xform);\n            rgb = mix(rgb, _2829, float3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2864 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2880 = scene_rgb(param_11, xform);\n            rgb = mix(rgb, ((_2880 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2864))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2864), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2508;\n            float2 param_14 = _2513;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2938 = scene_rgb(param_19, xform);\n            rgb = mix(rgb, _2938, float3((_2592 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp, fa_fx_glyph))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2957 = scene_rgb(param_20, xform);\n            rgb = mix(rgb, _2957, float3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2990 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2995 = 0.5 * _2990;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _3013 = scene_rgb(param_21, xform);\n            rgb = mix(rgb, _3013, float3((1.0 - smoothstep(0.0, _2995, abs(((dot(_2503 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2990, 1.0 + _2995, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    float4 acc = float4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3029 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3047 = int(fa_fx_shad_b.w + 0.5);\n            float2 _3051 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _3051;\n            float2 param_23 = _2508;\n            float2 param_24 = _2513;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp, fa_fx_glyph);\n            for (int i = 0; i < _3047; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                float2 param_27 = _3051 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2508;\n                float2 param_29 = _2513;\n                s += fa_fx_a(param_27, param_28, param_29, tex, smp, fa_fx_glyph);\n            }\n            float _3103 = ((s / (2.0 + float(_3047))) * fa_fx_shad_a.w) * _3029;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _3107 = scene_rgb(param_30, xform);\n            acc = float4(_3107 * _3103, _3103);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2508;\n            float2 param_33 = _2513;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3143 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp, fa_fx_glyph) * fa_fx_glow_a.w, 0.0, 1.0) * _3029;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _3147 = scene_rgb(param_37, xform);\n            acc = float4(_3147 * _3143, _3143) + (acc * (1.0 - _3143));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2508;\n            float2 param_40 = _2513;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3192 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp, fa_fx_glyph) * (1.0 - _2592)) * fa_fx_outl_a.w) * _3029;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _3196 = scene_rgb(param_45, xform);\n            acc = float4(_3196 * _3192, _3192) + (acc * (1.0 - _3192));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    float4 _3221 = acc;\n    float4 _3225 = float4(rgb * alpha, alpha) + (_3221 * (1.0 - alpha));\n    acc = _3225;\n    float3 _3229;\n    if (_3225.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3229 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _3229 = rgb;\n    }\n    return float4(_3229, acc.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_fg_tex, sampler shadow_smp)\n{\n    int _200 = int(g0.w);\n    float2 _216 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _221 = int2(_216);\n    int2 _232 = min((_221 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _237 = _216 - float2(_221);\n    int2 _263 = int2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    float4 _295 = float4(_237.x);\n    return mix(mix(fa_fg_tex.read(uint2((_263 + _221)), 0), fa_fg_tex.read(uint2((_263 + int2(_232.x, _221.y))), 0), _295), mix(fa_fg_tex.read(uint2((_263 + int2(_221.x, _232.y))), 0), fa_fg_tex.read(uint2((_263 + _232)), 0), _295), float4(_237.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_fg_tex, sampler shadow_smp)\n{\n    float _341 = fast::clamp(r, 0.0, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0 + (((g0.z - 1.0) * log(_341 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _371 = g0.z - 1.0;\n    int _373 = int(fast::clamp(floor(_346), 0.0, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = fast::clamp((_341 - _377) / fast::max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_373 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _373 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_fg_tex, shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _373;\n    float2 param_7 = s;\n    float4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_fg_tex, shadow_smp);\n    float _444 = _441.w;\n    float _448 = fast::max(_444 - lo.w, 0.0);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05)\n    {\n        float _456 = -_448;\n        _452 = (1.0 - exp(_456 * _415)) / (1.0 - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return float4(mix(lo.xyz, _441.xyz, float3(_452)), exp(-mix(lo.w, _444, _415)));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _1045 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> mask [[texture(4)]], texture2d<float> fx_emissive_tex [[texture(5)]], texture2d<float> fx_cookie_tex [[texture(6)]], texture2d<float> fx_gi_tex [[texture(7)]], texture2d<float> fa_fg_tex [[texture(8)]], texture2d<float> fa_fx_tex [[texture(9)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler mask_smp [[sampler(3)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float2 fa_fx_ddx = dfdx(in.uv);\n    float2 fa_fx_ddy = dfdy(in.uv);\n    bool fa_fx_glyph = false;\n    int fa_fx_pass = 0;\n    bool _4176 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_4176)\n    {\n        fa_fx_begin(in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _4188 = in.params.x > 31.5;\n    if (_4188)\n    {\n        mode -= 32.0;\n    }\n    float _4196 = mode;\n    bool _4198 = _4196 > 15.5;\n    if (_4198)\n    {\n        mode -= 16.0;\n    }\n    float _4206 = mode;\n    bool _4208 = _4206 > 7.5;\n    if (_4208)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_4198)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_smp, shadow_tex, smp, in.xform, gl_FragCoord, _1045, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, _1045, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_4198)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_smp, shadow_tex, smp, in.xform, gl_FragCoord, _1045, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _4266 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _4268 = _4266 * in.color;\n                float4 param_4 = _4268;\n                float param_5 = mode;\n                float _4275 = _4268.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_smp, shadow_tex, smp, in.xform, gl_FragCoord, _1045, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), _4275);\n                if (_1045.fx_rim.w > 0.5)\n                {\n                    float param_6 = _4275;\n                    float param_7 = mode;\n                    float4 _4291 = out.frag_color;\n                    float3 _4293 = _4291.xyz + rim_color(param_6, param_7, shadow_smp, shadow_tex, tex, smp, _1045, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fa_fx_ddx, fa_fx_ddy, in.params);\n                    out.frag_color.x = _4293.x;\n                    out.frag_color.y = _4293.y;\n                    out.frag_color.z = _4293.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4176)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            out.frag_color = float4(0.0);\n                        }\n                        else\n                        {\n                            float4 _4315 = fa_fx_picture(tex, smp, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                            float3 param_8 = in.color.xyz;\n                            float3 _4319 = fa_fx_recolor(param_8, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                            out.frag_color = float4(_4319 * _4315.xyz, in.color.w * _4315.w);\n                        }\n                    }\n                    else\n                    {\n                        out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                    }\n                }\n                else\n                {\n                    float _4351 = length(in.uv);\n                    float _4354 = fwidth(_4351);\n                    float _4355 = fast::max(_4354, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _4351) / _4355) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _4351) / _4355) + 0.5, 0.0, 1.0) * fast::clamp(((_4351 - in.params.y) / _4355) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4395 = fast::clamp(1.0 - _4351, 0.0, 1.0);\n                            cov = (_4395 * _4395) * (3.0 - (2.0 * _4395));\n                        }\n                    }\n                    float3 _4404;\n                    if (_4198)\n                    {\n                        float4 param_9 = in.color;\n                        float param_10 = 5.0;\n                        _4404 = lit_color(param_9, param_10, shadow_smp, shadow_tex, smp, in.xform, gl_FragCoord, _1045, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _4404 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_4404, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_1045.fx_emit.w > 0.5)\n    {\n        float3 e = _1045.fx_emit.xyz;\n        if (_1045.fx_emit.w > 1.5)\n        {\n            float3 param_11 = fx_emissive_tex.sample(smp, ((fa_fx_p * _1045.fx_emit_uv.xy) + _1045.fx_emit_uv.zw), gradient2d(fa_fx_ddx * _1045.fx_emit_uv.xy, fa_fx_ddy * _1045.fx_emit_uv.xy)).xyz;\n            float param_12 = _1045.fx_emit.w - 2.0;\n            float3 _4468 = fa_tex_fix(param_11, param_12);\n            e *= _4468;\n        }\n        float4 _4472 = out.frag_color;\n        float3 _4474 = _4472.xyz + e;\n        out.frag_color.x = _4474.x;\n        out.frag_color.y = _4474.y;\n        out.frag_color.z = _4474.z;\n    }\n    float param_13 = mode;\n    QuadInput _4484 = fa_quad_input(param_13, gl_FragCoord, _1045, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4886 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput{ fa_fx_p, _4484.color, _4484.world_pos, _4484.screen_uv, _4484.time, _4484.mode, _4484.custom, _4484.life };\n    QuadSurface param_15 = QuadSurface{ _4886 };\n    fragment0(param_14, param_15, mask, mask_smp);\n    _4886 = param_15.color;\n    out.frag_color = param_15.color;\n    if (_4176)\n    {\n        float4 param_16 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_16, tex, smp, in.xform, in.color, fa_fx_glyph, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_4188)\n    {\n        float4 _4509 = out.frag_color;\n        float3 param_17 = in.color2.xyz;\n        float3 _4514 = scene_rgb(param_17, in.xform);\n        float3 _4518 = mix(_4509.xyz, _4514, float3(in.color2.w));\n        out.frag_color.x = _4518.x;\n        out.frag_color.y = _4518.y;\n        out.frag_color.z = _4518.z;\n    }\n    if (_4208)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4541 = _1045.fog_col.w > 0.0;\n    bool _4549;\n    if (!_4541)\n    {\n        _4549 = _1045.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4549 = _4541;\n    }\n    if (_4549)\n    {\n        float3 _4563 = float3(in.world_xy, in.world_z) - _1045.fog_eye.xyz;\n        float _4569 = dot(_4563, _1045.fog_c.xyz);\n        bool _4573 = _1045.fog_c.w > 0.5;\n        float _4574;\n        if (_4573)\n        {\n            _4574 = _4569;\n        }\n        else\n        {\n            _4574 = length(_4563);\n        }\n        float _4586 = _4574 - _1045.fog_b.x;\n        if (_4586 > 0.0)\n        {\n            float _4595 = _1045.fog_col.w * _4586;\n            float tau = _4595 * _4595;\n            if (_1045.fog_b.y > 0.0)\n            {\n                float _4611;\n                if (_4573)\n                {\n                    _4611 = in.world_xy.y - (_1045.fog_c.y * _4569);\n                }\n                else\n                {\n                    _4611 = _1045.fog_eye.y;\n                }\n                float _4632 = mix(_4611, in.world_xy.y, fast::clamp(_1045.fog_b.x / _4574, 0.0, 1.0));\n                float _4636 = in.world_xy.y - _4632;\n                float _4641 = _4632 - _1045.fog_b.z;\n                float _4646 = in.world_xy.y - _1045.fog_b.z;\n                bool _4649 = _4641 <= 0.0;\n                bool _4650 = !_4649;\n                bool _4656;\n                if (_4650)\n                {\n                    _4656 = _1045.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4656 = _4649;\n                }\n                float _4657;\n                if (_4656)\n                {\n                    _4657 = _1045.fog_b.y;\n                }\n                else\n                {\n                    _4657 = _1045.fog_b.y * exp(-fast::min(_1045.fog_b.w * _4641, 80.0));\n                }\n                bool _4684;\n                if (_4650)\n                {\n                    _4684 = _1045.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4684 = _4649;\n                }\n                float _4685;\n                if (_4684)\n                {\n                    _4685 = _1045.fog_b.y * _4641;\n                }\n                else\n                {\n                    _4685 = (_1045.fog_b.y * (1.0 - exp(-fast::min(_1045.fog_b.w * _4641, 80.0)))) / _1045.fog_b.w;\n                }\n                bool _4710 = _4646 <= 0.0;\n                bool _4717;\n                if (!_4710)\n                {\n                    _4717 = _1045.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4717 = _4710;\n                }\n                float _4718;\n                if (_4717)\n                {\n                    _4718 = _1045.fog_b.y * _4646;\n                }\n                else\n                {\n                    _4718 = (_1045.fog_b.y * (1.0 - exp(-fast::min(_1045.fog_b.w * _4646, 80.0)))) / _1045.fog_b.w;\n                }\n                float _4745;\n                if (abs(_4636) < 0.001000000047497451305389404296875)\n                {\n                    _4745 = _4657;\n                }\n                else\n                {\n                    _4745 = (_4718 - _4685) / _4636;\n                }\n                tau += (_4586 * fast::max(_4745, 0.0));\n            }\n            float4 _4768 = out.frag_color;\n            float3 _4776 = mix(_4768.xyz, _1045.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4776.x;\n            out.frag_color.y = _4776.y;\n            out.frag_color.z = _4776.z;\n        }\n    }\n    if (_1045.fa_fg0.x > 0.0)\n    {\n        float4 param_18 = _1045.fa_fg0;\n        float4 param_19 = _1045.fa_fg1;\n        float2 param_20 = (gl_FragCoord.xy - _1045.fa_fg_rect.xy) * _1045.fa_fg_rect.zw;\n        float param_21 = length(float3(in.world_xy, in.world_z) - _1045.fa_fg_eye.xyz);\n        float4 _4823 = fa_fog_read(param_18, param_19, param_20, param_21, fa_fg_tex, shadow_smp);\n        float3 _4828;\n        if (_1045.fa_fg_eye.w < 0.5)\n        {\n            _4828 = _4823.xyz;\n        }\n        else\n        {\n            float3 _4837;\n            if (_1045.fa_fg_eye.w < 1.5)\n            {\n                _4837 = float3(0.0);\n            }\n            else\n            {\n                _4837 = float3(1.0 - _4823.w);\n            }\n            _4828 = _4837;\n        }\n        float4 _4847 = out.frag_color;\n        float3 _4853 = (_4847.xyz * _4823.w) + _4828;\n        out.frag_color.x = _4853.x;\n        out.frag_color.y = _4853.y;\n        out.frag_color.z = _4853.z;\n    }\n    return out;\n}\n\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_96",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1045",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
            "sampler_type": "nonfiltering",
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
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_fg_tex_shadow_smp",
            "view_name": "fa_fg_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 24,
            "sampler_slot": 2
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n    float4 fa_fg_eye;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131.fa_target.w, 0.0)) * _131.fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, mix(_149, 1.0 - _149, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _204 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _230 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _230.x;\n    s.color.y = _230.y;\n    s.color.z = _230.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> mask [[texture(1)]], sampler smp [[sampler(0)]], sampler mask_smp [[sampler(3)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _245 = tex.sample(smp, in.uv);\n    float3 param = _245.xyz;\n    float param_1 = in.xform.y;\n    float3 _256 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_256, _245.w) * in.color;\n    float param_2 = 0.0;\n    float4 _312 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _312 };\n    fragment0(param_3, param_4, mask, mask_smp);\n    _312 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_96",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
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
