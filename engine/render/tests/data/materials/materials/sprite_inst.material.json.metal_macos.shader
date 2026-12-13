{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "metal_macos",
  "params": [
    "boost"
  ],
  "textures": [],
  "kind": "sprite",
  "instanced": [
    {
      "name": "shift",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "quad": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct vs_params\n{\n    float4x4 view_proj;\n    float4 cspace;\n    float4 fa_time;\n};\n\nstruct main0_out\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float4 fa_inst_v0 [[user(locn9)]];\n    float4 fa_inst_v1 [[user(locn10)]];\n    float fa_fx_v [[user(locn11)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 position [[attribute(0)]];\n    float2 texcoord0 [[attribute(1)]];\n    float4 color0 [[attribute(2)]];\n    float2 params0 [[attribute(3)]];\n    float4 color2_0 [[attribute(4)]];\n    float2 shape_half0 [[attribute(5)]];\n    float2 shape_rs0 [[attribute(6)]];\n    float4 fa_inst_d0 [[attribute(7)]];\n    float4 fa_inst_d1 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& shift, thread float4& tint)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread QuadVertex& v, thread float& shift)\n{\n    v.world_pos.x += shift;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant vs_params& _107 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 param = in.fa_inst_d0;\n    float4 param_1 = in.fa_inst_d1;\n    float4 param_2 = float4(0.0);\n    float shift;\n    float4 tint;\n    fa_instance_unpack(param, param_1, param_2, shift, tint);\n    out.fa_inst_v0 = in.fa_inst_d0;\n    out.fa_inst_v1 = in.fa_inst_d1;\n    float3 _211 = in.position;\n    float2 _212 = in.texcoord0;\n    float4 _213 = in.color0;\n    if (_107.cspace.x > 0.5)\n    {\n        float3 param_3 = in.color0.xyz;\n        float3 _119 = fa_srgb_to_linear(param_3);\n        float4 _225 = _213;\n        _225.x = _119.x;\n        _225.y = _119.y;\n        _225.z = _119.z;\n        _213 = _225;\n    }\n    QuadVertex param_4 = QuadVertex{ _211, _212, _213 };\n    vertex0(param_4, shift);\n    _211 = param_4.world_pos;\n    _212 = param_4.uv;\n    _213 = param_4.color;\n    out.gl_Position = _107.view_proj * float4(param_4.world_pos, 1.0);\n    out.uv = param_4.uv;\n    out.color = param_4.color;\n    out.xform = _107.cspace.xyz;\n    out.params = in.params0;\n    out.world_xy = param_4.world_pos.xy;\n    out.world_z = param_4.world_pos.z;\n    out.color2 = in.color2_0;\n    out.shape_half = in.shape_half0;\n    out.shape_rs = in.shape_rs0;\n    float _186 = mod(in.params0.x, 8.0);\n    bool _189 = _186 < 0.5;\n    bool _200;\n    if (!_189)\n    {\n        _200 = (_186 > 4.5) && (_186 < 6.5);\n    }\n    else\n    {\n        _200 = _189;\n    }\n    float _201;\n    if (_200)\n    {\n        _201 = in.shape_half0.y;\n    }\n    else\n    {\n        _201 = 0.0;\n    }\n    out.fa_fx_v = _201;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 params [[user(locn2)]];\n    float2 world_xy [[user(locn3)]];\n    float4 color2 [[user(locn4)]];\n    float2 shape_half [[user(locn5)]];\n    float2 shape_rs [[user(locn6)]];\n    float3 xform [[user(locn7)]];\n    float world_z [[user(locn8)]];\n    float4 fa_inst_v0 [[user(locn9), flat]];\n    float4 fa_inst_v1 [[user(locn10), flat]];\n    float fa_fx_v [[user(locn11), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _681 = fa_linear_to_srgb(param);\n        c = _681;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _689 = fa_srgb_to_linear(param_1);\n            c = _689;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 tex_color(thread const float2& p, texture2d<float> tex, sampler smp, thread float3& xform)\n{\n    float4 _700 = tex.sample(smp, p);\n    float3 param = _700.xyz;\n    float param_1 = xform.y;\n    float3 _710 = fa_tex_fix(param, param_1);\n    return float4(_710, _700.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 gi_irradiance(constant quad_fs_params& _749, thread float2& world_xy, sampler light_smp, texture2d<float> fx_gi_tex)\n{\n    float2 _1994 = (world_xy * _749.gi_xf.xy) + _749.gi_xf.zw;\n    float4 _2001 = fx_gi_tex.sample(light_smp, _1994, level(0.0));\n    float _2004 = _1994.x;\n    bool _2005 = _2004 >= 0.0;\n    bool _2011;\n    if (_2005)\n    {\n        _2011 = _1994.y >= 0.0;\n    }\n    else\n    {\n        _2011 = _2005;\n    }\n    bool _2017;\n    if (_2011)\n    {\n        _2017 = _2004 <= 1.0;\n    }\n    else\n    {\n        _2017 = _2011;\n    }\n    bool _2023;\n    if (_2017)\n    {\n        _2023 = _1994.y <= 1.0;\n    }\n    else\n    {\n        _2023 = _2017;\n    }\n    bool _2030;\n    if (_2023)\n    {\n        _2030 = _2001.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2030 = _2023;\n    }\n    float3 _2031;\n    if (_2030)\n    {\n        _2031 = (_2001.xyz / float3(_2001.w)) * _749.gi_p.x;\n    }\n    else\n    {\n        _2031 = float3(0.0);\n    }\n    return _2031;\n}\n\nstatic inline __attribute__((always_inline))\nfloat shadow_texel(thread const float& v, thread const float& i, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float4 _191 = shadow_tex.sample(shadow_smp, float2((i + 0.5) * 0.0009765625, v), level(0.0));\n    return ((floor((_191.x * 255.0) + 0.5) * 256.0) + floor((_191.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_tap(thread const float& v, thread const float& tt, thread const float& dist, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _293 = floor(tt);\n    float _303 = _293 - (1024.0 * floor(_293 * 0.0009765625));\n    float _306 = _303 + 1.0;\n    float i1 = _306;\n    if (_306 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _303;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - dist) + 0.5, 0.0, 1.0), tt - _293);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_soft(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _343 = length(d);\n    float result = 1.0;\n    if (_343 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _354 = precise::atan2(d.y, d.x);\n        float a = _354;\n        float _357;\n        if (_354 < 0.0)\n        {\n            _357 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _357 = a;\n        }\n        a = _357;\n        float _367 = _357 * 162.9746551513671875;\n        float _376 = fast::min((size * 10.0) / _343, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _402 = floor(_367 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _376));\n            float param = v;\n            float param_1 = _402 - (1024.0 * floor(_402 * 0.0009765625));\n            float _416 = shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius;\n            if (_416 < _343)\n            {\n                sum += _416;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _448 = fast::min(size * ((1.0 / fast::max(sum / n, 1.0)) - (1.0 / _343)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _466 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _472 = 1.0 - (0.800000011920928955078125 * abs(_466));\n                float param_2 = v;\n                float param_3 = _367 + (_466 * _448);\n                float param_4 = _343;\n                float param_5 = radius;\n                acc += (_472 * light_shadow_tap(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp));\n                wsum += _472;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow(thread const float& v, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float _215 = length(d);\n    if (_215 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _228 = precise::atan2(d.y, d.x);\n    float a = _228;\n    float _231;\n    if (_228 < 0.0)\n    {\n        _231 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _231 = a;\n    }\n    a = _231;\n    float _243 = _231 * 162.9746551513671875;\n    float _248 = fast::min(floor(_243), 1023.0);\n    float _255 = _248 + 1.0;\n    float i1 = _255;\n    if (_255 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _248;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(fast::clamp(((shadow_texel(param, param_1, shadow_tex, shadow_smp) * radius) - _215) + 0.5, 0.0, 1.0), fast::clamp(((shadow_texel(param_2, param_3, shadow_tex, shadow_smp) * radius) - _215) + 0.5, 0.0, 1.0), _243 - _248);\n}\n\nstatic inline __attribute__((always_inline))\nfloat light_shadow_sized(thread const float& v, thread const float& size, thread const float2& d, thread const float& radius, texture2d<float> shadow_tex, sampler shadow_smp)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6, shadow_tex, shadow_smp);\n    }\n    return r;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 cookie_coord(thread const float4& cell, thread const float4& xf, thread const float2& off)\n{\n    float2 _553 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _557 = _553.x + 0.5;\n    float2 c = float2(_557, 0.5 - _553.y);\n    bool _565 = _557 >= 0.0;\n    bool _571;\n    if (_565)\n    {\n        _571 = c.x <= 1.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y >= 0.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    float2 _585 = c;\n    float2 _590 = fast::clamp(_585, float2(0.001953125), float2(0.998046875));\n    c = _590;\n    return float3(cell.x + (_590.x * cell.w), cell.y + (_590.y * cell.z), float(_583));\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_value(thread const float4& t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat cookie_att(thread const int& i, thread const float2& d, constant quad_fs_params& _749, texture2d<float> fx_cookie_tex, sampler light_smp)\n{\n    if (_749.light_cookie[i].w == 0.0)\n    {\n        return 1.0;\n    }\n    float4 param = _749.light_cookie[i];\n    float4 param_1 = _749.light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1968 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.sample(light_smp, _1968.xy, level(0.0));\n    return cookie_value(param_3) * _1968.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lit_color(thread const float4& base, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, sampler smp, thread float3& xform, thread float4& gl_FragCoord, constant quad_fs_params& _749, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, texture2d<float> fx_gi_tex, texture2d<float> normal_tex, thread float2& params, texture2d<float> light_tex)\n{\n    float3 n = float3(0.0, 0.0, 1.0);\n    bool _2053 = _749.lit.y > 0.5;\n    if (_2053)\n    {\n        float3 param = normal_tex.sample(smp, ((uv * _749.normal_uv.xy) + _749.normal_uv.zw)).xyz;\n        float param_1 = xform.z;\n        float3 _2077 = fa_tex_fix(param, param_1);\n        float3 _2080 = (_2077 * 2.0) - float3(1.0);\n        float _2087 = cos(params.y);\n        float _2089 = sin(params.y);\n        n = fast::normalize(float3((float2(_2087, _2089) * _2080.x) + ((float2(-_2089, _2087) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2080.y), fast::max(_2080.z, 0.0500000007450580596923828125)));\n    }\n    bool _2122 = !_2053;\n    bool _2128;\n    if (_2122)\n    {\n        _2128 = _749.lit.z > 0.5;\n    }\n    else\n    {\n        _2128 = _2122;\n    }\n    float3 _2131;\n    if (_2128)\n    {\n        _2131 = _749.flat_ambient.xyz;\n    }\n    else\n    {\n        _2131 = _749.ambient.xyz;\n    }\n    float3 total = _2131;\n    if (_749.gi_p.x > 0.0)\n    {\n        total += gi_irradiance(_749, world_xy, light_smp, fx_gi_tex);\n    }\n    bool _2156;\n    if (_2128)\n    {\n        _2156 = _749.lit.z < 1.5;\n    }\n    else\n    {\n        _2156 = _2128;\n    }\n    if (_2156)\n    {\n        total += (light_tex.sample(light_smp, (gl_FragCoord.xy * _749.light_map.xy), level(0.0)).xyz * _749.light_map.z);\n    }\n    float3 l;\n    float _2282;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2193;\n        if (!_2128)\n        {\n            _2193 = float(i) >= _749.lit.x;\n        }\n        else\n        {\n            _2193 = _2128;\n        }\n        if (_2193)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_749.light_pos[i].w < 0.0)\n        {\n            l = _749.light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2219 = _749.light_pos[i].xy - world_xy;\n            att = powr(fast::clamp(1.0 - (length(_2219) / fast::max(_749.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _749.light_color[i].w);\n            float3 _2238 = float3(_2219, _749.light_pos[i].z);\n            l = _2238 / float3(fast::max(length(_2238), 9.9999997473787516355514526367188e-05));\n            if (_749.light_shadow_v[i].x >= 0.0)\n            {\n                float param_2 = _749.light_shadow_v[i].x;\n                float param_3 = _749.light_shadow_v[i].y;\n                float2 param_4 = -_2219;\n                float param_5 = _749.light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5, shadow_tex, shadow_smp);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2219;\n            att *= cookie_att(param_6, param_7, _749, fx_cookie_tex, light_smp);\n        }\n        if (_2053)\n        {\n            _2282 = fast::max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2282 = 1.0;\n        }\n        total += (_749.light_color[i].xyz * (att * _2282));\n    }\n    return base.xyz * total;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _726 = fa_srgb_to_linear(param);\n        c = _726;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 shape_color(texture2d<float> tex, sampler smp, thread float3& xform, thread float4& gl_FragCoord, thread float2& uv, thread float4& color, thread float2& shape_half, thread float2& params, thread float2& shape_rs, thread float4& color2)\n{\n    float2 _2532 = fast::max(shape_half, float2(9.9999997473787516355514526367188e-05));\n    float2 _2536 = uv * _2532;\n    float _2542 = _2532.x;\n    float _2544 = _2532.y;\n    float _2546 = fast::clamp(shape_rs.x, 0.0, fast::min(_2542, _2544));\n    float2 _2557 = (abs(_2536) - _2532) + float2(_2546);\n    float d = (length(fast::max(_2557, float2(0.0))) + fast::min(fast::max(_2557.x, _2557.y), 0.0)) - _2546;\n    float ax = params.y;\n    bool _2578 = params.y > 15.0;\n    if (_2578)\n    {\n        ax -= 20.0;\n    }\n    float _2589;\n    if (ax <= (-1.5))\n    {\n        _2589 = (-2.0) - ax;\n    }\n    else\n    {\n        _2589 = 0.0;\n    }\n    if (_2589 > 0.0)\n    {\n        float _2603 = _2589 * 0.5;\n        d = abs(d + _2603) - _2603;\n    }\n    float _2611 = fwidth(d);\n    float _2612 = fast::max(_2611, 9.9999997473787516355514526367188e-05);\n    float _2622 = fast::clamp(0.5 - (d / fast::max(shape_rs.y, _2612)), 0.0, 1.0);\n    float _2627;\n    if (shape_rs.y > _2612)\n    {\n        _2627 = (_2622 * _2622) * (3.0 - (2.0 * _2622));\n    }\n    else\n    {\n        _2627 = _2622;\n    }\n    float4 c = color;\n    bool _2647 = (_2589 <= 0.0) && (ax > (-0.5));\n    if (_2647)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2662 = cos(ax);\n            float _2664 = sin(ax);\n            g = ((dot(_2536, float2(_2662, _2664)) / fast::max((abs(_2662) * _2542) + (abs(_2664) * _2544), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = fast::clamp(g, 0.0, 1.0);\n        if (_2578)\n        {\n            float4 _2707 = tex.sample(smp, float2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), level(0.0));\n            c = _2707;\n            float3 param = _2707.xyz;\n            float param_1 = xform.y;\n            float3 _2714 = fa_tex_fix(param, param_1);\n            float4 _3556 = c;\n            _3556.x = _2714.x;\n            _3556.y = _2714.y;\n            _3556.z = _2714.z;\n            c = _3556;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2726 = scene_rgb(param_2, xform);\n            float4 _2751 = mix(float4(color.xyz * color.w, color.w), float4(_2726 * color2.w, color2.w), float4(g));\n            float _2753 = _2751.w;\n            float3 _2755;\n            if (_2753 > 9.9999997473787516355514526367188e-06)\n            {\n                _2755 = _2751.xyz / float3(_2753);\n            }\n            else\n            {\n                _2755 = color.xyz;\n            }\n            c = float4(_2755, _2753);\n        }\n    }\n    float4 _3565 = c;\n    _3565.w = _3565.w * _2627;\n    c = _3565;\n    if (_2647 || (shape_rs.y > 0.0))\n    {\n        float _2796 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2805 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2805 + float3(_2796 * 0.0039215688593685626983642578125);\n            float3 _2811 = fa_srgb_to_linear(param_4);\n            float4 _3568 = c;\n            _3568.x = _2811.x;\n            _3568.y = _2811.y;\n            _3568.z = _2811.z;\n            c = _3568;\n        }\n        else\n        {\n            float4 _2821 = c;\n            float3 _2824 = _2821.xyz + float3(_2796 * 0.0039215688593685626983642578125);\n            float4 _3575 = _2821;\n            _3575.x = _2824.x;\n            _3575.y = _2824.y;\n            _3575.z = _2824.z;\n            c = _3575;\n        }\n        float4 _3580 = c;\n        _3580.w = fast::clamp(_3580.w + ((_2796 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3580.w)), 0.0, 1.0);\n        c = _3580;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 rim_color(thread const float& a0, thread const float& mode, texture2d<float> shadow_tex, sampler shadow_smp, texture2d<float> tex, sampler smp, constant quad_fs_params& _749, thread float2& uv, thread float2& world_xy, texture2d<float> fx_cookie_tex, sampler light_smp, thread float2& params)\n{\n    float2 _2319 = float2(_749.fx_rim_uv.x, 0.0);\n    float4 _2321 = tex.sample(smp, (uv - _2319));\n    float _2322 = _2321.w;\n    float4 _2332 = tex.sample(smp, (uv + _2319));\n    float _2333 = _2332.w;\n    float2 _2341 = float2(0.0, _749.fx_rim_uv.y);\n    float4 _2343 = tex.sample(smp, (uv - _2341));\n    float _2344 = _2343.w;\n    float4 _2354 = tex.sample(smp, (uv + _2341));\n    float _2355 = _2354.w;\n    float _2370 = _2322 - _2333;\n    float _2373 = _2355 - _2344;\n    float _2383 = cos(params.y);\n    float _2385 = sin(params.y);\n    float2 _2411 = ((float2(_2383, _2385) * _2370) + ((float2(-_2385, _2383) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2373)) / float2(fast::max(length(float2(_2370, _2373)), 9.9999997473787516355514526367188e-05));\n    float3 sum = float3(0.0);\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _749.lit.x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (_749.light_pos[i].w < 0.0)\n        {\n            to_l = _749.light_pos[i].xy / float2(fast::max(length(_749.light_pos[i].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            float2 _2457 = _749.light_pos[i].xy - world_xy;\n            float _2460 = length(_2457);\n            att = powr(fast::clamp(1.0 - (_2460 / fast::max(_749.light_pos[i].w, 0.001000000047497451305389404296875)), 0.0, 1.0), _749.light_color[i].w);\n            to_l = _2457 / float2(fast::max(_2460, 9.9999997473787516355514526367188e-05));\n            if (_749.light_shadow_v[i].x >= 0.0)\n            {\n                float param = _749.light_shadow_v[i].x;\n                float param_1 = _749.light_shadow_v[i].y;\n                float2 param_2 = -_2457;\n                float param_3 = _749.light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3, shadow_tex, shadow_smp);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2457;\n            att *= cookie_att(param_4, param_5, _749, fx_cookie_tex, light_smp);\n        }\n        sum += (_749.light_color[i].xyz * (att * fast::max(dot(_2411, to_l), 0.0)));\n    }\n    return (sum * _749.fx_rim.xyz) * (a0 * (1.0 - fast::min(fast::min(_2322, _2333), fast::min(_2344, _2355))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _749)\n{\n    float2 _755 = gl_FragCoord.xy * _749.fa_target.xy;\n    float _759 = _755.y;\n    return float2(_755.x, mix(_759, 1.0 - _759, _749.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _749, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _797 = base_mode < 0.5;\n    bool _808;\n    if (!_797)\n    {\n        _808 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _808 = _797;\n    }\n    float _809;\n    if (_808)\n    {\n        _809 = shape_half.x;\n    }\n    else\n    {\n        _809 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _749), _749.fa_time.x, base_mode, float4(0.0), _809 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& shift, thread float4& tint)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& shift, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, shift, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_scene_rgb(thread const float3& c, thread float3& xform)\n{\n    float3 param = c;\n    float3 _732 = scene_rgb(param, xform);\n    return _732;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, thread float3& xform, thread float4& tint, constant fa_material& _834)\n{\n    float3 param = tint.xyz;\n    float3 _837 = fa_scene_rgb(param, xform) * _834.boost;\n    s.color.x = _837.x;\n    s.color.y = _837.y;\n    s.color.z = _837.z;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_texel(thread const int& t, texture2d<float> fa_fx_tex, sampler fa_fx_smp)\n{\n    return fa_fx_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_a(thread const float2& p, thread const float2& lo, thread const float2& hi, texture2d<float> tex, sampler smp)\n{\n    bool _883 = p.x >= lo.x;\n    bool _891;\n    if (_883)\n    {\n        _891 = p.y >= lo.y;\n    }\n    else\n    {\n        _891 = _883;\n    }\n    bool _899;\n    if (_891)\n    {\n        _899 = p.x <= hi.x;\n    }\n    else\n    {\n        _899 = _891;\n    }\n    bool _907;\n    if (_899)\n    {\n        _907 = p.y <= hi.y;\n    }\n    else\n    {\n        _907 = _899;\n    }\n    return _907 ? tex.sample(smp, fast::clamp(p, lo, hi), level(0.0)).w : 0.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_hash(thread const float2& p)\n{\n    float3 _1083 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _1093 = _1083 + float3(dot(_1083, _1083.yzx + float3(33.3300018310546875)));\n    return fract((_1093.x + _1093.y) * _1093.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise(thread const float2& p)\n{\n    float2 _1107 = floor(p);\n    float2 _1110 = fract(p);\n    float2 _1118 = (_1110 * _1110) * (float2(3.0) - (_1110 * 2.0));\n    float2 param = _1107;\n    float2 param_1 = _1107 + float2(1.0, 0.0);\n    float _1129 = _1118.x;\n    float2 param_2 = _1107 + float2(0.0, 1.0);\n    float2 param_3 = _1107 + float2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1129), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1129), _1118.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_noise2(thread const float2& p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875) + float2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_fx_dir(thread const int& i, thread const float& r)\n{\n    float _916 = float((i % 3) - 1);\n    float2 d = float2(_916, float((i / 3) - 1));\n    bool _924 = _916 != 0.0;\n    bool _930;\n    if (_924)\n    {\n        _930 = d.y != 0.0;\n    }\n    else\n    {\n        _930 = _924;\n    }\n    if (_930 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_ring(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& w, thread const bool& lowest, texture2d<float> tex, sampler smp)\n{\n    float m = float(lowest);\n    float _993;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _959 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _959;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _959) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _991 = fa_fx_a(param_2, param_3, param_4, tex, smp);\n            if (lowest)\n            {\n                _993 = fast::min(m, _991);\n            }\n            else\n            {\n                _993 = fast::max(m, _991);\n            }\n            m = _993;\n        }\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fx_glow(thread const float2& p, thread const float2& lo, thread const float2& hi, thread const float2& upp, thread const float& radius, texture2d<float> tex, sampler smp)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1026 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1032 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1026) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1032 * fa_fx_a(param_2, param_3, param_4, tex, smp));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fx_apply(thread const float4& c, texture2d<float> tex, sampler smp, thread float3& xform, thread float2& uv, thread float4& color, texture2d<float> fa_fx_tex, sampler fa_fx_smp, thread float& fa_fx_v)\n{\n    int _1177 = int(fa_fx_v + 0.5);\n    int t = _1177;\n    int param = _1177;\n    float4 _1181 = fa_fx_texel(param, fa_fx_tex, fa_fx_smp);\n    int param_1 = t + 1;\n    float4 _1186 = fa_fx_texel(param_1, fa_fx_tex, fa_fx_smp);\n    int param_2 = t + 2;\n    float4 _1191 = fa_fx_texel(param_2, fa_fx_tex, fa_fx_smp);\n    t += 3;\n    int _1198 = int(_1181.x + 0.5);\n    float2 _1201 = _1191.xy;\n    float2 cell = float2(0.0);\n    float2 _1206 = _1186.xy;\n    float2 lo = _1206;\n    float2 _1209 = _1186.zw;\n    float2 hi = _1209;\n    if (_1181.y > 0.5)\n    {\n        float2 _1224 = floor(((uv - _1206) / _1209) + float2(9.9999997473787516355514526367188e-05));\n        cell = _1224;\n        float2 _1231 = _1206 + (_1224 * _1209);\n        lo = _1231;\n        hi = _1231 + _1191.zw;\n    }\n    float2 _1246 = (uv - lo) / fast::max(hi - lo, float2(9.9999999747524270787835121154785e-07));\n    float2 _1251 = _1201 * 0.00999999977648258209228515625;\n    float2 _1252 = lo - _1251;\n    float2 _1257 = hi + _1251;\n    float4 outl_a = float4(0.0);\n    float4 outl_b = float4(0.0);\n    float4 inner_a = float4(0.0);\n    float4 inner_b = float4(0.0);\n    float4 flash_a = float4(0.0);\n    float4 shine_a = float4(0.0);\n    float4 shine_b = float4(0.0);\n    float4 glow_a = float4(0.0);\n    float4 glow_b = float4(0.0);\n    float4 dis_a = float4(0.0);\n    float4 dis_b = float4(0.0);\n    float4 burn_a = float4(0.0);\n    float4 burn_b = float4(0.0);\n    float4 burn_c = float4(0.0);\n    float4 shad_a = float4(0.0);\n    float4 shad_b = float4(0.0);\n    bool _1278 = (_1198 & 1) != 0;\n    if (_1278)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3, fa_fx_tex, fa_fx_smp);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1292 = (_1198 & 2) != 0;\n    if (_1292)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5, fa_fx_tex, fa_fx_smp);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1306 = (_1198 & 4) != 0;\n    if (_1306)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7, fa_fx_tex, fa_fx_smp);\n        t++;\n    }\n    bool _1317 = (_1198 & 8) != 0;\n    if (_1317)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8, fa_fx_tex, fa_fx_smp);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1331 = (_1198 & 16) != 0;\n    if (_1331)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10, fa_fx_tex, fa_fx_smp);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1346 = (_1198 & 32) != 0;\n    if (_1346)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12, fa_fx_tex, fa_fx_smp);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1361 = (_1198 & 64) != 0;\n    if (_1361)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14, fa_fx_tex, fa_fx_smp);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15, fa_fx_tex, fa_fx_smp);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16, fa_fx_tex, fa_fx_smp);\n        t += 3;\n    }\n    bool _1380 = (_1198 & 128) != 0;\n    if (_1380)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17, fa_fx_tex, fa_fx_smp);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18, fa_fx_tex, fa_fx_smp);\n        t += 2;\n    }\n    bool _1397 = uv.x >= _1252.x;\n    bool _1405;\n    if (_1397)\n    {\n        _1405 = uv.y >= _1252.y;\n    }\n    else\n    {\n        _1405 = _1397;\n    }\n    bool _1413;\n    if (_1405)\n    {\n        _1413 = uv.x <= _1257.x;\n    }\n    else\n    {\n        _1413 = _1405;\n    }\n    bool _1421;\n    if (_1413)\n    {\n        _1421 = uv.y <= _1257.y;\n    }\n    else\n    {\n        _1421 = _1413;\n    }\n    float _1424;\n    if (_1421)\n    {\n        _1424 = c.w;\n    }\n    else\n    {\n        _1424 = 0.0;\n    }\n    float alpha = _1424;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1252;\n    float2 param_21 = _1257;\n    float _1441 = fa_fx_a(param_19, param_20, param_21, tex, smp);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1198 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1201) / float2(fast::max(_1181.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1346)\n    {\n        float _1483 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1490 = smoothstep(_1483, _1483 + 0.0199999995529651641845703125, n);\n        float _1494 = _1483 + dis_b.x;\n        alpha *= _1490;\n        float3 param_23 = dis_a.xyz;\n        float3 _1514 = scene_rgb(param_23, xform);\n        rgb = mix(rgb, _1514, float3(((1.0 - smoothstep(_1494, _1494 + 0.0199999995529651641845703125, n)) * _1490) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1361)\n    {\n        float _1553 = ((dot(_1246 - float2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1564 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1570 = smoothstep(_1564, _1564 + 0.0199999995529651641845703125, _1553);\n        float _1574 = _1564 + burn_c.x;\n        alpha *= _1570;\n        float3 _1614 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1618 = scene_rgb(param_24, xform);\n        float3 _1621 = mix(_1614, _1618, float3((((1.0 - smoothstep(_1574, _1574 + fast::max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1553)) * _1570) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1621;\n        float3 param_25 = burn_a.xyz;\n        float3 _1626 = scene_rgb(param_25, xform);\n        rgb = mix(_1621, _1626, float3(((1.0 - smoothstep(_1574, _1574 + 0.0199999995529651641845703125, _1553)) * _1570) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1292)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1252;\n        float2 param_28 = _1257;\n        float2 param_29 = _1201;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1659 = scene_rgb(param_32, xform);\n        rgb = mix(rgb, _1659, float3((_1441 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31, tex, smp))) * inner_a.w));\n    }\n    if (_1306)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1678 = scene_rgb(param_33, xform);\n        rgb = mix(rgb, _1678, float3(flash_a.w));\n    }\n    if (_1317)\n    {\n        float _1711 = fast::max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1717 = 0.5 * _1711;\n        float3 param_34 = shine_a.xyz;\n        float3 _1735 = scene_rgb(param_34, xform);\n        rgb = mix(rgb, _1735, float3((1.0 - smoothstep(0.0, _1717, abs(((dot(_1246 - float2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1711, 1.0 + _1717, shine_b.x)))) * shine_a.w));\n    }\n    float _1746 = color.w * fade;\n    float4 acc = float4(0.0);\n    if (_1380)\n    {\n        float2 _1764 = uv - (shad_b.xy * _1201);\n        float2 param_35 = _1764;\n        float2 param_36 = _1252;\n        float2 param_37 = _1257;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37, tex, smp);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            float2 param_40 = _1764 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1201);\n            float2 param_41 = _1252;\n            float2 param_42 = _1257;\n            s += fa_fx_a(param_40, param_41, param_42, tex, smp);\n        }\n        float _1814 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1746;\n        float3 param_43 = shad_a.xyz;\n        float3 _1818 = scene_rgb(param_43, xform);\n        acc = float4(_1818 * _1814, _1814);\n    }\n    if (_1331)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1252;\n        float2 param_46 = _1257;\n        float2 param_47 = _1201;\n        float param_48 = glow_b.x;\n        float _1849 = fast::clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48, tex, smp) * glow_a.w, 0.0, 1.0) * _1746;\n        float3 param_49 = glow_a.xyz;\n        float3 _1853 = scene_rgb(param_49, xform);\n        acc = float4(_1853 * _1849, _1849) + (acc * (1.0 - _1849));\n    }\n    if (_1278)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1252;\n        float2 param_52 = _1257;\n        float2 param_53 = _1201;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1893 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55, tex, smp) * (1.0 - _1441)) * outl_a.w) * _1746;\n        float3 param_56 = outl_a.xyz;\n        float3 _1897 = scene_rgb(param_56, xform);\n        acc = float4(_1897 * _1893, _1893) + (acc * (1.0 - _1893));\n    }\n    float4 _1918 = acc;\n    float4 _1922 = float4(rgb * alpha, alpha) + (_1918 * (1.0 - alpha));\n    acc = _1922;\n    float3 _1927;\n    if (_1922.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1927 = acc.xyz / float3(acc.w);\n    }\n    else\n    {\n        _1927 = rgb;\n    }\n    return float4(_1927, acc.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _749 [[buffer(1)]], constant fa_material& _834 [[buffer(5)]], texture2d<float> tex [[texture(0)]], texture2d<float> normal_tex [[texture(1)]], texture2d<float> light_tex [[texture(2)]], texture2d<float> shadow_tex [[texture(3)]], texture2d<float> fx_emissive_tex [[texture(4)]], texture2d<float> fx_cookie_tex [[texture(5)]], texture2d<float> fx_gi_tex [[texture(6)]], texture2d<float> fa_fx_tex [[texture(7)]], sampler smp [[sampler(0)]], sampler light_smp [[sampler(1)]], sampler shadow_smp [[sampler(2)]], sampler fa_fx_smp [[sampler(11)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float mode = in.params.x;\n    bool _2851 = in.params.x > 31.5;\n    float shift;\n    float4 tint;\n    if (_2851)\n    {\n        mode -= 32.0;\n    }\n    float _2859 = mode;\n    bool _2861 = _2859 > 15.5;\n    if (_2861)\n    {\n        mode -= 16.0;\n    }\n    float _2869 = mode;\n    bool _2871 = _2869 > 7.5;\n    if (_2871)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        float2 param = in.uv;\n        out.frag_color = tex_color(param, tex, smp, in.xform) * in.color;\n        if (_2861)\n        {\n            float4 param_1 = out.frag_color;\n            float param_2 = 5.0;\n            out.frag_color = float4(lit_color(param_1, param_2, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _749, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            out.frag_color = shape_color(tex, smp, in.xform, gl_FragCoord, in.uv, in.color, in.shape_half, in.params, in.shape_rs, in.color2);\n            if (_2861)\n            {\n                float4 param_3 = out.frag_color;\n                float param_4 = 5.0;\n                out.frag_color = float4(lit_color(param_3, param_4, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _749, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), out.frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                float2 param_5 = in.uv;\n                float4 _2933 = tex_color(param_5, tex, smp, in.xform);\n                float4 _2935 = _2933 * in.color;\n                float4 param_6 = _2935;\n                float param_7 = mode;\n                float _2942 = _2935.w;\n                out.frag_color = float4(lit_color(param_6, param_7, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _749, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex), _2942);\n                if (_749.fx_rim.w > 0.5)\n                {\n                    float param_8 = _2942;\n                    float param_9 = mode;\n                    float4 _2958 = out.frag_color;\n                    float3 _2960 = _2958.xyz + rim_color(param_8, param_9, shadow_tex, shadow_smp, tex, smp, _749, in.uv, in.world_xy, fx_cookie_tex, light_smp, in.params);\n                    out.frag_color.x = _2960.x;\n                    out.frag_color.y = _2960.y;\n                    out.frag_color.z = _2960.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    out.frag_color = float4(in.color.xyz, in.color.w * tex.sample(smp, in.uv).x);\n                }\n                else\n                {\n                    float _2990 = length(in.uv);\n                    float _2993 = fwidth(_2990);\n                    float _2994 = fast::max(_2993, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = fast::clamp(((1.0 - _2990) / _2994) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = fast::clamp(((1.0 - _2990) / _2994) + 0.5, 0.0, 1.0) * fast::clamp(((_2990 - in.params.y) / _2994) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3034 = fast::clamp(1.0 - _2990, 0.0, 1.0);\n                            cov = (_3034 * _3034) * (3.0 - (2.0 * _3034));\n                        }\n                    }\n                    float3 _3043;\n                    if (_2861)\n                    {\n                        float4 param_10 = in.color;\n                        float param_11 = 5.0;\n                        _3043 = lit_color(param_10, param_11, shadow_tex, shadow_smp, smp, in.xform, gl_FragCoord, _749, in.uv, in.world_xy, fx_cookie_tex, light_smp, fx_gi_tex, normal_tex, in.params, light_tex);\n                    }\n                    else\n                    {\n                        _3043 = in.color.xyz;\n                    }\n                    out.frag_color = float4(_3043, in.color.w * cov);\n                }\n            }\n        }\n    }\n    if (_749.fx_emit.w > 0.5)\n    {\n        float3 e = _749.fx_emit.xyz;\n        if (_749.fx_emit.w > 1.5)\n        {\n            float3 param_12 = fx_emissive_tex.sample(smp, ((in.uv * _749.fx_emit_uv.xy) + _749.fx_emit_uv.zw)).xyz;\n            float param_13 = _749.fx_emit.w - 2.0;\n            float3 _3098 = fa_tex_fix(param_12, param_13);\n            e *= _3098;\n        }\n        float4 _3102 = out.frag_color;\n        float3 _3104 = _3102.xyz + e;\n        out.frag_color.x = _3104.x;\n        out.frag_color.y = _3104.y;\n        out.frag_color.z = _3104.z;\n    }\n    float param_14 = mode;\n    float4 _3436 = out.frag_color;\n    fa_inst_load(shift, tint, in.fa_inst_v0, in.fa_inst_v1);\n    QuadInput param_15 = fa_quad_input(param_14, gl_FragCoord, _749, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_16 = QuadSurface{ _3436 };\n    fragment0(param_15, param_16, in.xform, tint, _834);\n    _3436 = param_16.color;\n    out.frag_color = param_16.color;\n    if (in.fa_fx_v > 0.5)\n    {\n        float4 param_17 = out.frag_color;\n        out.frag_color = fa_fx_apply(param_17, tex, smp, in.xform, in.uv, in.color, fa_fx_tex, fa_fx_smp, in.fa_fx_v);\n    }\n    if (_2851)\n    {\n        float4 _3137 = out.frag_color;\n        float3 param_18 = in.color2.xyz;\n        float3 _3142 = scene_rgb(param_18, in.xform);\n        float3 _3146 = mix(_3137.xyz, _3142, float3(in.color2.w));\n        out.frag_color.x = _3146.x;\n        out.frag_color.y = _3146.y;\n        out.frag_color.z = _3146.z;\n    }\n    if (_2871)\n    {\n        out.frag_color = float4(mix(float3(1.0), out.frag_color.xyz, float3(out.frag_color.w)), 1.0);\n    }\n    bool _3169 = _749.fog_col.w > 0.0;\n    bool _3176;\n    if (!_3169)\n    {\n        _3176 = _749.fog_b.y > 0.0;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        float3 _3190 = float3(in.world_xy, in.world_z) - _749.fog_eye.xyz;\n        float _3196 = dot(_3190, _749.fog_c.xyz);\n        bool _3200 = _749.fog_c.w > 0.5;\n        float _3201;\n        if (_3200)\n        {\n            _3201 = _3196;\n        }\n        else\n        {\n            _3201 = length(_3190);\n        }\n        float _3213 = _3201 - _749.fog_b.x;\n        if (_3213 > 0.0)\n        {\n            float _3222 = _749.fog_col.w * _3213;\n            float tau = _3222 * _3222;\n            if (_749.fog_b.y > 0.0)\n            {\n                float _3238;\n                if (_3200)\n                {\n                    _3238 = in.world_xy.y - (_749.fog_c.y * _3196);\n                }\n                else\n                {\n                    _3238 = _749.fog_eye.y;\n                }\n                float _3259 = mix(_3238, in.world_xy.y, fast::clamp(_749.fog_b.x / _3201, 0.0, 1.0));\n                float _3263 = in.world_xy.y - _3259;\n                float _3268 = _3259 - _749.fog_b.z;\n                float _3273 = in.world_xy.y - _749.fog_b.z;\n                bool _3276 = _3268 <= 0.0;\n                bool _3277 = !_3276;\n                bool _3283;\n                if (_3277)\n                {\n                    _3283 = _749.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3283 = _3276;\n                }\n                float _3284;\n                if (_3283)\n                {\n                    _3284 = _749.fog_b.y;\n                }\n                else\n                {\n                    _3284 = _749.fog_b.y * exp(-fast::min(_749.fog_b.w * _3268, 80.0));\n                }\n                bool _3311;\n                if (_3277)\n                {\n                    _3311 = _749.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3311 = _3276;\n                }\n                float _3312;\n                if (_3311)\n                {\n                    _3312 = _749.fog_b.y * _3268;\n                }\n                else\n                {\n                    _3312 = (_749.fog_b.y * (1.0 - exp(-fast::min(_749.fog_b.w * _3268, 80.0)))) / _749.fog_b.w;\n                }\n                bool _3337 = _3273 <= 0.0;\n                bool _3344;\n                if (!_3337)\n                {\n                    _3344 = _749.fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3344 = _3337;\n                }\n                float _3345;\n                if (_3344)\n                {\n                    _3345 = _749.fog_b.y * _3273;\n                }\n                else\n                {\n                    _3345 = (_749.fog_b.y * (1.0 - exp(-fast::min(_749.fog_b.w * _3273, 80.0)))) / _749.fog_b.w;\n                }\n                float _3372;\n                if (abs(_3263) < 0.001000000047497451305389404296875)\n                {\n                    _3372 = _3284;\n                }\n                else\n                {\n                    _3372 = (_3345 - _3312) / _3263;\n                }\n                tau += (_3213 * fast::max(_3372, 0.0));\n            }\n            float4 _3395 = out.frag_color;\n            float3 _3403 = mix(_3395.xyz, _749.fog_col.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            out.frag_color.x = _3403.x;\n            out.frag_color.y = _3403.y;\n            out.frag_color.z = _3403.z;\n        }\n    }\n    return out;\n}\n\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_749",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_834",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct quad_fs_params\n{\n    float4 lit;\n    float4 ambient;\n    float4 normal_uv;\n    float4 flat_ambient;\n    float4 light_map;\n    float4 light_pos[16];\n    float4 light_color[16];\n    float4 light_shadow_v[16];\n    float4 fog_col;\n    float4 fog_b;\n    float4 fog_c;\n    float4 fog_eye;\n    float4 fa_time;\n    float4 fa_target;\n    float4 fx_emit;\n    float4 fx_emit_uv;\n    float4 fx_rim;\n    float4 fx_rim_uv;\n    float4 light_cookie[16];\n    float4 light_cookie_xf[16];\n    float4 fa_scene;\n    float4 fa_world_uv[3];\n    float4 gi_xf;\n    float4 gi_p;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float2 uv [[user(locn0)]];\n    float4 color [[user(locn1)]];\n    float2 world_xy [[user(locn3)]];\n    float2 shape_half [[user(locn5)]];\n    float3 xform [[user(locn7)]];\n    float4 fa_inst_v0 [[user(locn9), flat]];\n    float4 fa_inst_v1 [[user(locn10), flat]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_screen_uv(thread float4& gl_FragCoord, constant quad_fs_params& _164)\n{\n    float2 _171 = gl_FragCoord.xy * _164.fa_target.xy;\n    float _176 = _171.y;\n    return float2(_171.x, mix(_176, 1.0 - _176, _164.fa_target.z));\n}\n\nstatic inline __attribute__((always_inline))\nQuadInput fa_quad_input(thread const float& base_mode, thread float4& gl_FragCoord, constant quad_fs_params& _164, thread float2& uv, thread float4& color, thread float2& world_xy, thread float2& shape_half)\n{\n    bool _219 = base_mode < 0.5;\n    bool _230;\n    if (!_219)\n    {\n        _230 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _230 = _219;\n    }\n    float _231;\n    if (_230)\n    {\n        _231 = shape_half.x;\n    }\n    else\n    {\n        _231 = 0.0;\n    }\n    return QuadInput{ uv, color, world_xy, fa_screen_uv(gl_FragCoord, _164), _164.fa_time.x, base_mode, float4(0.0), _231 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& shift, thread float4& tint)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& shift, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, shift, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 scene_rgb(thread float3& c, thread float3& xform)\n{\n    if (xform.x > 0.5)\n    {\n        float3 param = c;\n        float3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_scene_rgb(thread const float3& c, thread float3& xform)\n{\n    float3 param = c;\n    float3 _145 = scene_rgb(param, xform);\n    return _145;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fragment0(thread const QuadInput& i, thread QuadSurface& s, thread float3& xform, thread float4& tint, constant fa_material& _256)\n{\n    float3 param = tint.xyz;\n    float3 _259 = fa_scene_rgb(param, xform) * _256.boost;\n    s.color.x = _259.x;\n    s.color.y = _259.y;\n    s.color.z = _259.z;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant quad_fs_params& _164 [[buffer(1)]], constant fa_material& _256 [[buffer(5)]], texture2d<float> tex [[texture(0)]], sampler smp [[sampler(0)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float4 _286 = tex.sample(smp, in.uv);\n    float3 param = _286.xyz;\n    float param_1 = in.xform.y;\n    float3 _295 = fa_tex_fix(param, param_1);\n    out.frag_color = float4(_295, _286.w) * in.color;\n    float param_2 = 0.0;\n    float4 _351 = out.frag_color;\n    float shift;\n    float4 tint;\n    fa_inst_load(shift, tint, in.fa_inst_v0, in.fa_inst_v1);\n    QuadInput param_3 = fa_quad_input(param_2, gl_FragCoord, _164, in.uv, in.color, in.world_xy, in.shape_half);\n    QuadSurface param_4 = QuadSurface{ _351 };\n    fragment0(param_3, param_4, in.xform, tint, _256);\n    _351 = param_4.color;\n    out.frag_color = param_4.color;\n    return out;\n}\n\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_164",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_256",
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
