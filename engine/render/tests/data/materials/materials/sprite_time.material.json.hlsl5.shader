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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _735_lit : packoffset(c0);\n    float4 _735_ambient : packoffset(c1);\n    float4 _735_normal_uv : packoffset(c2);\n    float4 _735_flat_ambient : packoffset(c3);\n    float4 _735_light_map : packoffset(c4);\n    float4 _735_light_pos[16] : packoffset(c5);\n    float4 _735_light_color[16] : packoffset(c21);\n    float4 _735_light_shadow_v[16] : packoffset(c37);\n    float4 _735_fog_col : packoffset(c53);\n    float4 _735_fog_b : packoffset(c54);\n    float4 _735_fog_c : packoffset(c55);\n    float4 _735_fog_eye : packoffset(c56);\n    float4 _735_fa_time : packoffset(c57);\n    float4 _735_fa_target : packoffset(c58);\n    float4 _735_fx_emit : packoffset(c59);\n    float4 _735_fx_emit_uv : packoffset(c60);\n    float4 _735_fx_rim : packoffset(c61);\n    float4 _735_fx_rim_uv : packoffset(c62);\n    float4 _735_light_cookie[16] : packoffset(c63);\n    float4 _735_light_cookie_xf[16] : packoffset(c79);\n    float4 _735_fa_scene : packoffset(c95);\n    float4 _735_fa_world_uv[3] : packoffset(c96);\n    float4 _735_gi_xf : packoffset(c99);\n    float4 _735_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _691 = tex.Sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1961 = (world_xy * _735_gi_xf.xy) + _735_gi_xf.zw;\n    float4 _1968 = fx_gi_tex.SampleLevel(light_smp, _1961, 0.0f);\n    float _1971 = _1961.x;\n    bool _1972 = _1971 >= 0.0f;\n    bool _1978;\n    if (_1972)\n    {\n        _1978 = _1961.y >= 0.0f;\n    }\n    else\n    {\n        _1978 = _1972;\n    }\n    bool _1984;\n    if (_1978)\n    {\n        _1984 = _1971 <= 1.0f;\n    }\n    else\n    {\n        _1984 = _1978;\n    }\n    bool _1990;\n    if (_1984)\n    {\n        _1990 = _1961.y <= 1.0f;\n    }\n    else\n    {\n        _1990 = _1984;\n    }\n    bool _1997;\n    if (_1990)\n    {\n        _1997 = _1968.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _1997 = _1990;\n    }\n    float3 _1998;\n    if (_1997)\n    {\n        _1998 = (_1968.xyz / _1968.w.xxx) * _735_gi_p.x;\n    }\n    else\n    {\n        _1998 = 0.0f.xxx;\n    }\n    return _1998;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _182 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_182.x * 255.0f) + 0.5f) * 256.0f) + floor((_182.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0f * floor(_284 * 0.0009765625f));\n    float _297 = _294 + 1.0f;\n    float i1 = _297;\n    if (_297 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0f;\n    if (_334 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _345 = atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0f)\n        {\n            _348 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875f;\n        float _367 = min((size * 10.0f) / _334, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0f * floor(_393 * 0.0009765625f));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _439 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _334)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _463 = 1.0f - (0.800000011920928955078125f * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _219 = atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0f)\n    {\n        _222 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875f;\n    float _239 = min(floor(_234), 1023.0f);\n    float _246 = _239 + 1.0f;\n    float i1 = _246;\n    if (_246 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5f, 0.0f, 1.0f), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5f;\n    float2 c = float2(_548, 0.5f - _544.y);\n    bool _556 = _548 >= 0.0f;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0f;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0f;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0f;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = clamp(_576, 0.001953125f.xx, 0.998046875f.xx);\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_735_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _735_light_cookie[i];\n    float4 param_1 = _735_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1935 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1935.xy, 0.0f);\n    return cookie_value(param_3) * _1935.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2020 = _735_lit.y > 0.5f;\n    if (_2020)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _735_normal_uv.xy) + _735_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2044 = fa_tex_fix(param, param_1);\n        float3 _2047 = (_2044 * 2.0f) - 1.0f.xxx;\n        float _2054 = cos(params.y);\n        float _2056 = sin(params.y);\n        n = normalize(float3((float2(_2054, _2056) * _2047.x) + ((float2(-_2056, _2054) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2047.y), max(_2047.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2089 = !_2020;\n    bool _2095;\n    if (_2089)\n    {\n        _2095 = _735_lit.z > 0.5f;\n    }\n    else\n    {\n        _2095 = _2089;\n    }\n    float3 _2098;\n    if (_2095)\n    {\n        _2098 = _735_flat_ambient.xyz;\n    }\n    else\n    {\n        _2098 = _735_ambient.xyz;\n    }\n    float3 total = _2098;\n    if (_735_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2123;\n    if (_2095)\n    {\n        _2123 = _735_lit.z < 1.5f;\n    }\n    else\n    {\n        _2123 = _2095;\n    }\n    if (_2123)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _735_light_map.xy, 0.0f).xyz * _735_light_map.z);\n    }\n    float3 l;\n    float _2249;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2160;\n        if (!_2095)\n        {\n            _2160 = float(i) >= _735_lit.x;\n        }\n        else\n        {\n            _2160 = _2095;\n        }\n        if (_2160)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            l = _735_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2186 = _735_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2186) / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            float3 _2205 = float3(_2186, _735_light_pos[i].z);\n            l = _2205 / max(length(_2205), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _735_light_shadow_v[i].x;\n                float param_3 = _735_light_shadow_v[i].y;\n                float2 param_4 = -_2186;\n                float param_5 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2186;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2020)\n        {\n            _2249 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2249 = 1.0f;\n        }\n        total += (_735_light_color[i].xyz * (att * _2249));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2499 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2503 = uv * _2499;\n    float _2509 = _2499.x;\n    float _2511 = _2499.y;\n    float _2513 = clamp(shape_rs.x, 0.0f, min(_2509, _2511));\n    float2 _2524 = (abs(_2503) - _2499) + _2513.xx;\n    float d = (length(max(_2524, 0.0f.xx)) + min(max(_2524.x, _2524.y), 0.0f)) - _2513;\n    float ax = params.y;\n    bool _2545 = params.y > 15.0f;\n    if (_2545)\n    {\n        ax -= 20.0f;\n    }\n    float _2556;\n    if (ax <= (-1.5f))\n    {\n        _2556 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2556 = 0.0f;\n    }\n    if (_2556 > 0.0f)\n    {\n        float _2570 = _2556 * 0.5f;\n        d = abs(d + _2570) - _2570;\n    }\n    float _2578 = fwidth(d);\n    float _2579 = max(_2578, 9.9999997473787516355514526367188e-05f);\n    float _2589 = clamp(0.5f - (d / max(shape_rs.y, _2579)), 0.0f, 1.0f);\n    float _2594;\n    if (shape_rs.y > _2579)\n    {\n        _2594 = (_2589 * _2589) * (3.0f - (2.0f * _2589));\n    }\n    else\n    {\n        _2594 = _2589;\n    }\n    float4 c = color;\n    bool _2614 = (_2556 <= 0.0f) && (ax > (-0.5f));\n    if (_2614)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2629 = cos(ax);\n            float _2631 = sin(ax);\n            g = ((dot(_2503, float2(_2629, _2631)) / max((abs(_2629) * _2509) + (abs(_2631) * _2511), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2545)\n        {\n            float4 _2674 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2674;\n            float3 param = _2674.xyz;\n            float param_1 = xform.y;\n            float3 _2681 = fa_tex_fix(param, param_1);\n            float4 _3523 = c;\n            _3523.x = _2681.x;\n            _3523.y = _2681.y;\n            _3523.z = _2681.z;\n            c = _3523;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2693 = scene_rgb(param_2);\n            float4 _2718 = lerp(float4(color.xyz * color.w, color.w), float4(_2693 * color2.w, color2.w), g.xxxx);\n            float _2720 = _2718.w;\n            float3 _2722;\n            if (_2720 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2722 = _2718.xyz / _2720.xxx;\n            }\n            else\n            {\n                _2722 = color.xyz;\n            }\n            c = float4(_2722, _2720);\n        }\n    }\n    float4 _3532 = c;\n    _3532.w = _3532.w * _2594;\n    c = _3532;\n    if (_2614 || (shape_rs.y > 0.0f))\n    {\n        float _2763 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2772 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2772 + (_2763 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2778 = fa_srgb_to_linear(param_4);\n            float4 _3535 = c;\n            _3535.x = _2778.x;\n            _3535.y = _2778.y;\n            _3535.z = _2778.z;\n            c = _3535;\n        }\n        else\n        {\n            float4 _2788 = c;\n            float3 _2791 = _2788.xyz + (_2763 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3542 = _2788;\n            _3542.x = _2791.x;\n            _3542.y = _2791.y;\n            _3542.z = _2791.z;\n            c = _3542;\n        }\n        float4 _3547 = c;\n        _3547.w = clamp(_3547.w + ((_2763 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3547.w)), 0.0f, 1.0f);\n        c = _3547;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2286 = float2(_735_fx_rim_uv.x, 0.0f);\n    float4 _2288 = tex.Sample(smp, uv - _2286);\n    float _2289 = _2288.w;\n    float4 _2299 = tex.Sample(smp, uv + _2286);\n    float _2300 = _2299.w;\n    float2 _2308 = float2(0.0f, _735_fx_rim_uv.y);\n    float4 _2310 = tex.Sample(smp, uv - _2308);\n    float _2311 = _2310.w;\n    float4 _2321 = tex.Sample(smp, uv + _2308);\n    float _2322 = _2321.w;\n    float _2337 = _2289 - _2300;\n    float _2340 = _2322 - _2311;\n    float _2350 = cos(params.y);\n    float _2352 = sin(params.y);\n    float2 _2378 = ((float2(_2350, _2352) * _2337) + ((float2(-_2352, _2350) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2340)) / max(length(float2(_2337, _2340)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            to_l = _735_light_pos[i].xy / max(length(_735_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2424 = _735_light_pos[i].xy - world_xy;\n            float _2427 = length(_2424);\n            att = pow(clamp(1.0f - (_2427 / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            to_l = _2424 / max(_2427, 9.9999997473787516355514526367188e-05f).xx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _735_light_shadow_v[i].x;\n                float param_1 = _735_light_shadow_v[i].y;\n                float2 param_2 = -_2424;\n                float param_3 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2424;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_735_light_color[i].xyz * (att * max(dot(_2378, to_l), 0.0f)));\n    }\n    return (sum * _735_fx_rim.xyz) * (a0 * (1.0f - min(min(_2289, _2300), min(_2311, _2322))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _741 = gl_FragCoord.xy * _735_fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, lerp(_745, 1.0f - _745, _735_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5f;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    QuadInput _3423 = { uv, color, world_xy, fa_screen_uv(), _735_fa_time.x, base_mode, 0.0f.xxxx, _795 };\n    return _3423;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25f, 0.0f, 1.0f);\n    s.color.y = 0.0f;\n    s.color.z = 0.0f;\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _850 = p.x >= lo.x;\n    bool _858;\n    if (_850)\n    {\n        _858 = p.y >= lo.y;\n    }\n    else\n    {\n        _858 = _850;\n    }\n    bool _866;\n    if (_858)\n    {\n        _866 = p.x <= hi.x;\n    }\n    else\n    {\n        _866 = _858;\n    }\n    bool _874;\n    if (_866)\n    {\n        _874 = p.y <= hi.y;\n    }\n    else\n    {\n        _874 = _866;\n    }\n    return _874 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1050 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1060 = _1050 + dot(_1050, _1050.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1060.x + _1060.y) * _1060.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1074 = floor(p);\n    float2 _1077 = frac(p);\n    float2 _1085 = (_1077 * _1077) * (3.0f.xx - (_1077 * 2.0f));\n    float2 param = _1074;\n    float2 param_1 = _1074 + float2(1.0f, 0.0f);\n    float _1096 = _1085.x;\n    float2 param_2 = _1074 + float2(0.0f, 1.0f);\n    float2 param_3 = _1074 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1096), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1096), _1085.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _883 = float((i % 3) - 1);\n    float2 d = float2(_883, float((i / 3) - 1));\n    bool _891 = _883 != 0.0f;\n    bool _897;\n    if (_891)\n    {\n        _897 = d.y != 0.0f;\n    }\n    else\n    {\n        _897 = _891;\n    }\n    if (_897 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _960;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _926 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _926;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _926) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _958 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _960 = min(m, _958);\n            }\n            else\n            {\n                _960 = max(m, _958);\n            }\n            m = _960;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _993 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _999 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _993) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_999 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1144 = int(fa_fx_v + 0.5f);\n    int t = _1144;\n    int param = _1144;\n    float4 _1148 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1153 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1158 = fa_fx_texel(param_2);\n    t += 3;\n    int _1165 = int(_1148.x + 0.5f);\n    float2 _1168 = _1158.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1173 = _1153.xy;\n    float2 lo = _1173;\n    float2 _1176 = _1153.zw;\n    float2 hi = _1176;\n    if (_1148.y > 0.5f)\n    {\n        float2 _1191 = floor(((uv - _1173) / _1176) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1191;\n        float2 _1198 = _1173 + (_1191 * _1176);\n        lo = _1198;\n        hi = _1198 + _1158.zw;\n    }\n    float2 _1213 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1218 = _1168 * 0.00999999977648258209228515625f;\n    float2 _1219 = lo - _1218;\n    float2 _1224 = hi + _1218;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1245 = (_1165 & 1) != 0;\n    if (_1245)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1259 = (_1165 & 2) != 0;\n    if (_1259)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1273 = (_1165 & 4) != 0;\n    if (_1273)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1284 = (_1165 & 8) != 0;\n    if (_1284)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1298 = (_1165 & 16) != 0;\n    if (_1298)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1313 = (_1165 & 32) != 0;\n    if (_1313)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1328 = (_1165 & 64) != 0;\n    if (_1328)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1347 = (_1165 & 128) != 0;\n    if (_1347)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1364 = uv.x >= _1219.x;\n    bool _1372;\n    if (_1364)\n    {\n        _1372 = uv.y >= _1219.y;\n    }\n    else\n    {\n        _1372 = _1364;\n    }\n    bool _1380;\n    if (_1372)\n    {\n        _1380 = uv.x <= _1224.x;\n    }\n    else\n    {\n        _1380 = _1372;\n    }\n    bool _1388;\n    if (_1380)\n    {\n        _1388 = uv.y <= _1224.y;\n    }\n    else\n    {\n        _1388 = _1380;\n    }\n    float _1391;\n    if (_1388)\n    {\n        _1391 = c.w;\n    }\n    else\n    {\n        _1391 = 0.0f;\n    }\n    float alpha = _1391;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1219;\n    float2 param_21 = _1224;\n    float _1408 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1165 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1168) / max(_1148.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1313)\n    {\n        float _1450 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1457 = smoothstep(_1450, _1450 + 0.0199999995529651641845703125f, n);\n        float _1461 = _1450 + dis_b.x;\n        alpha *= _1457;\n        float3 param_23 = dis_a.xyz;\n        float3 _1481 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1481, (((1.0f - smoothstep(_1461, _1461 + 0.0199999995529651641845703125f, n)) * _1457) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1328)\n    {\n        float _1520 = ((dot(_1213 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1531 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1537 = smoothstep(_1531, _1531 + 0.0199999995529651641845703125f, _1520);\n        float _1541 = _1531 + burn_c.x;\n        alpha *= _1537;\n        float3 _1581 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1585 = scene_rgb(param_24);\n        float3 _1588 = lerp(_1581, _1585, ((((1.0f - smoothstep(_1541, _1541 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1520)) * _1537) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1588;\n        float3 param_25 = burn_a.xyz;\n        float3 _1593 = scene_rgb(param_25);\n        rgb = lerp(_1588, _1593, (((1.0f - smoothstep(_1541, _1541 + 0.0199999995529651641845703125f, _1520)) * _1537) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1259)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1219;\n        float2 param_28 = _1224;\n        float2 param_29 = _1168;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1626 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1626, ((_1408 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1273)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1645 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1645, flash_a.w.xxx);\n    }\n    if (_1284)\n    {\n        float _1678 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1684 = 0.5f * _1678;\n        float3 param_34 = shine_a.xyz;\n        float3 _1702 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1702, ((1.0f - smoothstep(0.0f, _1684, abs(((dot(_1213 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1678, 1.0f + _1684, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1713 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1347)\n    {\n        float2 _1731 = uv - (shad_b.xy * _1168);\n        float2 param_35 = _1731;\n        float2 param_36 = _1219;\n        float2 param_37 = _1224;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1731 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1168);\n            float2 param_41 = _1219;\n            float2 param_42 = _1224;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1781 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1713;\n        float3 param_43 = shad_a.xyz;\n        float3 _1785 = scene_rgb(param_43);\n        acc = float4(_1785 * _1781, _1781);\n    }\n    if (_1298)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1219;\n        float2 param_46 = _1224;\n        float2 param_47 = _1168;\n        float param_48 = glow_b.x;\n        float _1816 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1713;\n        float3 param_49 = glow_a.xyz;\n        float3 _1820 = scene_rgb(param_49);\n        acc = float4(_1820 * _1816, _1816) + (acc * (1.0f - _1816));\n    }\n    if (_1245)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1219;\n        float2 param_52 = _1224;\n        float2 param_53 = _1168;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1860 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1408)) * outl_a.w) * _1713;\n        float3 param_56 = outl_a.xyz;\n        float3 _1864 = scene_rgb(param_56);\n        acc = float4(_1864 * _1860, _1860) + (acc * (1.0f - _1860));\n    }\n    float4 _1885 = acc;\n    float4 _1889 = float4(rgb * alpha, alpha) + (_1885 * (1.0f - alpha));\n    acc = _1889;\n    float3 _1894;\n    if (_1889.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1894 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1894 = rgb;\n    }\n    return float4(_1894, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2818 = params.x > 31.5f;\n    if (_2818)\n    {\n        mode -= 32.0f;\n    }\n    float _2826 = mode;\n    bool _2828 = _2826 > 15.5f;\n    if (_2828)\n    {\n        mode -= 16.0f;\n    }\n    float _2836 = mode;\n    bool _2838 = _2836 > 7.5f;\n    if (_2838)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2828)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2828)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2900 = tex_color(param_5);\n                float4 _2902 = _2900 * color;\n                float4 param_6 = _2902;\n                float param_7 = mode;\n                float _2909 = _2902.w;\n                frag_color = float4(lit_color(param_6, param_7), _2909);\n                if (_735_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2909;\n                    float param_9 = mode;\n                    float4 _2925 = frag_color;\n                    float3 _2927 = _2925.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2927.x;\n                    frag_color.y = _2927.y;\n                    frag_color.z = _2927.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2957 = length(uv);\n                    float _2960 = fwidth(_2957);\n                    float _2961 = max(_2960, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2957) / _2961) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2957) / _2961) + 0.5f, 0.0f, 1.0f) * clamp(((_2957 - params.y) / _2961) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3001 = clamp(1.0f - _2957, 0.0f, 1.0f);\n                            cov = (_3001 * _3001) * (3.0f - (2.0f * _3001));\n                        }\n                    }\n                    float3 _3010;\n                    if (_2828)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _3010 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3010 = color.xyz;\n                    }\n                    frag_color = float4(_3010, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735_fx_emit.w > 0.5f)\n    {\n        float3 e = _735_fx_emit.xyz;\n        if (_735_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _735_fx_emit_uv.xy) + _735_fx_emit_uv.zw).xyz;\n            float param_13 = _735_fx_emit.w - 2.0f;\n            float3 _3065 = fa_tex_fix(param_12, param_13);\n            e *= _3065;\n        }\n        float4 _3069 = frag_color;\n        float3 _3071 = _3069.xyz + e;\n        frag_color.x = _3071.x;\n        frag_color.y = _3071.y;\n        frag_color.z = _3071.z;\n    }\n    float param_14 = mode;\n    float4 _3403 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3405 = { _3403 };\n    QuadSurface param_16 = _3405;\n    fragment(param_15, param_16);\n    _3403 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2818)\n    {\n        float4 _3104 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3109 = scene_rgb(param_18);\n        float3 _3113 = lerp(_3104.xyz, _3109, color2.w.xxx);\n        frag_color.x = _3113.x;\n        frag_color.y = _3113.y;\n        frag_color.z = _3113.z;\n    }\n    if (_2838)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3136 = _735_fog_col.w > 0.0f;\n    bool _3143;\n    if (!_3136)\n    {\n        _3143 = _735_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3143 = _3136;\n    }\n    if (_3143)\n    {\n        float3 _3157 = float3(world_xy, world_z) - _735_fog_eye.xyz;\n        float _3163 = dot(_3157, _735_fog_c.xyz);\n        bool _3167 = _735_fog_c.w > 0.5f;\n        float _3168;\n        if (_3167)\n        {\n            _3168 = _3163;\n        }\n        else\n        {\n            _3168 = length(_3157);\n        }\n        float _3180 = _3168 - _735_fog_b.x;\n        if (_3180 > 0.0f)\n        {\n            float _3189 = _735_fog_col.w * _3180;\n            float tau = _3189 * _3189;\n            if (_735_fog_b.y > 0.0f)\n            {\n                float _3205;\n                if (_3167)\n                {\n                    _3205 = world_xy.y - (_735_fog_c.y * _3163);\n                }\n                else\n                {\n                    _3205 = _735_fog_eye.y;\n                }\n                float _3226 = lerp(_3205, world_xy.y, clamp(_735_fog_b.x / _3168, 0.0f, 1.0f));\n                float _3230 = world_xy.y - _3226;\n                float _3235 = _3226 - _735_fog_b.z;\n                float _3240 = world_xy.y - _735_fog_b.z;\n                bool _3243 = _3235 <= 0.0f;\n                bool _3244 = !_3243;\n                bool _3250;\n                if (_3244)\n                {\n                    _3250 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3250 = _3243;\n                }\n                float _3251;\n                if (_3250)\n                {\n                    _3251 = _735_fog_b.y;\n                }\n                else\n                {\n                    _3251 = _735_fog_b.y * exp(-min(_735_fog_b.w * _3235, 80.0f));\n                }\n                bool _3278;\n                if (_3244)\n                {\n                    _3278 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3278 = _3243;\n                }\n                float _3279;\n                if (_3278)\n                {\n                    _3279 = _735_fog_b.y * _3235;\n                }\n                else\n                {\n                    _3279 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3235, 80.0f)))) / _735_fog_b.w;\n                }\n                bool _3304 = _3240 <= 0.0f;\n                bool _3311;\n                if (!_3304)\n                {\n                    _3311 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3311 = _3304;\n                }\n                float _3312;\n                if (_3311)\n                {\n                    _3312 = _735_fog_b.y * _3240;\n                }\n                else\n                {\n                    _3312 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3240, 80.0f)))) / _735_fog_b.w;\n                }\n                float _3339;\n                if (abs(_3230) < 0.001000000047497451305389404296875f)\n                {\n                    _3339 = _3251;\n                }\n                else\n                {\n                    _3339 = (_3312 - _3279) / _3230;\n                }\n                tau += (_3180 * max(_3339, 0.0f));\n            }\n            float4 _3362 = frag_color;\n            float3 _3370 = lerp(_3362.xyz, _735_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3370.x;\n            frag_color.y = _3370.y;\n            frag_color.z = _3370.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _324 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _324;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25f, 0.0f, 1.0f);\n    s.color.y = 0.0f;\n    s.color.z = 0.0f;\n}\n\nvoid frag_main()\n{\n    float4 _237 = tex.Sample(smp, uv);\n    float3 param = _237.xyz;\n    float param_1 = xform.y;\n    float3 _248 = fa_tex_fix(param, param_1);\n    frag_color = float4(_248, _237.w) * color;\n    float param_2 = 0.0f;\n    float4 _304 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _306 = { _304 };\n    QuadSurface param_4 = _306;\n    fragment(param_3, param_4);\n    _304 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
