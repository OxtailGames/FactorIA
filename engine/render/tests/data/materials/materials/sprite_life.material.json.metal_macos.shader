{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _171 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _171;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _691 = tex.sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _735, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1958 = (world_xy * _735.gi_xf.xy) + _735.gi_xf.zw;\n    float4 _1965 = fx_gi_tex.sample(light_smp, _1958, level(0.0));\n    float _1968 = _1958.x;\n    bool _1969 = _1968 >= 0.0;\n    bool _1975;\n    if (_1969)\n    {\n        _1975 = _1958.y >= 0.0;\n    }\n    else\n    {\n        _1975 = _1969;\n    }\n    bool _1981;\n    if (_1975)\n    {\n        _1981 = _1968 <= 1.0;\n    }\n    else\n    {\n        _1981 = _1975;\n    }\n    bool _1987;\n    if (_1981)\n    {\n        _1987 = _1958.y <= 1.0;\n    }\n    else\n    {\n        _1987 = _1981;\n    }\n    bool _1994;\n    if (_1987)\n    {\n        _1994 = _1965.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _1994 = _1987;\n    }\n    float3 _1995;\n    if (_1994)\n    {\n        _1995 = (_1965.xyz / float3(_1965.w)) * _735.gi_p.x;\n    }\n    else\n    {\n        _1995 = float3(0.0);\n    }\n    return _1995;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _182 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = precise::atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = fast::min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = precise::atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = fast::min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    float2 c = float2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = fast::clamp(_576, float2(0.001953125), float2(0.998046875));\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _735, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_735.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _735.light_cookie[i];\n    float4 param_1 = _735.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1932 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1932.xy, level(0.0));\n    return cookie_value(param_3) * _1932.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2017 = _735.lit.y > 0.5;\n    if (_2017)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _735.normal_uv.xy) + _735.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2041 = fa_tex_fix(param, param_1);\n        float3 _2044 = (_2041 * 2.0) - float3(1.0);\n        float _2051 = cos(params.y);\n        float _2053 = sin(params.y);\n        n = fast::normalize(float3((float2(_2051, _2053) * _2044.x) + ((float2(-_2053, _2051) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2044.y), fast::max(_2044.z, 0.0500000007450580596923828125)));\n    }\n    bool _2086 = !_2017;\n    bool _2092;\n    if (_2086)\n    {\n        _2092 = _735.lit.z > 0.5;\n    }\n    else\n    {\n        _2092 = _2086;\n    }\n    float3 _2095;\n    if (_2092)\n    {\n        _2095 = _735.flat_ambient.xyz;\n    }\n    else\n    {\n        _2095 = _735.ambient.xyz;\n    }\n    float3 total = _2095;\n    if (_735.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_735, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2120;\n    if (_2092)\n    {\n        _2120 = _735.lit.z < 1.5;\n    }\n    else\n    {\n        _2120 = _2092;\n    }\n    if (_2120)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _735.light_map.xy), level(0.0)).xyz * _735.light_map.z);\n    }\n    float3 l;\n    float _2246;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2157;\n        if (!_2092)\n        {\n            _2157 = float(i) >= _735.lit.x;\n        }\n        else\n        {\n            _2157 = _2092;\n        }\n        if (_2157)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            l = _735.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2183 = _735.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2183) / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            float3 _2202 = float3(_2183, _735.light_pos[i].z);\n            l = _2202 / float3(fast::max(length(_2202), 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _735.light_shadow_v[i].x;\n                float param_3 = _735.light_shadow_v[i].y;\n                float2 param_4 = -_2183;\n                float param_5 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2183;\n            att *= cookie_att(param_6, param_7, _735, fx_cookie_tex, light_smp);\n        }\n        if (_2017)\n        {\n            _2246 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2246 = 1.0;\n        }\n        total += (_735.light_color[i].xyz * (att * _2246));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2496 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2500 = uv * _2496;\n    float _2506 = _2496.x;\n    float _2508 = _2496.y;\n    float _2510 = fast::clamp(shape_rs.x, 0.0, fast::min(_2506, _2508));\n    float2 _2521 = (abs(_2500) - _2496) + float2(_2510);\n    float d = (length(fast::max(_2521, float2(0.0))) + fast::min(fast::max(_2521.x, _2521.y), 0.0)) - _2510;\n    float ax = params.y;\n    bool _2542 = params.y > 15.0;\n    if (_2542)\n    {\n        ax -= 20.0;\n    }\n    float _2553;\n    if (ax <= (-1.5))\n    {\n        _2553 = (-2.0) - ax;\n    }\n    else\n    {\n        _2553 = 0.0;\n    }\n    if (_2553 > 0.0)\n    {\n        float _2567 = _2553 * 0.5;\n        d = abs(d + _2567) - _2567;\n    }\n    float _2575 = fwidth(d);\n    float _2576 = fast::max(_2575, 9.9999997473787516355514526367188e-05);\n    float _2586 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2576)), 0.0, 1.0);\n    float _2591;\n    if (shape_rs.y > _2576)\n    {\n        _2591 = (_2586 * _2586) * (3.0 - (2.0 * _2586));\n    }\n    else\n    {\n        _2591 = _2586;\n    }\n    float4 c = color;\n    bool _2611 = (_2553 <= 0.0) && (ax > (-0.5));\n    if (_2611)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2626 = cos(ax);\n            float _2628 = sin(ax);\n            g = ((dot(_2500, float2(_2626, _2628)) / fast::max((abs(_2626) * _2506) + (abs(_2628) * _2508), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2542)\n        {\n            float4 _2671 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2671;\n            float3 param = _2671.xyz;\n            float param_1 = xform.y;\n            float3 _2678 = fa_tex_fix(param, param_1);\n            float4 _3520 = c;\n            _3520.x = _2678.x;\n            _3520.y = _2678.y;\n            _3520.z = _2678.z;\n            c = _3520;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2690 = scene_rgb(param_2, xform);\n            float4 _2715 = mix(float4(color.xyz * color.w, color.w), float4(_2690 * color2.w, color2.w), float4(g));\n            float _2717 = _2715.w;\n            float3 _2719;\n            if (_2717 > 9.9999997473787516355514526367188e-06)\n            {\n                _2719 = _2715.xyz / float3(_2717);\n            }\n            else\n            {\n                _2719 = color.xyz;\n            }\n            c = float4(_2719, _2717);\n        }\n    }\n    float4 _3529 = c;\n    _3529.w = _3529.w * _2591;\n    c = _3529;\n    if (_2611 || (shape_rs.y > 0.0))\n    {\n        float _2760 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2769 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2769 + float3(_2760 * 0.0039215688593685626983642578125);\n            float3 _2775 = fa_srgb_to_linear(param_4);\n            float4 _3532 = c;\n            _3532.x = _2775.x;\n            _3532.y = _2775.y;\n            _3532.z = _2775.z;\n            c = _3532;\n        }\n        else\n        {\n            float4 _2785 = c;\n            float3 _2788 = _2785.xyz + float3(_2760 * 0.0039215688593685626983642578125);\n            float4 _3539 = _2785;\n            _3539.x = _2788.x;\n            _3539.y = _2788.y;\n            _3539.z = _2788.z;\n            c = _3539;\n        }\n        float4 _3544 = c;\n        _3544.w = fast::clamp(_3544.w + ((_2760 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3544.w)), 0.0, 1.0);\n        c = _3544;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2283 = float2(_735.fx_rim_uv.x, 0.0);\n    float4 _2285 = tex.sample(smp, (uv - _2283));\n    float _2286 = _2285.w;\n    float4 _2296 = tex.sample(smp, (uv + _2283));\n    float _2297 = _2296.w;\n    float2 _2305 = float2(0.0, _735.fx_rim_uv.y);\n    float4 _2307 = tex.sample(smp, (uv - _2305));\n    float _2308 = _2307.w;\n    float4 _2318 = tex.sample(smp, (uv + _2305));\n    float _2319 = _2318.w;\n    float _2334 = _2286 - _2297;\n    float _2337 = _2319 - _2308;\n    float _2347 = cos(params.y);\n    float _2349 = sin(params.y);\n    float2 _2375 = ((float2(_2347, _2349) * _2334) + ((float2(-_2349, _2347) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2337)) / float2(fast::max(length(float2(_2334, _2337)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            to_l = _735.light_pos[i].xy / float2(fast::max(length(_735.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2421 = _735.light_pos[i].xy - world_xy;\n            float _2424 = length(_2421);\n            att = powr(fast::clamp(1.0 - (_2424 / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            to_l = _2421 / float2(fast::max(_2424, 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _735.light_shadow_v[i].x;\n                float param_1 = _735.light_shadow_v[i].y;\n                float2 param_2 = -_2421;\n                float param_3 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2421;\n            att *= cookie_att(param_4, param_5, _735, fx_cookie_tex, light_smp);\n        }\n        sum += (_735.light_color[i].xyz * (att * fast::max(dot(_2375, to_l), 0.0)));\n    }\n    return (sum * _735.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2286, _2297), fast::min(_2308, _2319))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _735)\n{\n    float2 _741 = gl_FragCoord.xy * _735.fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, mix(_745, 1.0 - _745, _735.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _735), _735.fa_time.x, base_mode, float4(0.0), _795 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _847 = p.x >= lo.x;\n    bool _855;\n    if (_847)\n    {\n        _855 = p.y >= lo.y;\n    }\n    else\n    {\n        _855 = _847;\n    }\n    bool _863;\n    if (_855)\n    {\n        _863 = p.x <= hi.x;\n    }\n    else\n    {\n        _863 = _855;\n    }\n    bool _871;\n    if (_863)\n    {\n        _871 = p.y <= hi.y;\n    }\n    else\n    {\n        _871 = _863;\n    }\n    return _871 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1047 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1057 = _1047 + float3(dot(_1047, _1047.yzx + float3(33.3300018310546875)));\n    return fract((_1057.x + _1057.y) * _1057.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1071 = floor(p);\n    float2 _1074 = fract(p);\n    float2 _1082 = (_1074 * _1074) * (float2(3.0) - (_1074 * 2.0));\n    float2 param = _1071;\n    float2 param_1 = _1071 + float2(1.0, 0.0);\n    float _1093 = _1082.x;\n    float2 param_2 = _1071 + float2(0.0, 1.0);\n    float2 param_3 = _1071 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1093), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1093), _1082.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _880 = float((i % 3) - 1);\n    float2 d = float2(_880, float((i / 3) - 1));\n    bool _888 = _880 != 0.0;\n    bool _894;\n    if (_888)\n    {\n        _894 = d.y != 0.0;\n    }\n    else\n    {\n        _894 = _888;\n    }\n    if (_894 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _957;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _923 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _923;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _923) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _955 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _957 = fast::min(m, _955);\n            }\n            else\n            {\n                _957 = fast::max(m, _955);\n            }\n            m = _957;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _990 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _996 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _990) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_996 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1141 = int(fa_fx_v + 0.5);\n    int t = _1141;\n    int param = _1141;\n    float4 _1145 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1150 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1155 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1162 = int(_1145.x + 0.5);\n    float2 _1165 = _1155.xy;\n    float2 cell = float2(0.0);\n    float2 _1170 = _1150.xy;\n    float2 lo = _1170;\n    float2 _1173 = _1150.zw;\n    float2 hi = _1173;\n    if (_1145.y > 0.5)\n    {\n        float2 _1188 = floor(((uv - _1170) / _1173) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1188;\n        float2 _1195 = _1170 + (_1188 * _1173);\n        lo = _1195;\n        hi = _1195 + _1155.zw;\n    }\n    float2 _1210 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1215 = _1165 * 0.00999999977648258209228515625;\n    float2 _1216 = lo - _1215;\n    float2 _1221 = hi + _1215;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1242 = (_1162 & 1) != 0;\n    if (_1242)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1256 = (_1162 & 2) != 0;\n    if (_1256)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1270 = (_1162 & 4) != 0;\n    if (_1270)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1281 = (_1162 & 8) != 0;\n    if (_1281)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1295 = (_1162 & 16) != 0;\n    if (_1295)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1310 = (_1162 & 32) != 0;\n    if (_1310)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1325 = (_1162 & 64) != 0;\n    if (_1325)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1344 = (_1162 & 128) != 0;\n    if (_1344)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1361 = uv.x >= _1216.x;\n    bool _1369;\n    if (_1361)\n    {\n        _1369 = uv.y >= _1216.y;\n    }\n    else\n    {\n        _1369 = _1361;\n    }\n    bool _1377;\n    if (_1369)\n    {\n        _1377 = uv.x <= _1221.x;\n    }\n    else\n    {\n        _1377 = _1369;\n    }\n    bool _1385;\n    if (_1377)\n    {\n        _1385 = uv.y <= _1221.y;\n    }\n    else\n    {\n        _1385 = _1377;\n    }\n    float _1388;\n    if (_1385)\n    {\n        _1388 = c.w;\n    }\n    else\n    {\n        _1388 = 0.0;\n    }\n    float alpha = _1388;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1216;\n    float2 param_21 = _1221;\n    float _1405 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1162 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1165) / float2(fast::max(_1145.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1310)\n    {\n        float _1447 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1454 = smoothstep(_1447, _1447 + 0.0199999995529651641845703125, n);\n        float _1458 = _1447 + dis_b.x;\n        alpha *= _1454;\n        float3 param_23 = dis_a.xyz;\n        float3 _1478 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1478, float3(((1.0 - smoothstep(_1458, _1458 + 0.0199999995529651641845703125, n)) * _1454) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1325)\n    {\n        float _1517 = ((dot(_1210 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1528 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1534 = smoothstep(_1528, _1528 + 0.0199999995529651641845703125, _1517);\n        float _1538 = _1528 + burn_c.x;\n        alpha *= _1534;\n        float3 _1578 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1582 = scene_rgb(param_24, xform);\n        float3 _1585 = mix(_1578, _1582, float3((((1.0 - smoothstep(_1538, _1538 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1517)) * _1534) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1585;\n        float3 param_25 = burn_a.xyz;\n        float3 _1590 = scene_rgb(param_25, xform);\n        rgb = mix(_1585, _1590, float3(((1.0 - smoothstep(_1538, _1538 + 0.0199999995529651641845703125, _1517)) * _1534) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1256)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1216;\n        float2 param_28 = _1221;\n        float2 param_29 = _1165;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1623 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1623, float3((_1405 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1270)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1642 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1642, float3(flash_a.w));\n    }\n    if (_1281)\n    {\n        float _1675 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1681 = 0.5 * _1675;\n        float3 param_34 = shine_a.xyz;\n        float3 _1699 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1699, float3((1.0 - smoothstep(0.0, _1681, abs(((dot(_1210 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1675, 1.0 + _1681, shine_b.x)))) * shine_a.w));\n    }\n    float _1710 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1344)\n    {\n        float2 _1728 = uv - (shad_b.xy * _1165);\n        float2 param_35 = _1728;\n        float2 param_36 = _1216;\n        float2 param_37 = _1221;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1728 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1165);\n            float2 param_41 = _1216;\n            float2 param_42 = _1221;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1778 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1710;\n        float3 param_43 = shad_a.xyz;\n        float3 _1782 = scene_rgb(param_43, xform);\n        acc = float4(_1782 * _1778, _1778);\n    }\n    if (_1295)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1216;\n        float2 param_46 = _1221;\n        float2 param_47 = _1165;\n        float param_48 = glow_b.x;\n        float _1813 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1710;\n        float3 param_49 = glow_a.xyz;\n        float3 _1817 = scene_rgb(param_49, xform);\n        acc = float4(_1817 * _1813, _1813) + (acc * (1.0 - _1813));\n    }\n    if (_1242)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1216;\n        float2 param_52 = _1221;\n        float2 param_53 = _1165;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1857 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1405)) * outl_a.w) * _1710;\n        float3 param_56 = outl_a.xyz;\n        float3 _1861 = scene_rgb(param_56, xform);\n        acc = float4(_1861 * _1857, _1857) + (acc * (1.0 - _1857));\n    }\n    float4 _1882 = acc;\n    float4 _1886 = float4(rgb * alpha, alpha) + (_1882 * (1.0 - alpha));\n    acc = _1886;\n    float3 _1891;\n    if (_1886.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1891 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1891 = rgb;\n    }\n    return float4(_1891, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _735 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2815 = in.params.x > 31.5;\n    if (_2815)\n    {\n        mode -= 32.0;\n    }\n    float _2823 = mode;\n    bool _2825 = _2823 > 15.5;\n    if (_2825)\n    {\n        mode -= 16.0;\n    }\n    float _2833 = mode;\n    bool _2835 = _2833 > 7.5;\n    if (_2835)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2825)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2825)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2897 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2899 = _2897 * in.color;\n                float4 param_6 = _2899;\n                float param_7 = mode;\n                float _2906 = _2899.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2906);\n                if (_735.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2906;\n                    float param_9 = mode;\n                    float4 _2922 = out.frag_color;\n                    float3 _2924 = _2922.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2924.x;\n                    out.frag_color.y = _2924.y;\n                    out.frag_color.z = _2924.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2954 = length(in.uv);\n                    float _2957 = fwidth(_2954);\n                    float _2958 = fast::max(_2957, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2954) / _2958) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2954) / _2958) + 0.5, 0.0, 1.0) * fast::clamp(((_2954 - in.params.y) / _2958) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _2998 = fast::clamp(1.0 - _2954, 0.0, 1.0);\n                            cov = (_2998 * _2998) * (3.0 - (2.0 * _2998));\n                        }\n                    }\n                    float3 _3007;\n                    if (_2825)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3007 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3007 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3007, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735.fx_emit.w > 0.5)\n    {\n        float3 e = _735.fx_emit.xyz;\n        if (_735.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _735.fx_emit_uv.xy) + _735.fx_emit_uv.zw)).xyz;\n            float param_13 = _735.fx_emit.w - 2.0;\n            float3 _3062 = fa_tex_fix(param_12, param_13);\n            e *= _3062;\n        }\n        float4 _3066 = out.frag_color;\n        float3 _3068 = _3066.xyz + e;\n        out.frag_color.x = _3068.x;\n        out.frag_color.y = _3068.y;\n        out.frag_color.z = _3068.z;\n    }\n    float param_14 = mode;\n    float4 _3400 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _735, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3400 };\n    fragment0(param_15, param_16);\n    _3400 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2815)\n    {\n        float4 _3101 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3106 = scene_rgb(param_18, in.xform);\n        float3 _3110 = mix(_3101.xyz, _3106, float3(in.color2.w));\n        out.frag_color.x = _3110.x;\n        out.frag_color.y = _3110.y;\n        out.frag_color.z = _3110.z;\n    }\n    if (_2835)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3133 = _735.fog_col.w > 0.0;\n    bool _3140;\n    if (!_3133)\n    {\n        _3140 = _735.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3140 = _3133;\n    }\n    if (_3140)\n    {\n        float3 _3154 = float3(in.world_xy, in.world_z) - _735.fog_eye.xyz;\n        float _3160 = dot(_3154, _735.fog_c.xyz);\n        bool _3164 = _735.fog_c.w > 0.5;\n        float _3165;\n        if (_3164)\n        {\n            _3165 = _3160;\n        }\n        else\n        {\n            _3165 = length(_3154);\n        }\n        float _3177 = _3165 - _735.fog_b.x;\n        if (_3177 > 0.0)\n        {\n            float _3186 = _735.fog_col.w * _3177;\n            float tau = _3186 * _3186;\n            if (_735.fog_b.y > 0.0)\n            {\n                float _3202;\n                if (_3164)\n                {\n                    _3202 = in.world_xy.y - (_735.fog_c.y * _3160);\n                }\n                else\n                {\n                    _3202 = _735.fog_eye.y;\n                }\n                float _3223 = mix(_3202, in.world_xy.y, fast::clamp(_735.fog_b.x / _3165, 0.0, 1.0));\n                float _3227 = in.world_xy.y - _3223;\n                float _3232 = _3223 - _735.fog_b.z;\n                float _3237 = in.world_xy.y - _735.fog_b.z;\n                bool _3240 = _3232 <= 0.0;\n                bool _3241 = !_3240;\n                bool _3247;\n                if (_3241)\n                {\n                    _3247 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3247 = _3240;\n                }\n                float _3248;\n                if (_3247)\n                {\n                    _3248 = _735.fog_b.y;\n                }\n                else\n                {\n                    _3248 = _735.fog_b.y * exp(-fast::min(_735.fog_b.w * _3232, 80.0));\n                }\n                bool _3275;\n                if (_3241)\n                {\n                    _3275 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3275 = _3240;\n                }\n                float _3276;\n                if (_3275)\n                {\n                    _3276 = _735.fog_b.y * _3232;\n                }\n                else\n                {\n                    _3276 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3232, 80.0)))) / _735.fog_b.w;\n                }\n                bool _3301 = _3237 <= 0.0;\n                bool _3308;\n                if (!_3301)\n                {\n                    _3308 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3308 = _3301;\n                }\n                float _3309;\n                if (_3308)\n                {\n                    _3309 = _735.fog_b.y * _3237;\n                }\n                else\n                {\n                    _3309 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3237, 80.0)))) / _735.fog_b.w;\n                }\n                float _3336;\n                if (abs(_3227) < 0.001000000047497451305389404296875)\n                {\n                    _3336 = _3248;\n                }\n                else\n                {\n                    _3336 = (_3309 - _3276) / _3227;\n                }\n                tau += (_3177 * fast::max(_3336, 0.0));\n            }\n            float4 _3359 = out.frag_color;\n            float3 _3367 = mix(_3359.xyz, _735.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3367.x;\n            out.frag_color.y = _3367.y;\n            out.frag_color.z = _3367.z;\n        }\n    }\n    return out;\n}\n\n",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _234 = tex.sample(smp, in.uv);\n    float3 param = _234.xyz;\n    float param_1 = in.xform.y;\n    float3 _245 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_245, _234.w) * in.color;\n    float param_2 = 0.0;\n    float4 _301 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _301 };\n    fragment0(param_3, param_4);\n    _301 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
