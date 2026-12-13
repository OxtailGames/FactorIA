{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
  "params": [
    "amount",
    "dx",
    "dy"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _733_lit : packoffset(c0);\n    float4 _733_ambient : packoffset(c1);\n    float4 _733_normal_uv : packoffset(c2);\n    float4 _733_flat_ambient : packoffset(c3);\n    float4 _733_light_map : packoffset(c4);\n    float4 _733_light_pos[16] : packoffset(c5);\n    float4 _733_light_color[16] : packoffset(c21);\n    float4 _733_light_shadow_v[16] : packoffset(c37);\n    float4 _733_fog_col : packoffset(c53);\n    float4 _733_fog_b : packoffset(c54);\n    float4 _733_fog_c : packoffset(c55);\n    float4 _733_fog_eye : packoffset(c56);\n    float4 _733_fa_time : packoffset(c57);\n    float4 _733_fa_target : packoffset(c58);\n    float4 _733_fx_emit : packoffset(c59);\n    float4 _733_fx_emit_uv : packoffset(c60);\n    float4 _733_fx_rim : packoffset(c61);\n    float4 _733_fx_rim_uv : packoffset(c62);\n    float4 _733_light_cookie[16] : packoffset(c63);\n    float4 _733_light_cookie_xf[16] : packoffset(c79);\n    float4 _733_fa_scene : packoffset(c95);\n    float4 _733_fa_world_uv[3] : packoffset(c96);\n    float4 _733_gi_xf : packoffset(c99);\n    float4 _733_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _853_amount : packoffset(c0);\n    float _853_fa_pad0 : packoffset(c0.y);\n    float _853_fa_pad1 : packoffset(c0.z);\n    float _853_fa_pad2 : packoffset(c0.w);\n    float _853_dx : packoffset(c1);\n    float _853_fa_pad3 : packoffset(c1.y);\n    float _853_fa_pad4 : packoffset(c1.z);\n    float _853_fa_pad5 : packoffset(c1.w);\n    float _853_dy : packoffset(c2);\n    float _853_fa_pad6 : packoffset(c2.y);\n    float _853_fa_pad7 : packoffset(c2.z);\n    float _853_fa_pad8 : packoffset(c2.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_scene_tex : register(t7);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _694 = tex.Sample(smp, p);\n    float3 param = _694.xyz;\n    float param_1 = xform.y;\n    float3 _704 = fa_tex_fix(param, param_1);\n    return float4(_704, _694.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2017 = (world_xy * _733_gi_xf.xy) + _733_gi_xf.zw;\n    float4 _2024 = fx_gi_tex.SampleLevel(light_smp, _2017, 0.0f);\n    float _2027 = _2017.x;\n    bool _2028 = _2027 >= 0.0f;\n    bool _2034;\n    if (_2028)\n    {\n        _2034 = _2017.y >= 0.0f;\n    }\n    else\n    {\n        _2034 = _2028;\n    }\n    bool _2040;\n    if (_2034)\n    {\n        _2040 = _2027 <= 1.0f;\n    }\n    else\n    {\n        _2040 = _2034;\n    }\n    bool _2046;\n    if (_2040)\n    {\n        _2046 = _2017.y <= 1.0f;\n    }\n    else\n    {\n        _2046 = _2040;\n    }\n    bool _2053;\n    if (_2046)\n    {\n        _2053 = _2024.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2053 = _2046;\n    }\n    float3 _2054;\n    if (_2053)\n    {\n        _2054 = (_2024.xyz / _2024.w.xxx) * _733_gi_p.x;\n    }\n    else\n    {\n        _2054 = 0.0f.xxx;\n    }\n    return _2054;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _185 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_185.x * 255.0f) + 0.5f) * 256.0f) + floor((_185.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0f * floor(_287 * 0.0009765625f));\n    float _300 = _297 + 1.0f;\n    float i1 = _300;\n    if (_300 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _287);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _337 = length(d);\n    float result = 1.0f;\n    if (_337 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _348 = atan2(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0f)\n        {\n            _351 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875f;\n        float _370 = min((size * 10.0f) / _337, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0f * floor(_396 * 0.0009765625f));\n            float _410 = shadow_texel(param, param_1) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _442 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _337)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _466 = 1.0f - (0.800000011920928955078125f * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _222 = atan2(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0f)\n    {\n        _225 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875f;\n    float _242 = min(floor(_237), 1023.0f);\n    float _249 = _242 + 1.0f;\n    float i1 = _249;\n    if (_249 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _209) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _209) + 0.5f, 0.0f, 1.0f), _237 - _242);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _547 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5f;\n    float2 c = float2(_551, 0.5f - _547.y);\n    bool _559 = _551 >= 0.0f;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0f;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0f;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    float2 _579 = c;\n    float2 _584 = clamp(_579, 0.001953125f.xx, 0.998046875f.xx);\n    c = _584;\n    return float3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_733_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _733_light_cookie[i];\n    float4 param_1 = _733_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1992 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1992.xy, 0.0f);\n    return cookie_value(param_3) * _1992.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2076 = _733_lit.y > 0.5f;\n    if (_2076)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _733_normal_uv.xy) + _733_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2100 = fa_tex_fix(param, param_1);\n        float3 _2103 = (_2100 * 2.0f) - 1.0f.xxx;\n        float _2110 = cos(params.y);\n        float _2112 = sin(params.y);\n        n = normalize(float3((float2(_2110, _2112) * _2103.x) + ((float2(-_2112, _2110) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2103.y), max(_2103.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2145 = !_2076;\n    bool _2151;\n    if (_2145)\n    {\n        _2151 = _733_lit.z > 0.5f;\n    }\n    else\n    {\n        _2151 = _2145;\n    }\n    float3 _2154;\n    if (_2151)\n    {\n        _2154 = _733_flat_ambient.xyz;\n    }\n    else\n    {\n        _2154 = _733_ambient.xyz;\n    }\n    float3 total = _2154;\n    if (_733_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2179;\n    if (_2151)\n    {\n        _2179 = _733_lit.z < 1.5f;\n    }\n    else\n    {\n        _2179 = _2151;\n    }\n    if (_2179)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _733_light_map.xy, 0.0f).xyz * _733_light_map.z);\n    }\n    float3 l;\n    float _2305;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2216;\n        if (!_2151)\n        {\n            _2216 = float(i) >= _733_lit.x;\n        }\n        else\n        {\n            _2216 = _2151;\n        }\n        if (_2216)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_733_light_pos[i].w < 0.0f)\n        {\n            l = _733_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2242 = _733_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2242) / max(_733_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _733_light_color[i].w);\n            float3 _2261 = float3(_2242, _733_light_pos[i].z);\n            l = _2261 / max(length(_2261), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_733_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _733_light_shadow_v[i].x;\n                float param_3 = _733_light_shadow_v[i].y;\n                float2 param_4 = -_2242;\n                float param_5 = _733_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2242;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2076)\n        {\n            _2305 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2305 = 1.0f;\n        }\n        total += (_733_light_color[i].xyz * (att * _2305));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2555 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2559 = uv * _2555;\n    float _2565 = _2555.x;\n    float _2567 = _2555.y;\n    float _2569 = clamp(shape_rs.x, 0.0f, min(_2565, _2567));\n    float2 _2580 = (abs(_2559) - _2555) + _2569.xx;\n    float d = (length(max(_2580, 0.0f.xx)) + min(max(_2580.x, _2580.y), 0.0f)) - _2569;\n    float ax = params.y;\n    bool _2601 = params.y > 15.0f;\n    if (_2601)\n    {\n        ax -= 20.0f;\n    }\n    float _2612;\n    if (ax <= (-1.5f))\n    {\n        _2612 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2612 = 0.0f;\n    }\n    if (_2612 > 0.0f)\n    {\n        float _2626 = _2612 * 0.5f;\n        d = abs(d + _2626) - _2626;\n    }\n    float _2634 = fwidth(d);\n    float _2635 = max(_2634, 9.9999997473787516355514526367188e-05f);\n    float _2645 = clamp(0.5f - (d / max(shape_rs.y, _2635)), 0.0f, 1.0f);\n    float _2650;\n    if (shape_rs.y > _2635)\n    {\n        _2650 = (_2645 * _2645) * (3.0f - (2.0f * _2645));\n    }\n    else\n    {\n        _2650 = _2645;\n    }\n    float4 c = color;\n    bool _2670 = (_2612 <= 0.0f) && (ax > (-0.5f));\n    if (_2670)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2685 = cos(ax);\n            float _2687 = sin(ax);\n            g = ((dot(_2559, float2(_2685, _2687)) / max((abs(_2685) * _2565) + (abs(_2687) * _2567), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2601)\n        {\n            float4 _2730 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2730;\n            float3 param = _2730.xyz;\n            float param_1 = xform.y;\n            float3 _2737 = fa_tex_fix(param, param_1);\n            float4 _3582 = c;\n            _3582.x = _2737.x;\n            _3582.y = _2737.y;\n            _3582.z = _2737.z;\n            c = _3582;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2749 = scene_rgb(param_2);\n            float4 _2774 = lerp(float4(color.xyz * color.w, color.w), float4(_2749 * color2.w, color2.w), g.xxxx);\n            float _2776 = _2774.w;\n            float3 _2778;\n            if (_2776 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2778 = _2774.xyz / _2776.xxx;\n            }\n            else\n            {\n                _2778 = color.xyz;\n            }\n            c = float4(_2778, _2776);\n        }\n    }\n    float4 _3591 = c;\n    _3591.w = _3591.w * _2650;\n    c = _3591;\n    if (_2670 || (shape_rs.y > 0.0f))\n    {\n        float _2819 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2828 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2828 + (_2819 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2834 = fa_srgb_to_linear(param_4);\n            float4 _3594 = c;\n            _3594.x = _2834.x;\n            _3594.y = _2834.y;\n            _3594.z = _2834.z;\n            c = _3594;\n        }\n        else\n        {\n            float4 _2844 = c;\n            float3 _2847 = _2844.xyz + (_2819 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3601 = _2844;\n            _3601.x = _2847.x;\n            _3601.y = _2847.y;\n            _3601.z = _2847.z;\n            c = _3601;\n        }\n        float4 _3606 = c;\n        _3606.w = clamp(_3606.w + ((_2819 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3606.w)), 0.0f, 1.0f);\n        c = _3606;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2342 = float2(_733_fx_rim_uv.x, 0.0f);\n    float4 _2344 = tex.Sample(smp, uv - _2342);\n    float _2345 = _2344.w;\n    float4 _2355 = tex.Sample(smp, uv + _2342);\n    float _2356 = _2355.w;\n    float2 _2364 = float2(0.0f, _733_fx_rim_uv.y);\n    float4 _2366 = tex.Sample(smp, uv - _2364);\n    float _2367 = _2366.w;\n    float4 _2377 = tex.Sample(smp, uv + _2364);\n    float _2378 = _2377.w;\n    float _2393 = _2345 - _2356;\n    float _2396 = _2378 - _2367;\n    float _2406 = cos(params.y);\n    float _2408 = sin(params.y);\n    float2 _2434 = ((float2(_2406, _2408) * _2393) + ((float2(-_2408, _2406) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2396)) / max(length(float2(_2393, _2396)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _733_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_733_light_pos[i].w < 0.0f)\n        {\n            to_l = _733_light_pos[i].xy / max(length(_733_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2480 = _733_light_pos[i].xy - world_xy;\n            float _2483 = length(_2480);\n            att = pow(clamp(1.0f - (_2483 / max(_733_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _733_light_color[i].w);\n            to_l = _2480 / max(_2483, 9.9999997473787516355514526367188e-05f).xx;\n            if (_733_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _733_light_shadow_v[i].x;\n                float param_1 = _733_light_shadow_v[i].y;\n                float2 param_2 = -_2480;\n                float param_3 = _733_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2480;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_733_light_color[i].xyz * (att * max(dot(_2434, to_l), 0.0f)));\n    }\n    return (sum * _733_fx_rim.xyz) * (a0 * (1.0f - min(min(_2345, _2356), min(_2367, _2378))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _784 = gl_FragCoord.xy * _733_fa_target.xy;\n    float _788 = _784.y;\n    return float2(_784.x, lerp(_788, 1.0f - _788, _733_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _824 = base_mode < 0.5f;\n    bool _835;\n    if (!_824)\n    {\n        _835 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _835 = _824;\n    }\n    float _836;\n    if (_835)\n    {\n        _836 = shape_half.x;\n    }\n    else\n    {\n        _836 = 0.0f;\n    }\n    QuadInput _3478 = { uv, color, world_xy, fa_screen_uv(), _733_fa_time.x, base_mode, 0.0f.xxxx, _836 };\n    return _3478;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_733_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _753 = (uv_1 * _733_fa_scene.xy) + _733_fa_scene.zw;\n    float _755 = _753.y;\n    _753.y = lerp(_755, 1.0f - _755, _733_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_753, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + float2(_853_dx, _853_dy);\n    s.color = float4(lerp(s.color.xyz, fa_scene_color(param).xyz, _853_amount.xxx), s.color.w);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _910 = p.x >= lo.x;\n    bool _918;\n    if (_910)\n    {\n        _918 = p.y >= lo.y;\n    }\n    else\n    {\n        _918 = _910;\n    }\n    bool _926;\n    if (_918)\n    {\n        _926 = p.x <= hi.x;\n    }\n    else\n    {\n        _926 = _918;\n    }\n    bool _934;\n    if (_926)\n    {\n        _934 = p.y <= hi.y;\n    }\n    else\n    {\n        _934 = _926;\n    }\n    return _934 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1110 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1120 = _1110 + dot(_1110, _1110.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1120.x + _1120.y) * _1120.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1134 = floor(p);\n    float2 _1137 = frac(p);\n    float2 _1145 = (_1137 * _1137) * (3.0f.xx - (_1137 * 2.0f));\n    float2 param = _1134;\n    float2 param_1 = _1134 + float2(1.0f, 0.0f);\n    float _1156 = _1145.x;\n    float2 param_2 = _1134 + float2(0.0f, 1.0f);\n    float2 param_3 = _1134 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1156), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1156), _1145.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _943 = float((i % 3) - 1);\n    float2 d = float2(_943, float((i / 3) - 1));\n    bool _951 = _943 != 0.0f;\n    bool _957;\n    if (_951)\n    {\n        _957 = d.y != 0.0f;\n    }\n    else\n    {\n        _957 = _951;\n    }\n    if (_957 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _1020;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _986 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _986;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _986) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1018 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1020 = min(m, _1018);\n            }\n            else\n            {\n                _1020 = max(m, _1018);\n            }\n            m = _1020;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1053 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1059 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1053) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1059 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1203 = int(fa_fx_v + 0.5f);\n    int t = _1203;\n    int param = _1203;\n    float4 _1207 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1212 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1217 = fa_fx_texel(param_2);\n    t += 3;\n    int _1224 = int(_1207.x + 0.5f);\n    float2 _1227 = _1217.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1231 = _1212.xy;\n    float2 lo = _1231;\n    float2 _1234 = _1212.zw;\n    float2 hi = _1234;\n    if (_1207.y > 0.5f)\n    {\n        float2 _1249 = floor(((uv - _1231) / _1234) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1249;\n        float2 _1256 = _1231 + (_1249 * _1234);\n        lo = _1256;\n        hi = _1256 + _1217.zw;\n    }\n    float2 _1271 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1276 = _1227 * 0.00999999977648258209228515625f;\n    float2 _1277 = lo - _1276;\n    float2 _1282 = hi + _1276;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1303 = (_1224 & 1) != 0;\n    if (_1303)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1317 = (_1224 & 2) != 0;\n    if (_1317)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1331 = (_1224 & 4) != 0;\n    if (_1331)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1341 = (_1224 & 8) != 0;\n    if (_1341)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1355 = (_1224 & 16) != 0;\n    if (_1355)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1370 = (_1224 & 32) != 0;\n    if (_1370)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1385 = (_1224 & 64) != 0;\n    if (_1385)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1404 = (_1224 & 128) != 0;\n    if (_1404)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1421 = uv.x >= _1277.x;\n    bool _1429;\n    if (_1421)\n    {\n        _1429 = uv.y >= _1277.y;\n    }\n    else\n    {\n        _1429 = _1421;\n    }\n    bool _1437;\n    if (_1429)\n    {\n        _1437 = uv.x <= _1282.x;\n    }\n    else\n    {\n        _1437 = _1429;\n    }\n    bool _1445;\n    if (_1437)\n    {\n        _1445 = uv.y <= _1282.y;\n    }\n    else\n    {\n        _1445 = _1437;\n    }\n    float _1448;\n    if (_1445)\n    {\n        _1448 = c.w;\n    }\n    else\n    {\n        _1448 = 0.0f;\n    }\n    float alpha = _1448;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1277;\n    float2 param_21 = _1282;\n    float _1465 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1224 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1227) / max(_1207.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1370)\n    {\n        float _1507 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1514 = smoothstep(_1507, _1507 + 0.0199999995529651641845703125f, n);\n        float _1518 = _1507 + dis_b.x;\n        alpha *= _1514;\n        float3 param_23 = dis_a.xyz;\n        float3 _1538 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1538, (((1.0f - smoothstep(_1518, _1518 + 0.0199999995529651641845703125f, n)) * _1514) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1385)\n    {\n        float _1577 = ((dot(_1271 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1588 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1594 = smoothstep(_1588, _1588 + 0.0199999995529651641845703125f, _1577);\n        float _1598 = _1588 + burn_c.x;\n        alpha *= _1594;\n        float3 _1638 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1642 = scene_rgb(param_24);\n        float3 _1645 = lerp(_1638, _1642, ((((1.0f - smoothstep(_1598, _1598 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1577)) * _1594) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1645;\n        float3 param_25 = burn_a.xyz;\n        float3 _1650 = scene_rgb(param_25);\n        rgb = lerp(_1645, _1650, (((1.0f - smoothstep(_1598, _1598 + 0.0199999995529651641845703125f, _1577)) * _1594) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1317)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1277;\n        float2 param_28 = _1282;\n        float2 param_29 = _1227;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1683 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1683, ((_1465 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1331)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1702 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1702, flash_a.w.xxx);\n    }\n    if (_1341)\n    {\n        float _1735 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1741 = 0.5f * _1735;\n        float3 param_34 = shine_a.xyz;\n        float3 _1759 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1759, ((1.0f - smoothstep(0.0f, _1741, abs(((dot(_1271 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1735, 1.0f + _1741, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1770 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1404)\n    {\n        float2 _1788 = uv - (shad_b.xy * _1227);\n        float2 param_35 = _1788;\n        float2 param_36 = _1277;\n        float2 param_37 = _1282;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1788 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1227);\n            float2 param_41 = _1277;\n            float2 param_42 = _1282;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1838 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1770;\n        float3 param_43 = shad_a.xyz;\n        float3 _1842 = scene_rgb(param_43);\n        acc = float4(_1842 * _1838, _1838);\n    }\n    if (_1355)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1277;\n        float2 param_46 = _1282;\n        float2 param_47 = _1227;\n        float param_48 = glow_b.x;\n        float _1873 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1770;\n        float3 param_49 = glow_a.xyz;\n        float3 _1877 = scene_rgb(param_49);\n        acc = float4(_1877 * _1873, _1873) + (acc * (1.0f - _1873));\n    }\n    if (_1303)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1277;\n        float2 param_52 = _1282;\n        float2 param_53 = _1227;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1917 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1465)) * outl_a.w) * _1770;\n        float3 param_56 = outl_a.xyz;\n        float3 _1921 = scene_rgb(param_56);\n        acc = float4(_1921 * _1917, _1917) + (acc * (1.0f - _1917));\n    }\n    float4 _1942 = acc;\n    float4 _1946 = float4(rgb * alpha, alpha) + (_1942 * (1.0f - alpha));\n    acc = _1946;\n    float3 _1951;\n    if (_1946.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1951 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1951 = rgb;\n    }\n    return float4(_1951, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2874 = params.x > 31.5f;\n    if (_2874)\n    {\n        mode -= 32.0f;\n    }\n    float _2882 = mode;\n    bool _2884 = _2882 > 15.5f;\n    if (_2884)\n    {\n        mode -= 16.0f;\n    }\n    float _2892 = mode;\n    bool _2894 = _2892 > 7.5f;\n    if (_2894)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2884)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2884)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2956 = tex_color(param_5);\n                float4 _2958 = _2956 * color;\n                float4 param_6 = _2958;\n                float param_7 = mode;\n                float _2965 = _2958.w;\n                frag_color = float4(lit_color(param_6, param_7), _2965);\n                if (_733_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2965;\n                    float param_9 = mode;\n                    float4 _2981 = frag_color;\n                    float3 _2983 = _2981.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2983.x;\n                    frag_color.y = _2983.y;\n                    frag_color.z = _2983.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _3013 = length(uv);\n                    float _3016 = fwidth(_3013);\n                    float _3017 = max(_3016, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _3013) / _3017) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _3013) / _3017) + 0.5f, 0.0f, 1.0f) * clamp(((_3013 - params.y) / _3017) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3057 = clamp(1.0f - _3013, 0.0f, 1.0f);\n                            cov = (_3057 * _3057) * (3.0f - (2.0f * _3057));\n                        }\n                    }\n                    float3 _3066;\n                    if (_2884)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3066 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3066 = color.xyz;\n                    }\n                    frag_color = float4(_3066, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_733_fx_emit.w > 0.5f)\n    {\n        float3 e = _733_fx_emit.xyz;\n        if (_733_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _733_fx_emit_uv.xy) + _733_fx_emit_uv.zw).xyz;\n            float param_13 = _733_fx_emit.w - 2.0f;\n            float3 _3121 = fa_tex_fix(param_12, param_13);\n            e *= _3121;\n        }\n        float4 _3125 = frag_color;\n        float3 _3127 = _3125.xyz + e;\n        frag_color.x = _3127.x;\n        frag_color.y = _3127.y;\n        frag_color.z = _3127.z;\n    }\n    float param_14 = mode;\n    float4 _3458 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3460 = { _3458 };\n    QuadSurface param_16 = _3460;\n    fragment(param_15, param_16);\n    _3458 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2874)\n    {\n        float4 _3160 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3165 = scene_rgb(param_18);\n        float3 _3169 = lerp(_3160.xyz, _3165, color2.w.xxx);\n        frag_color.x = _3169.x;\n        frag_color.y = _3169.y;\n        frag_color.z = _3169.z;\n    }\n    if (_2894)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3192 = _733_fog_col.w > 0.0f;\n    bool _3199;\n    if (!_3192)\n    {\n        _3199 = _733_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3199 = _3192;\n    }\n    if (_3199)\n    {\n        float3 _3213 = float3(world_xy, world_z) - _733_fog_eye.xyz;\n        float _3219 = dot(_3213, _733_fog_c.xyz);\n        bool _3223 = _733_fog_c.w > 0.5f;\n        float _3224;\n        if (_3223)\n        {\n            _3224 = _3219;\n        }\n        else\n        {\n            _3224 = length(_3213);\n        }\n        float _3236 = _3224 - _733_fog_b.x;\n        if (_3236 > 0.0f)\n        {\n            float _3245 = _733_fog_col.w * _3236;\n            float tau = _3245 * _3245;\n            if (_733_fog_b.y > 0.0f)\n            {\n                float _3261;\n                if (_3223)\n                {\n                    _3261 = world_xy.y - (_733_fog_c.y * _3219);\n                }\n                else\n                {\n                    _3261 = _733_fog_eye.y;\n                }\n                float _3282 = lerp(_3261, world_xy.y, clamp(_733_fog_b.x / _3224, 0.0f, 1.0f));\n                float _3286 = world_xy.y - _3282;\n                float _3291 = _3282 - _733_fog_b.z;\n                float _3296 = world_xy.y - _733_fog_b.z;\n                bool _3299 = _3291 <= 0.0f;\n                bool _3300 = !_3299;\n                bool _3306;\n                if (_3300)\n                {\n                    _3306 = _733_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3306 = _3299;\n                }\n                float _3307;\n                if (_3306)\n                {\n                    _3307 = _733_fog_b.y;\n                }\n                else\n                {\n                    _3307 = _733_fog_b.y * exp(-min(_733_fog_b.w * _3291, 80.0f));\n                }\n                bool _3334;\n                if (_3300)\n                {\n                    _3334 = _733_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3334 = _3299;\n                }\n                float _3335;\n                if (_3334)\n                {\n                    _3335 = _733_fog_b.y * _3291;\n                }\n                else\n                {\n                    _3335 = (_733_fog_b.y * (1.0f - exp(-min(_733_fog_b.w * _3291, 80.0f)))) / _733_fog_b.w;\n                }\n                bool _3360 = _3296 <= 0.0f;\n                bool _3367;\n                if (!_3360)\n                {\n                    _3367 = _733_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3367 = _3360;\n                }\n                float _3368;\n                if (_3367)\n                {\n                    _3368 = _733_fog_b.y * _3296;\n                }\n                else\n                {\n                    _3368 = (_733_fog_b.y * (1.0f - exp(-min(_733_fog_b.w * _3296, 80.0f)))) / _733_fog_b.w;\n                }\n                float _3395;\n                if (abs(_3286) < 0.001000000047497451305389404296875f)\n                {\n                    _3395 = _3307;\n                }\n                else\n                {\n                    _3395 = (_3368 - _3335) / _3286;\n                }\n                tau += (_3236 * max(_3395, 0.0f));\n            }\n            float4 _3418 = frag_color;\n            float3 _3426 = lerp(_3418.xyz, _733_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3426.x;\n            frag_color.y = _3426.y;\n            frag_color.z = _3426.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_733",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_853",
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
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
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
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _130_lit : packoffset(c0);\n    float4 _130_ambient : packoffset(c1);\n    float4 _130_normal_uv : packoffset(c2);\n    float4 _130_flat_ambient : packoffset(c3);\n    float4 _130_light_map : packoffset(c4);\n    float4 _130_light_pos[16] : packoffset(c5);\n    float4 _130_light_color[16] : packoffset(c21);\n    float4 _130_light_shadow_v[16] : packoffset(c37);\n    float4 _130_fog_col : packoffset(c53);\n    float4 _130_fog_b : packoffset(c54);\n    float4 _130_fog_c : packoffset(c55);\n    float4 _130_fog_eye : packoffset(c56);\n    float4 _130_fa_time : packoffset(c57);\n    float4 _130_fa_target : packoffset(c58);\n    float4 _130_fx_emit : packoffset(c59);\n    float4 _130_fx_emit_uv : packoffset(c60);\n    float4 _130_fx_rim : packoffset(c61);\n    float4 _130_fx_rim_uv : packoffset(c62);\n    float4 _130_light_cookie[16] : packoffset(c63);\n    float4 _130_light_cookie_xf[16] : packoffset(c79);\n    float4 _130_fa_scene : packoffset(c95);\n    float4 _130_fa_world_uv[3] : packoffset(c96);\n    float4 _130_gi_xf : packoffset(c99);\n    float4 _130_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _265_amount : packoffset(c0);\n    float _265_fa_pad0 : packoffset(c0.y);\n    float _265_fa_pad1 : packoffset(c0.z);\n    float _265_fa_pad2 : packoffset(c0.w);\n    float _265_dx : packoffset(c1);\n    float _265_fa_pad3 : packoffset(c1.y);\n    float _265_fa_pad4 : packoffset(c1.z);\n    float _265_fa_pad5 : packoffset(c1.w);\n    float _265_dy : packoffset(c2);\n    float _265_fa_pad6 : packoffset(c2.y);\n    float _265_fa_pad7 : packoffset(c2.z);\n    float _265_fa_pad8 : packoffset(c2.w);\n};\n\nTexture2D<float4> fa_scene_tex : register(t1);\nSamplerState light_smp : register(s1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _191 = gl_FragCoord.xy * _130_fa_target.xy;\n    float _195 = _191.y;\n    return float2(_191.x, lerp(_195, 1.0f - _195, _130_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5f;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0f;\n    }\n    QuadInput _383 = { uv, color, world_xy, fa_screen_uv(), _130_fa_time.x, base_mode, 0.0f.xxxx, _247 };\n    return _383;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_130_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _152 = (uv_1 * _130_fa_scene.xy) + _130_fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = lerp(_155, 1.0f - _155, _130_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_152, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + float2(_265_dx, _265_dy);\n    s.color = float4(lerp(s.color.xyz, fa_scene_color(param).xyz, _265_amount.xxx), s.color.w);\n}\n\nvoid frag_main()\n{\n    float4 _298 = tex.Sample(smp, uv);\n    float3 param = _298.xyz;\n    float param_1 = xform.y;\n    float3 _309 = fa_tex_fix(param, param_1);\n    frag_color = float4(_309, _298.w) * color;\n    float param_2 = 0.0f;\n    float4 _363 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _365 = { _363 };\n    QuadSurface param_4 = _365;\n    fragment(param_3, param_4);\n    _363 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_130",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_265",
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
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 1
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
