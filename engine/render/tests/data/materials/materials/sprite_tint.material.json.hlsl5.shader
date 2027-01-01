{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "hlsl5",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _1053_lit : packoffset(c0);\n    float4 _1053_ambient : packoffset(c1);\n    float4 _1053_normal_uv : packoffset(c2);\n    float4 _1053_flat_ambient : packoffset(c3);\n    float4 _1053_light_map : packoffset(c4);\n    float4 _1053_light_pos[16] : packoffset(c5);\n    float4 _1053_light_color[16] : packoffset(c21);\n    float4 _1053_light_shadow_v[16] : packoffset(c37);\n    float4 _1053_fog_col : packoffset(c53);\n    float4 _1053_fog_b : packoffset(c54);\n    float4 _1053_fog_c : packoffset(c55);\n    float4 _1053_fog_eye : packoffset(c56);\n    float4 _1053_fa_time : packoffset(c57);\n    float4 _1053_fa_weather : packoffset(c58);\n    float4 _1053_fa_weather2 : packoffset(c59);\n    float4 _1053_fa_target : packoffset(c60);\n    float4 _1053_fx_emit : packoffset(c61);\n    float4 _1053_fx_emit_uv : packoffset(c62);\n    float4 _1053_fx_rim : packoffset(c63);\n    float4 _1053_fx_rim_uv : packoffset(c64);\n    float4 _1053_light_cookie[16] : packoffset(c65);\n    float4 _1053_light_cookie_xf[16] : packoffset(c81);\n    float4 _1053_fa_scene : packoffset(c97);\n    float4 _1053_fa_world_uv[3] : packoffset(c98);\n    float4 _1053_gi_xf : packoffset(c101);\n    float4 _1053_gi_p : packoffset(c102);\n    float4 _1053_fa_fg0 : packoffset(c103);\n    float4 _1053_fa_fg1 : packoffset(c104);\n    float4 _1053_fa_fg_rect : packoffset(c105);\n    float4 _1053_fa_fg_eye : packoffset(c106);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _1130_tint : packoffset(c0);\n};\n\nTexture2D<float4> fa_fg_tex : register(t7);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> shadow_tex : register(t3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1413 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1423 = _1413 + dot(_1413, _1413.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1423.x + _1423.y) * _1423.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1508 = int(fa_fx_v + 0.5f);\n    int t = _1508;\n    int param = _1508;\n    float4 _1512 = fa_fx_texel(param);\n    float4 h0 = _1512;\n    fa_fx_glyph = _1512.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1538 = t;\n        int _1539 = _1538 + int(h0.x - 0.5f);\n        t = _1539;\n        int param_2 = _1539;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1547 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1552 = fa_fx_texel(param_4);\n    t += 3;\n    int _1559 = int(h0.x + 0.5f);\n    fa_fx_mask = _1559;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1552.xy;\n    float2 cell = gcell;\n    float2 _1574;\n    if (fa_fx_glyph)\n    {\n        _1574 = gframe.xy;\n    }\n    else\n    {\n        _1574 = _1547.xy;\n    }\n    float2 lo = _1574;\n    float2 _1585;\n    if (fa_fx_glyph)\n    {\n        _1585 = gframe.zw;\n    }\n    else\n    {\n        _1585 = _1547.zw;\n    }\n    float2 hi = _1585;\n    if (h0.y > 0.5f)\n    {\n        float2 _1601 = _1547.xy;\n        float2 _1604 = _1547.zw;\n        float2 _1608 = floor(((uv - _1601) / _1604) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1608;\n        float2 _1615 = _1601 + (_1608 * _1604);\n        lo = _1615;\n        hi = _1615 + _1552.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1559 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1559 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1559 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1559 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1559 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1559 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1559 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1559 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1763 = (_1559 & 256) != 0;\n    if (_1763)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1559 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1787 = (_1559 & 1024) != 0;\n    if (_1787)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1799 = (_1559 & 2048) != 0;\n    if (_1799)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1811 = (_1559 & 4096) != 0;\n    if (_1811)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1559 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1559 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1559 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1559 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1890 = (_1559 & 131072) != 0;\n    if (_1890)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1559 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1919 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1799)\n        {\n            float _1933 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1938 = (lo + hi) * 0.5f;\n            p = _1938 + ((p - _1938) * float2(1.0f / _1933, _1933));\n        }\n        if (_1890)\n        {\n            float _1958;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1958 = 1.0f - _1919.y;\n            }\n            else\n            {\n                _1958 = _1919.y;\n            }\n            float _1968 = clamp(_1958, 0.0f, 1.0f);\n            float2 _4968 = p;\n            _4968.x = _4968.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1968) * _1968) * fa_fx_upp.x);\n            p = _4968;\n        }\n        if (_1787)\n        {\n            float2 _2002 = (p - lo) / fa_fx_upp;\n            float _2007 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _2011 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_2002.y * _2007) + _2011), fa_fx_wave.y * sin((_2002.x * _2007) + _2011)) * fa_fx_upp);\n        }\n        if (_1763)\n        {\n            float _2056 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_2056, fa_fx_glitch.w);\n            float2 param_34 = float2(_2056 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4977 = p;\n                _4977.x = _4977.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4977;\n            }\n        }\n        if (_1811)\n        {\n            float2 _2105 = (p - lo) / fa_fx_upp;\n            float2 _2111 = (hi - lo) / fa_fx_upp;\n            float2 _2130 = lo + ((floor((floor(_2105 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _2133 = _2105.x;\n            bool _2134 = _2133 >= 0.0f;\n            bool _2140;\n            if (_2134)\n            {\n                _2140 = _2105.y >= 0.0f;\n            }\n            else\n            {\n                _2140 = _2134;\n            }\n            bool _2148;\n            if (_2140)\n            {\n                _2148 = _2133 <= _2111.x;\n            }\n            else\n            {\n                _2148 = _2140;\n            }\n            bool _2156;\n            if (_2148)\n            {\n                _2156 = _2105.y <= _2111.y;\n            }\n            else\n            {\n                _2156 = _2148;\n            }\n            float2 _2158;\n            if (_2156)\n            {\n                float2 _2164 = fa_fx_upp * 0.5f;\n                _2158 = clamp(_2130, lo + _2164, hi - _2164);\n            }\n            else\n            {\n                _2158 = _2130;\n            }\n            p = _2158;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _985 = fa_linear_to_srgb(param);\n        c = _985;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _993 = fa_srgb_to_linear(param_1);\n            c = _993;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _2180 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _2180.x);\n    }\n    float3 param = _2180.xyz;\n    float param_1 = xform.y;\n    float3 _2194 = fa_tex_fix(param, param_1);\n    return float4(_2194, _2180.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _2206 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _2212 = _2206.x;\n    bool _2214 = p.x >= (fa_fx_lo.x - _2212);\n    bool _2225;\n    if (_2214)\n    {\n        _2225 = p.y >= (fa_fx_lo.y - _2206.y);\n    }\n    else\n    {\n        _2225 = _2214;\n    }\n    bool _2236;\n    if (_2225)\n    {\n        _2236 = p.x <= (fa_fx_hi.x + _2212);\n    }\n    else\n    {\n        _2236 = _2225;\n    }\n    bool _2247;\n    if (_2236)\n    {\n        _2247 = p.y <= (fa_fx_hi.y + _2206.y);\n    }\n    else\n    {\n        _2247 = _2236;\n    }\n    return _2247;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _1030 = fa_srgb_to_linear(param);\n        c = _1030;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2261;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _2267 = fa_linear_to_srgb(param);\n            _2261 = _2267;\n        }\n        else\n        {\n            _2261 = c;\n        }\n        float3 res = c;\n        int _2280 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2280; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2304 = fa_fx_texel(param_2);\n            float3 param_3 = _2304.xyz;\n            float3 _2319 = scene_rgb(param_3);\n            res = lerp(res, _2319, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2261, fa_fx_texel(param_1).xyz))) * _2304.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4993 = t;\n        _4993.w = 0.0f;\n        t = _4993;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2389 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2393 = fa_fx_p - _2389;\n        float2 param_2 = _2393;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2399 = fa_fx_p + _2389;\n        float2 param_3 = _2399;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2393;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4995 = tr;\n            _4995.w = 0.0f;\n            tr = _4995;\n        }\n        float2 param_5 = _2399;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4997 = tb;\n            _4997.w = 0.0f;\n            tb = _4997;\n        }\n        float _2428 = max(t.w, max(tr.w, tb.w));\n        float3 _2449;\n        if (_2428 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2449 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2428.xxx;\n        }\n        else\n        {\n            _2449 = t.xyz;\n        }\n        t = float4(_2449, _2428);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2472 = fa_fx_recolor(param_6);\n        float4 _5008 = t;\n        _5008.x = _2472.x;\n        _5008.y = _2472.y;\n        _5008.z = _2472.z;\n        t = _5008;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _1004 = tex.Sample(smp, p);\n    float3 param = _1004.xyz;\n    float param_1 = xform.y;\n    float3 _1014 = fa_tex_fix(param, param_1);\n    return float4(_1014, _1004.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2484;\n    if (fa_fx_v > 0.5f)\n    {\n        _2484 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2484 = tex_color(param);\n    }\n    return _2484;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3308 = (world_xy * _1053_gi_xf.xy) + _1053_gi_xf.zw;\n    float4 _3315 = fx_gi_tex.SampleLevel(light_smp, _3308, 0.0f);\n    float _3318 = _3308.x;\n    bool _3319 = _3318 >= 0.0f;\n    bool _3325;\n    if (_3319)\n    {\n        _3325 = _3308.y >= 0.0f;\n    }\n    else\n    {\n        _3325 = _3319;\n    }\n    bool _3331;\n    if (_3325)\n    {\n        _3331 = _3318 <= 1.0f;\n    }\n    else\n    {\n        _3331 = _3325;\n    }\n    bool _3337;\n    if (_3331)\n    {\n        _3337 = _3308.y <= 1.0f;\n    }\n    else\n    {\n        _3337 = _3331;\n    }\n    bool _3344;\n    if (_3337)\n    {\n        _3344 = _3315.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3344 = _3337;\n    }\n    float3 _3345;\n    if (_3344)\n    {\n        _3345 = (_3315.xyz / _3315.w.xxx) * _1053_gi_p.x;\n    }\n    else\n    {\n        _3345 = 0.0f.xxx;\n    }\n    return _3345;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _504 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_504.x * 255.0f) + 0.5f) * 256.0f) + floor((_504.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _601 = floor(tt);\n    float _611 = _601 - (1024.0f * floor(_601 * 0.0009765625f));\n    float _614 = _611 + 1.0f;\n    float i1 = _614;\n    if (_614 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _611;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _601);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _651 = length(d);\n    float result = 1.0f;\n    if (_651 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _662 = atan2(d.y, d.x);\n        float a = _662;\n        float _665;\n        if (_662 < 0.0f)\n        {\n            _665 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _665 = a;\n        }\n        a = _665;\n        float _675 = _665 * 162.9746551513671875f;\n        float _684 = min((size * 10.0f) / _651, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _709 = floor(_675 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _684));\n            float param = v;\n            float param_1 = _709 - (1024.0f * floor(_709 * 0.0009765625f));\n            float _723 = shadow_texel(param, param_1) * radius;\n            if (_723 < _651)\n            {\n                sum += _723;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _754 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _651)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _772 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _778 = 1.0f - (0.800000011920928955078125f * abs(_772));\n                float param_2 = v;\n                float param_3 = _675 + (_772 * _754);\n                float param_4 = _651;\n                float param_5 = radius;\n                acc += (_778 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _778;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _525 = length(d);\n    if (_525 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _536 = atan2(d.y, d.x);\n    float a = _536;\n    float _539;\n    if (_536 < 0.0f)\n    {\n        _539 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _539 = a;\n    }\n    a = _539;\n    float _551 = _539 * 162.9746551513671875f;\n    float _556 = min(floor(_551), 1023.0f);\n    float _563 = _556 + 1.0f;\n    float i1 = _563;\n    if (_563 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _556;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _525) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _525) + 0.5f, 0.0f, 1.0f), _551 - _556);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _858 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _862 = _858.x + 0.5f;\n    float2 c = float2(_862, 0.5f - _858.y);\n    bool _870 = _862 >= 0.0f;\n    bool _876;\n    if (_870)\n    {\n        _876 = c.x <= 1.0f;\n    }\n    else\n    {\n        _876 = _870;\n    }\n    bool _882;\n    if (_876)\n    {\n        _882 = c.y >= 0.0f;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y <= 1.0f;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    float2 _890 = c;\n    float2 _895 = clamp(_890, 0.001953125f.xx, 0.998046875f.xx);\n    c = _895;\n    return float3(cell.x + (_895.x * cell.w), cell.y + (_895.y * cell.z), float(_888));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_1053_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _1053_light_cookie[i];\n    float4 param_1 = _1053_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3282 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3282.xy, 0.0f);\n    return cookie_value(param_3) * _3282.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3367 = _1053_lit.y > 0.5f;\n    if (_3367)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _1053_normal_uv.xy) + _1053_normal_uv.zw, fa_fx_ddx * _1053_normal_uv.xy, fa_fx_ddy * _1053_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3403 = fa_tex_fix(param, param_1);\n        float3 _3406 = (_3403 * 2.0f) - 1.0f.xxx;\n        float _3413 = cos(params.y);\n        float _3415 = sin(params.y);\n        n = normalize(float3((float2(_3413, _3415) * _3406.x) + ((float2(-_3415, _3413) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3406.y), max(_3406.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3448 = !_3367;\n    bool _3454;\n    if (_3448)\n    {\n        _3454 = _1053_lit.z > 0.5f;\n    }\n    else\n    {\n        _3454 = _3448;\n    }\n    float3 _3457;\n    if (_3454)\n    {\n        _3457 = _1053_flat_ambient.xyz;\n    }\n    else\n    {\n        _3457 = _1053_ambient.xyz;\n    }\n    float3 total = _3457;\n    if (_1053_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3482;\n    if (_3454)\n    {\n        _3482 = _1053_lit.z < 1.5f;\n    }\n    else\n    {\n        _3482 = _3454;\n    }\n    if (_3482)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _1053_light_map.xy, 0.0f).xyz * _1053_light_map.z);\n    }\n    float3 l;\n    float _3608;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3519;\n        if (!_3454)\n        {\n            _3519 = float(i) >= _1053_lit.x;\n        }\n        else\n        {\n            _3519 = _3454;\n        }\n        if (_3519)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1053_light_pos[i].w < 0.0f)\n        {\n            l = _1053_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3545 = _1053_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3545) / max(_1053_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1053_light_color[i].w);\n            float3 _3564 = float3(_3545, _1053_light_pos[i].z);\n            l = _3564 / max(length(_3564), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_1053_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _1053_light_shadow_v[i].x;\n                float param_3 = _1053_light_shadow_v[i].y;\n                float2 param_4 = -_3545;\n                float param_5 = _1053_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3545;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3367)\n        {\n            _3608 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3608 = 1.0f;\n        }\n        total += (_1053_light_color[i].xyz * (att * _3608));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3867 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3871 = uv * _3867;\n    float _3877 = _3867.x;\n    float _3879 = _3867.y;\n    float _3881 = clamp(shape_rs.x, 0.0f, min(_3877, _3879));\n    float2 _3892 = (abs(_3871) - _3867) + _3881.xx;\n    float d = (length(max(_3892, 0.0f.xx)) + min(max(_3892.x, _3892.y), 0.0f)) - _3881;\n    float ax = params.y;\n    bool _3913 = params.y > 15.0f;\n    if (_3913)\n    {\n        ax -= 20.0f;\n    }\n    float _3924;\n    if (ax <= (-1.5f))\n    {\n        _3924 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3924 = 0.0f;\n    }\n    if (_3924 > 0.0f)\n    {\n        float _3938 = _3924 * 0.5f;\n        d = abs(d + _3938) - _3938;\n    }\n    float _3946 = fwidth(d);\n    float _3947 = max(_3946, 9.9999997473787516355514526367188e-05f);\n    float _3957 = clamp(0.5f - (d / max(shape_rs.y, _3947)), 0.0f, 1.0f);\n    float _3962;\n    if (shape_rs.y > _3947)\n    {\n        _3962 = (_3957 * _3957) * (3.0f - (2.0f * _3957));\n    }\n    else\n    {\n        _3962 = _3957;\n    }\n    float4 c = color;\n    bool _3982 = (_3924 <= 0.0f) && (ax > (-0.5f));\n    if (_3982)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3996 = cos(ax);\n            float _3998 = sin(ax);\n            g = ((dot(_3871, float2(_3996, _3998)) / max((abs(_3996) * _3877) + (abs(_3998) * _3879), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3913)\n        {\n            float4 _4041 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _4041;\n            float3 param = _4041.xyz;\n            float param_1 = xform.y;\n            float3 _4048 = fa_tex_fix(param, param_1);\n            float4 _5073 = c;\n            _5073.x = _4048.x;\n            _5073.y = _4048.y;\n            _5073.z = _4048.z;\n            c = _5073;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _4060 = scene_rgb(param_2);\n            float4 _4085 = lerp(float4(color.xyz * color.w, color.w), float4(_4060 * color2.w, color2.w), g.xxxx);\n            float _4087 = _4085.w;\n            float3 _4089;\n            if (_4087 > 9.9999997473787516355514526367188e-06f)\n            {\n                _4089 = _4085.xyz / _4087.xxx;\n            }\n            else\n            {\n                _4089 = color.xyz;\n            }\n            c = float4(_4089, _4087);\n        }\n    }\n    float4 _5082 = c;\n    _5082.w = _5082.w * _3962;\n    c = _5082;\n    if (_3982 || (shape_rs.y > 0.0f))\n    {\n        float _4134 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1053_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _4143 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _4143 + (_4134 * 0.0039215688593685626983642578125f).xxx;\n            float3 _4149 = fa_srgb_to_linear(param_4);\n            float4 _5085 = c;\n            _5085.x = _4149.x;\n            _5085.y = _4149.y;\n            _5085.z = _4149.z;\n            c = _5085;\n        }\n        else\n        {\n            float4 _4159 = c;\n            float3 _4162 = _4159.xyz + (_4134 * 0.0039215688593685626983642578125f).xxx;\n            float4 _5092 = _4159;\n            _5092.x = _4162.x;\n            _5092.y = _4162.y;\n            _5092.z = _4162.z;\n            c = _5092;\n        }\n        float4 _5097 = c;\n        _5097.w = clamp(_5097.w + ((_4134 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _5097.w)), 0.0f, 1.0f);\n        c = _5097;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3645 = float2(_1053_fx_rim_uv.x, 0.0f);\n    float4 _3649 = tex.SampleGrad(smp, fa_fx_p - _3645, fa_fx_ddx, fa_fx_ddy);\n    float _3650 = _3649.w;\n    float4 _3662 = tex.SampleGrad(smp, fa_fx_p + _3645, fa_fx_ddx, fa_fx_ddy);\n    float _3663 = _3662.w;\n    float2 _3671 = float2(0.0f, _1053_fx_rim_uv.y);\n    float4 _3675 = tex.SampleGrad(smp, fa_fx_p - _3671, fa_fx_ddx, fa_fx_ddy);\n    float _3676 = _3675.w;\n    float4 _3688 = tex.SampleGrad(smp, fa_fx_p + _3671, fa_fx_ddx, fa_fx_ddy);\n    float _3689 = _3688.w;\n    float _3704 = _3650 - _3663;\n    float _3707 = _3689 - _3676;\n    float _3717 = cos(params.y);\n    float _3719 = sin(params.y);\n    float2 _3745 = ((float2(_3717, _3719) * _3704) + ((float2(-_3719, _3717) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3707)) / max(length(float2(_3704, _3707)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _1053_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1053_light_pos[i].w < 0.0f)\n        {\n            to_l = _1053_light_pos[i].xy / max(length(_1053_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3791 = _1053_light_pos[i].xy - world_xy;\n            float _3794 = length(_3791);\n            att = pow(clamp(1.0f - (_3794 / max(_1053_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1053_light_color[i].w);\n            to_l = _3791 / max(_3794, 9.9999997473787516355514526367188e-05f).xx;\n            if (_1053_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _1053_light_shadow_v[i].x;\n                float param_1 = _1053_light_shadow_v[i].y;\n                float2 param_2 = -_3791;\n                float param_3 = _1053_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3791;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_1053_light_color[i].xyz * (att * max(dot(_3745, to_l), 0.0f)));\n    }\n    return (sum * _1053_fx_rim.xyz) * (a0 * (1.0f - min(min(_3650, _3663), min(_3676, _3689))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _1064 = (gl_FragCoord.xy - float2(_1053_fa_target.w, 0.0f)) * _1053_fa_target.xy;\n    float _1068 = _1064.y;\n    return float2(_1064.x, lerp(_1068, 1.0f - _1068, _1053_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1104 = base_mode < 0.5f;\n    bool _1115;\n    if (!_1104)\n    {\n        _1115 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _1115 = _1104;\n    }\n    float _1116;\n    if (_1115)\n    {\n        _1116 = shape_half.x;\n    }\n    else\n    {\n        _1116 = 0.0f;\n    }\n    QuadInput _4918 = { uv, color, world_xy, fa_screen_uv(), _1053_fa_time.x, base_mode, 0.0f.xxxx, _1116 };\n    return _4918;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _1036 = scene_rgb(param);\n    return _1036;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = _1130_tint.xyz;\n    float4 _1137 = s.color;\n    float3 _1139 = _1137.xyz * fa_scene_rgb(param);\n    s.color.x = _1139.x;\n    s.color.y = _1139.y;\n    s.color.z = _1139.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _1170 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _1175;\n    if (fa_fx_glyph)\n    {\n        _1175 = _1170.x;\n    }\n    else\n    {\n        _1175 = _1170.w;\n    }\n    bool _1188 = p.x >= lo.x;\n    bool _1196;\n    if (_1188)\n    {\n        _1196 = p.y >= lo.y;\n    }\n    else\n    {\n        _1196 = _1188;\n    }\n    bool _1204;\n    if (_1196)\n    {\n        _1204 = p.x <= hi.x;\n    }\n    else\n    {\n        _1204 = _1196;\n    }\n    bool _1212;\n    if (_1204)\n    {\n        _1212 = p.y <= hi.y;\n    }\n    else\n    {\n        _1212 = _1204;\n    }\n    return _1212 ? _1175 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1437 = floor(p);\n    float2 _1440 = frac(p);\n    float2 _1449 = (_1440 * _1440) * (3.0f.xx - (_1440 * 2.0f));\n    float2 param = _1437;\n    float2 param_1 = _1437 + float2(1.0f, 0.0f);\n    float _1460 = _1449.x;\n    float2 param_2 = _1437 + float2(0.0f, 1.0f);\n    float2 param_3 = _1437 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1460), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1460), _1449.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _1221 = float((i % 3) - 1);\n    float2 d = float2(_1221, float((i / 3) - 1));\n    bool _1229 = _1221 != 0.0f;\n    bool _1235;\n    if (_1229)\n    {\n        _1235 = d.y != 0.0f;\n    }\n    else\n    {\n        _1235 = _1229;\n    }\n    if (_1235 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1265;\n    float _1317;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _1265 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1265 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1265;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1265) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1315 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1317 = min(m, _1315);\n            }\n            else\n            {\n                _1317 = max(m, _1315);\n            }\n            m = _1317;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1338 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1354 = (radius * float(k)) / _1338;\n        float _1361 = 1.0f - (float(k - 1) / _1338);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1354) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1361 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1338 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2508 = fa_fx_p - fa_fx_lo;\n    float2 _2513 = _2508 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2517 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2518 = fa_fx_lo - _2517;\n    float2 _2523 = fa_fx_hi + _2517;\n    bool _2529 = fa_fx_p.x >= _2518.x;\n    bool _2537;\n    if (_2529)\n    {\n        _2537 = fa_fx_p.y >= _2518.y;\n    }\n    else\n    {\n        _2537 = _2529;\n    }\n    bool _2545;\n    if (_2537)\n    {\n        _2545 = fa_fx_p.x <= _2523.x;\n    }\n    else\n    {\n        _2545 = _2537;\n    }\n    bool _2553;\n    if (_2545)\n    {\n        _2553 = fa_fx_p.y <= _2523.y;\n    }\n    else\n    {\n        _2553 = _2545;\n    }\n    bool inside = _2553;\n    bool _2555 = !_2553;\n    bool _2561;\n    if (_2555)\n    {\n        _2561 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2561 = _2555;\n    }\n    if (_2561)\n    {\n        float2 _2568 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2568;\n        bool _2573 = fa_fx_in(param);\n        bool _2582;\n        if (!_2573)\n        {\n            float2 param_1 = fa_fx_p + _2568;\n            _2582 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2582 = _2573;\n        }\n        inside = _2582;\n    }\n    float _2585;\n    if (inside)\n    {\n        _2585 = c.w;\n    }\n    else\n    {\n        _2585 = 0.0f;\n    }\n    float alpha = _2585;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2518;\n    float2 param_4 = _2523;\n    float _2602 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2508) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2645 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2652 = smoothstep(_2645, _2645 + 0.0199999995529651641845703125f, n);\n        float _2656 = _2645 + fa_fx_dis_b.x;\n        alpha *= _2652;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2676 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2676, (((1.0f - smoothstep(_2656, _2656 + 0.0199999995529651641845703125f, n)) * _2652) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2715 = ((dot(_2513 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2726 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2732 = smoothstep(_2726, _2726 + 0.0199999995529651641845703125f, _2715);\n        float _2736 = _2726 + fa_fx_burn_c.x;\n        alpha *= _2732;\n        float3 _2776 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2780 = scene_rgb(param_7);\n        float3 _2783 = lerp(_2776, _2780, ((((1.0f - smoothstep(_2736, _2736 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2715)) * _2732) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2783;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2788 = scene_rgb(param_8);\n        rgb = lerp(_2783, _2788, (((1.0f - smoothstep(_2736, _2736 + 0.0199999995529651641845703125f, _2715)) * _2732) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2809 = cos(fa_fx_grad_b.w);\n            float _2812 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2513 - 0.5f.xx, float2(_2809, _2812)) / ((abs(_2809) + abs(_2812)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2840 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2840, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2875 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2891 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2891 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2875))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2875), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2518;\n            float2 param_14 = _2523;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2950 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2950, ((_2602 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2969 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2969, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3002 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _3007 = 0.5f * _3002;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _3025 = scene_rgb(param_21);\n            rgb = lerp(rgb, _3025, ((1.0f - smoothstep(0.0f, _3007, abs(((dot(_2513 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _3002, 1.0f + _3007, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _3041 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3059 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _3063 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _3063;\n            float2 param_23 = _2518;\n            float2 param_24 = _2523;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3059; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _3063 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2518;\n                float2 param_29 = _2523;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3115 = ((s / (2.0f + float(_3059))) * fa_fx_shad_a.w) * _3041;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _3119 = scene_rgb(param_30);\n            acc = float4(_3119 * _3115, _3115);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2518;\n            float2 param_33 = _2523;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _3155 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _3041;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _3159 = scene_rgb(param_37);\n            acc = float4(_3159 * _3155, _3155) + (acc * (1.0f - _3155));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2518;\n            float2 param_40 = _2523;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _3204 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2602)) * fa_fx_outl_a.w) * _3041;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _3208 = scene_rgb(param_45);\n            acc = float4(_3208 * _3204, _3204) + (acc * (1.0f - _3204));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _3233 = acc;\n    float4 _3237 = float4(rgb * alpha, alpha) + (_3233 * (1.0f - alpha));\n    acc = _3237;\n    float3 _3241;\n    if (_3237.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _3241 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _3241 = rgb;\n    }\n    return float4(_3241, acc.w);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _203 = int(g0.w);\n    float2 _219 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _224 = int2(_219);\n    int2 _235 = min((_224 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _240 = _219 - float2(_224);\n    int2 _266 = int2((k - ((k / _203) * _203)) * int(g0.x), ((k / _203) * int(g0.y)) + int(g1.w));\n    float4 _298 = _240.x.xxxx;\n    return lerp(lerp(fa_fg_tex.Load(int3(_266 + _224, 0)), fa_fg_tex.Load(int3(_266 + int2(_235.x, _224.y), 0)), _298), lerp(fa_fg_tex.Load(int3(_266 + int2(_224.x, _235.y), 0)), fa_fg_tex.Load(int3(_266 + _235, 0)), _298), _240.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _344 = clamp(r, 0.0f, g1.y);\n    float _349;\n    if (_344 < g1.x)\n    {\n        _349 = _344 / g1.x;\n    }\n    else\n    {\n        _349 = 1.0f + (((g0.z - 1.0f) * log(_344 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _374 = g0.z - 1.0f;\n    int _376 = int(clamp(floor(_349), 0.0f, _374));\n    float _380;\n    if (_376 == 0)\n    {\n        _380 = 0.0f;\n    }\n    else\n    {\n        _380 = g1.x * exp((g1.z * float(_376 - 1)) / _374);\n    }\n    float _418 = clamp((_344 - _380) / max((g1.x * exp((g1.z * float(_376)) / _374)) - _380, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_376 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _376 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _376;\n    float2 param_7 = s;\n    float4 _444 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _447 = _444.w;\n    float _451 = max(_447 - lo.w, 0.0f);\n    float _455;\n    if (_451 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _459 = -_451;\n        _455 = (1.0f - exp(_459 * _418)) / (1.0f - exp(_459));\n    }\n    else\n    {\n        _455 = _418;\n    }\n    return float4(lerp(lo.xyz, _444.xyz, _455.xxx), exp(-lerp(lo.w, _447, _418)));\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4188 = fa_fx_v > 0.5f;\n    if (_4188)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4200 = params.x > 31.5f;\n    if (_4200)\n    {\n        mode -= 32.0f;\n    }\n    float _4208 = mode;\n    bool _4210 = _4208 > 15.5f;\n    if (_4210)\n    {\n        mode -= 16.0f;\n    }\n    float _4218 = mode;\n    bool _4220 = _4218 > 7.5f;\n    if (_4220)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4210)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_4210)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4278 = fa_fx_color();\n                float4 _4280 = _4278 * color;\n                float4 param_4 = _4280;\n                float param_5 = mode;\n                float _4287 = _4280.w;\n                frag_color = float4(lit_color(param_4, param_5), _4287);\n                if (_1053_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4287;\n                    float param_7 = mode;\n                    float4 _4303 = frag_color;\n                    float3 _4305 = _4303.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4305.x;\n                    frag_color.y = _4305.y;\n                    frag_color.z = _4305.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_4188)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4327 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4331 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4331 * _4327.xyz, color.w * _4327.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4363 = length(uv);\n                    float _4366 = fwidth(_4363);\n                    float _4367 = max(_4366, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4363) / _4367) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4363) / _4367) + 0.5f, 0.0f, 1.0f) * clamp(((_4363 - params.y) / _4367) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4407 = clamp(1.0f - _4363, 0.0f, 1.0f);\n                            cov = (_4407 * _4407) * (3.0f - (2.0f * _4407));\n                        }\n                    }\n                    float3 _4416;\n                    if (_4210)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4416 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4416 = color.xyz;\n                    }\n                    frag_color = float4(_4416, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_1053_fx_emit.w > 0.5f)\n    {\n        float3 e = _1053_fx_emit.xyz;\n        if (_1053_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _1053_fx_emit_uv.xy) + _1053_fx_emit_uv.zw, fa_fx_ddx * _1053_fx_emit_uv.xy, fa_fx_ddy * _1053_fx_emit_uv.xy).xyz;\n            float param_12 = _1053_fx_emit.w - 2.0f;\n            float3 _4480 = fa_tex_fix(param_11, param_12);\n            e *= _4480;\n        }\n        float4 _4484 = frag_color;\n        float3 _4486 = _4484.xyz + e;\n        frag_color.x = _4486.x;\n        frag_color.y = _4486.y;\n        frag_color.z = _4486.z;\n    }\n    float param_13 = mode;\n    QuadInput _4496 = fa_quad_input(param_13);\n    float4 _4898 = frag_color;\n    fa_inst_load();\n    QuadInput _4897 = { fa_fx_p, _4496.color, _4496.world_pos, _4496.screen_uv, _4496.time, _4496.mode, _4496.custom, _4496.life };\n    QuadInput param_14 = _4897;\n    QuadSurface _4900 = { _4898 };\n    QuadSurface param_15 = _4900;\n    fragment(param_14, param_15);\n    _4898 = param_15.color;\n    frag_color = param_15.color;\n    if (_4188)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4200)\n    {\n        float4 _4521 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4526 = scene_rgb(param_17);\n        float3 _4530 = lerp(_4521.xyz, _4526, color2.w.xxx);\n        frag_color.x = _4530.x;\n        frag_color.y = _4530.y;\n        frag_color.z = _4530.z;\n    }\n    if (_4220)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4553 = _1053_fog_col.w > 0.0f;\n    bool _4561;\n    if (!_4553)\n    {\n        _4561 = _1053_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4561 = _4553;\n    }\n    if (_4561)\n    {\n        float3 _4575 = float3(world_xy, world_z) - _1053_fog_eye.xyz;\n        float _4581 = dot(_4575, _1053_fog_c.xyz);\n        bool _4585 = _1053_fog_c.w > 0.5f;\n        float _4586;\n        if (_4585)\n        {\n            _4586 = _4581;\n        }\n        else\n        {\n            _4586 = length(_4575);\n        }\n        float _4598 = _4586 - _1053_fog_b.x;\n        if (_4598 > 0.0f)\n        {\n            float _4607 = _1053_fog_col.w * _4598;\n            float tau = _4607 * _4607;\n            if (_1053_fog_b.y > 0.0f)\n            {\n                float _4623;\n                if (_4585)\n                {\n                    _4623 = world_xy.y - (_1053_fog_c.y * _4581);\n                }\n                else\n                {\n                    _4623 = _1053_fog_eye.y;\n                }\n                float _4644 = lerp(_4623, world_xy.y, clamp(_1053_fog_b.x / _4586, 0.0f, 1.0f));\n                float _4648 = world_xy.y - _4644;\n                float _4653 = _4644 - _1053_fog_b.z;\n                float _4658 = world_xy.y - _1053_fog_b.z;\n                bool _4661 = _4653 <= 0.0f;\n                bool _4662 = !_4661;\n                bool _4668;\n                if (_4662)\n                {\n                    _4668 = _1053_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4668 = _4661;\n                }\n                float _4669;\n                if (_4668)\n                {\n                    _4669 = _1053_fog_b.y;\n                }\n                else\n                {\n                    _4669 = _1053_fog_b.y * exp(-min(_1053_fog_b.w * _4653, 80.0f));\n                }\n                bool _4696;\n                if (_4662)\n                {\n                    _4696 = _1053_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4696 = _4661;\n                }\n                float _4697;\n                if (_4696)\n                {\n                    _4697 = _1053_fog_b.y * _4653;\n                }\n                else\n                {\n                    _4697 = (_1053_fog_b.y * (1.0f - exp(-min(_1053_fog_b.w * _4653, 80.0f)))) / _1053_fog_b.w;\n                }\n                bool _4722 = _4658 <= 0.0f;\n                bool _4729;\n                if (!_4722)\n                {\n                    _4729 = _1053_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4729 = _4722;\n                }\n                float _4730;\n                if (_4729)\n                {\n                    _4730 = _1053_fog_b.y * _4658;\n                }\n                else\n                {\n                    _4730 = (_1053_fog_b.y * (1.0f - exp(-min(_1053_fog_b.w * _4658, 80.0f)))) / _1053_fog_b.w;\n                }\n                float _4757;\n                if (abs(_4648) < 0.001000000047497451305389404296875f)\n                {\n                    _4757 = _4669;\n                }\n                else\n                {\n                    _4757 = (_4730 - _4697) / _4648;\n                }\n                tau += (_4598 * max(_4757, 0.0f));\n            }\n            float4 _4780 = frag_color;\n            float3 _4788 = lerp(_4780.xyz, _1053_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4788.x;\n            frag_color.y = _4788.y;\n            frag_color.z = _4788.z;\n        }\n    }\n    if (_1053_fa_fg0.x > 0.0f)\n    {\n        float4 param_18 = _1053_fa_fg0;\n        float4 param_19 = _1053_fa_fg1;\n        float2 param_20 = (gl_FragCoord.xy - _1053_fa_fg_rect.xy) * _1053_fa_fg_rect.zw;\n        float param_21 = length(float3(world_xy, world_z) - _1053_fa_fg_eye.xyz);\n        float4 _4835 = fa_fog_read(param_18, param_19, param_20, param_21);\n        float3 _4840;\n        if (_1053_fa_fg_eye.w < 0.5f)\n        {\n            _4840 = _4835.xyz;\n        }\n        else\n        {\n            float3 _4849;\n            if (_1053_fa_fg_eye.w < 1.5f)\n            {\n                _4849 = 0.0f.xxx;\n            }\n            else\n            {\n                _4849 = (1.0f - _4835.w).xxx;\n            }\n            _4840 = _4849;\n        }\n        float4 _4859 = frag_color;\n        float3 _4865 = (_4859.xyz * _4835.w) + _4840;\n        frag_color.x = _4865.x;\n        frag_color.y = _4865.y;\n        frag_color.z = _4865.z;\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1053",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1130",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
            "sampler_type": "nonfiltering",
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
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11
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
            "name": "fa_fg_tex_shadow_smp",
            "view_name": "fa_fg_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 24,
            "sampler_slot": 2
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _157_lit : packoffset(c0);\n    float4 _157_ambient : packoffset(c1);\n    float4 _157_normal_uv : packoffset(c2);\n    float4 _157_flat_ambient : packoffset(c3);\n    float4 _157_light_map : packoffset(c4);\n    float4 _157_light_pos[16] : packoffset(c5);\n    float4 _157_light_color[16] : packoffset(c21);\n    float4 _157_light_shadow_v[16] : packoffset(c37);\n    float4 _157_fog_col : packoffset(c53);\n    float4 _157_fog_b : packoffset(c54);\n    float4 _157_fog_c : packoffset(c55);\n    float4 _157_fog_eye : packoffset(c56);\n    float4 _157_fa_time : packoffset(c57);\n    float4 _157_fa_weather : packoffset(c58);\n    float4 _157_fa_weather2 : packoffset(c59);\n    float4 _157_fa_target : packoffset(c60);\n    float4 _157_fx_emit : packoffset(c61);\n    float4 _157_fx_emit_uv : packoffset(c62);\n    float4 _157_fx_rim : packoffset(c63);\n    float4 _157_fx_rim_uv : packoffset(c64);\n    float4 _157_light_cookie[16] : packoffset(c65);\n    float4 _157_light_cookie_xf[16] : packoffset(c81);\n    float4 _157_fa_scene : packoffset(c97);\n    float4 _157_fa_world_uv[3] : packoffset(c98);\n    float4 _157_gi_xf : packoffset(c101);\n    float4 _157_gi_p : packoffset(c102);\n    float4 _157_fa_fg0 : packoffset(c103);\n    float4 _157_fa_fg1 : packoffset(c104);\n    float4 _157_fa_fg_rect : packoffset(c105);\n    float4 _157_fa_fg_eye : packoffset(c106);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _243_tint : packoffset(c0);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _169 = (gl_FragCoord.xy - float2(_157_fa_target.w, 0.0f)) * _157_fa_target.xy;\n    float _174 = _169.y;\n    return float2(_169.x, lerp(_174, 1.0f - _174, _157_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _217 = base_mode < 0.5f;\n    bool _228;\n    if (!_217)\n    {\n        _228 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _228 = _217;\n    }\n    float _229;\n    if (_228)\n    {\n        _229 = shape_half.x;\n    }\n    else\n    {\n        _229 = 0.0f;\n    }\n    QuadInput _356 = { uv, color, world_xy, fa_screen_uv(), _157_fa_time.x, base_mode, 0.0f.xxxx, _229 };\n    return _356;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = _243_tint.xyz;\n    float4 _250 = s.color;\n    float3 _252 = _250.xyz * fa_scene_rgb(param);\n    s.color.x = _252.x;\n    s.color.y = _252.y;\n    s.color.z = _252.z;\n}\n\nvoid frag_main()\n{\n    float4 _271 = tex.Sample(smp, uv);\n    float3 param = _271.xyz;\n    float param_1 = xform.y;\n    float3 _280 = fa_tex_fix(param, param_1);\n    frag_color = float4(_280, _271.w) * color;\n    float param_2 = 0.0f;\n    float4 _336 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _338 = { _336 };\n    QuadSurface param_4 = _338;\n    fragment(param_3, param_4);\n    _336 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_243",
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
