{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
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
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _107_view_proj : packoffset(c0);\n    float4 _107_cspace : packoffset(c4);\n    float4 _107_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n    float4 fa_inst_d0 : TEXCOORD7;\n    float4 fa_inst_d1 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += shift;\n}\n\nvoid vert_main()\n{\n    float4 param = fa_inst_d0;\n    float4 param_1 = fa_inst_d1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n    float3 _211 = position;\n    float2 _212 = texcoord0;\n    float4 _213 = color0;\n    if (_107_cspace.x > 0.5f)\n    {\n        float3 param_3 = color0.xyz;\n        float3 _119 = fa_srgb_to_linear(param_3);\n        float4 _225 = _213;\n        _225.x = _119.x;\n        _225.y = _119.y;\n        _225.z = _119.z;\n        _213 = _225;\n    }\n    QuadVertex _220 = { _211, _212, _213 };\n    QuadVertex param_4 = _220;\n    vertex(param_4);\n    _211 = param_4.world_pos;\n    _212 = param_4.uv;\n    _213 = param_4.color;\n    gl_Position = mul(float4(param_4.world_pos, 1.0f), _107_view_proj);\n    uv = param_4.uv;\n    color = param_4.color;\n    xform = _107_cspace.xyz;\n    params = params0;\n    world_xy = param_4.world_pos.xy;\n    world_z = param_4.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _186 = mod(params0.x, 8.0f);\n    bool _189 = _186 < 0.5f;\n    bool _200;\n    if (!_189)\n    {\n        _200 = (_186 > 4.5f) && (_186 < 6.5f);\n    }\n    else\n    {\n        _200 = _189;\n    }\n    float _201;\n    if (_200)\n    {\n        _201 = shape_half0.y;\n    }\n    else\n    {\n        _201 = 0.0f;\n    }\n    fa_fx_v = _201;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _749_lit : packoffset(c0);\n    float4 _749_ambient : packoffset(c1);\n    float4 _749_normal_uv : packoffset(c2);\n    float4 _749_flat_ambient : packoffset(c3);\n    float4 _749_light_map : packoffset(c4);\n    float4 _749_light_pos[16] : packoffset(c5);\n    float4 _749_light_color[16] : packoffset(c21);\n    float4 _749_light_shadow_v[16] : packoffset(c37);\n    float4 _749_fog_col : packoffset(c53);\n    float4 _749_fog_b : packoffset(c54);\n    float4 _749_fog_c : packoffset(c55);\n    float4 _749_fog_eye : packoffset(c56);\n    float4 _749_fa_time : packoffset(c57);\n    float4 _749_fa_target : packoffset(c58);\n    float4 _749_fx_emit : packoffset(c59);\n    float4 _749_fx_emit_uv : packoffset(c60);\n    float4 _749_fx_rim : packoffset(c61);\n    float4 _749_fx_rim_uv : packoffset(c62);\n    float4 _749_light_cookie[16] : packoffset(c63);\n    float4 _749_light_cookie_xf[16] : packoffset(c79);\n    float4 _749_fa_scene : packoffset(c95);\n    float4 _749_fa_world_uv[3] : packoffset(c96);\n    float4 _749_gi_xf : packoffset(c99);\n    float4 _749_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _834_boost : packoffset(c0);\n    float _834_fa_pad0 : packoffset(c0.y);\n    float _834_fa_pad1 : packoffset(c0.z);\n    float _834_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _681 = fa_linear_to_srgb(param);\n        c = _681;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _689 = fa_srgb_to_linear(param_1);\n            c = _689;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _700 = tex.Sample(smp, p);\n    float3 param = _700.xyz;\n    float param_1 = xform.y;\n    float3 _710 = fa_tex_fix(param, param_1);\n    return float4(_710, _700.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1994 = (world_xy * _749_gi_xf.xy) + _749_gi_xf.zw;\n    float4 _2001 = fx_gi_tex.SampleLevel(light_smp, _1994, 0.0f);\n    float _2004 = _1994.x;\n    bool _2005 = _2004 >= 0.0f;\n    bool _2011;\n    if (_2005)\n    {\n        _2011 = _1994.y >= 0.0f;\n    }\n    else\n    {\n        _2011 = _2005;\n    }\n    bool _2017;\n    if (_2011)\n    {\n        _2017 = _2004 <= 1.0f;\n    }\n    else\n    {\n        _2017 = _2011;\n    }\n    bool _2023;\n    if (_2017)\n    {\n        _2023 = _1994.y <= 1.0f;\n    }\n    else\n    {\n        _2023 = _2017;\n    }\n    bool _2030;\n    if (_2023)\n    {\n        _2030 = _2001.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2030 = _2023;\n    }\n    float3 _2031;\n    if (_2030)\n    {\n        _2031 = (_2001.xyz / _2001.w.xxx) * _749_gi_p.x;\n    }\n    else\n    {\n        _2031 = 0.0f.xxx;\n    }\n    return _2031;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _191 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_191.x * 255.0f) + 0.5f) * 256.0f) + floor((_191.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _293 = floor(tt);\n    float _303 = _293 - (1024.0f * floor(_293 * 0.0009765625f));\n    float _306 = _303 + 1.0f;\n    float i1 = _306;\n    if (_306 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _303;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _293);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _343 = length(d);\n    float result = 1.0f;\n    if (_343 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _354 = atan2(d.y, d.x);\n        float a = _354;\n        float _357;\n        if (_354 < 0.0f)\n        {\n            _357 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _357 = a;\n        }\n        a = _357;\n        float _367 = _357 * 162.9746551513671875f;\n        float _376 = min((size * 10.0f) / _343, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _402 = floor(_367 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _376));\n            float param = v;\n            float param_1 = _402 - (1024.0f * floor(_402 * 0.0009765625f));\n            float _416 = shadow_texel(param, param_1) * radius;\n            if (_416 < _343)\n            {\n                sum += _416;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _448 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _343)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _466 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _472 = 1.0f - (0.800000011920928955078125f * abs(_466));\n                float param_2 = v;\n                float param_3 = _367 + (_466 * _448);\n                float param_4 = _343;\n                float param_5 = radius;\n                acc += (_472 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _472;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _215 = length(d);\n    if (_215 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _228 = atan2(d.y, d.x);\n    float a = _228;\n    float _231;\n    if (_228 < 0.0f)\n    {\n        _231 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _231 = a;\n    }\n    a = _231;\n    float _243 = _231 * 162.9746551513671875f;\n    float _248 = min(floor(_243), 1023.0f);\n    float _255 = _248 + 1.0f;\n    float i1 = _255;\n    if (_255 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _248;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _215) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _215) + 0.5f, 0.0f, 1.0f), _243 - _248);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _553 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _557 = _553.x + 0.5f;\n    float2 c = float2(_557, 0.5f - _553.y);\n    bool _565 = _557 >= 0.0f;\n    bool _571;\n    if (_565)\n    {\n        _571 = c.x <= 1.0f;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y >= 0.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y <= 1.0f;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    float2 _585 = c;\n    float2 _590 = clamp(_585, 0.001953125f.xx, 0.998046875f.xx);\n    c = _590;\n    return float3(cell.x + (_590.x * cell.w), cell.y + (_590.y * cell.z), float(_583));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_749_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _749_light_cookie[i];\n    float4 param_1 = _749_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1968 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1968.xy, 0.0f);\n    return cookie_value(param_3) * _1968.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2053 = _749_lit.y > 0.5f;\n    if (_2053)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _749_normal_uv.xy) + _749_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2077 = fa_tex_fix(param, param_1);\n        float3 _2080 = (_2077 * 2.0f) - 1.0f.xxx;\n        float _2087 = cos(params.y);\n        float _2089 = sin(params.y);\n        n = normalize(float3((float2(_2087, _2089) * _2080.x) + ((float2(-_2089, _2087) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2080.y), max(_2080.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2122 = !_2053;\n    bool _2128;\n    if (_2122)\n    {\n        _2128 = _749_lit.z > 0.5f;\n    }\n    else\n    {\n        _2128 = _2122;\n    }\n    float3 _2131;\n    if (_2128)\n    {\n        _2131 = _749_flat_ambient.xyz;\n    }\n    else\n    {\n        _2131 = _749_ambient.xyz;\n    }\n    float3 total = _2131;\n    if (_749_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2156;\n    if (_2128)\n    {\n        _2156 = _749_lit.z < 1.5f;\n    }\n    else\n    {\n        _2156 = _2128;\n    }\n    if (_2156)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _749_light_map.xy, 0.0f).xyz * _749_light_map.z);\n    }\n    float3 l;\n    float _2282;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2193;\n        if (!_2128)\n        {\n            _2193 = float(i) >= _749_lit.x;\n        }\n        else\n        {\n            _2193 = _2128;\n        }\n        if (_2193)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_749_light_pos[i].w < 0.0f)\n        {\n            l = _749_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2219 = _749_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2219) / max(_749_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _749_light_color[i].w);\n            float3 _2238 = float3(_2219, _749_light_pos[i].z);\n            l = _2238 / max(length(_2238), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_749_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _749_light_shadow_v[i].x;\n                float param_3 = _749_light_shadow_v[i].y;\n                float2 param_4 = -_2219;\n                float param_5 = _749_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2219;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2053)\n        {\n            _2282 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2282 = 1.0f;\n        }\n        total += (_749_light_color[i].xyz * (att * _2282));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _726 = fa_srgb_to_linear(param);\n        c = _726;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2532 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2536 = uv * _2532;\n    float _2542 = _2532.x;\n    float _2544 = _2532.y;\n    float _2546 = clamp(shape_rs.x, 0.0f, min(_2542, _2544));\n    float2 _2557 = (abs(_2536) - _2532) + _2546.xx;\n    float d = (length(max(_2557, 0.0f.xx)) + min(max(_2557.x, _2557.y), 0.0f)) - _2546;\n    float ax = params.y;\n    bool _2578 = params.y > 15.0f;\n    if (_2578)\n    {\n        ax -= 20.0f;\n    }\n    float _2589;\n    if (ax <= (-1.5f))\n    {\n        _2589 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2589 = 0.0f;\n    }\n    if (_2589 > 0.0f)\n    {\n        float _2603 = _2589 * 0.5f;\n        d = abs(d + _2603) - _2603;\n    }\n    float _2611 = fwidth(d);\n    float _2612 = max(_2611, 9.9999997473787516355514526367188e-05f);\n    float _2622 = clamp(0.5f - (d / max(shape_rs.y, _2612)), 0.0f, 1.0f);\n    float _2627;\n    if (shape_rs.y > _2612)\n    {\n        _2627 = (_2622 * _2622) * (3.0f - (2.0f * _2622));\n    }\n    else\n    {\n        _2627 = _2622;\n    }\n    float4 c = color;\n    bool _2647 = (_2589 <= 0.0f) && (ax > (-0.5f));\n    if (_2647)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2662 = cos(ax);\n            float _2664 = sin(ax);\n            g = ((dot(_2536, float2(_2662, _2664)) / max((abs(_2662) * _2542) + (abs(_2664) * _2544), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2578)\n        {\n            float4 _2707 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2707;\n            float3 param = _2707.xyz;\n            float param_1 = xform.y;\n            float3 _2714 = fa_tex_fix(param, param_1);\n            float4 _3556 = c;\n            _3556.x = _2714.x;\n            _3556.y = _2714.y;\n            _3556.z = _2714.z;\n            c = _3556;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2726 = scene_rgb(param_2);\n            float4 _2751 = lerp(float4(color.xyz * color.w, color.w), float4(_2726 * color2.w, color2.w), g.xxxx);\n            float _2753 = _2751.w;\n            float3 _2755;\n            if (_2753 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2755 = _2751.xyz / _2753.xxx;\n            }\n            else\n            {\n                _2755 = color.xyz;\n            }\n            c = float4(_2755, _2753);\n        }\n    }\n    float4 _3565 = c;\n    _3565.w = _3565.w * _2627;\n    c = _3565;\n    if (_2647 || (shape_rs.y > 0.0f))\n    {\n        float _2796 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2805 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2805 + (_2796 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2811 = fa_srgb_to_linear(param_4);\n            float4 _3568 = c;\n            _3568.x = _2811.x;\n            _3568.y = _2811.y;\n            _3568.z = _2811.z;\n            c = _3568;\n        }\n        else\n        {\n            float4 _2821 = c;\n            float3 _2824 = _2821.xyz + (_2796 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3575 = _2821;\n            _3575.x = _2824.x;\n            _3575.y = _2824.y;\n            _3575.z = _2824.z;\n            c = _3575;\n        }\n        float4 _3580 = c;\n        _3580.w = clamp(_3580.w + ((_2796 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3580.w)), 0.0f, 1.0f);\n        c = _3580;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2319 = float2(_749_fx_rim_uv.x, 0.0f);\n    float4 _2321 = tex.Sample(smp, uv - _2319);\n    float _2322 = _2321.w;\n    float4 _2332 = tex.Sample(smp, uv + _2319);\n    float _2333 = _2332.w;\n    float2 _2341 = float2(0.0f, _749_fx_rim_uv.y);\n    float4 _2343 = tex.Sample(smp, uv - _2341);\n    float _2344 = _2343.w;\n    float4 _2354 = tex.Sample(smp, uv + _2341);\n    float _2355 = _2354.w;\n    float _2370 = _2322 - _2333;\n    float _2373 = _2355 - _2344;\n    float _2383 = cos(params.y);\n    float _2385 = sin(params.y);\n    float2 _2411 = ((float2(_2383, _2385) * _2370) + ((float2(-_2385, _2383) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2373)) / max(length(float2(_2370, _2373)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _749_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_749_light_pos[i].w < 0.0f)\n        {\n            to_l = _749_light_pos[i].xy / max(length(_749_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2457 = _749_light_pos[i].xy - world_xy;\n            float _2460 = length(_2457);\n            att = pow(clamp(1.0f - (_2460 / max(_749_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _749_light_color[i].w);\n            to_l = _2457 / max(_2460, 9.9999997473787516355514526367188e-05f).xx;\n            if (_749_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _749_light_shadow_v[i].x;\n                float param_1 = _749_light_shadow_v[i].y;\n                float2 param_2 = -_2457;\n                float param_3 = _749_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2457;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_749_light_color[i].xyz * (att * max(dot(_2411, to_l), 0.0f)));\n    }\n    return (sum * _749_fx_rim.xyz) * (a0 * (1.0f - min(min(_2322, _2333), min(_2344, _2355))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _755 = gl_FragCoord.xy * _749_fa_target.xy;\n    float _759 = _755.y;\n    return float2(_755.x, lerp(_759, 1.0f - _759, _749_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _797 = base_mode < 0.5f;\n    bool _808;\n    if (!_797)\n    {\n        _808 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _808 = _797;\n    }\n    float _809;\n    if (_808)\n    {\n        _809 = shape_half.x;\n    }\n    else\n    {\n        _809 = 0.0f;\n    }\n    QuadInput _3456 = { uv, color, world_xy, fa_screen_uv(), _749_fa_time.x, base_mode, 0.0f.xxxx, _809 };\n    return _3456;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _732 = scene_rgb(param);\n    return _732;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _837 = fa_scene_rgb(param) * _834_boost;\n    s.color.x = _837.x;\n    s.color.y = _837.y;\n    s.color.z = _837.z;\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _883 = p.x >= lo.x;\n    bool _891;\n    if (_883)\n    {\n        _891 = p.y >= lo.y;\n    }\n    else\n    {\n        _891 = _883;\n    }\n    bool _899;\n    if (_891)\n    {\n        _899 = p.x <= hi.x;\n    }\n    else\n    {\n        _899 = _891;\n    }\n    bool _907;\n    if (_899)\n    {\n        _907 = p.y <= hi.y;\n    }\n    else\n    {\n        _907 = _899;\n    }\n    return _907 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1083 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1093 = _1083 + dot(_1083, _1083.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1093.x + _1093.y) * _1093.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1107 = floor(p);\n    float2 _1110 = frac(p);\n    float2 _1118 = (_1110 * _1110) * (3.0f.xx - (_1110 * 2.0f));\n    float2 param = _1107;\n    float2 param_1 = _1107 + float2(1.0f, 0.0f);\n    float _1129 = _1118.x;\n    float2 param_2 = _1107 + float2(0.0f, 1.0f);\n    float2 param_3 = _1107 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1129), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1129), _1118.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _916 = float((i % 3) - 1);\n    float2 d = float2(_916, float((i / 3) - 1));\n    bool _924 = _916 != 0.0f;\n    bool _930;\n    if (_924)\n    {\n        _930 = d.y != 0.0f;\n    }\n    else\n    {\n        _930 = _924;\n    }\n    if (_930 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _993;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _959 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _959;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _959) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _991 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _993 = min(m, _991);\n            }\n            else\n            {\n                _993 = max(m, _991);\n            }\n            m = _993;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1026 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1032 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1026) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1032 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1177 = int(fa_fx_v + 0.5f);\n    int t = _1177;\n    int param = _1177;\n    float4 _1181 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1186 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1191 = fa_fx_texel(param_2);\n    t += 3;\n    int _1198 = int(_1181.x + 0.5f);\n    float2 _1201 = _1191.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1206 = _1186.xy;\n    float2 lo = _1206;\n    float2 _1209 = _1186.zw;\n    float2 hi = _1209;\n    if (_1181.y > 0.5f)\n    {\n        float2 _1224 = floor(((uv - _1206) / _1209) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1224;\n        float2 _1231 = _1206 + (_1224 * _1209);\n        lo = _1231;\n        hi = _1231 + _1191.zw;\n    }\n    float2 _1246 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1251 = _1201 * 0.00999999977648258209228515625f;\n    float2 _1252 = lo - _1251;\n    float2 _1257 = hi + _1251;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1278 = (_1198 & 1) != 0;\n    if (_1278)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1292 = (_1198 & 2) != 0;\n    if (_1292)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1306 = (_1198 & 4) != 0;\n    if (_1306)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1317 = (_1198 & 8) != 0;\n    if (_1317)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1331 = (_1198 & 16) != 0;\n    if (_1331)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1346 = (_1198 & 32) != 0;\n    if (_1346)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1361 = (_1198 & 64) != 0;\n    if (_1361)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1380 = (_1198 & 128) != 0;\n    if (_1380)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1397 = uv.x >= _1252.x;\n    bool _1405;\n    if (_1397)\n    {\n        _1405 = uv.y >= _1252.y;\n    }\n    else\n    {\n        _1405 = _1397;\n    }\n    bool _1413;\n    if (_1405)\n    {\n        _1413 = uv.x <= _1257.x;\n    }\n    else\n    {\n        _1413 = _1405;\n    }\n    bool _1421;\n    if (_1413)\n    {\n        _1421 = uv.y <= _1257.y;\n    }\n    else\n    {\n        _1421 = _1413;\n    }\n    float _1424;\n    if (_1421)\n    {\n        _1424 = c.w;\n    }\n    else\n    {\n        _1424 = 0.0f;\n    }\n    float alpha = _1424;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1252;\n    float2 param_21 = _1257;\n    float _1441 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1198 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1201) / max(_1181.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1346)\n    {\n        float _1483 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1490 = smoothstep(_1483, _1483 + 0.0199999995529651641845703125f, n);\n        float _1494 = _1483 + dis_b.x;\n        alpha *= _1490;\n        float3 param_23 = dis_a.xyz;\n        float3 _1514 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1514, (((1.0f - smoothstep(_1494, _1494 + 0.0199999995529651641845703125f, n)) * _1490) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1361)\n    {\n        float _1553 = ((dot(_1246 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1564 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1570 = smoothstep(_1564, _1564 + 0.0199999995529651641845703125f, _1553);\n        float _1574 = _1564 + burn_c.x;\n        alpha *= _1570;\n        float3 _1614 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1618 = scene_rgb(param_24);\n        float3 _1621 = lerp(_1614, _1618, ((((1.0f - smoothstep(_1574, _1574 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1553)) * _1570) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1621;\n        float3 param_25 = burn_a.xyz;\n        float3 _1626 = scene_rgb(param_25);\n        rgb = lerp(_1621, _1626, (((1.0f - smoothstep(_1574, _1574 + 0.0199999995529651641845703125f, _1553)) * _1570) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1292)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1252;\n        float2 param_28 = _1257;\n        float2 param_29 = _1201;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1659 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1659, ((_1441 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1306)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1678 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1678, flash_a.w.xxx);\n    }\n    if (_1317)\n    {\n        float _1711 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1717 = 0.5f * _1711;\n        float3 param_34 = shine_a.xyz;\n        float3 _1735 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1735, ((1.0f - smoothstep(0.0f, _1717, abs(((dot(_1246 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1711, 1.0f + _1717, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1746 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1380)\n    {\n        float2 _1764 = uv - (shad_b.xy * _1201);\n        float2 param_35 = _1764;\n        float2 param_36 = _1252;\n        float2 param_37 = _1257;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1764 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1201);\n            float2 param_41 = _1252;\n            float2 param_42 = _1257;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1814 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1746;\n        float3 param_43 = shad_a.xyz;\n        float3 _1818 = scene_rgb(param_43);\n        acc = float4(_1818 * _1814, _1814);\n    }\n    if (_1331)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1252;\n        float2 param_46 = _1257;\n        float2 param_47 = _1201;\n        float param_48 = glow_b.x;\n        float _1849 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1746;\n        float3 param_49 = glow_a.xyz;\n        float3 _1853 = scene_rgb(param_49);\n        acc = float4(_1853 * _1849, _1849) + (acc * (1.0f - _1849));\n    }\n    if (_1278)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1252;\n        float2 param_52 = _1257;\n        float2 param_53 = _1201;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1893 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1441)) * outl_a.w) * _1746;\n        float3 param_56 = outl_a.xyz;\n        float3 _1897 = scene_rgb(param_56);\n        acc = float4(_1897 * _1893, _1893) + (acc * (1.0f - _1893));\n    }\n    float4 _1918 = acc;\n    float4 _1922 = float4(rgb * alpha, alpha) + (_1918 * (1.0f - alpha));\n    acc = _1922;\n    float3 _1927;\n    if (_1922.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1927 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1927 = rgb;\n    }\n    return float4(_1927, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2851 = params.x > 31.5f;\n    if (_2851)\n    {\n        mode -= 32.0f;\n    }\n    float _2859 = mode;\n    bool _2861 = _2859 > 15.5f;\n    if (_2861)\n    {\n        mode -= 16.0f;\n    }\n    float _2869 = mode;\n    bool _2871 = _2869 > 7.5f;\n    if (_2871)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2861)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2861)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2933 = tex_color(param_5);\n                float4 _2935 = _2933 * color;\n                float4 param_6 = _2935;\n                float param_7 = mode;\n                float _2942 = _2935.w;\n                frag_color = float4(lit_color(param_6, param_7), _2942);\n                if (_749_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2942;\n                    float param_9 = mode;\n                    float4 _2958 = frag_color;\n                    float3 _2960 = _2958.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2960.x;\n                    frag_color.y = _2960.y;\n                    frag_color.z = _2960.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2990 = length(uv);\n                    float _2993 = fwidth(_2990);\n                    float _2994 = max(_2993, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2990) / _2994) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2990) / _2994) + 0.5f, 0.0f, 1.0f) * clamp(((_2990 - params.y) / _2994) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3034 = clamp(1.0f - _2990, 0.0f, 1.0f);\n                            cov = (_3034 * _3034) * (3.0f - (2.0f * _3034));\n                        }\n                    }\n                    float3 _3043;\n                    if (_2861)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3043 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3043 = color.xyz;\n                    }\n                    frag_color = float4(_3043, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_749_fx_emit.w > 0.5f)\n    {\n        float3 e = _749_fx_emit.xyz;\n        if (_749_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _749_fx_emit_uv.xy) + _749_fx_emit_uv.zw).xyz;\n            float param_13 = _749_fx_emit.w - 2.0f;\n            float3 _3098 = fa_tex_fix(param_12, param_13);\n            e *= _3098;\n        }\n        float4 _3102 = frag_color;\n        float3 _3104 = _3102.xyz + e;\n        frag_color.x = _3104.x;\n        frag_color.y = _3104.y;\n        frag_color.z = _3104.z;\n    }\n    float param_14 = mode;\n    float4 _3436 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3438 = { _3436 };\n    QuadSurface param_16 = _3438;\n    fragment(param_15, param_16);\n    _3436 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2851)\n    {\n        float4 _3137 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3142 = scene_rgb(param_18);\n        float3 _3146 = lerp(_3137.xyz, _3142, color2.w.xxx);\n        frag_color.x = _3146.x;\n        frag_color.y = _3146.y;\n        frag_color.z = _3146.z;\n    }\n    if (_2871)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3169 = _749_fog_col.w > 0.0f;\n    bool _3176;\n    if (!_3169)\n    {\n        _3176 = _749_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        float3 _3190 = float3(world_xy, world_z) - _749_fog_eye.xyz;\n        float _3196 = dot(_3190, _749_fog_c.xyz);\n        bool _3200 = _749_fog_c.w > 0.5f;\n        float _3201;\n        if (_3200)\n        {\n            _3201 = _3196;\n        }\n        else\n        {\n            _3201 = length(_3190);\n        }\n        float _3213 = _3201 - _749_fog_b.x;\n        if (_3213 > 0.0f)\n        {\n            float _3222 = _749_fog_col.w * _3213;\n            float tau = _3222 * _3222;\n            if (_749_fog_b.y > 0.0f)\n            {\n                float _3238;\n                if (_3200)\n                {\n                    _3238 = world_xy.y - (_749_fog_c.y * _3196);\n                }\n                else\n                {\n                    _3238 = _749_fog_eye.y;\n                }\n                float _3259 = lerp(_3238, world_xy.y, clamp(_749_fog_b.x / _3201, 0.0f, 1.0f));\n                float _3263 = world_xy.y - _3259;\n                float _3268 = _3259 - _749_fog_b.z;\n                float _3273 = world_xy.y - _749_fog_b.z;\n                bool _3276 = _3268 <= 0.0f;\n                bool _3277 = !_3276;\n                bool _3283;\n                if (_3277)\n                {\n                    _3283 = _749_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3283 = _3276;\n                }\n                float _3284;\n                if (_3283)\n                {\n                    _3284 = _749_fog_b.y;\n                }\n                else\n                {\n                    _3284 = _749_fog_b.y * exp(-min(_749_fog_b.w * _3268, 80.0f));\n                }\n                bool _3311;\n                if (_3277)\n                {\n                    _3311 = _749_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3311 = _3276;\n                }\n                float _3312;\n                if (_3311)\n                {\n                    _3312 = _749_fog_b.y * _3268;\n                }\n                else\n                {\n                    _3312 = (_749_fog_b.y * (1.0f - exp(-min(_749_fog_b.w * _3268, 80.0f)))) / _749_fog_b.w;\n                }\n                bool _3337 = _3273 <= 0.0f;\n                bool _3344;\n                if (!_3337)\n                {\n                    _3344 = _749_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3344 = _3337;\n                }\n                float _3345;\n                if (_3344)\n                {\n                    _3345 = _749_fog_b.y * _3273;\n                }\n                else\n                {\n                    _3345 = (_749_fog_b.y * (1.0f - exp(-min(_749_fog_b.w * _3273, 80.0f)))) / _749_fog_b.w;\n                }\n                float _3372;\n                if (abs(_3263) < 0.001000000047497451305389404296875f)\n                {\n                    _3372 = _3284;\n                }\n                else\n                {\n                    _3372 = (_3345 - _3312) / _3263;\n                }\n                tau += (_3213 * max(_3372, 0.0f));\n            }\n            float4 _3395 = frag_color;\n            float3 _3403 = lerp(_3395.xyz, _749_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3403.x;\n            frag_color.y = _3403.y;\n            frag_color.z = _3403.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_749",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_834",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _164_lit : packoffset(c0);\n    float4 _164_ambient : packoffset(c1);\n    float4 _164_normal_uv : packoffset(c2);\n    float4 _164_flat_ambient : packoffset(c3);\n    float4 _164_light_map : packoffset(c4);\n    float4 _164_light_pos[16] : packoffset(c5);\n    float4 _164_light_color[16] : packoffset(c21);\n    float4 _164_light_shadow_v[16] : packoffset(c37);\n    float4 _164_fog_col : packoffset(c53);\n    float4 _164_fog_b : packoffset(c54);\n    float4 _164_fog_c : packoffset(c55);\n    float4 _164_fog_eye : packoffset(c56);\n    float4 _164_fa_time : packoffset(c57);\n    float4 _164_fa_target : packoffset(c58);\n    float4 _164_fx_emit : packoffset(c59);\n    float4 _164_fx_emit_uv : packoffset(c60);\n    float4 _164_fx_rim : packoffset(c61);\n    float4 _164_fx_rim_uv : packoffset(c62);\n    float4 _164_light_cookie[16] : packoffset(c63);\n    float4 _164_light_cookie_xf[16] : packoffset(c79);\n    float4 _164_fa_scene : packoffset(c95);\n    float4 _164_fa_world_uv[3] : packoffset(c96);\n    float4 _164_gi_xf : packoffset(c99);\n    float4 _164_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _256_boost : packoffset(c0);\n    float _256_fa_pad0 : packoffset(c0.y);\n    float _256_fa_pad1 : packoffset(c0.z);\n    float _256_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _171 = gl_FragCoord.xy * _164_fa_target.xy;\n    float _176 = _171.y;\n    return float2(_171.x, lerp(_176, 1.0f - _176, _164_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _219 = base_mode < 0.5f;\n    bool _230;\n    if (!_219)\n    {\n        _230 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _230 = _219;\n    }\n    float _231;\n    if (_230)\n    {\n        _231 = shape_half.x;\n    }\n    else\n    {\n        _231 = 0.0f;\n    }\n    QuadInput _371 = { uv, color, world_xy, fa_screen_uv(), _164_fa_time.x, base_mode, 0.0f.xxxx, _231 };\n    return _371;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _259 = fa_scene_rgb(param) * _256_boost;\n    s.color.x = _259.x;\n    s.color.y = _259.y;\n    s.color.z = _259.z;\n}\n\nvoid frag_main()\n{\n    float4 _286 = tex.Sample(smp, uv);\n    float3 param = _286.xyz;\n    float param_1 = xform.y;\n    float3 _295 = fa_tex_fix(param, param_1);\n    frag_color = float4(_295, _286.w) * color;\n    float param_2 = 0.0f;\n    float4 _351 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _353 = { _351 };\n    QuadSurface param_4 = _353;\n    fragment(param_3, param_4);\n    _351 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_164",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_256",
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
