{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _174 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _174;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float cut;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float cutY;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _691 = tex.sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _735, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1969 = (world_xy * _735.gi_xf.xy) + _735.gi_xf.zw;\n    float4 _1976 = fx_gi_tex.sample(light_smp, _1969, level(0.0));\n    float _1979 = _1969.x;\n    bool _1980 = _1979 >= 0.0;\n    bool _1986;\n    if (_1980)\n    {\n        _1986 = _1969.y >= 0.0;\n    }\n    else\n    {\n        _1986 = _1980;\n    }\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1979 <= 1.0;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1998;\n    if (_1992)\n    {\n        _1998 = _1969.y <= 1.0;\n    }\n    else\n    {\n        _1998 = _1992;\n    }\n    bool _2005;\n    if (_1998)\n    {\n        _2005 = _1976.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    float3 _2006;\n    if (_2005)\n    {\n        _2006 = (_1976.xyz / float3(_1976.w)) * _735.gi_p.x;\n    }\n    else\n    {\n        _2006 = float3(0.0);\n    }\n    return _2006;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _182 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = precise::atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = fast::min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = precise::atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = fast::min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    float2 c = float2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = fast::clamp(_576, float2(0.001953125), float2(0.998046875));\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _735, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_735.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _735.light_cookie[i];\n    float4 param_1 = _735.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1943 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1943.xy, level(0.0));\n    return cookie_value(param_3) * _1943.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2028 = _735.lit.y > 0.5;\n    if (_2028)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _735.normal_uv.xy) + _735.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2052 = fa_tex_fix(param, param_1);\n        float3 _2055 = (_2052 * 2.0) - float3(1.0);\n        float _2062 = cos(params.y);\n        float _2064 = sin(params.y);\n        n = fast::normalize(float3((float2(_2062, _2064) * _2055.x) + ((float2(-_2064, _2062) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2055.y), fast::max(_2055.z, 0.0500000007450580596923828125)));\n    }\n    bool _2097 = !_2028;\n    bool _2103;\n    if (_2097)\n    {\n        _2103 = _735.lit.z > 0.5;\n    }\n    else\n    {\n        _2103 = _2097;\n    }\n    float3 _2106;\n    if (_2103)\n    {\n        _2106 = _735.flat_ambient.xyz;\n    }\n    else\n    {\n        _2106 = _735.ambient.xyz;\n    }\n    float3 total = _2106;\n    if (_735.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_735, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2131;\n    if (_2103)\n    {\n        _2131 = _735.lit.z < 1.5;\n    }\n    else\n    {\n        _2131 = _2103;\n    }\n    if (_2131)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _735.light_map.xy), level(0.0)).xyz * _735.light_map.z);\n    }\n    float3 l;\n    float _2257;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2168;\n        if (!_2103)\n        {\n            _2168 = float(i) >= _735.lit.x;\n        }\n        else\n        {\n            _2168 = _2103;\n        }\n        if (_2168)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            l = _735.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2194 = _735.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2194) / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            float3 _2213 = float3(_2194, _735.light_pos[i].z);\n            l = _2213 / float3(fast::max(length(_2213), 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _735.light_shadow_v[i].x;\n                float param_3 = _735.light_shadow_v[i].y;\n                float2 param_4 = -_2194;\n                float param_5 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2194;\n            att *= cookie_att(param_6, param_7, _735, fx_cookie_tex, light_smp);\n        }\n        if (_2028)\n        {\n            _2257 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2257 = 1.0;\n        }\n        total += (_735.light_color[i].xyz * (att * _2257));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2507 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2511 = uv * _2507;\n    float _2517 = _2507.x;\n    float _2519 = _2507.y;\n    float _2521 = fast::clamp(shape_rs.x, 0.0, fast::min(_2517, _2519));\n    float2 _2532 = (abs(_2511) - _2507) + float2(_2521);\n    float d = (length(fast::max(_2532, float2(0.0))) + fast::min(fast::max(_2532.x, _2532.y), 0.0)) - _2521;\n    float ax = params.y;\n    bool _2553 = params.y > 15.0;\n    if (_2553)\n    {\n        ax -= 20.0;\n    }\n    float _2564;\n    if (ax <= (-1.5))\n    {\n        _2564 = (-2.0) - ax;\n    }\n    else\n    {\n        _2564 = 0.0;\n    }\n    if (_2564 > 0.0)\n    {\n        float _2578 = _2564 * 0.5;\n        d = abs(d + _2578) - _2578;\n    }\n    float _2586 = fwidth(d);\n    float _2587 = fast::max(_2586, 9.9999997473787516355514526367188e-05);\n    float _2597 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2587)), 0.0, 1.0);\n    float _2602;\n    if (shape_rs.y > _2587)\n    {\n        _2602 = (_2597 * _2597) * (3.0 - (2.0 * _2597));\n    }\n    else\n    {\n        _2602 = _2597;\n    }\n    float4 c = color;\n    bool _2622 = (_2564 <= 0.0) && (ax > (-0.5));\n    if (_2622)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2637 = cos(ax);\n            float _2639 = sin(ax);\n            g = ((dot(_2511, float2(_2637, _2639)) / fast::max((abs(_2637) * _2517) + (abs(_2639) * _2519), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2553)\n        {\n            float4 _2682 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2682;\n            float3 param = _2682.xyz;\n            float param_1 = xform.y;\n            float3 _2689 = fa_tex_fix(param, param_1);\n            float4 _3531 = c;\n            _3531.x = _2689.x;\n            _3531.y = _2689.y;\n            _3531.z = _2689.z;\n            c = _3531;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2701 = scene_rgb(param_2, xform);\n            float4 _2726 = mix(float4(color.xyz * color.w, color.w), float4(_2701 * color2.w, color2.w), float4(g));\n            float _2728 = _2726.w;\n            float3 _2730;\n            if (_2728 > 9.9999997473787516355514526367188e-06)\n            {\n                _2730 = _2726.xyz / float3(_2728);\n            }\n            else\n            {\n                _2730 = color.xyz;\n            }\n            c = float4(_2730, _2728);\n        }\n    }\n    float4 _3540 = c;\n    _3540.w = _3540.w * _2602;\n    c = _3540;\n    if (_2622 || (shape_rs.y > 0.0))\n    {\n        float _2771 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2780 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2780 + float3(_2771 * 0.0039215688593685626983642578125);\n            float3 _2786 = fa_srgb_to_linear(param_4);\n            float4 _3543 = c;\n            _3543.x = _2786.x;\n            _3543.y = _2786.y;\n            _3543.z = _2786.z;\n            c = _3543;\n        }\n        else\n        {\n            float4 _2796 = c;\n            float3 _2799 = _2796.xyz + float3(_2771 * 0.0039215688593685626983642578125);\n            float4 _3550 = _2796;\n            _3550.x = _2799.x;\n            _3550.y = _2799.y;\n            _3550.z = _2799.z;\n            c = _3550;\n        }\n        float4 _3555 = c;\n        _3555.w = fast::clamp(_3555.w + ((_2771 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3555.w)), 0.0, 1.0);\n        c = _3555;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2294 = float2(_735.fx_rim_uv.x, 0.0);\n    float4 _2296 = tex.sample(smp, (uv - _2294));\n    float _2297 = _2296.w;\n    float4 _2307 = tex.sample(smp, (uv + _2294));\n    float _2308 = _2307.w;\n    float2 _2316 = float2(0.0, _735.fx_rim_uv.y);\n    float4 _2318 = tex.sample(smp, (uv - _2316));\n    float _2319 = _2318.w;\n    float4 _2329 = tex.sample(smp, (uv + _2316));\n    float _2330 = _2329.w;\n    float _2345 = _2297 - _2308;\n    float _2348 = _2330 - _2319;\n    float _2358 = cos(params.y);\n    float _2360 = sin(params.y);\n    float2 _2386 = ((float2(_2358, _2360) * _2345) + ((float2(-_2360, _2358) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2348)) / float2(fast::max(length(float2(_2345, _2348)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            to_l = _735.light_pos[i].xy / float2(fast::max(length(_735.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2432 = _735.light_pos[i].xy - world_xy;\n            float _2435 = length(_2432);\n            att = powr(fast::clamp(1.0 - (_2435 / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            to_l = _2432 / float2(fast::max(_2435, 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _735.light_shadow_v[i].x;\n                float param_1 = _735.light_shadow_v[i].y;\n                float2 param_2 = -_2432;\n                float param_3 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2432;\n            att *= cookie_att(param_4, param_5, _735, fx_cookie_tex, light_smp);\n        }\n        sum += (_735.light_color[i].xyz * (att * fast::max(dot(_2386, to_l), 0.0)));\n    }\n    return (sum * _735.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2297, _2308), fast::min(_2319, _2330))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _735)\n{\n    float2 _741 = gl_FragCoord.xy * _735.fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, mix(_745, 1.0 - _745, _735.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _735), _735.fa_time.x, base_mode, float4(0.0), _795 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread const QuadSurface& s, constant fa_material& _811)\n{\n    bool _814 = i.screen_uv.x < _811.cut;\n    bool _823;\n    if (!_814)\n    {\n        _823 = i.screen_uv.y < _811.cutY;\n    }\n    else\n    {\n        _823 = _814;\n    }\n    if (_823)\n    {\n        discard_fragment();\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _858 = p.x >= lo.x;\n    bool _866;\n    if (_858)\n    {\n        _866 = p.y >= lo.y;\n    }\n    else\n    {\n        _866 = _858;\n    }\n    bool _874;\n    if (_866)\n    {\n        _874 = p.x <= hi.x;\n    }\n    else\n    {\n        _874 = _866;\n    }\n    bool _882;\n    if (_874)\n    {\n        _882 = p.y <= hi.y;\n    }\n    else\n    {\n        _882 = _874;\n    }\n    return _882 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1058 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1068 = _1058 + float3(dot(_1058, _1058.yzx + float3(33.3300018310546875)));\n    return fract((_1068.x + _1068.y) * _1068.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1082 = floor(p);\n    float2 _1085 = fract(p);\n    float2 _1093 = (_1085 * _1085) * (float2(3.0) - (_1085 * 2.0));\n    float2 param = _1082;\n    float2 param_1 = _1082 + float2(1.0, 0.0);\n    float _1104 = _1093.x;\n    float2 param_2 = _1082 + float2(0.0, 1.0);\n    float2 param_3 = _1082 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1104), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1104), _1093.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _891 = float((i % 3) - 1);\n    float2 d = float2(_891, float((i / 3) - 1));\n    bool _899 = _891 != 0.0;\n    bool _905;\n    if (_899)\n    {\n        _905 = d.y != 0.0;\n    }\n    else\n    {\n        _905 = _899;\n    }\n    if (_905 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _968;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _934 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _934;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _934) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _966 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _968 = fast::min(m, _966);\n            }\n            else\n            {\n                _968 = fast::max(m, _966);\n            }\n            m = _968;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1001 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1007 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1001) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1007 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1152 = int(fa_fx_v + 0.5);\n    int t = _1152;\n    int param = _1152;\n    float4 _1156 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1161 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1166 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1173 = int(_1156.x + 0.5);\n    float2 _1176 = _1166.xy;\n    float2 cell = float2(0.0);\n    float2 _1181 = _1161.xy;\n    float2 lo = _1181;\n    float2 _1184 = _1161.zw;\n    float2 hi = _1184;\n    if (_1156.y > 0.5)\n    {\n        float2 _1199 = floor(((uv - _1181) / _1184) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1199;\n        float2 _1206 = _1181 + (_1199 * _1184);\n        lo = _1206;\n        hi = _1206 + _1166.zw;\n    }\n    float2 _1221 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1226 = _1176 * 0.00999999977648258209228515625;\n    float2 _1227 = lo - _1226;\n    float2 _1232 = hi + _1226;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1253 = (_1173 & 1) != 0;\n    if (_1253)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1267 = (_1173 & 2) != 0;\n    if (_1267)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1281 = (_1173 & 4) != 0;\n    if (_1281)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1292 = (_1173 & 8) != 0;\n    if (_1292)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1306 = (_1173 & 16) != 0;\n    if (_1306)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1321 = (_1173 & 32) != 0;\n    if (_1321)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1336 = (_1173 & 64) != 0;\n    if (_1336)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1355 = (_1173 & 128) != 0;\n    if (_1355)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1372 = uv.x >= _1227.x;\n    bool _1380;\n    if (_1372)\n    {\n        _1380 = uv.y >= _1227.y;\n    }\n    else\n    {\n        _1380 = _1372;\n    }\n    bool _1388;\n    if (_1380)\n    {\n        _1388 = uv.x <= _1232.x;\n    }\n    else\n    {\n        _1388 = _1380;\n    }\n    bool _1396;\n    if (_1388)\n    {\n        _1396 = uv.y <= _1232.y;\n    }\n    else\n    {\n        _1396 = _1388;\n    }\n    float _1399;\n    if (_1396)\n    {\n        _1399 = c.w;\n    }\n    else\n    {\n        _1399 = 0.0;\n    }\n    float alpha = _1399;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1227;\n    float2 param_21 = _1232;\n    float _1416 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1173 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1176) / float2(fast::max(_1156.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1321)\n    {\n        float _1458 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1465 = smoothstep(_1458, _1458 + 0.0199999995529651641845703125, n);\n        float _1469 = _1458 + dis_b.x;\n        alpha *= _1465;\n        float3 param_23 = dis_a.xyz;\n        float3 _1489 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1489, float3(((1.0 - smoothstep(_1469, _1469 + 0.0199999995529651641845703125, n)) * _1465) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1336)\n    {\n        float _1528 = ((dot(_1221 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1539 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1545 = smoothstep(_1539, _1539 + 0.0199999995529651641845703125, _1528);\n        float _1549 = _1539 + burn_c.x;\n        alpha *= _1545;\n        float3 _1589 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1593 = scene_rgb(param_24, xform);\n        float3 _1596 = mix(_1589, _1593, float3((((1.0 - smoothstep(_1549, _1549 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1528)) * _1545) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1596;\n        float3 param_25 = burn_a.xyz;\n        float3 _1601 = scene_rgb(param_25, xform);\n        rgb = mix(_1596, _1601, float3(((1.0 - smoothstep(_1549, _1549 + 0.0199999995529651641845703125, _1528)) * _1545) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1267)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1227;\n        float2 param_28 = _1232;\n        float2 param_29 = _1176;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1634 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1634, float3((_1416 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1281)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1653 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1653, float3(flash_a.w));\n    }\n    if (_1292)\n    {\n        float _1686 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1692 = 0.5 * _1686;\n        float3 param_34 = shine_a.xyz;\n        float3 _1710 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1710, float3((1.0 - smoothstep(0.0, _1692, abs(((dot(_1221 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1686, 1.0 + _1692, shine_b.x)))) * shine_a.w));\n    }\n    float _1721 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1355)\n    {\n        float2 _1739 = uv - (shad_b.xy * _1176);\n        float2 param_35 = _1739;\n        float2 param_36 = _1227;\n        float2 param_37 = _1232;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1739 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1176);\n            float2 param_41 = _1227;\n            float2 param_42 = _1232;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1789 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1721;\n        float3 param_43 = shad_a.xyz;\n        float3 _1793 = scene_rgb(param_43, xform);\n        acc = float4(_1793 * _1789, _1789);\n    }\n    if (_1306)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1227;\n        float2 param_46 = _1232;\n        float2 param_47 = _1176;\n        float param_48 = glow_b.x;\n        float _1824 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1721;\n        float3 param_49 = glow_a.xyz;\n        float3 _1828 = scene_rgb(param_49, xform);\n        acc = float4(_1828 * _1824, _1824) + (acc * (1.0 - _1824));\n    }\n    if (_1253)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1227;\n        float2 param_52 = _1232;\n        float2 param_53 = _1176;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1868 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1416)) * outl_a.w) * _1721;\n        float3 param_56 = outl_a.xyz;\n        float3 _1872 = scene_rgb(param_56, xform);\n        acc = float4(_1872 * _1868, _1868) + (acc * (1.0 - _1868));\n    }\n    float4 _1893 = acc;\n    float4 _1897 = float4(rgb * alpha, alpha) + (_1893 * (1.0 - alpha));\n    acc = _1897;\n    float3 _1902;\n    if (_1897.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1902 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1902 = rgb;\n    }\n    return float4(_1902, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _735 [[buffer(1)]], constant fa_material& _811 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2826 = in.params.x > 31.5;\n    if (_2826)\n    {\n        mode -= 32.0;\n    }\n    float _2834 = mode;\n    bool _2836 = _2834 > 15.5;\n    if (_2836)\n    {\n        mode -= 16.0;\n    }\n    float _2844 = mode;\n    bool _2846 = _2844 > 7.5;\n    if (_2846)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2836)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2836)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2908 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2910 = _2908 * in.color;\n                float4 param_6 = _2910;\n                float param_7 = mode;\n                float _2917 = _2910.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2917);\n                if (_735.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2917;\n                    float param_9 = mode;\n                    float4 _2933 = out.frag_color;\n                    float3 _2935 = _2933.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2935.x;\n                    out.frag_color.y = _2935.y;\n                    out.frag_color.z = _2935.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2965 = length(in.uv);\n                    float _2968 = fwidth(_2965);\n                    float _2969 = fast::max(_2968, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2965) / _2969) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2965) / _2969) + 0.5, 0.0, 1.0) * fast::clamp(((_2965 - in.params.y) / _2969) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3009 = fast::clamp(1.0 - _2965, 0.0, 1.0);\n                            cov = (_3009 * _3009) * (3.0 - (2.0 * _3009));\n                        }\n                    }\n                    float3 _3018;\n                    if (_2836)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3018 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3018 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3018, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735.fx_emit.w > 0.5)\n    {\n        float3 e = _735.fx_emit.xyz;\n        if (_735.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _735.fx_emit_uv.xy) + _735.fx_emit_uv.zw)).xyz;\n            float param_13 = _735.fx_emit.w - 2.0;\n            float3 _3073 = fa_tex_fix(param_12, param_13);\n            e *= _3073;\n        }\n        float4 _3077 = out.frag_color;\n        float3 _3079 = _3077.xyz + e;\n        out.frag_color.x = _3079.x;\n        out.frag_color.y = _3079.y;\n        out.frag_color.z = _3079.z;\n    }\n    float param_14 = mode;\n    float4 _3411 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _735, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3411 };\n    fragment0(param_15, param_16, _811);\n    _3411 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2826)\n    {\n        float4 _3112 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3117 = scene_rgb(param_18, in.xform);\n        float3 _3121 = mix(_3112.xyz, _3117, float3(in.color2.w));\n        out.frag_color.x = _3121.x;\n        out.frag_color.y = _3121.y;\n        out.frag_color.z = _3121.z;\n    }\n    if (_2846)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3144 = _735.fog_col.w > 0.0;\n    bool _3151;\n    if (!_3144)\n    {\n        _3151 = _735.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3151 = _3144;\n    }\n    if (_3151)\n    {\n        float3 _3165 = float3(in.world_xy, in.world_z) - _735.fog_eye.xyz;\n        float _3171 = dot(_3165, _735.fog_c.xyz);\n        bool _3175 = _735.fog_c.w > 0.5;\n        float _3176;\n        if (_3175)\n        {\n            _3176 = _3171;\n        }\n        else\n        {\n            _3176 = length(_3165);\n        }\n        float _3188 = _3176 - _735.fog_b.x;\n        if (_3188 > 0.0)\n        {\n            float _3197 = _735.fog_col.w * _3188;\n            float tau = _3197 * _3197;\n            if (_735.fog_b.y > 0.0)\n            {\n                float _3213;\n                if (_3175)\n                {\n                    _3213 = in.world_xy.y - (_735.fog_c.y * _3171);\n                }\n                else\n                {\n                    _3213 = _735.fog_eye.y;\n                }\n                float _3234 = mix(_3213, in.world_xy.y, fast::clamp(_735.fog_b.x / _3176, 0.0, 1.0));\n                float _3238 = in.world_xy.y - _3234;\n                float _3243 = _3234 - _735.fog_b.z;\n                float _3248 = in.world_xy.y - _735.fog_b.z;\n                bool _3251 = _3243 <= 0.0;\n                bool _3252 = !_3251;\n                bool _3258;\n                if (_3252)\n                {\n                    _3258 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3258 = _3251;\n                }\n                float _3259;\n                if (_3258)\n                {\n                    _3259 = _735.fog_b.y;\n                }\n                else\n                {\n                    _3259 = _735.fog_b.y * exp(-fast::min(_735.fog_b.w * _3243, 80.0));\n                }\n                bool _3286;\n                if (_3252)\n                {\n                    _3286 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3286 = _3251;\n                }\n                float _3287;\n                if (_3286)\n                {\n                    _3287 = _735.fog_b.y * _3243;\n                }\n                else\n                {\n                    _3287 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3243, 80.0)))) / _735.fog_b.w;\n                }\n                bool _3312 = _3248 <= 0.0;\n                bool _3319;\n                if (!_3312)\n                {\n                    _3319 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3319 = _3312;\n                }\n                float _3320;\n                if (_3319)\n                {\n                    _3320 = _735.fog_b.y * _3248;\n                }\n                else\n                {\n                    _3320 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3248, 80.0)))) / _735.fog_b.w;\n                }\n                float _3347;\n                if (abs(_3238) < 0.001000000047497451305389404296875)\n                {\n                    _3347 = _3259;\n                }\n                else\n                {\n                    _3347 = (_3320 - _3287) / _3238;\n                }\n                tau += (_3188 * fast::max(_3347, 0.0));\n            }\n            float4 _3370 = out.frag_color;\n            float3 _3378 = mix(_3370.xyz, _735.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3378.x;\n            out.frag_color.y = _3378.y;\n            out.frag_color.z = _3378.z;\n        }\n    }\n    return out;\n}\n\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_811",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float cut;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float cutY;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread const QuadSurface& s, constant fa_material& _217)\n{\n    bool _220 = i.screen_uv.x < _217.cut;\n    bool _229;\n    if (!_220)\n    {\n        _229 = i.screen_uv.y < _217.cutY;\n    }\n    else\n    {\n        _229 = _220;\n    }\n    if (_229)\n    {\n        discard_fragment();\n    }\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], constant fa_material& _217 [[buffer(5)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _245 = tex.sample(smp, in.uv);\n    float3 param = _245.xyz;\n    float param_1 = in.xform.y;\n    float3 _256 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_256, _245.w) * in.color;\n    float param_2 = 0.0;\n    float4 _312 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _312 };\n    fragment0(param_3, param_4, _217);\n    _312 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_217",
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
