{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "f78722a69f0cd603ead2cf49f01dae5492ac6ea0d7c99a1cfbcdc1394eb0a5a7",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "buffers": [
    {
      "name": "extra",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    },
    {
      "name": "points",
      "binding": 1,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    int fa_inst_index_v [[user(locn9)]];\n    float fa_fx_v [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    float3 _86 = v.world_pos;\n    float2 _93 = fa_vs_points.data[int(gl_InstanceIndex)].pos.xy + ((_86.xy * fa_vs_points.data[int(gl_InstanceIndex)].pos.w) * ((((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0)) ? 0.0 : 1.0));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _122 [[buffer(0)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    out.fa_inst_index_v = int(gl_InstanceIndex);\n    float3 _219 = in.position;\n    float2 _220 = in.texcoord0;\n    float4 _221 = in.color0;\n    if (_122.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _132 = fa_srgb_to_linear(param);\n        float4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex param_1 = QuadVertex{ _219, _220, _221 };\n    vertex0(param_1, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    out.gl_Position = _122.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _122.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _197 = mod(in.params0.x, 8.0);\n    bool _200 = _197 < 0.5;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 3.5) && (_197 < 6.5);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = in.shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0;\n    }\n    out.fa_fx_v = _212;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    int fa_inst_index_v [[user(locn9)]];\n    float fa_fx_v [[user(locn10), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1110 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1120 = _1110 + float3(dot(_1110, _1110.yzx + float3(33.3300018310546875)));\n    return fract((_1120.x + _1120.y) * _1120.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1205 = int(fa_fx_v + 0.5);\n    int t = _1205;\n    int param = _1205;\n    float4 _1209 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    float4 h0 = _1209;\n    fa_fx_glyph = _1209.x < (-0.5);\n    float4 gframe = float4(0.0);\n    float2 gcell = float2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1236 = t;\n        int _1237 = _1236 + int(h0.x - 0.5);\n        t = _1237;\n        int param_2 = _1237;\n        h0 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    }\n    int param_3 = t + 1;\n    float4 _1245 = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n    int param_4 = t + 2;\n    float4 _1250 = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1257 = int(h0.x + 0.5);\n    fa_fx_mask = _1257;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1250.xy;\n    float2 cell = gcell;\n    float2 _1272;\n    if (fa_fx_glyph)\n    {\n        _1272 = gframe.xy;\n    }\n    else\n    {\n        _1272 = _1245.xy;\n    }\n    float2 lo = _1272;\n    float2 _1283;\n    if (fa_fx_glyph)\n    {\n        _1283 = gframe.zw;\n    }\n    else\n    {\n        _1283 = _1245.zw;\n    }\n    float2 hi = _1283;\n    if (h0.y > 0.5)\n    {\n        float2 _1299 = _1245.xy;\n        float2 _1302 = _1245.zw;\n        float2 _1306 = floor(((uv - _1299) / _1302) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1306;\n        float2 _1313 = _1299 + (_1306 * _1302);\n        lo = _1313;\n        hi = _1313 + _1250.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1257 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1257 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1257 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1257 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1257 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1257 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1257 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1257 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1461 = (_1257 & 256) != 0;\n    if (_1461)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1257 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1485 = (_1257 & 1024) != 0;\n    if (_1485)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1497 = (_1257 & 2048) != 0;\n    if (_1497)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1509 = (_1257 & 4096) != 0;\n    if (_1509)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1257 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1257 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1257 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1257 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1588 = (_1257 & 131072) != 0;\n    if (_1588)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1257 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1617 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1497)\n        {\n            float _1631 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            float2 _1636 = (lo + hi) * 0.5;\n            p = _1636 + ((p - _1636) * float2(1.0 / _1631, _1631));\n        }\n        if (_1588)\n        {\n            float _1656;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1656 = 1.0 - _1617.y;\n            }\n            else\n            {\n                _1656 = _1617.y;\n            }\n            float _1666 = fast::clamp(_1656, 0.0, 1.0);\n            float2 _4577 = p;\n            _4577.x = _4577.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1666) * _1666) * fa_fx_upp.x);\n            p = _4577;\n        }\n        if (_1485)\n        {\n            float2 _1700 = (p - lo) / fa_fx_upp;\n            float _1705 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _1709 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1700.y * _1705) + _1709), fa_fx_wave.y * sin((_1700.x * _1705) + _1709)) * fa_fx_upp);\n        }\n        if (_1461)\n        {\n            float _1754 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float2 param_33 = float2(_1754, fa_fx_glitch.w);\n            float2 param_34 = float2(_1754 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4586 = p;\n                _4586.x = _4586.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4586;\n            }\n        }\n        if (_1509)\n        {\n            float2 _1803 = (p - lo) / fa_fx_upp;\n            float2 _1809 = (hi - lo) / fa_fx_upp;\n            float2 _1828 = lo + ((floor((floor(_1803 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _1831 = _1803.x;\n            bool _1832 = _1831 >= 0.0;\n            bool _1838;\n            if (_1832)\n            {\n                _1838 = _1803.y >= 0.0;\n            }\n            else\n            {\n                _1838 = _1832;\n            }\n            bool _1846;\n            if (_1838)\n            {\n                _1846 = _1831 <= _1809.x;\n            }\n            else\n            {\n                _1846 = _1838;\n            }\n            bool _1854;\n            if (_1846)\n            {\n                _1854 = _1803.y <= _1809.y;\n            }\n            else\n            {\n                _1854 = _1846;\n            }\n            float2 _1856;\n            if (_1854)\n            {\n                float2 _1862 = fa_fx_upp * 0.5;\n                _1856 = fast::clamp(_1828, lo + _1862, hi - _1862);\n            }\n            else\n            {\n                _1856 = _1828;\n            }\n            p = _1856;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform, thread bool& fa_fx_glyph)\n{\n    float4 _1878 = tex.sample(smp, p, level(0.0));\n    if (fa_fx_glyph)\n    {\n        return float4(1.0, 1.0, 1.0, _1878.x);\n    }\n    float3 param = _1878.xyz;\n    float param_1 = xform.y;\n    float3 _1892 = fa_tex_fix(param, param_1);\n    return float4(_1892, _1878.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _1904 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1910 = _1904.x;\n    bool _1912 = p.x >= (fa_fx_lo.x - _1910);\n    bool _1923;\n    if (_1912)\n    {\n        _1923 = p.y >= (fa_fx_lo.y - _1904.y);\n    }\n    else\n    {\n        _1923 = _1912;\n    }\n    bool _1934;\n    if (_1923)\n    {\n        _1934 = p.x <= (fa_fx_hi.x + _1910);\n    }\n    else\n    {\n        _1934 = _1923;\n    }\n    bool _1945;\n    if (_1934)\n    {\n        _1945 = p.y <= (fa_fx_hi.y + _1904.y);\n    }\n    else\n    {\n        _1945 = _1934;\n    }\n    return _1945;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_fx_recolor(thread float3& c, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1959;\n        if (xform.x > 0.5)\n        {\n            float3 param = fast::max(c, float3(0.0));\n            float3 _1965 = fa_linear_to_srgb(param);\n            _1959 = _1965;\n        }\n        else\n        {\n            _1959 = c;\n        }\n        float3 res = c;\n        int _1978 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1978; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2002 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n            float3 param_3 = _2002.xyz;\n            float3 _2017 = scene_rgb(param_3, xform);\n            res = mix(res, _2017, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1959, fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp).xyz))) * _2002.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = fast::max(((c * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), float3(0.0));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform, fa_fx_glyph);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4602 = t;\n        _4602.w = 0.0;\n        t = _4602;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2087 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2091 = fa_fx_p - _2087;\n        float2 param_2 = _2091;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform, fa_fx_glyph);\n        float2 _2097 = fa_fx_p + _2087;\n        float2 param_3 = _2097;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform, fa_fx_glyph);\n        float2 param_4 = _2091;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4604 = tr;\n            _4604.w = 0.0;\n            tr = _4604;\n        }\n        float2 param_5 = _2097;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4606 = tb;\n            _4606.w = 0.0;\n            tb = _4606;\n        }\n        float _2126 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _2147;\n        if (_2126 > 9.9999997473787516355514526367188e-06)\n        {\n            _2147 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_2126);\n        }\n        else\n        {\n            _2147 = t.xyz;\n        }\n        t = float4(_2147, _2126);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2170 = fa_fx_recolor(param_6, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n        float4 _4617 = t;\n        _4617.x = _2170.x;\n        _4617.y = _2170.y;\n        _4617.z = _2170.z;\n        t = _4617;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _709 = tex.sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread bool& fa_fx_glyph, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2182;\n    if (fa_fx_v > 0.5)\n    {\n        _2182 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2182 = tex_color(param, tex, smp, xform);\n    }\n    return _2182;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _753, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _3006 = (world_xy * _753.gi_xf.xy) + _753.gi_xf.zw;\n    float4 _3013 = fx_gi_tex.sample(light_smp, _3006, level(0.0));\n    float _3016 = _3006.x;\n    bool _3017 = _3016 >= 0.0;\n    bool _3023;\n    if (_3017)\n    {\n        _3023 = _3006.y >= 0.0;\n    }\n    else\n    {\n        _3023 = _3017;\n    }\n    bool _3029;\n    if (_3023)\n    {\n        _3029 = _3016 <= 1.0;\n    }\n    else\n    {\n        _3029 = _3023;\n    }\n    bool _3035;\n    if (_3029)\n    {\n        _3035 = _3006.y <= 1.0;\n    }\n    else\n    {\n        _3035 = _3029;\n    }\n    bool _3042;\n    if (_3035)\n    {\n        _3042 = _3013.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3042 = _3035;\n    }\n    float3 _3043;\n    if (_3042)\n    {\n        _3043 = (_3013.xyz / float3(_3013.w)) * _753.gi_p.x;\n    }\n    else\n    {\n        _3043 = float3(0.0);\n    }\n    return _3043;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _200 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = precise::atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = fast::min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = precise::atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = fast::min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    float2 c = float2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = fast::clamp(_594, float2(0.001953125), float2(0.998046875));\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _753, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_753.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _753.light_cookie[i];\n    float4 param_1 = _753.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2980 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2980.xy, level(0.0));\n    return cookie_value(param_3) * _2980.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _3065 = _753.lit.y > 0.5;\n    if (_3065)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _753.normal_uv.xy) + _753.normal_uv.zw), gradient2d(fa_fx_ddx * _753.normal_uv.xy, fa_fx_ddy * _753.normal_uv.xy)).xyz;\n        float param_1 = xform.z;\n        float3 _3101 = fa_tex_fix(param, param_1);\n        float3 _3104 = (_3101 * 2.0) - float3(1.0);\n        float _3111 = cos(params.y);\n        float _3113 = sin(params.y);\n        n = fast::normalize(float3((float2(_3111, _3113) * _3104.x) + ((float2(-_3113, _3111) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3104.y), fast::max(_3104.z, 0.0500000007450580596923828125)));\n    }\n    bool _3146 = !_3065;\n    bool _3152;\n    if (_3146)\n    {\n        _3152 = _753.lit.z > 0.5;\n    }\n    else\n    {\n        _3152 = _3146;\n    }\n    float3 _3155;\n    if (_3152)\n    {\n        _3155 = _753.flat_ambient.xyz;\n    }\n    else\n    {\n        _3155 = _753.ambient.xyz;\n    }\n    float3 total = _3155;\n    if (_753.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_753, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _3180;\n    if (_3152)\n    {\n        _3180 = _753.lit.z < 1.5;\n    }\n    else\n    {\n        _3180 = _3152;\n    }\n    if (_3180)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _753.light_map.xy), level(0.0)).xyz * _753.light_map.z);\n    }\n    float3 l;\n    float _3306;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3217;\n        if (!_3152)\n        {\n            _3217 = float(i) >= _753.lit.x;\n        }\n        else\n        {\n            _3217 = _3152;\n        }\n        if (_3217)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_753.light_pos[i].w < 0.0)\n        {\n            l = _753.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3243 = _753.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3243) / fast::max(_753.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _753.light_color[i].w);\n            float3 _3262 = float3(_3243, _753.light_pos[i].z);\n            l = _3262 / float3(fast::max(length(_3262), 9.9999997473787516355514526367188e-05));\n            if (_753.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _753.light_shadow_v[i].x;\n                float param_3 = _753.light_shadow_v[i].y;\n                float2 param_4 = -_3243;\n                float param_5 = _753.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3243;\n            att *= cookie_att(param_6, param_7, _753, fx_cookie_tex, light_smp);\n        }\n        if (_3065)\n        {\n            _3306 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3306 = 1.0;\n        }\n        total += (_753.light_color[i].xyz * (att * _3306));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3565 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3569 = uv * _3565;\n    float _3575 = _3565.x;\n    float _3577 = _3565.y;\n    float _3579 = fast::clamp(shape_rs.x, 0.0, fast::min(_3575, _3577));\n    float2 _3590 = (abs(_3569) - _3565) + float2(_3579);\n    float d = (length(fast::max(_3590, float2(0.0))) + fast::min(fast::max(_3590.x, _3590.y), 0.0)) - _3579;\n    float ax = params.y;\n    bool _3611 = params.y > 15.0;\n    if (_3611)\n    {\n        ax -= 20.0;\n    }\n    float _3622;\n    if (ax <= (-1.5))\n    {\n        _3622 = (-2.0) - ax;\n    }\n    else\n    {\n        _3622 = 0.0;\n    }\n    if (_3622 > 0.0)\n    {\n        float _3636 = _3622 * 0.5;\n        d = abs(d + _3636) - _3636;\n    }\n    float _3644 = fwidth(d);\n    float _3645 = fast::max(_3644, 9.9999997473787516355514526367188e-05);\n    float _3655 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3645)), 0.0, 1.0);\n    float _3660;\n    if (shape_rs.y > _3645)\n    {\n        _3660 = (_3655 * _3655) * (3.0 - (2.0 * _3655));\n    }\n    else\n    {\n        _3660 = _3655;\n    }\n    float4 c = color;\n    bool _3680 = (_3622 <= 0.0) && (ax > (-0.5));\n    if (_3680)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3694 = cos(ax);\n            float _3696 = sin(ax);\n            g = ((dot(_3569, float2(_3694, _3696)) / fast::max((abs(_3694) * _3575) + (abs(_3696) * _3577), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3611)\n        {\n            float4 _3739 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _3739;\n            float3 param = _3739.xyz;\n            float param_1 = xform.y;\n            float3 _3746 = fa_tex_fix(param, param_1);\n            float4 _4682 = c;\n            _4682.x = _3746.x;\n            _4682.y = _3746.y;\n            _4682.z = _3746.z;\n            c = _4682;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3758 = scene_rgb(param_2, xform);\n            float4 _3783 = mix(float4(color.xyz * color.w, color.w), float4(_3758 * color2.w, color2.w), float4(g));\n            float _3785 = _3783.w;\n            float3 _3787;\n            if (_3785 > 9.9999997473787516355514526367188e-06)\n            {\n                _3787 = _3783.xyz / float3(_3785);\n            }\n            else\n            {\n                _3787 = color.xyz;\n            }\n            c = float4(_3787, _3785);\n        }\n    }\n    float4 _4691 = c;\n    _4691.w = _4691.w * _3660;\n    c = _4691;\n    if (_3680 || (shape_rs.y > 0.0))\n    {\n        float _3828 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3837 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3837 + float3(_3828 * 0.0039215688593685626983642578125);\n            float3 _3843 = fa_srgb_to_linear(param_4);\n            float4 _4694 = c;\n            _4694.x = _3843.x;\n            _4694.y = _3843.y;\n            _4694.z = _3843.z;\n            c = _4694;\n        }\n        else\n        {\n            float4 _3853 = c;\n            float3 _3856 = _3853.xyz + float3(_3828 * 0.0039215688593685626983642578125);\n            float4 _4701 = _3853;\n            _4701.x = _3856.x;\n            _4701.y = _3856.y;\n            _4701.z = _3856.z;\n            c = _4701;\n        }\n        float4 _4706 = c;\n        _4706.w = fast::clamp(_4706.w + ((_3828 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4706.w)), 0.0, 1.0);\n        c = _4706;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _753, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& fa_fx_ddx, thread float2& fa_fx_ddy, thread float2& params)\n{\n    float2 _3343 = float2(_753.fx_rim_uv.x, 0.0);\n    float4 _3347 = tex.sample(smp, (fa_fx_p - _3343), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3348 = _3347.w;\n    float4 _3360 = tex.sample(smp, (fa_fx_p + _3343), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3361 = _3360.w;\n    float2 _3369 = float2(0.0, _753.fx_rim_uv.y);\n    float4 _3373 = tex.sample(smp, (fa_fx_p - _3369), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3374 = _3373.w;\n    float4 _3386 = tex.sample(smp, (fa_fx_p + _3369), gradient2d(fa_fx_ddx, fa_fx_ddy));\n    float _3387 = _3386.w;\n    float _3402 = _3348 - _3361;\n    float _3405 = _3387 - _3374;\n    float _3415 = cos(params.y);\n    float _3417 = sin(params.y);\n    float2 _3443 = ((float2(_3415, _3417) * _3402) + ((float2(-_3417, _3415) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3405)) / float2(fast::max(length(float2(_3402, _3405)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_753.light_pos[i].w < 0.0)\n        {\n            to_l = _753.light_pos[i].xy / float2(fast::max(length(_753.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3489 = _753.light_pos[i].xy - world_xy;\n            float _3492 = length(_3489);\n            att = powr(fast::clamp(1.0 - (_3492 / fast::max(_753.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _753.light_color[i].w);\n            to_l = _3489 / float2(fast::max(_3492, 9.9999997473787516355514526367188e-05));\n            if (_753.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _753.light_shadow_v[i].x;\n                float param_1 = _753.light_shadow_v[i].y;\n                float2 param_2 = -_3489;\n                float param_3 = _753.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3489;\n            att *= cookie_att(param_4, param_5, _753, fx_cookie_tex, light_smp);\n        }\n        sum += (_753.light_color[i].xyz * (att * fast::max(dot(_3443, to_l), 0.0)));\n    }\n    return (sum * _753.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3348, _3361), fast::min(_3374, _3387))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _753)\n{\n    float2 _759 = gl_FragCoord.xy * _753.fa_target.xy;\n    float _763 = _759.y;\n    return float2(_759.x, mix(_763, 1.0 - _763, _753.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _753, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _801 = base_mode < 0.5;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _753), _753.fa_time.x, base_mode, float4(0.0), _813 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, const device fa_points_buf& points, thread int& fa_inst_index_v)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float4 _867 = tex.sample(smp, fast::clamp(p, lo, hi), level(0.0));\n    float _872;\n    if (fa_fx_glyph)\n    {\n        _872 = _867.x;\n    }\n    else\n    {\n        _872 = _867.w;\n    }\n    bool _885 = p.x >= lo.x;\n    bool _893;\n    if (_885)\n    {\n        _893 = p.y >= lo.y;\n    }\n    else\n    {\n        _893 = _885;\n    }\n    bool _901;\n    if (_893)\n    {\n        _901 = p.x <= hi.x;\n    }\n    else\n    {\n        _901 = _893;\n    }\n    bool _909;\n    if (_901)\n    {\n        _909 = p.y <= hi.y;\n    }\n    else\n    {\n        _909 = _901;\n    }\n    return _909 ? _872 : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1134 = floor(p);\n    float2 _1137 = fract(p);\n    float2 _1146 = (_1137 * _1137) * (float2(3.0) - (_1137 * 2.0));\n    float2 param = _1134;\n    float2 param_1 = _1134 + float2(1.0, 0.0);\n    float _1157 = _1146.x;\n    float2 param_2 = _1134 + float2(0.0, 1.0);\n    float2 param_3 = _1134 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1157), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1157), _1146.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _918 = float((i % 3) - 1);\n    float2 d = float2(_918, float((i / 3) - 1));\n    bool _926 = _918 != 0.0;\n    bool _932;\n    if (_926)\n    {\n        _932 = d.y != 0.0;\n    }\n    else\n    {\n        _932 = _926;\n    }\n    if (_932 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float m = float(lowest);\n    float _962;\n    float _1014;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _962 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _962 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _962;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _962) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1012 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n            if (lowest)\n            {\n                _1014 = fast::min(m, _1012);\n            }\n            else\n            {\n                _1014 = fast::max(m, _1012);\n            }\n            m = _1014;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp, thread bool& fa_fx_glyph)\n{\n    float s = 0.0;\n    float _1035 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1051 = (radius * float(k)) / _1035;\n        float _1058 = 1.0 - (float(k - 1) / _1035);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1051) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1058 * fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph));\n        }\n    }\n    return (s / (4.0 * (_1035 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread bool& fa_fx_glyph, thread int& fa_fx_pass, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2206 = fa_fx_p - fa_fx_lo;\n    float2 _2211 = _2206 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2215 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2216 = fa_fx_lo - _2215;\n    float2 _2221 = fa_fx_hi + _2215;\n    bool _2227 = fa_fx_p.x >= _2216.x;\n    bool _2235;\n    if (_2227)\n    {\n        _2235 = fa_fx_p.y >= _2216.y;\n    }\n    else\n    {\n        _2235 = _2227;\n    }\n    bool _2243;\n    if (_2235)\n    {\n        _2243 = fa_fx_p.x <= _2221.x;\n    }\n    else\n    {\n        _2243 = _2235;\n    }\n    bool _2251;\n    if (_2243)\n    {\n        _2251 = fa_fx_p.y <= _2221.y;\n    }\n    else\n    {\n        _2251 = _2243;\n    }\n    bool inside = _2251;\n    bool _2253 = !_2251;\n    bool _2259;\n    if (_2253)\n    {\n        _2259 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2259 = _2253;\n    }\n    if (_2259)\n    {\n        float2 _2266 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2266;\n        bool _2271 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2280;\n        if (!_2271)\n        {\n            float2 param_1 = fa_fx_p + _2266;\n            _2280 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2280 = _2271;\n        }\n        inside = _2280;\n    }\n    float _2283;\n    if (inside)\n    {\n        _2283 = c.w;\n    }\n    else\n    {\n        _2283 = 0.0;\n    }\n    float alpha = _2283;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2216;\n    float2 param_4 = _2221;\n    float _2300 = fa_fx_a(param_2, param_3, param_4, tex, smp, fa_fx_glyph);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2206) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2343 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2350 = smoothstep(_2343, _2343 + 0.0199999995529651641845703125, n);\n        float _2354 = _2343 + fa_fx_dis_b.x;\n        alpha *= _2350;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2374 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2374, float3(((1.0 - smoothstep(_2354, _2354 + 0.0199999995529651641845703125, n)) * _2350) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2413 = ((dot(_2211 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2424 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2430 = smoothstep(_2424, _2424 + 0.0199999995529651641845703125, _2413);\n        float _2434 = _2424 + fa_fx_burn_c.x;\n        alpha *= _2430;\n        float3 _2474 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2478 = scene_rgb(param_7, xform);\n        float3 _2481 = mix(_2474, _2478, float3((((1.0 - smoothstep(_2434, _2434 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2413)) * _2430) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2481;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2486 = scene_rgb(param_8, xform);\n        rgb = mix(_2481, _2486, float3(((1.0 - smoothstep(_2434, _2434 + 0.0199999995529651641845703125, _2413)) * _2430) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2507 = cos(fa_fx_grad_b.w);\n            float _2510 = sin(fa_fx_grad_b.w);\n            float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2211 - float2(0.5), float2(_2507, _2510)) / ((abs(_2507) + abs(_2510)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            float3 _2538 = scene_rgb(param_9, xform);\n            rgb = mix(rgb, _2538, float3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2573 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2589 = scene_rgb(param_11, xform);\n            rgb = mix(rgb, ((_2589 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2573))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2573), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2216;\n            float2 param_14 = _2221;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2648 = scene_rgb(param_19, xform);\n            rgb = mix(rgb, _2648, float3((_2300 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp, fa_fx_glyph))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2667 = scene_rgb(param_20, xform);\n            rgb = mix(rgb, _2667, float3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2700 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2705 = 0.5 * _2700;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2723 = scene_rgb(param_21, xform);\n            rgb = mix(rgb, _2723, float3((1.0 - smoothstep(0.0, _2705, abs(((dot(_2211 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2700, 1.0 + _2705, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    float4 acc = float4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2739 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2757 = int(fa_fx_shad_b.w + 0.5);\n            float2 _2761 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2761;\n            float2 param_23 = _2216;\n            float2 param_24 = _2221;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp, fa_fx_glyph);\n            for (int i = 0; i < _2757; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                float2 param_27 = _2761 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2216;\n                float2 param_29 = _2221;\n                s += fa_fx_a(param_27, param_28, param_29, tex, smp, fa_fx_glyph);\n            }\n            float _2813 = ((s / (2.0 + float(_2757))) * fa_fx_shad_a.w) * _2739;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2817 = scene_rgb(param_30, xform);\n            acc = float4(_2817 * _2813, _2813);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2216;\n            float2 param_33 = _2221;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2853 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp, fa_fx_glyph) * fa_fx_glow_a.w, 0.0, 1.0) * _2739;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2857 = scene_rgb(param_37, xform);\n            acc = float4(_2857 * _2853, _2853) + (acc * (1.0 - _2853));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2216;\n            float2 param_40 = _2221;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2902 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp, fa_fx_glyph) * (1.0 - _2300)) * fa_fx_outl_a.w) * _2739;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2906 = scene_rgb(param_45, xform);\n            acc = float4(_2906 * _2902, _2902) + (acc * (1.0 - _2902));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    float4 _2931 = acc;\n    float4 _2935 = float4(rgb * alpha, alpha) + (_2931 * (1.0 - alpha));\n    acc = _2935;\n    float3 _2939;\n    if (_2935.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2939 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _2939 = rgb;\n    }\n    return float4(_2939, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _753 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float2 fa_fx_ddx = dfdx(in.uv);\n    float2 fa_fx_ddy = dfdy(in.uv);\n    bool fa_fx_glyph = false;\n    int fa_fx_pass = 0;\n    bool _3882 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_3882)\n    {\n        fa_fx_begin(in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _3894 = in.params.x > 31.5;\n    if (_3894)\n    {\n        mode -= 32.0;\n    }\n    float _3902 = mode;\n    bool _3904 = _3902 > 15.5;\n    if (_3904)\n    {\n        mode -= 16.0;\n    }\n    float _3912 = mode;\n    bool _3914 = _3912 > 7.5;\n    if (_3914)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_3904)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_3904)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _3972 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, fa_fx_glyph, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _3974 = _3972 * in.color;\n                float4 param_4 = _3974;\n                float param_5 = mode;\n                float _3981 = _3974.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex), _3981);\n                if (_753.fx_rim.w > 0.5)\n                {\n                    float param_6 = _3981;\n                    float param_7 = mode;\n                    float4 _3997 = out.frag_color;\n                    float3 _3999 = _3997.xyz + rim_color(param_6, param_7, shadow_tex, shadow_smp, tex, smp, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fa_fx_ddx, fa_fx_ddy, in.params);\n                    out.frag_color.x = _3999.x;\n                    out.frag_color.y = _3999.y;\n                    out.frag_color.z = _3999.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3882)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            out.frag_color = float4(0.0);\n                        }\n                        else\n                        {\n                            float4 _4021 = fa_fx_picture(tex, smp, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_glyph, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                            float3 param_8 = in.color.xyz;\n                            float3 _4025 = fa_fx_recolor(param_8, in.xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                            out.frag_color = float4(_4025 * _4021.xyz, in.color.w * _4021.w);\n                        }\n                    }\n                    else\n                    {\n                        out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                    }\n                }\n                else\n                {\n                    float _4057 = length(in.uv);\n                    float _4060 = fwidth(_4057);\n                    float _4061 = fast::max(_4060, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _4057) / _4061) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _4057) / _4061) + 0.5, 0.0, 1.0) * fast::clamp(((_4057 - in.params.y) / _4061) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4101 = fast::clamp(1.0 - _4057, 0.0, 1.0);\n                            cov = (_4101 * _4101) * (3.0 - (2.0 * _4101));\n                        }\n                    }\n                    float3 _4110;\n                    if (_3904)\n                    {\n                        float4 param_9 = in.color;\n                        float param_10 = 5.0;\n                        _4110 = lit_color(param_9, param_10, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _753, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, fa_fx_ddx, fa_fx_ddy, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _4110 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_4110, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753.fx_emit.w > 0.5)\n    {\n        float3 e = _753.fx_emit.xyz;\n        if (_753.fx_emit.w > 1.5)\n        {\n            float3 param_11 = fx_emissive_tex.sample(smp, ((fa_fx_p * _753.fx_emit_uv.xy) + _753.fx_emit_uv.zw), gradient2d(fa_fx_ddx * _753.fx_emit_uv.xy, fa_fx_ddy * _753.fx_emit_uv.xy)).xyz;\n            float param_12 = _753.fx_emit.w - 2.0;\n            float3 _4174 = fa_tex_fix(param_11, param_12);\n            e *= _4174;\n        }\n        float4 _4178 = out.frag_color;\n        float3 _4180 = _4178.xyz + e;\n        out.frag_color.x = _4180.x;\n        out.frag_color.y = _4180.y;\n        out.frag_color.z = _4180.z;\n    }\n    float param_13 = mode;\n    QuadInput _4190 = fa_quad_input(param_13, gl_FragCoord, _753, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4520 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput{ fa_fx_p, _4190.color, _4190.world_pos, _4190.screen_uv, _4190.time, _4190.mode, _4190.custom, _4190.life };\n    QuadSurface param_15 = QuadSurface{ _4520 };\n    fragment0(param_14, param_15, points, in.fa_inst_index_v);\n    _4520 = param_15.color;\n    out.frag_color = param_15.color;\n    if (_3882)\n    {\n        float4 param_16 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_16, tex, smp, in.xform, in.color, fa_fx_glyph, fa_fx_pass, fa_fx_mask, fa_fx_grain, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_3894)\n    {\n        float4 _4215 = out.frag_color;\n        float3 param_17 = in.color2.xyz;\n        float3 _4220 = scene_rgb(param_17, in.xform);\n        float3 _4224 = mix(_4215.xyz, _4220, float3(in.color2.w));\n        out.frag_color.x = _4224.x;\n        out.frag_color.y = _4224.y;\n        out.frag_color.z = _4224.z;\n    }\n    if (_3914)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4247 = _753.fog_col.w > 0.0;\n    bool _4255;\n    if (!_4247)\n    {\n        _4255 = _753.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4255 = _4247;\n    }\n    if (_4255)\n    {\n        float3 _4269 = float3(in.world_xy, in.world_z) - _753.fog_eye.xyz;\n        float _4275 = dot(_4269, _753.fog_c.xyz);\n        bool _4279 = _753.fog_c.w > 0.5;\n        float _4280;\n        if (_4279)\n        {\n            _4280 = _4275;\n        }\n        else\n        {\n            _4280 = length(_4269);\n        }\n        float _4292 = _4280 - _753.fog_b.x;\n        if (_4292 > 0.0)\n        {\n            float _4301 = _753.fog_col.w * _4292;\n            float tau = _4301 * _4301;\n            if (_753.fog_b.y > 0.0)\n            {\n                float _4317;\n                if (_4279)\n                {\n                    _4317 = in.world_xy.y - (_753.fog_c.y * _4275);\n                }\n                else\n                {\n                    _4317 = _753.fog_eye.y;\n                }\n                float _4338 = mix(_4317, in.world_xy.y, fast::clamp(_753.fog_b.x / _4280, 0.0, 1.0));\n                float _4342 = in.world_xy.y - _4338;\n                float _4347 = _4338 - _753.fog_b.z;\n                float _4352 = in.world_xy.y - _753.fog_b.z;\n                bool _4355 = _4347 <= 0.0;\n                bool _4356 = !_4355;\n                bool _4362;\n                if (_4356)\n                {\n                    _4362 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4362 = _4355;\n                }\n                float _4363;\n                if (_4362)\n                {\n                    _4363 = _753.fog_b.y;\n                }\n                else\n                {\n                    _4363 = _753.fog_b.y * exp(-fast::min(_753.fog_b.w * _4347, 80.0));\n                }\n                bool _4390;\n                if (_4356)\n                {\n                    _4390 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4390 = _4355;\n                }\n                float _4391;\n                if (_4390)\n                {\n                    _4391 = _753.fog_b.y * _4347;\n                }\n                else\n                {\n                    _4391 = (_753.fog_b.y * (1.0 - exp(-fast::min(_753.fog_b.w * _4347, 80.0)))) / _753.fog_b.w;\n                }\n                bool _4416 = _4352 <= 0.0;\n                bool _4423;\n                if (!_4416)\n                {\n                    _4423 = _753.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4423 = _4416;\n                }\n                float _4424;\n                if (_4423)\n                {\n                    _4424 = _753.fog_b.y * _4352;\n                }\n                else\n                {\n                    _4424 = (_753.fog_b.y * (1.0 - exp(-fast::min(_753.fog_b.w * _4352, 80.0)))) / _753.fog_b.w;\n                }\n                float _4451;\n                if (abs(_4342) < 0.001000000047497451305389404296875)\n                {\n                    _4451 = _4363;\n                }\n                else\n                {\n                    _4451 = (_4424 - _4391) / _4342;\n                }\n                tau += (_4292 * fast::max(_4451, 0.0));\n            }\n            float4 _4474 = out.frag_color;\n            float3 _4482 = mix(_4474.xyz, _753.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4482.x;\n            out.frag_color.y = _4482.y;\n            out.frag_color.z = _4482.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_122",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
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
              "msl_texture_n": 7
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
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n    int fa_inst_index_v [[user(locn9)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, const device fa_points_buf& points, thread int& fa_inst_index_v)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _242 = tex.sample(smp, in.uv);\n    float3 param = _242.xyz;\n    float param_1 = in.xform.y;\n    float3 _253 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_253, _242.w) * in.color;\n    float param_2 = 0.0;\n    float4 _314 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _314 };\n    fragment0(param_3, param_4, points, in.fa_inst_index_v);\n    _314 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "inst_name": "_122",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          }
        ],
        "samplers": [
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
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
