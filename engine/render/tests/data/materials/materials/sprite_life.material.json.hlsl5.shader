{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _171 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _171;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _735_lit : packoffset(c0);\n    float4 _735_ambient : packoffset(c1);\n    float4 _735_normal_uv : packoffset(c2);\n    float4 _735_flat_ambient : packoffset(c3);\n    float4 _735_light_map : packoffset(c4);\n    float4 _735_light_pos[16] : packoffset(c5);\n    float4 _735_light_color[16] : packoffset(c21);\n    float4 _735_light_shadow_v[16] : packoffset(c37);\n    float4 _735_fog_col : packoffset(c53);\n    float4 _735_fog_b : packoffset(c54);\n    float4 _735_fog_c : packoffset(c55);\n    float4 _735_fog_eye : packoffset(c56);\n    float4 _735_fa_time : packoffset(c57);\n    float4 _735_fa_target : packoffset(c58);\n    float4 _735_fx_emit : packoffset(c59);\n    float4 _735_fx_emit_uv : packoffset(c60);\n    float4 _735_fx_rim : packoffset(c61);\n    float4 _735_fx_rim_uv : packoffset(c62);\n    float4 _735_light_cookie[16] : packoffset(c63);\n    float4 _735_light_cookie_xf[16] : packoffset(c79);\n    float4 _735_fa_scene : packoffset(c95);\n    float4 _735_fa_world_uv[3] : packoffset(c96);\n    float4 _735_gi_xf : packoffset(c99);\n    float4 _735_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _691 = tex.Sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1958 = (world_xy * _735_gi_xf.xy) + _735_gi_xf.zw;\n    float4 _1965 = fx_gi_tex.SampleLevel(light_smp, _1958, 0.0f);\n    float _1968 = _1958.x;\n    bool _1969 = _1968 >= 0.0f;\n    bool _1975;\n    if (_1969)\n    {\n        _1975 = _1958.y >= 0.0f;\n    }\n    else\n    {\n        _1975 = _1969;\n    }\n    bool _1981;\n    if (_1975)\n    {\n        _1981 = _1968 <= 1.0f;\n    }\n    else\n    {\n        _1981 = _1975;\n    }\n    bool _1987;\n    if (_1981)\n    {\n        _1987 = _1958.y <= 1.0f;\n    }\n    else\n    {\n        _1987 = _1981;\n    }\n    bool _1994;\n    if (_1987)\n    {\n        _1994 = _1965.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _1994 = _1987;\n    }\n    float3 _1995;\n    if (_1994)\n    {\n        _1995 = (_1965.xyz / _1965.w.xxx) * _735_gi_p.x;\n    }\n    else\n    {\n        _1995 = 0.0f.xxx;\n    }\n    return _1995;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _182 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_182.x * 255.0f) + 0.5f) * 256.0f) + floor((_182.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0f * floor(_284 * 0.0009765625f));\n    float _297 = _294 + 1.0f;\n    float i1 = _297;\n    if (_297 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0f;\n    if (_334 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _345 = atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0f)\n        {\n            _348 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875f;\n        float _367 = min((size * 10.0f) / _334, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0f * floor(_393 * 0.0009765625f));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _439 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _334)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _463 = 1.0f - (0.800000011920928955078125f * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _219 = atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0f)\n    {\n        _222 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875f;\n    float _239 = min(floor(_234), 1023.0f);\n    float _246 = _239 + 1.0f;\n    float i1 = _246;\n    if (_246 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5f, 0.0f, 1.0f), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5f;\n    float2 c = float2(_548, 0.5f - _544.y);\n    bool _556 = _548 >= 0.0f;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0f;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0f;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0f;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = clamp(_576, 0.001953125f.xx, 0.998046875f.xx);\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_735_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _735_light_cookie[i];\n    float4 param_1 = _735_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1932 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1932.xy, 0.0f);\n    return cookie_value(param_3) * _1932.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2017 = _735_lit.y > 0.5f;\n    if (_2017)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _735_normal_uv.xy) + _735_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2041 = fa_tex_fix(param, param_1);\n        float3 _2044 = (_2041 * 2.0f) - 1.0f.xxx;\n        float _2051 = cos(params.y);\n        float _2053 = sin(params.y);\n        n = normalize(float3((float2(_2051, _2053) * _2044.x) + ((float2(-_2053, _2051) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2044.y), max(_2044.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2086 = !_2017;\n    bool _2092;\n    if (_2086)\n    {\n        _2092 = _735_lit.z > 0.5f;\n    }\n    else\n    {\n        _2092 = _2086;\n    }\n    float3 _2095;\n    if (_2092)\n    {\n        _2095 = _735_flat_ambient.xyz;\n    }\n    else\n    {\n        _2095 = _735_ambient.xyz;\n    }\n    float3 total = _2095;\n    if (_735_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2120;\n    if (_2092)\n    {\n        _2120 = _735_lit.z < 1.5f;\n    }\n    else\n    {\n        _2120 = _2092;\n    }\n    if (_2120)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _735_light_map.xy, 0.0f).xyz * _735_light_map.z);\n    }\n    float3 l;\n    float _2246;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2157;\n        if (!_2092)\n        {\n            _2157 = float(i) >= _735_lit.x;\n        }\n        else\n        {\n            _2157 = _2092;\n        }\n        if (_2157)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            l = _735_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2183 = _735_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2183) / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            float3 _2202 = float3(_2183, _735_light_pos[i].z);\n            l = _2202 / max(length(_2202), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _735_light_shadow_v[i].x;\n                float param_3 = _735_light_shadow_v[i].y;\n                float2 param_4 = -_2183;\n                float param_5 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2183;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2017)\n        {\n            _2246 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2246 = 1.0f;\n        }\n        total += (_735_light_color[i].xyz * (att * _2246));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2496 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2500 = uv * _2496;\n    float _2506 = _2496.x;\n    float _2508 = _2496.y;\n    float _2510 = clamp(shape_rs.x, 0.0f, min(_2506, _2508));\n    float2 _2521 = (abs(_2500) - _2496) + _2510.xx;\n    float d = (length(max(_2521, 0.0f.xx)) + min(max(_2521.x, _2521.y), 0.0f)) - _2510;\n    float ax = params.y;\n    bool _2542 = params.y > 15.0f;\n    if (_2542)\n    {\n        ax -= 20.0f;\n    }\n    float _2553;\n    if (ax <= (-1.5f))\n    {\n        _2553 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2553 = 0.0f;\n    }\n    if (_2553 > 0.0f)\n    {\n        float _2567 = _2553 * 0.5f;\n        d = abs(d + _2567) - _2567;\n    }\n    float _2575 = fwidth(d);\n    float _2576 = max(_2575, 9.9999997473787516355514526367188e-05f);\n    float _2586 = clamp(0.5f - (d / max(shape_rs.y, _2576)), 0.0f, 1.0f);\n    float _2591;\n    if (shape_rs.y > _2576)\n    {\n        _2591 = (_2586 * _2586) * (3.0f - (2.0f * _2586));\n    }\n    else\n    {\n        _2591 = _2586;\n    }\n    float4 c = color;\n    bool _2611 = (_2553 <= 0.0f) && (ax > (-0.5f));\n    if (_2611)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2626 = cos(ax);\n            float _2628 = sin(ax);\n            g = ((dot(_2500, float2(_2626, _2628)) / max((abs(_2626) * _2506) + (abs(_2628) * _2508), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2542)\n        {\n            float4 _2671 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2671;\n            float3 param = _2671.xyz;\n            float param_1 = xform.y;\n            float3 _2678 = fa_tex_fix(param, param_1);\n            float4 _3520 = c;\n            _3520.x = _2678.x;\n            _3520.y = _2678.y;\n            _3520.z = _2678.z;\n            c = _3520;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2690 = scene_rgb(param_2);\n            float4 _2715 = lerp(float4(color.xyz * color.w, color.w), float4(_2690 * color2.w, color2.w), g.xxxx);\n            float _2717 = _2715.w;\n            float3 _2719;\n            if (_2717 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2719 = _2715.xyz / _2717.xxx;\n            }\n            else\n            {\n                _2719 = color.xyz;\n            }\n            c = float4(_2719, _2717);\n        }\n    }\n    float4 _3529 = c;\n    _3529.w = _3529.w * _2591;\n    c = _3529;\n    if (_2611 || (shape_rs.y > 0.0f))\n    {\n        float _2760 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2769 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2769 + (_2760 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2775 = fa_srgb_to_linear(param_4);\n            float4 _3532 = c;\n            _3532.x = _2775.x;\n            _3532.y = _2775.y;\n            _3532.z = _2775.z;\n            c = _3532;\n        }\n        else\n        {\n            float4 _2785 = c;\n            float3 _2788 = _2785.xyz + (_2760 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3539 = _2785;\n            _3539.x = _2788.x;\n            _3539.y = _2788.y;\n            _3539.z = _2788.z;\n            c = _3539;\n        }\n        float4 _3544 = c;\n        _3544.w = clamp(_3544.w + ((_2760 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3544.w)), 0.0f, 1.0f);\n        c = _3544;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2283 = float2(_735_fx_rim_uv.x, 0.0f);\n    float4 _2285 = tex.Sample(smp, uv - _2283);\n    float _2286 = _2285.w;\n    float4 _2296 = tex.Sample(smp, uv + _2283);\n    float _2297 = _2296.w;\n    float2 _2305 = float2(0.0f, _735_fx_rim_uv.y);\n    float4 _2307 = tex.Sample(smp, uv - _2305);\n    float _2308 = _2307.w;\n    float4 _2318 = tex.Sample(smp, uv + _2305);\n    float _2319 = _2318.w;\n    float _2334 = _2286 - _2297;\n    float _2337 = _2319 - _2308;\n    float _2347 = cos(params.y);\n    float _2349 = sin(params.y);\n    float2 _2375 = ((float2(_2347, _2349) * _2334) + ((float2(-_2349, _2347) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2337)) / max(length(float2(_2334, _2337)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            to_l = _735_light_pos[i].xy / max(length(_735_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2421 = _735_light_pos[i].xy - world_xy;\n            float _2424 = length(_2421);\n            att = pow(clamp(1.0f - (_2424 / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            to_l = _2421 / max(_2424, 9.9999997473787516355514526367188e-05f).xx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _735_light_shadow_v[i].x;\n                float param_1 = _735_light_shadow_v[i].y;\n                float2 param_2 = -_2421;\n                float param_3 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2421;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_735_light_color[i].xyz * (att * max(dot(_2375, to_l), 0.0f)));\n    }\n    return (sum * _735_fx_rim.xyz) * (a0 * (1.0f - min(min(_2286, _2297), min(_2308, _2319))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _741 = gl_FragCoord.xy * _735_fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, lerp(_745, 1.0f - _745, _735_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5f;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    QuadInput _3420 = { uv, color, world_xy, fa_screen_uv(), _735_fa_time.x, base_mode, 0.0f.xxxx, _795 };\n    return _3420;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _847 = p.x >= lo.x;\n    bool _855;\n    if (_847)\n    {\n        _855 = p.y >= lo.y;\n    }\n    else\n    {\n        _855 = _847;\n    }\n    bool _863;\n    if (_855)\n    {\n        _863 = p.x <= hi.x;\n    }\n    else\n    {\n        _863 = _855;\n    }\n    bool _871;\n    if (_863)\n    {\n        _871 = p.y <= hi.y;\n    }\n    else\n    {\n        _871 = _863;\n    }\n    return _871 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1047 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1057 = _1047 + dot(_1047, _1047.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1057.x + _1057.y) * _1057.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1071 = floor(p);\n    float2 _1074 = frac(p);\n    float2 _1082 = (_1074 * _1074) * (3.0f.xx - (_1074 * 2.0f));\n    float2 param = _1071;\n    float2 param_1 = _1071 + float2(1.0f, 0.0f);\n    float _1093 = _1082.x;\n    float2 param_2 = _1071 + float2(0.0f, 1.0f);\n    float2 param_3 = _1071 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1093), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1093), _1082.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _880 = float((i % 3) - 1);\n    float2 d = float2(_880, float((i / 3) - 1));\n    bool _888 = _880 != 0.0f;\n    bool _894;\n    if (_888)\n    {\n        _894 = d.y != 0.0f;\n    }\n    else\n    {\n        _894 = _888;\n    }\n    if (_894 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _957;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _923 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _923;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _923) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _955 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _957 = min(m, _955);\n            }\n            else\n            {\n                _957 = max(m, _955);\n            }\n            m = _957;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _990 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _996 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _990) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_996 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1141 = int(fa_fx_v + 0.5f);\n    int t = _1141;\n    int param = _1141;\n    float4 _1145 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1150 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1155 = fa_fx_texel(param_2);\n    t += 3;\n    int _1162 = int(_1145.x + 0.5f);\n    float2 _1165 = _1155.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1170 = _1150.xy;\n    float2 lo = _1170;\n    float2 _1173 = _1150.zw;\n    float2 hi = _1173;\n    if (_1145.y > 0.5f)\n    {\n        float2 _1188 = floor(((uv - _1170) / _1173) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1188;\n        float2 _1195 = _1170 + (_1188 * _1173);\n        lo = _1195;\n        hi = _1195 + _1155.zw;\n    }\n    float2 _1210 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1215 = _1165 * 0.00999999977648258209228515625f;\n    float2 _1216 = lo - _1215;\n    float2 _1221 = hi + _1215;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1242 = (_1162 & 1) != 0;\n    if (_1242)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1256 = (_1162 & 2) != 0;\n    if (_1256)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1270 = (_1162 & 4) != 0;\n    if (_1270)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1281 = (_1162 & 8) != 0;\n    if (_1281)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1295 = (_1162 & 16) != 0;\n    if (_1295)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1310 = (_1162 & 32) != 0;\n    if (_1310)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1325 = (_1162 & 64) != 0;\n    if (_1325)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1344 = (_1162 & 128) != 0;\n    if (_1344)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1361 = uv.x >= _1216.x;\n    bool _1369;\n    if (_1361)\n    {\n        _1369 = uv.y >= _1216.y;\n    }\n    else\n    {\n        _1369 = _1361;\n    }\n    bool _1377;\n    if (_1369)\n    {\n        _1377 = uv.x <= _1221.x;\n    }\n    else\n    {\n        _1377 = _1369;\n    }\n    bool _1385;\n    if (_1377)\n    {\n        _1385 = uv.y <= _1221.y;\n    }\n    else\n    {\n        _1385 = _1377;\n    }\n    float _1388;\n    if (_1385)\n    {\n        _1388 = c.w;\n    }\n    else\n    {\n        _1388 = 0.0f;\n    }\n    float alpha = _1388;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1216;\n    float2 param_21 = _1221;\n    float _1405 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1162 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1165) / max(_1145.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1310)\n    {\n        float _1447 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1454 = smoothstep(_1447, _1447 + 0.0199999995529651641845703125f, n);\n        float _1458 = _1447 + dis_b.x;\n        alpha *= _1454;\n        float3 param_23 = dis_a.xyz;\n        float3 _1478 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1478, (((1.0f - smoothstep(_1458, _1458 + 0.0199999995529651641845703125f, n)) * _1454) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1325)\n    {\n        float _1517 = ((dot(_1210 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1528 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1534 = smoothstep(_1528, _1528 + 0.0199999995529651641845703125f, _1517);\n        float _1538 = _1528 + burn_c.x;\n        alpha *= _1534;\n        float3 _1578 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1582 = scene_rgb(param_24);\n        float3 _1585 = lerp(_1578, _1582, ((((1.0f - smoothstep(_1538, _1538 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1517)) * _1534) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1585;\n        float3 param_25 = burn_a.xyz;\n        float3 _1590 = scene_rgb(param_25);\n        rgb = lerp(_1585, _1590, (((1.0f - smoothstep(_1538, _1538 + 0.0199999995529651641845703125f, _1517)) * _1534) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1256)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1216;\n        float2 param_28 = _1221;\n        float2 param_29 = _1165;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1623 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1623, ((_1405 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1270)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1642 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1642, flash_a.w.xxx);\n    }\n    if (_1281)\n    {\n        float _1675 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1681 = 0.5f * _1675;\n        float3 param_34 = shine_a.xyz;\n        float3 _1699 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1699, ((1.0f - smoothstep(0.0f, _1681, abs(((dot(_1210 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1675, 1.0f + _1681, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1710 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1344)\n    {\n        float2 _1728 = uv - (shad_b.xy * _1165);\n        float2 param_35 = _1728;\n        float2 param_36 = _1216;\n        float2 param_37 = _1221;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1728 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1165);\n            float2 param_41 = _1216;\n            float2 param_42 = _1221;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1778 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1710;\n        float3 param_43 = shad_a.xyz;\n        float3 _1782 = scene_rgb(param_43);\n        acc = float4(_1782 * _1778, _1778);\n    }\n    if (_1295)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1216;\n        float2 param_46 = _1221;\n        float2 param_47 = _1165;\n        float param_48 = glow_b.x;\n        float _1813 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1710;\n        float3 param_49 = glow_a.xyz;\n        float3 _1817 = scene_rgb(param_49);\n        acc = float4(_1817 * _1813, _1813) + (acc * (1.0f - _1813));\n    }\n    if (_1242)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1216;\n        float2 param_52 = _1221;\n        float2 param_53 = _1165;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1857 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1405)) * outl_a.w) * _1710;\n        float3 param_56 = outl_a.xyz;\n        float3 _1861 = scene_rgb(param_56);\n        acc = float4(_1861 * _1857, _1857) + (acc * (1.0f - _1857));\n    }\n    float4 _1882 = acc;\n    float4 _1886 = float4(rgb * alpha, alpha) + (_1882 * (1.0f - alpha));\n    acc = _1886;\n    float3 _1891;\n    if (_1886.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1891 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1891 = rgb;\n    }\n    return float4(_1891, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2815 = params.x > 31.5f;\n    if (_2815)\n    {\n        mode -= 32.0f;\n    }\n    float _2823 = mode;\n    bool _2825 = _2823 > 15.5f;\n    if (_2825)\n    {\n        mode -= 16.0f;\n    }\n    float _2833 = mode;\n    bool _2835 = _2833 > 7.5f;\n    if (_2835)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2825)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2825)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2897 = tex_color(param_5);\n                float4 _2899 = _2897 * color;\n                float4 param_6 = _2899;\n                float param_7 = mode;\n                float _2906 = _2899.w;\n                frag_color = float4(lit_color(param_6, param_7), _2906);\n                if (_735_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2906;\n                    float param_9 = mode;\n                    float4 _2922 = frag_color;\n                    float3 _2924 = _2922.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2924.x;\n                    frag_color.y = _2924.y;\n                    frag_color.z = _2924.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2954 = length(uv);\n                    float _2957 = fwidth(_2954);\n                    float _2958 = max(_2957, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2954) / _2958) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2954) / _2958) + 0.5f, 0.0f, 1.0f) * clamp(((_2954 - params.y) / _2958) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _2998 = clamp(1.0f - _2954, 0.0f, 1.0f);\n                            cov = (_2998 * _2998) * (3.0f - (2.0f * _2998));\n                        }\n                    }\n                    float3 _3007;\n                    if (_2825)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3007 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3007 = color.xyz;\n                    }\n                    frag_color = float4(_3007, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735_fx_emit.w > 0.5f)\n    {\n        float3 e = _735_fx_emit.xyz;\n        if (_735_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _735_fx_emit_uv.xy) + _735_fx_emit_uv.zw).xyz;\n            float param_13 = _735_fx_emit.w - 2.0f;\n            float3 _3062 = fa_tex_fix(param_12, param_13);\n            e *= _3062;\n        }\n        float4 _3066 = frag_color;\n        float3 _3068 = _3066.xyz + e;\n        frag_color.x = _3068.x;\n        frag_color.y = _3068.y;\n        frag_color.z = _3068.z;\n    }\n    float param_14 = mode;\n    float4 _3400 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3402 = { _3400 };\n    QuadSurface param_16 = _3402;\n    fragment(param_15, param_16);\n    _3400 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2815)\n    {\n        float4 _3101 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3106 = scene_rgb(param_18);\n        float3 _3110 = lerp(_3101.xyz, _3106, color2.w.xxx);\n        frag_color.x = _3110.x;\n        frag_color.y = _3110.y;\n        frag_color.z = _3110.z;\n    }\n    if (_2835)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3133 = _735_fog_col.w > 0.0f;\n    bool _3140;\n    if (!_3133)\n    {\n        _3140 = _735_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3140 = _3133;\n    }\n    if (_3140)\n    {\n        float3 _3154 = float3(world_xy, world_z) - _735_fog_eye.xyz;\n        float _3160 = dot(_3154, _735_fog_c.xyz);\n        bool _3164 = _735_fog_c.w > 0.5f;\n        float _3165;\n        if (_3164)\n        {\n            _3165 = _3160;\n        }\n        else\n        {\n            _3165 = length(_3154);\n        }\n        float _3177 = _3165 - _735_fog_b.x;\n        if (_3177 > 0.0f)\n        {\n            float _3186 = _735_fog_col.w * _3177;\n            float tau = _3186 * _3186;\n            if (_735_fog_b.y > 0.0f)\n            {\n                float _3202;\n                if (_3164)\n                {\n                    _3202 = world_xy.y - (_735_fog_c.y * _3160);\n                }\n                else\n                {\n                    _3202 = _735_fog_eye.y;\n                }\n                float _3223 = lerp(_3202, world_xy.y, clamp(_735_fog_b.x / _3165, 0.0f, 1.0f));\n                float _3227 = world_xy.y - _3223;\n                float _3232 = _3223 - _735_fog_b.z;\n                float _3237 = world_xy.y - _735_fog_b.z;\n                bool _3240 = _3232 <= 0.0f;\n                bool _3241 = !_3240;\n                bool _3247;\n                if (_3241)\n                {\n                    _3247 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3247 = _3240;\n                }\n                float _3248;\n                if (_3247)\n                {\n                    _3248 = _735_fog_b.y;\n                }\n                else\n                {\n                    _3248 = _735_fog_b.y * exp(-min(_735_fog_b.w * _3232, 80.0f));\n                }\n                bool _3275;\n                if (_3241)\n                {\n                    _3275 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3275 = _3240;\n                }\n                float _3276;\n                if (_3275)\n                {\n                    _3276 = _735_fog_b.y * _3232;\n                }\n                else\n                {\n                    _3276 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3232, 80.0f)))) / _735_fog_b.w;\n                }\n                bool _3301 = _3237 <= 0.0f;\n                bool _3308;\n                if (!_3301)\n                {\n                    _3308 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3308 = _3301;\n                }\n                float _3309;\n                if (_3308)\n                {\n                    _3309 = _735_fog_b.y * _3237;\n                }\n                else\n                {\n                    _3309 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3237, 80.0f)))) / _735_fog_b.w;\n                }\n                float _3336;\n                if (abs(_3227) < 0.001000000047497451305389404296875f)\n                {\n                    _3336 = _3248;\n                }\n                else\n                {\n                    _3336 = (_3309 - _3276) / _3227;\n                }\n                tau += (_3177 * max(_3336, 0.0f));\n            }\n            float4 _3359 = frag_color;\n            float3 _3367 = lerp(_3359.xyz, _735_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3367.x;\n            frag_color.y = _3367.y;\n            frag_color.z = _3367.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_735",
            "hlsl_register_b_n": 1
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "shadow_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 1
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _321 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _321;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvoid frag_main()\n{\n    float4 _234 = tex.Sample(smp, uv);\n    float3 param = _234.xyz;\n    float param_1 = xform.y;\n    float3 _245 = fa_tex_fix(param, param_1);\n    frag_color = float4(_245, _234.w) * color;\n    float param_2 = 0.0f;\n    float4 _301 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _303 = { _301 };\n    QuadSurface param_4 = _303;\n    fragment(param_3, param_4);\n    _301 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_131",
            "hlsl_register_b_n": 1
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
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
