{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [
    "reflection",
    "refraction",
    "size",
    "strength",
    "tint",
    "waveAmplitude",
    "waveLength",
    "waveSpeed"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _174 = in.color0;\n    if (_68.cspace.x > 0.5)\n    {\n        float3 param = in.color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    out.gl_Position = _68.view_proj * float4(in.position, 1.0);\n    out.uv = in.texcoord0;\n    out.color = _174;\n    out.xform = _68.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = in.position.xy;\n    out.world_z = in.position.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _147 = mod(in.params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = in.shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    out.fa_fx_v = _162;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float reflection;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float refraction;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float2 size;\n    float fa_pad6;\n    float fa_pad7;\n    float strength;\n    float fa_pad8;\n    float fa_pad9;\n    float fa_pad10;\n    float4 tint;\n    float waveAmplitude;\n    float fa_pad11;\n    float fa_pad12;\n    float fa_pad13;\n    float waveLength;\n    float fa_pad14;\n    float fa_pad15;\n    float fa_pad16;\n    float waveSpeed;\n    float fa_pad17;\n    float fa_pad18;\n    float fa_pad19;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float fa_fx_v [[user(locn9), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _694 = tex.sample(smp, p);\n    float3 param = _694.xyz;\n    float param_1 = xform.y;\n    float3 _704 = fa_tex_fix(param, param_1);\n    return float4(_704, _694.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _733, sampler light_smp, thread float2& world_xy, texture2d<float> fx_gi_tex)\n{\n    float2 _2048 = (world_xy * _733.gi_xf.xy) + _733.gi_xf.zw;\n    float4 _2055 = fx_gi_tex.sample(light_smp, _2048, level(0.0));\n    float _2058 = _2048.x;\n    bool _2059 = _2058 >= 0.0;\n    bool _2065;\n    if (_2059)\n    {\n        _2065 = _2048.y >= 0.0;\n    }\n    else\n    {\n        _2065 = _2059;\n    }\n    bool _2071;\n    if (_2065)\n    {\n        _2071 = _2058 <= 1.0;\n    }\n    else\n    {\n        _2071 = _2065;\n    }\n    bool _2077;\n    if (_2071)\n    {\n        _2077 = _2048.y <= 1.0;\n    }\n    else\n    {\n        _2077 = _2071;\n    }\n    bool _2084;\n    if (_2077)\n    {\n        _2084 = _2055.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2084 = _2077;\n    }\n    float3 _2085;\n    if (_2084)\n    {\n        _2085 = (_2055.xyz / float3(_2055.w)) * _733.gi_p.x;\n    }\n    else\n    {\n        _2085 = float3(0.0);\n    }\n    return _2085;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _185 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_185.x * 255.0) + 0.5) * 256.0) + floor((_185.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0 * floor(_287 * 0.0009765625));\n    float _300 = _297 + 1.0;\n    float i1 = _300;\n    if (_300 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _287);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _337 = length(d);\n    float result = 1.0;\n    if (_337 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _348 = precise::atan2(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0)\n        {\n            _351 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875;\n        float _370 = fast::min((size * 10.0) / _337, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0 * floor(_396 * 0.0009765625));\n            float _410 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _442 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _337)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _466 = 1.0 - (0.800000011920928955078125 * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _222 = precise::atan2(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0)\n    {\n        _225 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875;\n    float _242 = fast::min(floor(_237), 1023.0);\n    float _249 = _242 + 1.0;\n    float i1 = _249;\n    if (_249 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _209) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _209) + 0.5, 0.0, 1.0), _237 - _242);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _547 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5;\n    float2 c = float2(_551, 0.5 - _547.y);\n    bool _559 = _551 >= 0.0;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    float2 _579 = c;\n    float2 _584 = fast::clamp(_579, float2(0.001953125), float2(0.998046875));\n    c = _584;\n    return float3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _733, sampler light_smp, texture2d<float> fx_cookie_tex)\n{\n    if (_733.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _733.light_cookie[i];\n    float4 param_1 = _733.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2023 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _2023.xy, level(0.0));\n    return cookie_value(param_3) * _2023.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, constant quad_fs_params& _733, sampler light_smp, thread float4& gl_FragCoord, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2107 = _733.lit.y > 0.5;\n    if (_2107)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _733.normal_uv.xy) + _733.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2131 = fa_tex_fix(param, param_1);\n        float3 _2134 = (_2131 * 2.0) - float3(1.0);\n        float _2141 = cos(params.y);\n        float _2143 = sin(params.y);\n        n = fast::normalize(float3((float2(_2141, _2143) * _2134.x) + ((float2(-_2143, _2141) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2134.y), fast::max(_2134.z, 0.0500000007450580596923828125)));\n    }\n    bool _2176 = !_2107;\n    bool _2182;\n    if (_2176)\n    {\n        _2182 = _733.lit.z > 0.5;\n    }\n    else\n    {\n        _2182 = _2176;\n    }\n    float3 _2185;\n    if (_2182)\n    {\n        _2185 = _733.flat_ambient.xyz;\n    }\n    else\n    {\n        _2185 = _733.ambient.xyz;\n    }\n    float3 total = _2185;\n    if (_733.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_733, light_smp, world_xy, fx_gi_tex);\n    }\n    bool _2210;\n    if (_2182)\n    {\n        _2210 = _733.lit.z < 1.5;\n    }\n    else\n    {\n        _2210 = _2182;\n    }\n    if (_2210)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _733.light_map.xy), level(0.0)).xyz * _733.light_map.z);\n    }\n    float3 l;\n    float _2336;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2247;\n        if (!_2182)\n        {\n            _2247 = float(i) >= _733.lit.x;\n        }\n        else\n        {\n            _2247 = _2182;\n        }\n        if (_2247)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_733.light_pos[i].w < 0.0)\n        {\n            l = _733.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2273 = _733.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2273) / fast::max(_733.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _733.light_color[i].w);\n            float3 _2292 = float3(_2273, _733.light_pos[i].z);\n            l = _2292 / float3(fast::max(length(_2292), 9.9999997473787516355514526367188e-05));\n            if (_733.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _733.light_shadow_v[i].x;\n                float param_3 = _733.light_shadow_v[i].y;\n                float2 param_4 = -_2273;\n                float param_5 = _733.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2273;\n            att *= cookie_att(param_6, param_7, _733, light_smp, fx_cookie_tex);\n        }\n        if (_2107)\n        {\n            _2336 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2336 = 1.0;\n        }\n        total += (_733.light_color[i].xyz * (att * _2336));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2586 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2590 = uv * _2586;\n    float _2596 = _2586.x;\n    float _2598 = _2586.y;\n    float _2600 = fast::clamp(shape_rs.x, 0.0, fast::min(_2596, _2598));\n    float2 _2611 = (abs(_2590) - _2586) + float2(_2600);\n    float d = (length(fast::max(_2611, float2(0.0))) + fast::min(fast::max(_2611.x, _2611.y), 0.0)) - _2600;\n    float ax = params.y;\n    bool _2632 = params.y > 15.0;\n    if (_2632)\n    {\n        ax -= 20.0;\n    }\n    float _2643;\n    if (ax <= (-1.5))\n    {\n        _2643 = (-2.0) - ax;\n    }\n    else\n    {\n        _2643 = 0.0;\n    }\n    if (_2643 > 0.0)\n    {\n        float _2657 = _2643 * 0.5;\n        d = abs(d + _2657) - _2657;\n    }\n    float _2665 = fwidth(d);\n    float _2666 = fast::max(_2665, 9.9999997473787516355514526367188e-05);\n    float _2676 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2666)), 0.0, 1.0);\n    float _2681;\n    if (shape_rs.y > _2666)\n    {\n        _2681 = (_2676 * _2676) * (3.0 - (2.0 * _2676));\n    }\n    else\n    {\n        _2681 = _2676;\n    }\n    float4 c = color;\n    bool _2701 = (_2643 <= 0.0) && (ax > (-0.5));\n    if (_2701)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2716 = cos(ax);\n            float _2718 = sin(ax);\n            g = ((dot(_2590, float2(_2716, _2718)) / fast::max((abs(_2716) * _2596) + (abs(_2718) * _2598), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2632)\n        {\n            float4 _2761 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2761;\n            float3 param = _2761.xyz;\n            float param_1 = xform.y;\n            float3 _2768 = fa_tex_fix(param, param_1);\n            float4 _3611 = c;\n            _3611.x = _2768.x;\n            _3611.y = _2768.y;\n            _3611.z = _2768.z;\n            c = _3611;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2780 = scene_rgb(param_2, xform);\n            float4 _2805 = mix(float4(color.xyz * color.w, color.w), float4(_2780 * color2.w, color2.w), float4(g));\n            float _2807 = _2805.w;\n            float3 _2809;\n            if (_2807 > 9.9999997473787516355514526367188e-06)\n            {\n                _2809 = _2805.xyz / float3(_2807);\n            }\n            else\n            {\n                _2809 = color.xyz;\n            }\n            c = float4(_2809, _2807);\n        }\n    }\n    float4 _3620 = c;\n    _3620.w = _3620.w * _2681;\n    c = _3620;\n    if (_2701 || (shape_rs.y > 0.0))\n    {\n        float _2850 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2859 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2859 + float3(_2850 * 0.0039215688593685626983642578125);\n            float3 _2865 = fa_srgb_to_linear(param_4);\n            float4 _3623 = c;\n            _3623.x = _2865.x;\n            _3623.y = _2865.y;\n            _3623.z = _2865.z;\n            c = _3623;\n        }\n        else\n        {\n            float4 _2875 = c;\n            float3 _2878 = _2875.xyz + float3(_2850 * 0.0039215688593685626983642578125);\n            float4 _3630 = _2875;\n            _3630.x = _2878.x;\n            _3630.y = _2878.y;\n            _3630.z = _2878.z;\n            c = _3630;\n        }\n        float4 _3635 = c;\n        _3635.w = fast::clamp(_3635.w + ((_2850 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3635.w)), 0.0, 1.0);\n        c = _3635;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _733, sampler light_smp, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, thread float2& params)\n{\n    float2 _2373 = float2(_733.fx_rim_uv.x, 0.0);\n    float4 _2375 = tex.sample(smp, (uv - _2373));\n    float _2376 = _2375.w;\n    float4 _2386 = tex.sample(smp, (uv + _2373));\n    float _2387 = _2386.w;\n    float2 _2395 = float2(0.0, _733.fx_rim_uv.y);\n    float4 _2397 = tex.sample(smp, (uv - _2395));\n    float _2398 = _2397.w;\n    float4 _2408 = tex.sample(smp, (uv + _2395));\n    float _2409 = _2408.w;\n    float _2424 = _2376 - _2387;\n    float _2427 = _2409 - _2398;\n    float _2437 = cos(params.y);\n    float _2439 = sin(params.y);\n    float2 _2465 = ((float2(_2437, _2439) * _2424) + ((float2(-_2439, _2437) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2427)) / float2(fast::max(length(float2(_2424, _2427)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _733.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_733.light_pos[i].w < 0.0)\n        {\n            to_l = _733.light_pos[i].xy / float2(fast::max(length(_733.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2511 = _733.light_pos[i].xy - world_xy;\n            float _2514 = length(_2511);\n            att = powr(fast::clamp(1.0 - (_2514 / fast::max(_733.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _733.light_color[i].w);\n            to_l = _2511 / float2(fast::max(_2514, 9.9999997473787516355514526367188e-05));\n            if (_733.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _733.light_shadow_v[i].x;\n                float param_1 = _733.light_shadow_v[i].y;\n                float2 param_2 = -_2511;\n                float param_3 = _733.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2511;\n            att *= cookie_att(param_4, param_5, _733, light_smp, fx_cookie_tex);\n        }\n        sum += (_733.light_color[i].xyz * (att * fast::max(dot(_2465, to_l), 0.0)));\n    }\n    return (sum * _733.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2376, _2387), fast::min(_2398, _2409))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(constant quad_fs_params& _733, thread float4& gl_FragCoord)\n{\n    float2 _784 = gl_FragCoord.xy * _733.fa_target.xy;\n    float _788 = _784.y;\n    return float2(_784.x, mix(_788, 1.0 - _788, _733.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, constant quad_fs_params& _733, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _824 = base_mode < 0.5;\n    bool _835;\n    if (!_824)\n    {\n        _835 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _835 = _824;\n    }\n    float _836;\n    if (_835)\n    {\n        _836 = shape_half.x;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(_733, gl_FragCoord), _733.fa_time.x, base_mode, float4(0.0), _836 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_scene_color(thread const float2& uv, constant quad_fs_params& _733, texture2d<float> fa_scene_tex, sampler light_smp)\n{\n    if (_733.fa_scene.x <= 0.0)\n    {\n        return float4(0.0);\n    }\n    float2 _753 = (uv * _733.fa_scene.xy) + _733.fa_scene.zw;\n    float _755 = _753.y;\n    _753.y = mix(_755, 1.0 - _755, _733.fa_target.z);\n    return fa_scene_tex.sample(light_smp, fast::clamp(_753, float2(0.0), float2(1.0)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, constant quad_fs_params& _733, texture2d<float> fa_scene_tex, sampler light_smp, constant fa_material& _851)\n{\n    float2 param = i.screen_uv + (float2(_851.refraction + _851.strength, 0.0) * _733.fa_target.xy);\n    s.color = float4(mix(fa_scene_color(param, _733, fa_scene_tex, light_smp).xyz, _851.tint.xyz, float3(_851.tint.w)), 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _941 = p.x >= lo.x;\n    bool _949;\n    if (_941)\n    {\n        _949 = p.y >= lo.y;\n    }\n    else\n    {\n        _949 = _941;\n    }\n    bool _957;\n    if (_949)\n    {\n        _957 = p.x <= hi.x;\n    }\n    else\n    {\n        _957 = _949;\n    }\n    bool _965;\n    if (_957)\n    {\n        _965 = p.y <= hi.y;\n    }\n    else\n    {\n        _965 = _957;\n    }\n    return _965 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1141 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1151 = _1141 + float3(dot(_1141, _1141.yzx + float3(33.3300018310546875)));\n    return fract((_1151.x + _1151.y) * _1151.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1165 = floor(p);\n    float2 _1168 = fract(p);\n    float2 _1176 = (_1168 * _1168) * (float2(3.0) - (_1168 * 2.0));\n    float2 param = _1165;\n    float2 param_1 = _1165 + float2(1.0, 0.0);\n    float _1187 = _1176.x;\n    float2 param_2 = _1165 + float2(0.0, 1.0);\n    float2 param_3 = _1165 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1187), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1187), _1176.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _974 = float((i % 3) - 1);\n    float2 d = float2(_974, float((i / 3) - 1));\n    bool _982 = _974 != 0.0;\n    bool _988;\n    if (_982)\n    {\n        _988 = d.y != 0.0;\n    }\n    else\n    {\n        _988 = _982;\n    }\n    if (_988 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _1051;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _1017 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _1017;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1017) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1049 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _1051 = fast::min(m, _1049);\n            }\n            else\n            {\n                _1051 = fast::max(m, _1049);\n            }\n            m = _1051;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1084 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1090 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1084) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1090 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1234 = int(fa_fx_v + 0.5);\n    int t = _1234;\n    int param = _1234;\n    float4 _1238 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1243 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1248 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1255 = int(_1238.x + 0.5);\n    float2 _1258 = _1248.xy;\n    float2 cell = float2(0.0);\n    float2 _1262 = _1243.xy;\n    float2 lo = _1262;\n    float2 _1265 = _1243.zw;\n    float2 hi = _1265;\n    if (_1238.y > 0.5)\n    {\n        float2 _1280 = floor(((uv - _1262) / _1265) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1280;\n        float2 _1287 = _1262 + (_1280 * _1265);\n        lo = _1287;\n        hi = _1287 + _1248.zw;\n    }\n    float2 _1302 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1307 = _1258 * 0.00999999977648258209228515625;\n    float2 _1308 = lo - _1307;\n    float2 _1313 = hi + _1307;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1334 = (_1255 & 1) != 0;\n    if (_1334)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1348 = (_1255 & 2) != 0;\n    if (_1348)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1362 = (_1255 & 4) != 0;\n    if (_1362)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1372 = (_1255 & 8) != 0;\n    if (_1372)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1386 = (_1255 & 16) != 0;\n    if (_1386)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1401 = (_1255 & 32) != 0;\n    if (_1401)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1416 = (_1255 & 64) != 0;\n    if (_1416)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1435 = (_1255 & 128) != 0;\n    if (_1435)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1452 = uv.x >= _1308.x;\n    bool _1460;\n    if (_1452)\n    {\n        _1460 = uv.y >= _1308.y;\n    }\n    else\n    {\n        _1460 = _1452;\n    }\n    bool _1468;\n    if (_1460)\n    {\n        _1468 = uv.x <= _1313.x;\n    }\n    else\n    {\n        _1468 = _1460;\n    }\n    bool _1476;\n    if (_1468)\n    {\n        _1476 = uv.y <= _1313.y;\n    }\n    else\n    {\n        _1476 = _1468;\n    }\n    float _1479;\n    if (_1476)\n    {\n        _1479 = c.w;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    float alpha = _1479;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1308;\n    float2 param_21 = _1313;\n    float _1496 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1255 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1258) / float2(fast::max(_1238.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1401)\n    {\n        float _1538 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1545 = smoothstep(_1538, _1538 + 0.0199999995529651641845703125, n);\n        float _1549 = _1538 + dis_b.x;\n        alpha *= _1545;\n        float3 param_23 = dis_a.xyz;\n        float3 _1569 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1569, float3(((1.0 - smoothstep(_1549, _1549 + 0.0199999995529651641845703125, n)) * _1545) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1416)\n    {\n        float _1608 = ((dot(_1302 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1619 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1625 = smoothstep(_1619, _1619 + 0.0199999995529651641845703125, _1608);\n        float _1629 = _1619 + burn_c.x;\n        alpha *= _1625;\n        float3 _1669 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1673 = scene_rgb(param_24, xform);\n        float3 _1676 = mix(_1669, _1673, float3((((1.0 - smoothstep(_1629, _1629 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1608)) * _1625) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1676;\n        float3 param_25 = burn_a.xyz;\n        float3 _1681 = scene_rgb(param_25, xform);\n        rgb = mix(_1676, _1681, float3(((1.0 - smoothstep(_1629, _1629 + 0.0199999995529651641845703125, _1608)) * _1625) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1348)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1308;\n        float2 param_28 = _1313;\n        float2 param_29 = _1258;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1714 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1714, float3((_1496 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1362)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1733 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1733, float3(flash_a.w));\n    }\n    if (_1372)\n    {\n        float _1766 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1772 = 0.5 * _1766;\n        float3 param_34 = shine_a.xyz;\n        float3 _1790 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1790, float3((1.0 - smoothstep(0.0, _1772, abs(((dot(_1302 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1766, 1.0 + _1772, shine_b.x)))) * shine_a.w));\n    }\n    float _1801 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1435)\n    {\n        float2 _1819 = uv - (shad_b.xy * _1258);\n        float2 param_35 = _1819;\n        float2 param_36 = _1308;\n        float2 param_37 = _1313;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1819 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1258);\n            float2 param_41 = _1308;\n            float2 param_42 = _1313;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1869 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1801;\n        float3 param_43 = shad_a.xyz;\n        float3 _1873 = scene_rgb(param_43, xform);\n        acc = float4(_1873 * _1869, _1869);\n    }\n    if (_1386)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1308;\n        float2 param_46 = _1313;\n        float2 param_47 = _1258;\n        float param_48 = glow_b.x;\n        float _1904 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1801;\n        float3 param_49 = glow_a.xyz;\n        float3 _1908 = scene_rgb(param_49, xform);\n        acc = float4(_1908 * _1904, _1904) + (acc * (1.0 - _1904));\n    }\n    if (_1334)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1308;\n        float2 param_52 = _1313;\n        float2 param_53 = _1258;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1948 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1496)) * outl_a.w) * _1801;\n        float3 param_56 = outl_a.xyz;\n        float3 _1952 = scene_rgb(param_56, xform);\n        acc = float4(_1952 * _1948, _1948) + (acc * (1.0 - _1948));\n    }\n    float4 _1973 = acc;\n    float4 _1977 = float4(rgb * alpha, alpha) + (_1973 * (1.0 - alpha));\n    acc = _1977;\n    float3 _1982;\n    if (_1977.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1982 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1982 = rgb;\n    }\n    return float4(_1982, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _733 [[buffer(1)]], constant fa_material& _851 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_scene_tex [[texture(7)]], texture2d<float> fa_fx_tex [[texture(8)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2905 = in.params.x > 31.5;\n    if (_2905)\n    {\n        mode -= 32.0;\n    }\n    float _2913 = mode;\n    bool _2915 = _2913 > 15.5;\n    if (_2915)\n    {\n        mode -= 16.0;\n    }\n    float _2923 = mode;\n    bool _2925 = _2923 > 7.5;\n    if (_2925)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2915)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2915)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2987 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2989 = _2987 * in.color;\n                float4 param_6 = _2989;\n                float param_7 = mode;\n                float _2996 = _2989.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex), _2996);\n                if (_733.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2996;\n                    float param_9 = mode;\n                    float4 _3012 = out.frag_color;\n                    float3 _3014 = _3012.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _733, light_smp, in.uv, in.world_xy, fx_cookie_tex, in.params);\n                    out.frag_color.x = _3014.x;\n                    out.frag_color.y = _3014.y;\n                    out.frag_color.z = _3014.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _3044 = length(in.uv);\n                    float _3047 = fwidth(_3044);\n                    float _3048 = fast::max(_3047, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _3044) / _3048) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _3044) / _3048) + 0.5, 0.0, 1.0) * fast::clamp(((_3044 - in.params.y) / _3048) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3088 = fast::clamp(1.0 - _3044, 0.0, 1.0);\n                            cov = (_3088 * _3088) * (3.0 - (2.0 * _3088));\n                        }\n                    }\n                    float3 _3097;\n                    if (_2915)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3097 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, _733, light_smp, gl_FragCoord, in.uv, in.world_xy, fx_cookie_tex, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3097 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3097, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_733.fx_emit.w > 0.5)\n    {\n        float3 e = _733.fx_emit.xyz;\n        if (_733.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _733.fx_emit_uv.xy) + _733.fx_emit_uv.zw)).xyz;\n            float param_13 = _733.fx_emit.w - 2.0;\n            float3 _3151 = fa_tex_fix(param_12, param_13);\n            e *= _3151;\n        }\n        float4 _3155 = out.frag_color;\n        float3 _3157 = _3155.xyz + e;\n        out.frag_color.x = _3157.x;\n        out.frag_color.y = _3157.y;\n        out.frag_color.z = _3157.z;\n    }\n    float param_14 = mode;\n    float4 _3487 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14, _733, gl_FragCoord, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3487 };\n    fragment0(param_15, param_16, _733, fa_scene_tex, light_smp, _851);\n    _3487 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2905)\n    {\n        float4 _3190 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3195 = scene_rgb(param_18, in.xform);\n        float3 _3199 = mix(_3190.xyz, _3195, float3(in.color2.w));\n        out.frag_color.x = _3199.x;\n        out.frag_color.y = _3199.y;\n        out.frag_color.z = _3199.z;\n    }\n    if (_2925)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3222 = _733.fog_col.w > 0.0;\n    bool _3229;\n    if (!_3222)\n    {\n        _3229 = _733.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        float3 _3242 = float3(in.world_xy, in.world_z) - _733.fog_eye.xyz;\n        float _3248 = dot(_3242, _733.fog_c.xyz);\n        bool _3252 = _733.fog_c.w > 0.5;\n        float _3253;\n        if (_3252)\n        {\n            _3253 = _3248;\n        }\n        else\n        {\n            _3253 = length(_3242);\n        }\n        float _3265 = _3253 - _733.fog_b.x;\n        if (_3265 > 0.0)\n        {\n            float _3274 = _733.fog_col.w * _3265;\n            float tau = _3274 * _3274;\n            if (_733.fog_b.y > 0.0)\n            {\n                float _3290;\n                if (_3252)\n                {\n                    _3290 = in.world_xy.y - (_733.fog_c.y * _3248);\n                }\n                else\n                {\n                    _3290 = _733.fog_eye.y;\n                }\n                float _3311 = mix(_3290, in.world_xy.y, fast::clamp(_733.fog_b.x / _3253, 0.0, 1.0));\n                float _3315 = in.world_xy.y - _3311;\n                float _3320 = _3311 - _733.fog_b.z;\n                float _3325 = in.world_xy.y - _733.fog_b.z;\n                bool _3328 = _3320 <= 0.0;\n                bool _3329 = !_3328;\n                bool _3335;\n                if (_3329)\n                {\n                    _3335 = _733.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3335 = _3328;\n                }\n                float _3336;\n                if (_3335)\n                {\n                    _3336 = _733.fog_b.y;\n                }\n                else\n                {\n                    _3336 = _733.fog_b.y * exp(-fast::min(_733.fog_b.w * _3320, 80.0));\n                }\n                bool _3363;\n                if (_3329)\n                {\n                    _3363 = _733.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3363 = _3328;\n                }\n                float _3364;\n                if (_3363)\n                {\n                    _3364 = _733.fog_b.y * _3320;\n                }\n                else\n                {\n                    _3364 = (_733.fog_b.y * (1.0 - exp(-fast::min(_733.fog_b.w * _3320, 80.0)))) / _733.fog_b.w;\n                }\n                bool _3389 = _3325 <= 0.0;\n                bool _3396;\n                if (!_3389)\n                {\n                    _3396 = _733.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3396 = _3389;\n                }\n                float _3397;\n                if (_3396)\n                {\n                    _3397 = _733.fog_b.y * _3325;\n                }\n                else\n                {\n                    _3397 = (_733.fog_b.y * (1.0 - exp(-fast::min(_733.fog_b.w * _3325, 80.0)))) / _733.fog_b.w;\n                }\n                float _3424;\n                if (abs(_3315) < 0.001000000047497451305389404296875)\n                {\n                    _3424 = _3336;\n                }\n                else\n                {\n                    _3424 = (_3397 - _3364) / _3315;\n                }\n                tau += (_3265 * fast::max(_3424, 0.0));\n            }\n            float4 _3447 = out.frag_color;\n            float3 _3455 = mix(_3447.xyz, _733.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3455.x;\n            out.frag_color.y = _3455.y;\n            out.frag_color.z = _3455.z;\n        }\n    }\n    return out;\n}\n\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_851",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float reflection;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float refraction;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float2 size;\n    float fa_pad6;\n    float fa_pad7;\n    float strength;\n    float fa_pad8;\n    float fa_pad9;\n    float fa_pad10;\n    float4 tint;\n    float waveAmplitude;\n    float fa_pad11;\n    float fa_pad12;\n    float fa_pad13;\n    float waveLength;\n    float fa_pad14;\n    float fa_pad15;\n    float fa_pad16;\n    float waveSpeed;\n    float fa_pad17;\n    float fa_pad18;\n    float fa_pad19;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(constant quad_fs_params& _130, thread float4& gl_FragCoord)\n{\n    float2 _191 = gl_FragCoord.xy * _130.fa_target.xy;\n    float _195 = _191.y;\n    return float2(_191.x, mix(_195, 1.0 - _195, _130.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, constant quad_fs_params& _130, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(_130, gl_FragCoord), _130.fa_time.x, base_mode, float4(0.0), _247 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_scene_color(thread const float2& uv, constant quad_fs_params& _130, texture2d<float> fa_scene_tex, sampler light_smp)\n{\n    if (_130.fa_scene.x <= 0.0)\n    {\n        return float4(0.0);\n    }\n    float2 _152 = (uv * _130.fa_scene.xy) + _130.fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, _130.fa_target.z);\n    return fa_scene_tex.sample(light_smp, fast::clamp(_152, float2(0.0), float2(1.0)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, constant quad_fs_params& _130, texture2d<float> fa_scene_tex, sampler light_smp, constant fa_material& _263)\n{\n    float2 param = i.screen_uv + (float2(_263.refraction + _263.strength, 0.0) * _130.fa_target.xy);\n    s.color = float4(mix(fa_scene_color(param, _130, fa_scene_tex, light_smp).xyz, _263.tint.xyz, float3(_263.tint.w)), 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _130 [[buffer(1)]], constant fa_material& _263 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> fa_scene_tex [[texture(1)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _330 = tex.sample(smp, in.uv);\n    float3 param = _330.xyz;\n    float param_1 = in.xform.y;\n    float3 _341 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_341, _330.w) * in.color;\n    float param_2 = 0.0;\n    float4 _395 = out.frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2, _130, gl_FragCoord, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _395 };\n    fragment0(param_3, param_4, _130, fa_scene_tex, light_smp, _263);\n    _395 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_263",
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
