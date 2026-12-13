{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _177 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _182 = _177;\n        _182.x = _82.x;\n        _182.y = _82.y;\n        _182.z = _82.z;\n        _177 = _182;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _177;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _691 = tex.sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _735, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1963 = (world_xy * _735.gi_xf.xy) + _735.gi_xf.zw;\n    float4 _1970 = fx_gi_tex.sample(light_smp, _1963, level(0.0));\n    float _1973 = _1963.x;\n    bool _1974 = _1973 >= 0.0;\n    bool _1980;\n    if (_1974)\n    {\n        _1980 = _1963.y >= 0.0;\n    }\n    else\n    {\n        _1980 = _1974;\n    }\n    bool _1986;\n    if (_1980)\n    {\n        _1986 = _1973 <= 1.0;\n    }\n    else\n    {\n        _1986 = _1980;\n    }\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1963.y <= 1.0;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1999;\n    if (_1992)\n    {\n        _1999 = _1970.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _1999 = _1992;\n    }\n    float3 _2000;\n    if (_1999)\n    {\n        _2000 = (_1970.xyz / float3(_1970.w)) * _735.gi_p.x;\n    }\n    else\n    {\n        _2000 = float3(0.0);\n    }\n    return _2000;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _182 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = precise::atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = fast::min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = precise::atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = fast::min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    float2 c = float2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = fast::clamp(_576, float2(0.001953125), float2(0.998046875));\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _735, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_735.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _735.light_cookie[i];\n    float4 param_1 = _735.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1937 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1937.xy, level(0.0));\n    return cookie_value(param_3) * _1937.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2022 = _735.lit.y > 0.5;\n    if (_2022)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _735.normal_uv.xy) + _735.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2046 = fa_tex_fix(param, param_1);\n        float3 _2049 = (_2046 * 2.0) - float3(1.0);\n        float _2056 = cos(params.y);\n        float _2058 = sin(params.y);\n        n = fast::normalize(float3((float2(_2056, _2058) * _2049.x) + ((float2(-_2058, _2056) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2049.y), fast::max(_2049.z, 0.0500000007450580596923828125)));\n    }\n    bool _2091 = !_2022;\n    bool _2097;\n    if (_2091)\n    {\n        _2097 = _735.lit.z > 0.5;\n    }\n    else\n    {\n        _2097 = _2091;\n    }\n    float3 _2100;\n    if (_2097)\n    {\n        _2100 = _735.flat_ambient.xyz;\n    }\n    else\n    {\n        _2100 = _735.ambient.xyz;\n    }\n    float3 total = _2100;\n    if (_735.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_735, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2125;\n    if (_2097)\n    {\n        _2125 = _735.lit.z < 1.5;\n    }\n    else\n    {\n        _2125 = _2097;\n    }\n    if (_2125)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _735.light_map.xy), level(0.0)).xyz * _735.light_map.z);\n    }\n    float3 l;\n    float _2251;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2162;\n        if (!_2097)\n        {\n            _2162 = float(i) >= _735.lit.x;\n        }\n        else\n        {\n            _2162 = _2097;\n        }\n        if (_2162)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            l = _735.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2188 = _735.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2188) / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            float3 _2207 = float3(_2188, _735.light_pos[i].z);\n            l = _2207 / float3(fast::max(length(_2207), 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _735.light_shadow_v[i].x;\n                float param_3 = _735.light_shadow_v[i].y;\n                float2 param_4 = -_2188;\n                float param_5 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2188;\n            att *= cookie_att(param_6, param_7, _735, fx_cookie_tex, light_smp);\n        }\n        if (_2022)\n        {\n            _2251 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2251 = 1.0;\n        }\n        total += (_735.light_color[i].xyz * (att * _2251));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2501 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2505 = uv * _2501;\n    float _2511 = _2501.x;\n    float _2513 = _2501.y;\n    float _2515 = fast::clamp(shape_rs.x, 0.0, fast::min(_2511, _2513));\n    float2 _2526 = (abs(_2505) - _2501) + float2(_2515);\n    float d = (length(fast::max(_2526, float2(0.0))) + fast::min(fast::max(_2526.x, _2526.y), 0.0)) - _2515;\n    float ax = params.y;\n    bool _2547 = params.y > 15.0;\n    if (_2547)\n    {\n        ax -= 20.0;\n    }\n    float _2558;\n    if (ax <= (-1.5))\n    {\n        _2558 = (-2.0) - ax;\n    }\n    else\n    {\n        _2558 = 0.0;\n    }\n    if (_2558 > 0.0)\n    {\n        float _2572 = _2558 * 0.5;\n        d = abs(d + _2572) - _2572;\n    }\n    float _2580 = fwidth(d);\n    float _2581 = fast::max(_2580, 9.9999997473787516355514526367188e-05);\n    float _2591 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2581)), 0.0, 1.0);\n    float _2596;\n    if (shape_rs.y > _2581)\n    {\n        _2596 = (_2591 * _2591) * (3.0 - (2.0 * _2591));\n    }\n    else\n    {\n        _2596 = _2591;\n    }\n    float4 c = color;\n    bool _2616 = (_2558 <= 0.0) && (ax > (-0.5));\n    if (_2616)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2631 = cos(ax);\n            float _2633 = sin(ax);\n            g = ((dot(_2505, float2(_2631, _2633)) / fast::max((abs(_2631) * _2511) + (abs(_2633) * _2513), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2547)\n        {\n            float4 _2676 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2676;\n            float3 param = _2676.xyz;\n            float param_1 = xform.y;\n            float3 _2683 = fa_tex_fix(param, param_1);\n            float4 _3525 = c;\n            _3525.x = _2683.x;\n            _3525.y = _2683.y;\n            _3525.z = _2683.z;\n            c = _3525;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2695 = scene_rgb(param_2, xform);\n            float4 _2720 = mix(float4(color.xyz * color.w, color.w), float4(_2695 * color2.w, color2.w), float4(g));\n            float _2722 = _2720.w;\n            float3 _2724;\n            if (_2722 > 9.9999997473787516355514526367188e-06)\n            {\n                _2724 = _2720.xyz / float3(_2722);\n            }\n            else\n            {\n                _2724 = color.xyz;\n            }\n            c = float4(_2724, _2722);\n        }\n    }\n    float4 _3534 = c;\n    _3534.w = _3534.w * _2596;\n    c = _3534;\n    if (_2616 || (shape_rs.y > 0.0))\n    {\n        float _2765 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2774 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2774 + float3(_2765 * 0.0039215688593685626983642578125);\n            float3 _2780 = fa_srgb_to_linear(param_4);\n            float4 _3537 = c;\n            _3537.x = _2780.x;\n            _3537.y = _2780.y;\n            _3537.z = _2780.z;\n            c = _3537;\n        }\n        else\n        {\n            float4 _2790 = c;\n            float3 _2793 = _2790.xyz + float3(_2765 * 0.0039215688593685626983642578125);\n            float4 _3544 = _2790;\n            _3544.x = _2793.x;\n            _3544.y = _2793.y;\n            _3544.z = _2793.z;\n            c = _3544;\n        }\n        float4 _3549 = c;\n        _3549.w = fast::clamp(_3549.w + ((_2765 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3549.w)), 0.0, 1.0);\n        c = _3549;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2288 = float2(_735.fx_rim_uv.x, 0.0);\n    float4 _2290 = tex.sample(smp, (uv - _2288));\n    float _2291 = _2290.w;\n    float4 _2301 = tex.sample(smp, (uv + _2288));\n    float _2302 = _2301.w;\n    float2 _2310 = float2(0.0, _735.fx_rim_uv.y);\n    float4 _2312 = tex.sample(smp, (uv - _2310));\n    float _2313 = _2312.w;\n    float4 _2323 = tex.sample(smp, (uv + _2310));\n    float _2324 = _2323.w;\n    float _2339 = _2291 - _2302;\n    float _2342 = _2324 - _2313;\n    float _2352 = cos(params.y);\n    float _2354 = sin(params.y);\n    float2 _2380 = ((float2(_2352, _2354) * _2339) + ((float2(-_2354, _2352) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2342)) / float2(fast::max(length(float2(_2339, _2342)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            to_l = _735.light_pos[i].xy / float2(fast::max(length(_735.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2426 = _735.light_pos[i].xy - world_xy;\n            float _2429 = length(_2426);\n            att = powr(fast::clamp(1.0 - (_2429 / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            to_l = _2426 / float2(fast::max(_2429, 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _735.light_shadow_v[i].x;\n                float param_1 = _735.light_shadow_v[i].y;\n                float2 param_2 = -_2426;\n                float param_3 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2426;\n            att *= cookie_att(param_4, param_5, _735, fx_cookie_tex, light_smp);\n        }\n        sum += (_735.light_color[i].xyz * (att * fast::max(dot(_2380, to_l), 0.0)));\n    }\n    return (sum * _735.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2291, _2302), fast::min(_2313, _2324))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _735)\n{\n    float2 _741 = gl_FragCoord.xy * _735.fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, mix(_745, 1.0 - _745, _735.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _735), _735.fa_time.x, base_mode, float4(0.0), _795 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _814 = mask.sample(mask_smp, float2(0.0500000007450580596923828125));\n    s.color.x = _814.x;\n    s.color.y = _814.y;\n    s.color.z = _814.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _853 = p.x >= lo.x;\n    bool _861;\n    if (_853)\n    {\n        _861 = p.y >= lo.y;\n    }\n    else\n    {\n        _861 = _853;\n    }\n    bool _869;\n    if (_861)\n    {\n        _869 = p.x <= hi.x;\n    }\n    else\n    {\n        _869 = _861;\n    }\n    bool _877;\n    if (_869)\n    {\n        _877 = p.y <= hi.y;\n    }\n    else\n    {\n        _877 = _869;\n    }\n    return _877 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1053 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1063 = _1053 + float3(dot(_1053, _1053.yzx + float3(33.3300018310546875)));\n    return fract((_1063.x + _1063.y) * _1063.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1077 = floor(p);\n    float2 _1080 = fract(p);\n    float2 _1088 = (_1080 * _1080) * (float2(3.0) - (_1080 * 2.0));\n    float2 param = _1077;\n    float2 param_1 = _1077 + float2(1.0, 0.0);\n    float _1099 = _1088.x;\n    float2 param_2 = _1077 + float2(0.0, 1.0);\n    float2 param_3 = _1077 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1099), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1099), _1088.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _886 = float((i % 3) - 1);\n    float2 d = float2(_886, float((i / 3) - 1));\n    bool _894 = _886 != 0.0;\n    bool _900;\n    if (_894)\n    {\n        _900 = d.y != 0.0;\n    }\n    else\n    {\n        _900 = _894;\n    }\n    if (_900 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _963;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _929 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _929;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _929) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _961 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _963 = fast::min(m, _961);\n            }\n            else\n            {\n                _963 = fast::max(m, _961);\n            }\n            m = _963;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _996 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1002 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _996) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1002 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1147 = int(fa_fx_v + 0.5);\n    int t = _1147;\n    int param = _1147;\n    float4 _1151 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1156 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1161 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1168 = int(_1151.x + 0.5);\n    float2 _1171 = _1161.xy;\n    float2 cell = float2(0.0);\n    float2 _1176 = _1156.xy;\n    float2 lo = _1176;\n    float2 _1179 = _1156.zw;\n    float2 hi = _1179;\n    if (_1151.y > 0.5)\n    {\n        float2 _1194 = floor(((uv - _1176) / _1179) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1194;\n        float2 _1201 = _1176 + (_1194 * _1179);\n        lo = _1201;\n        hi = _1201 + _1161.zw;\n    }\n    float2 _1216 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1221 = _1171 * 0.00999999977648258209228515625;\n    float2 _1222 = lo - _1221;\n    float2 _1227 = hi + _1221;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1248 = (_1168 & 1) != 0;\n    if (_1248)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1262 = (_1168 & 2) != 0;\n    if (_1262)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1276 = (_1168 & 4) != 0;\n    if (_1276)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1287 = (_1168 & 8) != 0;\n    if (_1287)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1301 = (_1168 & 16) != 0;\n    if (_1301)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1316 = (_1168 & 32) != 0;\n    if (_1316)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1331 = (_1168 & 64) != 0;\n    if (_1331)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1350 = (_1168 & 128) != 0;\n    if (_1350)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1367 = uv.x >= _1222.x;\n    bool _1375;\n    if (_1367)\n    {\n        _1375 = uv.y >= _1222.y;\n    }\n    else\n    {\n        _1375 = _1367;\n    }\n    bool _1383;\n    if (_1375)\n    {\n        _1383 = uv.x <= _1227.x;\n    }\n    else\n    {\n        _1383 = _1375;\n    }\n    bool _1391;\n    if (_1383)\n    {\n        _1391 = uv.y <= _1227.y;\n    }\n    else\n    {\n        _1391 = _1383;\n    }\n    float _1394;\n    if (_1391)\n    {\n        _1394 = c.w;\n    }\n    else\n    {\n        _1394 = 0.0;\n    }\n    float alpha = _1394;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1222;\n    float2 param_21 = _1227;\n    float _1411 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1168 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1171) / float2(fast::max(_1151.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1316)\n    {\n        float _1453 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1460 = smoothstep(_1453, _1453 + 0.0199999995529651641845703125, n);\n        float _1464 = _1453 + dis_b.x;\n        alpha *= _1460;\n        float3 param_23 = dis_a.xyz;\n        float3 _1484 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1484, float3(((1.0 - smoothstep(_1464, _1464 + 0.0199999995529651641845703125, n)) * _1460) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1331)\n    {\n        float _1523 = ((dot(_1216 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1534 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1540 = smoothstep(_1534, _1534 + 0.0199999995529651641845703125, _1523);\n        float _1544 = _1534 + burn_c.x;\n        alpha *= _1540;\n        float3 _1583 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1587 = scene_rgb(param_24, xform);\n        float3 _1590 = mix(_1583, _1587, float3((((1.0 - smoothstep(_1544, _1544 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1523)) * _1540) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1590;\n        float3 param_25 = burn_a.xyz;\n        float3 _1595 = scene_rgb(param_25, xform);\n        rgb = mix(_1590, _1595, float3(((1.0 - smoothstep(_1544, _1544 + 0.0199999995529651641845703125, _1523)) * _1540) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1262)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1222;\n        float2 param_28 = _1227;\n        float2 param_29 = _1171;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1628 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1628, float3((_1411 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1276)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1647 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1647, float3(flash_a.w));\n    }\n    if (_1287)\n    {\n        float _1680 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1686 = 0.5 * _1680;\n        float3 param_34 = shine_a.xyz;\n        float3 _1704 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1704, float3((1.0 - smoothstep(0.0, _1686, abs(((dot(_1216 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1680, 1.0 + _1686, shine_b.x)))) * shine_a.w));\n    }\n    float _1715 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1350)\n    {\n        float2 _1733 = uv - (shad_b.xy * _1171);\n        float2 param_35 = _1733;\n        float2 param_36 = _1222;\n        float2 param_37 = _1227;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1733 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1171);\n            float2 param_41 = _1222;\n            float2 param_42 = _1227;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1783 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1715;\n        float3 param_43 = shad_a.xyz;\n        float3 _1787 = scene_rgb(param_43, xform);\n        acc = float4(_1787 * _1783, _1783);\n    }\n    if (_1301)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1222;\n        float2 param_46 = _1227;\n        float2 param_47 = _1171;\n        float param_48 = glow_b.x;\n        float _1818 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1715;\n        float3 param_49 = glow_a.xyz;\n        float3 _1822 = scene_rgb(param_49, xform);\n        acc = float4(_1822 * _1818, _1818) + (acc * (1.0 - _1818));\n    }\n    if (_1248)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1222;\n        float2 param_52 = _1227;\n        float2 param_53 = _1171;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1862 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1411)) * outl_a.w) * _1715;\n        float3 param_56 = outl_a.xyz;\n        float3 _1866 = scene_rgb(param_56, xform);\n        acc = float4(_1866 * _1862, _1862) + (acc * (1.0 - _1862));\n    }\n    float4 _1887 = acc;\n    float4 _1891 = float4(rgb * alpha, alpha) + (_1887 * (1.0 - alpha));\n    acc = _1891;\n    float3 _1896;\n    if (_1891.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1896 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1896 = rgb;\n    }\n    return float4(_1896, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _735 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> mask [[texture(4)]], texture2d<float> fx_emissive_tex [[texture(5)]], texture2d<float> fx_cookie_tex [[texture(6)]], texture2d<float> fx_gi_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler mask_smp [[sampler(3)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2820 = in.params.x > 31.5;\n    if (_2820)\n    {\n        mode -= 32.0;\n    }\n    float _2828 = mode;\n    bool _2830 = _2828 > 15.5;\n    if (_2830)\n    {\n        mode -= 16.0;\n    }\n    float _2838 = mode;\n    bool _2840 = _2838 > 7.5;\n    if (_2840)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2830)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2830)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2902 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2904 = _2902 * in.color;\n                float4 param_6 = _2904;\n                float param_7 = mode;\n                float _2911 = _2904.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2911);\n                if (_735.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2911;\n                    float param_9 = mode;\n                    float4 _2927 = out.frag_color;\n                    float3 _2929 = _2927.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2929.x;\n                    out.frag_color.y = _2929.y;\n                    out.frag_color.z = _2929.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2959 = length(in.uv);\n                    float _2962 = fwidth(_2959);\n                    float _2963 = fast::max(_2962, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2959) / _2963) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2959) / _2963) + 0.5, 0.0, 1.0) * fast::clamp(((_2959 - in.params.y) / _2963) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3003 = fast::clamp(1.0 - _2959, 0.0, 1.0);\n                            cov = (_3003 * _3003) * (3.0 - (2.0 * _3003));\n                        }\n                    }\n                    float3 _3012;\n                    if (_2830)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3012 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3012 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3012, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735.fx_emit.w > 0.5)\n    {\n        float3 e = _735.fx_emit.xyz;\n        if (_735.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _735.fx_emit_uv.xy) + _735.fx_emit_uv.zw)).xyz;\n            float param_13 = _735.fx_emit.w - 2.0;\n            float3 _3067 = fa_tex_fix(param_12, param_13);\n            e *= _3067;\n        }\n        float4 _3071 = out.frag_color;\n        float3 _3073 = _3071.xyz + e;\n        out.frag_color.x = _3073.x;\n        out.frag_color.y = _3073.y;\n        out.frag_color.z = _3073.z;\n    }\n    float param_14 = mode;\n    float4 _3405 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _735, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3405 };\n    fragment0(param_15, param_16, mask, mask_smp);\n    _3405 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2820)\n    {\n        float4 _3106 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3111 = scene_rgb(param_18, in.xform);\n        float3 _3115 = mix(_3106.xyz, _3111, float3(in.color2.w));\n        out.frag_color.x = _3115.x;\n        out.frag_color.y = _3115.y;\n        out.frag_color.z = _3115.z;\n    }\n    if (_2840)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3138 = _735.fog_col.w > 0.0;\n    bool _3145;\n    if (!_3138)\n    {\n        _3145 = _735.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3145 = _3138;\n    }\n    if (_3145)\n    {\n        float3 _3159 = float3(in.world_xy, in.world_z) - _735.fog_eye.xyz;\n        float _3165 = dot(_3159, _735.fog_c.xyz);\n        bool _3169 = _735.fog_c.w > 0.5;\n        float _3170;\n        if (_3169)\n        {\n            _3170 = _3165;\n        }\n        else\n        {\n            _3170 = length(_3159);\n        }\n        float _3182 = _3170 - _735.fog_b.x;\n        if (_3182 > 0.0)\n        {\n            float _3191 = _735.fog_col.w * _3182;\n            float tau = _3191 * _3191;\n            if (_735.fog_b.y > 0.0)\n            {\n                float _3207;\n                if (_3169)\n                {\n                    _3207 = in.world_xy.y - (_735.fog_c.y * _3165);\n                }\n                else\n                {\n                    _3207 = _735.fog_eye.y;\n                }\n                float _3228 = mix(_3207, in.world_xy.y, fast::clamp(_735.fog_b.x / _3170, 0.0, 1.0));\n                float _3232 = in.world_xy.y - _3228;\n                float _3237 = _3228 - _735.fog_b.z;\n                float _3242 = in.world_xy.y - _735.fog_b.z;\n                bool _3245 = _3237 <= 0.0;\n                bool _3246 = !_3245;\n                bool _3252;\n                if (_3246)\n                {\n                    _3252 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3252 = _3245;\n                }\n                float _3253;\n                if (_3252)\n                {\n                    _3253 = _735.fog_b.y;\n                }\n                else\n                {\n                    _3253 = _735.fog_b.y * exp(-fast::min(_735.fog_b.w * _3237, 80.0));\n                }\n                bool _3280;\n                if (_3246)\n                {\n                    _3280 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3280 = _3245;\n                }\n                float _3281;\n                if (_3280)\n                {\n                    _3281 = _735.fog_b.y * _3237;\n                }\n                else\n                {\n                    _3281 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3237, 80.0)))) / _735.fog_b.w;\n                }\n                bool _3306 = _3242 <= 0.0;\n                bool _3313;\n                if (!_3306)\n                {\n                    _3313 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3313 = _3306;\n                }\n                float _3314;\n                if (_3313)\n                {\n                    _3314 = _735.fog_b.y * _3242;\n                }\n                else\n                {\n                    _3314 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3242, 80.0)))) / _735.fog_b.w;\n                }\n                float _3341;\n                if (abs(_3232) < 0.001000000047497451305389404296875)\n                {\n                    _3341 = _3253;\n                }\n                else\n                {\n                    _3341 = (_3314 - _3281) / _3232;\n                }\n                tau += (_3182 * fast::max(_3341, 0.0));\n            }\n            float4 _3364 = out.frag_color;\n            float3 _3372 = mix(_3364.xyz, _735.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3372.x;\n            out.frag_color.y = _3372.y;\n            out.frag_color.z = _3372.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3
          },
          {
            "slot": 8,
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _225 = mask.sample(mask_smp, float2(0.0500000007450580596923828125));\n    s.color.x = _225.x;\n    s.color.y = _225.y;\n    s.color.z = _225.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> mask [[texture(1)]], sampler smp [[sampler(0)]], sampler mask_smp [[sampler(3)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _240 = tex.sample(smp, in.uv);\n    float3 param = _240.xyz;\n    float param_1 = in.xform.y;\n    float3 _251 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_251, _240.w) * in.color;\n    float param_2 = 0.0;\n    float4 _307 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _307 };\n    fragment0(param_3, param_4, mask, mask_smp);\n    _307 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
          }
        ],
        "samplers": [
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
