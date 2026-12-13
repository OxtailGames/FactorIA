{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _174 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _174;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float4 tint;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _694 = tex.sample(smp, p);\n    float3 param = _694.xyz;\n    float param_1 = xform.y;\n    float3 _704 = fa_tex_fix(param, param_1);\n    return float4(_704, _694.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _743, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1975 = (world_xy * _743.gi_xf.xy) + _743.gi_xf.zw;\n    float4 _1982 = fx_gi_tex.sample(light_smp, _1975, level(0.0));\n    float _1985 = _1975.x;\n    bool _1986 = _1985 >= 0.0;\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1975.y >= 0.0;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1998;\n    if (_1992)\n    {\n        _1998 = _1985 <= 1.0;\n    }\n    else\n    {\n        _1998 = _1992;\n    }\n    bool _2004;\n    if (_1998)\n    {\n        _2004 = _1975.y <= 1.0;\n    }\n    else\n    {\n        _2004 = _1998;\n    }\n    bool _2011;\n    if (_2004)\n    {\n        _2011 = _1982.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2011 = _2004;\n    }\n    float3 _2012;\n    if (_2011)\n    {\n        _2012 = (_1982.xyz / float3(_1982.w)) * _743.gi_p.x;\n    }\n    else\n    {\n        _2012 = float3(0.0);\n    }\n    return _2012;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _185 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_185.x * 255.0) + 0.5) * 256.0) + floor((_185.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0 * floor(_287 * 0.0009765625));\n    float _300 = _297 + 1.0;\n    float i1 = _300;\n    if (_300 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _287);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _337 = length(d);\n    float result = 1.0;\n    if (_337 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _348 = precise::atan2(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0)\n        {\n            _351 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875;\n        float _370 = fast::min((size * 10.0) / _337, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0 * floor(_396 * 0.0009765625));\n            float _410 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _442 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _337)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _466 = 1.0 - (0.800000011920928955078125 * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _222 = precise::atan2(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0)\n    {\n        _225 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875;\n    float _242 = fast::min(floor(_237), 1023.0);\n    float _249 = _242 + 1.0;\n    float i1 = _249;\n    if (_249 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _209) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _209) + 0.5, 0.0, 1.0), _237 - _242);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _547 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5;\n    float2 c = float2(_551, 0.5 - _547.y);\n    bool _559 = _551 >= 0.0;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    float2 _579 = c;\n    float2 _584 = fast::clamp(_579, float2(0.001953125), float2(0.998046875));\n    c = _584;\n    return float3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _743, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_743.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _743.light_cookie[i];\n    float4 param_1 = _743.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1949 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1949.xy, level(0.0));\n    return cookie_value(param_3) * _1949.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _743, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2034 = _743.lit.y > 0.5;\n    if (_2034)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _743.normal_uv.xy) + _743.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2058 = fa_tex_fix(param, param_1);\n        float3 _2061 = (_2058 * 2.0) - float3(1.0);\n        float _2068 = cos(params.y);\n        float _2070 = sin(params.y);\n        n = fast::normalize(float3((float2(_2068, _2070) * _2061.x) + ((float2(-_2070, _2068) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2061.y), fast::max(_2061.z, 0.0500000007450580596923828125)));\n    }\n    bool _2103 = !_2034;\n    bool _2109;\n    if (_2103)\n    {\n        _2109 = _743.lit.z > 0.5;\n    }\n    else\n    {\n        _2109 = _2103;\n    }\n    float3 _2112;\n    if (_2109)\n    {\n        _2112 = _743.flat_ambient.xyz;\n    }\n    else\n    {\n        _2112 = _743.ambient.xyz;\n    }\n    float3 total = _2112;\n    if (_743.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_743, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2137;\n    if (_2109)\n    {\n        _2137 = _743.lit.z < 1.5;\n    }\n    else\n    {\n        _2137 = _2109;\n    }\n    if (_2137)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _743.light_map.xy), level(0.0)).xyz * _743.light_map.z);\n    }\n    float3 l;\n    float _2263;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2174;\n        if (!_2109)\n        {\n            _2174 = float(i) >= _743.lit.x;\n        }\n        else\n        {\n            _2174 = _2109;\n        }\n        if (_2174)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_743.light_pos[i].w < 0.0)\n        {\n            l = _743.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2200 = _743.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2200) / fast::max(_743.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _743.light_color[i].w);\n            float3 _2219 = float3(_2200, _743.light_pos[i].z);\n            l = _2219 / float3(fast::max(length(_2219), 9.9999997473787516355514526367188e-05));\n            if (_743.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _743.light_shadow_v[i].x;\n                float param_3 = _743.light_shadow_v[i].y;\n                float2 param_4 = -_2200;\n                float param_5 = _743.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2200;\n            att *= cookie_att(param_6, param_7, _743, fx_cookie_tex, light_smp);\n        }\n        if (_2034)\n        {\n            _2263 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2263 = 1.0;\n        }\n        total += (_743.light_color[i].xyz * (att * _2263));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2513 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2517 = uv * _2513;\n    float _2523 = _2513.x;\n    float _2525 = _2513.y;\n    float _2527 = fast::clamp(shape_rs.x, 0.0, fast::min(_2523, _2525));\n    float2 _2538 = (abs(_2517) - _2513) + float2(_2527);\n    float d = (length(fast::max(_2538, float2(0.0))) + fast::min(fast::max(_2538.x, _2538.y), 0.0)) - _2527;\n    float ax = params.y;\n    bool _2559 = params.y > 15.0;\n    if (_2559)\n    {\n        ax -= 20.0;\n    }\n    float _2570;\n    if (ax <= (-1.5))\n    {\n        _2570 = (-2.0) - ax;\n    }\n    else\n    {\n        _2570 = 0.0;\n    }\n    if (_2570 > 0.0)\n    {\n        float _2584 = _2570 * 0.5;\n        d = abs(d + _2584) - _2584;\n    }\n    float _2592 = fwidth(d);\n    float _2593 = fast::max(_2592, 9.9999997473787516355514526367188e-05);\n    float _2603 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2593)), 0.0, 1.0);\n    float _2608;\n    if (shape_rs.y > _2593)\n    {\n        _2608 = (_2603 * _2603) * (3.0 - (2.0 * _2603));\n    }\n    else\n    {\n        _2608 = _2603;\n    }\n    float4 c = color;\n    bool _2628 = (_2570 <= 0.0) && (ax > (-0.5));\n    if (_2628)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2643 = cos(ax);\n            float _2645 = sin(ax);\n            g = ((dot(_2517, float2(_2643, _2645)) / fast::max((abs(_2643) * _2523) + (abs(_2645) * _2525), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2559)\n        {\n            float4 _2688 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2688;\n            float3 param = _2688.xyz;\n            float param_1 = xform.y;\n            float3 _2695 = fa_tex_fix(param, param_1);\n            float4 _3537 = c;\n            _3537.x = _2695.x;\n            _3537.y = _2695.y;\n            _3537.z = _2695.z;\n            c = _3537;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2707 = scene_rgb(param_2, xform);\n            float4 _2732 = mix(float4(color.xyz * color.w, color.w), float4(_2707 * color2.w, color2.w), float4(g));\n            float _2734 = _2732.w;\n            float3 _2736;\n            if (_2734 > 9.9999997473787516355514526367188e-06)\n            {\n                _2736 = _2732.xyz / float3(_2734);\n            }\n            else\n            {\n                _2736 = color.xyz;\n            }\n            c = float4(_2736, _2734);\n        }\n    }\n    float4 _3546 = c;\n    _3546.w = _3546.w * _2608;\n    c = _3546;\n    if (_2628 || (shape_rs.y > 0.0))\n    {\n        float _2777 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2786 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2786 + float3(_2777 * 0.0039215688593685626983642578125);\n            float3 _2792 = fa_srgb_to_linear(param_4);\n            float4 _3549 = c;\n            _3549.x = _2792.x;\n            _3549.y = _2792.y;\n            _3549.z = _2792.z;\n            c = _3549;\n        }\n        else\n        {\n            float4 _2802 = c;\n            float3 _2805 = _2802.xyz + float3(_2777 * 0.0039215688593685626983642578125);\n            float4 _3556 = _2802;\n            _3556.x = _2805.x;\n            _3556.y = _2805.y;\n            _3556.z = _2805.z;\n            c = _3556;\n        }\n        float4 _3561 = c;\n        _3561.w = fast::clamp(_3561.w + ((_2777 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3561.w)), 0.0, 1.0);\n        c = _3561;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _743, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2300 = float2(_743.fx_rim_uv.x, 0.0);\n    float4 _2302 = tex.sample(smp, (uv - _2300));\n    float _2303 = _2302.w;\n    float4 _2313 = tex.sample(smp, (uv + _2300));\n    float _2314 = _2313.w;\n    float2 _2322 = float2(0.0, _743.fx_rim_uv.y);\n    float4 _2324 = tex.sample(smp, (uv - _2322));\n    float _2325 = _2324.w;\n    float4 _2335 = tex.sample(smp, (uv + _2322));\n    float _2336 = _2335.w;\n    float _2351 = _2303 - _2314;\n    float _2354 = _2336 - _2325;\n    float _2364 = cos(params.y);\n    float _2366 = sin(params.y);\n    float2 _2392 = ((float2(_2364, _2366) * _2351) + ((float2(-_2366, _2364) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2354)) / float2(fast::max(length(float2(_2351, _2354)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _743.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_743.light_pos[i].w < 0.0)\n        {\n            to_l = _743.light_pos[i].xy / float2(fast::max(length(_743.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2438 = _743.light_pos[i].xy - world_xy;\n            float _2441 = length(_2438);\n            att = powr(fast::clamp(1.0 - (_2441 / fast::max(_743.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _743.light_color[i].w);\n            to_l = _2438 / float2(fast::max(_2441, 9.9999997473787516355514526367188e-05));\n            if (_743.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _743.light_shadow_v[i].x;\n                float param_1 = _743.light_shadow_v[i].y;\n                float2 param_2 = -_2438;\n                float param_3 = _743.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2438;\n            att *= cookie_att(param_4, param_5, _743, fx_cookie_tex, light_smp);\n        }\n        sum += (_743.light_color[i].xyz * (att * fast::max(dot(_2392, to_l), 0.0)));\n    }\n    return (sum * _743.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2303, _2314), fast::min(_2325, _2336))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _743)\n{\n    float2 _749 = gl_FragCoord.xy * _743.fa_target.xy;\n    float _753 = _749.y;\n    return float2(_749.x, mix(_753, 1.0 - _753, _743.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _743, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _791 = base_mode < 0.5;\n    bool _802;\n    if (!_791)\n    {\n        _802 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _802 = _791;\n    }\n    float _803;\n    if (_802)\n    {\n        _803 = shape_half.x;\n    }\n    else\n    {\n        _803 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _743), _743.fa_time.x, base_mode, float4(0.0), _803 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_scene_rgb(thread const float3& c, thread float3& xform)\n{\n    float3 param = c;\n    float3 _726 = scene_rgb(param, xform);\n    return _726;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, thread float3& xform, constant fa_material& _817)\n{\n    float3 param = _817.tint.xyz;\n    float4 _824 = s.color;\n    float3 _826 = _824.xyz * fa_scene_rgb(param, xform);\n    s.color.x = _826.x;\n    s.color.y = _826.y;\n    s.color.z = _826.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _864 = p.x >= lo.x;\n    bool _872;\n    if (_864)\n    {\n        _872 = p.y >= lo.y;\n    }\n    else\n    {\n        _872 = _864;\n    }\n    bool _880;\n    if (_872)\n    {\n        _880 = p.x <= hi.x;\n    }\n    else\n    {\n        _880 = _872;\n    }\n    bool _888;\n    if (_880)\n    {\n        _888 = p.y <= hi.y;\n    }\n    else\n    {\n        _888 = _880;\n    }\n    return _888 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1064 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1074 = _1064 + float3(dot(_1064, _1064.yzx + float3(33.3300018310546875)));\n    return fract((_1074.x + _1074.y) * _1074.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1088 = floor(p);\n    float2 _1091 = fract(p);\n    float2 _1099 = (_1091 * _1091) * (float2(3.0) - (_1091 * 2.0));\n    float2 param = _1088;\n    float2 param_1 = _1088 + float2(1.0, 0.0);\n    float _1110 = _1099.x;\n    float2 param_2 = _1088 + float2(0.0, 1.0);\n    float2 param_3 = _1088 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1110), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1110), _1099.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _897 = float((i % 3) - 1);\n    float2 d = float2(_897, float((i / 3) - 1));\n    bool _905 = _897 != 0.0;\n    bool _911;\n    if (_905)\n    {\n        _911 = d.y != 0.0;\n    }\n    else\n    {\n        _911 = _905;\n    }\n    if (_911 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _974;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _940 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _940;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _940) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _972 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _974 = fast::min(m, _972);\n            }\n            else\n            {\n                _974 = fast::max(m, _972);\n            }\n            m = _974;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1007 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1013 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1007) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1013 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1158 = int(fa_fx_v + 0.5);\n    int t = _1158;\n    int param = _1158;\n    float4 _1162 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1167 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1172 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1179 = int(_1162.x + 0.5);\n    float2 _1182 = _1172.xy;\n    float2 cell = float2(0.0);\n    float2 _1187 = _1167.xy;\n    float2 lo = _1187;\n    float2 _1190 = _1167.zw;\n    float2 hi = _1190;\n    if (_1162.y > 0.5)\n    {\n        float2 _1205 = floor(((uv - _1187) / _1190) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1205;\n        float2 _1212 = _1187 + (_1205 * _1190);\n        lo = _1212;\n        hi = _1212 + _1172.zw;\n    }\n    float2 _1227 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1232 = _1182 * 0.00999999977648258209228515625;\n    float2 _1233 = lo - _1232;\n    float2 _1238 = hi + _1232;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1259 = (_1179 & 1) != 0;\n    if (_1259)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1273 = (_1179 & 2) != 0;\n    if (_1273)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1287 = (_1179 & 4) != 0;\n    if (_1287)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1298 = (_1179 & 8) != 0;\n    if (_1298)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1312 = (_1179 & 16) != 0;\n    if (_1312)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1327 = (_1179 & 32) != 0;\n    if (_1327)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1342 = (_1179 & 64) != 0;\n    if (_1342)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1361 = (_1179 & 128) != 0;\n    if (_1361)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1378 = uv.x >= _1233.x;\n    bool _1386;\n    if (_1378)\n    {\n        _1386 = uv.y >= _1233.y;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1394;\n    if (_1386)\n    {\n        _1394 = uv.x <= _1238.x;\n    }\n    else\n    {\n        _1394 = _1386;\n    }\n    bool _1402;\n    if (_1394)\n    {\n        _1402 = uv.y <= _1238.y;\n    }\n    else\n    {\n        _1402 = _1394;\n    }\n    float _1405;\n    if (_1402)\n    {\n        _1405 = c.w;\n    }\n    else\n    {\n        _1405 = 0.0;\n    }\n    float alpha = _1405;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1233;\n    float2 param_21 = _1238;\n    float _1422 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1179 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1182) / float2(fast::max(_1162.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1327)\n    {\n        float _1464 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1471 = smoothstep(_1464, _1464 + 0.0199999995529651641845703125, n);\n        float _1475 = _1464 + dis_b.x;\n        alpha *= _1471;\n        float3 param_23 = dis_a.xyz;\n        float3 _1495 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1495, float3(((1.0 - smoothstep(_1475, _1475 + 0.0199999995529651641845703125, n)) * _1471) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1342)\n    {\n        float _1534 = ((dot(_1227 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1545 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1551 = smoothstep(_1545, _1545 + 0.0199999995529651641845703125, _1534);\n        float _1555 = _1545 + burn_c.x;\n        alpha *= _1551;\n        float3 _1595 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1599 = scene_rgb(param_24, xform);\n        float3 _1602 = mix(_1595, _1599, float3((((1.0 - smoothstep(_1555, _1555 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1534)) * _1551) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1602;\n        float3 param_25 = burn_a.xyz;\n        float3 _1607 = scene_rgb(param_25, xform);\n        rgb = mix(_1602, _1607, float3(((1.0 - smoothstep(_1555, _1555 + 0.0199999995529651641845703125, _1534)) * _1551) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1273)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1233;\n        float2 param_28 = _1238;\n        float2 param_29 = _1182;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1640 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1640, float3((_1422 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1287)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1659 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1659, float3(flash_a.w));\n    }\n    if (_1298)\n    {\n        float _1692 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1698 = 0.5 * _1692;\n        float3 param_34 = shine_a.xyz;\n        float3 _1716 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1716, float3((1.0 - smoothstep(0.0, _1698, abs(((dot(_1227 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1692, 1.0 + _1698, shine_b.x)))) * shine_a.w));\n    }\n    float _1727 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1361)\n    {\n        float2 _1745 = uv - (shad_b.xy * _1182);\n        float2 param_35 = _1745;\n        float2 param_36 = _1233;\n        float2 param_37 = _1238;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1745 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1182);\n            float2 param_41 = _1233;\n            float2 param_42 = _1238;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1795 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1727;\n        float3 param_43 = shad_a.xyz;\n        float3 _1799 = scene_rgb(param_43, xform);\n        acc = float4(_1799 * _1795, _1795);\n    }\n    if (_1312)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1233;\n        float2 param_46 = _1238;\n        float2 param_47 = _1182;\n        float param_48 = glow_b.x;\n        float _1830 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1727;\n        float3 param_49 = glow_a.xyz;\n        float3 _1834 = scene_rgb(param_49, xform);\n        acc = float4(_1834 * _1830, _1830) + (acc * (1.0 - _1830));\n    }\n    if (_1259)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1233;\n        float2 param_52 = _1238;\n        float2 param_53 = _1182;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1874 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1422)) * outl_a.w) * _1727;\n        float3 param_56 = outl_a.xyz;\n        float3 _1878 = scene_rgb(param_56, xform);\n        acc = float4(_1878 * _1874, _1874) + (acc * (1.0 - _1874));\n    }\n    float4 _1899 = acc;\n    float4 _1903 = float4(rgb * alpha, alpha) + (_1899 * (1.0 - alpha));\n    acc = _1903;\n    float3 _1908;\n    if (_1903.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1908 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1908 = rgb;\n    }\n    return float4(_1908, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _743 [[buffer(1)]], constant fa_material& _817 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2832 = in.params.x > 31.5;\n    if (_2832)\n    {\n        mode -= 32.0;\n    }\n    float _2840 = mode;\n    bool _2842 = _2840 > 15.5;\n    if (_2842)\n    {\n        mode -= 16.0;\n    }\n    float _2850 = mode;\n    bool _2852 = _2850 > 7.5;\n    if (_2852)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2842)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _743, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2842)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _743, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2914 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2916 = _2914 * in.color;\n                float4 param_6 = _2916;\n                float param_7 = mode;\n                float _2923 = _2916.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _743, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2923);\n                if (_743.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2923;\n                    float param_9 = mode;\n                    float4 _2939 = out.frag_color;\n                    float3 _2941 = _2939.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _743, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2941.x;\n                    out.frag_color.y = _2941.y;\n                    out.frag_color.z = _2941.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2971 = length(in.uv);\n                    float _2974 = fwidth(_2971);\n                    float _2975 = fast::max(_2974, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2971) / _2975) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2971) / _2975) + 0.5, 0.0, 1.0) * fast::clamp(((_2971 - in.params.y) / _2975) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3015 = fast::clamp(1.0 - _2971, 0.0, 1.0);\n                            cov = (_3015 * _3015) * (3.0 - (2.0 * _3015));\n                        }\n                    }\n                    float3 _3024;\n                    if (_2842)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3024 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _743, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3024 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3024, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_743.fx_emit.w > 0.5)\n    {\n        float3 e = _743.fx_emit.xyz;\n        if (_743.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _743.fx_emit_uv.xy) + _743.fx_emit_uv.zw)).xyz;\n            float param_13 = _743.fx_emit.w - 2.0;\n            float3 _3079 = fa_tex_fix(param_12, param_13);\n            e *= _3079;\n        }\n        float4 _3083 = out.frag_color;\n        float3 _3085 = _3083.xyz + e;\n        out.frag_color.x = _3085.x;\n        out.frag_color.y = _3085.y;\n        out.frag_color.z = _3085.z;\n    }\n    float param_14 = mode;\n    float4 _3417 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _743, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3417 };\n    fragment0(param_15, param_16, in.xform, _817);\n    _3417 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2832)\n    {\n        float4 _3118 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3123 = scene_rgb(param_18, in.xform);\n        float3 _3127 = mix(_3118.xyz, _3123, float3(in.color2.w));\n        out.frag_color.x = _3127.x;\n        out.frag_color.y = _3127.y;\n        out.frag_color.z = _3127.z;\n    }\n    if (_2852)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3150 = _743.fog_col.w > 0.0;\n    bool _3157;\n    if (!_3150)\n    {\n        _3157 = _743.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3157 = _3150;\n    }\n    if (_3157)\n    {\n        float3 _3171 = float3(in.world_xy, in.world_z) - _743.fog_eye.xyz;\n        float _3177 = dot(_3171, _743.fog_c.xyz);\n        bool _3181 = _743.fog_c.w > 0.5;\n        float _3182;\n        if (_3181)\n        {\n            _3182 = _3177;\n        }\n        else\n        {\n            _3182 = length(_3171);\n        }\n        float _3194 = _3182 - _743.fog_b.x;\n        if (_3194 > 0.0)\n        {\n            float _3203 = _743.fog_col.w * _3194;\n            float tau = _3203 * _3203;\n            if (_743.fog_b.y > 0.0)\n            {\n                float _3219;\n                if (_3181)\n                {\n                    _3219 = in.world_xy.y - (_743.fog_c.y * _3177);\n                }\n                else\n                {\n                    _3219 = _743.fog_eye.y;\n                }\n                float _3240 = mix(_3219, in.world_xy.y, fast::clamp(_743.fog_b.x / _3182, 0.0, 1.0));\n                float _3244 = in.world_xy.y - _3240;\n                float _3249 = _3240 - _743.fog_b.z;\n                float _3254 = in.world_xy.y - _743.fog_b.z;\n                bool _3257 = _3249 <= 0.0;\n                bool _3258 = !_3257;\n                bool _3264;\n                if (_3258)\n                {\n                    _3264 = _743.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3264 = _3257;\n                }\n                float _3265;\n                if (_3264)\n                {\n                    _3265 = _743.fog_b.y;\n                }\n                else\n                {\n                    _3265 = _743.fog_b.y * exp(-fast::min(_743.fog_b.w * _3249, 80.0));\n                }\n                bool _3292;\n                if (_3258)\n                {\n                    _3292 = _743.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3292 = _3257;\n                }\n                float _3293;\n                if (_3292)\n                {\n                    _3293 = _743.fog_b.y * _3249;\n                }\n                else\n                {\n                    _3293 = (_743.fog_b.y * (1.0 - exp(-fast::min(_743.fog_b.w * _3249, 80.0)))) / _743.fog_b.w;\n                }\n                bool _3318 = _3254 <= 0.0;\n                bool _3325;\n                if (!_3318)\n                {\n                    _3325 = _743.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3325 = _3318;\n                }\n                float _3326;\n                if (_3325)\n                {\n                    _3326 = _743.fog_b.y * _3254;\n                }\n                else\n                {\n                    _3326 = (_743.fog_b.y * (1.0 - exp(-fast::min(_743.fog_b.w * _3254, 80.0)))) / _743.fog_b.w;\n                }\n                float _3353;\n                if (abs(_3244) < 0.001000000047497451305389404296875)\n                {\n                    _3353 = _3265;\n                }\n                else\n                {\n                    _3353 = (_3326 - _3293) / _3244;\n                }\n                tau += (_3194 * fast::max(_3353, 0.0));\n            }\n            float4 _3376 = out.frag_color;\n            float3 _3384 = mix(_3376.xyz, _743.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3384.x;\n            out.frag_color.y = _3384.y;\n            out.frag_color.z = _3384.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_743",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_817",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float4 tint;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _157)\n{\n    float2 _164 = gl_FragCoord.xy * _157.fa_target.xy;\n    float _169 = _164.y;\n    return float2(_164.x, mix(_169, 1.0 - _169, _157.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _157, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _213 = base_mode < 0.5;\n    bool _224;\n    if (!_213)\n    {\n        _224 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _224 = _213;\n    }\n    float _225;\n    if (_224)\n    {\n        _225 = shape_half.x;\n    }\n    else\n    {\n        _225 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _157), _157.fa_time.x, base_mode, float4(0.0), _225 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_scene_rgb(thread const float3& c, thread float3& xform)\n{\n    float3 param = c;\n    float3 _138 = scene_rgb(param, xform);\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, thread float3& xform, constant fa_material& _239)\n{\n    float3 param = _239.tint.xyz;\n    float4 _246 = s.color;\n    float3 _248 = _246.xyz * fa_scene_rgb(param, xform);\n    s.color.x = _248.x;\n    s.color.y = _248.y;\n    s.color.z = _248.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _157 [[buffer(1)]], constant fa_material& _239 [[buffer(5)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _267 = tex.sample(smp, in.uv);\n    float3 param = _267.xyz;\n    float param_1 = in.xform.y;\n    float3 _276 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_276, _267.w) * in.color;\n    float param_2 = 0.0;\n    float4 _332 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _157, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _332 };\n    fragment0(param_3, param_4, in.xform, _239);\n    _332 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "inst_name": "_157",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_239",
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
