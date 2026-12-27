{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
  "slang": "metal_macos",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, texture2d<float> fa_vs_mask, sampler fa_vs_mask_smp)\n{\n    v.world_pos.x += (fa_vs_mask.sample(fa_vs_mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125), level(0.0)).x * 40.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _96 [[buffer(0)]], texture2d<float> fa_vs_mask [[texture(0)]], sampler fa_vs_mask_smp [[sampler(7)]])\n{\n    main0_out out = {};\n    float3 _198 = in.position;\n    float2 _199 = in.texcoord0;\n    float4 _200 = in.color0;\n    if (_96.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex{ _198, _199, _200 };\n    vertex0(param_1, fa_vs_mask, fa_vs_mask_smp);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    out.gl_Position = _96.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _96.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _176 = mod(in.params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 3.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = in.shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    out.fa_fx_v = _191;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1113 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1123 = _1113 + float3(dot(_1113, _1113.yzx + float3(33.3300018310546875)));\n    return fract((_1123.x + _1123.y) * _1123.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1208 = int(fa_fx_v + 0.5);\n    int t = _1208;\n    int param = _1208;\n    float4 _1212 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    float4 h0 = _1212;\n    fa_fx_glyph = _1212.x < (-0.5);\n    float4 gframe = float4(0.0);\n    float2 gcell = float2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1239 = t;\n        int _1240 = _1239 + int(h0.x - 0.5);\n        t = _1240;\n        int param_2 = _1240;\n        h0 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    }\n    int param_3 = t + 1;\n    float4 _1248 = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n    int param_4 = t + 2;\n    float4 _1253 = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1260 = int(h0.x + 0.5);\n    fa_fx_mask = _1260;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1253.xy;\n    float2 cell = gcell;\n    float2 _1275;\n    if (fa_fx_glyph)\n    {\n        _1275 = gframe.xy;\n    }\n    else\n    {\n        _1275 = _1248.xy;\n    }\n    float2 lo = _1275;\n    float2 _1286;\n    if (fa_fx_glyph)\n    {\n        _1286 = gframe.zw;\n    }\n    else\n    {\n        _1286 = _1248.zw;\n    }\n    float2 hi = _1286;\n    if (h0.y > 0.5)\n    {\n        float2 _1302 = _1248.xy;\n        float2 _1305 = _1248.zw;\n        float2 _1309 = floor(((uv - _1302) / _1305) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1309;\n        float2 _1316 = _1302 + (_1309 * _1305);\n        lo = _1316;\n        hi = _1316 + _1253.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1260 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1260 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1260 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1260 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1260 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1260 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1260 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1260 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1464 = (_1260 & 256) != 0;\n    if (_1464)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1260 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1488 = (_1260 & 1024) != 0;\n    if (_1488)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1500 = (_1260 & 2048) != 0;\n    if (_1500)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1512 = (_1260 & 4096) != 0;\n    if (_1512)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1260 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1260 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1260 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1260 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1591 = (_1260 & 131072) != 0;\n    if (_1591)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1260 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1620 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1500)\n        {\n            float _1634 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            float2 _1639 = (lo + hi) * 0.5;\n            p = _1639 + ((p - _1639) * float2(1.0 / _1634, _1634));\n        }\n        if (_1591)\n        {\n            float _1659;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1659 = 1.0 - _1620.y;\n            }\n            else\n            {\n                _1659 = _1620.y;\n            }\n            float _1669 = fast::clamp(_1659, 0.0, 1.0);\n            float2 _4577 = p;\n            _4577.x = _4577.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1669) * _1669) * fa_fx_upp.x);\n            p = _4577;\n        }\n        if (_1488)\n        {\n            float2 _1703 = (p - lo) / fa_fx_upp;\n            float _1708 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _1712 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1703.y * _1708) + _1712), fa_fx_wave.y * sin((_1703.x * _1708) + _1712)) * fa_fx_upp);\n        }\n        if (_1464)\n        {\n            float _1757 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float2 param_33 = float2(_1757, fa_fx_glitch.w);\n            float2 param_34 = float2(_1757 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4586 = p;\n                _4586.x = _4586.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4586;\n            }\n        }\n        if (_1512)\n        {\n            float2 _1806 = (p - lo) / fa_fx_upp;\n            float2 _1812 = (hi - lo) / fa_fx_upp;\n            float2 _1831 = lo + ((floor((floor(_1806 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _1834 = _1806.x;\n            bool _1835 = _1834 >= 0.0;\n            bool _1841;\n            if (_1835)\n            {\n                _1841 = _1806.y >= 0.0;\n            }\n            else\n            {\n                _1841 = _1835;\n            }\n            bool _1849;\n            if (_1841)\n            {\n                _1849 = _1834 <= _1812.x;\n            }\n            else\n            {\n                _1849 = _1841;\n            }\n            bool _1857;\n            if (_1849)\n            {\n                _1857 = _1806.y <= _1812.y;\n            }\n            else\n            {\n                _1857 = _1849;\n            }\n            float2 _1859;\n            if (_1857)\n            {\n                float2 _1865 = fa_fx_upp * 0.5;\n                _1859 = fast::clamp(_1831, lo + _1865, hi - _1865);\n            }\n            else\n            {\n                _1859 = _1831;\n            }\n            p = _1859;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform, thread bool& fa_fx_glyph)\n{\n    float4 _1881 = tex.sample(smp, p, level(0.0));\n    if (fa_fx_glyph)\n    {\n        return float4(1.0, 1.0, 1.0, _1881.x);\n    }\n    float3 param = _1881.xyz;\n    float param_1 = xform.y;\n    float3 _1895 = fa_tex_fix(param, param_1);\n    return float4(_1895, _1881.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _1907 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1913 = _1907.x;\n    bool _1915 = p.x >= (fa_fx_lo.x - _1913);\n    bool _1926;\n    if (_1915)\n    {\n        _1926 = p.y >= (fa_fx_lo.y - _1907.y);\n    }\n    else\n    {\n        _1926 = _1915;\n    }\n    bool _1937;\n    if (_1926)\n    {\n        _1937 = p.x <= (fa_fx_hi.x + _1913);\n    }\n    else\n    {\n        _1937 = _1926;\n    }\n    bool _1948;\n    if (_1937)\n    {\n        _1948 = p.y <= (fa_fx_hi.y + _1907.y);\n    }\n    else\n    {\n        _1948 = _1937;\n    }\n    return _1948;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_fx_recolor(thread float3& c, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1962;\n        if (xform.x > 0.5)\n        {\n            float3 param = fast::max(c, float3(0.0));\n            float3 _1968 = fa_linear_to_srgb(param);\n            _1962 = _1968;\n        }\n        else\n        {\n            _1962 = c;\n        }\n        float3 res = c;\n        int _1981 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1981; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2005 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n            float3 param_3 = _2005.xyz;\n            float3 _2020 = scene_rgb(param_3, xform);\n            res = mix(res, _2020, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1962, fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp).xyz))) * _2005.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = fast::max(((c * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), float3(0.0));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform, fa_fx_glyph);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4602 = t;\n        _4602.w = 0.0;\n        t = _4602;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2090 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2094 = fa_fx_p - _2090;\n        float2 param_2 = _2094;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform, fa_fx_glyph);\n        float2 _2100 = fa_fx_p + _2090;\n        float2 param_3 = _2100;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform, fa_fx_glyph);\n        float2 param_4 = _2094;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4604 = tr;\n            _4604.w = 0.0;\n            tr = _4604;\n        }\n        float2 param_5 = _2100;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4606 = tb;\n            _4606.w = 0.0;\n            tb = _4606;\n        }\n        float _2129 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _2150;\n        if (_2129 > 9.9999997473787516355514526367188e-06)\n        {\n            _2150 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_2129);\n        }\n        else\n        {\n            _2150 = t.xyz;\n        }\n        t = float4(_2150, _2129);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2173 = fa_fx_recolor(param_6, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n        float4 _4617 = t;\n        _4617.x = _2173.x;\n        _4617.y = _2173.y;\n        _4617.z = _2173.z;\n        t = _4617;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _709 = tex.sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2185;\n    if (fa_fx_v > 0.5)\n    {\n        _2185 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2185 = tex_color(param, tex, smp, xform);\n    }\n    return _2185;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _753, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _3007 = (world_xy * _753.gi_xf.xy) + _753.gi_xf.zw;\n    float4 _3014 = fx_gi_tex.sample(light_smp, _3007, level(0.0));\n    float _3017 = _3007.x;\n    bool _3018 = _3017 >= 0.0;\n    bool _3024;\n    if (_3018)\n    {\n        _3024 = _3007.y >= 0.0;\n    }\n    else\n    {\n        _3024 = _3018;\n    }\n    bool _3030;\n    if (_3024)\n    {\n        _3030 = _3017 <= 1.0;\n    }\n    else\n    {\n        _3030 = _3024;\n    }\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3007.y <= 1.0;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3043;\n    if (_3036)\n    {\n        _3043 = _3014.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3043 = _3036;\n    }\n    float3 _3044;\n    if (_3043)\n    {\n        _3044 = (_3014.xyz / float3(_3014.w)) * _753.gi_p.x;\n    }\n    else\n    {\n        _3044 = float3(0.0);\n    }\n    return _3044;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _200 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = precise::atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = fast::min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = precise::atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = fast::min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    float2 c = float2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = fast::clamp(_594, float2(0.001953125), float2(0.998046875));\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _753, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_753.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _753.light_cookie[i];\n    float4 param_1 = _753.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2981 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2981.xy, level(0.0));\n    return cookie_value(param_3) * _2981.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _3066 = _753.lit.y > 0.5;\n    if (_3066)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _753.normal_uv.xy) + _753.normal_uv.zw), gradient2d(fa_fx_ddx * _753.normal_uv.xy, fa_fx_ddy * _753.normal_uv.xy)).xyz;\n        float param_1 = xform.z;\n        float3 _3102 = fa_tex_fix(param, param_1);\n        float3 _3105 = (_3102 * 2.0) - float3(1.0);\n        float _3112 = cos(params.y);\n        float _3114 = sin(params.y);\n        n = fast::normalize(float3((float2(_3112, _3114) * _3105.x) + ((float2(-_3114, _3112) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3105.y), fast::max(_3105.z, 0.0500000007450580596923828125)));\n    }\n    bool _3147 = !_3066;\n    bool _3153;\n    if (_3147)\n    {\n        _3153 = _753.lit.z > 0.5;\n    }\n    else\n    {\n        _3153 = _3147;\n    }\n    float3 _3156;\n    if (_3153)\n    {\n        _3156 = _753.flat_ambient.xyz;\n    }\n    else\n    {\n        _3156 = _753.ambient.xyz;\n    }\n    float3 total = _3156;\n    if (_753.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_753, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _3181;\n    if (_3153)\n    {\n        _3181 = _753.lit.z < 1.5;\n    }\n    else\n    {\n        _3181 = _3153;\n    }\n    if (_3181)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _753.light_map.xy), level(0.0)).xyz * _753.light_map.z);\n    }\n    float3 l;\n    float _3307;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3218;\n        if (!_3153)\n        {\n            _3218 = float(i) >= _753.lit.x;\n        }\n        else\n        {\n            _3218 = _3153;\n        }\n        if (_3218)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_753.light_pos[i].w < 0.0)\n        {\n            l = _753.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3244 = _753.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3244) / fast::max(_753.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _753.light_color[i].w);\n            float3 _3263 = float3(_3244, _753.light_pos[i].z);\n            l = _3263 / float3(fast::max(length(_3263), 9.9999997473787516355514526367188e-05));\n            if (_753.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _753.light_shadow_v[i].x;\n                float param_3 = _753.light_shadow_v[i].y;\n                float2 param_4 = -_3244;\n                float param_5 = _753.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3244;\n            att *= cookie_att(param_6, param_7, _753, fx_cookie_tex, light_smp);\n        }\n        if (_3066)\n        {\n            _3307 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3307 = 1.0;\n        }\n        total += (_753.light_color[i].xyz * (att * _3307));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3566 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3570 = uv * _3566;\n    float _3576 = _3566.x;\n    float _3578 = _3566.y;\n    float _3580 = fast::clamp(shape_rs.x, 0.0, fast::min(_3576, _3578));\n    float2 _3591 = (abs(_3570) - _3566) + float2(_3580);\n    float d = (length(fast::max(_3591, float2(0.0))) + fast::min(fast::max(_3591.x, _3591.y), 0.0)) - _3580;\n    float ax = params.y;\n    bool _3612 = params.y > 15.0;\n    if (_3612)\n    {\n        ax -= 20.0;\n    }\n    float _3623;\n    if (ax <= (-1.5))\n    {\n        _3623 = (-2.0) - ax;\n    }\n    else\n    {\n        _3623 = 0.0;\n    }\n    if (_3623 > 0.0)\n    {\n        float _3637 = _3623 * 0.5;\n        d = abs(d + _3637) - _3637;\n    }\n    float _3645 = fwidth(d);\n    float _3646 = fast::max(_3645, 9.9999997473787516355514526367188e-05);\n    float _3656 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3646)), 0.0, 1.0);\n    float _3661;\n    if (shape_rs.y > _3646)\n    {\n        _3661 = (_3656 * _3656) * (3.0 - (2.0 * _3656));\n    }\n    else\n    {\n        _3661 = _3656;\n    }\n    float4 c = color;\n    bool _3681 = (_3623 <= 0.0) && (ax > (-0.5));\n    if (_3681)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3695 = cos(ax);\n            float _3697 = sin(ax);\n            g = ((dot(_3570, float2(_3695, _3697)) / fast::max((abs(_3695) * _3576) + (abs(_3697) * _3578), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3612)\n        {\n            float4 _3740 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _3740;\n            float3 param = _3740.xyz;\n            float param_1 = xform.y;\n            float3 _3747 = fa_tex_fix(param, param_1);\n            float4 _4682 = c;\n            _4682.x = _3747.x;\n            _4682.y = _3747.y;\n            _4682.z = _3747.z;\n            c = _4682;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3759 = scene_rgb(param_2, xform);\n            float4 _3784 = mix(float4(color.xyz * color.w, color.w), float4(_3759 * color2.w, color2.w), float4(g));\n            float _3786 = _3784.w;\n            float3 _3788;\n            if (_3786 > 9.9999997473787516355514526367188e-06)\n            {\n                _3788 = _3784.xyz / float3(_3786);\n            }\n            else\n            {\n                _3788 = color.xyz;\n            }\n            c = float4(_3788, _3786);\n        }\n    }\n    float4 _4691 = c;\n    _4691.w = _4691.w * _3661;\n    c = _4691;\n    if (_3681 || (shape_rs.y > 0.0))\n    {\n        float _3833 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_753.fa_target.w, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3842 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3842 + float3(_3833 * 0.0039215688593685626983642578125);\n            float3 _3848 = fa_srgb_to_linear(param_4);\n            float4 _4694 = c;\n            _4694.x = _3848.x;\n            _4694.y = _3848.y;\n            _4694.z = _3848.z;\n            c = _4694;\n        }\n        else\n        {\n            float4 _3858 = c;\n            float3 _3861 = _3858.xyz + float3(_3833 * 0.0039215688593685626983642578125);\n            float4 _4701 = _3858;\n            _4701.x = _3861.x;\n            _4701.y = _3861.y;\n            _4701.z = _3861.z;\n            c = _4701;\n        }\n        float4 _4706 = c;\n        _4706.w = fast::clamp(_4706.w + ((_3833 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4706.w)), 0.0, 1.0);\n        c = _4706;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _753, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params)\n{\n    float2 _3344 = float2(_753.fx_rim_uv.x, 0.0);\n    float4 _3348 = tex.sample(smp, (fa_fx_p - _3344), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3349 = _3348.w;\n    float4 _3361 = tex.sample(smp, (fa_fx_p + _3344), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3362 = _3361.w;\n    float2 _3370 = float2(0.0, _753.fx_rim_uv.y);\n    float4 _3374 = tex.sample(smp, (fa_fx_p - _3370), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3375 = _3374.w;\n    float4 _3387 = tex.sample(smp, (fa_fx_p + _3370), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3388 = _3387.w;\n    float _3403 = _3349 - _3362;\n    float _3406 = _3388 - _3375;\n    float _3416 = cos(params.y);\n    float _3418 = sin(params.y);\n    float2 _3444 = ((float2(_3416, _3418) * _3403) + ((float2(-_3418, _3416) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3406)) / float2(fast::max(length(float2(_3403, _3406)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_753.light_pos[i].w < 0.0)\n        {\n            to_l = _753.light_pos[i].xy / float2(fast::max(length(_753.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3490 = _753.light_pos[i].xy - world_xy;\n            float _3493 = length(_3490);\n            att = powr(fast::clamp(1.0 - (_3493 / fast::max(_753.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _753.light_color[i].w);\n            to_l = _3490 / float2(fast::max(_3493, 9.9999997473787516355514526367188e-05));\n            if (_753.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _753.light_shadow_v[i].x;\n                float param_1 = _753.light_shadow_v[i].y;\n                float2 param_2 = -_3490;\n                float param_3 = _753.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3490;\n            att *= cookie_att(param_4, param_5, _753, fx_cookie_tex, light_smp);\n        }\n        sum += (_753.light_color[i].xyz * (att * fast::max(dot(_3444, to_l), 0.0)));\n    }\n    return (sum * _753.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3349, _3362), fast::min(_3375, _3388))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _753)\n{\n    float2 _764 = (gl_FragCoord.xy - float2(_753.fa_target.w, 0.0)) * _753.fa_target.xy;\n    float _768 = _764.y;\n    return float2(_764.x, mix(_768, 1.0 - _768, _753.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _805 = base_mode < 0.5;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _753), _753.fa_time.x, base_mode, float4(0.0), _817 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _837 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _837.x;\n    s.color.y = _837.y;\n    s.color.z = _837.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float4 _870 = tex.sample(smp, fast::clamp(p, lo, hi), level(0.0));\n    float _875;\n    if (fa_fx_glyph)\n    {\n        _875 = _870.x;\n    }\n    else\n    {\n        _875 = _870.w;\n    }\n    bool _888 = p.x >= lo.x;\n    bool _896;\n    if (_888)\n    {\n        _896 = p.y >= lo.y;\n    }\n    else\n    {\n        _896 = _888;\n    }\n    bool _904;\n    if (_896)\n    {\n        _904 = p.x <= hi.x;\n    }\n    else\n    {\n        _904 = _896;\n    }\n    bool _912;\n    if (_904)\n    {\n        _912 = p.y <= hi.y;\n    }\n    else\n    {\n        _912 = _904;\n    }\n    return _912 ? _875 : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1137 = floor(p);\n    float2 _1140 = fract(p);\n    float2 _1149 = (_1140 * _1140) * (float2(3.0) - (_1140 * 2.0));\n    float2 param = _1137;\n    float2 param_1 = _1137 + float2(1.0, 0.0);\n    float _1160 = _1149.x;\n    float2 param_2 = _1137 + float2(0.0, 1.0);\n    float2 param_3 = _1137 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1160), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1160), _1149.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _921 = float((i % 3) - 1);\n    float2 d = float2(_921, float((i / 3) - 1));\n    bool _929 = _921 != 0.0;\n    bool _935;\n    if (_929)\n    {\n        _935 = d.y != 0.0;\n    }\n    else\n    {\n        _935 = _929;\n    }\n    if (_935 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float m = float(lowest);\n    float _965;\n    float _1017;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _965 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _965 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _965;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _965) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1015 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n            if (lowest)\n            {\n                _1017 = fast::min(m, _1015);\n            }\n            else\n            {\n                _1017 = fast::max(m, _1015);\n            }\n            m = _1017;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float s = 0.0;\n    float _1038 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1054 = (radius * float(k)) / _1038;\n        float _1061 = 1.0 - (float(k - 1) / _1038);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1054) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1061 * fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph));\n        }\n    }\n    return (s / (4.0 * (_1038 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread bool& fa_fx_glyph, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2209 = fa_fx_p - fa_fx_lo;\n    float2 _2214 = _2209 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2218 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2219 = fa_fx_lo - _2218;\n    float2 _2224 = fa_fx_hi + _2218;\n    bool _2230 = fa_fx_p.x >= _2219.x;\n    bool _2238;\n    if (_2230)\n    {\n        _2238 = fa_fx_p.y >= _2219.y;\n    }\n    else\n    {\n        _2238 = _2230;\n    }\n    bool _2246;\n    if (_2238)\n    {\n        _2246 = fa_fx_p.x <= _2224.x;\n    }\n    else\n    {\n        _2246 = _2238;\n    }\n    bool _2254;\n    if (_2246)\n    {\n        _2254 = fa_fx_p.y <= _2224.y;\n    }\n    else\n    {\n        _2254 = _2246;\n    }\n    bool inside = _2254;\n    bool _2256 = !_2254;\n    bool _2262;\n    if (_2256)\n    {\n        _2262 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2262 = _2256;\n    }\n    if (_2262)\n    {\n        float2 _2269 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2269;\n        bool _2274 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2283;\n        if (!_2274)\n        {\n            float2 param_1 = fa_fx_p + _2269;\n            _2283 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2283 = _2274;\n        }\n        inside = _2283;\n    }\n    float _2286;\n    if (inside)\n    {\n        _2286 = c.w;\n    }\n    else\n    {\n        _2286 = 0.0;\n    }\n    float alpha = _2286;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2219;\n    float2 param_4 = _2224;\n    float _2303 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2209) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2346 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2353 = smoothstep(_2346, _2346 + 0.0199999995529651641845703125, n);\n        float _2357 = _2346 + fa_fx_dis_b.x;\n        alpha *= _2353;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2377 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2377, float3(((1.0 - smoothstep(_2357, _2357 + 0.0199999995529651641845703125, n)) * _2353) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2416 = ((dot(_2214 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2427 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2433 = smoothstep(_2427, _2427 + 0.0199999995529651641845703125, _2416);\n        float _2437 = _2427 + fa_fx_burn_c.x;\n        alpha *= _2433;\n        float3 _2476 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2480 = scene_rgb(param_7, xform);\n        float3 _2483 = mix(_2476, _2480, float3((((1.0 - smoothstep(_2437, _2437 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2416)) * _2433) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2483;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2488 = scene_rgb(param_8, xform);\n        rgb = mix(_2483, _2488, float3(((1.0 - smoothstep(_2437, _2437 + 0.0199999995529651641845703125, _2416)) * _2433) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2509 = cos(fa_fx_grad_b.w);\n            float _2512 = sin(fa_fx_grad_b.w);\n            float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2214 - float2(0.5), float2(_2509, _2512)) / ((abs(_2509) + abs(_2512)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            float3 _2540 = scene_rgb(param_9, xform);\n            rgb = mix(rgb, _2540, float3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2575 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2591 = scene_rgb(param_11, xform);\n            rgb = mix(rgb, ((_2591 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2575))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2575), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2219;\n            float2 param_14 = _2224;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2649 = scene_rgb(param_19, xform);\n            rgb = mix(rgb, _2649, float3((_2303 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp, fa_fx_glyph))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2668 = scene_rgb(param_20, xform);\n            rgb = mix(rgb, _2668, float3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2701 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2706 = 0.5 * _2701;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2724 = scene_rgb(param_21, xform);\n            rgb = mix(rgb, _2724, float3((1.0 - smoothstep(0.0, _2706, abs(((dot(_2214 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2701, 1.0 + _2706, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    float4 acc = float4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2740 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2758 = int(fa_fx_shad_b.w + 0.5);\n            float2 _2762 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2762;\n            float2 param_23 = _2219;\n            float2 param_24 = _2224;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp, fa_fx_glyph);\n            for (int i = 0; i < _2758; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                float2 param_27 = _2762 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2219;\n                float2 param_29 = _2224;\n                s += fa_fx_a(param_27, param_28, param_29, tex, smp, fa_fx_glyph);\n            }\n            float _2814 = ((s / (2.0 + float(_2758))) * fa_fx_shad_a.w) * _2740;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2818 = scene_rgb(param_30, xform);\n            acc = float4(_2818 * _2814, _2814);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2219;\n            float2 param_33 = _2224;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2854 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp, fa_fx_glyph) * fa_fx_glow_a.w, 0.0, 1.0) * _2740;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2858 = scene_rgb(param_37, xform);\n            acc = float4(_2858 * _2854, _2854) + (acc * (1.0 - _2854));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2219;\n            float2 param_40 = _2224;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2903 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp, fa_fx_glyph) * (1.0 - _2303)) * fa_fx_outl_a.w) * _2740;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2907 = scene_rgb(param_45, xform);\n            acc = float4(_2907 * _2903, _2903) + (acc * (1.0 - _2903));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    float4 _2932 = acc;\n    float4 _2936 = float4(rgb * alpha, alpha) + (_2932 * (1.0 - alpha));\n    acc = _2936;\n    float3 _2940;\n    if (_2936.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2940 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _2940 = rgb;\n    }\n    return float4(_2940, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _753 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> mask [[texture(4)]], texture2d<float> fx_emissive_tex [[texture(5)]], texture2d<float> fx_cookie_tex [[texture(6)]], texture2d<float> fx_gi_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler mask_smp [[sampler(3)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float2 fa_fx_ddx = dfdx(in.uv);\n    float2 fa_fx_ddy = dfdy(in.uv);\n    bool fa_fx_glyph = false;\n    int fa_fx_pass = 0;\n    bool _3887 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_3887)\n    {\n        fa_fx_begin(in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _3899 = in.params.x > 31.5;\n    if (_3899)\n    {\n        mode -= 32.0;\n    }\n    float _3907 = mode;\n    bool _3909 = _3907 > 15.5;\n    if (_3909)\n    {\n        mode -= 16.0;\n    }\n    float _3917 = mode;\n    bool _3919 = _3917 > 7.5;\n    if (_3919)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_3909)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, _753, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_3909)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _3977 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _3979 = _3977 * in.color;\n                float4 param_4 = _3979;\n                float param_5 = mode;\n                float _3986 = _3979.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), _3986);\n                if (_753.fx_rim.w > 0.5)\n                {\n                    float param_6 = _3986;\n                    float param_7 = mode;\n                    float4 _4002 = out.frag_color;\n                    float3 _4004 = _4002.xyz + rim_color(param_6, param_7, shadow_tex, shadow_smp, tex, smp, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fa_fx_ddx, fa_fx_ddy, in.params);\n                    out.frag_color.x = _4004.x;\n                    out.frag_color.y = _4004.y;\n                    out.frag_color.z = _4004.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3887)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            out.frag_color = float4(0.0);\n                        }\n                        else\n                        {\n                            float4 _4026 = fa_fx_picture(tex, smp, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                            float3 param_8 = in.color.xyz;\n                            float3 _4030 = fa_fx_recolor(param_8, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                            out.frag_color = float4(_4030 * _4026.xyz, in.color.w * _4026.w);\n                        }\n                    }\n                    else\n                    {\n                        out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                    }\n                }\n                else\n                {\n                    float _4062 = length(in.uv);\n                    float _4065 = fwidth(_4062);\n                    float _4066 = fast::max(_4065, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _4062) / _4066) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _4062) / _4066) + 0.5, 0.0, 1.0) * fast::clamp(((_4062 - in.params.y) / _4066) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4106 = fast::clamp(1.0 - _4062, 0.0, 1.0);\n                            cov = (_4106 * _4106) * (3.0 - (2.0 * _4106));\n                        }\n                    }\n                    float3 _4115;\n                    if (_3909)\n                    {\n                        float4 param_9 = in.color;\n                        float param_10 = 5.0;\n                        _4115 = lit_color(param_9, param_10, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _4115 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_4115, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753.fx_emit.w > 0.5)\n    {\n        float3 e = _753.fx_emit.xyz;\n        if (_753.fx_emit.w > 1.5)\n        {\n            float3 param_11 = fx_emissive_tex.sample(smp, ((fa_fx_p * _753.fx_emit_uv.xy) + _753.fx_emit_uv.zw), gradient2d(fa_fx_ddx * _753.fx_emit_uv.xy, fa_fx_ddy * _753.fx_emit_uv.xy)).xyz;\n            float param_12 = _753.fx_emit.w - 2.0;\n            float3 _4179 = fa_tex_fix(param_11, param_12);\n            e *= _4179;\n        }\n        float4 _4183 = out.frag_color;\n        float3 _4185 = _4183.xyz + e;\n        out.frag_color.x = _4185.x;\n        out.frag_color.y = _4185.y;\n        out.frag_color.z = _4185.z;\n    }\n    float param_13 = mode;\n    QuadInput _4195 = fa_quad_input(param_13, gl_FragCoord, _753, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4520 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput{ fa_fx_p, _4195.color, _4195.world_pos, _4195.screen_uv, _4195.time, _4195.mode, _4195.custom, _4195.life };\n    QuadSurface param_15 = QuadSurface{ _4520 };\n    fragment0(param_14, param_15, mask, mask_smp);\n    _4520 = param_15.color;\n    out.frag_color = param_15.color;\n    if (_3887)\n    {\n        float4 param_16 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_16, tex, smp, in.xform, in.color, fa_fx_glyph, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_3899)\n    {\n        float4 _4220 = out.frag_color;\n        float3 param_17 = in.color2.xyz;\n        float3 _4225 = scene_rgb(param_17, in.xform);\n        float3 _4229 = mix(_4220.xyz, _4225, float3(in.color2.w));\n        out.frag_color.x = _4229.x;\n        out.frag_color.y = _4229.y;\n        out.frag_color.z = _4229.z;\n    }\n    if (_3919)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4252 = _753.fog_col.w > 0.0;\n    bool _4260;\n    if (!_4252)\n    {\n        _4260 = _753.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4260 = _4252;\n    }\n    if (_4260)\n    {\n        float3 _4274 = float3(in.world_xy, in.world_z) - _753.fog_eye.xyz;\n        float _4280 = dot(_4274, _753.fog_c.xyz);\n        bool _4284 = _753.fog_c.w > 0.5;\n        float _4285;\n        if (_4284)\n        {\n            _4285 = _4280;\n        }\n        else\n        {\n            _4285 = length(_4274);\n        }\n        float _4297 = _4285 - _753.fog_b.x;\n        if (_4297 > 0.0)\n        {\n            float _4306 = _753.fog_col.w * _4297;\n            float tau = _4306 * _4306;\n            if (_753.fog_b.y > 0.0)\n            {\n                float _4322;\n                if (_4284)\n                {\n                    _4322 = in.world_xy.y - (_753.fog_c.y * _4280);\n                }\n                else\n                {\n                    _4322 = _753.fog_eye.y;\n                }\n                float _4343 = mix(_4322, in.world_xy.y, fast::clamp(_753.fog_b.x / _4285, 0.0, 1.0));\n                float _4347 = in.world_xy.y - _4343;\n                float _4352 = _4343 - _753.fog_b.z;\n                float _4357 = in.world_xy.y - _753.fog_b.z;\n                bool _4360 = _4352 <= 0.0;\n                bool _4361 = !_4360;\n                bool _4367;\n                if (_4361)\n                {\n                    _4367 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4367 = _4360;\n                }\n                float _4368;\n                if (_4367)\n                {\n                    _4368 = _753.fog_b.y;\n                }\n                else\n                {\n                    _4368 = _753.fog_b.y * exp(-fast::min(_753.fog_b.w * _4352, 80.0));\n                }\n                bool _4395;\n                if (_4361)\n                {\n                    _4395 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4395 = _4360;\n                }\n                float _4396;\n                if (_4395)\n                {\n                    _4396 = _753.fog_b.y * _4352;\n                }\n                else\n                {\n                    _4396 = (_753.fog_b.y * (1.0 - exp(-fast::min(_753.fog_b.w * _4352, 80.0)))) / _753.fog_b.w;\n                }\n                bool _4421 = _4357 <= 0.0;\n                bool _4428;\n                if (!_4421)\n                {\n                    _4428 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4428 = _4421;\n                }\n                float _4429;\n                if (_4428)\n                {\n                    _4429 = _753.fog_b.y * _4357;\n                }\n                else\n                {\n                    _4429 = (_753.fog_b.y * (1.0 - exp(-fast::min(_753.fog_b.w * _4357, 80.0)))) / _753.fog_b.w;\n                }\n                float _4456;\n                if (abs(_4347) < 0.001000000047497451305389404296875)\n                {\n                    _4456 = _4368;\n                }\n                else\n                {\n                    _4456 = (_4429 - _4396) / _4347;\n                }\n                tau += (_4297 * fast::max(_4456, 0.0));\n            }\n            float4 _4479 = out.frag_color;\n            float3 _4487 = mix(_4479.xyz, _753.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4487.x;\n            out.frag_color.y = _4487.y;\n            out.frag_color.z = _4487.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "size": 1648,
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131.fa_target.w, 0.0)) * _131.fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, mix(_149, 1.0 - _149, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _204 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _230 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _230.x;\n    s.color.y = _230.y;\n    s.color.z = _230.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> mask [[texture(1)]], sampler smp [[sampler(0)]], sampler mask_smp [[sampler(3)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _245 = tex.sample(smp, in.uv);\n    float3 param = _245.xyz;\n    float param_1 = in.xform.y;\n    float3 _256 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_256, _245.w) * in.color;\n    float param_2 = 0.0;\n    float4 _312 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _312 };\n    fragment0(param_3, param_4, mask, mask_smp);\n    _312 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "size": 1648,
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
