{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _96_view_proj : packoffset(c0);\n    float4 _96_cspace : packoffset(c4);\n    float4 _96_fa_time : packoffset(c5);\n};\n\nTexture2D<float4> fa_vs_mask : register(t0);\nSamplerState fa_vs_mask_smp : register(s7);\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += (fa_vs_mask.SampleLevel(fa_vs_mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f), 0.0f).x * 40.0f);\n}\n\nvoid vert_main()\n{\n    float3 _198 = position;\n    float2 _199 = texcoord0;\n    float4 _200 = color0;\n    if (_96_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex _207 = { _198, _199, _200 };\n    QuadVertex param_1 = _207;\n    vertex(param_1);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _96_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _96_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _176 = mod(params0.x, 8.0f);\n    bool _179 = _176 < 0.5f;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 4.5f) && (_176 < 6.5f);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0f;\n    }\n    fa_fx_v = _191;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _735_lit : packoffset(c0);\n    float4 _735_ambient : packoffset(c1);\n    float4 _735_normal_uv : packoffset(c2);\n    float4 _735_flat_ambient : packoffset(c3);\n    float4 _735_light_map : packoffset(c4);\n    float4 _735_light_pos[16] : packoffset(c5);\n    float4 _735_light_color[16] : packoffset(c21);\n    float4 _735_light_shadow_v[16] : packoffset(c37);\n    float4 _735_fog_col : packoffset(c53);\n    float4 _735_fog_b : packoffset(c54);\n    float4 _735_fog_c : packoffset(c55);\n    float4 _735_fog_eye : packoffset(c56);\n    float4 _735_fa_time : packoffset(c57);\n    float4 _735_fa_target : packoffset(c58);\n    float4 _735_fx_emit : packoffset(c59);\n    float4 _735_fx_emit_uv : packoffset(c60);\n    float4 _735_fx_rim : packoffset(c61);\n    float4 _735_fx_rim_uv : packoffset(c62);\n    float4 _735_light_cookie[16] : packoffset(c63);\n    float4 _735_light_cookie_xf[16] : packoffset(c79);\n    float4 _735_fa_scene : packoffset(c95);\n    float4 _735_fa_world_uv[3] : packoffset(c96);\n    float4 _735_gi_xf : packoffset(c99);\n    float4 _735_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> mask : register(t4);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t6);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t7);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _691 = tex.Sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1964 = (world_xy * _735_gi_xf.xy) + _735_gi_xf.zw;\n    float4 _1971 = fx_gi_tex.SampleLevel(light_smp, _1964, 0.0f);\n    float _1974 = _1964.x;\n    bool _1975 = _1974 >= 0.0f;\n    bool _1981;\n    if (_1975)\n    {\n        _1981 = _1964.y >= 0.0f;\n    }\n    else\n    {\n        _1981 = _1975;\n    }\n    bool _1987;\n    if (_1981)\n    {\n        _1987 = _1974 <= 1.0f;\n    }\n    else\n    {\n        _1987 = _1981;\n    }\n    bool _1993;\n    if (_1987)\n    {\n        _1993 = _1964.y <= 1.0f;\n    }\n    else\n    {\n        _1993 = _1987;\n    }\n    bool _2000;\n    if (_1993)\n    {\n        _2000 = _1971.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2000 = _1993;\n    }\n    float3 _2001;\n    if (_2000)\n    {\n        _2001 = (_1971.xyz / _1971.w.xxx) * _735_gi_p.x;\n    }\n    else\n    {\n        _2001 = 0.0f.xxx;\n    }\n    return _2001;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _182 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_182.x * 255.0f) + 0.5f) * 256.0f) + floor((_182.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0f * floor(_284 * 0.0009765625f));\n    float _297 = _294 + 1.0f;\n    float i1 = _297;\n    if (_297 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0f;\n    if (_334 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _345 = atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0f)\n        {\n            _348 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875f;\n        float _367 = min((size * 10.0f) / _334, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0f * floor(_393 * 0.0009765625f));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _439 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _334)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _463 = 1.0f - (0.800000011920928955078125f * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _219 = atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0f)\n    {\n        _222 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875f;\n    float _239 = min(floor(_234), 1023.0f);\n    float _246 = _239 + 1.0f;\n    float i1 = _246;\n    if (_246 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5f, 0.0f, 1.0f), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5f;\n    float2 c = float2(_548, 0.5f - _544.y);\n    bool _556 = _548 >= 0.0f;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0f;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0f;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0f;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = clamp(_576, 0.001953125f.xx, 0.998046875f.xx);\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_735_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _735_light_cookie[i];\n    float4 param_1 = _735_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1938 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1938.xy, 0.0f);\n    return cookie_value(param_3) * _1938.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2023 = _735_lit.y > 0.5f;\n    if (_2023)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _735_normal_uv.xy) + _735_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2047 = fa_tex_fix(param, param_1);\n        float3 _2050 = (_2047 * 2.0f) - 1.0f.xxx;\n        float _2057 = cos(params.y);\n        float _2059 = sin(params.y);\n        n = normalize(float3((float2(_2057, _2059) * _2050.x) + ((float2(-_2059, _2057) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2050.y), max(_2050.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2092 = !_2023;\n    bool _2098;\n    if (_2092)\n    {\n        _2098 = _735_lit.z > 0.5f;\n    }\n    else\n    {\n        _2098 = _2092;\n    }\n    float3 _2101;\n    if (_2098)\n    {\n        _2101 = _735_flat_ambient.xyz;\n    }\n    else\n    {\n        _2101 = _735_ambient.xyz;\n    }\n    float3 total = _2101;\n    if (_735_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2126;\n    if (_2098)\n    {\n        _2126 = _735_lit.z < 1.5f;\n    }\n    else\n    {\n        _2126 = _2098;\n    }\n    if (_2126)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _735_light_map.xy, 0.0f).xyz * _735_light_map.z);\n    }\n    float3 l;\n    float _2252;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2163;\n        if (!_2098)\n        {\n            _2163 = float(i) >= _735_lit.x;\n        }\n        else\n        {\n            _2163 = _2098;\n        }\n        if (_2163)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            l = _735_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2189 = _735_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2189) / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            float3 _2208 = float3(_2189, _735_light_pos[i].z);\n            l = _2208 / max(length(_2208), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _735_light_shadow_v[i].x;\n                float param_3 = _735_light_shadow_v[i].y;\n                float2 param_4 = -_2189;\n                float param_5 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2189;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2023)\n        {\n            _2252 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2252 = 1.0f;\n        }\n        total += (_735_light_color[i].xyz * (att * _2252));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2502 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2506 = uv * _2502;\n    float _2512 = _2502.x;\n    float _2514 = _2502.y;\n    float _2516 = clamp(shape_rs.x, 0.0f, min(_2512, _2514));\n    float2 _2527 = (abs(_2506) - _2502) + _2516.xx;\n    float d = (length(max(_2527, 0.0f.xx)) + min(max(_2527.x, _2527.y), 0.0f)) - _2516;\n    float ax = params.y;\n    bool _2548 = params.y > 15.0f;\n    if (_2548)\n    {\n        ax -= 20.0f;\n    }\n    float _2559;\n    if (ax <= (-1.5f))\n    {\n        _2559 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2559 = 0.0f;\n    }\n    if (_2559 > 0.0f)\n    {\n        float _2573 = _2559 * 0.5f;\n        d = abs(d + _2573) - _2573;\n    }\n    float _2581 = fwidth(d);\n    float _2582 = max(_2581, 9.9999997473787516355514526367188e-05f);\n    float _2592 = clamp(0.5f - (d / max(shape_rs.y, _2582)), 0.0f, 1.0f);\n    float _2597;\n    if (shape_rs.y > _2582)\n    {\n        _2597 = (_2592 * _2592) * (3.0f - (2.0f * _2592));\n    }\n    else\n    {\n        _2597 = _2592;\n    }\n    float4 c = color;\n    bool _2617 = (_2559 <= 0.0f) && (ax > (-0.5f));\n    if (_2617)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2632 = cos(ax);\n            float _2634 = sin(ax);\n            g = ((dot(_2506, float2(_2632, _2634)) / max((abs(_2632) * _2512) + (abs(_2634) * _2514), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2548)\n        {\n            float4 _2677 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2677;\n            float3 param = _2677.xyz;\n            float param_1 = xform.y;\n            float3 _2684 = fa_tex_fix(param, param_1);\n            float4 _3526 = c;\n            _3526.x = _2684.x;\n            _3526.y = _2684.y;\n            _3526.z = _2684.z;\n            c = _3526;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2696 = scene_rgb(param_2);\n            float4 _2721 = lerp(float4(color.xyz * color.w, color.w), float4(_2696 * color2.w, color2.w), g.xxxx);\n            float _2723 = _2721.w;\n            float3 _2725;\n            if (_2723 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2725 = _2721.xyz / _2723.xxx;\n            }\n            else\n            {\n                _2725 = color.xyz;\n            }\n            c = float4(_2725, _2723);\n        }\n    }\n    float4 _3535 = c;\n    _3535.w = _3535.w * _2597;\n    c = _3535;\n    if (_2617 || (shape_rs.y > 0.0f))\n    {\n        float _2766 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2775 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2775 + (_2766 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2781 = fa_srgb_to_linear(param_4);\n            float4 _3538 = c;\n            _3538.x = _2781.x;\n            _3538.y = _2781.y;\n            _3538.z = _2781.z;\n            c = _3538;\n        }\n        else\n        {\n            float4 _2791 = c;\n            float3 _2794 = _2791.xyz + (_2766 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3545 = _2791;\n            _3545.x = _2794.x;\n            _3545.y = _2794.y;\n            _3545.z = _2794.z;\n            c = _3545;\n        }\n        float4 _3550 = c;\n        _3550.w = clamp(_3550.w + ((_2766 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3550.w)), 0.0f, 1.0f);\n        c = _3550;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2289 = float2(_735_fx_rim_uv.x, 0.0f);\n    float4 _2291 = tex.Sample(smp, uv - _2289);\n    float _2292 = _2291.w;\n    float4 _2302 = tex.Sample(smp, uv + _2289);\n    float _2303 = _2302.w;\n    float2 _2311 = float2(0.0f, _735_fx_rim_uv.y);\n    float4 _2313 = tex.Sample(smp, uv - _2311);\n    float _2314 = _2313.w;\n    float4 _2324 = tex.Sample(smp, uv + _2311);\n    float _2325 = _2324.w;\n    float _2340 = _2292 - _2303;\n    float _2343 = _2325 - _2314;\n    float _2353 = cos(params.y);\n    float _2355 = sin(params.y);\n    float2 _2381 = ((float2(_2353, _2355) * _2340) + ((float2(-_2355, _2353) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2343)) / max(length(float2(_2340, _2343)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            to_l = _735_light_pos[i].xy / max(length(_735_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2427 = _735_light_pos[i].xy - world_xy;\n            float _2430 = length(_2427);\n            att = pow(clamp(1.0f - (_2430 / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            to_l = _2427 / max(_2430, 9.9999997473787516355514526367188e-05f).xx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _735_light_shadow_v[i].x;\n                float param_1 = _735_light_shadow_v[i].y;\n                float2 param_2 = -_2427;\n                float param_3 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2427;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_735_light_color[i].xyz * (att * max(dot(_2381, to_l), 0.0f)));\n    }\n    return (sum * _735_fx_rim.xyz) * (a0 * (1.0f - min(min(_2292, _2303), min(_2314, _2325))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _741 = gl_FragCoord.xy * _735_fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, lerp(_745, 1.0f - _745, _735_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5f;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    QuadInput _3426 = { uv, color, world_xy, fa_screen_uv(), _735_fa_time.x, base_mode, 0.0f.xxxx, _795 };\n    return _3426;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _815 = mask.Sample(mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f));\n    s.color.x = _815.x;\n    s.color.y = _815.y;\n    s.color.z = _815.z;\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _854 = p.x >= lo.x;\n    bool _862;\n    if (_854)\n    {\n        _862 = p.y >= lo.y;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    bool _870;\n    if (_862)\n    {\n        _870 = p.x <= hi.x;\n    }\n    else\n    {\n        _870 = _862;\n    }\n    bool _878;\n    if (_870)\n    {\n        _878 = p.y <= hi.y;\n    }\n    else\n    {\n        _878 = _870;\n    }\n    return _878 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1054 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1064 = _1054 + dot(_1054, _1054.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1064.x + _1064.y) * _1064.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1078 = floor(p);\n    float2 _1081 = frac(p);\n    float2 _1089 = (_1081 * _1081) * (3.0f.xx - (_1081 * 2.0f));\n    float2 param = _1078;\n    float2 param_1 = _1078 + float2(1.0f, 0.0f);\n    float _1100 = _1089.x;\n    float2 param_2 = _1078 + float2(0.0f, 1.0f);\n    float2 param_3 = _1078 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1100), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1100), _1089.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _887 = float((i % 3) - 1);\n    float2 d = float2(_887, float((i / 3) - 1));\n    bool _895 = _887 != 0.0f;\n    bool _901;\n    if (_895)\n    {\n        _901 = d.y != 0.0f;\n    }\n    else\n    {\n        _901 = _895;\n    }\n    if (_901 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _964;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _930 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _930;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _930) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _962 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _964 = min(m, _962);\n            }\n            else\n            {\n                _964 = max(m, _962);\n            }\n            m = _964;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _997 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1003 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _997) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1003 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1148 = int(fa_fx_v + 0.5f);\n    int t = _1148;\n    int param = _1148;\n    float4 _1152 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1157 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1162 = fa_fx_texel(param_2);\n    t += 3;\n    int _1169 = int(_1152.x + 0.5f);\n    float2 _1172 = _1162.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1177 = _1157.xy;\n    float2 lo = _1177;\n    float2 _1180 = _1157.zw;\n    float2 hi = _1180;\n    if (_1152.y > 0.5f)\n    {\n        float2 _1195 = floor(((uv - _1177) / _1180) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1195;\n        float2 _1202 = _1177 + (_1195 * _1180);\n        lo = _1202;\n        hi = _1202 + _1162.zw;\n    }\n    float2 _1217 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1222 = _1172 * 0.00999999977648258209228515625f;\n    float2 _1223 = lo - _1222;\n    float2 _1228 = hi + _1222;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1249 = (_1169 & 1) != 0;\n    if (_1249)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1263 = (_1169 & 2) != 0;\n    if (_1263)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1277 = (_1169 & 4) != 0;\n    if (_1277)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1288 = (_1169 & 8) != 0;\n    if (_1288)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1302 = (_1169 & 16) != 0;\n    if (_1302)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1317 = (_1169 & 32) != 0;\n    if (_1317)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1332 = (_1169 & 64) != 0;\n    if (_1332)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1351 = (_1169 & 128) != 0;\n    if (_1351)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1368 = uv.x >= _1223.x;\n    bool _1376;\n    if (_1368)\n    {\n        _1376 = uv.y >= _1223.y;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    bool _1384;\n    if (_1376)\n    {\n        _1384 = uv.x <= _1228.x;\n    }\n    else\n    {\n        _1384 = _1376;\n    }\n    bool _1392;\n    if (_1384)\n    {\n        _1392 = uv.y <= _1228.y;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    float _1395;\n    if (_1392)\n    {\n        _1395 = c.w;\n    }\n    else\n    {\n        _1395 = 0.0f;\n    }\n    float alpha = _1395;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1223;\n    float2 param_21 = _1228;\n    float _1412 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1169 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1172) / max(_1152.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1317)\n    {\n        float _1454 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1461 = smoothstep(_1454, _1454 + 0.0199999995529651641845703125f, n);\n        float _1465 = _1454 + dis_b.x;\n        alpha *= _1461;\n        float3 param_23 = dis_a.xyz;\n        float3 _1485 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1485, (((1.0f - smoothstep(_1465, _1465 + 0.0199999995529651641845703125f, n)) * _1461) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1332)\n    {\n        float _1524 = ((dot(_1217 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1535 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1541 = smoothstep(_1535, _1535 + 0.0199999995529651641845703125f, _1524);\n        float _1545 = _1535 + burn_c.x;\n        alpha *= _1541;\n        float3 _1584 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1588 = scene_rgb(param_24);\n        float3 _1591 = lerp(_1584, _1588, ((((1.0f - smoothstep(_1545, _1545 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1524)) * _1541) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1591;\n        float3 param_25 = burn_a.xyz;\n        float3 _1596 = scene_rgb(param_25);\n        rgb = lerp(_1591, _1596, (((1.0f - smoothstep(_1545, _1545 + 0.0199999995529651641845703125f, _1524)) * _1541) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1263)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1223;\n        float2 param_28 = _1228;\n        float2 param_29 = _1172;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1629 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1629, ((_1412 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1277)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1648 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1648, flash_a.w.xxx);\n    }\n    if (_1288)\n    {\n        float _1681 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1687 = 0.5f * _1681;\n        float3 param_34 = shine_a.xyz;\n        float3 _1705 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1705, ((1.0f - smoothstep(0.0f, _1687, abs(((dot(_1217 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1681, 1.0f + _1687, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1716 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1351)\n    {\n        float2 _1734 = uv - (shad_b.xy * _1172);\n        float2 param_35 = _1734;\n        float2 param_36 = _1223;\n        float2 param_37 = _1228;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1734 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1172);\n            float2 param_41 = _1223;\n            float2 param_42 = _1228;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1784 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1716;\n        float3 param_43 = shad_a.xyz;\n        float3 _1788 = scene_rgb(param_43);\n        acc = float4(_1788 * _1784, _1784);\n    }\n    if (_1302)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1223;\n        float2 param_46 = _1228;\n        float2 param_47 = _1172;\n        float param_48 = glow_b.x;\n        float _1819 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1716;\n        float3 param_49 = glow_a.xyz;\n        float3 _1823 = scene_rgb(param_49);\n        acc = float4(_1823 * _1819, _1819) + (acc * (1.0f - _1819));\n    }\n    if (_1249)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1223;\n        float2 param_52 = _1228;\n        float2 param_53 = _1172;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1863 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1412)) * outl_a.w) * _1716;\n        float3 param_56 = outl_a.xyz;\n        float3 _1867 = scene_rgb(param_56);\n        acc = float4(_1867 * _1863, _1863) + (acc * (1.0f - _1863));\n    }\n    float4 _1888 = acc;\n    float4 _1892 = float4(rgb * alpha, alpha) + (_1888 * (1.0f - alpha));\n    acc = _1892;\n    float3 _1897;\n    if (_1892.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1897 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1897 = rgb;\n    }\n    return float4(_1897, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2821 = params.x > 31.5f;\n    if (_2821)\n    {\n        mode -= 32.0f;\n    }\n    float _2829 = mode;\n    bool _2831 = _2829 > 15.5f;\n    if (_2831)\n    {\n        mode -= 16.0f;\n    }\n    float _2839 = mode;\n    bool _2841 = _2839 > 7.5f;\n    if (_2841)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2831)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2831)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2903 = tex_color(param_5);\n                float4 _2905 = _2903 * color;\n                float4 param_6 = _2905;\n                float param_7 = mode;\n                float _2912 = _2905.w;\n                frag_color = float4(lit_color(param_6, param_7), _2912);\n                if (_735_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2912;\n                    float param_9 = mode;\n                    float4 _2928 = frag_color;\n                    float3 _2930 = _2928.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2930.x;\n                    frag_color.y = _2930.y;\n                    frag_color.z = _2930.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2960 = length(uv);\n                    float _2963 = fwidth(_2960);\n                    float _2964 = max(_2963, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2960) / _2964) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2960) / _2964) + 0.5f, 0.0f, 1.0f) * clamp(((_2960 - params.y) / _2964) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3004 = clamp(1.0f - _2960, 0.0f, 1.0f);\n                            cov = (_3004 * _3004) * (3.0f - (2.0f * _3004));\n                        }\n                    }\n                    float3 _3013;\n                    if (_2831)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3013 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3013 = color.xyz;\n                    }\n                    frag_color = float4(_3013, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735_fx_emit.w > 0.5f)\n    {\n        float3 e = _735_fx_emit.xyz;\n        if (_735_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _735_fx_emit_uv.xy) + _735_fx_emit_uv.zw).xyz;\n            float param_13 = _735_fx_emit.w - 2.0f;\n            float3 _3068 = fa_tex_fix(param_12, param_13);\n            e *= _3068;\n        }\n        float4 _3072 = frag_color;\n        float3 _3074 = _3072.xyz + e;\n        frag_color.x = _3074.x;\n        frag_color.y = _3074.y;\n        frag_color.z = _3074.z;\n    }\n    float param_14 = mode;\n    float4 _3406 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3408 = { _3406 };\n    QuadSurface param_16 = _3408;\n    fragment(param_15, param_16);\n    _3406 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2821)\n    {\n        float4 _3107 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3112 = scene_rgb(param_18);\n        float3 _3116 = lerp(_3107.xyz, _3112, color2.w.xxx);\n        frag_color.x = _3116.x;\n        frag_color.y = _3116.y;\n        frag_color.z = _3116.z;\n    }\n    if (_2841)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3139 = _735_fog_col.w > 0.0f;\n    bool _3146;\n    if (!_3139)\n    {\n        _3146 = _735_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3146 = _3139;\n    }\n    if (_3146)\n    {\n        float3 _3160 = float3(world_xy, world_z) - _735_fog_eye.xyz;\n        float _3166 = dot(_3160, _735_fog_c.xyz);\n        bool _3170 = _735_fog_c.w > 0.5f;\n        float _3171;\n        if (_3170)\n        {\n            _3171 = _3166;\n        }\n        else\n        {\n            _3171 = length(_3160);\n        }\n        float _3183 = _3171 - _735_fog_b.x;\n        if (_3183 > 0.0f)\n        {\n            float _3192 = _735_fog_col.w * _3183;\n            float tau = _3192 * _3192;\n            if (_735_fog_b.y > 0.0f)\n            {\n                float _3208;\n                if (_3170)\n                {\n                    _3208 = world_xy.y - (_735_fog_c.y * _3166);\n                }\n                else\n                {\n                    _3208 = _735_fog_eye.y;\n                }\n                float _3229 = lerp(_3208, world_xy.y, clamp(_735_fog_b.x / _3171, 0.0f, 1.0f));\n                float _3233 = world_xy.y - _3229;\n                float _3238 = _3229 - _735_fog_b.z;\n                float _3243 = world_xy.y - _735_fog_b.z;\n                bool _3246 = _3238 <= 0.0f;\n                bool _3247 = !_3246;\n                bool _3253;\n                if (_3247)\n                {\n                    _3253 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3253 = _3246;\n                }\n                float _3254;\n                if (_3253)\n                {\n                    _3254 = _735_fog_b.y;\n                }\n                else\n                {\n                    _3254 = _735_fog_b.y * exp(-min(_735_fog_b.w * _3238, 80.0f));\n                }\n                bool _3281;\n                if (_3247)\n                {\n                    _3281 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3281 = _3246;\n                }\n                float _3282;\n                if (_3281)\n                {\n                    _3282 = _735_fog_b.y * _3238;\n                }\n                else\n                {\n                    _3282 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3238, 80.0f)))) / _735_fog_b.w;\n                }\n                bool _3307 = _3243 <= 0.0f;\n                bool _3314;\n                if (!_3307)\n                {\n                    _3314 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3314 = _3307;\n                }\n                float _3315;\n                if (_3314)\n                {\n                    _3315 = _735_fog_b.y * _3243;\n                }\n                else\n                {\n                    _3315 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3243, 80.0f)))) / _735_fog_b.w;\n                }\n                float _3342;\n                if (abs(_3233) < 0.001000000047497451305389404296875f)\n                {\n                    _3342 = _3254;\n                }\n                else\n                {\n                    _3342 = (_3315 - _3282) / _3233;\n                }\n                tau += (_3183 * max(_3342, 0.0f));\n            }\n            float4 _3365 = frag_color;\n            float3 _3373 = lerp(_3365.xyz, _735_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3373.x;\n            frag_color.y = _3373.y;\n            frag_color.z = _3373.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
            }
          }
        ],
        "samplers": [
          {
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 7
          },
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
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> mask : register(t1);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _328 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _328;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _226 = mask.Sample(mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f));\n    s.color.x = _226.x;\n    s.color.y = _226.y;\n    s.color.z = _226.z;\n}\n\nvoid frag_main()\n{\n    float4 _241 = tex.Sample(smp, uv);\n    float3 param = _241.xyz;\n    float param_1 = xform.y;\n    float3 _252 = fa_tex_fix(param, param_1);\n    frag_color = float4(_252, _241.w) * color;\n    float param_2 = 0.0f;\n    float4 _308 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _310 = { _308 };\n    QuadSurface param_4 = _310;\n    fragment(param_3, param_4);\n    _308 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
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
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 7
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
          },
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
