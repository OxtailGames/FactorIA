{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "buffers": [
    {
      "name": "extra",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    },
    {
      "name": "points",
      "binding": 1,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "quad": {
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _122_view_proj : packoffset(c0);\n    float4 _122_cspace : packoffset(c4);\n    float4 _122_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic int fa_inst_index_v;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    float3 _86 = v.world_pos;\n    float2 _93 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xy + ((_86.xy * asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w) * ((asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f)) ? 0.0f : 1.0f));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvoid vert_main()\n{\n    fa_inst_index_v = gl_InstanceIndex;\n    float3 _219 = position;\n    float2 _220 = texcoord0;\n    float4 _221 = color0;\n    if (_122_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _132 = fa_srgb_to_linear(param);\n        float4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex _228 = { _219, _220, _221 };\n    QuadVertex param_1 = _228;\n    vertex(param_1);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _122_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _122_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _197 = mod(params0.x, 8.0f);\n    bool _200 = _197 < 0.5f;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 4.5f) && (_197 < 6.5f);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0f;\n    }\n    fa_fx_v = _212;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_inst_index_v = fa_inst_index_v;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _735_lit : packoffset(c0);\n    float4 _735_ambient : packoffset(c1);\n    float4 _735_normal_uv : packoffset(c2);\n    float4 _735_flat_ambient : packoffset(c3);\n    float4 _735_light_map : packoffset(c4);\n    float4 _735_light_pos[16] : packoffset(c5);\n    float4 _735_light_color[16] : packoffset(c21);\n    float4 _735_light_shadow_v[16] : packoffset(c37);\n    float4 _735_fog_col : packoffset(c53);\n    float4 _735_fog_b : packoffset(c54);\n    float4 _735_fog_c : packoffset(c55);\n    float4 _735_fog_eye : packoffset(c56);\n    float4 _735_fa_time : packoffset(c57);\n    float4 _735_fa_target : packoffset(c58);\n    float4 _735_fx_emit : packoffset(c59);\n    float4 _735_fx_emit_uv : packoffset(c60);\n    float4 _735_fx_rim : packoffset(c61);\n    float4 _735_fx_rim_uv : packoffset(c62);\n    float4 _735_light_cookie[16] : packoffset(c63);\n    float4 _735_light_cookie_xf[16] : packoffset(c79);\n    float4 _735_fa_scene : packoffset(c95);\n    float4 _735_fa_world_uv[3] : packoffset(c96);\n    float4 _735_gi_xf : packoffset(c99);\n    float4 _735_gi_p : packoffset(c100);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _691 = tex.Sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1966 = (world_xy * _735_gi_xf.xy) + _735_gi_xf.zw;\n    float4 _1973 = fx_gi_tex.SampleLevel(light_smp, _1966, 0.0f);\n    float _1976 = _1966.x;\n    bool _1977 = _1976 >= 0.0f;\n    bool _1983;\n    if (_1977)\n    {\n        _1983 = _1966.y >= 0.0f;\n    }\n    else\n    {\n        _1983 = _1977;\n    }\n    bool _1989;\n    if (_1983)\n    {\n        _1989 = _1976 <= 1.0f;\n    }\n    else\n    {\n        _1989 = _1983;\n    }\n    bool _1995;\n    if (_1989)\n    {\n        _1995 = _1966.y <= 1.0f;\n    }\n    else\n    {\n        _1995 = _1989;\n    }\n    bool _2002;\n    if (_1995)\n    {\n        _2002 = _1973.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2002 = _1995;\n    }\n    float3 _2003;\n    if (_2002)\n    {\n        _2003 = (_1973.xyz / _1973.w.xxx) * _735_gi_p.x;\n    }\n    else\n    {\n        _2003 = 0.0f.xxx;\n    }\n    return _2003;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _182 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_182.x * 255.0f) + 0.5f) * 256.0f) + floor((_182.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0f * floor(_284 * 0.0009765625f));\n    float _297 = _294 + 1.0f;\n    float i1 = _297;\n    if (_297 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0f;\n    if (_334 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _345 = atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0f)\n        {\n            _348 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875f;\n        float _367 = min((size * 10.0f) / _334, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0f * floor(_393 * 0.0009765625f));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _439 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _334)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _463 = 1.0f - (0.800000011920928955078125f * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _219 = atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0f)\n    {\n        _222 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875f;\n    float _239 = min(floor(_234), 1023.0f);\n    float _246 = _239 + 1.0f;\n    float i1 = _246;\n    if (_246 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5f, 0.0f, 1.0f), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5f;\n    float2 c = float2(_548, 0.5f - _544.y);\n    bool _556 = _548 >= 0.0f;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0f;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0f;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0f;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = clamp(_576, 0.001953125f.xx, 0.998046875f.xx);\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_735_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _735_light_cookie[i];\n    float4 param_1 = _735_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1940 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1940.xy, 0.0f);\n    return cookie_value(param_3) * _1940.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2025 = _735_lit.y > 0.5f;\n    if (_2025)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _735_normal_uv.xy) + _735_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2049 = fa_tex_fix(param, param_1);\n        float3 _2052 = (_2049 * 2.0f) - 1.0f.xxx;\n        float _2059 = cos(params.y);\n        float _2061 = sin(params.y);\n        n = normalize(float3((float2(_2059, _2061) * _2052.x) + ((float2(-_2061, _2059) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2052.y), max(_2052.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2094 = !_2025;\n    bool _2100;\n    if (_2094)\n    {\n        _2100 = _735_lit.z > 0.5f;\n    }\n    else\n    {\n        _2100 = _2094;\n    }\n    float3 _2103;\n    if (_2100)\n    {\n        _2103 = _735_flat_ambient.xyz;\n    }\n    else\n    {\n        _2103 = _735_ambient.xyz;\n    }\n    float3 total = _2103;\n    if (_735_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2128;\n    if (_2100)\n    {\n        _2128 = _735_lit.z < 1.5f;\n    }\n    else\n    {\n        _2128 = _2100;\n    }\n    if (_2128)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _735_light_map.xy, 0.0f).xyz * _735_light_map.z);\n    }\n    float3 l;\n    float _2254;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2165;\n        if (!_2100)\n        {\n            _2165 = float(i) >= _735_lit.x;\n        }\n        else\n        {\n            _2165 = _2100;\n        }\n        if (_2165)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            l = _735_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2191 = _735_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2191) / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            float3 _2210 = float3(_2191, _735_light_pos[i].z);\n            l = _2210 / max(length(_2210), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _735_light_shadow_v[i].x;\n                float param_3 = _735_light_shadow_v[i].y;\n                float2 param_4 = -_2191;\n                float param_5 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2191;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2025)\n        {\n            _2254 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2254 = 1.0f;\n        }\n        total += (_735_light_color[i].xyz * (att * _2254));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2504 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2508 = uv * _2504;\n    float _2514 = _2504.x;\n    float _2516 = _2504.y;\n    float _2518 = clamp(shape_rs.x, 0.0f, min(_2514, _2516));\n    float2 _2529 = (abs(_2508) - _2504) + _2518.xx;\n    float d = (length(max(_2529, 0.0f.xx)) + min(max(_2529.x, _2529.y), 0.0f)) - _2518;\n    float ax = params.y;\n    bool _2550 = params.y > 15.0f;\n    if (_2550)\n    {\n        ax -= 20.0f;\n    }\n    float _2561;\n    if (ax <= (-1.5f))\n    {\n        _2561 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2561 = 0.0f;\n    }\n    if (_2561 > 0.0f)\n    {\n        float _2575 = _2561 * 0.5f;\n        d = abs(d + _2575) - _2575;\n    }\n    float _2583 = fwidth(d);\n    float _2584 = max(_2583, 9.9999997473787516355514526367188e-05f);\n    float _2594 = clamp(0.5f - (d / max(shape_rs.y, _2584)), 0.0f, 1.0f);\n    float _2599;\n    if (shape_rs.y > _2584)\n    {\n        _2599 = (_2594 * _2594) * (3.0f - (2.0f * _2594));\n    }\n    else\n    {\n        _2599 = _2594;\n    }\n    float4 c = color;\n    bool _2619 = (_2561 <= 0.0f) && (ax > (-0.5f));\n    if (_2619)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2634 = cos(ax);\n            float _2636 = sin(ax);\n            g = ((dot(_2508, float2(_2634, _2636)) / max((abs(_2634) * _2514) + (abs(_2636) * _2516), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2550)\n        {\n            float4 _2679 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2679;\n            float3 param = _2679.xyz;\n            float param_1 = xform.y;\n            float3 _2686 = fa_tex_fix(param, param_1);\n            float4 _3533 = c;\n            _3533.x = _2686.x;\n            _3533.y = _2686.y;\n            _3533.z = _2686.z;\n            c = _3533;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2698 = scene_rgb(param_2);\n            float4 _2723 = lerp(float4(color.xyz * color.w, color.w), float4(_2698 * color2.w, color2.w), g.xxxx);\n            float _2725 = _2723.w;\n            float3 _2727;\n            if (_2725 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2727 = _2723.xyz / _2725.xxx;\n            }\n            else\n            {\n                _2727 = color.xyz;\n            }\n            c = float4(_2727, _2725);\n        }\n    }\n    float4 _3542 = c;\n    _3542.w = _3542.w * _2599;\n    c = _3542;\n    if (_2619 || (shape_rs.y > 0.0f))\n    {\n        float _2768 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2777 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2777 + (_2768 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2783 = fa_srgb_to_linear(param_4);\n            float4 _3545 = c;\n            _3545.x = _2783.x;\n            _3545.y = _2783.y;\n            _3545.z = _2783.z;\n            c = _3545;\n        }\n        else\n        {\n            float4 _2793 = c;\n            float3 _2796 = _2793.xyz + (_2768 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3552 = _2793;\n            _3552.x = _2796.x;\n            _3552.y = _2796.y;\n            _3552.z = _2796.z;\n            c = _3552;\n        }\n        float4 _3557 = c;\n        _3557.w = clamp(_3557.w + ((_2768 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3557.w)), 0.0f, 1.0f);\n        c = _3557;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2291 = float2(_735_fx_rim_uv.x, 0.0f);\n    float4 _2293 = tex.Sample(smp, uv - _2291);\n    float _2294 = _2293.w;\n    float4 _2304 = tex.Sample(smp, uv + _2291);\n    float _2305 = _2304.w;\n    float2 _2313 = float2(0.0f, _735_fx_rim_uv.y);\n    float4 _2315 = tex.Sample(smp, uv - _2313);\n    float _2316 = _2315.w;\n    float4 _2326 = tex.Sample(smp, uv + _2313);\n    float _2327 = _2326.w;\n    float _2342 = _2294 - _2305;\n    float _2345 = _2327 - _2316;\n    float _2355 = cos(params.y);\n    float _2357 = sin(params.y);\n    float2 _2383 = ((float2(_2355, _2357) * _2342) + ((float2(-_2357, _2355) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2345)) / max(length(float2(_2342, _2345)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            to_l = _735_light_pos[i].xy / max(length(_735_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2429 = _735_light_pos[i].xy - world_xy;\n            float _2432 = length(_2429);\n            att = pow(clamp(1.0f - (_2432 / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            to_l = _2429 / max(_2432, 9.9999997473787516355514526367188e-05f).xx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _735_light_shadow_v[i].x;\n                float param_1 = _735_light_shadow_v[i].y;\n                float2 param_2 = -_2429;\n                float param_3 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2429;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_735_light_color[i].xyz * (att * max(dot(_2383, to_l), 0.0f)));\n    }\n    return (sum * _735_fx_rim.xyz) * (a0 * (1.0f - min(min(_2294, _2305), min(_2316, _2327))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _741 = gl_FragCoord.xy * _735_fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, lerp(_745, 1.0f - _745, _735_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5f;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    QuadInput _3433 = { uv, color, world_xy, fa_screen_uv(), _735_fa_time.x, base_mode, 0.0f.xxxx, _795 };\n    return _3433;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _855 = p.x >= lo.x;\n    bool _863;\n    if (_855)\n    {\n        _863 = p.y >= lo.y;\n    }\n    else\n    {\n        _863 = _855;\n    }\n    bool _871;\n    if (_863)\n    {\n        _871 = p.x <= hi.x;\n    }\n    else\n    {\n        _871 = _863;\n    }\n    bool _879;\n    if (_871)\n    {\n        _879 = p.y <= hi.y;\n    }\n    else\n    {\n        _879 = _871;\n    }\n    return _879 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1055 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1065 = _1055 + dot(_1055, _1055.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1065.x + _1065.y) * _1065.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1079 = floor(p);\n    float2 _1082 = frac(p);\n    float2 _1090 = (_1082 * _1082) * (3.0f.xx - (_1082 * 2.0f));\n    float2 param = _1079;\n    float2 param_1 = _1079 + float2(1.0f, 0.0f);\n    float _1101 = _1090.x;\n    float2 param_2 = _1079 + float2(0.0f, 1.0f);\n    float2 param_3 = _1079 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1101), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1101), _1090.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _888 = float((i % 3) - 1);\n    float2 d = float2(_888, float((i / 3) - 1));\n    bool _896 = _888 != 0.0f;\n    bool _902;\n    if (_896)\n    {\n        _902 = d.y != 0.0f;\n    }\n    else\n    {\n        _902 = _896;\n    }\n    if (_902 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _965;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _931 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _931;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _931) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _963 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _965 = min(m, _963);\n            }\n            else\n            {\n                _965 = max(m, _963);\n            }\n            m = _965;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _998 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _1004 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _998) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1004 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1149 = int(fa_fx_v + 0.5f);\n    int t = _1149;\n    int param = _1149;\n    float4 _1153 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1158 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1163 = fa_fx_texel(param_2);\n    t += 3;\n    int _1170 = int(_1153.x + 0.5f);\n    float2 _1173 = _1163.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1178 = _1158.xy;\n    float2 lo = _1178;\n    float2 _1181 = _1158.zw;\n    float2 hi = _1181;\n    if (_1153.y > 0.5f)\n    {\n        float2 _1196 = floor(((uv - _1178) / _1181) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1196;\n        float2 _1203 = _1178 + (_1196 * _1181);\n        lo = _1203;\n        hi = _1203 + _1163.zw;\n    }\n    float2 _1218 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1223 = _1173 * 0.00999999977648258209228515625f;\n    float2 _1224 = lo - _1223;\n    float2 _1229 = hi + _1223;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1250 = (_1170 & 1) != 0;\n    if (_1250)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1264 = (_1170 & 2) != 0;\n    if (_1264)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1278 = (_1170 & 4) != 0;\n    if (_1278)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1289 = (_1170 & 8) != 0;\n    if (_1289)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1303 = (_1170 & 16) != 0;\n    if (_1303)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1318 = (_1170 & 32) != 0;\n    if (_1318)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1333 = (_1170 & 64) != 0;\n    if (_1333)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1352 = (_1170 & 128) != 0;\n    if (_1352)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1369 = uv.x >= _1224.x;\n    bool _1377;\n    if (_1369)\n    {\n        _1377 = uv.y >= _1224.y;\n    }\n    else\n    {\n        _1377 = _1369;\n    }\n    bool _1385;\n    if (_1377)\n    {\n        _1385 = uv.x <= _1229.x;\n    }\n    else\n    {\n        _1385 = _1377;\n    }\n    bool _1393;\n    if (_1385)\n    {\n        _1393 = uv.y <= _1229.y;\n    }\n    else\n    {\n        _1393 = _1385;\n    }\n    float _1396;\n    if (_1393)\n    {\n        _1396 = c.w;\n    }\n    else\n    {\n        _1396 = 0.0f;\n    }\n    float alpha = _1396;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1224;\n    float2 param_21 = _1229;\n    float _1413 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1170 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1173) / max(_1153.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1318)\n    {\n        float _1455 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1462 = smoothstep(_1455, _1455 + 0.0199999995529651641845703125f, n);\n        float _1466 = _1455 + dis_b.x;\n        alpha *= _1462;\n        float3 param_23 = dis_a.xyz;\n        float3 _1486 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1486, (((1.0f - smoothstep(_1466, _1466 + 0.0199999995529651641845703125f, n)) * _1462) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1333)\n    {\n        float _1525 = ((dot(_1218 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1536 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1542 = smoothstep(_1536, _1536 + 0.0199999995529651641845703125f, _1525);\n        float _1546 = _1536 + burn_c.x;\n        alpha *= _1542;\n        float3 _1586 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1590 = scene_rgb(param_24);\n        float3 _1593 = lerp(_1586, _1590, ((((1.0f - smoothstep(_1546, _1546 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1525)) * _1542) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1593;\n        float3 param_25 = burn_a.xyz;\n        float3 _1598 = scene_rgb(param_25);\n        rgb = lerp(_1593, _1598, (((1.0f - smoothstep(_1546, _1546 + 0.0199999995529651641845703125f, _1525)) * _1542) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1264)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1224;\n        float2 param_28 = _1229;\n        float2 param_29 = _1173;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1631 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1631, ((_1413 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1278)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1650 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1650, flash_a.w.xxx);\n    }\n    if (_1289)\n    {\n        float _1683 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1689 = 0.5f * _1683;\n        float3 param_34 = shine_a.xyz;\n        float3 _1707 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1707, ((1.0f - smoothstep(0.0f, _1689, abs(((dot(_1218 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1683, 1.0f + _1689, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1718 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1352)\n    {\n        float2 _1736 = uv - (shad_b.xy * _1173);\n        float2 param_35 = _1736;\n        float2 param_36 = _1224;\n        float2 param_37 = _1229;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1736 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1173);\n            float2 param_41 = _1224;\n            float2 param_42 = _1229;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1786 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1718;\n        float3 param_43 = shad_a.xyz;\n        float3 _1790 = scene_rgb(param_43);\n        acc = float4(_1790 * _1786, _1786);\n    }\n    if (_1303)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1224;\n        float2 param_46 = _1229;\n        float2 param_47 = _1173;\n        float param_48 = glow_b.x;\n        float _1821 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1718;\n        float3 param_49 = glow_a.xyz;\n        float3 _1825 = scene_rgb(param_49);\n        acc = float4(_1825 * _1821, _1821) + (acc * (1.0f - _1821));\n    }\n    if (_1250)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1224;\n        float2 param_52 = _1229;\n        float2 param_53 = _1173;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1865 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1413)) * outl_a.w) * _1718;\n        float3 param_56 = outl_a.xyz;\n        float3 _1869 = scene_rgb(param_56);\n        acc = float4(_1869 * _1865, _1865) + (acc * (1.0f - _1865));\n    }\n    float4 _1890 = acc;\n    float4 _1894 = float4(rgb * alpha, alpha) + (_1890 * (1.0f - alpha));\n    acc = _1894;\n    float3 _1899;\n    if (_1894.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1899 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1899 = rgb;\n    }\n    return float4(_1899, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2823 = params.x > 31.5f;\n    if (_2823)\n    {\n        mode -= 32.0f;\n    }\n    float _2831 = mode;\n    bool _2833 = _2831 > 15.5f;\n    if (_2833)\n    {\n        mode -= 16.0f;\n    }\n    float _2841 = mode;\n    bool _2843 = _2841 > 7.5f;\n    if (_2843)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2833)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2833)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2905 = tex_color(param_5);\n                float4 _2907 = _2905 * color;\n                float4 param_6 = _2907;\n                float param_7 = mode;\n                float _2914 = _2907.w;\n                frag_color = float4(lit_color(param_6, param_7), _2914);\n                if (_735_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2914;\n                    float param_9 = mode;\n                    float4 _2930 = frag_color;\n                    float3 _2932 = _2930.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2932.x;\n                    frag_color.y = _2932.y;\n                    frag_color.z = _2932.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2962 = length(uv);\n                    float _2965 = fwidth(_2962);\n                    float _2966 = max(_2965, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2962) / _2966) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2962) / _2966) + 0.5f, 0.0f, 1.0f) * clamp(((_2962 - params.y) / _2966) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3006 = clamp(1.0f - _2962, 0.0f, 1.0f);\n                            cov = (_3006 * _3006) * (3.0f - (2.0f * _3006));\n                        }\n                    }\n                    float3 _3015;\n                    if (_2833)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3015 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3015 = color.xyz;\n                    }\n                    frag_color = float4(_3015, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735_fx_emit.w > 0.5f)\n    {\n        float3 e = _735_fx_emit.xyz;\n        if (_735_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _735_fx_emit_uv.xy) + _735_fx_emit_uv.zw).xyz;\n            float param_13 = _735_fx_emit.w - 2.0f;\n            float3 _3070 = fa_tex_fix(param_12, param_13);\n            e *= _3070;\n        }\n        float4 _3074 = frag_color;\n        float3 _3076 = _3074.xyz + e;\n        frag_color.x = _3076.x;\n        frag_color.y = _3076.y;\n        frag_color.z = _3076.z;\n    }\n    float param_14 = mode;\n    float4 _3413 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3415 = { _3413 };\n    QuadSurface param_16 = _3415;\n    fragment(param_15, param_16);\n    _3413 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2823)\n    {\n        float4 _3109 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3114 = scene_rgb(param_18);\n        float3 _3118 = lerp(_3109.xyz, _3114, color2.w.xxx);\n        frag_color.x = _3118.x;\n        frag_color.y = _3118.y;\n        frag_color.z = _3118.z;\n    }\n    if (_2843)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3141 = _735_fog_col.w > 0.0f;\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _735_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    if (_3148)\n    {\n        float3 _3162 = float3(world_xy, world_z) - _735_fog_eye.xyz;\n        float _3168 = dot(_3162, _735_fog_c.xyz);\n        bool _3172 = _735_fog_c.w > 0.5f;\n        float _3173;\n        if (_3172)\n        {\n            _3173 = _3168;\n        }\n        else\n        {\n            _3173 = length(_3162);\n        }\n        float _3185 = _3173 - _735_fog_b.x;\n        if (_3185 > 0.0f)\n        {\n            float _3194 = _735_fog_col.w * _3185;\n            float tau = _3194 * _3194;\n            if (_735_fog_b.y > 0.0f)\n            {\n                float _3210;\n                if (_3172)\n                {\n                    _3210 = world_xy.y - (_735_fog_c.y * _3168);\n                }\n                else\n                {\n                    _3210 = _735_fog_eye.y;\n                }\n                float _3231 = lerp(_3210, world_xy.y, clamp(_735_fog_b.x / _3173, 0.0f, 1.0f));\n                float _3235 = world_xy.y - _3231;\n                float _3240 = _3231 - _735_fog_b.z;\n                float _3245 = world_xy.y - _735_fog_b.z;\n                bool _3248 = _3240 <= 0.0f;\n                bool _3249 = !_3248;\n                bool _3255;\n                if (_3249)\n                {\n                    _3255 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3255 = _3248;\n                }\n                float _3256;\n                if (_3255)\n                {\n                    _3256 = _735_fog_b.y;\n                }\n                else\n                {\n                    _3256 = _735_fog_b.y * exp(-min(_735_fog_b.w * _3240, 80.0f));\n                }\n                bool _3283;\n                if (_3249)\n                {\n                    _3283 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3283 = _3248;\n                }\n                float _3284;\n                if (_3283)\n                {\n                    _3284 = _735_fog_b.y * _3240;\n                }\n                else\n                {\n                    _3284 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3240, 80.0f)))) / _735_fog_b.w;\n                }\n                bool _3309 = _3245 <= 0.0f;\n                bool _3316;\n                if (!_3309)\n                {\n                    _3316 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3316 = _3309;\n                }\n                float _3317;\n                if (_3316)\n                {\n                    _3317 = _735_fog_b.y * _3245;\n                }\n                else\n                {\n                    _3317 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3245, 80.0f)))) / _735_fog_b.w;\n                }\n                float _3344;\n                if (abs(_3235) < 0.001000000047497451305389404296875f)\n                {\n                    _3344 = _3256;\n                }\n                else\n                {\n                    _3344 = (_3317 - _3284) / _3235;\n                }\n                tau += (_3185 * max(_3344, 0.0f));\n            }\n            float4 _3367 = frag_color;\n            float3 _3375 = lerp(_3367.xyz, _735_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3375.x;\n            frag_color.y = _3375.y;\n            frag_color.z = _3375.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nByteAddressBuffer points : register(t1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _334 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _334;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nvoid frag_main()\n{\n    float4 _242 = tex.Sample(smp, uv);\n    float3 param = _242.xyz;\n    float param_1 = xform.y;\n    float3 _253 = fa_tex_fix(param, param_1);\n    frag_color = float4(_253, _242.w) * color;\n    float param_2 = 0.0f;\n    float4 _314 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _316 = { _314 };\n    QuadSurface param_4 = _316;\n    fragment(param_3, param_4);\n    _314 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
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
