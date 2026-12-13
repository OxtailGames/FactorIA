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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _735_lit : packoffset(c0);\n    float4 _735_ambient : packoffset(c1);\n    float4 _735_normal_uv : packoffset(c2);\n    float4 _735_flat_ambient : packoffset(c3);\n    float4 _735_light_map : packoffset(c4);\n    float4 _735_light_pos[16] : packoffset(c5);\n    float4 _735_light_color[16] : packoffset(c21);\n    float4 _735_light_shadow_v[16] : packoffset(c37);\n    float4 _735_fog_col : packoffset(c53);\n    float4 _735_fog_b : packoffset(c54);\n    float4 _735_fog_c : packoffset(c55);\n    float4 _735_fog_eye : packoffset(c56);\n    float4 _735_fa_time : packoffset(c57);\n    float4 _735_fa_target : packoffset(c58);\n    float4 _735_fx_emit : packoffset(c59);\n    float4 _735_fx_emit_uv : packoffset(c60);\n    float4 _735_fx_rim : packoffset(c61);\n    float4 _735_fx_rim_uv : packoffset(c62);\n    float4 _735_light_cookie[16] : packoffset(c63);\n    float4 _735_light_cookie_xf[16] : packoffset(c79);\n    float4 _735_fa_scene : packoffset(c95);\n    float4 _735_fa_world_uv[3] : packoffset(c96);\n    float4 _735_gi_xf : packoffset(c99);\n    float4 _735_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _691 = tex.Sample(smp, p);\n    float3 param = _691.xyz;\n    float param_1 = xform.y;\n    float3 _701 = fa_tex_fix(param, param_1);\n    return float4(_701, _691.w);\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _1949 = (world_xy * _735_gi_xf.xy) + _735_gi_xf.zw;\n    float4 _1956 = fx_gi_tex.SampleLevel(light_smp, _1949, 0.0f);\n    float _1959 = _1949.x;\n    bool _1960 = _1959 >= 0.0f;\n    bool _1966;\n    if (_1960)\n    {\n        _1966 = _1949.y >= 0.0f;\n    }\n    else\n    {\n        _1966 = _1960;\n    }\n    bool _1972;\n    if (_1966)\n    {\n        _1972 = _1959 <= 1.0f;\n    }\n    else\n    {\n        _1972 = _1966;\n    }\n    bool _1978;\n    if (_1972)\n    {\n        _1978 = _1949.y <= 1.0f;\n    }\n    else\n    {\n        _1978 = _1972;\n    }\n    bool _1985;\n    if (_1978)\n    {\n        _1985 = _1956.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _1985 = _1978;\n    }\n    float3 _1986;\n    if (_1985)\n    {\n        _1986 = (_1956.xyz / _1956.w.xxx) * _735_gi_p.x;\n    }\n    else\n    {\n        _1986 = 0.0f.xxx;\n    }\n    return _1986;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _182 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_182.x * 255.0f) + 0.5f) * 256.0f) + floor((_182.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0f * floor(_284 * 0.0009765625f));\n    float _297 = _294 + 1.0f;\n    float i1 = _297;\n    if (_297 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0f;\n    if (_334 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _345 = atan2(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0f)\n        {\n            _348 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875f;\n        float _367 = min((size * 10.0f) / _334, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0f * floor(_393 * 0.0009765625f));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _439 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _334)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _463 = 1.0f - (0.800000011920928955078125f * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _219 = atan2(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0f)\n    {\n        _222 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875f;\n    float _239 = min(floor(_234), 1023.0f);\n    float _246 = _239 + 1.0f;\n    float i1 = _246;\n    if (_246 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5f, 0.0f, 1.0f), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _544 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5f;\n    float2 c = float2(_548, 0.5f - _544.y);\n    bool _556 = _548 >= 0.0f;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0f;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0f;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0f;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    float2 _576 = c;\n    float2 _581 = clamp(_576, 0.001953125f.xx, 0.998046875f.xx);\n    c = _581;\n    return float3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_735_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _735_light_cookie[i];\n    float4 param_1 = _735_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _1923 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _1923.xy, 0.0f);\n    return cookie_value(param_3) * _1923.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2008 = _735_lit.y > 0.5f;\n    if (_2008)\n    {\n        float3 param = normal_tex.Sample(smp, (uv * _735_normal_uv.xy) + _735_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _2032 = fa_tex_fix(param, param_1);\n        float3 _2035 = (_2032 * 2.0f) - 1.0f.xxx;\n        float _2042 = cos(params.y);\n        float _2044 = sin(params.y);\n        n = normalize(float3((float2(_2042, _2044) * _2035.x) + ((float2(-_2044, _2042) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2035.y), max(_2035.z, 0.0500000007450580596923828125f)));\n    }\n    bool _2077 = !_2008;\n    bool _2083;\n    if (_2077)\n    {\n        _2083 = _735_lit.z > 0.5f;\n    }\n    else\n    {\n        _2083 = _2077;\n    }\n    float3 _2086;\n    if (_2083)\n    {\n        _2086 = _735_flat_ambient.xyz;\n    }\n    else\n    {\n        _2086 = _735_ambient.xyz;\n    }\n    float3 total = _2086;\n    if (_735_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _2111;\n    if (_2083)\n    {\n        _2111 = _735_lit.z < 1.5f;\n    }\n    else\n    {\n        _2111 = _2083;\n    }\n    if (_2111)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _735_light_map.xy, 0.0f).xyz * _735_light_map.z);\n    }\n    float3 l;\n    float _2237;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2148;\n        if (!_2083)\n        {\n            _2148 = float(i) >= _735_lit.x;\n        }\n        else\n        {\n            _2148 = _2083;\n        }\n        if (_2148)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            l = _735_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _2174 = _735_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_2174) / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            float3 _2193 = float3(_2174, _735_light_pos[i].z);\n            l = _2193 / max(length(_2193), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _735_light_shadow_v[i].x;\n                float param_3 = _735_light_shadow_v[i].y;\n                float2 param_4 = -_2174;\n                float param_5 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_2174;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2008)\n        {\n            _2237 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _2237 = 1.0f;\n        }\n        total += (_735_light_color[i].xyz * (att * _2237));\n    }\n    return base.xyz * total;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nfloat4 shape_color()\n{\n    float2 _2487 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _2491 = uv * _2487;\n    float _2497 = _2487.x;\n    float _2499 = _2487.y;\n    float _2501 = clamp(shape_rs.x, 0.0f, min(_2497, _2499));\n    float2 _2512 = (abs(_2491) - _2487) + _2501.xx;\n    float d = (length(max(_2512, 0.0f.xx)) + min(max(_2512.x, _2512.y), 0.0f)) - _2501;\n    float ax = params.y;\n    bool _2533 = params.y > 15.0f;\n    if (_2533)\n    {\n        ax -= 20.0f;\n    }\n    float _2544;\n    if (ax <= (-1.5f))\n    {\n        _2544 = (-2.0f) - ax;\n    }\n    else\n    {\n        _2544 = 0.0f;\n    }\n    if (_2544 > 0.0f)\n    {\n        float _2558 = _2544 * 0.5f;\n        d = abs(d + _2558) - _2558;\n    }\n    float _2566 = fwidth(d);\n    float _2567 = max(_2566, 9.9999997473787516355514526367188e-05f);\n    float _2577 = clamp(0.5f - (d / max(shape_rs.y, _2567)), 0.0f, 1.0f);\n    float _2582;\n    if (shape_rs.y > _2567)\n    {\n        _2582 = (_2577 * _2577) * (3.0f - (2.0f * _2577));\n    }\n    else\n    {\n        _2582 = _2577;\n    }\n    float4 c = color;\n    bool _2602 = (_2544 <= 0.0f) && (ax > (-0.5f));\n    if (_2602)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2617 = cos(ax);\n            float _2619 = sin(ax);\n            g = ((dot(_2491, float2(_2617, _2619)) / max((abs(_2617) * _2497) + (abs(_2619) * _2499), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_2533)\n        {\n            float4 _2662 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _2662;\n            float3 param = _2662.xyz;\n            float param_1 = xform.y;\n            float3 _2669 = fa_tex_fix(param, param_1);\n            float4 _3511 = c;\n            _3511.x = _2669.x;\n            _3511.y = _2669.y;\n            _3511.z = _2669.z;\n            c = _3511;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _2681 = scene_rgb(param_2);\n            float4 _2706 = lerp(float4(color.xyz * color.w, color.w), float4(_2681 * color2.w, color2.w), g.xxxx);\n            float _2708 = _2706.w;\n            float3 _2710;\n            if (_2708 > 9.9999997473787516355514526367188e-06f)\n            {\n                _2710 = _2706.xyz / _2708.xxx;\n            }\n            else\n            {\n                _2710 = color.xyz;\n            }\n            c = float4(_2710, _2708);\n        }\n    }\n    float4 _3520 = c;\n    _3520.w = _3520.w * _2582;\n    c = _3520;\n    if (_2602 || (shape_rs.y > 0.0f))\n    {\n        float _2751 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _2760 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _2760 + (_2751 * 0.0039215688593685626983642578125f).xxx;\n            float3 _2766 = fa_srgb_to_linear(param_4);\n            float4 _3523 = c;\n            _3523.x = _2766.x;\n            _3523.y = _2766.y;\n            _3523.z = _2766.z;\n            c = _3523;\n        }\n        else\n        {\n            float4 _2776 = c;\n            float3 _2779 = _2776.xyz + (_2751 * 0.0039215688593685626983642578125f).xxx;\n            float4 _3530 = _2776;\n            _3530.x = _2779.x;\n            _3530.y = _2779.y;\n            _3530.z = _2779.z;\n            c = _3530;\n        }\n        float4 _3535 = c;\n        _3535.w = clamp(_3535.w + ((_2751 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _3535.w)), 0.0f, 1.0f);\n        c = _3535;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _2274 = float2(_735_fx_rim_uv.x, 0.0f);\n    float4 _2276 = tex.Sample(smp, uv - _2274);\n    float _2277 = _2276.w;\n    float4 _2287 = tex.Sample(smp, uv + _2274);\n    float _2288 = _2287.w;\n    float2 _2296 = float2(0.0f, _735_fx_rim_uv.y);\n    float4 _2298 = tex.Sample(smp, uv - _2296);\n    float _2299 = _2298.w;\n    float4 _2309 = tex.Sample(smp, uv + _2296);\n    float _2310 = _2309.w;\n    float _2325 = _2277 - _2288;\n    float _2328 = _2310 - _2299;\n    float _2338 = cos(params.y);\n    float _2340 = sin(params.y);\n    float2 _2366 = ((float2(_2338, _2340) * _2325) + ((float2(-_2340, _2338) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _2328)) / max(length(float2(_2325, _2328)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _735_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_735_light_pos[i].w < 0.0f)\n        {\n            to_l = _735_light_pos[i].xy / max(length(_735_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _2412 = _735_light_pos[i].xy - world_xy;\n            float _2415 = length(_2412);\n            att = pow(clamp(1.0f - (_2415 / max(_735_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _735_light_color[i].w);\n            to_l = _2412 / max(_2415, 9.9999997473787516355514526367188e-05f).xx;\n            if (_735_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _735_light_shadow_v[i].x;\n                float param_1 = _735_light_shadow_v[i].y;\n                float2 param_2 = -_2412;\n                float param_3 = _735_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_2412;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_735_light_color[i].xyz * (att * max(dot(_2366, to_l), 0.0f)));\n    }\n    return (sum * _735_fx_rim.xyz) * (a0 * (1.0f - min(min(_2277, _2288), min(_2299, _2310))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _741 = gl_FragCoord.xy * _735_fa_target.xy;\n    float _745 = _741.y;\n    return float2(_741.x, lerp(_745, 1.0f - _745, _735_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5f;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    QuadInput _3411 = { uv, color, world_xy, fa_screen_uv(), _735_fa_time.x, base_mode, 0.0f.xxxx, _795 };\n    return _3411;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _838 = p.x >= lo.x;\n    bool _846;\n    if (_838)\n    {\n        _846 = p.y >= lo.y;\n    }\n    else\n    {\n        _846 = _838;\n    }\n    bool _854;\n    if (_846)\n    {\n        _854 = p.x <= hi.x;\n    }\n    else\n    {\n        _854 = _846;\n    }\n    bool _862;\n    if (_854)\n    {\n        _862 = p.y <= hi.y;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    return _862 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1038 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1048 = _1038 + dot(_1038, _1038.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1048.x + _1048.y) * _1048.z);\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1062 = floor(p);\n    float2 _1065 = frac(p);\n    float2 _1073 = (_1065 * _1065) * (3.0f.xx - (_1065 * 2.0f));\n    float2 param = _1062;\n    float2 param_1 = _1062 + float2(1.0f, 0.0f);\n    float _1084 = _1073.x;\n    float2 param_2 = _1062 + float2(0.0f, 1.0f);\n    float2 param_3 = _1062 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1084), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1084), _1073.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _871 = float((i % 3) - 1);\n    float2 d = float2(_871, float((i / 3) - 1));\n    bool _879 = _871 != 0.0f;\n    bool _885;\n    if (_879)\n    {\n        _885 = d.y != 0.0f;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    if (_885 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _948;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _914 = (w * float(k)) * 0.3333333432674407958984375f;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _914;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _914) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _946 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _948 = min(m, _946);\n            }\n            else\n            {\n                _948 = max(m, _946);\n            }\n            m = _948;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius)\n{\n    float s = 0.0f;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _981 = (radius * float(k)) * 0.16666667163372039794921875f;\n        float _987 = 1.0f - (float(k - 1) * 0.16666667163372039794921875f);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _981) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_987 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    int _1132 = int(fa_fx_v + 0.5f);\n    int t = _1132;\n    int param = _1132;\n    float4 _1136 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1141 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1146 = fa_fx_texel(param_2);\n    t += 3;\n    int _1153 = int(_1136.x + 0.5f);\n    float2 _1156 = _1146.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1161 = _1141.xy;\n    float2 lo = _1161;\n    float2 _1164 = _1141.zw;\n    float2 hi = _1164;\n    if (_1136.y > 0.5f)\n    {\n        float2 _1179 = floor(((uv - _1161) / _1164) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1179;\n        float2 _1186 = _1161 + (_1179 * _1164);\n        lo = _1186;\n        hi = _1186 + _1146.zw;\n    }\n    float2 _1201 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _1206 = _1156 * 0.00999999977648258209228515625f;\n    float2 _1207 = lo - _1206;\n    float2 _1212 = hi + _1206;\n    float4 outl_a = 0.0f.xxxx;\n    float4 outl_b = 0.0f.xxxx;\n    float4 inner_a = 0.0f.xxxx;\n    float4 inner_b = 0.0f.xxxx;\n    float4 flash_a = 0.0f.xxxx;\n    float4 shine_a = 0.0f.xxxx;\n    float4 shine_b = 0.0f.xxxx;\n    float4 glow_a = 0.0f.xxxx;\n    float4 glow_b = 0.0f.xxxx;\n    float4 dis_a = 0.0f.xxxx;\n    float4 dis_b = 0.0f.xxxx;\n    float4 burn_a = 0.0f.xxxx;\n    float4 burn_b = 0.0f.xxxx;\n    float4 burn_c = 0.0f.xxxx;\n    float4 shad_a = 0.0f.xxxx;\n    float4 shad_b = 0.0f.xxxx;\n    bool _1233 = (_1153 & 1) != 0;\n    if (_1233)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1247 = (_1153 & 2) != 0;\n    if (_1247)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1261 = (_1153 & 4) != 0;\n    if (_1261)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1272 = (_1153 & 8) != 0;\n    if (_1272)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1286 = (_1153 & 16) != 0;\n    if (_1286)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1301 = (_1153 & 32) != 0;\n    if (_1301)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1316 = (_1153 & 64) != 0;\n    if (_1316)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1335 = (_1153 & 128) != 0;\n    if (_1335)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1352 = uv.x >= _1207.x;\n    bool _1360;\n    if (_1352)\n    {\n        _1360 = uv.y >= _1207.y;\n    }\n    else\n    {\n        _1360 = _1352;\n    }\n    bool _1368;\n    if (_1360)\n    {\n        _1368 = uv.x <= _1212.x;\n    }\n    else\n    {\n        _1368 = _1360;\n    }\n    bool _1376;\n    if (_1368)\n    {\n        _1376 = uv.y <= _1212.y;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    float _1379;\n    if (_1376)\n    {\n        _1379 = c.w;\n    }\n    else\n    {\n        _1379 = 0.0f;\n    }\n    float alpha = _1379;\n    float3 rgb = c.xyz;\n    float2 param_19 = uv;\n    float2 param_20 = _1207;\n    float2 param_21 = _1212;\n    float _1396 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((_1153 & 96) != 0)\n    {\n        float2 param_22 = (floor(abs(uv - lo) / _1156) / max(_1136.z, 0.5f).xx) + (cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1301)\n    {\n        float _1438 = lerp(-dis_b.x, 1.0f, dis_a.w);\n        float _1445 = smoothstep(_1438, _1438 + 0.0199999995529651641845703125f, n);\n        float _1449 = _1438 + dis_b.x;\n        alpha *= _1445;\n        float3 param_23 = dis_a.xyz;\n        float3 _1469 = scene_rgb(param_23);\n        rgb = lerp(rgb, _1469, (((1.0f - smoothstep(_1449, _1449 + 0.0199999995529651641845703125f, n)) * _1445) * dis_b.y).xxx);\n        fade *= (1.0f - dis_a.w);\n    }\n    if (_1316)\n    {\n        float _1508 = ((dot(_1201 - 0.5f.xx, burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _1519 = lerp((-0.1500000059604644775390625f) - burn_c.x, 1.14999997615814208984375f, burn_a.w);\n        float _1525 = smoothstep(_1519, _1519 + 0.0199999995529651641845703125f, _1508);\n        float _1529 = _1519 + burn_c.x;\n        alpha *= _1525;\n        float3 _1569 = rgb;\n        float3 param_24 = burn_b.xyz;\n        float3 _1573 = scene_rgb(param_24);\n        float3 _1576 = lerp(_1569, _1573, ((((1.0f - smoothstep(_1529, _1529 + max(2.0f * burn_c.x, 0.00999999977648258209228515625f), _1508)) * _1525) * burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, burn_a.w)).xxx);\n        rgb = _1576;\n        float3 param_25 = burn_a.xyz;\n        float3 _1581 = scene_rgb(param_25);\n        rgb = lerp(_1576, _1581, (((1.0f - smoothstep(_1529, _1529 + 0.0199999995529651641845703125f, _1508)) * _1525) * burn_c.w).xxx);\n        fade *= (1.0f - burn_a.w);\n    }\n    if (_1247)\n    {\n        float2 param_26 = uv;\n        float2 param_27 = _1207;\n        float2 param_28 = _1212;\n        float2 param_29 = _1156;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        float3 param_32 = inner_a.xyz;\n        float3 _1614 = scene_rgb(param_32);\n        rgb = lerp(rgb, _1614, ((_1396 * (1.0f - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w).xxx);\n    }\n    if (_1261)\n    {\n        float3 param_33 = flash_a.xyz;\n        float3 _1633 = scene_rgb(param_33);\n        rgb = lerp(rgb, _1633, flash_a.w.xxx);\n    }\n    if (_1272)\n    {\n        float _1666 = max(shine_b.y, 0.001000000047497451305389404296875f);\n        float _1672 = 0.5f * _1666;\n        float3 param_34 = shine_a.xyz;\n        float3 _1690 = scene_rgb(param_34);\n        rgb = lerp(rgb, _1690, ((1.0f - smoothstep(0.0f, _1672, abs(((dot(_1201 - 0.5f.xx, shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _1666, 1.0f + _1672, shine_b.x)))) * shine_a.w).xxx);\n    }\n    float _1701 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if (_1335)\n    {\n        float2 _1719 = uv - (shad_b.xy * _1156);\n        float2 param_35 = _1719;\n        float2 param_36 = _1207;\n        float2 param_37 = _1212;\n        float s = 2.0f * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0f;\n            float2 param_40 = _1719 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1156);\n            float2 param_41 = _1207;\n            float2 param_42 = _1212;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1769 = ((s * 0.100000001490116119384765625f) * shad_a.w) * _1701;\n        float3 param_43 = shad_a.xyz;\n        float3 _1773 = scene_rgb(param_43);\n        acc = float4(_1773 * _1769, _1769);\n    }\n    if (_1286)\n    {\n        float2 param_44 = uv;\n        float2 param_45 = _1207;\n        float2 param_46 = _1212;\n        float2 param_47 = _1156;\n        float param_48 = glow_b.x;\n        float _1804 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0f, 1.0f) * _1701;\n        float3 param_49 = glow_a.xyz;\n        float3 _1808 = scene_rgb(param_49);\n        acc = float4(_1808 * _1804, _1804) + (acc * (1.0f - _1804));\n    }\n    if (_1233)\n    {\n        float2 param_50 = uv;\n        float2 param_51 = _1207;\n        float2 param_52 = _1212;\n        float2 param_53 = _1156;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1848 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0f - _1396)) * outl_a.w) * _1701;\n        float3 param_56 = outl_a.xyz;\n        float3 _1852 = scene_rgb(param_56);\n        acc = float4(_1852 * _1848, _1848) + (acc * (1.0f - _1848));\n    }\n    float4 _1873 = acc;\n    float4 _1877 = float4(rgb * alpha, alpha) + (_1873 * (1.0f - alpha));\n    acc = _1877;\n    float3 _1882;\n    if (_1877.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _1882 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _1882 = rgb;\n    }\n    return float4(_1882, acc.w);\n}\n\nvoid frag_main()\n{\n    float mode = params.x;\n    bool _2806 = params.x > 31.5f;\n    if (_2806)\n    {\n        mode -= 32.0f;\n    }\n    float _2814 = mode;\n    bool _2816 = _2814 > 15.5f;\n    if (_2816)\n    {\n        mode -= 16.0f;\n    }\n    float _2824 = mode;\n    bool _2826 = _2824 > 7.5f;\n    if (_2826)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        float2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2816)\n        {\n            float4 param_1 = frag_color;\n            float param_2 = 5.0f;\n            frag_color = float4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_2816)\n            {\n                float4 param_3 = frag_color;\n                float param_4 = 5.0f;\n                frag_color = float4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float2 param_5 = uv;\n                float4 _2888 = tex_color(param_5);\n                float4 _2890 = _2888 * color;\n                float4 param_6 = _2890;\n                float param_7 = mode;\n                float _2897 = _2890.w;\n                frag_color = float4(lit_color(param_6, param_7), _2897);\n                if (_735_fx_rim.w > 0.5f)\n                {\n                    float param_8 = _2897;\n                    float param_9 = mode;\n                    float4 _2913 = frag_color;\n                    float3 _2915 = _2913.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2915.x;\n                    frag_color.y = _2915.y;\n                    frag_color.z = _2915.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _2945 = length(uv);\n                    float _2948 = fwidth(_2945);\n                    float _2949 = max(_2948, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _2945) / _2949) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _2945) / _2949) + 0.5f, 0.0f, 1.0f) * clamp(((_2945 - params.y) / _2949) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _2989 = clamp(1.0f - _2945, 0.0f, 1.0f);\n                            cov = (_2989 * _2989) * (3.0f - (2.0f * _2989));\n                        }\n                    }\n                    float3 _2998;\n                    if (_2816)\n                    {\n                        float4 param_10 = color;\n                        float param_11 = 5.0f;\n                        _2998 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _2998 = color.xyz;\n                    }\n                    frag_color = float4(_2998, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_735_fx_emit.w > 0.5f)\n    {\n        float3 e = _735_fx_emit.xyz;\n        if (_735_fx_emit.w > 1.5f)\n        {\n            float3 param_12 = fx_emissive_tex.Sample(smp, (uv * _735_fx_emit_uv.xy) + _735_fx_emit_uv.zw).xyz;\n            float param_13 = _735_fx_emit.w - 2.0f;\n            float3 _3053 = fa_tex_fix(param_12, param_13);\n            e *= _3053;\n        }\n        float4 _3057 = frag_color;\n        float3 _3059 = _3057.xyz + e;\n        frag_color.x = _3059.x;\n        frag_color.y = _3059.y;\n        frag_color.z = _3059.z;\n    }\n    float param_14 = mode;\n    float4 _3391 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface _3393 = { _3391 };\n    QuadSurface param_16 = _3393;\n    fragment(param_15, param_16);\n    _3391 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5f)\n    {\n        float4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2806)\n    {\n        float4 _3092 = frag_color;\n        float3 param_18 = color2.xyz;\n        float3 _3097 = scene_rgb(param_18);\n        float3 _3101 = lerp(_3092.xyz, _3097, color2.w.xxx);\n        frag_color.x = _3101.x;\n        frag_color.y = _3101.y;\n        frag_color.z = _3101.z;\n    }\n    if (_2826)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _3124 = _735_fog_col.w > 0.0f;\n    bool _3131;\n    if (!_3124)\n    {\n        _3131 = _735_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3131 = _3124;\n    }\n    if (_3131)\n    {\n        float3 _3145 = float3(world_xy, world_z) - _735_fog_eye.xyz;\n        float _3151 = dot(_3145, _735_fog_c.xyz);\n        bool _3155 = _735_fog_c.w > 0.5f;\n        float _3156;\n        if (_3155)\n        {\n            _3156 = _3151;\n        }\n        else\n        {\n            _3156 = length(_3145);\n        }\n        float _3168 = _3156 - _735_fog_b.x;\n        if (_3168 > 0.0f)\n        {\n            float _3177 = _735_fog_col.w * _3168;\n            float tau = _3177 * _3177;\n            if (_735_fog_b.y > 0.0f)\n            {\n                float _3193;\n                if (_3155)\n                {\n                    _3193 = world_xy.y - (_735_fog_c.y * _3151);\n                }\n                else\n                {\n                    _3193 = _735_fog_eye.y;\n                }\n                float _3214 = lerp(_3193, world_xy.y, clamp(_735_fog_b.x / _3156, 0.0f, 1.0f));\n                float _3218 = world_xy.y - _3214;\n                float _3223 = _3214 - _735_fog_b.z;\n                float _3228 = world_xy.y - _735_fog_b.z;\n                bool _3231 = _3223 <= 0.0f;\n                bool _3232 = !_3231;\n                bool _3238;\n                if (_3232)\n                {\n                    _3238 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3238 = _3231;\n                }\n                float _3239;\n                if (_3238)\n                {\n                    _3239 = _735_fog_b.y;\n                }\n                else\n                {\n                    _3239 = _735_fog_b.y * exp(-min(_735_fog_b.w * _3223, 80.0f));\n                }\n                bool _3266;\n                if (_3232)\n                {\n                    _3266 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3266 = _3231;\n                }\n                float _3267;\n                if (_3266)\n                {\n                    _3267 = _735_fog_b.y * _3223;\n                }\n                else\n                {\n                    _3267 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3223, 80.0f)))) / _735_fog_b.w;\n                }\n                bool _3292 = _3228 <= 0.0f;\n                bool _3299;\n                if (!_3292)\n                {\n                    _3299 = _735_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3299 = _3292;\n                }\n                float _3300;\n                if (_3299)\n                {\n                    _3300 = _735_fog_b.y * _3228;\n                }\n                else\n                {\n                    _3300 = (_735_fog_b.y * (1.0f - exp(-min(_735_fog_b.w * _3228, 80.0f)))) / _735_fog_b.w;\n                }\n                float _3327;\n                if (abs(_3218) < 0.001000000047497451305389404296875f)\n                {\n                    _3327 = _3239;\n                }\n                else\n                {\n                    _3327 = (_3300 - _3267) / _3218;\n                }\n                tau += (_3168 * max(_3327, 0.0f));\n            }\n            float4 _3350 = frag_color;\n            float3 _3358 = lerp(_3350.xyz, _735_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _3358.x;\n            frag_color.y = _3358.y;\n            frag_color.z = _3358.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _312 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _312;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nvoid frag_main()\n{\n    float4 _225 = tex.Sample(smp, uv);\n    float3 param = _225.xyz;\n    float param_1 = xform.y;\n    float3 _236 = fa_tex_fix(param, param_1);\n    frag_color = float4(_236, _225.w) * color;\n    float param_2 = 0.0f;\n    float4 _292 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _294 = { _292 };\n    QuadSurface param_4 = _294;\n    fragment(param_3, param_4);\n    _292 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
