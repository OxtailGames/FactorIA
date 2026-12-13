{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [
    "amount",
    "dx",
    "dy"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _174 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _174;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float amount;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float dx;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float dy;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _694 = tex.sample(smp, p);\n    float3 param = _694.xyz;\n    float param_1 = xform.y;\n    float3 _704 = fa_tex_fix(param, param_1);\n    return float4(_704, _694.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _733, sampler light_smp, thread float2& world_xy, texture2d<float> fx_gi_tex)\n{\n    float2 _2017 = (world_xy * _733.gi_xf.xy) + _733.gi_xf.zw;\n    float4 _2024 = fx_gi_tex.sample(light_smp, _2017, level(0.0));\n    float _2027 = _2017.x;\n    bool _2028 = _2027 >= 0.0;\n    bool _2034;\n    if (_2028)\n    {\n        _2034 = _2017.y >= 0.0;\n    }\n    else\n    {\n        _2034 = _2028;\n    }\n    bool _2040;\n    if (_2034)\n    {\n        _2040 = _2027 <= 1.0;\n    }\n    else\n    {\n        _2040 = _2034;\n    }\n    bool _2046;\n    if (_2040)\n    {\n        _2046 = _2017.y <= 1.0;\n    }\n    else\n    {\n        _2046 = _2040;\n    }\n    bool _2053;\n    if (_2046)\n    {\n        _2053 = _2024.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2053 = _2046;\n    }\n    float3 _2054;\n    if (_2053)\n    {\n        _2054 = (_2024.xyz / float3(_2024.w)) * _733.gi_p.x;\n    }\n    else\n    {\n        _2054 = float3(0.0);\n    }\n    return _2054;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _185 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_185.x * 255.0) + 0.5) * 256.0) + floor((_185.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0 * floor(_287 * 0.0009765625));\n    float _300 = _297 + 1.0;\n    float i1 = _300;\n    if (_300 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _287);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _337 = length(d);\n    float result = 1.0;\n    if (_337 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _348 = precise::atan2(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0)\n        {\n            _351 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875;\n        float _370 = fast::min((size * 10.0) / _337, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0 * floor(_396 * 0.0009765625));\n            float _410 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _442 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _337)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _466 = 1.0 - (0.800000011920928955078125 * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _222 = precise::atan2(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0)\n    {\n        _225 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875;\n    float _242 = fast::min(floor(_237), 1023.0);\n    float _249 = _242 + 1.0;\n    float i1 = _249;\n    if (_249 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _209) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _209) + 0.5, 0.0, 1.0), _237 - _242);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _547 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5;\n    float2 c = float2(_551, 0.5 - _547.y);\n    bool _559 = _551 >= 0.0;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    float2 _579 = c;\n    float2 _584 = fast::clamp(_579, float2(0.001953125), float2(0.998046875));\n    c = _584;\n    return float3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _733, sampler light_smp, texture2d<float> fx_cookie_tex)\n{\n    if (_733.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _733.light_cookie[i];\n    float4 param_1 = _733.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1992 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1992.xy, level(0.0));\n    return cookie_value(param_3) * _1992.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, constant quad_fs_params& _733, sampler light_smp, thread float4& gl_FragCoord, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2076 = _733.lit.y > 0.5;\n    if (_2076)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _733.normal_uv.xy) + _733.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2100 = fa_tex_fix(param, param_1);\n        float3 _2103 = (_2100 * 2.0) - float3(1.0);\n        float _2110 = cos(params.y);\n        float _2112 = sin(params.y);\n        n = fast::normalize(float3((float2(_2110, _2112) * _2103.x) + ((float2(-_2112, _2110) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2103.y), fast::max(_2103.z, 0.0500000007450580596923828125)));\n    }\n    bool _2145 = !_2076;\n    bool _2151;\n    if (_2145)\n    {\n        _2151 = _733.lit.z > 0.5;\n    }\n    else\n    {\n        _2151 = _2145;\n    }\n    float3 _2154;\n    if (_2151)\n    {\n        _2154 = _733.flat_ambient.xyz;\n    }\n    else\n    {\n        _2154 = _733.ambient.xyz;\n    }\n    float3 total = _2154;\n    if (_733.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_733, light_smp, world_xy, fx_gi_tex);\n    }\n    bool _2179;\n    if (_2151)\n    {\n        _2179 = _733.lit.z < 1.5;\n    }\n    else\n    {\n        _2179 = _2151;\n    }\n    if (_2179)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _733.light_map.xy), level(0.0)).xyz * _733.light_map.z);\n    }\n    float3 l;\n    float _2305;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2216;\n        if (!_2151)\n        {\n            _2216 = float(i) >= _733.lit.x;\n        }\n        else\n        {\n            _2216 = _2151;\n        }\n        if (_2216)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_733.light_pos[i].w < 0.0)\n        {\n            l = _733.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2242 = _733.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2242) / fast::max(_733.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _733.light_color[i].w);\n            float3 _2261 = float3(_2242, _733.light_pos[i].z);\n            l = _2261 / float3(fast::max(length(_2261), 9.9999997473787516355514526367188e-05));\n            if (_733.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _733.light_shadow_v[i].x;\n                float param_3 = _733.light_shadow_v[i].y;\n                float2 param_4 = -_2242;\n                float param_5 = _733.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2242;\n            att *= cookie_att(param_6, param_7, _733, light_smp, fx_cookie_tex);\n        }\n        if (_2076)\n        {\n            _2305 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2305 = 1.0;\n        }\n        total += (_733.light_color[i].xyz * (att * _2305));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2555 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2559 = uv * _2555;\n    float _2565 = _2555.x;\n    float _2567 = _2555.y;\n    float _2569 = fast::clamp(shape_rs.x, 0.0, fast::min(_2565, _2567));\n    float2 _2580 = (abs(_2559) - _2555) + float2(_2569);\n    float d = (length(fast::max(_2580, float2(0.0))) + fast::min(fast::max(_2580.x, _2580.y), 0.0)) - _2569;\n    float ax = params.y;\n    bool _2601 = params.y > 15.0;\n    if (_2601)\n    {\n        ax -= 20.0;\n    }\n    float _2612;\n    if (ax <= (-1.5))\n    {\n        _2612 = (-2.0) - ax;\n    }\n    else\n    {\n        _2612 = 0.0;\n    }\n    if (_2612 > 0.0)\n    {\n        float _2626 = _2612 * 0.5;\n        d = abs(d + _2626) - _2626;\n    }\n    float _2634 = fwidth(d);\n    float _2635 = fast::max(_2634, 9.9999997473787516355514526367188e-05);\n    float _2645 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2635)), 0.0, 1.0);\n    float _2650;\n    if (shape_rs.y > _2635)\n    {\n        _2650 = (_2645 * _2645) * (3.0 - (2.0 * _2645));\n    }\n    else\n    {\n        _2650 = _2645;\n    }\n    float4 c = color;\n    bool _2670 = (_2612 <= 0.0) && (ax > (-0.5));\n    if (_2670)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2685 = cos(ax);\n            float _2687 = sin(ax);\n            g = ((dot(_2559, float2(_2685, _2687)) / fast::max((abs(_2685) * _2565) + (abs(_2687) * _2567), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2601)\n        {\n            float4 _2730 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2730;\n            float3 param = _2730.xyz;\n            float param_1 = xform.y;\n            float3 _2737 = fa_tex_fix(param, param_1);\n            float4 _3582 = c;\n            _3582.x = _2737.x;\n            _3582.y = _2737.y;\n            _3582.z = _2737.z;\n            c = _3582;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2749 = scene_rgb(param_2, xform);\n            float4 _2774 = mix(float4(color.xyz * color.w, color.w), float4(_2749 * color2.w, color2.w), float4(g));\n            float _2776 = _2774.w;\n            float3 _2778;\n            if (_2776 > 9.9999997473787516355514526367188e-06)\n            {\n                _2778 = _2774.xyz / float3(_2776);\n            }\n            else\n            {\n                _2778 = color.xyz;\n            }\n            c = float4(_2778, _2776);\n        }\n    }\n    float4 _3591 = c;\n    _3591.w = _3591.w * _2650;\n    c = _3591;\n    if (_2670 || (shape_rs.y > 0.0))\n    {\n        float _2819 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2828 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2828 + float3(_2819 * 0.0039215688593685626983642578125);\n            float3 _2834 = fa_srgb_to_linear(param_4);\n            float4 _3594 = c;\n            _3594.x = _2834.x;\n            _3594.y = _2834.y;\n            _3594.z = _2834.z;\n            c = _3594;\n        }\n        else\n        {\n            float4 _2844 = c;\n            float3 _2847 = _2844.xyz + float3(_2819 * 0.0039215688593685626983642578125);\n            float4 _3601 = _2844;\n            _3601.x = _2847.x;\n            _3601.y = _2847.y;\n            _3601.z = _2847.z;\n            c = _3601;\n        }\n        float4 _3606 = c;\n        _3606.w = fast::clamp(_3606.w + ((_2819 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3606.w)), 0.0, 1.0);\n        c = _3606;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _733, sampler light_smp, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, thread float2& params)\n{\n    float2 _2342 = float2(_733.fx_rim_uv.x, 0.0);\n    float4 _2344 = tex.sample(smp, (uv - _2342));\n    float _2345 = _2344.w;\n    float4 _2355 = tex.sample(smp, (uv + _2342));\n    float _2356 = _2355.w;\n    float2 _2364 = float2(0.0, _733.fx_rim_uv.y);\n    float4 _2366 = tex.sample(smp, (uv - _2364));\n    float _2367 = _2366.w;\n    float4 _2377 = tex.sample(smp, (uv + _2364));\n    float _2378 = _2377.w;\n    float _2393 = _2345 - _2356;\n    float _2396 = _2378 - _2367;\n    float _2406 = cos(params.y);\n    float _2408 = sin(params.y);\n    float2 _2434 = ((float2(_2406, _2408) * _2393) + ((float2(-_2408, _2406) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2396)) / float2(fast::max(length(float2(_2393, _2396)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _733.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_733.light_pos[i].w < 0.0)\n        {\n            to_l = _733.light_pos[i].xy / float2(fast::max(length(_733.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2480 = _733.light_pos[i].xy - world_xy;\n            float _2483 = length(_2480);\n            att = powr(fast::clamp(1.0 - (_2483 / fast::max(_733.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _733.light_color[i].w);\n            to_l = _2480 / float2(fast::max(_2483, 9.9999997473787516355514526367188e-05));\n            if (_733.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _733.light_shadow_v[i].x;\n                float param_1 = _733.light_shadow_v[i].y;\n                float2 param_2 = -_2480;\n                float param_3 = _733.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2480;\n            att *= cookie_att(param_4, param_5, _733, light_smp, fx_cookie_tex);\n        }\n        sum += (_733.light_color[i].xyz * (att * fast::max(dot(_2434, to_l), 0.0)));\n    }\n    return (sum * _733.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2345, _2356), fast::min(_2367, _2378))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(constant quad_fs_params& _733, thread float4& gl_FragCoord)\n{\n    float2 _784 = gl_FragCoord.xy * _733.fa_target.xy;\n    float _788 = _784.y;\n    return float2(_784.x, mix(_788, 1.0 - _788, _733.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, constant quad_fs_params& _733, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _824 = base_mode < 0.5;\n    bool _835;\n    if (!_824)\n    {\n        _835 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _835 = _824;\n    }\n    float _836;\n    if (_835)\n    {\n        _836 = shape_half.x;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(_733, gl_FragCoord), _733.fa_time.x, base_mode, float4(0.0), _836 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_scene_color(thread const float2& uv, constant quad_fs_params& _733, texture2d<float> fa_scene_tex, sampler light_smp)\n{\n    if (_733.fa_scene.x <= 0.0)\n    {\n        return float4(0.0);\n    }\n    float2 _753 = (uv * _733.fa_scene.xy) + _733.fa_scene.zw;\n    float _755 = _753.y;\n    _753.y = mix(_755, 1.0 - _755, _733.fa_target.z);\n    return fa_scene_tex.sample(light_smp, fast::clamp(_753, float2(0.0), float2(1.0)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, constant quad_fs_params& _733, texture2d<float> fa_scene_tex, sampler light_smp, constant fa_material& _853)\n{\n    float2 param = i.screen_uv + float2(_853.dx, _853.dy);\n    s.color = float4(mix(s.color.xyz, fa_scene_color(param, _733, fa_scene_tex, light_smp).xyz, float3(_853.amount)), s.color.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _910 = p.x >= lo.x;\n    bool _918;\n    if (_910)\n    {\n        _918 = p.y >= lo.y;\n    }\n    else\n    {\n        _918 = _910;\n    }\n    bool _926;\n    if (_918)\n    {\n        _926 = p.x <= hi.x;\n    }\n    else\n    {\n        _926 = _918;\n    }\n    bool _934;\n    if (_926)\n    {\n        _934 = p.y <= hi.y;\n    }\n    else\n    {\n        _934 = _926;\n    }\n    return _934 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1110 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1120 = _1110 + float3(dot(_1110, _1110.yzx + float3(33.3300018310546875)));\n    return fract((_1120.x + _1120.y) * _1120.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1134 = floor(p);\n    float2 _1137 = fract(p);\n    float2 _1145 = (_1137 * _1137) * (float2(3.0) - (_1137 * 2.0));\n    float2 param = _1134;\n    float2 param_1 = _1134 + float2(1.0, 0.0);\n    float _1156 = _1145.x;\n    float2 param_2 = _1134 + float2(0.0, 1.0);\n    float2 param_3 = _1134 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1156), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1156), _1145.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _943 = float((i % 3) - 1);\n    float2 d = float2(_943, float((i / 3) - 1));\n    bool _951 = _943 != 0.0;\n    bool _957;\n    if (_951)\n    {\n        _957 = d.y != 0.0;\n    }\n    else\n    {\n        _957 = _951;\n    }\n    if (_957 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _1020;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _986 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _986;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _986) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1018 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _1020 = fast::min(m, _1018);\n            }\n            else\n            {\n                _1020 = fast::max(m, _1018);\n            }\n            m = _1020;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1053 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1059 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1053) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1059 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1203 = int(fa_fx_v + 0.5);\n    int t = _1203;\n    int param = _1203;\n    float4 _1207 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1212 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1217 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1224 = int(_1207.x + 0.5);\n    float2 _1227 = _1217.xy;\n    float2 cell = float2(0.0);\n    float2 _1231 = _1212.xy;\n    float2 lo = _1231;\n    float2 _1234 = _1212.zw;\n    float2 hi = _1234;\n    if (_1207.y > 0.5)\n    {\n        float2 _1249 = floor(((uv - _1231) / _1234) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1249;\n        float2 _1256 = _1231 + (_1249 * _1234);\n        lo = _1256;\n        hi = _1256 + _1217.zw;\n    }\n    float2 _1271 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1276 = _1227 * 0.00999999977648258209228515625;\n    float2 _1277 = lo - _1276;\n    float2 _1282 = hi + _1276;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1303 = (_1224 & 1) != 0;\n    if (_1303)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1317 = (_1224 & 2) != 0;\n    if (_1317)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1331 = (_1224 & 4) != 0;\n    if (_1331)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1341 = (_1224 & 8) != 0;\n    if (_1341)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1355 = (_1224 & 16) != 0;\n    if (_1355)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1370 = (_1224 & 32) != 0;\n    if (_1370)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1385 = (_1224 & 64) != 0;\n    if (_1385)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1404 = (_1224 & 128) != 0;\n    if (_1404)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1421 = uv.x >= _1277.x;\n    bool _1429;\n    if (_1421)\n    {\n        _1429 = uv.y >= _1277.y;\n    }\n    else\n    {\n        _1429 = _1421;\n    }\n    bool _1437;\n    if (_1429)\n    {\n        _1437 = uv.x <= _1282.x;\n    }\n    else\n    {\n        _1437 = _1429;\n    }\n    bool _1445;\n    if (_1437)\n    {\n        _1445 = uv.y <= _1282.y;\n    }\n    else\n    {\n        _1445 = _1437;\n    }\n    float _1448;\n    if (_1445)\n    {\n        _1448 = c.w;\n    }\n    else\n    {\n        _1448 = 0.0;\n    }\n    float alpha = _1448;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1277;\n    float2 param_21 = _1282;\n    float _1465 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1224 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1227) / float2(fast::max(_1207.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1370)\n    {\n        float _1507 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1514 = smoothstep(_1507, _1507 + 0.0199999995529651641845703125, n);\n        float _1518 = _1507 + dis_b.x;\n        alpha *= _1514;\n        float3 param_23 = dis_a.xyz;\n        float3 _1538 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1538, float3(((1.0 - smoothstep(_1518, _1518 + 0.0199999995529651641845703125, n)) * _1514) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1385)\n    {\n        float _1577 = ((dot(_1271 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1588 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1594 = smoothstep(_1588, _1588 + 0.0199999995529651641845703125, _1577);\n        float _1598 = _1588 + burn_c.x;\n        alpha *= _1594;\n        float3 _1638 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1642 = scene_rgb(param_24, xform);\n        float3 _1645 = mix(_1638, _1642, float3((((1.0 - smoothstep(_1598, _1598 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1577)) * _1594) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1645;\n        float3 param_25 = burn_a.xyz;\n        float3 _1650 = scene_rgb(param_25, xform);\n        rgb = mix(_1645, _1650, float3(((1.0 - smoothstep(_1598, _1598 + 0.0199999995529651641845703125, _1577)) * _1594) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1317)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1277;\n        float2 param_28 = _1282;\n        float2 param_29 = _1227;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1683 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1683, float3((_1465 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1331)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1702 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1702, float3(flash_a.w));\n    }\n    if (_1341)\n    {\n        float _1735 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1741 = 0.5 * _1735;\n        float3 param_34 = shine_a.xyz;\n        float3 _1759 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1759, float3((1.0 - smoothstep(0.0, _1741, abs(((dot(_1271 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1735, 1.0 + _1741, shine_b.x)))) * shine_a.w));\n    }\n    float _1770 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1404)\n    {\n        float2 _1788 = uv - (shad_b.xy * _1227);\n        float2 param_35 = _1788;\n        float2 param_36 = _1277;\n        float2 param_37 = _1282;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1788 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1227);\n            float2 param_41 = _1277;\n            float2 param_42 = _1282;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1838 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1770;\n        float3 param_43 = shad_a.xyz;\n        float3 _1842 = scene_rgb(param_43, xform);\n        acc = float4(_1842 * _1838, _1838);\n    }\n    if (_1355)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1277;\n        float2 param_46 = _1282;\n        float2 param_47 = _1227;\n        float param_48 = glow_b.x;\n        float _1873 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1770;\n        float3 param_49 = glow_a.xyz;\n        float3 _1877 = scene_rgb(param_49, xform);\n        acc = float4(_1877 * _1873, _1873) + (acc * (1.0 - _1873));\n    }\n    if (_1303)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1277;\n        float2 param_52 = _1282;\n        float2 param_53 = _1227;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1917 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1465)) * outl_a.w) * _1770;\n        float3 param_56 = outl_a.xyz;\n        float3 _1921 = scene_rgb(param_56, xform);\n        acc = float4(_1921 * _1917, _1917) + (acc * (1.0 - _1917));\n    }\n    float4 _1942 = acc;\n    float4 _1946 = float4(rgb * alpha, alpha) + (_1942 * (1.0 - alpha));\n    acc = _1946;\n    float3 _1951;\n    if (_1946.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1951 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1951 = rgb;\n    }\n    return float4(_1951, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _733 [[buffer(1)]], constant fa_material& _853 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_scene_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2874 = in.params.x > 31.5;\n    if (_2874)\n    {\n        mode -= 32.0;\n    }\n    float _2882 = mode;\n    bool _2884 = _2882 > 15.5;\n    if (_2884)\n    {\n        mode -= 16.0;\n    }\n    float _2892 = mode;\n    bool _2894 = _2892 > 7.5;\n    if (_2894)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2884)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2884)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2956 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2958 = _2956 * in.color;\n                float4 param_6 = _2958;\n                float param_7 = mode;\n                float _2965 = _2958.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), _2965);\n                if (_733.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2965;\n                    float param_9 = mode;\n                    float4 _2981 = out.frag_color;\n                    float3 _2983 = _2981.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _733, light_smp, in.uv, in.world_xy, fx_cookie_tex, in.params);\n                    out.frag_color.x = _2983.x;\n                    out.frag_color.y = _2983.y;\n                    out.frag_color.z = _2983.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _3013 = length(in.uv);\n                    float _3016 = fwidth(_3013);\n                    float _3017 = fast::max(_3016, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _3013) / _3017) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _3013) / _3017) + 0.5, 0.0, 1.0) * fast::clamp(((_3013 - in.params.y) / _3017) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3057 = fast::clamp(1.0 - _3013, 0.0, 1.0);\n                            cov = (_3057 * _3057) * (3.0 - (2.0 * _3057));\n                        }\n                    }\n                    float3 _3066;\n                    if (_2884)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3066 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3066 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3066, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_733.fx_emit.w > 0.5)\n    {\n        float3 e = _733.fx_emit.xyz;\n        if (_733.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _733.fx_emit_uv.xy) + _733.fx_emit_uv.zw)).xyz;\n            float param_13 = _733.fx_emit.w - 2.0;\n            float3 _3121 = fa_tex_fix(param_12, param_13);\n            e *= _3121;\n        }\n        float4 _3125 = out.frag_color;\n        float3 _3127 = _3125.xyz + e;\n        out.frag_color.x = _3127.x;\n        out.frag_color.y = _3127.y;\n        out.frag_color.z = _3127.z;\n    }\n    float param_14 = mode;\n    float4 _3458 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, _733, gl_FragCoord, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3458 };\n    fragment0(param_15, param_16, _733, fa_scene_tex, light_smp, _853);\n    _3458 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2874)\n    {\n        float4 _3160 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3165 = scene_rgb(param_18, in.xform);\n        float3 _3169 = mix(_3160.xyz, _3165, float3(in.color2.w));\n        out.frag_color.x = _3169.x;\n        out.frag_color.y = _3169.y;\n        out.frag_color.z = _3169.z;\n    }\n    if (_2894)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3192 = _733.fog_col.w > 0.0;\n    bool _3199;\n    if (!_3192)\n    {\n        _3199 = _733.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3199 = _3192;\n    }\n    if (_3199)\n    {\n        float3 _3213 = float3(in.world_xy, in.world_z) - _733.fog_eye.xyz;\n        float _3219 = dot(_3213, _733.fog_c.xyz);\n        bool _3223 = _733.fog_c.w > 0.5;\n        float _3224;\n        if (_3223)\n        {\n            _3224 = _3219;\n        }\n        else\n        {\n            _3224 = length(_3213);\n        }\n        float _3236 = _3224 - _733.fog_b.x;\n        if (_3236 > 0.0)\n        {\n            float _3245 = _733.fog_col.w * _3236;\n            float tau = _3245 * _3245;\n            if (_733.fog_b.y > 0.0)\n            {\n                float _3261;\n                if (_3223)\n                {\n                    _3261 = in.world_xy.y - (_733.fog_c.y * _3219);\n                }\n                else\n                {\n                    _3261 = _733.fog_eye.y;\n                }\n                float _3282 = mix(_3261, in.world_xy.y, fast::clamp(_733.fog_b.x / _3224, 0.0, 1.0));\n                float _3286 = in.world_xy.y - _3282;\n                float _3291 = _3282 - _733.fog_b.z;\n                float _3296 = in.world_xy.y - _733.fog_b.z;\n                bool _3299 = _3291 <= 0.0;\n                bool _3300 = !_3299;\n                bool _3306;\n                if (_3300)\n                {\n                    _3306 = _733.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3306 = _3299;\n                }\n                float _3307;\n                if (_3306)\n                {\n                    _3307 = _733.fog_b.y;\n                }\n                else\n                {\n                    _3307 = _733.fog_b.y * exp(-fast::min(_733.fog_b.w * _3291, 80.0));\n                }\n                bool _3334;\n                if (_3300)\n                {\n                    _3334 = _733.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3334 = _3299;\n                }\n                float _3335;\n                if (_3334)\n                {\n                    _3335 = _733.fog_b.y * _3291;\n                }\n                else\n                {\n                    _3335 = (_733.fog_b.y * (1.0 - exp(-fast::min(_733.fog_b.w * _3291, 80.0)))) / _733.fog_b.w;\n                }\n                bool _3360 = _3296 <= 0.0;\n                bool _3367;\n                if (!_3360)\n                {\n                    _3367 = _733.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3367 = _3360;\n                }\n                float _3368;\n                if (_3367)\n                {\n                    _3368 = _733.fog_b.y * _3296;\n                }\n                else\n                {\n                    _3368 = (_733.fog_b.y * (1.0 - exp(-fast::min(_733.fog_b.w * _3296, 80.0)))) / _733.fog_b.w;\n                }\n                float _3395;\n                if (abs(_3286) < 0.001000000047497451305389404296875)\n                {\n                    _3395 = _3307;\n                }\n                else\n                {\n                    _3395 = (_3368 - _3335) / _3286;\n                }\n                tau += (_3236 * fast::max(_3395, 0.0));\n            }\n            float4 _3418 = out.frag_color;\n            float3 _3426 = mix(_3418.xyz, _733.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3426.x;\n            out.frag_color.y = _3426.y;\n            out.frag_color.z = _3426.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "inst_name": "_733",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_853",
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
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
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
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 1
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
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
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float amount;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float dx;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float dy;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(constant quad_fs_params& _130, thread float4& gl_FragCoord)\n{\n    float2 _191 = gl_FragCoord.xy * _130.fa_target.xy;\n    float _195 = _191.y;\n    return float2(_191.x, mix(_195, 1.0 - _195, _130.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, constant quad_fs_params& _130, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(_130, gl_FragCoord), _130.fa_time.x, base_mode, float4(0.0), _247 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_scene_color(thread const float2& uv, constant quad_fs_params& _130, texture2d<float> fa_scene_tex, sampler light_smp)\n{\n    if (_130.fa_scene.x <= 0.0)\n    {\n        return float4(0.0);\n    }\n    float2 _152 = (uv * _130.fa_scene.xy) + _130.fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, _130.fa_target.z);\n    return fa_scene_tex.sample(light_smp, fast::clamp(_152, float2(0.0), float2(1.0)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, constant quad_fs_params& _130, texture2d<float> fa_scene_tex, sampler light_smp, constant fa_material& _265)\n{\n    float2 param = i.screen_uv + float2(_265.dx, _265.dy);\n    s.color = float4(mix(s.color.xyz, fa_scene_color(param, _130, fa_scene_tex, light_smp).xyz, float3(_265.amount)), s.color.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _130 [[buffer(1)]], constant fa_material& _265 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> fa_scene_tex [[texture(1)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _298 = tex.sample(smp, in.uv);\n    float3 param = _298.xyz;\n    float param_1 = in.xform.y;\n    float3 _309 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_309, _298.w) * in.color;\n    float param_2 = 0.0;\n    float4 _363 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, _130, gl_FragCoord, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _363 };\n    fragment0(param_3, param_4, _130, fa_scene_tex, light_smp, _265);\n    _363 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "inst_name": "_130",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_265",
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
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 1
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
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
