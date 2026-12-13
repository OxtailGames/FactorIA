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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, texture2d<float> fa_vs_mask, sampler fa_vs_mask_smp)\n{\n    v.world_pos.x += (fa_vs_mask.sample(fa_vs_mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125), level(0.0)).x * 40.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _96 [[buffer(0)]], texture2d<float> fa_vs_mask [[texture(0)]], sampler fa_vs_mask_smp [[sampler(7)]])\n{\n    main0_out out = {};\n    float3 _198 = in.position;\n    float2 _199 = in.texcoord0;\n    float4 _200 = in.color0;\n    if (_96.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex{ _198, _199, _200 };\n    vertex0(param_1, fa_vs_mask, fa_vs_mask_smp);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    out.gl_Position = _96.view_proj * float4(param_1.world_pos, 1.0);\n    out.uv = param_1.uv;\n    out.color = param_1.color;\n    out.xform = _96.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_1.world_pos.xy;\n    out.world_z = param_1.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _176 = mod(in.params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 4.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = in.shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    out.fa_fx_v = _191;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _691 = tex.sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _735, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1964 = (world_xy * _735.gi_xf.xy) + _735.gi_xf.zw;\n    float4 _1971 = fx_gi_tex.sample(light_smp, _1964, level(0.0));\n    float _1974 = _1964.x;\n    bool _1975 = _1974 >= 0.0;\n    bool _1981;\n    if (_1975)\n    {\n        _1981 = _1964.y >= 0.0;\n    }\n    else\n    {\n        _1981 = _1975;\n    }\n    bool _1987;\n    if (_1981)\n    {\n        _1987 = _1974 <= 1.0;\n    }\n    else\n    {\n        _1987 = _1981;\n    }\n    bool _1993;\n    if (_1987)\n    {\n        _1993 = _1964.y <= 1.0;\n    }\n    else\n    {\n        _1993 = _1987;\n    }\n    bool _2000;\n    if (_1993)\n    {\n        _2000 = _1971.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2000 = _1993;\n    }\n    float3 _2001;\n    if (_2000)\n    {\n        _2001 = (_1971.xyz / float3(_1971.w)) * _735.gi_p.x;\n    }\n    else\n    {\n        _2001 = float3(0.0);\n    }\n    return _2001;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _182 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = precise::atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = fast::min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = precise::atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = fast::min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    float2 c = float2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = fast::clamp(_576, float2(0.001953125), float2(0.998046875));\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _735, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_735.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _735.light_cookie[i];\n    float4 param_1 = _735.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1938 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1938.xy, level(0.0));\n    return cookie_value(param_3) * _1938.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2023 = _735.lit.y > 0.5;\n    if (_2023)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _735.normal_uv.xy) + _735.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2047 = fa_tex_fix(param, param_1);\n        float3 _2050 = (_2047 * 2.0) - float3(1.0);\n        float _2057 = cos(params.y);\n        float _2059 = sin(params.y);\n        n = fast::normalize(float3((float2(_2057, _2059) * _2050.x) + ((float2(-_2059, _2057) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2050.y), fast::max(_2050.z, 0.0500000007450580596923828125)));\n    }\n    bool _2092 = !_2023;\n    bool _2098;\n    if (_2092)\n    {\n        _2098 = _735.lit.z > 0.5;\n    }\n    else\n    {\n        _2098 = _2092;\n    }\n    float3 _2101;\n    if (_2098)\n    {\n        _2101 = _735.flat_ambient.xyz;\n    }\n    else\n    {\n        _2101 = _735.ambient.xyz;\n    }\n    float3 total = _2101;\n    if (_735.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_735, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2126;\n    if (_2098)\n    {\n        _2126 = _735.lit.z < 1.5;\n    }\n    else\n    {\n        _2126 = _2098;\n    }\n    if (_2126)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _735.light_map.xy), level(0.0)).xyz * _735.light_map.z);\n    }\n    float3 l;\n    float _2252;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2163;\n        if (!_2098)\n        {\n            _2163 = float(i) >= _735.lit.x;\n        }\n        else\n        {\n            _2163 = _2098;\n        }\n        if (_2163)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            l = _735.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2189 = _735.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2189) / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            float3 _2208 = float3(_2189, _735.light_pos[i].z);\n            l = _2208 / float3(fast::max(length(_2208), 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _735.light_shadow_v[i].x;\n                float param_3 = _735.light_shadow_v[i].y;\n                float2 param_4 = -_2189;\n                float param_5 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2189;\n            att *= cookie_att(param_6, param_7, _735, fx_cookie_tex, light_smp);\n        }\n        if (_2023)\n        {\n            _2252 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2252 = 1.0;\n        }\n        total += (_735.light_color[i].xyz * (att * _2252));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2502 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2506 = uv * _2502;\n    float _2512 = _2502.x;\n    float _2514 = _2502.y;\n    float _2516 = fast::clamp(shape_rs.x, 0.0, fast::min(_2512, _2514));\n    float2 _2527 = (abs(_2506) - _2502) + float2(_2516);\n    float d = (length(fast::max(_2527, float2(0.0))) + fast::min(fast::max(_2527.x, _2527.y), 0.0)) - _2516;\n    float ax = params.y;\n    bool _2548 = params.y > 15.0;\n    if (_2548)\n    {\n        ax -= 20.0;\n    }\n    float _2559;\n    if (ax <= (-1.5))\n    {\n        _2559 = (-2.0) - ax;\n    }\n    else\n    {\n        _2559 = 0.0;\n    }\n    if (_2559 > 0.0)\n    {\n        float _2573 = _2559 * 0.5;\n        d = abs(d + _2573) - _2573;\n    }\n    float _2581 = fwidth(d);\n    float _2582 = fast::max(_2581, 9.9999997473787516355514526367188e-05);\n    float _2592 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2582)), 0.0, 1.0);\n    float _2597;\n    if (shape_rs.y > _2582)\n    {\n        _2597 = (_2592 * _2592) * (3.0 - (2.0 * _2592));\n    }\n    else\n    {\n        _2597 = _2592;\n    }\n    float4 c = color;\n    bool _2617 = (_2559 <= 0.0) && (ax > (-0.5));\n    if (_2617)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2632 = cos(ax);\n            float _2634 = sin(ax);\n            g = ((dot(_2506, float2(_2632, _2634)) / fast::max((abs(_2632) * _2512) + (abs(_2634) * _2514), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2548)\n        {\n            float4 _2677 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2677;\n            float3 param = _2677.xyz;\n            float param_1 = xform.y;\n            float3 _2684 = fa_tex_fix(param, param_1);\n            float4 _3526 = c;\n            _3526.x = _2684.x;\n            _3526.y = _2684.y;\n            _3526.z = _2684.z;\n            c = _3526;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2696 = scene_rgb(param_2, xform);\n            float4 _2721 = mix(float4(color.xyz * color.w, color.w), float4(_2696 * color2.w, color2.w), float4(g));\n            float _2723 = _2721.w;\n            float3 _2725;\n            if (_2723 > 9.9999997473787516355514526367188e-06)\n            {\n                _2725 = _2721.xyz / float3(_2723);\n            }\n            else\n            {\n                _2725 = color.xyz;\n            }\n            c = float4(_2725, _2723);\n        }\n    }\n    float4 _3535 = c;\n    _3535.w = _3535.w * _2597;\n    c = _3535;\n    if (_2617 || (shape_rs.y > 0.0))\n    {\n        float _2766 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2775 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2775 + float3(_2766 * 0.0039215688593685626983642578125);\n            float3 _2781 = fa_srgb_to_linear(param_4);\n            float4 _3538 = c;\n            _3538.x = _2781.x;\n            _3538.y = _2781.y;\n            _3538.z = _2781.z;\n            c = _3538;\n        }\n        else\n        {\n            float4 _2791 = c;\n            float3 _2794 = _2791.xyz + float3(_2766 * 0.0039215688593685626983642578125);\n            float4 _3545 = _2791;\n            _3545.x = _2794.x;\n            _3545.y = _2794.y;\n            _3545.z = _2794.z;\n            c = _3545;\n        }\n        float4 _3550 = c;\n        _3550.w = fast::clamp(_3550.w + ((_2766 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3550.w)), 0.0, 1.0);\n        c = _3550;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2289 = float2(_735.fx_rim_uv.x, 0.0);\n    float4 _2291 = tex.sample(smp, (uv - _2289));\n    float _2292 = _2291.w;\n    float4 _2302 = tex.sample(smp, (uv + _2289));\n    float _2303 = _2302.w;\n    float2 _2311 = float2(0.0, _735.fx_rim_uv.y);\n    float4 _2313 = tex.sample(smp, (uv - _2311));\n    float _2314 = _2313.w;\n    float4 _2324 = tex.sample(smp, (uv + _2311));\n    float _2325 = _2324.w;\n    float _2340 = _2292 - _2303;\n    float _2343 = _2325 - _2314;\n    float _2353 = cos(params.y);\n    float _2355 = sin(params.y);\n    float2 _2381 = ((float2(_2353, _2355) * _2340) + ((float2(-_2355, _2353) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2343)) / float2(fast::max(length(float2(_2340, _2343)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            to_l = _735.light_pos[i].xy / float2(fast::max(length(_735.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2427 = _735.light_pos[i].xy - world_xy;\n            float _2430 = length(_2427);\n            att = powr(fast::clamp(1.0 - (_2430 / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            to_l = _2427 / float2(fast::max(_2430, 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _735.light_shadow_v[i].x;\n                float param_1 = _735.light_shadow_v[i].y;\n                float2 param_2 = -_2427;\n                float param_3 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2427;\n            att *= cookie_att(param_4, param_5, _735, fx_cookie_tex, light_smp);\n        }\n        sum += (_735.light_color[i].xyz * (att * fast::max(dot(_2381, to_l), 0.0)));\n    }\n    return (sum * _735.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2292, _2303), fast::min(_2314, _2325))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _735)\n{\n    float2 _741 = gl_FragCoord.xy * _735.fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, mix(_745, 1.0 - _745, _735.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _735), _735.fa_time.x, base_mode, float4(0.0), _795 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, texture2d<float> mask, sampler mask_smp)\n{\n    float4 _815 = mask.sample(mask_smp, float2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _815.x;\n    s.color.y = _815.y;\n    s.color.z = _815.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _854 = p.x >= lo.x;\n    bool _862;\n    if (_854)\n    {\n        _862 = p.y >= lo.y;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    bool _870;\n    if (_862)\n    {\n        _870 = p.x <= hi.x;\n    }\n    else\n    {\n        _870 = _862;\n    }\n    bool _878;\n    if (_870)\n    {\n        _878 = p.y <= hi.y;\n    }\n    else\n    {\n        _878 = _870;\n    }\n    return _878 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1054 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1064 = _1054 + float3(dot(_1054, _1054.yzx + float3(33.3300018310546875)));\n    return fract((_1064.x + _1064.y) * _1064.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1078 = floor(p);\n    float2 _1081 = fract(p);\n    float2 _1089 = (_1081 * _1081) * (float2(3.0) - (_1081 * 2.0));\n    float2 param = _1078;\n    float2 param_1 = _1078 + float2(1.0, 0.0);\n    float _1100 = _1089.x;\n    float2 param_2 = _1078 + float2(0.0, 1.0);\n    float2 param_3 = _1078 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1100), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1100), _1089.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _887 = float((i % 3) - 1);\n    float2 d = float2(_887, float((i / 3) - 1));\n    bool _895 = _887 != 0.0;\n    bool _901;\n    if (_895)\n    {\n        _901 = d.y != 0.0;\n    }\n    else\n    {\n        _901 = _895;\n    }\n    if (_901 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _964;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _930 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _930;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _930) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _962 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _964 = fast::min(m, _962);\n            }\n            else\n            {\n                _964 = fast::max(m, _962);\n            }\n            m = _964;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _997 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1003 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _997) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1003 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1148 = int(fa_fx_v + 0.5);\n    int t = _1148;\n    int param = _1148;\n    float4 _1152 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1157 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1162 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1169 = int(_1152.x + 0.5);\n    float2 _1172 = _1162.xy;\n    float2 cell = float2(0.0);\n    float2 _1177 = _1157.xy;\n    float2 lo = _1177;\n    float2 _1180 = _1157.zw;\n    float2 hi = _1180;\n    if (_1152.y > 0.5)\n    {\n        float2 _1195 = floor(((uv - _1177) / _1180) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1195;\n        float2 _1202 = _1177 + (_1195 * _1180);\n        lo = _1202;\n        hi = _1202 + _1162.zw;\n    }\n    float2 _1217 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1222 = _1172 * 0.00999999977648258209228515625;\n    float2 _1223 = lo - _1222;\n    float2 _1228 = hi + _1222;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1249 = (_1169 & 1) != 0;\n    if (_1249)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1263 = (_1169 & 2) != 0;\n    if (_1263)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1277 = (_1169 & 4) != 0;\n    if (_1277)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1288 = (_1169 & 8) != 0;\n    if (_1288)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1302 = (_1169 & 16) != 0;\n    if (_1302)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1317 = (_1169 & 32) != 0;\n    if (_1317)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1332 = (_1169 & 64) != 0;\n    if (_1332)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1351 = (_1169 & 128) != 0;\n    if (_1351)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1368 = uv.x >= _1223.x;\n    bool _1376;\n    if (_1368)\n    {\n        _1376 = uv.y >= _1223.y;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    bool _1384;\n    if (_1376)\n    {\n        _1384 = uv.x <= _1228.x;\n    }\n    else\n    {\n        _1384 = _1376;\n    }\n    bool _1392;\n    if (_1384)\n    {\n        _1392 = uv.y <= _1228.y;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    float _1395;\n    if (_1392)\n    {\n        _1395 = c.w;\n    }\n    else\n    {\n        _1395 = 0.0;\n    }\n    float alpha = _1395;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1223;\n    float2 param_21 = _1228;\n    float _1412 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1169 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1172) / float2(fast::max(_1152.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1317)\n    {\n        float _1454 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1461 = smoothstep(_1454, _1454 + 0.0199999995529651641845703125, n);\n        float _1465 = _1454 + dis_b.x;\n        alpha *= _1461;\n        float3 param_23 = dis_a.xyz;\n        float3 _1485 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1485, float3(((1.0 - smoothstep(_1465, _1465 + 0.0199999995529651641845703125, n)) * _1461) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1332)\n    {\n        float _1524 = ((dot(_1217 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1535 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1541 = smoothstep(_1535, _1535 + 0.0199999995529651641845703125, _1524);\n        float _1545 = _1535 + burn_c.x;\n        alpha *= _1541;\n        float3 _1584 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1588 = scene_rgb(param_24, xform);\n        float3 _1591 = mix(_1584, _1588, float3((((1.0 - smoothstep(_1545, _1545 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1524)) * _1541) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1591;\n        float3 param_25 = burn_a.xyz;\n        float3 _1596 = scene_rgb(param_25, xform);\n        rgb = mix(_1591, _1596, float3(((1.0 - smoothstep(_1545, _1545 + 0.0199999995529651641845703125, _1524)) * _1541) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1263)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1223;\n        float2 param_28 = _1228;\n        float2 param_29 = _1172;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1629 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1629, float3((_1412 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1277)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1648 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1648, float3(flash_a.w));\n    }\n    if (_1288)\n    {\n        float _1681 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1687 = 0.5 * _1681;\n        float3 param_34 = shine_a.xyz;\n        float3 _1705 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1705, float3((1.0 - smoothstep(0.0, _1687, abs(((dot(_1217 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1681, 1.0 + _1687, shine_b.x)))) * shine_a.w));\n    }\n    float _1716 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1351)\n    {\n        float2 _1734 = uv - (shad_b.xy * _1172);\n        float2 param_35 = _1734;\n        float2 param_36 = _1223;\n        float2 param_37 = _1228;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1734 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1172);\n            float2 param_41 = _1223;\n            float2 param_42 = _1228;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1784 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1716;\n        float3 param_43 = shad_a.xyz;\n        float3 _1788 = scene_rgb(param_43, xform);\n        acc = float4(_1788 * _1784, _1784);\n    }\n    if (_1302)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1223;\n        float2 param_46 = _1228;\n        float2 param_47 = _1172;\n        float param_48 = glow_b.x;\n        float _1819 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1716;\n        float3 param_49 = glow_a.xyz;\n        float3 _1823 = scene_rgb(param_49, xform);\n        acc = float4(_1823 * _1819, _1819) + (acc * (1.0 - _1819));\n    }\n    if (_1249)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1223;\n        float2 param_52 = _1228;\n        float2 param_53 = _1172;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1863 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1412)) * outl_a.w) * _1716;\n        float3 param_56 = outl_a.xyz;\n        float3 _1867 = scene_rgb(param_56, xform);\n        acc = float4(_1867 * _1863, _1863) + (acc * (1.0 - _1863));\n    }\n    float4 _1888 = acc;\n    float4 _1892 = float4(rgb * alpha, alpha) + (_1888 * (1.0 - alpha));\n    acc = _1892;\n    float3 _1897;\n    if (_1892.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1897 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1897 = rgb;\n    }\n    return float4(_1897, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _735 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> mask [[texture(4)]], texture2d<float> fx_emissive_tex [[texture(5)]], texture2d<float> fx_cookie_tex [[texture(6)]], texture2d<float> fx_gi_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler mask_smp [[sampler(3)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2821 = in.params.x > 31.5;\n    if (_2821)\n    {\n        mode -= 32.0;\n    }\n    float _2829 = mode;\n    bool _2831 = _2829 > 15.5;\n    if (_2831)\n    {\n        mode -= 16.0;\n    }\n    float _2839 = mode;\n    bool _2841 = _2839 > 7.5;\n    if (_2841)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2831)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2831)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2903 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2905 = _2903 * in.color;\n                float4 param_6 = _2905;\n                float param_7 = mode;\n                float _2912 = _2905.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2912);\n                if (_735.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2912;\n                    float param_9 = mode;\n                    float4 _2928 = out.frag_color;\n                    float3 _2930 = _2928.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2930.x;\n                    out.frag_color.y = _2930.y;\n                    out.frag_color.z = _2930.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2960 = length(in.uv);\n                    float _2963 = fwidth(_2960);\n                    float _2964 = fast::max(_2963, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2960) / _2964) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2960) / _2964) + 0.5, 0.0, 1.0) * fast::clamp(((_2960 - in.params.y) / _2964) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3004 = fast::clamp(1.0 - _2960, 0.0, 1.0);\n                            cov = (_3004 * _3004) * (3.0 - (2.0 * _3004));\n                        }\n                    }\n                    float3 _3013;\n                    if (_2831)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3013 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3013 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3013, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735.fx_emit.w > 0.5)\n    {\n        float3 e = _735.fx_emit.xyz;\n        if (_735.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _735.fx_emit_uv.xy) + _735.fx_emit_uv.zw)).xyz;\n            float param_13 = _735.fx_emit.w - 2.0;\n            float3 _3068 = fa_tex_fix(param_12, param_13);\n            e *= _3068;\n        }\n        float4 _3072 = out.frag_color;\n        float3 _3074 = _3072.xyz + e;\n        out.frag_color.x = _3074.x;\n        out.frag_color.y = _3074.y;\n        out.frag_color.z = _3074.z;\n    }\n    float param_14 = mode;\n    float4 _3406 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _735, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3406 };\n    fragment0(param_15, param_16, mask, mask_smp);\n    _3406 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2821)\n    {\n        float4 _3107 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3112 = scene_rgb(param_18, in.xform);\n        float3 _3116 = mix(_3107.xyz, _3112, float3(in.color2.w));\n        out.frag_color.x = _3116.x;\n        out.frag_color.y = _3116.y;\n        out.frag_color.z = _3116.z;\n    }\n    if (_2841)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3139 = _735.fog_col.w > 0.0;\n    bool _3146;\n    if (!_3139)\n    {\n        _3146 = _735.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3146 = _3139;\n    }\n    if (_3146)\n    {\n        float3 _3160 = float3(in.world_xy, in.world_z) - _735.fog_eye.xyz;\n        float _3166 = dot(_3160, _735.fog_c.xyz);\n        bool _3170 = _735.fog_c.w > 0.5;\n        float _3171;\n        if (_3170)\n        {\n            _3171 = _3166;\n        }\n        else\n        {\n            _3171 = length(_3160);\n        }\n        float _3183 = _3171 - _735.fog_b.x;\n        if (_3183 > 0.0)\n        {\n            float _3192 = _735.fog_col.w * _3183;\n            float tau = _3192 * _3192;\n            if (_735.fog_b.y > 0.0)\n            {\n                float _3208;\n                if (_3170)\n                {\n                    _3208 = in.world_xy.y - (_735.fog_c.y * _3166);\n                }\n                else\n                {\n                    _3208 = _735.fog_eye.y;\n                }\n                float _3229 = mix(_3208, in.world_xy.y, fast::clamp(_735.fog_b.x / _3171, 0.0, 1.0));\n                float _3233 = in.world_xy.y - _3229;\n                float _3238 = _3229 - _735.fog_b.z;\n                float _3243 = in.world_xy.y - _735.fog_b.z;\n                bool _3246 = _3238 <= 0.0;\n                bool _3247 = !_3246;\n                bool _3253;\n                if (_3247)\n                {\n                    _3253 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3253 = _3246;\n                }\n                float _3254;\n                if (_3253)\n                {\n                    _3254 = _735.fog_b.y;\n                }\n                else\n                {\n                    _3254 = _735.fog_b.y * exp(-fast::min(_735.fog_b.w * _3238, 80.0));\n                }\n                bool _3281;\n                if (_3247)\n                {\n                    _3281 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3281 = _3246;\n                }\n                float _3282;\n                if (_3281)\n                {\n                    _3282 = _735.fog_b.y * _3238;\n                }\n                else\n                {\n                    _3282 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3238, 80.0)))) / _735.fog_b.w;\n                }\n                bool _3307 = _3243 <= 0.0;\n                bool _3314;\n                if (!_3307)\n                {\n                    _3314 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3314 = _3307;\n                }\n                float _3315;\n                if (_3314)\n                {\n                    _3315 = _735.fog_b.y * _3243;\n                }\n                else\n                {\n                    _3315 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3243, 80.0)))) / _735.fog_b.w;\n                }\n                float _3342;\n                if (abs(_3233) < 0.001000000047497451305389404296875)\n                {\n                    _3342 = _3254;\n                }\n                else\n                {\n                    _3342 = (_3315 - _3282) / _3233;\n                }\n                tau += (_3183 * fast::max(_3342, 0.0));\n            }\n            float4 _3365 = out.frag_color;\n            float3 _3373 = mix(_3365.xyz, _735.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3373.x;\n            out.frag_color.y = _3373.y;\n            out.frag_color.z = _3373.z;\n        }\n    }\n    return out;\n}\n\n",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3
          },
          {
            "slot": 9,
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
