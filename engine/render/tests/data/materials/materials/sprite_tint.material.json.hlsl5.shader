{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _743_lit : packoffset(c0);\n    float4 _743_ambient : packoffset(c1);\n    float4 _743_normal_uv : packoffset(c2);\n    float4 _743_flat_ambient : packoffset(c3);\n    float4 _743_light_map : packoffset(c4);\n    float4 _743_light_pos[16] : packoffset(c5);\n    float4 _743_light_color[16] : packoffset(c21);\n    float4 _743_light_shadow_v[16] : packoffset(c37);\n    float4 _743_fog_col : packoffset(c53);\n    float4 _743_fog_b : packoffset(c54);\n    float4 _743_fog_c : packoffset(c55);\n    float4 _743_fog_eye : packoffset(c56);\n    float4 _743_fa_time : packoffset(c57);\n    float4 _743_fa_target : packoffset(c58);\n    float4 _743_fx_emit : packoffset(c59);\n    float4 _743_fx_emit_uv : packoffset(c60);\n    float4 _743_fx_rim : packoffset(c61);\n    float4 _743_fx_rim_uv : packoffset(c62);\n    float4 _743_light_cookie[16] : packoffset(c63);\n    float4 _743_light_cookie_xf[16] : packoffset(c79);\n    float4 _743_fa_scene : packoffset(c95);\n    float4 _743_fa_world_uv[3] : packoffset(c96);\n    float4 _743_gi_xf : packoffset(c99);\n    float4 _743_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _817_tint : packoffset(c0);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _694 = tex.Sample(smp, p);\n    float3 param = _694.xyz;\n    float param_1 = xform.y;\n    float3 _704 = fa_tex_fix(param, param_1);\n    return float4(_704, _694.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1975 = (world_xy * _743_gi_xf.xy) + _743_gi_xf.zw;\n    float4 _1982 = fx_gi_tex.SampleLevel(light_smp, _1975, 0.0f);\n    float _1985 = _1975.x;\n    bool _1986 = _1985 >= 0.0f;\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1975.y >= 0.0f;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1998;\n    if (_1992)\n    {\n        _1998 = _1985 <= 1.0f;\n    }\n    else\n    {\n        _1998 = _1992;\n    }\n    bool _2004;\n    if (_1998)\n    {\n        _2004 = _1975.y <= 1.0f;\n    }\n    else\n    {\n        _2004 = _1998;\n    }\n    bool _2011;\n    if (_2004)\n    {\n        _2011 = _1982.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2011 = _2004;\n    }\n    float3 _2012;\n    if (_2011)\n    {\n        _2012 = (_1982.xyz / _1982.w.xxx) * _743_gi_p.x;\n    }\n    else\n    {\n        _2012 = 0.0f.xxx;\n    }\n    return _2012;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _185 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_185.x * 255.0f) + 0.5f) * 256.0f) + floor((_185.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0f * floor(_287 * 0.0009765625f));\n    float _300 = _297 + 1.0f;\n    float i1 = _300;\n    if (_300 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _287);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _337 = length(d);\n    float result = 1.0f;\n    if (_337 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _348 = atan2(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0f)\n        {\n            _351 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875f;\n        float _370 = min((size * 10.0f) / _337, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0f * floor(_396 * 0.0009765625f));\n            float _410 = shadow_texel(param, param_1) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _442 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _337)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _466 = 1.0f - (0.800000011920928955078125f * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _222 = atan2(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0f)\n    {\n        _225 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875f;\n    float _242 = min(floor(_237), 1023.0f);\n    float _249 = _242 + 1.0f;\n    float i1 = _249;\n    if (_249 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _209) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _209) + 0.5f, 0.0f, 1.0f), _237 - _242);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _547 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5f;\n    float2 c = float2(_551, 0.5f - _547.y);\n    bool _559 = _551 >= 0.0f;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0f;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0f;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    float2 _579 = c;\n    float2 _584 = clamp(_579, 0.001953125f.xx, 0.998046875f.xx);\n    c = _584;\n    return float3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_743_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _743_light_cookie[i];\n    float4 param_1 = _743_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1949 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1949.xy, 0.0f);\n    return cookie_value(param_3) * _1949.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2034 = _743_lit.y > 0.5f;\n    if (_2034)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _743_normal_uv.xy) + _743_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2058 = fa_tex_fix(param, param_1);\n        float3 _2061 = (_2058 * 2.0f) - 1.0f.xxx;\n        float _2068 = cos(params.y);\n        float _2070 = sin(params.y);\n        n = normalize(float3((float2(_2068, _2070) * _2061.x) + ((float2(-_2070, _2068) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2061.y), max(_2061.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2103 = !_2034;\n    bool _2109;\n    if (_2103)\n    {\n        _2109 = _743_lit.z > 0.5f;\n    }\n    else\n    {\n        _2109 = _2103;\n    }\n    float3 _2112;\n    if (_2109)\n    {\n        _2112 = _743_flat_ambient.xyz;\n    }\n    else\n    {\n        _2112 = _743_ambient.xyz;\n    }\n    float3 total = _2112;\n    if (_743_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2137;\n    if (_2109)\n    {\n        _2137 = _743_lit.z < 1.5f;\n    }\n    else\n    {\n        _2137 = _2109;\n    }\n    if (_2137)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _743_light_map.xy, 0.0f).xyz * _743_light_map.z);\n    }\n    float3 l;\n    float _2263;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2174;\n        if (!_2109)\n        {\n            _2174 = float(i) >= _743_lit.x;\n        }\n        else\n        {\n            _2174 = _2109;\n        }\n        if (_2174)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_743_light_pos[i].w < 0.0f)\n        {\n            l = _743_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2200 = _743_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2200) / max(_743_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _743_light_color[i].w);\n            float3 _2219 = float3(_2200, _743_light_pos[i].z);\n            l = _2219 / max(length(_2219), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_743_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _743_light_shadow_v[i].x;\n                float param_3 = _743_light_shadow_v[i].y;\n                float2 param_4 = -_2200;\n                float param_5 = _743_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2200;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2034)\n        {\n            _2263 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2263 = 1.0f;\n        }\n        total += (_743_light_color[i].xyz * (att * _2263));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2513 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2517 = uv * _2513;\n    float _2523 = _2513.x;\n    float _2525 = _2513.y;\n    float _2527 = clamp(shape_rs.x, 0.0f, min(_2523, _2525));\n    float2 _2538 = (abs(_2517) - _2513) + _2527.xx;\n    float d = (length(max(_2538, 0.0f.xx)) + min(max(_2538.x, _2538.y), 0.0f)) - _2527;\n    float ax = params.y;\n    bool _2559 = params.y > 15.0f;\n    if (_2559)\n    {\n        ax -= 20.0f;\n    }\n    float _2570;\n    if (ax <= (-1.5f))\n    {\n        _2570 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2570 = 0.0f;\n    }\n    if (_2570 > 0.0f)\n    {\n        float _2584 = _2570 * 0.5f;\n        d = abs(d + _2584) - _2584;\n    }\n    float _2592 = fwidth(d);\n    float _2593 = max(_2592, 9.9999997473787516355514526367188e-05f);\n    float _2603 = clamp(0.5f - (d / max(shape_rs.y, _2593)), 0.0f, 1.0f);\n    float _2608;\n    if (shape_rs.y > _2593)\n    {\n        _2608 = (_2603 * _2603) * (3.0f - (2.0f * _2603));\n    }\n    else\n    {\n        _2608 = _2603;\n    }\n    float4 c = color;\n    bool _2628 = (_2570 <= 0.0f) && (ax > (-0.5f));\n    if (_2628)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2643 = cos(ax);\n            float _2645 = sin(ax);\n            g = ((dot(_2517, float2(_2643, _2645)) / max((abs(_2643) * _2523) + (abs(_2645) * _2525), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2559)\n        {\n            float4 _2688 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2688;\n            float3 param = _2688.xyz;\n            float param_1 = xform.y;\n            float3 _2695 = fa_tex_fix(param, param_1);\n            float4 _3537 = c;\n            _3537.x = _2695.x;\n            _3537.y = _2695.y;\n            _3537.z = _2695.z;\n            c = _3537;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2707 = scene_rgb(param_2);\n            float4 _2732 = lerp(float4(color.xyz * color.w, color.w), float4(_2707 * color2.w, color2.w), g.xxxx);\n            float _2734 = _2732.w;\n            float3 _2736;\n            if (_2734 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2736 = _2732.xyz / _2734.xxx;\n            }\n            else\n            {\n                _2736 = color.xyz;\n            }\n            c = float4(_2736, _2734);\n        }\n    }\n    float4 _3546 = c;\n    _3546.w = _3546.w * _2608;\n    c = _3546;\n    if (_2628 || (shape_rs.y > 0.0f))\n    {\n        float _2777 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2786 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2786 + (_2777 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2792 = fa_srgb_to_linear(param_4);\n            float4 _3549 = c;\n            _3549.x = _2792.x;\n            _3549.y = _2792.y;\n            _3549.z = _2792.z;\n            c = _3549;\n        }\n        else\n        {\n            float4 _2802 = c;\n            float3 _2805 = _2802.xyz + (_2777 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3556 = _2802;\n            _3556.x = _2805.x;\n            _3556.y = _2805.y;\n            _3556.z = _2805.z;\n            c = _3556;\n        }\n        float4 _3561 = c;\n        _3561.w = clamp(_3561.w + ((_2777 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3561.w)), 0.0f, 1.0f);\n        c = _3561;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2300 = float2(_743_fx_rim_uv.x, 0.0f);\n    float4 _2302 = tex.Sample(smp, uv - _2300);\n    float _2303 = _2302.w;\n    float4 _2313 = tex.Sample(smp, uv + _2300);\n    float _2314 = _2313.w;\n    float2 _2322 = float2(0.0f, _743_fx_rim_uv.y);\n    float4 _2324 = tex.Sample(smp, uv - _2322);\n    float _2325 = _2324.w;\n    float4 _2335 = tex.Sample(smp, uv + _2322);\n    float _2336 = _2335.w;\n    float _2351 = _2303 - _2314;\n    float _2354 = _2336 - _2325;\n    float _2364 = cos(params.y);\n    float _2366 = sin(params.y);\n    float2 _2392 = ((float2(_2364, _2366) * _2351) + ((float2(-_2366, _2364) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2354)) / max(length(float2(_2351, _2354)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _743_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_743_light_pos[i].w < 0.0f)\n        {\n            to_l = _743_light_pos[i].xy / max(length(_743_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2438 = _743_light_pos[i].xy - world_xy;\n            float _2441 = length(_2438);\n            att = pow(clamp(1.0f - (_2441 / max(_743_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _743_light_color[i].w);\n            to_l = _2438 / max(_2441, 9.9999997473787516355514526367188e-05f).xx;\n            if (_743_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _743_light_shadow_v[i].x;\n                float param_1 = _743_light_shadow_v[i].y;\n                float2 param_2 = -_2438;\n                float param_3 = _743_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2438;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_743_light_color[i].xyz * (att * max(dot(_2392, to_l), 0.0f)));\n    }\n    return (sum * _743_fx_rim.xyz) * (a0 * (1.0f - min(min(_2303, _2314), min(_2325, _2336))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _749 = gl_FragCoord.xy * _743_fa_target.xy;\n    float _753 = _749.y;\n    return float2(_749.x, lerp(_753, 1.0f - _753, _743_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _791 = base_mode < 0.5f;\n    bool _802;\n    if (!_791)\n    {\n        _802 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _802 = _791;\n    }\n    float _803;\n    if (_802)\n    {\n        _803 = shape_half.x;\n    }\n    else\n    {\n        _803 = 0.0f;\n    }\n    QuadInput _3437 = { uv, color, world_xy, fa_screen_uv(), _743_fa_time.x, base_mode, 0.0f.xxxx, _803 };\n    return _3437;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _726 = scene_rgb(param);\n    return _726;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = _817_tint.xyz;\n    float4 _824 = s.color;\n    float3 _826 = _824.xyz * fa_scene_rgb(param);\n    s.color.x = _826.x;\n    s.color.y = _826.y;\n    s.color.z = _826.z;\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _864 = p.x >= lo.x;\n    bool _872;\n    if (_864)\n    {\n        _872 = p.y >= lo.y;\n    }\n    else\n    {\n        _872 = _864;\n    }\n    bool _880;\n    if (_872)\n    {\n        _880 = p.x <= hi.x;\n    }\n    else\n    {\n        _880 = _872;\n    }\n    bool _888;\n    if (_880)\n    {\n        _888 = p.y <= hi.y;\n    }\n    else\n    {\n        _888 = _880;\n    }\n    return _888 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1064 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1074 = _1064 + dot(_1064, _1064.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1074.x + _1074.y) * _1074.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1088 = floor(p);\n    float2 _1091 = frac(p);\n    float2 _1099 = (_1091 * _1091) * (3.0f.xx - (_1091 * 2.0f));\n    float2 param = _1088;\n    float2 param_1 = _1088 + float2(1.0f, 0.0f);\n    float _1110 = _1099.x;\n    float2 param_2 = _1088 + float2(0.0f, 1.0f);\n    float2 param_3 = _1088 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1110), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1110), _1099.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _897 = float((i % 3) - 1);\n    float2 d = float2(_897, float((i / 3) - 1));\n    bool _905 = _897 != 0.0f;\n    bool _911;\n    if (_905)\n    {\n        _911 = d.y != 0.0f;\n    }\n    else\n    {\n        _911 = _905;\n    }\n    if (_911 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _974;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _940 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _940;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _940) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _972 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _974 = min(m, _972);\n            }\n            else\n            {\n                _974 = max(m, _972);\n            }\n            m = _974;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1007 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1013 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1007) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1013 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1158 = int(fa_fx_v + 0.5f);\n    int t = _1158;\n    int param = _1158;\n    float4 _1162 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1167 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1172 = fa_fx_texel(param_2);\n    t += 3;\n    int _1179 = int(_1162.x + 0.5f);\n    float2 _1182 = _1172.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1187 = _1167.xy;\n    float2 lo = _1187;\n    float2 _1190 = _1167.zw;\n    float2 hi = _1190;\n    if (_1162.y > 0.5f)\n    {\n        float2 _1205 = floor(((uv - _1187) / _1190) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1205;\n        float2 _1212 = _1187 + (_1205 * _1190);\n        lo = _1212;\n        hi = _1212 + _1172.zw;\n    }\n    float2 _1227 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1232 = _1182 * 0.00999999977648258209228515625f;\n    float2 _1233 = lo - _1232;\n    float2 _1238 = hi + _1232;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1259 = (_1179 & 1) != 0;\n    if (_1259)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1273 = (_1179 & 2) != 0;\n    if (_1273)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1287 = (_1179 & 4) != 0;\n    if (_1287)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1298 = (_1179 & 8) != 0;\n    if (_1298)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1312 = (_1179 & 16) != 0;\n    if (_1312)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1327 = (_1179 & 32) != 0;\n    if (_1327)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1342 = (_1179 & 64) != 0;\n    if (_1342)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1361 = (_1179 & 128) != 0;\n    if (_1361)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1378 = uv.x >= _1233.x;\n    bool _1386;\n    if (_1378)\n    {\n        _1386 = uv.y >= _1233.y;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1394;\n    if (_1386)\n    {\n        _1394 = uv.x <= _1238.x;\n    }\n    else\n    {\n        _1394 = _1386;\n    }\n    bool _1402;\n    if (_1394)\n    {\n        _1402 = uv.y <= _1238.y;\n    }\n    else\n    {\n        _1402 = _1394;\n    }\n    float _1405;\n    if (_1402)\n    {\n        _1405 = c.w;\n    }\n    else\n    {\n        _1405 = 0.0f;\n    }\n    float alpha = _1405;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1233;\n    float2 param_21 = _1238;\n    float _1422 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1179 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1182) / max(_1162.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1327)\n    {\n        float _1464 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1471 = smoothstep(_1464, _1464 + 0.0199999995529651641845703125f, n);\n        float _1475 = _1464 + dis_b.x;\n        alpha *= _1471;\n        float3 param_23 = dis_a.xyz;\n        float3 _1495 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1495, (((1.0f - smoothstep(_1475, _1475 + 0.0199999995529651641845703125f, n)) * _1471) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1342)\n    {\n        float _1534 = ((dot(_1227 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1545 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1551 = smoothstep(_1545, _1545 + 0.0199999995529651641845703125f, _1534);\n        float _1555 = _1545 + burn_c.x;\n        alpha *= _1551;\n        float3 _1595 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1599 = scene_rgb(param_24);\n        float3 _1602 = lerp(_1595, _1599, ((((1.0f - smoothstep(_1555, _1555 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1534)) * _1551) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1602;\n        float3 param_25 = burn_a.xyz;\n        float3 _1607 = scene_rgb(param_25);\n        rgb = lerp(_1602, _1607, (((1.0f - smoothstep(_1555, _1555 + 0.0199999995529651641845703125f, _1534)) * _1551) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1273)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1233;\n        float2 param_28 = _1238;\n        float2 param_29 = _1182;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1640 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1640, ((_1422 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1287)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1659 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1659, flash_a.w.xxx);\n    }\n    if (_1298)\n    {\n        float _1692 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1698 = 0.5f * _1692;\n        float3 param_34 = shine_a.xyz;\n        float3 _1716 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1716, ((1.0f - smoothstep(0.0f, _1698, abs(((dot(_1227 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1692, 1.0f + _1698, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1727 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1361)\n    {\n        float2 _1745 = uv - (shad_b.xy * _1182);\n        float2 param_35 = _1745;\n        float2 param_36 = _1233;\n        float2 param_37 = _1238;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1745 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1182);\n            float2 param_41 = _1233;\n            float2 param_42 = _1238;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1795 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1727;\n        float3 param_43 = shad_a.xyz;\n        float3 _1799 = scene_rgb(param_43);\n        acc = float4(_1799 * _1795, _1795);\n    }\n    if (_1312)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1233;\n        float2 param_46 = _1238;\n        float2 param_47 = _1182;\n        float param_48 = glow_b.x;\n        float _1830 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1727;\n        float3 param_49 = glow_a.xyz;\n        float3 _1834 = scene_rgb(param_49);\n        acc = float4(_1834 * _1830, _1830) + (acc * (1.0f - _1830));\n    }\n    if (_1259)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1233;\n        float2 param_52 = _1238;\n        float2 param_53 = _1182;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1874 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1422)) * outl_a.w) * _1727;\n        float3 param_56 = outl_a.xyz;\n        float3 _1878 = scene_rgb(param_56);\n        acc = float4(_1878 * _1874, _1874) + (acc * (1.0f - _1874));\n    }\n    float4 _1899 = acc;\n    float4 _1903 = float4(rgb * alpha, alpha) + (_1899 * (1.0f - alpha));\n    acc = _1903;\n    float3 _1908;\n    if (_1903.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1908 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1908 = rgb;\n    }\n    return float4(_1908, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2832 = params.x > 31.5f;\n    if (_2832)\n    {\n        mode -= 32.0f;\n    }\n    float _2840 = mode;\n    bool _2842 = _2840 > 15.5f;\n    if (_2842)\n    {\n        mode -= 16.0f;\n    }\n    float _2850 = mode;\n    bool _2852 = _2850 > 7.5f;\n    if (_2852)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2842)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2842)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2914 = tex_color(param_5);\n                float4 _2916 = _2914 * color;\n                float4 param_6 = _2916;\n                float param_7 = mode;\n                float _2923 = _2916.w;\n                frag_color = float4(lit_color(param_6, param_7), _2923);\n                if (_743_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2923;\n                    float param_9 = mode;\n                    float4 _2939 = frag_color;\n                    float3 _2941 = _2939.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2941.x;\n                    frag_color.y = _2941.y;\n                    frag_color.z = _2941.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2971 = length(uv);\n                    float _2974 = fwidth(_2971);\n                    float _2975 = max(_2974, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2971) / _2975) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2971) / _2975) + 0.5f, 0.0f, 1.0f) * clamp(((_2971 - params.y) / _2975) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3015 = clamp(1.0f - _2971, 0.0f, 1.0f);\n                            cov = (_3015 * _3015) * (3.0f - (2.0f * _3015));\n                        }\n                    }\n                    float3 _3024;\n                    if (_2842)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3024 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3024 = color.xyz;\n                    }\n                    frag_color = float4(_3024, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_743_fx_emit.w > 0.5f)\n    {\n        float3 e = _743_fx_emit.xyz;\n        if (_743_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _743_fx_emit_uv.xy) + _743_fx_emit_uv.zw).xyz;\n            float param_13 = _743_fx_emit.w - 2.0f;\n            float3 _3079 = fa_tex_fix(param_12, param_13);\n            e *= _3079;\n        }\n        float4 _3083 = frag_color;\n        float3 _3085 = _3083.xyz + e;\n        frag_color.x = _3085.x;\n        frag_color.y = _3085.y;\n        frag_color.z = _3085.z;\n    }\n    float param_14 = mode;\n    float4 _3417 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3419 = { _3417 };\n    QuadSurface param_16 = _3419;\n    fragment(param_15, param_16);\n    _3417 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2832)\n    {\n        float4 _3118 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3123 = scene_rgb(param_18);\n        float3 _3127 = lerp(_3118.xyz, _3123, color2.w.xxx);\n        frag_color.x = _3127.x;\n        frag_color.y = _3127.y;\n        frag_color.z = _3127.z;\n    }\n    if (_2852)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3150 = _743_fog_col.w > 0.0f;\n    bool _3157;\n    if (!_3150)\n    {\n        _3157 = _743_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3157 = _3150;\n    }\n    if (_3157)\n    {\n        float3 _3171 = float3(world_xy, world_z) - _743_fog_eye.xyz;\n        float _3177 = dot(_3171, _743_fog_c.xyz);\n        bool _3181 = _743_fog_c.w > 0.5f;\n        float _3182;\n        if (_3181)\n        {\n            _3182 = _3177;\n        }\n        else\n        {\n            _3182 = length(_3171);\n        }\n        float _3194 = _3182 - _743_fog_b.x;\n        if (_3194 > 0.0f)\n        {\n            float _3203 = _743_fog_col.w * _3194;\n            float tau = _3203 * _3203;\n            if (_743_fog_b.y > 0.0f)\n            {\n                float _3219;\n                if (_3181)\n                {\n                    _3219 = world_xy.y - (_743_fog_c.y * _3177);\n                }\n                else\n                {\n                    _3219 = _743_fog_eye.y;\n                }\n                float _3240 = lerp(_3219, world_xy.y, clamp(_743_fog_b.x / _3182, 0.0f, 1.0f));\n                float _3244 = world_xy.y - _3240;\n                float _3249 = _3240 - _743_fog_b.z;\n                float _3254 = world_xy.y - _743_fog_b.z;\n                bool _3257 = _3249 <= 0.0f;\n                bool _3258 = !_3257;\n                bool _3264;\n                if (_3258)\n                {\n                    _3264 = _743_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3264 = _3257;\n                }\n                float _3265;\n                if (_3264)\n                {\n                    _3265 = _743_fog_b.y;\n                }\n                else\n                {\n                    _3265 = _743_fog_b.y * exp(-min(_743_fog_b.w * _3249, 80.0f));\n                }\n                bool _3292;\n                if (_3258)\n                {\n                    _3292 = _743_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3292 = _3257;\n                }\n                float _3293;\n                if (_3292)\n                {\n                    _3293 = _743_fog_b.y * _3249;\n                }\n                else\n                {\n                    _3293 = (_743_fog_b.y * (1.0f - exp(-min(_743_fog_b.w * _3249, 80.0f)))) / _743_fog_b.w;\n                }\n                bool _3318 = _3254 <= 0.0f;\n                bool _3325;\n                if (!_3318)\n                {\n                    _3325 = _743_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3325 = _3318;\n                }\n                float _3326;\n                if (_3325)\n                {\n                    _3326 = _743_fog_b.y * _3254;\n                }\n                else\n                {\n                    _3326 = (_743_fog_b.y * (1.0f - exp(-min(_743_fog_b.w * _3254, 80.0f)))) / _743_fog_b.w;\n                }\n                float _3353;\n                if (abs(_3244) < 0.001000000047497451305389404296875f)\n                {\n                    _3353 = _3265;\n                }\n                else\n                {\n                    _3353 = (_3326 - _3293) / _3244;\n                }\n                tau += (_3194 * max(_3353, 0.0f));\n            }\n            float4 _3376 = frag_color;\n            float3 _3384 = lerp(_3376.xyz, _743_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3384.x;\n            frag_color.y = _3384.y;\n            frag_color.z = _3384.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_743",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_817",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _157_lit : packoffset(c0);\n    float4 _157_ambient : packoffset(c1);\n    float4 _157_normal_uv : packoffset(c2);\n    float4 _157_flat_ambient : packoffset(c3);\n    float4 _157_light_map : packoffset(c4);\n    float4 _157_light_pos[16] : packoffset(c5);\n    float4 _157_light_color[16] : packoffset(c21);\n    float4 _157_light_shadow_v[16] : packoffset(c37);\n    float4 _157_fog_col : packoffset(c53);\n    float4 _157_fog_b : packoffset(c54);\n    float4 _157_fog_c : packoffset(c55);\n    float4 _157_fog_eye : packoffset(c56);\n    float4 _157_fa_time : packoffset(c57);\n    float4 _157_fa_target : packoffset(c58);\n    float4 _157_fx_emit : packoffset(c59);\n    float4 _157_fx_emit_uv : packoffset(c60);\n    float4 _157_fx_rim : packoffset(c61);\n    float4 _157_fx_rim_uv : packoffset(c62);\n    float4 _157_light_cookie[16] : packoffset(c63);\n    float4 _157_light_cookie_xf[16] : packoffset(c79);\n    float4 _157_fa_scene : packoffset(c95);\n    float4 _157_fa_world_uv[3] : packoffset(c96);\n    float4 _157_gi_xf : packoffset(c99);\n    float4 _157_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _239_tint : packoffset(c0);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _164 = gl_FragCoord.xy * _157_fa_target.xy;\n    float _169 = _164.y;\n    return float2(_164.x, lerp(_169, 1.0f - _169, _157_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _213 = base_mode < 0.5f;\n    bool _224;\n    if (!_213)\n    {\n        _224 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _224 = _213;\n    }\n    float _225;\n    if (_224)\n    {\n        _225 = shape_half.x;\n    }\n    else\n    {\n        _225 = 0.0f;\n    }\n    QuadInput _352 = { uv, color, world_xy, fa_screen_uv(), _157_fa_time.x, base_mode, 0.0f.xxxx, _225 };\n    return _352;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = _239_tint.xyz;\n    float4 _246 = s.color;\n    float3 _248 = _246.xyz * fa_scene_rgb(param);\n    s.color.x = _248.x;\n    s.color.y = _248.y;\n    s.color.z = _248.z;\n}\n\nvoid frag_main()\n{\n    float4 _267 = tex.Sample(smp, uv);\n    float3 param = _267.xyz;\n    float param_1 = xform.y;\n    float3 _276 = fa_tex_fix(param, param_1);\n    frag_color = float4(_276, _267.w) * color;\n    float param_2 = 0.0f;\n    float4 _332 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _334 = { _332 };\n    QuadSurface param_4 = _334;\n    fragment(param_3, param_4);\n    _332 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_239",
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
