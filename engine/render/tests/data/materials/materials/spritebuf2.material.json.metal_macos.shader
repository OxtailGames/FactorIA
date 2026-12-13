{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    int fa_inst_index_v [[user(locn9)]];\n    float fa_fx_v [[user(locn10), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _691 = tex.sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _735, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1966 = (world_xy * _735.gi_xf.xy) + _735.gi_xf.zw;\n    float4 _1973 = fx_gi_tex.sample(light_smp, _1966, level(0.0));\n    float _1976 = _1966.x;\n    bool _1977 = _1976 >= 0.0;\n    bool _1983;\n    if (_1977)\n    {\n        _1983 = _1966.y >= 0.0;\n    }\n    else\n    {\n        _1983 = _1977;\n    }\n    bool _1989;\n    if (_1983)\n    {\n        _1989 = _1976 <= 1.0;\n    }\n    else\n    {\n        _1989 = _1983;\n    }\n    bool _1995;\n    if (_1989)\n    {\n        _1995 = _1966.y <= 1.0;\n    }\n    else\n    {\n        _1995 = _1989;\n    }\n    bool _2002;\n    if (_1995)\n    {\n        _2002 = _1973.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2002 = _1995;\n    }\n    float3 _2003;\n    if (_2002)\n    {\n        _2003 = (_1973.xyz / float3(_1973.w)) * _735.gi_p.x;\n    }\n    else\n    {\n        _2003 = float3(0.0);\n    }\n    return _2003;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _182 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = precise::atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = fast::min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = precise::atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = fast::min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    float2 c = float2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = fast::clamp(_576, float2(0.001953125), float2(0.998046875));\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _735, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_735.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _735.light_cookie[i];\n    float4 param_1 = _735.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1940 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1940.xy, level(0.0));\n    return cookie_value(param_3) * _1940.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2025 = _735.lit.y > 0.5;\n    if (_2025)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _735.normal_uv.xy) + _735.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2049 = fa_tex_fix(param, param_1);\n        float3 _2052 = (_2049 * 2.0) - float3(1.0);\n        float _2059 = cos(params.y);\n        float _2061 = sin(params.y);\n        n = fast::normalize(float3((float2(_2059, _2061) * _2052.x) + ((float2(-_2061, _2059) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2052.y), fast::max(_2052.z, 0.0500000007450580596923828125)));\n    }\n    bool _2094 = !_2025;\n    bool _2100;\n    if (_2094)\n    {\n        _2100 = _735.lit.z > 0.5;\n    }\n    else\n    {\n        _2100 = _2094;\n    }\n    float3 _2103;\n    if (_2100)\n    {\n        _2103 = _735.flat_ambient.xyz;\n    }\n    else\n    {\n        _2103 = _735.ambient.xyz;\n    }\n    float3 total = _2103;\n    if (_735.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_735, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2128;\n    if (_2100)\n    {\n        _2128 = _735.lit.z < 1.5;\n    }\n    else\n    {\n        _2128 = _2100;\n    }\n    if (_2128)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _735.light_map.xy), level(0.0)).xyz * _735.light_map.z);\n    }\n    float3 l;\n    float _2254;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2165;\n        if (!_2100)\n        {\n            _2165 = float(i) >= _735.lit.x;\n        }\n        else\n        {\n            _2165 = _2100;\n        }\n        if (_2165)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            l = _735.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2191 = _735.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2191) / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            float3 _2210 = float3(_2191, _735.light_pos[i].z);\n            l = _2210 / float3(fast::max(length(_2210), 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _735.light_shadow_v[i].x;\n                float param_3 = _735.light_shadow_v[i].y;\n                float2 param_4 = -_2191;\n                float param_5 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2191;\n            att *= cookie_att(param_6, param_7, _735, fx_cookie_tex, light_smp);\n        }\n        if (_2025)\n        {\n            _2254 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2254 = 1.0;\n        }\n        total += (_735.light_color[i].xyz * (att * _2254));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2504 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2508 = uv * _2504;\n    float _2514 = _2504.x;\n    float _2516 = _2504.y;\n    float _2518 = fast::clamp(shape_rs.x, 0.0, fast::min(_2514, _2516));\n    float2 _2529 = (abs(_2508) - _2504) + float2(_2518);\n    float d = (length(fast::max(_2529, float2(0.0))) + fast::min(fast::max(_2529.x, _2529.y), 0.0)) - _2518;\n    float ax = params.y;\n    bool _2550 = params.y > 15.0;\n    if (_2550)\n    {\n        ax -= 20.0;\n    }\n    float _2561;\n    if (ax <= (-1.5))\n    {\n        _2561 = (-2.0) - ax;\n    }\n    else\n    {\n        _2561 = 0.0;\n    }\n    if (_2561 > 0.0)\n    {\n        float _2575 = _2561 * 0.5;\n        d = abs(d + _2575) - _2575;\n    }\n    float _2583 = fwidth(d);\n    float _2584 = fast::max(_2583, 9.9999997473787516355514526367188e-05);\n    float _2594 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2584)), 0.0, 1.0);\n    float _2599;\n    if (shape_rs.y > _2584)\n    {\n        _2599 = (_2594 * _2594) * (3.0 - (2.0 * _2594));\n    }\n    else\n    {\n        _2599 = _2594;\n    }\n    float4 c = color;\n    bool _2619 = (_2561 <= 0.0) && (ax > (-0.5));\n    if (_2619)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2634 = cos(ax);\n            float _2636 = sin(ax);\n            g = ((dot(_2508, float2(_2634, _2636)) / fast::max((abs(_2634) * _2514) + (abs(_2636) * _2516), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2550)\n        {\n            float4 _2679 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2679;\n            float3 param = _2679.xyz;\n            float param_1 = xform.y;\n            float3 _2686 = fa_tex_fix(param, param_1);\n            float4 _3533 = c;\n            _3533.x = _2686.x;\n            _3533.y = _2686.y;\n            _3533.z = _2686.z;\n            c = _3533;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2698 = scene_rgb(param_2, xform);\n            float4 _2723 = mix(float4(color.xyz * color.w, color.w), float4(_2698 * color2.w, color2.w), float4(g));\n            float _2725 = _2723.w;\n            float3 _2727;\n            if (_2725 > 9.9999997473787516355514526367188e-06)\n            {\n                _2727 = _2723.xyz / float3(_2725);\n            }\n            else\n            {\n                _2727 = color.xyz;\n            }\n            c = float4(_2727, _2725);\n        }\n    }\n    float4 _3542 = c;\n    _3542.w = _3542.w * _2599;\n    c = _3542;\n    if (_2619 || (shape_rs.y > 0.0))\n    {\n        float _2768 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2777 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2777 + float3(_2768 * 0.0039215688593685626983642578125);\n            float3 _2783 = fa_srgb_to_linear(param_4);\n            float4 _3545 = c;\n            _3545.x = _2783.x;\n            _3545.y = _2783.y;\n            _3545.z = _2783.z;\n            c = _3545;\n        }\n        else\n        {\n            float4 _2793 = c;\n            float3 _2796 = _2793.xyz + float3(_2768 * 0.0039215688593685626983642578125);\n            float4 _3552 = _2793;\n            _3552.x = _2796.x;\n            _3552.y = _2796.y;\n            _3552.z = _2796.z;\n            c = _3552;\n        }\n        float4 _3557 = c;\n        _3557.w = fast::clamp(_3557.w + ((_2768 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3557.w)), 0.0, 1.0);\n        c = _3557;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2291 = float2(_735.fx_rim_uv.x, 0.0);\n    float4 _2293 = tex.sample(smp, (uv - _2291));\n    float _2294 = _2293.w;\n    float4 _2304 = tex.sample(smp, (uv + _2291));\n    float _2305 = _2304.w;\n    float2 _2313 = float2(0.0, _735.fx_rim_uv.y);\n    float4 _2315 = tex.sample(smp, (uv - _2313));\n    float _2316 = _2315.w;\n    float4 _2326 = tex.sample(smp, (uv + _2313));\n    float _2327 = _2326.w;\n    float _2342 = _2294 - _2305;\n    float _2345 = _2327 - _2316;\n    float _2355 = cos(params.y);\n    float _2357 = sin(params.y);\n    float2 _2383 = ((float2(_2355, _2357) * _2342) + ((float2(-_2357, _2355) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2345)) / float2(fast::max(length(float2(_2342, _2345)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            to_l = _735.light_pos[i].xy / float2(fast::max(length(_735.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2429 = _735.light_pos[i].xy - world_xy;\n            float _2432 = length(_2429);\n            att = powr(fast::clamp(1.0 - (_2432 / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            to_l = _2429 / float2(fast::max(_2432, 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _735.light_shadow_v[i].x;\n                float param_1 = _735.light_shadow_v[i].y;\n                float2 param_2 = -_2429;\n                float param_3 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2429;\n            att *= cookie_att(param_4, param_5, _735, fx_cookie_tex, light_smp);\n        }\n        sum += (_735.light_color[i].xyz * (att * fast::max(dot(_2383, to_l), 0.0)));\n    }\n    return (sum * _735.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2294, _2305), fast::min(_2316, _2327))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _735)\n{\n    float2 _741 = gl_FragCoord.xy * _735.fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, mix(_745, 1.0 - _745, _735.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _735), _735.fa_time.x, base_mode, float4(0.0), _795 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, const device fa_points_buf& points, thread int& fa_inst_index_v)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _855 = p.x >= lo.x;\n    bool _863;\n    if (_855)\n    {\n        _863 = p.y >= lo.y;\n    }\n    else\n    {\n        _863 = _855;\n    }\n    bool _871;\n    if (_863)\n    {\n        _871 = p.x <= hi.x;\n    }\n    else\n    {\n        _871 = _863;\n    }\n    bool _879;\n    if (_871)\n    {\n        _879 = p.y <= hi.y;\n    }\n    else\n    {\n        _879 = _871;\n    }\n    return _879 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1055 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1065 = _1055 + float3(dot(_1055, _1055.yzx + float3(33.3300018310546875)));\n    return fract((_1065.x + _1065.y) * _1065.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1079 = floor(p);\n    float2 _1082 = fract(p);\n    float2 _1090 = (_1082 * _1082) * (float2(3.0) - (_1082 * 2.0));\n    float2 param = _1079;\n    float2 param_1 = _1079 + float2(1.0, 0.0);\n    float _1101 = _1090.x;\n    float2 param_2 = _1079 + float2(0.0, 1.0);\n    float2 param_3 = _1079 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1101), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1101), _1090.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _888 = float((i % 3) - 1);\n    float2 d = float2(_888, float((i / 3) - 1));\n    bool _896 = _888 != 0.0;\n    bool _902;\n    if (_896)\n    {\n        _902 = d.y != 0.0;\n    }\n    else\n    {\n        _902 = _896;\n    }\n    if (_902 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _965;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _931 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _931;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _931) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _963 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _965 = fast::min(m, _963);\n            }\n            else\n            {\n                _965 = fast::max(m, _963);\n            }\n            m = _965;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _998 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1004 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _998) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1004 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1149 = int(fa_fx_v + 0.5);\n    int t = _1149;\n    int param = _1149;\n    float4 _1153 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1158 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1163 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1170 = int(_1153.x + 0.5);\n    float2 _1173 = _1163.xy;\n    float2 cell = float2(0.0);\n    float2 _1178 = _1158.xy;\n    float2 lo = _1178;\n    float2 _1181 = _1158.zw;\n    float2 hi = _1181;\n    if (_1153.y > 0.5)\n    {\n        float2 _1196 = floor(((uv - _1178) / _1181) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1196;\n        float2 _1203 = _1178 + (_1196 * _1181);\n        lo = _1203;\n        hi = _1203 + _1163.zw;\n    }\n    float2 _1218 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1223 = _1173 * 0.00999999977648258209228515625;\n    float2 _1224 = lo - _1223;\n    float2 _1229 = hi + _1223;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1250 = (_1170 & 1) != 0;\n    if (_1250)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1264 = (_1170 & 2) != 0;\n    if (_1264)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1278 = (_1170 & 4) != 0;\n    if (_1278)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1289 = (_1170 & 8) != 0;\n    if (_1289)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1303 = (_1170 & 16) != 0;\n    if (_1303)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1318 = (_1170 & 32) != 0;\n    if (_1318)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1333 = (_1170 & 64) != 0;\n    if (_1333)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1352 = (_1170 & 128) != 0;\n    if (_1352)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1369 = uv.x >= _1224.x;\n    bool _1377;\n    if (_1369)\n    {\n        _1377 = uv.y >= _1224.y;\n    }\n    else\n    {\n        _1377 = _1369;\n    }\n    bool _1385;\n    if (_1377)\n    {\n        _1385 = uv.x <= _1229.x;\n    }\n    else\n    {\n        _1385 = _1377;\n    }\n    bool _1393;\n    if (_1385)\n    {\n        _1393 = uv.y <= _1229.y;\n    }\n    else\n    {\n        _1393 = _1385;\n    }\n    float _1396;\n    if (_1393)\n    {\n        _1396 = c.w;\n    }\n    else\n    {\n        _1396 = 0.0;\n    }\n    float alpha = _1396;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1224;\n    float2 param_21 = _1229;\n    float _1413 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1170 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1173) / float2(fast::max(_1153.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1318)\n    {\n        float _1455 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1462 = smoothstep(_1455, _1455 + 0.0199999995529651641845703125, n);\n        float _1466 = _1455 + dis_b.x;\n        alpha *= _1462;\n        float3 param_23 = dis_a.xyz;\n        float3 _1486 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1486, float3(((1.0 - smoothstep(_1466, _1466 + 0.0199999995529651641845703125, n)) * _1462) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1333)\n    {\n        float _1525 = ((dot(_1218 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1536 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1542 = smoothstep(_1536, _1536 + 0.0199999995529651641845703125, _1525);\n        float _1546 = _1536 + burn_c.x;\n        alpha *= _1542;\n        float3 _1586 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1590 = scene_rgb(param_24, xform);\n        float3 _1593 = mix(_1586, _1590, float3((((1.0 - smoothstep(_1546, _1546 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1525)) * _1542) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1593;\n        float3 param_25 = burn_a.xyz;\n        float3 _1598 = scene_rgb(param_25, xform);\n        rgb = mix(_1593, _1598, float3(((1.0 - smoothstep(_1546, _1546 + 0.0199999995529651641845703125, _1525)) * _1542) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1264)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1224;\n        float2 param_28 = _1229;\n        float2 param_29 = _1173;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1631 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1631, float3((_1413 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1278)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1650 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1650, float3(flash_a.w));\n    }\n    if (_1289)\n    {\n        float _1683 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1689 = 0.5 * _1683;\n        float3 param_34 = shine_a.xyz;\n        float3 _1707 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1707, float3((1.0 - smoothstep(0.0, _1689, abs(((dot(_1218 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1683, 1.0 + _1689, shine_b.x)))) * shine_a.w));\n    }\n    float _1718 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1352)\n    {\n        float2 _1736 = uv - (shad_b.xy * _1173);\n        float2 param_35 = _1736;\n        float2 param_36 = _1224;\n        float2 param_37 = _1229;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1736 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1173);\n            float2 param_41 = _1224;\n            float2 param_42 = _1229;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1786 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1718;\n        float3 param_43 = shad_a.xyz;\n        float3 _1790 = scene_rgb(param_43, xform);\n        acc = float4(_1790 * _1786, _1786);\n    }\n    if (_1303)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1224;\n        float2 param_46 = _1229;\n        float2 param_47 = _1173;\n        float param_48 = glow_b.x;\n        float _1821 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1718;\n        float3 param_49 = glow_a.xyz;\n        float3 _1825 = scene_rgb(param_49, xform);\n        acc = float4(_1825 * _1821, _1821) + (acc * (1.0 - _1821));\n    }\n    if (_1250)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1224;\n        float2 param_52 = _1229;\n        float2 param_53 = _1173;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1865 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1413)) * outl_a.w) * _1718;\n        float3 param_56 = outl_a.xyz;\n        float3 _1869 = scene_rgb(param_56, xform);\n        acc = float4(_1869 * _1865, _1865) + (acc * (1.0 - _1865));\n    }\n    float4 _1890 = acc;\n    float4 _1894 = float4(rgb * alpha, alpha) + (_1890 * (1.0 - alpha));\n    acc = _1894;\n    float3 _1899;\n    if (_1894.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1899 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1899 = rgb;\n    }\n    return float4(_1899, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _735 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2823 = in.params.x > 31.5;\n    if (_2823)\n    {\n        mode -= 32.0;\n    }\n    float _2831 = mode;\n    bool _2833 = _2831 > 15.5;\n    if (_2833)\n    {\n        mode -= 16.0;\n    }\n    float _2841 = mode;\n    bool _2843 = _2841 > 7.5;\n    if (_2843)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2833)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2833)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2905 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2907 = _2905 * in.color;\n                float4 param_6 = _2907;\n                float param_7 = mode;\n                float _2914 = _2907.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2914);\n                if (_735.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2914;\n                    float param_9 = mode;\n                    float4 _2930 = out.frag_color;\n                    float3 _2932 = _2930.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2932.x;\n                    out.frag_color.y = _2932.y;\n                    out.frag_color.z = _2932.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2962 = length(in.uv);\n                    float _2965 = fwidth(_2962);\n                    float _2966 = fast::max(_2965, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2962) / _2966) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2962) / _2966) + 0.5, 0.0, 1.0) * fast::clamp(((_2962 - in.params.y) / _2966) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3006 = fast::clamp(1.0 - _2962, 0.0, 1.0);\n                            cov = (_3006 * _3006) * (3.0 - (2.0 * _3006));\n                        }\n                    }\n                    float3 _3015;\n                    if (_2833)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3015 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3015 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3015, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735.fx_emit.w > 0.5)\n    {\n        float3 e = _735.fx_emit.xyz;\n        if (_735.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _735.fx_emit_uv.xy) + _735.fx_emit_uv.zw)).xyz;\n            float param_13 = _735.fx_emit.w - 2.0;\n            float3 _3070 = fa_tex_fix(param_12, param_13);\n            e *= _3070;\n        }\n        float4 _3074 = out.frag_color;\n        float3 _3076 = _3074.xyz + e;\n        out.frag_color.x = _3076.x;\n        out.frag_color.y = _3076.y;\n        out.frag_color.z = _3076.z;\n    }\n    float param_14 = mode;\n    float4 _3413 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _735, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3413 };\n    fragment0(param_15, param_16, points, in.fa_inst_index_v);\n    _3413 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2823)\n    {\n        float4 _3109 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3114 = scene_rgb(param_18, in.xform);\n        float3 _3118 = mix(_3109.xyz, _3114, float3(in.color2.w));\n        out.frag_color.x = _3118.x;\n        out.frag_color.y = _3118.y;\n        out.frag_color.z = _3118.z;\n    }\n    if (_2843)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3141 = _735.fog_col.w > 0.0;\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _735.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    if (_3148)\n    {\n        float3 _3162 = float3(in.world_xy, in.world_z) - _735.fog_eye.xyz;\n        float _3168 = dot(_3162, _735.fog_c.xyz);\n        bool _3172 = _735.fog_c.w > 0.5;\n        float _3173;\n        if (_3172)\n        {\n            _3173 = _3168;\n        }\n        else\n        {\n            _3173 = length(_3162);\n        }\n        float _3185 = _3173 - _735.fog_b.x;\n        if (_3185 > 0.0)\n        {\n            float _3194 = _735.fog_col.w * _3185;\n            float tau = _3194 * _3194;\n            if (_735.fog_b.y > 0.0)\n            {\n                float _3210;\n                if (_3172)\n                {\n                    _3210 = in.world_xy.y - (_735.fog_c.y * _3168);\n                }\n                else\n                {\n                    _3210 = _735.fog_eye.y;\n                }\n                float _3231 = mix(_3210, in.world_xy.y, fast::clamp(_735.fog_b.x / _3173, 0.0, 1.0));\n                float _3235 = in.world_xy.y - _3231;\n                float _3240 = _3231 - _735.fog_b.z;\n                float _3245 = in.world_xy.y - _735.fog_b.z;\n                bool _3248 = _3240 <= 0.0;\n                bool _3249 = !_3248;\n                bool _3255;\n                if (_3249)\n                {\n                    _3255 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3255 = _3248;\n                }\n                float _3256;\n                if (_3255)\n                {\n                    _3256 = _735.fog_b.y;\n                }\n                else\n                {\n                    _3256 = _735.fog_b.y * exp(-fast::min(_735.fog_b.w * _3240, 80.0));\n                }\n                bool _3283;\n                if (_3249)\n                {\n                    _3283 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3283 = _3248;\n                }\n                float _3284;\n                if (_3283)\n                {\n                    _3284 = _735.fog_b.y * _3240;\n                }\n                else\n                {\n                    _3284 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3240, 80.0)))) / _735.fog_b.w;\n                }\n                bool _3309 = _3245 <= 0.0;\n                bool _3316;\n                if (!_3309)\n                {\n                    _3316 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3316 = _3309;\n                }\n                float _3317;\n                if (_3316)\n                {\n                    _3317 = _735.fog_b.y * _3245;\n                }\n                else\n                {\n                    _3317 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3245, 80.0)))) / _735.fog_b.w;\n                }\n                float _3344;\n                if (abs(_3235) < 0.001000000047497451305389404296875)\n                {\n                    _3344 = _3256;\n                }\n                else\n                {\n                    _3344 = (_3317 - _3284) / _3235;\n                }\n                tau += (_3185 * fast::max(_3344, 0.0));\n            }\n            float4 _3367 = out.frag_color;\n            float3 _3375 = mix(_3367.xyz, _735.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3375.x;\n            out.frag_color.y = _3375.y;\n            out.frag_color.z = _3375.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_735",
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
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11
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
