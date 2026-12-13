{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    int fa_inst_index_v [[user(locn9)]];\n    float fa_fx_v [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    float3 _86 = v.world_pos;\n    float2 _93 = fa_vs_points.data[int(gl_InstanceIndex)].pos.xy + ((_86.xy * fa_vs_points.data[int(gl_InstanceIndex)].pos.w) * ((((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0)) ? 0.0 : 1.0));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _122 [[buffer(0)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    out.fa_inst_index_v = int(gl_InstanceIndex);\n    float3 _219 = in.position;\n    float2 _220 = in.texcoord0;\n    float4 _221 = in.color0;\n    if (_122.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _132 = fa_srgb_to_linear(param);\n        float4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex param_1 = QuadVertex{ _219, _220, _221 };\n    vertex0(param_1, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    out.gl_Position = _122.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _122.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _197 = mod(in.params0.x, 8.0);\n    bool _200 = _197 < 0.5;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 4.5) && (_197 < 6.5);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = in.shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0;\n    }\n    out.fa_fx_v = _212;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    int fa_inst_index_v [[user(locn9)]];\n    float fa_fx_v [[user(locn10), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1076 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1086 = _1076 + float3(dot(_1076, _1076.yzx + float3(33.3300018310546875)));\n    return fract((_1086.x + _1086.y) * _1086.z);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_fx_begin(thread float2& uv, thread float2& world_xy, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float& fa_fx_time, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_glitch, thread float4& fa_fx_split, thread float4& fa_fx_wave, thread float4& fa_fx_wob, thread float4& fa_fx_pix, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b, thread float4& fa_fx_wind)\n{\n    int _1171 = int(fa_fx_v + 0.5);\n    int t = _1171;\n    int param = _1171;\n    float4 _1175 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1180 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1185 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1192 = int(_1175.x + 0.5);\n    fa_fx_mask = _1192;\n    fa_fx_grain = _1175.z;\n    fa_fx_time = _1175.w;\n    fa_fx_upp = _1185.xy;\n    float2 cell = float2(0.0);\n    float2 _1211 = _1180.xy;\n    float2 lo = _1211;\n    float2 _1214 = _1180.zw;\n    float2 hi = _1214;\n    if (_1175.y > 0.5)\n    {\n        float2 _1229 = floor(((uv - _1211) / _1214) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1229;\n        float2 _1236 = _1211 + (_1229 * _1214);\n        lo = _1236;\n        hi = _1236 + _1185.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1192 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1192 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1192 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1192 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1192 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1192 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1192 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    if ((_1192 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1384 = (_1192 & 256) != 0;\n    if (_1384)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1192 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1408 = (_1192 & 1024) != 0;\n    if (_1408)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1420 = (_1192 & 2048) != 0;\n    if (_1420)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1432 = (_1192 & 4096) != 0;\n    if (_1432)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1192 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1192 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25, fa_fx_tex, fa_fx_smp);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1192 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26, fa_fx_tex, fa_fx_smp);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    if ((_1192 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28, fa_fx_tex, fa_fx_smp);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1511 = (_1192 & 131072) != 0;\n    if (_1511)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    if ((_1192 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1540 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n        if (_1420)\n        {\n            float _1558 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            float2 _1563 = (lo + hi) * 0.5;\n            p = _1563 + ((p - _1563) * float2(1.0 / _1558, _1558));\n        }\n        if (_1511)\n        {\n            float _1583;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1583 = 1.0 - _1540.y;\n            }\n            else\n            {\n                _1583 = _1540.y;\n            }\n            float _1593 = fast::clamp(_1583, 0.0, 1.0);\n            float2 _4436 = p;\n            _4436.x = _4436.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1593) * _1593) * fa_fx_upp.x);\n            p = _4436;\n        }\n        if (_1408)\n        {\n            float2 _1634 = (p - lo) / fa_fx_upp;\n            float _1639 = 6.283185482025146484375 / fast::max(fa_fx_wave.z, 1.0);\n            float _1645 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1634.y * _1639) + _1645), fa_fx_wave.y * sin((_1634.x * _1639) + _1645)) * fa_fx_upp);\n        }\n        if (_1384)\n        {\n            float _1690 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1697 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            float2 param_31 = float2(_1690, _1697);\n            float2 param_32 = float2(_1690 + 37.0, _1697 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4445 = p;\n                _4445.x = _4445.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4445;\n            }\n        }\n        if (_1432)\n        {\n            float2 _1743 = (p - lo) / fa_fx_upp;\n            float2 _1749 = (hi - lo) / fa_fx_upp;\n            float2 _1768 = lo + ((floor((floor(_1743 / float2(fa_fx_pix.x)) + float2(0.5)) * fa_fx_pix.x) + float2(0.5)) * fa_fx_upp);\n            float _1771 = _1743.x;\n            bool _1772 = _1771 >= 0.0;\n            bool _1778;\n            if (_1772)\n            {\n                _1778 = _1743.y >= 0.0;\n            }\n            else\n            {\n                _1778 = _1772;\n            }\n            bool _1786;\n            if (_1778)\n            {\n                _1786 = _1771 <= _1749.x;\n            }\n            else\n            {\n                _1786 = _1778;\n            }\n            bool _1794;\n            if (_1786)\n            {\n                _1794 = _1743.y <= _1749.y;\n            }\n            else\n            {\n                _1794 = _1786;\n            }\n            float2 _1796;\n            if (_1794)\n            {\n                float2 _1802 = fa_fx_upp * 0.5;\n                _1796 = fast::clamp(_1768, lo + _1802, hi - _1802);\n            }\n            else\n            {\n                _1796 = _1768;\n            }\n            p = _1796;\n        }\n        fa_fx_p = p;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _1818 = tex.sample(smp, p, level(0.0));\n    float3 param = _1818.xyz;\n    float param_1 = xform.y;\n    float3 _1825 = fa_tex_fix(param, param_1);\n    return float4(_1825, _1818.w);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_fx_in(thread const float2& p, thread float2& fa_fx_upp, thread float2& fa_fx_lo, thread float2& fa_fx_hi)\n{\n    float2 _1837 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1843 = _1837.x;\n    bool _1845 = p.x >= (fa_fx_lo.x - _1843);\n    bool _1856;\n    if (_1845)\n    {\n        _1856 = p.y >= (fa_fx_lo.y - _1837.y);\n    }\n    else\n    {\n        _1856 = _1845;\n    }\n    bool _1867;\n    if (_1856)\n    {\n        _1867 = p.x <= (fa_fx_hi.x + _1843);\n    }\n    else\n    {\n        _1867 = _1856;\n    }\n    bool _1878;\n    if (_1867)\n    {\n        _1878 = p.y <= (fa_fx_hi.y + _1837.y);\n    }\n    else\n    {\n        _1878 = _1867;\n    }\n    return _1878;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_picture(texture2d<float> tex, sampler smp, thread float3& xform, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param, tex, smp, xform);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n    {\n        float4 _4459 = t;\n        _4459.w = 0.0;\n        t = _4459;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1905 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1909 = fa_fx_p - _1905;\n        float2 param_2 = _1909;\n        float4 tr = fa_fx_tex_color(param_2, tex, smp, xform);\n        float2 _1915 = fa_fx_p + _1905;\n        float2 param_3 = _1915;\n        float4 tb = fa_fx_tex_color(param_3, tex, smp, xform);\n        float2 param_4 = _1909;\n        if (!fa_fx_in(param_4, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4461 = tr;\n            _4461.w = 0.0;\n            tr = _4461;\n        }\n        float2 param_5 = _1915;\n        if (!fa_fx_in(param_5, fa_fx_upp, fa_fx_lo, fa_fx_hi))\n        {\n            float4 _4463 = tb;\n            _4463.w = 0.0;\n            tb = _4463;\n        }\n        float _1944 = fast::max(t.w, fast::max(tr.w, tb.w));\n        float3 _1965;\n        if (_1944 > 9.9999997473787516355514526367188e-06)\n        {\n            _1965 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / float3(_1944);\n        }\n        else\n        {\n            _1965 = t.xyz;\n        }\n        t = float4(_1965, _1944);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1990;\n        if (xform.x > 0.5)\n        {\n            float3 param_6 = fast::max(t.xyz, float3(0.0));\n            float3 _1997 = fa_linear_to_srgb(param_6);\n            _1990 = _1997;\n        }\n        else\n        {\n            _1990 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2012 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2012; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2036 = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n            float3 param_9 = _2036.xyz;\n            float3 _2051 = scene_rgb(param_9, xform);\n            res = mix(res, _2051, float3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1990, fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp).xyz))) * _2036.w) * fa_fx_pal_h.x));\n        }\n        float4 _4475 = t;\n        _4475.x = res.x;\n        _4475.y = res.y;\n        _4475.z = res.z;\n        t = _4475;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2078 = t;\n        float3 _2101 = ((_2078.xyz * fa_fx_hue.x) + (cross(float3(0.57735025882720947265625), _2078.xyz) * fa_fx_hue.y)) + (float3(0.57735025882720947265625) * (dot(float3(0.57735025882720947265625), _2078.xyz) * (1.0 - fa_fx_hue.x)));\n        float4 _4482 = _2078;\n        _4482.x = _2101.x;\n        _4482.y = _2101.y;\n        _4482.z = _2101.z;\n        t = _4482;\n    }\n    return t;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _706 = tex.sample(smp, p);\n    float3 param = _706.xyz;\n    float param_1 = xform.y;\n    float3 _716 = fa_tex_fix(param, param_1);\n    return float4(_716, _706.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v, thread int& fa_fx_mask, thread float2& fa_fx_upp, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_split, thread float4& fa_fx_hue, thread float4& fa_fx_pal_h, thread int& fa_fx_pal_t)\n{\n    float4 _2113;\n    if (fa_fx_v > 0.5)\n    {\n        _2113 = fa_fx_picture(tex, smp, xform, fa_fx_tex, fa_fx_smp, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n    }\n    else\n    {\n        float2 param = uv;\n        _2113 = tex_color(param, tex, smp, xform);\n    }\n    return _2113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _750, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _2932 = (world_xy * _750.gi_xf.xy) + _750.gi_xf.zw;\n    float4 _2939 = fx_gi_tex.sample(light_smp, _2932, level(0.0));\n    float _2942 = _2932.x;\n    bool _2943 = _2942 >= 0.0;\n    bool _2949;\n    if (_2943)\n    {\n        _2949 = _2932.y >= 0.0;\n    }\n    else\n    {\n        _2949 = _2943;\n    }\n    bool _2955;\n    if (_2949)\n    {\n        _2955 = _2942 <= 1.0;\n    }\n    else\n    {\n        _2955 = _2949;\n    }\n    bool _2961;\n    if (_2955)\n    {\n        _2961 = _2932.y <= 1.0;\n    }\n    else\n    {\n        _2961 = _2955;\n    }\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2939.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    float3 _2969;\n    if (_2968)\n    {\n        _2969 = (_2939.xyz / float3(_2939.w)) * _750.gi_p.x;\n    }\n    else\n    {\n        _2969 = float3(0.0);\n    }\n    return _2969;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _197 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_197.x * 255.0) + 0.5) * 256.0) + floor((_197.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0 * floor(_299 * 0.0009765625));\n    float _312 = _309 + 1.0;\n    float i1 = _312;\n    if (_312 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _299);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _349 = length(d);\n    float result = 1.0;\n    if (_349 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _360 = precise::atan2(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0)\n        {\n            _363 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875;\n        float _382 = fast::min((size * 10.0) / _349, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0 * floor(_408 * 0.0009765625));\n            float _422 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _454 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _349)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _478 = 1.0 - (0.800000011920928955078125 * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _234 = precise::atan2(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0)\n    {\n        _237 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875;\n    float _254 = fast::min(floor(_249), 1023.0);\n    float _261 = _254 + 1.0;\n    float i1 = _261;\n    if (_261 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _221) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _221) + 0.5, 0.0, 1.0), _249 - _254);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _559 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5;\n    float2 c = float2(_563, 0.5 - _559.y);\n    bool _571 = _563 >= 0.0;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    float2 _591 = c;\n    float2 _596 = fast::clamp(_591, float2(0.001953125), float2(0.998046875));\n    c = _596;\n    return float3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _750, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_750.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _750.light_cookie[i];\n    float4 param_1 = _750.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2906 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2906.xy, level(0.0));\n    return cookie_value(param_3) * _2906.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _750, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2991 = _750.lit.y > 0.5;\n    if (_2991)\n    {\n        float3 param = normal_tex.sample(smp, ((fa_fx_p * _750.normal_uv.xy) + _750.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _3015 = fa_tex_fix(param, param_1);\n        float3 _3018 = (_3015 * 2.0) - float3(1.0);\n        float _3025 = cos(params.y);\n        float _3027 = sin(params.y);\n        n = fast::normalize(float3((float2(_3025, _3027) * _3018.x) + ((float2(-_3027, _3025) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3018.y), fast::max(_3018.z, 0.0500000007450580596923828125)));\n    }\n    bool _3060 = !_2991;\n    bool _3066;\n    if (_3060)\n    {\n        _3066 = _750.lit.z > 0.5;\n    }\n    else\n    {\n        _3066 = _3060;\n    }\n    float3 _3069;\n    if (_3066)\n    {\n        _3069 = _750.flat_ambient.xyz;\n    }\n    else\n    {\n        _3069 = _750.ambient.xyz;\n    }\n    float3 total = _3069;\n    if (_750.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_750, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _3094;\n    if (_3066)\n    {\n        _3094 = _750.lit.z < 1.5;\n    }\n    else\n    {\n        _3094 = _3066;\n    }\n    if (_3094)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _750.light_map.xy), level(0.0)).xyz * _750.light_map.z);\n    }\n    float3 l;\n    float _3220;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3131;\n        if (!_3066)\n        {\n            _3131 = float(i) >= _750.lit.x;\n        }\n        else\n        {\n            _3131 = _3066;\n        }\n        if (_3131)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_750.light_pos[i].w < 0.0)\n        {\n            l = _750.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3157 = _750.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_3157) / fast::max(_750.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _750.light_color[i].w);\n            float3 _3176 = float3(_3157, _750.light_pos[i].z);\n            l = _3176 / float3(fast::max(length(_3176), 9.9999997473787516355514526367188e-05));\n            if (_750.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _750.light_shadow_v[i].x;\n                float param_3 = _750.light_shadow_v[i].y;\n                float2 param_4 = -_3157;\n                float param_5 = _750.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3157;\n            att *= cookie_att(param_6, param_7, _750, fx_cookie_tex, light_smp);\n        }\n        if (_2991)\n        {\n            _3220 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3220 = 1.0;\n        }\n        total += (_750.light_color[i].xyz * (att * _3220));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _3470 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _3474 = uv * _3470;\n    float _3480 = _3470.x;\n    float _3482 = _3470.y;\n    float _3484 = fast::clamp(shape_rs.x, 0.0, fast::min(_3480, _3482));\n    float2 _3495 = (abs(_3474) - _3470) + float2(_3484);\n    float d = (length(fast::max(_3495, float2(0.0))) + fast::min(fast::max(_3495.x, _3495.y), 0.0)) - _3484;\n    float ax = params.y;\n    bool _3516 = params.y > 15.0;\n    if (_3516)\n    {\n        ax -= 20.0;\n    }\n    float _3527;\n    if (ax <= (-1.5))\n    {\n        _3527 = (-2.0) - ax;\n    }\n    else\n    {\n        _3527 = 0.0;\n    }\n    if (_3527 > 0.0)\n    {\n        float _3541 = _3527 * 0.5;\n        d = abs(d + _3541) - _3541;\n    }\n    float _3549 = fwidth(d);\n    float _3550 = fast::max(_3549, 9.9999997473787516355514526367188e-05);\n    float _3560 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _3550)), 0.0, 1.0);\n    float _3565;\n    if (shape_rs.y > _3550)\n    {\n        _3565 = (_3560 * _3560) * (3.0 - (2.0 * _3560));\n    }\n    else\n    {\n        _3565 = _3560;\n    }\n    float4 c = color;\n    bool _3585 = (_3527 <= 0.0) && (ax > (-0.5));\n    if (_3585)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3599 = cos(ax);\n            float _3601 = sin(ax);\n            g = ((dot(_3474, float2(_3599, _3601)) / fast::max((abs(_3599) * _3480) + (abs(_3601) * _3482), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_3516)\n        {\n            float4 _3644 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _3644;\n            float3 param = _3644.xyz;\n            float param_1 = xform.y;\n            float3 _3651 = fa_tex_fix(param, param_1);\n            float4 _4546 = c;\n            _4546.x = _3651.x;\n            _4546.y = _3651.y;\n            _4546.z = _3651.z;\n            c = _4546;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3663 = scene_rgb(param_2, xform);\n            float4 _3688 = mix(float4(color.xyz * color.w, color.w), float4(_3663 * color2.w, color2.w), float4(g));\n            float _3690 = _3688.w;\n            float3 _3692;\n            if (_3690 > 9.9999997473787516355514526367188e-06)\n            {\n                _3692 = _3688.xyz / float3(_3690);\n            }\n            else\n            {\n                _3692 = color.xyz;\n            }\n            c = float4(_3692, _3690);\n        }\n    }\n    float4 _4555 = c;\n    _4555.w = _4555.w * _3565;\n    c = _4555;\n    if (_3585 || (shape_rs.y > 0.0))\n    {\n        float _3733 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3742 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3742 + float3(_3733 * 0.0039215688593685626983642578125);\n            float3 _3748 = fa_srgb_to_linear(param_4);\n            float4 _4558 = c;\n            _4558.x = _3748.x;\n            _4558.y = _3748.y;\n            _4558.z = _3748.z;\n            c = _4558;\n        }\n        else\n        {\n            float4 _3758 = c;\n            float3 _3761 = _3758.xyz + float3(_3733 * 0.0039215688593685626983642578125);\n            float4 _4565 = _3758;\n            _4565.x = _3761.x;\n            _4565.y = _3761.y;\n            _4565.z = _3761.z;\n            c = _4565;\n        }\n        float4 _4570 = c;\n        _4570.w = fast::clamp(_4570.w + ((_3733 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4570.w)), 0.0, 1.0);\n        c = _4570;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _750, thread float2& world_xy, thread float2& fa_fx_p, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _3257 = float2(_750.fx_rim_uv.x, 0.0);\n    float4 _3259 = tex.sample(smp, (fa_fx_p - _3257));\n    float _3260 = _3259.w;\n    float4 _3270 = tex.sample(smp, (fa_fx_p + _3257));\n    float _3271 = _3270.w;\n    float2 _3279 = float2(0.0, _750.fx_rim_uv.y);\n    float4 _3281 = tex.sample(smp, (fa_fx_p - _3279));\n    float _3282 = _3281.w;\n    float4 _3292 = tex.sample(smp, (fa_fx_p + _3279));\n    float _3293 = _3292.w;\n    float _3308 = _3260 - _3271;\n    float _3311 = _3293 - _3282;\n    float _3321 = cos(params.y);\n    float _3323 = sin(params.y);\n    float2 _3349 = ((float2(_3321, _3323) * _3308) + ((float2(-_3323, _3321) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3311)) / float2(fast::max(length(float2(_3308, _3311)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _750.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_750.light_pos[i].w < 0.0)\n        {\n            to_l = _750.light_pos[i].xy / float2(fast::max(length(_750.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _3395 = _750.light_pos[i].xy - world_xy;\n            float _3398 = length(_3395);\n            att = powr(fast::clamp(1.0 - (_3398 / fast::max(_750.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _750.light_color[i].w);\n            to_l = _3395 / float2(fast::max(_3398, 9.9999997473787516355514526367188e-05));\n            if (_750.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _750.light_shadow_v[i].x;\n                float param_1 = _750.light_shadow_v[i].y;\n                float2 param_2 = -_3395;\n                float param_3 = _750.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3395;\n            att *= cookie_att(param_4, param_5, _750, fx_cookie_tex, light_smp);\n        }\n        sum += (_750.light_color[i].xyz * (att * fast::max(dot(_3349, to_l), 0.0)));\n    }\n    return (sum * _750.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_3260, _3271), fast::min(_3282, _3293))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _750)\n{\n    float2 _756 = gl_FragCoord.xy * _750.fa_target.xy;\n    float _760 = _756.y;\n    return float2(_756.x, mix(_760, 1.0 - _760, _750.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _750, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _798 = base_mode < 0.5;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _750), _750.fa_time.x, base_mode, float4(0.0), _810 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, const device fa_points_buf& points, thread int& fa_inst_index_v)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _870 = p.x >= lo.x;\n    bool _878;\n    if (_870)\n    {\n        _878 = p.y >= lo.y;\n    }\n    else\n    {\n        _878 = _870;\n    }\n    bool _886;\n    if (_878)\n    {\n        _886 = p.x <= hi.x;\n    }\n    else\n    {\n        _886 = _878;\n    }\n    bool _894;\n    if (_886)\n    {\n        _894 = p.y <= hi.y;\n    }\n    else\n    {\n        _894 = _886;\n    }\n    return _894 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1100 = floor(p);\n    float2 _1103 = fract(p);\n    float2 _1112 = (_1103 * _1103) * (float2(3.0) - (_1103 * 2.0));\n    float2 param = _1100;\n    float2 param_1 = _1100 + float2(1.0, 0.0);\n    float _1123 = _1112.x;\n    float2 param_2 = _1100 + float2(0.0, 1.0);\n    float2 param_3 = _1100 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1123), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1123), _1112.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _903 = float((i % 3) - 1);\n    float2 d = float2(_903, float((i / 3) - 1));\n    bool _911 = _903 != 0.0;\n    bool _917;\n    if (_911)\n    {\n        _917 = d.y != 0.0;\n    }\n    else\n    {\n        _917 = _911;\n    }\n    if (_917 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const int& rings, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _980;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _948 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _948;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _948) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _978 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _980 = fast::min(m, _978);\n            }\n            else\n            {\n                _980 = fast::max(m, _978);\n            }\n            m = _980;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, thread const int& rings, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    float _1001 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1017 = (radius * float(k)) / _1001;\n        float _1024 = 1.0 - (float(k - 1) / _1001);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1017) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1024 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return (s / (4.0 * (_1001 + 1.0))) * 2.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float4& color, thread int& fa_fx_mask, thread float& fa_fx_grain, thread float& fa_fx_time, thread float2& fa_fx_upp, thread float2& fa_fx_cell, thread float2& fa_fx_p, thread float2& fa_fx_lo, thread float2& fa_fx_hi, thread float4& fa_fx_outl_a, thread float4& fa_fx_outl_b, thread float4& fa_fx_inner_a, thread float4& fa_fx_inner_b, thread float4& fa_fx_flash_a, thread float4& fa_fx_shine_a, thread float4& fa_fx_shine_b, thread float4& fa_fx_glow_a, thread float4& fa_fx_glow_b, thread float4& fa_fx_dis_a, thread float4& fa_fx_dis_b, thread float4& fa_fx_burn_a, thread float4& fa_fx_burn_b, thread float4& fa_fx_burn_c, thread float4& fa_fx_shad_a, thread float4& fa_fx_shad_b, thread float4& fa_fx_split, thread float4& fa_fx_holo_a, thread float4& fa_fx_holo_b, thread float4& fa_fx_grad_a, thread float4& fa_fx_grad_b)\n{\n    float2 _2137 = fa_fx_p - fa_fx_lo;\n    float2 _2142 = _2137 / fast::max(fa_fx_hi - fa_fx_lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _2146 = fa_fx_upp * 0.00999999977648258209228515625;\n    float2 _2147 = fa_fx_lo - _2146;\n    float2 _2152 = fa_fx_hi + _2146;\n    bool _2160 = fa_fx_p.x >= _2147.x;\n    bool _2168;\n    if (_2160)\n    {\n        _2168 = fa_fx_p.y >= _2147.y;\n    }\n    else\n    {\n        _2168 = _2160;\n    }\n    bool _2176;\n    if (_2168)\n    {\n        _2176 = fa_fx_p.x <= _2152.x;\n    }\n    else\n    {\n        _2176 = _2168;\n    }\n    bool _2184;\n    if (_2176)\n    {\n        _2184 = fa_fx_p.y <= _2152.y;\n    }\n    else\n    {\n        _2184 = _2176;\n    }\n    bool inside = _2184;\n    bool _2186 = !_2184;\n    bool _2192;\n    if (_2186)\n    {\n        _2192 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2192 = _2186;\n    }\n    if (_2192)\n    {\n        float2 _2199 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2199;\n        bool _2204 = fa_fx_in(param, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        bool _2213;\n        if (!_2204)\n        {\n            float2 param_1 = fa_fx_p + _2199;\n            _2213 = fa_fx_in(param_1, fa_fx_upp, fa_fx_lo, fa_fx_hi);\n        }\n        else\n        {\n            _2213 = _2204;\n        }\n        inside = _2213;\n    }\n    float _2216;\n    if (inside)\n    {\n        _2216 = c.w;\n    }\n    else\n    {\n        _2216 = 0.0;\n    }\n    float alpha = _2216;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2147;\n    float2 param_4 = _2152;\n    float _2233 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2137) / fa_fx_upp) / float2(fast::max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2276 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2283 = smoothstep(_2276, _2276 + 0.0199999995529651641845703125, n);\n        float _2287 = _2276 + fa_fx_dis_b.x;\n        alpha *= _2283;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2307 = scene_rgb(param_6, xform);\n        rgb = mix(rgb, _2307, float3(((1.0 - smoothstep(_2287, _2287 + 0.0199999995529651641845703125, n)) * _2283) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2346 = ((dot(_2142 - float2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2357 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2363 = smoothstep(_2357, _2357 + 0.0199999995529651641845703125, _2346);\n        float _2367 = _2357 + fa_fx_burn_c.x;\n        alpha *= _2363;\n        float3 _2406 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2410 = scene_rgb(param_7, xform);\n        float3 _2413 = mix(_2406, _2410, float3((((1.0 - smoothstep(_2367, _2367 + fast::max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2346)) * _2363) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2413;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2418 = scene_rgb(param_8, xform);\n        rgb = mix(_2413, _2418, float3(((1.0 - smoothstep(_2367, _2367 + 0.0199999995529651641845703125, _2346)) * _2363) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2435 = cos(fa_fx_grad_b.w);\n        float _2438 = sin(fa_fx_grad_b.w);\n        float3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, float3(fast::clamp((dot(_2142 - float2(0.5), float2(_2435, _2438)) / ((abs(_2435) + abs(_2438)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        float3 _2466 = scene_rgb(param_9, xform);\n        rgb = mix(rgb, _2466, float3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2503 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2522 = scene_rgb(param_11, xform);\n        rgb = mix(rgb, ((_2522 * (0.25 + (1.10000002384185791015625 * dot(rgb, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2503))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), float3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2503), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2147;\n        float2 param_14 = _2152;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2581 = scene_rgb(param_19, xform);\n        rgb = mix(rgb, _2581, float3((_2233 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18, tex, smp))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2600 = scene_rgb(param_20, xform);\n        rgb = mix(rgb, _2600, float3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2633 = fast::max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2639 = 0.5 * _2633;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2657 = scene_rgb(param_21, xform);\n        rgb = mix(rgb, _2657, float3((1.0 - smoothstep(0.0, _2639, abs(((dot(_2142 - float2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2633, 1.0 + _2639, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2668 = color.w * fade;\n    float4 acc = float4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2687 = int(fa_fx_shad_b.w + 0.5);\n        float2 _2691 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2691;\n        float2 param_23 = _2147;\n        float2 param_24 = _2152;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24, tex, smp);\n        for (int i = 0; i < _2687; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            float2 param_27 = _2691 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2147;\n            float2 param_29 = _2152;\n            s += fa_fx_a(param_27, param_28, param_29, tex, smp);\n        }\n        float _2743 = ((s / (2.0 + float(_2687))) * fa_fx_shad_a.w) * _2668;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2747 = scene_rgb(param_30, xform);\n        acc = float4(_2747 * _2743, _2743);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2147;\n        float2 param_33 = _2152;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2783 = fast::clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36, tex, smp) * fa_fx_glow_a.w, 0.0, 1.0) * _2668;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2787 = scene_rgb(param_37, xform);\n        acc = float4(_2787 * _2783, _2783) + (acc * (1.0 - _2783));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2147;\n        float2 param_40 = _2152;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2832 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44, tex, smp) * (1.0 - _2233)) * fa_fx_outl_a.w) * _2668;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2836 = scene_rgb(param_45, xform);\n        acc = float4(_2836 * _2832, _2832) + (acc * (1.0 - _2832));\n    }\n    float4 _2857 = acc;\n    float4 _2861 = float4(rgb * alpha, alpha) + (_2857 * (1.0 - alpha));\n    acc = _2861;\n    float3 _2865;\n    if (_2861.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2865 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _2865 = rgb;\n    }\n    return float4(_2865, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _750 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    bool _3783 = in.fa_fx_v > 0.5;\n    int fa_fx_mask;\n    float fa_fx_grain;\n    float fa_fx_time;\n    float2 fa_fx_upp;\n    float2 fa_fx_cell;\n    float2 fa_fx_p;\n    float2 fa_fx_lo;\n    float2 fa_fx_hi;\n    float4 fa_fx_outl_a;\n    float4 fa_fx_outl_b;\n    float4 fa_fx_inner_a;\n    float4 fa_fx_inner_b;\n    float4 fa_fx_flash_a;\n    float4 fa_fx_shine_a;\n    float4 fa_fx_shine_b;\n    float4 fa_fx_glow_a;\n    float4 fa_fx_glow_b;\n    float4 fa_fx_dis_a;\n    float4 fa_fx_dis_b;\n    float4 fa_fx_burn_a;\n    float4 fa_fx_burn_b;\n    float4 fa_fx_burn_c;\n    float4 fa_fx_shad_a;\n    float4 fa_fx_shad_b;\n    float4 fa_fx_glitch;\n    float4 fa_fx_split;\n    float4 fa_fx_wave;\n    float4 fa_fx_wob;\n    float4 fa_fx_pix;\n    float4 fa_fx_hue;\n    float4 fa_fx_pal_h;\n    int fa_fx_pal_t;\n    float4 fa_fx_holo_a;\n    float4 fa_fx_holo_b;\n    float4 fa_fx_grad_a;\n    float4 fa_fx_grad_b;\n    float4 fa_fx_wind;\n    if (_3783)\n    {\n        fa_fx_begin(in.uv, in.world_xy, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_grain, fa_fx_time, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind);\n    }\n    else\n    {\n        fa_fx_p = in.uv;\n    }\n    float mode = in.params.x;\n    bool _3795 = in.params.x > 31.5;\n    if (_3795)\n    {\n        mode -= 32.0;\n    }\n    float _3803 = mode;\n    bool _3805 = _3803 > 15.5;\n    if (_3805)\n    {\n        mode -= 16.0;\n    }\n    float _3813 = mode;\n    bool _3815 = _3813 > 7.5;\n    if (_3815)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        out.frag_color = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t) * in.color;\n        if (_3805)\n        {\n            float4 param = out.frag_color;\n            float param_1 = 5.0;\n            out.frag_color = float4(lit_color(param, param_1, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_3805)\n            {\n                float4 param_2 = out.frag_color;\n                float param_3 = 5.0;\n                out.frag_color = float4(lit_color(param_2, param_3, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float4 _3873 = fa_fx_color(tex, smp, in.xform, in.uv, fa_fx_tex, fa_fx_smp, in.fa_fx_v, fa_fx_mask, fa_fx_upp, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_split, fa_fx_hue, fa_fx_pal_h, fa_fx_pal_t);\n                float4 _3875 = _3873 * in.color;\n                float4 param_4 = _3875;\n                float param_5 = mode;\n                float _3882 = _3875.w;\n                out.frag_color = float4(lit_color(param_4, param_5, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _3882);\n                if (_750.fx_rim.w > 0.5)\n                {\n                    float param_6 = _3882;\n                    float param_7 = mode;\n                    float4 _3898 = out.frag_color;\n                    float3 _3900 = _3898.xyz + rim_color(param_6, param_7, shadow_tex, shadow_smp, tex, smp, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _3900.x;\n                    out.frag_color.y = _3900.y;\n                    out.frag_color.z = _3900.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _3930 = length(in.uv);\n                    float _3933 = fwidth(_3930);\n                    float _3934 = fast::max(_3933, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _3930) / _3934) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _3930) / _3934) + 0.5, 0.0, 1.0) * fast::clamp(((_3930 - in.params.y) / _3934) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3974 = fast::clamp(1.0 - _3930, 0.0, 1.0);\n                            cov = (_3974 * _3974) * (3.0 - (2.0 * _3974));\n                        }\n                    }\n                    float3 _3983;\n                    if (_3805)\n                    {\n                        float4 param_8 = in.color;\n                        float param_9 = 5.0;\n                        _3983 = lit_color(param_8, param_9, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _750, in.world_xy, fa_fx_p, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3983 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3983, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_750.fx_emit.w > 0.5)\n    {\n        float3 e = _750.fx_emit.xyz;\n        if (_750.fx_emit.w > 1.5)\n        {\n            float3 param_10 = fx_emissive_tex.sample(smp, ((fa_fx_p * _750.fx_emit_uv.xy) + _750.fx_emit_uv.zw)).xyz;\n            float param_11 = _750.fx_emit.w - 2.0;\n            float3 _4038 = fa_tex_fix(param_10, param_11);\n            e *= _4038;\n        }\n        float4 _4042 = out.frag_color;\n        float3 _4044 = _4042.xyz + e;\n        out.frag_color.x = _4044.x;\n        out.frag_color.y = _4044.y;\n        out.frag_color.z = _4044.z;\n    }\n    float param_12 = mode;\n    QuadInput _4054 = fa_quad_input(param_12, gl_FragCoord, _750, in.uv, in.color, in.world_xy, in.shape_half);\n    float4 _4384 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput{ fa_fx_p, _4054.color, _4054.world_pos, _4054.screen_uv, _4054.time, _4054.mode, _4054.custom, _4054.life };\n    QuadSurface param_14 = QuadSurface{ _4384 };\n    fragment0(param_13, param_14, points, in.fa_inst_index_v);\n    _4384 = param_14.color;\n    out.frag_color = param_14.color;\n    if (_3783)\n    {\n        float4 param_15 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_15, tex, smp, in.xform, in.color, fa_fx_mask, fa_fx_grain, fa_fx_time, fa_fx_upp, fa_fx_cell, fa_fx_p, fa_fx_lo, fa_fx_hi, fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b, fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b, fa_fx_split, fa_fx_holo_a, fa_fx_holo_b, fa_fx_grad_a, fa_fx_grad_b);\n    }\n    if (_3795)\n    {\n        float4 _4079 = out.frag_color;\n        float3 param_16 = in.color2.xyz;\n        float3 _4084 = scene_rgb(param_16, in.xform);\n        float3 _4088 = mix(_4079.xyz, _4084, float3(in.color2.w));\n        out.frag_color.x = _4088.x;\n        out.frag_color.y = _4088.y;\n        out.frag_color.z = _4088.z;\n    }\n    if (_3815)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _4111 = _750.fog_col.w > 0.0;\n    bool _4119;\n    if (!_4111)\n    {\n        _4119 = _750.fog_b.y > 0.0;\n    }\n    else\n    {\n        _4119 = _4111;\n    }\n    if (_4119)\n    {\n        float3 _4133 = float3(in.world_xy, in.world_z) - _750.fog_eye.xyz;\n        float _4139 = dot(_4133, _750.fog_c.xyz);\n        bool _4143 = _750.fog_c.w > 0.5;\n        float _4144;\n        if (_4143)\n        {\n            _4144 = _4139;\n        }\n        else\n        {\n            _4144 = length(_4133);\n        }\n        float _4156 = _4144 - _750.fog_b.x;\n        if (_4156 > 0.0)\n        {\n            float _4165 = _750.fog_col.w * _4156;\n            float tau = _4165 * _4165;\n            if (_750.fog_b.y > 0.0)\n            {\n                float _4181;\n                if (_4143)\n                {\n                    _4181 = in.world_xy.y - (_750.fog_c.y * _4139);\n                }\n                else\n                {\n                    _4181 = _750.fog_eye.y;\n                }\n                float _4202 = mix(_4181, in.world_xy.y, fast::clamp(_750.fog_b.x / _4144, 0.0, 1.0));\n                float _4206 = in.world_xy.y - _4202;\n                float _4211 = _4202 - _750.fog_b.z;\n                float _4216 = in.world_xy.y - _750.fog_b.z;\n                bool _4219 = _4211 <= 0.0;\n                bool _4220 = !_4219;\n                bool _4226;\n                if (_4220)\n                {\n                    _4226 = _750.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4226 = _4219;\n                }\n                float _4227;\n                if (_4226)\n                {\n                    _4227 = _750.fog_b.y;\n                }\n                else\n                {\n                    _4227 = _750.fog_b.y * exp(-fast::min(_750.fog_b.w * _4211, 80.0));\n                }\n                bool _4254;\n                if (_4220)\n                {\n                    _4254 = _750.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4254 = _4219;\n                }\n                float _4255;\n                if (_4254)\n                {\n                    _4255 = _750.fog_b.y * _4211;\n                }\n                else\n                {\n                    _4255 = (_750.fog_b.y * (1.0 - exp(-fast::min(_750.fog_b.w * _4211, 80.0)))) / _750.fog_b.w;\n                }\n                bool _4280 = _4216 <= 0.0;\n                bool _4287;\n                if (!_4280)\n                {\n                    _4287 = _750.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4287 = _4280;\n                }\n                float _4288;\n                if (_4287)\n                {\n                    _4288 = _750.fog_b.y * _4216;\n                }\n                else\n                {\n                    _4288 = (_750.fog_b.y * (1.0 - exp(-fast::min(_750.fog_b.w * _4216, 80.0)))) / _750.fog_b.w;\n                }\n                float _4315;\n                if (abs(_4206) < 0.001000000047497451305389404296875)\n                {\n                    _4315 = _4227;\n                }\n                else\n                {\n                    _4315 = (_4288 - _4255) / _4206;\n                }\n                tau += (_4156 * fast::max(_4315, 0.0));\n            }\n            float4 _4338 = out.frag_color;\n            float3 _4346 = mix(_4338.xyz, _750.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _4346.x;\n            out.frag_color.y = _4346.y;\n            out.frag_color.z = _4346.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_122",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n    int fa_inst_index_v [[user(locn9)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, const device fa_points_buf& points, thread int& fa_inst_index_v)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _242 = tex.sample(smp, in.uv);\n    float3 param = _242.xyz;\n    float param_1 = in.xform.y;\n    float3 _253 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_253, _242.w) * in.color;\n    float param_2 = 0.0;\n    float4 _314 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _314 };\n    fragment0(param_3, param_4, points, in.fa_inst_index_v);\n    _314 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "inst_name": "_122",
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
