{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _735_lit : packoffset(c0);\n    float4 _735_ambient : packoffset(c1);\n    float4 _735_normal_uv : packoffset(c2);\n    float4 _735_flat_ambient : packoffset(c3);\n    float4 _735_light_map : packoffset(c4);\n    float4 _735_light_pos[16] : packoffset(c5);\n    float4 _735_light_color[16] : packoffset(c21);\n    float4 _735_light_shadow_v[16] : packoffset(c37);\n    float4 _735_fog_col : packoffset(c53);\n    float4 _735_fog_b : packoffset(c54);\n    float4 _735_fog_c : packoffset(c55);\n    float4 _735_fog_eye : packoffset(c56);\n    float4 _735_fa_time : packoffset(c57);\n    float4 _735_fa_target : packoffset(c58);\n    float4 _735_fx_emit : packoffset(c59);\n    float4 _735_fx_emit_uv : packoffset(c60);\n    float4 _735_fx_rim : packoffset(c61);\n    float4 _735_fx_rim_uv : packoffset(c62);\n    float4 _735_light_cookie[16] : packoffset(c63);\n    float4 _735_light_cookie_xf[16] : packoffset(c79);\n    float4 _735_fa_scene : packoffset(c95);\n    float4 _735_fa_world_uv[3] : packoffset(c96);\n    float4 _735_gi_xf : packoffset(c99);\n    float4 _735_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _811_cut : packoffset(c0);\n    float _811_fa_pad0 : packoffset(c0.y);\n    float _811_fa_pad1 : packoffset(c0.z);\n    float _811_fa_pad2 : packoffset(c0.w);\n    float _811_cutY : packoffset(c1);\n    float _811_fa_pad3 : packoffset(c1.y);\n    float _811_fa_pad4 : packoffset(c1.z);\n    float _811_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _691 = tex.Sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1969 = (world_xy * _735_gi_xf.xy) + _735_gi_xf.zw;\n    float4 _1976 = fx_gi_tex.SampleLevel(light_smp, _1969, 0.0f);\n    float _1979 = _1969.x;\n    bool _1980 = _1979 >= 0.0f;\n    bool _1986;\n    if (_1980)\n    {\n        _1986 = _1969.y >= 0.0f;\n    }\n    else\n    {\n        _1986 = _1980;\n    }\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1979 <= 1.0f;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1998;\n    if (_1992)\n    {\n        _1998 = _1969.y <= 1.0f;\n    }\n    else\n    {\n        _1998 = _1992;\n    }\n    bool _2005;\n    if (_1998)\n    {\n        _2005 = _1976.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    float3 _2006;\n    if (_2005)\n    {\n        _2006 = (_1976.xyz / _1976.w.xxx) * _735_gi_p.x;\n    }\n    else\n    {\n        _2006 = 0.0f.xxx;\n    }\n    return _2006;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _182 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_182.x * 255.0f) + 0.5f) * 256.0f) + floor((_182.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0f * floor(_284 * 0.0009765625f));\n    float _297 = _294 + 1.0f;\n    float i1 = _297;\n    if (_297 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0f;\n    if (_334 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _345 = atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0f)\n        {\n            _348 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875f;\n        float _367 = min((size * 10.0f) / _334, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0f * floor(_393 * 0.0009765625f));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _439 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _334)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _463 = 1.0f - (0.800000011920928955078125f * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _219 = atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0f)\n    {\n        _222 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875f;\n    float _239 = min(floor(_234), 1023.0f);\n    float _246 = _239 + 1.0f;\n    float i1 = _246;\n    if (_246 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5f, 0.0f, 1.0f), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5f;\n    float2 c = float2(_548, 0.5f - _544.y);\n    bool _556 = _548 >= 0.0f;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0f;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0f;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0f;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = clamp(_576, 0.001953125f.xx, 0.998046875f.xx);\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_735_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _735_light_cookie[i];\n    float4 param_1 = _735_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1943 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1943.xy, 0.0f);\n    return cookie_value(param_3) * _1943.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2028 = _735_lit.y > 0.5f;\n    if (_2028)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _735_normal_uv.xy) + _735_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2052 = fa_tex_fix(param, param_1);\n        float3 _2055 = (_2052 * 2.0f) - 1.0f.xxx;\n        float _2062 = cos(params.y);\n        float _2064 = sin(params.y);\n        n = normalize(float3((float2(_2062, _2064) * _2055.x) + ((float2(-_2064, _2062) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2055.y), max(_2055.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2097 = !_2028;\n    bool _2103;\n    if (_2097)\n    {\n        _2103 = _735_lit.z > 0.5f;\n    }\n    else\n    {\n        _2103 = _2097;\n    }\n    float3 _2106;\n    if (_2103)\n    {\n        _2106 = _735_flat_ambient.xyz;\n    }\n    else\n    {\n        _2106 = _735_ambient.xyz;\n    }\n    float3 total = _2106;\n    if (_735_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2131;\n    if (_2103)\n    {\n        _2131 = _735_lit.z < 1.5f;\n    }\n    else\n    {\n        _2131 = _2103;\n    }\n    if (_2131)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _735_light_map.xy, 0.0f).xyz * _735_light_map.z);\n    }\n    float3 l;\n    float _2257;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2168;\n        if (!_2103)\n        {\n            _2168 = float(i) >= _735_lit.x;\n        }\n        else\n        {\n            _2168 = _2103;\n        }\n        if (_2168)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            l = _735_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2194 = _735_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2194) / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            float3 _2213 = float3(_2194, _735_light_pos[i].z);\n            l = _2213 / max(length(_2213), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _735_light_shadow_v[i].x;\n                float param_3 = _735_light_shadow_v[i].y;\n                float2 param_4 = -_2194;\n                float param_5 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2194;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2028)\n        {\n            _2257 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2257 = 1.0f;\n        }\n        total += (_735_light_color[i].xyz * (att * _2257));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2507 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2511 = uv * _2507;\n    float _2517 = _2507.x;\n    float _2519 = _2507.y;\n    float _2521 = clamp(shape_rs.x, 0.0f, min(_2517, _2519));\n    float2 _2532 = (abs(_2511) - _2507) + _2521.xx;\n    float d = (length(max(_2532, 0.0f.xx)) + min(max(_2532.x, _2532.y), 0.0f)) - _2521;\n    float ax = params.y;\n    bool _2553 = params.y > 15.0f;\n    if (_2553)\n    {\n        ax -= 20.0f;\n    }\n    float _2564;\n    if (ax <= (-1.5f))\n    {\n        _2564 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2564 = 0.0f;\n    }\n    if (_2564 > 0.0f)\n    {\n        float _2578 = _2564 * 0.5f;\n        d = abs(d + _2578) - _2578;\n    }\n    float _2586 = fwidth(d);\n    float _2587 = max(_2586, 9.9999997473787516355514526367188e-05f);\n    float _2597 = clamp(0.5f - (d / max(shape_rs.y, _2587)), 0.0f, 1.0f);\n    float _2602;\n    if (shape_rs.y > _2587)\n    {\n        _2602 = (_2597 * _2597) * (3.0f - (2.0f * _2597));\n    }\n    else\n    {\n        _2602 = _2597;\n    }\n    float4 c = color;\n    bool _2622 = (_2564 <= 0.0f) && (ax > (-0.5f));\n    if (_2622)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2637 = cos(ax);\n            float _2639 = sin(ax);\n            g = ((dot(_2511, float2(_2637, _2639)) / max((abs(_2637) * _2517) + (abs(_2639) * _2519), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2553)\n        {\n            float4 _2682 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2682;\n            float3 param = _2682.xyz;\n            float param_1 = xform.y;\n            float3 _2689 = fa_tex_fix(param, param_1);\n            float4 _3531 = c;\n            _3531.x = _2689.x;\n            _3531.y = _2689.y;\n            _3531.z = _2689.z;\n            c = _3531;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2701 = scene_rgb(param_2);\n            float4 _2726 = lerp(float4(color.xyz * color.w, color.w), float4(_2701 * color2.w, color2.w), g.xxxx);\n            float _2728 = _2726.w;\n            float3 _2730;\n            if (_2728 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2730 = _2726.xyz / _2728.xxx;\n            }\n            else\n            {\n                _2730 = color.xyz;\n            }\n            c = float4(_2730, _2728);\n        }\n    }\n    float4 _3540 = c;\n    _3540.w = _3540.w * _2602;\n    c = _3540;\n    if (_2622 || (shape_rs.y > 0.0f))\n    {\n        float _2771 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2780 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2780 + (_2771 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2786 = fa_srgb_to_linear(param_4);\n            float4 _3543 = c;\n            _3543.x = _2786.x;\n            _3543.y = _2786.y;\n            _3543.z = _2786.z;\n            c = _3543;\n        }\n        else\n        {\n            float4 _2796 = c;\n            float3 _2799 = _2796.xyz + (_2771 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3550 = _2796;\n            _3550.x = _2799.x;\n            _3550.y = _2799.y;\n            _3550.z = _2799.z;\n            c = _3550;\n        }\n        float4 _3555 = c;\n        _3555.w = clamp(_3555.w + ((_2771 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3555.w)), 0.0f, 1.0f);\n        c = _3555;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2294 = float2(_735_fx_rim_uv.x, 0.0f);\n    float4 _2296 = tex.Sample(smp, uv - _2294);\n    float _2297 = _2296.w;\n    float4 _2307 = tex.Sample(smp, uv + _2294);\n    float _2308 = _2307.w;\n    float2 _2316 = float2(0.0f, _735_fx_rim_uv.y);\n    float4 _2318 = tex.Sample(smp, uv - _2316);\n    float _2319 = _2318.w;\n    float4 _2329 = tex.Sample(smp, uv + _2316);\n    float _2330 = _2329.w;\n    float _2345 = _2297 - _2308;\n    float _2348 = _2330 - _2319;\n    float _2358 = cos(params.y);\n    float _2360 = sin(params.y);\n    float2 _2386 = ((float2(_2358, _2360) * _2345) + ((float2(-_2360, _2358) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2348)) / max(length(float2(_2345, _2348)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            to_l = _735_light_pos[i].xy / max(length(_735_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2432 = _735_light_pos[i].xy - world_xy;\n            float _2435 = length(_2432);\n            att = pow(clamp(1.0f - (_2435 / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            to_l = _2432 / max(_2435, 9.9999997473787516355514526367188e-05f).xx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _735_light_shadow_v[i].x;\n                float param_1 = _735_light_shadow_v[i].y;\n                float2 param_2 = -_2432;\n                float param_3 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2432;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_735_light_color[i].xyz * (att * max(dot(_2386, to_l), 0.0f)));\n    }\n    return (sum * _735_fx_rim.xyz) * (a0 * (1.0f - min(min(_2297, _2308), min(_2319, _2330))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _741 = gl_FragCoord.xy * _735_fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, lerp(_745, 1.0f - _745, _735_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5f;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    QuadInput _3431 = { uv, color, world_xy, fa_screen_uv(), _735_fa_time.x, base_mode, 0.0f.xxxx, _795 };\n    return _3431;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _814 = i.screen_uv.x < _811_cut;\n    bool _823;\n    if (!_814)\n    {\n        _823 = i.screen_uv.y < _811_cutY;\n    }\n    else\n    {\n        _823 = _814;\n    }\n    if (_823)\n    {\n        discard;\n    }\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _858 = p.x >= lo.x;\n    bool _866;\n    if (_858)\n    {\n        _866 = p.y >= lo.y;\n    }\n    else\n    {\n        _866 = _858;\n    }\n    bool _874;\n    if (_866)\n    {\n        _874 = p.x <= hi.x;\n    }\n    else\n    {\n        _874 = _866;\n    }\n    bool _882;\n    if (_874)\n    {\n        _882 = p.y <= hi.y;\n    }\n    else\n    {\n        _882 = _874;\n    }\n    return _882 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1058 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1068 = _1058 + dot(_1058, _1058.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1068.x + _1068.y) * _1068.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1082 = floor(p);\n    float2 _1085 = frac(p);\n    float2 _1093 = (_1085 * _1085) * (3.0f.xx - (_1085 * 2.0f));\n    float2 param = _1082;\n    float2 param_1 = _1082 + float2(1.0f, 0.0f);\n    float _1104 = _1093.x;\n    float2 param_2 = _1082 + float2(0.0f, 1.0f);\n    float2 param_3 = _1082 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1104), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1104), _1093.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _891 = float((i % 3) - 1);\n    float2 d = float2(_891, float((i / 3) - 1));\n    bool _899 = _891 != 0.0f;\n    bool _905;\n    if (_899)\n    {\n        _905 = d.y != 0.0f;\n    }\n    else\n    {\n        _905 = _899;\n    }\n    if (_905 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _968;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _934 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _934;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _934) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _966 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _968 = min(m, _966);\n            }\n            else\n            {\n                _968 = max(m, _966);\n            }\n            m = _968;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1001 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1007 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1001) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1007 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1152 = int(fa_fx_v + 0.5f);\n    int t = _1152;\n    int param = _1152;\n    float4 _1156 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1161 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1166 = fa_fx_texel(param_2);\n    t += 3;\n    int _1173 = int(_1156.x + 0.5f);\n    float2 _1176 = _1166.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1181 = _1161.xy;\n    float2 lo = _1181;\n    float2 _1184 = _1161.zw;\n    float2 hi = _1184;\n    if (_1156.y > 0.5f)\n    {\n        float2 _1199 = floor(((uv - _1181) / _1184) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1199;\n        float2 _1206 = _1181 + (_1199 * _1184);\n        lo = _1206;\n        hi = _1206 + _1166.zw;\n    }\n    float2 _1221 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1226 = _1176 * 0.00999999977648258209228515625f;\n    float2 _1227 = lo - _1226;\n    float2 _1232 = hi + _1226;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1253 = (_1173 & 1) != 0;\n    if (_1253)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1267 = (_1173 & 2) != 0;\n    if (_1267)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1281 = (_1173 & 4) != 0;\n    if (_1281)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1292 = (_1173 & 8) != 0;\n    if (_1292)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1306 = (_1173 & 16) != 0;\n    if (_1306)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1321 = (_1173 & 32) != 0;\n    if (_1321)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1336 = (_1173 & 64) != 0;\n    if (_1336)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1355 = (_1173 & 128) != 0;\n    if (_1355)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1372 = uv.x >= _1227.x;\n    bool _1380;\n    if (_1372)\n    {\n        _1380 = uv.y >= _1227.y;\n    }\n    else\n    {\n        _1380 = _1372;\n    }\n    bool _1388;\n    if (_1380)\n    {\n        _1388 = uv.x <= _1232.x;\n    }\n    else\n    {\n        _1388 = _1380;\n    }\n    bool _1396;\n    if (_1388)\n    {\n        _1396 = uv.y <= _1232.y;\n    }\n    else\n    {\n        _1396 = _1388;\n    }\n    float _1399;\n    if (_1396)\n    {\n        _1399 = c.w;\n    }\n    else\n    {\n        _1399 = 0.0f;\n    }\n    float alpha = _1399;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1227;\n    float2 param_21 = _1232;\n    float _1416 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1173 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1176) / max(_1156.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1321)\n    {\n        float _1458 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1465 = smoothstep(_1458, _1458 + 0.0199999995529651641845703125f, n);\n        float _1469 = _1458 + dis_b.x;\n        alpha *= _1465;\n        float3 param_23 = dis_a.xyz;\n        float3 _1489 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1489, (((1.0f - smoothstep(_1469, _1469 + 0.0199999995529651641845703125f, n)) * _1465) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1336)\n    {\n        float _1528 = ((dot(_1221 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1539 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1545 = smoothstep(_1539, _1539 + 0.0199999995529651641845703125f, _1528);\n        float _1549 = _1539 + burn_c.x;\n        alpha *= _1545;\n        float3 _1589 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1593 = scene_rgb(param_24);\n        float3 _1596 = lerp(_1589, _1593, ((((1.0f - smoothstep(_1549, _1549 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1528)) * _1545) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1596;\n        float3 param_25 = burn_a.xyz;\n        float3 _1601 = scene_rgb(param_25);\n        rgb = lerp(_1596, _1601, (((1.0f - smoothstep(_1549, _1549 + 0.0199999995529651641845703125f, _1528)) * _1545) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1267)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1227;\n        float2 param_28 = _1232;\n        float2 param_29 = _1176;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1634 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1634, ((_1416 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1281)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1653 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1653, flash_a.w.xxx);\n    }\n    if (_1292)\n    {\n        float _1686 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1692 = 0.5f * _1686;\n        float3 param_34 = shine_a.xyz;\n        float3 _1710 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1710, ((1.0f - smoothstep(0.0f, _1692, abs(((dot(_1221 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1686, 1.0f + _1692, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1721 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1355)\n    {\n        float2 _1739 = uv - (shad_b.xy * _1176);\n        float2 param_35 = _1739;\n        float2 param_36 = _1227;\n        float2 param_37 = _1232;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1739 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1176);\n            float2 param_41 = _1227;\n            float2 param_42 = _1232;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1789 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1721;\n        float3 param_43 = shad_a.xyz;\n        float3 _1793 = scene_rgb(param_43);\n        acc = float4(_1793 * _1789, _1789);\n    }\n    if (_1306)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1227;\n        float2 param_46 = _1232;\n        float2 param_47 = _1176;\n        float param_48 = glow_b.x;\n        float _1824 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1721;\n        float3 param_49 = glow_a.xyz;\n        float3 _1828 = scene_rgb(param_49);\n        acc = float4(_1828 * _1824, _1824) + (acc * (1.0f - _1824));\n    }\n    if (_1253)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1227;\n        float2 param_52 = _1232;\n        float2 param_53 = _1176;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1868 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1416)) * outl_a.w) * _1721;\n        float3 param_56 = outl_a.xyz;\n        float3 _1872 = scene_rgb(param_56);\n        acc = float4(_1872 * _1868, _1868) + (acc * (1.0f - _1868));\n    }\n    float4 _1893 = acc;\n    float4 _1897 = float4(rgb * alpha, alpha) + (_1893 * (1.0f - alpha));\n    acc = _1897;\n    float3 _1902;\n    if (_1897.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1902 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1902 = rgb;\n    }\n    return float4(_1902, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2826 = params.x > 31.5f;\n    if (_2826)\n    {\n        mode -= 32.0f;\n    }\n    float _2834 = mode;\n    bool _2836 = _2834 > 15.5f;\n    if (_2836)\n    {\n        mode -= 16.0f;\n    }\n    float _2844 = mode;\n    bool _2846 = _2844 > 7.5f;\n    if (_2846)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2836)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2836)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2908 = tex_color(param_5);\n                float4 _2910 = _2908 * color;\n                float4 param_6 = _2910;\n                float param_7 = mode;\n                float _2917 = _2910.w;\n                frag_color = float4(lit_color(param_6, param_7), _2917);\n                if (_735_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2917;\n                    float param_9 = mode;\n                    float4 _2933 = frag_color;\n                    float3 _2935 = _2933.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2935.x;\n                    frag_color.y = _2935.y;\n                    frag_color.z = _2935.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2965 = length(uv);\n                    float _2968 = fwidth(_2965);\n                    float _2969 = max(_2968, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2965) / _2969) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2965) / _2969) + 0.5f, 0.0f, 1.0f) * clamp(((_2965 - params.y) / _2969) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3009 = clamp(1.0f - _2965, 0.0f, 1.0f);\n                            cov = (_3009 * _3009) * (3.0f - (2.0f * _3009));\n                        }\n                    }\n                    float3 _3018;\n                    if (_2836)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3018 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3018 = color.xyz;\n                    }\n                    frag_color = float4(_3018, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735_fx_emit.w > 0.5f)\n    {\n        float3 e = _735_fx_emit.xyz;\n        if (_735_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _735_fx_emit_uv.xy) + _735_fx_emit_uv.zw).xyz;\n            float param_13 = _735_fx_emit.w - 2.0f;\n            float3 _3073 = fa_tex_fix(param_12, param_13);\n            e *= _3073;\n        }\n        float4 _3077 = frag_color;\n        float3 _3079 = _3077.xyz + e;\n        frag_color.x = _3079.x;\n        frag_color.y = _3079.y;\n        frag_color.z = _3079.z;\n    }\n    float param_14 = mode;\n    float4 _3411 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3413 = { _3411 };\n    QuadSurface param_16 = _3413;\n    fragment(param_15, param_16);\n    _3411 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2826)\n    {\n        float4 _3112 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3117 = scene_rgb(param_18);\n        float3 _3121 = lerp(_3112.xyz, _3117, color2.w.xxx);\n        frag_color.x = _3121.x;\n        frag_color.y = _3121.y;\n        frag_color.z = _3121.z;\n    }\n    if (_2846)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3144 = _735_fog_col.w > 0.0f;\n    bool _3151;\n    if (!_3144)\n    {\n        _3151 = _735_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3151 = _3144;\n    }\n    if (_3151)\n    {\n        float3 _3165 = float3(world_xy, world_z) - _735_fog_eye.xyz;\n        float _3171 = dot(_3165, _735_fog_c.xyz);\n        bool _3175 = _735_fog_c.w > 0.5f;\n        float _3176;\n        if (_3175)\n        {\n            _3176 = _3171;\n        }\n        else\n        {\n            _3176 = length(_3165);\n        }\n        float _3188 = _3176 - _735_fog_b.x;\n        if (_3188 > 0.0f)\n        {\n            float _3197 = _735_fog_col.w * _3188;\n            float tau = _3197 * _3197;\n            if (_735_fog_b.y > 0.0f)\n            {\n                float _3213;\n                if (_3175)\n                {\n                    _3213 = world_xy.y - (_735_fog_c.y * _3171);\n                }\n                else\n                {\n                    _3213 = _735_fog_eye.y;\n                }\n                float _3234 = lerp(_3213, world_xy.y, clamp(_735_fog_b.x / _3176, 0.0f, 1.0f));\n                float _3238 = world_xy.y - _3234;\n                float _3243 = _3234 - _735_fog_b.z;\n                float _3248 = world_xy.y - _735_fog_b.z;\n                bool _3251 = _3243 <= 0.0f;\n                bool _3252 = !_3251;\n                bool _3258;\n                if (_3252)\n                {\n                    _3258 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3258 = _3251;\n                }\n                float _3259;\n                if (_3258)\n                {\n                    _3259 = _735_fog_b.y;\n                }\n                else\n                {\n                    _3259 = _735_fog_b.y * exp(-min(_735_fog_b.w * _3243, 80.0f));\n                }\n                bool _3286;\n                if (_3252)\n                {\n                    _3286 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3286 = _3251;\n                }\n                float _3287;\n                if (_3286)\n                {\n                    _3287 = _735_fog_b.y * _3243;\n                }\n                else\n                {\n                    _3287 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3243, 80.0f)))) / _735_fog_b.w;\n                }\n                bool _3312 = _3248 <= 0.0f;\n                bool _3319;\n                if (!_3312)\n                {\n                    _3319 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3319 = _3312;\n                }\n                float _3320;\n                if (_3319)\n                {\n                    _3320 = _735_fog_b.y * _3248;\n                }\n                else\n                {\n                    _3320 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3248, 80.0f)))) / _735_fog_b.w;\n                }\n                float _3347;\n                if (abs(_3238) < 0.001000000047497451305389404296875f)\n                {\n                    _3347 = _3259;\n                }\n                else\n                {\n                    _3347 = (_3320 - _3287) / _3238;\n                }\n                tau += (_3188 * max(_3347, 0.0f));\n            }\n            float4 _3370 = frag_color;\n            float3 _3378 = lerp(_3370.xyz, _735_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3378.x;\n            frag_color.y = _3378.y;\n            frag_color.z = _3378.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_811",
            "hlsl_register_b_n": 5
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _217_cut : packoffset(c0);\n    float _217_fa_pad0 : packoffset(c0.y);\n    float _217_fa_pad1 : packoffset(c0.z);\n    float _217_fa_pad2 : packoffset(c0.w);\n    float _217_cutY : packoffset(c1);\n    float _217_fa_pad3 : packoffset(c1.y);\n    float _217_fa_pad4 : packoffset(c1.z);\n    float _217_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _332 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _332;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _220 = i.screen_uv.x < _217_cut;\n    bool _229;\n    if (!_220)\n    {\n        _229 = i.screen_uv.y < _217_cutY;\n    }\n    else\n    {\n        _229 = _220;\n    }\n    if (_229)\n    {\n        discard;\n    }\n}\n\nvoid frag_main()\n{\n    float4 _245 = tex.Sample(smp, uv);\n    float3 param = _245.xyz;\n    float param_1 = xform.y;\n    float3 _256 = fa_tex_fix(param, param_1);\n    frag_color = float4(_256, _245.w) * color;\n    float param_2 = 0.0f;\n    float4 _312 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _314 = { _312 };\n    QuadSurface param_4 = _314;\n    fragment(param_3, param_4);\n    _312 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_217",
            "hlsl_register_b_n": 5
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
