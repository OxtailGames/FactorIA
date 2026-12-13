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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _691 = tex.sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _735, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1949 = (world_xy * _735.gi_xf.xy) + _735.gi_xf.zw;\n    float4 _1956 = fx_gi_tex.sample(light_smp, _1949, level(0.0));\n    float _1959 = _1949.x;\n    bool _1960 = _1959 >= 0.0;\n    bool _1966;\n    if (_1960)\n    {\n        _1966 = _1949.y >= 0.0;\n    }\n    else\n    {\n        _1966 = _1960;\n    }\n    bool _1972;\n    if (_1966)\n    {\n        _1972 = _1959 <= 1.0;\n    }\n    else\n    {\n        _1972 = _1966;\n    }\n    bool _1978;\n    if (_1972)\n    {\n        _1978 = _1949.y <= 1.0;\n    }\n    else\n    {\n        _1978 = _1972;\n    }\n    bool _1985;\n    if (_1978)\n    {\n        _1985 = _1956.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _1985 = _1978;\n    }\n    float3 _1986;\n    if (_1985)\n    {\n        _1986 = (_1956.xyz / float3(_1956.w)) * _735.gi_p.x;\n    }\n    else\n    {\n        _1986 = float3(0.0);\n    }\n    return _1986;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _182 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = precise::atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = fast::min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = precise::atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = fast::min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    float2 c = float2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = fast::clamp(_576, float2(0.001953125), float2(0.998046875));\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _735, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_735.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _735.light_cookie[i];\n    float4 param_1 = _735.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1923 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1923.xy, level(0.0));\n    return cookie_value(param_3) * _1923.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2008 = _735.lit.y > 0.5;\n    if (_2008)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _735.normal_uv.xy) + _735.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2032 = fa_tex_fix(param, param_1);\n        float3 _2035 = (_2032 * 2.0) - float3(1.0);\n        float _2042 = cos(params.y);\n        float _2044 = sin(params.y);\n        n = fast::normalize(float3((float2(_2042, _2044) * _2035.x) + ((float2(-_2044, _2042) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2035.y), fast::max(_2035.z, 0.0500000007450580596923828125)));\n    }\n    bool _2077 = !_2008;\n    bool _2083;\n    if (_2077)\n    {\n        _2083 = _735.lit.z > 0.5;\n    }\n    else\n    {\n        _2083 = _2077;\n    }\n    float3 _2086;\n    if (_2083)\n    {\n        _2086 = _735.flat_ambient.xyz;\n    }\n    else\n    {\n        _2086 = _735.ambient.xyz;\n    }\n    float3 total = _2086;\n    if (_735.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_735, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2111;\n    if (_2083)\n    {\n        _2111 = _735.lit.z < 1.5;\n    }\n    else\n    {\n        _2111 = _2083;\n    }\n    if (_2111)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _735.light_map.xy), level(0.0)).xyz * _735.light_map.z);\n    }\n    float3 l;\n    float _2237;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2148;\n        if (!_2083)\n        {\n            _2148 = float(i) >= _735.lit.x;\n        }\n        else\n        {\n            _2148 = _2083;\n        }\n        if (_2148)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            l = _735.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2174 = _735.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2174) / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            float3 _2193 = float3(_2174, _735.light_pos[i].z);\n            l = _2193 / float3(fast::max(length(_2193), 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _735.light_shadow_v[i].x;\n                float param_3 = _735.light_shadow_v[i].y;\n                float2 param_4 = -_2174;\n                float param_5 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2174;\n            att *= cookie_att(param_6, param_7, _735, fx_cookie_tex, light_smp);\n        }\n        if (_2008)\n        {\n            _2237 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2237 = 1.0;\n        }\n        total += (_735.light_color[i].xyz * (att * _2237));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2487 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2491 = uv * _2487;\n    float _2497 = _2487.x;\n    float _2499 = _2487.y;\n    float _2501 = fast::clamp(shape_rs.x, 0.0, fast::min(_2497, _2499));\n    float2 _2512 = (abs(_2491) - _2487) + float2(_2501);\n    float d = (length(fast::max(_2512, float2(0.0))) + fast::min(fast::max(_2512.x, _2512.y), 0.0)) - _2501;\n    float ax = params.y;\n    bool _2533 = params.y > 15.0;\n    if (_2533)\n    {\n        ax -= 20.0;\n    }\n    float _2544;\n    if (ax <= (-1.5))\n    {\n        _2544 = (-2.0) - ax;\n    }\n    else\n    {\n        _2544 = 0.0;\n    }\n    if (_2544 > 0.0)\n    {\n        float _2558 = _2544 * 0.5;\n        d = abs(d + _2558) - _2558;\n    }\n    float _2566 = fwidth(d);\n    float _2567 = fast::max(_2566, 9.9999997473787516355514526367188e-05);\n    float _2577 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2567)), 0.0, 1.0);\n    float _2582;\n    if (shape_rs.y > _2567)\n    {\n        _2582 = (_2577 * _2577) * (3.0 - (2.0 * _2577));\n    }\n    else\n    {\n        _2582 = _2577;\n    }\n    float4 c = color;\n    bool _2602 = (_2544 <= 0.0) && (ax > (-0.5));\n    if (_2602)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2617 = cos(ax);\n            float _2619 = sin(ax);\n            g = ((dot(_2491, float2(_2617, _2619)) / fast::max((abs(_2617) * _2497) + (abs(_2619) * _2499), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2533)\n        {\n            float4 _2662 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2662;\n            float3 param = _2662.xyz;\n            float param_1 = xform.y;\n            float3 _2669 = fa_tex_fix(param, param_1);\n            float4 _3511 = c;\n            _3511.x = _2669.x;\n            _3511.y = _2669.y;\n            _3511.z = _2669.z;\n            c = _3511;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2681 = scene_rgb(param_2, xform);\n            float4 _2706 = mix(float4(color.xyz * color.w, color.w), float4(_2681 * color2.w, color2.w), float4(g));\n            float _2708 = _2706.w;\n            float3 _2710;\n            if (_2708 > 9.9999997473787516355514526367188e-06)\n            {\n                _2710 = _2706.xyz / float3(_2708);\n            }\n            else\n            {\n                _2710 = color.xyz;\n            }\n            c = float4(_2710, _2708);\n        }\n    }\n    float4 _3520 = c;\n    _3520.w = _3520.w * _2582;\n    c = _3520;\n    if (_2602 || (shape_rs.y > 0.0))\n    {\n        float _2751 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2760 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2760 + float3(_2751 * 0.0039215688593685626983642578125);\n            float3 _2766 = fa_srgb_to_linear(param_4);\n            float4 _3523 = c;\n            _3523.x = _2766.x;\n            _3523.y = _2766.y;\n            _3523.z = _2766.z;\n            c = _3523;\n        }\n        else\n        {\n            float4 _2776 = c;\n            float3 _2779 = _2776.xyz + float3(_2751 * 0.0039215688593685626983642578125);\n            float4 _3530 = _2776;\n            _3530.x = _2779.x;\n            _3530.y = _2779.y;\n            _3530.z = _2779.z;\n            c = _3530;\n        }\n        float4 _3535 = c;\n        _3535.w = fast::clamp(_3535.w + ((_2751 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3535.w)), 0.0, 1.0);\n        c = _3535;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _735, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2274 = float2(_735.fx_rim_uv.x, 0.0);\n    float4 _2276 = tex.sample(smp, (uv - _2274));\n    float _2277 = _2276.w;\n    float4 _2287 = tex.sample(smp, (uv + _2274));\n    float _2288 = _2287.w;\n    float2 _2296 = float2(0.0, _735.fx_rim_uv.y);\n    float4 _2298 = tex.sample(smp, (uv - _2296));\n    float _2299 = _2298.w;\n    float4 _2309 = tex.sample(smp, (uv + _2296));\n    float _2310 = _2309.w;\n    float _2325 = _2277 - _2288;\n    float _2328 = _2310 - _2299;\n    float _2338 = cos(params.y);\n    float _2340 = sin(params.y);\n    float2 _2366 = ((float2(_2338, _2340) * _2325) + ((float2(-_2340, _2338) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2328)) / float2(fast::max(length(float2(_2325, _2328)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_735.light_pos[i].w < 0.0)\n        {\n            to_l = _735.light_pos[i].xy / float2(fast::max(length(_735.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2412 = _735.light_pos[i].xy - world_xy;\n            float _2415 = length(_2412);\n            att = powr(fast::clamp(1.0 - (_2415 / fast::max(_735.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _735.light_color[i].w);\n            to_l = _2412 / float2(fast::max(_2415, 9.9999997473787516355514526367188e-05));\n            if (_735.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _735.light_shadow_v[i].x;\n                float param_1 = _735.light_shadow_v[i].y;\n                float2 param_2 = -_2412;\n                float param_3 = _735.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2412;\n            att *= cookie_att(param_4, param_5, _735, fx_cookie_tex, light_smp);\n        }\n        sum += (_735.light_color[i].xyz * (att * fast::max(dot(_2366, to_l), 0.0)));\n    }\n    return (sum * _735.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2277, _2288), fast::min(_2299, _2310))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _735)\n{\n    float2 _741 = gl_FragCoord.xy * _735.fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, mix(_745, 1.0 - _745, _735.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _735, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _735), _735.fa_time.x, base_mode, float4(0.0), _795 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread const QuadSurface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _838 = p.x >= lo.x;\n    bool _846;\n    if (_838)\n    {\n        _846 = p.y >= lo.y;\n    }\n    else\n    {\n        _846 = _838;\n    }\n    bool _854;\n    if (_846)\n    {\n        _854 = p.x <= hi.x;\n    }\n    else\n    {\n        _854 = _846;\n    }\n    bool _862;\n    if (_854)\n    {\n        _862 = p.y <= hi.y;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    return _862 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1038 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1048 = _1038 + float3(dot(_1038, _1038.yzx + float3(33.3300018310546875)));\n    return fract((_1048.x + _1048.y) * _1048.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1062 = floor(p);\n    float2 _1065 = fract(p);\n    float2 _1073 = (_1065 * _1065) * (float2(3.0) - (_1065 * 2.0));\n    float2 param = _1062;\n    float2 param_1 = _1062 + float2(1.0, 0.0);\n    float _1084 = _1073.x;\n    float2 param_2 = _1062 + float2(0.0, 1.0);\n    float2 param_3 = _1062 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1084), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1084), _1073.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _871 = float((i % 3) - 1);\n    float2 d = float2(_871, float((i / 3) - 1));\n    bool _879 = _871 != 0.0;\n    bool _885;\n    if (_879)\n    {\n        _885 = d.y != 0.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    if (_885 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _948;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _914 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _914;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _914) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _946 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _948 = fast::min(m, _946);\n            }\n            else\n            {\n                _948 = fast::max(m, _946);\n            }\n            m = _948;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _981 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _987 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _981) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_987 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1132 = int(fa_fx_v + 0.5);\n    int t = _1132;\n    int param = _1132;\n    float4 _1136 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1141 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1146 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1153 = int(_1136.x + 0.5);\n    float2 _1156 = _1146.xy;\n    float2 cell = float2(0.0);\n    float2 _1161 = _1141.xy;\n    float2 lo = _1161;\n    float2 _1164 = _1141.zw;\n    float2 hi = _1164;\n    if (_1136.y > 0.5)\n    {\n        float2 _1179 = floor(((uv - _1161) / _1164) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1179;\n        float2 _1186 = _1161 + (_1179 * _1164);\n        lo = _1186;\n        hi = _1186 + _1146.zw;\n    }\n    float2 _1201 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1206 = _1156 * 0.00999999977648258209228515625;\n    float2 _1207 = lo - _1206;\n    float2 _1212 = hi + _1206;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1233 = (_1153 & 1) != 0;\n    if (_1233)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1247 = (_1153 & 2) != 0;\n    if (_1247)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1261 = (_1153 & 4) != 0;\n    if (_1261)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1272 = (_1153 & 8) != 0;\n    if (_1272)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1286 = (_1153 & 16) != 0;\n    if (_1286)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1301 = (_1153 & 32) != 0;\n    if (_1301)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1316 = (_1153 & 64) != 0;\n    if (_1316)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1335 = (_1153 & 128) != 0;\n    if (_1335)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1352 = uv.x >= _1207.x;\n    bool _1360;\n    if (_1352)\n    {\n        _1360 = uv.y >= _1207.y;\n    }\n    else\n    {\n        _1360 = _1352;\n    }\n    bool _1368;\n    if (_1360)\n    {\n        _1368 = uv.x <= _1212.x;\n    }\n    else\n    {\n        _1368 = _1360;\n    }\n    bool _1376;\n    if (_1368)\n    {\n        _1376 = uv.y <= _1212.y;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    float _1379;\n    if (_1376)\n    {\n        _1379 = c.w;\n    }\n    else\n    {\n        _1379 = 0.0;\n    }\n    float alpha = _1379;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1207;\n    float2 param_21 = _1212;\n    float _1396 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1153 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1156) / float2(fast::max(_1136.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1301)\n    {\n        float _1438 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1445 = smoothstep(_1438, _1438 + 0.0199999995529651641845703125, n);\n        float _1449 = _1438 + dis_b.x;\n        alpha *= _1445;\n        float3 param_23 = dis_a.xyz;\n        float3 _1469 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1469, float3(((1.0 - smoothstep(_1449, _1449 + 0.0199999995529651641845703125, n)) * _1445) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1316)\n    {\n        float _1508 = ((dot(_1201 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1519 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1525 = smoothstep(_1519, _1519 + 0.0199999995529651641845703125, _1508);\n        float _1529 = _1519 + burn_c.x;\n        alpha *= _1525;\n        float3 _1569 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1573 = scene_rgb(param_24, xform);\n        float3 _1576 = mix(_1569, _1573, float3((((1.0 - smoothstep(_1529, _1529 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1508)) * _1525) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1576;\n        float3 param_25 = burn_a.xyz;\n        float3 _1581 = scene_rgb(param_25, xform);\n        rgb = mix(_1576, _1581, float3(((1.0 - smoothstep(_1529, _1529 + 0.0199999995529651641845703125, _1508)) * _1525) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1247)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1207;\n        float2 param_28 = _1212;\n        float2 param_29 = _1156;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1614 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1614, float3((_1396 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1261)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1633 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1633, float3(flash_a.w));\n    }\n    if (_1272)\n    {\n        float _1666 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1672 = 0.5 * _1666;\n        float3 param_34 = shine_a.xyz;\n        float3 _1690 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1690, float3((1.0 - smoothstep(0.0, _1672, abs(((dot(_1201 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1666, 1.0 + _1672, shine_b.x)))) * shine_a.w));\n    }\n    float _1701 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1335)\n    {\n        float2 _1719 = uv - (shad_b.xy * _1156);\n        float2 param_35 = _1719;\n        float2 param_36 = _1207;\n        float2 param_37 = _1212;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1719 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1156);\n            float2 param_41 = _1207;\n            float2 param_42 = _1212;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1769 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1701;\n        float3 param_43 = shad_a.xyz;\n        float3 _1773 = scene_rgb(param_43, xform);\n        acc = float4(_1773 * _1769, _1769);\n    }\n    if (_1286)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1207;\n        float2 param_46 = _1212;\n        float2 param_47 = _1156;\n        float param_48 = glow_b.x;\n        float _1804 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1701;\n        float3 param_49 = glow_a.xyz;\n        float3 _1808 = scene_rgb(param_49, xform);\n        acc = float4(_1808 * _1804, _1804) + (acc * (1.0 - _1804));\n    }\n    if (_1233)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1207;\n        float2 param_52 = _1212;\n        float2 param_53 = _1156;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1848 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1396)) * outl_a.w) * _1701;\n        float3 param_56 = outl_a.xyz;\n        float3 _1852 = scene_rgb(param_56, xform);\n        acc = float4(_1852 * _1848, _1848) + (acc * (1.0 - _1848));\n    }\n    float4 _1873 = acc;\n    float4 _1877 = float4(rgb * alpha, alpha) + (_1873 * (1.0 - alpha));\n    acc = _1877;\n    float3 _1882;\n    if (_1877.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1882 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1882 = rgb;\n    }\n    return float4(_1882, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _735 [[buffer(1)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2806 = in.params.x > 31.5;\n    if (_2806)\n    {\n        mode -= 32.0;\n    }\n    float _2814 = mode;\n    bool _2816 = _2814 > 15.5;\n    if (_2816)\n    {\n        mode -= 16.0;\n    }\n    float _2824 = mode;\n    bool _2826 = _2824 > 7.5;\n    if (_2826)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2816)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2816)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2888 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2890 = _2888 * in.color;\n                float4 param_6 = _2890;\n                float param_7 = mode;\n                float _2897 = _2890.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2897);\n                if (_735.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2897;\n                    float param_9 = mode;\n                    float4 _2913 = out.frag_color;\n                    float3 _2915 = _2913.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2915.x;\n                    out.frag_color.y = _2915.y;\n                    out.frag_color.z = _2915.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2945 = length(in.uv);\n                    float _2948 = fwidth(_2945);\n                    float _2949 = fast::max(_2948, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2945) / _2949) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2945) / _2949) + 0.5, 0.0, 1.0) * fast::clamp(((_2945 - in.params.y) / _2949) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _2989 = fast::clamp(1.0 - _2945, 0.0, 1.0);\n                            cov = (_2989 * _2989) * (3.0 - (2.0 * _2989));\n                        }\n                    }\n                    float3 _2998;\n                    if (_2816)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _2998 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _735, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _2998 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_2998, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735.fx_emit.w > 0.5)\n    {\n        float3 e = _735.fx_emit.xyz;\n        if (_735.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _735.fx_emit_uv.xy) + _735.fx_emit_uv.zw)).xyz;\n            float param_13 = _735.fx_emit.w - 2.0;\n            float3 _3053 = fa_tex_fix(param_12, param_13);\n            e *= _3053;\n        }\n        float4 _3057 = out.frag_color;\n        float3 _3059 = _3057.xyz + e;\n        out.frag_color.x = _3059.x;\n        out.frag_color.y = _3059.y;\n        out.frag_color.z = _3059.z;\n    }\n    float param_14 = mode;\n    float4 _3391 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _735, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3391 };\n    fragment0(param_15, param_16);\n    _3391 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2806)\n    {\n        float4 _3092 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3097 = scene_rgb(param_18, in.xform);\n        float3 _3101 = mix(_3092.xyz, _3097, float3(in.color2.w));\n        out.frag_color.x = _3101.x;\n        out.frag_color.y = _3101.y;\n        out.frag_color.z = _3101.z;\n    }\n    if (_2826)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3124 = _735.fog_col.w > 0.0;\n    bool _3131;\n    if (!_3124)\n    {\n        _3131 = _735.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3131 = _3124;\n    }\n    if (_3131)\n    {\n        float3 _3145 = float3(in.world_xy, in.world_z) - _735.fog_eye.xyz;\n        float _3151 = dot(_3145, _735.fog_c.xyz);\n        bool _3155 = _735.fog_c.w > 0.5;\n        float _3156;\n        if (_3155)\n        {\n            _3156 = _3151;\n        }\n        else\n        {\n            _3156 = length(_3145);\n        }\n        float _3168 = _3156 - _735.fog_b.x;\n        if (_3168 > 0.0)\n        {\n            float _3177 = _735.fog_col.w * _3168;\n            float tau = _3177 * _3177;\n            if (_735.fog_b.y > 0.0)\n            {\n                float _3193;\n                if (_3155)\n                {\n                    _3193 = in.world_xy.y - (_735.fog_c.y * _3151);\n                }\n                else\n                {\n                    _3193 = _735.fog_eye.y;\n                }\n                float _3214 = mix(_3193, in.world_xy.y, fast::clamp(_735.fog_b.x / _3156, 0.0, 1.0));\n                float _3218 = in.world_xy.y - _3214;\n                float _3223 = _3214 - _735.fog_b.z;\n                float _3228 = in.world_xy.y - _735.fog_b.z;\n                bool _3231 = _3223 <= 0.0;\n                bool _3232 = !_3231;\n                bool _3238;\n                if (_3232)\n                {\n                    _3238 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3238 = _3231;\n                }\n                float _3239;\n                if (_3238)\n                {\n                    _3239 = _735.fog_b.y;\n                }\n                else\n                {\n                    _3239 = _735.fog_b.y * exp(-fast::min(_735.fog_b.w * _3223, 80.0));\n                }\n                bool _3266;\n                if (_3232)\n                {\n                    _3266 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3266 = _3231;\n                }\n                float _3267;\n                if (_3266)\n                {\n                    _3267 = _735.fog_b.y * _3223;\n                }\n                else\n                {\n                    _3267 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3223, 80.0)))) / _735.fog_b.w;\n                }\n                bool _3292 = _3228 <= 0.0;\n                bool _3299;\n                if (!_3292)\n                {\n                    _3299 = _735.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3299 = _3292;\n                }\n                float _3300;\n                if (_3299)\n                {\n                    _3300 = _735.fog_b.y * _3228;\n                }\n                else\n                {\n                    _3300 = (_735.fog_b.y * (1.0 - exp(-fast::min(_735.fog_b.w * _3228, 80.0)))) / _735.fog_b.w;\n                }\n                float _3327;\n                if (abs(_3218) < 0.001000000047497451305389404296875)\n                {\n                    _3327 = _3239;\n                }\n                else\n                {\n                    _3327 = (_3300 - _3267) / _3218;\n                }\n                tau += (_3168 * fast::max(_3327, 0.0));\n            }\n            float4 _3350 = out.frag_color;\n            float3 _3358 = mix(_3350.xyz, _735.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3358.x;\n            out.frag_color.y = _3358.y;\n            out.frag_color.z = _3358.z;\n        }\n    }\n    return out;\n}\n\n",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _131)\n{\n    float2 _138 = gl_FragCoord.xy * _131.fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, mix(_144, 1.0 - _144, _131.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _131, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _131), _131.fa_time.x, base_mode, float4(0.0), _200 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread const QuadSurface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _131 [[buffer(1)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _225 = tex.sample(smp, in.uv);\n    float3 param = _225.xyz;\n    float param_1 = in.xform.y;\n    float3 _236 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_236, _225.w) * in.color;\n    float param_2 = 0.0;\n    float4 _292 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _131, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _292 };\n    fragment0(param_3, param_4);\n    _292 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
