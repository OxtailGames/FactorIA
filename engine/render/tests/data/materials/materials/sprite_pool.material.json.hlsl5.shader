{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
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
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _733_lit : packoffset(c0);\n    float4 _733_ambient : packoffset(c1);\n    float4 _733_normal_uv : packoffset(c2);\n    float4 _733_flat_ambient : packoffset(c3);\n    float4 _733_light_map : packoffset(c4);\n    float4 _733_light_pos[16] : packoffset(c5);\n    float4 _733_light_color[16] : packoffset(c21);\n    float4 _733_light_shadow_v[16] : packoffset(c37);\n    float4 _733_fog_col : packoffset(c53);\n    float4 _733_fog_b : packoffset(c54);\n    float4 _733_fog_c : packoffset(c55);\n    float4 _733_fog_eye : packoffset(c56);\n    float4 _733_fa_time : packoffset(c57);\n    float4 _733_fa_target : packoffset(c58);\n    float4 _733_fx_emit : packoffset(c59);\n    float4 _733_fx_emit_uv : packoffset(c60);\n    float4 _733_fx_rim : packoffset(c61);\n    float4 _733_fx_rim_uv : packoffset(c62);\n    float4 _733_light_cookie[16] : packoffset(c63);\n    float4 _733_light_cookie_xf[16] : packoffset(c79);\n    float4 _733_fa_scene : packoffset(c95);\n    float4 _733_fa_world_uv[3] : packoffset(c96);\n    float4 _733_gi_xf : packoffset(c99);\n    float4 _733_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _851_reflection : packoffset(c0);\n    float _851_fa_pad0 : packoffset(c0.y);\n    float _851_fa_pad1 : packoffset(c0.z);\n    float _851_fa_pad2 : packoffset(c0.w);\n    float _851_refraction : packoffset(c1);\n    float _851_fa_pad3 : packoffset(c1.y);\n    float _851_fa_pad4 : packoffset(c1.z);\n    float _851_fa_pad5 : packoffset(c1.w);\n    float2 _851_size : packoffset(c2);\n    float _851_fa_pad6 : packoffset(c2.z);\n    float _851_fa_pad7 : packoffset(c2.w);\n    float _851_strength : packoffset(c3);\n    float _851_fa_pad8 : packoffset(c3.y);\n    float _851_fa_pad9 : packoffset(c3.z);\n    float _851_fa_pad10 : packoffset(c3.w);\n    float4 _851_tint : packoffset(c4);\n    float _851_waveAmplitude : packoffset(c5);\n    float _851_fa_pad11 : packoffset(c5.y);\n    float _851_fa_pad12 : packoffset(c5.z);\n    float _851_fa_pad13 : packoffset(c5.w);\n    float _851_waveLength : packoffset(c6);\n    float _851_fa_pad14 : packoffset(c6.y);\n    float _851_fa_pad15 : packoffset(c6.z);\n    float _851_fa_pad16 : packoffset(c6.w);\n    float _851_waveSpeed : packoffset(c7);\n    float _851_fa_pad17 : packoffset(c7.y);\n    float _851_fa_pad18 : packoffset(c7.z);\n    float _851_fa_pad19 : packoffset(c7.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_scene_tex : register(t7);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _694 = tex.Sample(smp, p);\n    float3 param = _694.xyz;\n    float param_1 = xform.y;\n    float3 _704 = fa_tex_fix(param, param_1);\n    return float4(_704, _694.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2048 = (world_xy * _733_gi_xf.xy) + _733_gi_xf.zw;\n    float4 _2055 = fx_gi_tex.SampleLevel(light_smp, _2048, 0.0f);\n    float _2058 = _2048.x;\n    bool _2059 = _2058 >= 0.0f;\n    bool _2065;\n    if (_2059)\n    {\n        _2065 = _2048.y >= 0.0f;\n    }\n    else\n    {\n        _2065 = _2059;\n    }\n    bool _2071;\n    if (_2065)\n    {\n        _2071 = _2058 <= 1.0f;\n    }\n    else\n    {\n        _2071 = _2065;\n    }\n    bool _2077;\n    if (_2071)\n    {\n        _2077 = _2048.y <= 1.0f;\n    }\n    else\n    {\n        _2077 = _2071;\n    }\n    bool _2084;\n    if (_2077)\n    {\n        _2084 = _2055.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2084 = _2077;\n    }\n    float3 _2085;\n    if (_2084)\n    {\n        _2085 = (_2055.xyz / _2055.w.xxx) * _733_gi_p.x;\n    }\n    else\n    {\n        _2085 = 0.0f.xxx;\n    }\n    return _2085;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _185 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_185.x * 255.0f) + 0.5f) * 256.0f) + floor((_185.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0f * floor(_287 * 0.0009765625f));\n    float _300 = _297 + 1.0f;\n    float i1 = _300;\n    if (_300 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _287);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _337 = length(d);\n    float result = 1.0f;\n    if (_337 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _348 = atan2(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0f)\n        {\n            _351 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875f;\n        float _370 = min((size * 10.0f) / _337, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0f * floor(_396 * 0.0009765625f));\n            float _410 = shadow_texel(param, param_1) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _442 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _337)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _466 = 1.0f - (0.800000011920928955078125f * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _222 = atan2(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0f)\n    {\n        _225 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875f;\n    float _242 = min(floor(_237), 1023.0f);\n    float _249 = _242 + 1.0f;\n    float i1 = _249;\n    if (_249 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _209) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _209) + 0.5f, 0.0f, 1.0f), _237 - _242);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _547 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5f;\n    float2 c = float2(_551, 0.5f - _547.y);\n    bool _559 = _551 >= 0.0f;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0f;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0f;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    float2 _579 = c;\n    float2 _584 = clamp(_579, 0.001953125f.xx, 0.998046875f.xx);\n    c = _584;\n    return float3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_733_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _733_light_cookie[i];\n    float4 param_1 = _733_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2023 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2023.xy, 0.0f);\n    return cookie_value(param_3) * _2023.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2107 = _733_lit.y > 0.5f;\n    if (_2107)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _733_normal_uv.xy) + _733_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2131 = fa_tex_fix(param, param_1);\n        float3 _2134 = (_2131 * 2.0f) - 1.0f.xxx;\n        float _2141 = cos(params.y);\n        float _2143 = sin(params.y);\n        n = normalize(float3((float2(_2141, _2143) * _2134.x) + ((float2(-_2143, _2141) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2134.y), max(_2134.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2176 = !_2107;\n    bool _2182;\n    if (_2176)\n    {\n        _2182 = _733_lit.z > 0.5f;\n    }\n    else\n    {\n        _2182 = _2176;\n    }\n    float3 _2185;\n    if (_2182)\n    {\n        _2185 = _733_flat_ambient.xyz;\n    }\n    else\n    {\n        _2185 = _733_ambient.xyz;\n    }\n    float3 total = _2185;\n    if (_733_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2210;\n    if (_2182)\n    {\n        _2210 = _733_lit.z < 1.5f;\n    }\n    else\n    {\n        _2210 = _2182;\n    }\n    if (_2210)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _733_light_map.xy, 0.0f).xyz * _733_light_map.z);\n    }\n    float3 l;\n    float _2336;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2247;\n        if (!_2182)\n        {\n            _2247 = float(i) >= _733_lit.x;\n        }\n        else\n        {\n            _2247 = _2182;\n        }\n        if (_2247)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_733_light_pos[i].w < 0.0f)\n        {\n            l = _733_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2273 = _733_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2273) / max(_733_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _733_light_color[i].w);\n            float3 _2292 = float3(_2273, _733_light_pos[i].z);\n            l = _2292 / max(length(_2292), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_733_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _733_light_shadow_v[i].x;\n                float param_3 = _733_light_shadow_v[i].y;\n                float2 param_4 = -_2273;\n                float param_5 = _733_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2273;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2107)\n        {\n            _2336 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2336 = 1.0f;\n        }\n        total += (_733_light_color[i].xyz * (att * _2336));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2586 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2590 = uv * _2586;\n    float _2596 = _2586.x;\n    float _2598 = _2586.y;\n    float _2600 = clamp(shape_rs.x, 0.0f, min(_2596, _2598));\n    float2 _2611 = (abs(_2590) - _2586) + _2600.xx;\n    float d = (length(max(_2611, 0.0f.xx)) + min(max(_2611.x, _2611.y), 0.0f)) - _2600;\n    float ax = params.y;\n    bool _2632 = params.y > 15.0f;\n    if (_2632)\n    {\n        ax -= 20.0f;\n    }\n    float _2643;\n    if (ax <= (-1.5f))\n    {\n        _2643 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2643 = 0.0f;\n    }\n    if (_2643 > 0.0f)\n    {\n        float _2657 = _2643 * 0.5f;\n        d = abs(d + _2657) - _2657;\n    }\n    float _2665 = fwidth(d);\n    float _2666 = max(_2665, 9.9999997473787516355514526367188e-05f);\n    float _2676 = clamp(0.5f - (d / max(shape_rs.y, _2666)), 0.0f, 1.0f);\n    float _2681;\n    if (shape_rs.y > _2666)\n    {\n        _2681 = (_2676 * _2676) * (3.0f - (2.0f * _2676));\n    }\n    else\n    {\n        _2681 = _2676;\n    }\n    float4 c = color;\n    bool _2701 = (_2643 <= 0.0f) && (ax > (-0.5f));\n    if (_2701)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2716 = cos(ax);\n            float _2718 = sin(ax);\n            g = ((dot(_2590, float2(_2716, _2718)) / max((abs(_2716) * _2596) + (abs(_2718) * _2598), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2632)\n        {\n            float4 _2761 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2761;\n            float3 param = _2761.xyz;\n            float param_1 = xform.y;\n            float3 _2768 = fa_tex_fix(param, param_1);\n            float4 _3611 = c;\n            _3611.x = _2768.x;\n            _3611.y = _2768.y;\n            _3611.z = _2768.z;\n            c = _3611;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2780 = scene_rgb(param_2);\n            float4 _2805 = lerp(float4(color.xyz * color.w, color.w), float4(_2780 * color2.w, color2.w), g.xxxx);\n            float _2807 = _2805.w;\n            float3 _2809;\n            if (_2807 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2809 = _2805.xyz / _2807.xxx;\n            }\n            else\n            {\n                _2809 = color.xyz;\n            }\n            c = float4(_2809, _2807);\n        }\n    }\n    float4 _3620 = c;\n    _3620.w = _3620.w * _2681;\n    c = _3620;\n    if (_2701 || (shape_rs.y > 0.0f))\n    {\n        float _2850 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2859 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2859 + (_2850 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2865 = fa_srgb_to_linear(param_4);\n            float4 _3623 = c;\n            _3623.x = _2865.x;\n            _3623.y = _2865.y;\n            _3623.z = _2865.z;\n            c = _3623;\n        }\n        else\n        {\n            float4 _2875 = c;\n            float3 _2878 = _2875.xyz + (_2850 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3630 = _2875;\n            _3630.x = _2878.x;\n            _3630.y = _2878.y;\n            _3630.z = _2878.z;\n            c = _3630;\n        }\n        float4 _3635 = c;\n        _3635.w = clamp(_3635.w + ((_2850 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3635.w)), 0.0f, 1.0f);\n        c = _3635;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2373 = float2(_733_fx_rim_uv.x, 0.0f);\n    float4 _2375 = tex.Sample(smp, uv - _2373);\n    float _2376 = _2375.w;\n    float4 _2386 = tex.Sample(smp, uv + _2373);\n    float _2387 = _2386.w;\n    float2 _2395 = float2(0.0f, _733_fx_rim_uv.y);\n    float4 _2397 = tex.Sample(smp, uv - _2395);\n    float _2398 = _2397.w;\n    float4 _2408 = tex.Sample(smp, uv + _2395);\n    float _2409 = _2408.w;\n    float _2424 = _2376 - _2387;\n    float _2427 = _2409 - _2398;\n    float _2437 = cos(params.y);\n    float _2439 = sin(params.y);\n    float2 _2465 = ((float2(_2437, _2439) * _2424) + ((float2(-_2439, _2437) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2427)) / max(length(float2(_2424, _2427)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _733_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_733_light_pos[i].w < 0.0f)\n        {\n            to_l = _733_light_pos[i].xy / max(length(_733_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2511 = _733_light_pos[i].xy - world_xy;\n            float _2514 = length(_2511);\n            att = pow(clamp(1.0f - (_2514 / max(_733_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _733_light_color[i].w);\n            to_l = _2511 / max(_2514, 9.9999997473787516355514526367188e-05f).xx;\n            if (_733_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _733_light_shadow_v[i].x;\n                float param_1 = _733_light_shadow_v[i].y;\n                float2 param_2 = -_2511;\n                float param_3 = _733_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2511;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_733_light_color[i].xyz * (att * max(dot(_2465, to_l), 0.0f)));\n    }\n    return (sum * _733_fx_rim.xyz) * (a0 * (1.0f - min(min(_2376, _2387), min(_2398, _2409))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _784 = gl_FragCoord.xy * _733_fa_target.xy;\n    float _788 = _784.y;\n    return float2(_784.x, lerp(_788, 1.0f - _788, _733_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _824 = base_mode < 0.5f;\n    bool _835;\n    if (!_824)\n    {\n        _835 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _835 = _824;\n    }\n    float _836;\n    if (_835)\n    {\n        _836 = shape_half.x;\n    }\n    else\n    {\n        _836 = 0.0f;\n    }\n    QuadInput _3507 = { uv, color, world_xy, fa_screen_uv(), _733_fa_time.x, base_mode, 0.0f.xxxx, _836 };\n    return _3507;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_733_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _753 = (uv_1 * _733_fa_scene.xy) + _733_fa_scene.zw;\n    float _755 = _753.y;\n    _753.y = lerp(_755, 1.0f - _755, _733_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_753, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + (float2(_851_refraction + _851_strength, 0.0f) * _733_fa_target.xy);\n    s.color = float4(lerp(fa_scene_color(param).xyz, _851_tint.xyz, _851_tint.w.xxx), 1.0f);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _941 = p.x >= lo.x;\n    bool _949;\n    if (_941)\n    {\n        _949 = p.y >= lo.y;\n    }\n    else\n    {\n        _949 = _941;\n    }\n    bool _957;\n    if (_949)\n    {\n        _957 = p.x <= hi.x;\n    }\n    else\n    {\n        _957 = _949;\n    }\n    bool _965;\n    if (_957)\n    {\n        _965 = p.y <= hi.y;\n    }\n    else\n    {\n        _965 = _957;\n    }\n    return _965 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1141 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1151 = _1141 + dot(_1141, _1141.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1151.x + _1151.y) * _1151.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1165 = floor(p);\n    float2 _1168 = frac(p);\n    float2 _1176 = (_1168 * _1168) * (3.0f.xx - (_1168 * 2.0f));\n    float2 param = _1165;\n    float2 param_1 = _1165 + float2(1.0f, 0.0f);\n    float _1187 = _1176.x;\n    float2 param_2 = _1165 + float2(0.0f, 1.0f);\n    float2 param_3 = _1165 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1187), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1187), _1176.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _974 = float((i % 3) - 1);\n    float2 d = float2(_974, float((i / 3) - 1));\n    bool _982 = _974 != 0.0f;\n    bool _988;\n    if (_982)\n    {\n        _988 = d.y != 0.0f;\n    }\n    else\n    {\n        _988 = _982;\n    }\n    if (_988 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _1051;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _1017 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _1017;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1017) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1049 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1051 = min(m, _1049);\n            }\n            else\n            {\n                _1051 = max(m, _1049);\n            }\n            m = _1051;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1084 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1090 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1084) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1090 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1234 = int(fa_fx_v + 0.5f);\n    int t = _1234;\n    int param = _1234;\n    float4 _1238 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1243 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1248 = fa_fx_texel(param_2);\n    t += 3;\n    int _1255 = int(_1238.x + 0.5f);\n    float2 _1258 = _1248.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1262 = _1243.xy;\n    float2 lo = _1262;\n    float2 _1265 = _1243.zw;\n    float2 hi = _1265;\n    if (_1238.y > 0.5f)\n    {\n        float2 _1280 = floor(((uv - _1262) / _1265) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1280;\n        float2 _1287 = _1262 + (_1280 * _1265);\n        lo = _1287;\n        hi = _1287 + _1248.zw;\n    }\n    float2 _1302 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1307 = _1258 * 0.00999999977648258209228515625f;\n    float2 _1308 = lo - _1307;\n    float2 _1313 = hi + _1307;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1334 = (_1255 & 1) != 0;\n    if (_1334)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1348 = (_1255 & 2) != 0;\n    if (_1348)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1362 = (_1255 & 4) != 0;\n    if (_1362)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1372 = (_1255 & 8) != 0;\n    if (_1372)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1386 = (_1255 & 16) != 0;\n    if (_1386)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1401 = (_1255 & 32) != 0;\n    if (_1401)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1416 = (_1255 & 64) != 0;\n    if (_1416)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1435 = (_1255 & 128) != 0;\n    if (_1435)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1452 = uv.x >= _1308.x;\n    bool _1460;\n    if (_1452)\n    {\n        _1460 = uv.y >= _1308.y;\n    }\n    else\n    {\n        _1460 = _1452;\n    }\n    bool _1468;\n    if (_1460)\n    {\n        _1468 = uv.x <= _1313.x;\n    }\n    else\n    {\n        _1468 = _1460;\n    }\n    bool _1476;\n    if (_1468)\n    {\n        _1476 = uv.y <= _1313.y;\n    }\n    else\n    {\n        _1476 = _1468;\n    }\n    float _1479;\n    if (_1476)\n    {\n        _1479 = c.w;\n    }\n    else\n    {\n        _1479 = 0.0f;\n    }\n    float alpha = _1479;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1308;\n    float2 param_21 = _1313;\n    float _1496 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1255 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1258) / max(_1238.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1401)\n    {\n        float _1538 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1545 = smoothstep(_1538, _1538 + 0.0199999995529651641845703125f, n);\n        float _1549 = _1538 + dis_b.x;\n        alpha *= _1545;\n        float3 param_23 = dis_a.xyz;\n        float3 _1569 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1569, (((1.0f - smoothstep(_1549, _1549 + 0.0199999995529651641845703125f, n)) * _1545) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1416)\n    {\n        float _1608 = ((dot(_1302 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1619 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1625 = smoothstep(_1619, _1619 + 0.0199999995529651641845703125f, _1608);\n        float _1629 = _1619 + burn_c.x;\n        alpha *= _1625;\n        float3 _1669 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1673 = scene_rgb(param_24);\n        float3 _1676 = lerp(_1669, _1673, ((((1.0f - smoothstep(_1629, _1629 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1608)) * _1625) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1676;\n        float3 param_25 = burn_a.xyz;\n        float3 _1681 = scene_rgb(param_25);\n        rgb = lerp(_1676, _1681, (((1.0f - smoothstep(_1629, _1629 + 0.0199999995529651641845703125f, _1608)) * _1625) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1348)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1308;\n        float2 param_28 = _1313;\n        float2 param_29 = _1258;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1714 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1714, ((_1496 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1362)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1733 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1733, flash_a.w.xxx);\n    }\n    if (_1372)\n    {\n        float _1766 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1772 = 0.5f * _1766;\n        float3 param_34 = shine_a.xyz;\n        float3 _1790 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1790, ((1.0f - smoothstep(0.0f, _1772, abs(((dot(_1302 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1766, 1.0f + _1772, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1801 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1435)\n    {\n        float2 _1819 = uv - (shad_b.xy * _1258);\n        float2 param_35 = _1819;\n        float2 param_36 = _1308;\n        float2 param_37 = _1313;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1819 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1258);\n            float2 param_41 = _1308;\n            float2 param_42 = _1313;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1869 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1801;\n        float3 param_43 = shad_a.xyz;\n        float3 _1873 = scene_rgb(param_43);\n        acc = float4(_1873 * _1869, _1869);\n    }\n    if (_1386)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1308;\n        float2 param_46 = _1313;\n        float2 param_47 = _1258;\n        float param_48 = glow_b.x;\n        float _1904 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1801;\n        float3 param_49 = glow_a.xyz;\n        float3 _1908 = scene_rgb(param_49);\n        acc = float4(_1908 * _1904, _1904) + (acc * (1.0f - _1904));\n    }\n    if (_1334)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1308;\n        float2 param_52 = _1313;\n        float2 param_53 = _1258;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1948 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1496)) * outl_a.w) * _1801;\n        float3 param_56 = outl_a.xyz;\n        float3 _1952 = scene_rgb(param_56);\n        acc = float4(_1952 * _1948, _1948) + (acc * (1.0f - _1948));\n    }\n    float4 _1973 = acc;\n    float4 _1977 = float4(rgb * alpha, alpha) + (_1973 * (1.0f - alpha));\n    acc = _1977;\n    float3 _1982;\n    if (_1977.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1982 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1982 = rgb;\n    }\n    return float4(_1982, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2905 = params.x > 31.5f;\n    if (_2905)\n    {\n        mode -= 32.0f;\n    }\n    float _2913 = mode;\n    bool _2915 = _2913 > 15.5f;\n    if (_2915)\n    {\n        mode -= 16.0f;\n    }\n    float _2923 = mode;\n    bool _2925 = _2923 > 7.5f;\n    if (_2925)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2915)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2915)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2987 = tex_color(param_5);\n                float4 _2989 = _2987 * color;\n                float4 param_6 = _2989;\n                float param_7 = mode;\n                float _2996 = _2989.w;\n                frag_color = float4(lit_color(param_6, param_7), _2996);\n                if (_733_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2996;\n                    float param_9 = mode;\n                    float4 _3012 = frag_color;\n                    float3 _3014 = _3012.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _3014.x;\n                    frag_color.y = _3014.y;\n                    frag_color.z = _3014.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _3044 = length(uv);\n                    float _3047 = fwidth(_3044);\n                    float _3048 = max(_3047, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _3044) / _3048) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _3044) / _3048) + 0.5f, 0.0f, 1.0f) * clamp(((_3044 - params.y) / _3048) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3088 = clamp(1.0f - _3044, 0.0f, 1.0f);\n                            cov = (_3088 * _3088) * (3.0f - (2.0f * _3088));\n                        }\n                    }\n                    float3 _3097;\n                    if (_2915)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3097 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3097 = color.xyz;\n                    }\n                    frag_color = float4(_3097, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_733_fx_emit.w > 0.5f)\n    {\n        float3 e = _733_fx_emit.xyz;\n        if (_733_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _733_fx_emit_uv.xy) + _733_fx_emit_uv.zw).xyz;\n            float param_13 = _733_fx_emit.w - 2.0f;\n            float3 _3151 = fa_tex_fix(param_12, param_13);\n            e *= _3151;\n        }\n        float4 _3155 = frag_color;\n        float3 _3157 = _3155.xyz + e;\n        frag_color.x = _3157.x;\n        frag_color.y = _3157.y;\n        frag_color.z = _3157.z;\n    }\n    float param_14 = mode;\n    float4 _3487 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3489 = { _3487 };\n    QuadSurface param_16 = _3489;\n    fragment(param_15, param_16);\n    _3487 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2905)\n    {\n        float4 _3190 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3195 = scene_rgb(param_18);\n        float3 _3199 = lerp(_3190.xyz, _3195, color2.w.xxx);\n        frag_color.x = _3199.x;\n        frag_color.y = _3199.y;\n        frag_color.z = _3199.z;\n    }\n    if (_2925)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3222 = _733_fog_col.w > 0.0f;\n    bool _3229;\n    if (!_3222)\n    {\n        _3229 = _733_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        float3 _3242 = float3(world_xy, world_z) - _733_fog_eye.xyz;\n        float _3248 = dot(_3242, _733_fog_c.xyz);\n        bool _3252 = _733_fog_c.w > 0.5f;\n        float _3253;\n        if (_3252)\n        {\n            _3253 = _3248;\n        }\n        else\n        {\n            _3253 = length(_3242);\n        }\n        float _3265 = _3253 - _733_fog_b.x;\n        if (_3265 > 0.0f)\n        {\n            float _3274 = _733_fog_col.w * _3265;\n            float tau = _3274 * _3274;\n            if (_733_fog_b.y > 0.0f)\n            {\n                float _3290;\n                if (_3252)\n                {\n                    _3290 = world_xy.y - (_733_fog_c.y * _3248);\n                }\n                else\n                {\n                    _3290 = _733_fog_eye.y;\n                }\n                float _3311 = lerp(_3290, world_xy.y, clamp(_733_fog_b.x / _3253, 0.0f, 1.0f));\n                float _3315 = world_xy.y - _3311;\n                float _3320 = _3311 - _733_fog_b.z;\n                float _3325 = world_xy.y - _733_fog_b.z;\n                bool _3328 = _3320 <= 0.0f;\n                bool _3329 = !_3328;\n                bool _3335;\n                if (_3329)\n                {\n                    _3335 = _733_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3335 = _3328;\n                }\n                float _3336;\n                if (_3335)\n                {\n                    _3336 = _733_fog_b.y;\n                }\n                else\n                {\n                    _3336 = _733_fog_b.y * exp(-min(_733_fog_b.w * _3320, 80.0f));\n                }\n                bool _3363;\n                if (_3329)\n                {\n                    _3363 = _733_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3363 = _3328;\n                }\n                float _3364;\n                if (_3363)\n                {\n                    _3364 = _733_fog_b.y * _3320;\n                }\n                else\n                {\n                    _3364 = (_733_fog_b.y * (1.0f - exp(-min(_733_fog_b.w * _3320, 80.0f)))) / _733_fog_b.w;\n                }\n                bool _3389 = _3325 <= 0.0f;\n                bool _3396;\n                if (!_3389)\n                {\n                    _3396 = _733_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3396 = _3389;\n                }\n                float _3397;\n                if (_3396)\n                {\n                    _3397 = _733_fog_b.y * _3325;\n                }\n                else\n                {\n                    _3397 = (_733_fog_b.y * (1.0f - exp(-min(_733_fog_b.w * _3325, 80.0f)))) / _733_fog_b.w;\n                }\n                float _3424;\n                if (abs(_3315) < 0.001000000047497451305389404296875f)\n                {\n                    _3424 = _3336;\n                }\n                else\n                {\n                    _3424 = (_3397 - _3364) / _3315;\n                }\n                tau += (_3265 * max(_3424, 0.0f));\n            }\n            float4 _3447 = frag_color;\n            float3 _3455 = lerp(_3447.xyz, _733_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3455.x;\n            frag_color.y = _3455.y;\n            frag_color.z = _3455.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_851",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _130_lit : packoffset(c0);\n    float4 _130_ambient : packoffset(c1);\n    float4 _130_normal_uv : packoffset(c2);\n    float4 _130_flat_ambient : packoffset(c3);\n    float4 _130_light_map : packoffset(c4);\n    float4 _130_light_pos[16] : packoffset(c5);\n    float4 _130_light_color[16] : packoffset(c21);\n    float4 _130_light_shadow_v[16] : packoffset(c37);\n    float4 _130_fog_col : packoffset(c53);\n    float4 _130_fog_b : packoffset(c54);\n    float4 _130_fog_c : packoffset(c55);\n    float4 _130_fog_eye : packoffset(c56);\n    float4 _130_fa_time : packoffset(c57);\n    float4 _130_fa_target : packoffset(c58);\n    float4 _130_fx_emit : packoffset(c59);\n    float4 _130_fx_emit_uv : packoffset(c60);\n    float4 _130_fx_rim : packoffset(c61);\n    float4 _130_fx_rim_uv : packoffset(c62);\n    float4 _130_light_cookie[16] : packoffset(c63);\n    float4 _130_light_cookie_xf[16] : packoffset(c79);\n    float4 _130_fa_scene : packoffset(c95);\n    float4 _130_fa_world_uv[3] : packoffset(c96);\n    float4 _130_gi_xf : packoffset(c99);\n    float4 _130_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _263_reflection : packoffset(c0);\n    float _263_fa_pad0 : packoffset(c0.y);\n    float _263_fa_pad1 : packoffset(c0.z);\n    float _263_fa_pad2 : packoffset(c0.w);\n    float _263_refraction : packoffset(c1);\n    float _263_fa_pad3 : packoffset(c1.y);\n    float _263_fa_pad4 : packoffset(c1.z);\n    float _263_fa_pad5 : packoffset(c1.w);\n    float2 _263_size : packoffset(c2);\n    float _263_fa_pad6 : packoffset(c2.z);\n    float _263_fa_pad7 : packoffset(c2.w);\n    float _263_strength : packoffset(c3);\n    float _263_fa_pad8 : packoffset(c3.y);\n    float _263_fa_pad9 : packoffset(c3.z);\n    float _263_fa_pad10 : packoffset(c3.w);\n    float4 _263_tint : packoffset(c4);\n    float _263_waveAmplitude : packoffset(c5);\n    float _263_fa_pad11 : packoffset(c5.y);\n    float _263_fa_pad12 : packoffset(c5.z);\n    float _263_fa_pad13 : packoffset(c5.w);\n    float _263_waveLength : packoffset(c6);\n    float _263_fa_pad14 : packoffset(c6.y);\n    float _263_fa_pad15 : packoffset(c6.z);\n    float _263_fa_pad16 : packoffset(c6.w);\n    float _263_waveSpeed : packoffset(c7);\n    float _263_fa_pad17 : packoffset(c7.y);\n    float _263_fa_pad18 : packoffset(c7.z);\n    float _263_fa_pad19 : packoffset(c7.w);\n};\n\nTexture2D<float4> fa_scene_tex : register(t1);\nSamplerState light_smp : register(s1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _191 = gl_FragCoord.xy * _130_fa_target.xy;\n    float _195 = _191.y;\n    return float2(_191.x, lerp(_195, 1.0f - _195, _130_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5f;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0f;\n    }\n    QuadInput _415 = { uv, color, world_xy, fa_screen_uv(), _130_fa_time.x, base_mode, 0.0f.xxxx, _247 };\n    return _415;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_130_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _152 = (uv_1 * _130_fa_scene.xy) + _130_fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = lerp(_155, 1.0f - _155, _130_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_152, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + (float2(_263_refraction + _263_strength, 0.0f) * _130_fa_target.xy);\n    s.color = float4(lerp(fa_scene_color(param).xyz, _263_tint.xyz, _263_tint.w.xxx), 1.0f);\n}\n\nvoid frag_main()\n{\n    float4 _330 = tex.Sample(smp, uv);\n    float3 param = _330.xyz;\n    float param_1 = xform.y;\n    float3 _341 = fa_tex_fix(param, param_1);\n    frag_color = float4(_341, _330.w) * color;\n    float param_2 = 0.0f;\n    float4 _395 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _397 = { _395 };\n    QuadSurface param_4 = _397;\n    fragment(param_3, param_4);\n    _395 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_263",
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
