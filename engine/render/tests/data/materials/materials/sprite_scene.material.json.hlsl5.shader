{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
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
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _751_lit : packoffset(c0);\n    float4 _751_ambient : packoffset(c1);\n    float4 _751_normal_uv : packoffset(c2);\n    float4 _751_flat_ambient : packoffset(c3);\n    float4 _751_light_map : packoffset(c4);\n    float4 _751_light_pos[16] : packoffset(c5);\n    float4 _751_light_color[16] : packoffset(c21);\n    float4 _751_light_shadow_v[16] : packoffset(c37);\n    float4 _751_fog_col : packoffset(c53);\n    float4 _751_fog_b : packoffset(c54);\n    float4 _751_fog_c : packoffset(c55);\n    float4 _751_fog_eye : packoffset(c56);\n    float4 _751_fa_time : packoffset(c57);\n    float4 _751_fa_weather : packoffset(c58);\n    float4 _751_fa_weather2 : packoffset(c59);\n    float4 _751_fa_target : packoffset(c60);\n    float4 _751_fx_emit : packoffset(c61);\n    float4 _751_fx_emit_uv : packoffset(c62);\n    float4 _751_fx_rim : packoffset(c63);\n    float4 _751_fx_rim_uv : packoffset(c64);\n    float4 _751_light_cookie[16] : packoffset(c65);\n    float4 _751_light_cookie_xf[16] : packoffset(c81);\n    float4 _751_fa_scene : packoffset(c97);\n    float4 _751_fa_world_uv[3] : packoffset(c98);\n    float4 _751_gi_xf : packoffset(c101);\n    float4 _751_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _875_amount : packoffset(c0);\n    float _875_fa_pad0 : packoffset(c0.y);\n    float _875_fa_pad1 : packoffset(c0.z);\n    float _875_fa_pad2 : packoffset(c0.w);\n    float _875_dx : packoffset(c1);\n    float _875_fa_pad3 : packoffset(c1.y);\n    float _875_fa_pad4 : packoffset(c1.z);\n    float _875_fa_pad5 : packoffset(c1.w);\n    float _875_dy : packoffset(c2);\n    float _875_fa_pad6 : packoffset(c2.y);\n    float _875_fa_pad7 : packoffset(c2.z);\n    float _875_fa_pad8 : packoffset(c2.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_scene_tex : register(t7);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1168 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1178 = _1168 + dot(_1168, _1168.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1178.x + _1178.y) * _1178.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1262 = int(fa_fx_v + 0.5f);\n    int t = _1262;\n    int param = _1262;\n    float4 _1266 = fa_fx_texel(param);\n    float4 h0 = _1266;\n    fa_fx_glyph = _1266.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1292 = t;\n        int _1293 = _1292 + int(h0.x - 0.5f);\n        t = _1293;\n        int param_2 = _1293;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1301 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1306 = fa_fx_texel(param_4);\n    t += 3;\n    int _1313 = int(h0.x + 0.5f);\n    fa_fx_mask = _1313;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1306.xy;\n    float2 cell = gcell;\n    float2 _1328;\n    if (fa_fx_glyph)\n    {\n        _1328 = gframe.xy;\n    }\n    else\n    {\n        _1328 = _1301.xy;\n    }\n    float2 lo = _1328;\n    float2 _1339;\n    if (fa_fx_glyph)\n    {\n        _1339 = gframe.zw;\n    }\n    else\n    {\n        _1339 = _1301.zw;\n    }\n    float2 hi = _1339;\n    if (h0.y > 0.5f)\n    {\n        float2 _1355 = _1301.xy;\n        float2 _1358 = _1301.zw;\n        float2 _1362 = floor(((uv - _1355) / _1358) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1362;\n        float2 _1369 = _1355 + (_1362 * _1358);\n        lo = _1369;\n        hi = _1369 + _1306.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1313 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1313 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1313 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1313 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1313 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1313 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1313 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1313 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1517 = (_1313 & 256) != 0;\n    if (_1517)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1313 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1541 = (_1313 & 1024) != 0;\n    if (_1541)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1553 = (_1313 & 2048) != 0;\n    if (_1553)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1565 = (_1313 & 4096) != 0;\n    if (_1565)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1313 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1313 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1313 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1313 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1644 = (_1313 & 131072) != 0;\n    if (_1644)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1313 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1673 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1553)\n        {\n            float _1687 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1692 = (lo + hi) * 0.5f;\n            p = _1692 + ((p - _1692) * float2(1.0f / _1687, _1687));\n        }\n        if (_1644)\n        {\n            float _1712;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1712 = 1.0f - _1673.y;\n            }\n            else\n            {\n                _1712 = _1673.y;\n            }\n            float _1722 = clamp(_1712, 0.0f, 1.0f);\n            float2 _4634 = p;\n            _4634.x = _4634.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1722) * _1722) * fa_fx_upp.x);\n            p = _4634;\n        }\n        if (_1541)\n        {\n            float2 _1756 = (p - lo) / fa_fx_upp;\n            float _1761 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1765 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1756.y * _1761) + _1765), fa_fx_wave.y * sin((_1756.x * _1761) + _1765)) * fa_fx_upp);\n        }\n        if (_1517)\n        {\n            float _1810 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1810, fa_fx_glitch.w);\n            float2 param_34 = float2(_1810 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4643 = p;\n                _4643.x = _4643.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4643;\n            }\n        }\n        if (_1565)\n        {\n            float2 _1859 = (p - lo) / fa_fx_upp;\n            float2 _1865 = (hi - lo) / fa_fx_upp;\n            float2 _1884 = lo + ((floor((floor(_1859 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1887 = _1859.x;\n            bool _1888 = _1887 >= 0.0f;\n            bool _1894;\n            if (_1888)\n            {\n                _1894 = _1859.y >= 0.0f;\n            }\n            else\n            {\n                _1894 = _1888;\n            }\n            bool _1902;\n            if (_1894)\n            {\n                _1902 = _1887 <= _1865.x;\n            }\n            else\n            {\n                _1902 = _1894;\n            }\n            bool _1910;\n            if (_1902)\n            {\n                _1910 = _1859.y <= _1865.y;\n            }\n            else\n            {\n                _1910 = _1902;\n            }\n            float2 _1912;\n            if (_1910)\n            {\n                float2 _1918 = fa_fx_upp * 0.5f;\n                _1912 = clamp(_1884, lo + _1918, hi - _1918);\n            }\n            else\n            {\n                _1912 = _1884;\n            }\n            p = _1912;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1934 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1934.x);\n    }\n    float3 param = _1934.xyz;\n    float param_1 = xform.y;\n    float3 _1948 = fa_tex_fix(param, param_1);\n    return float4(_1948, _1934.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1960 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1966 = _1960.x;\n    bool _1968 = p.x >= (fa_fx_lo.x - _1966);\n    bool _1979;\n    if (_1968)\n    {\n        _1979 = p.y >= (fa_fx_lo.y - _1960.y);\n    }\n    else\n    {\n        _1979 = _1968;\n    }\n    bool _1990;\n    if (_1979)\n    {\n        _1990 = p.x <= (fa_fx_hi.x + _1966);\n    }\n    else\n    {\n        _1990 = _1979;\n    }\n    bool _2001;\n    if (_1990)\n    {\n        _2001 = p.y <= (fa_fx_hi.y + _1960.y);\n    }\n    else\n    {\n        _2001 = _1990;\n    }\n    return _2001;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2015;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _2021 = fa_linear_to_srgb(param);\n            _2015 = _2021;\n        }\n        else\n        {\n            _2015 = c;\n        }\n        float3 res = c;\n        int _2034 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2034; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2058 = fa_fx_texel(param_2);\n            float3 param_3 = _2058.xyz;\n            float3 _2073 = scene_rgb(param_3);\n            res = lerp(res, _2073, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2015, fa_fx_texel(param_1).xyz))) * _2058.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4659 = t;\n        _4659.w = 0.0f;\n        t = _4659;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2143 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2147 = fa_fx_p - _2143;\n        float2 param_2 = _2147;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2153 = fa_fx_p + _2143;\n        float2 param_3 = _2153;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2147;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4661 = tr;\n            _4661.w = 0.0f;\n            tr = _4661;\n        }\n        float2 param_5 = _2153;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4663 = tb;\n            _4663.w = 0.0f;\n            tb = _4663;\n        }\n        float _2182 = max(t.w, max(tr.w, tb.w));\n        float3 _2203;\n        if (_2182 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2203 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2182.xxx;\n        }\n        else\n        {\n            _2203 = t.xyz;\n        }\n        t = float4(_2203, _2182);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2226 = fa_fx_recolor(param_6);\n        float4 _4674 = t;\n        _4674.x = _2226.x;\n        _4674.y = _2226.y;\n        _4674.z = _2226.z;\n        t = _4674;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _712 = tex.Sample(smp, p);\n    float3 param = _712.xyz;\n    float param_1 = xform.y;\n    float3 _722 = fa_tex_fix(param, param_1);\n    return float4(_722, _712.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2238;\n    if (fa_fx_v > 0.5f)\n    {\n        _2238 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2238 = tex_color(param);\n    }\n    return _2238;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3061 = (world_xy * _751_gi_xf.xy) + _751_gi_xf.zw;\n    float4 _3068 = fx_gi_tex.SampleLevel(light_smp, _3061, 0.0f);\n    float _3071 = _3061.x;\n    bool _3072 = _3071 >= 0.0f;\n    bool _3078;\n    if (_3072)\n    {\n        _3078 = _3061.y >= 0.0f;\n    }\n    else\n    {\n        _3078 = _3072;\n    }\n    bool _3084;\n    if (_3078)\n    {\n        _3084 = _3071 <= 1.0f;\n    }\n    else\n    {\n        _3084 = _3078;\n    }\n    bool _3090;\n    if (_3084)\n    {\n        _3090 = _3061.y <= 1.0f;\n    }\n    else\n    {\n        _3090 = _3084;\n    }\n    bool _3097;\n    if (_3090)\n    {\n        _3097 = _3068.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3097 = _3090;\n    }\n    float3 _3098;\n    if (_3097)\n    {\n        _3098 = (_3068.xyz / _3068.w.xxx) * _751_gi_p.x;\n    }\n    else\n    {\n        _3098 = 0.0f.xxx;\n    }\n    return _3098;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _203 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_203.x * 255.0f) + 0.5f) * 256.0f) + floor((_203.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0f * floor(_305 * 0.0009765625f));\n    float _318 = _315 + 1.0f;\n    float i1 = _318;\n    if (_318 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0f;\n    if (_355 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _366 = atan2(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0f)\n        {\n            _369 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875f;\n        float _388 = min((size * 10.0f) / _355, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0f * floor(_414 * 0.0009765625f));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _460 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _355)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _484 = 1.0f - (0.800000011920928955078125f * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _240 = atan2(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0f)\n    {\n        _243 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875f;\n    float _260 = min(floor(_255), 1023.0f);\n    float _267 = _260 + 1.0f;\n    float i1 = _267;\n    if (_267 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5f, 0.0f, 1.0f), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _565 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5f;\n    float2 c = float2(_569, 0.5f - _565.y);\n    bool _577 = _569 >= 0.0f;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0f;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0f;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    float2 _597 = c;\n    float2 _602 = clamp(_597, 0.001953125f.xx, 0.998046875f.xx);\n    c = _602;\n    return float3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_751_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _751_light_cookie[i];\n    float4 param_1 = _751_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3036 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3036.xy, 0.0f);\n    return cookie_value(param_3) * _3036.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3120 = _751_lit.y > 0.5f;\n    if (_3120)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _751_normal_uv.xy) + _751_normal_uv.zw, fa_fx_ddx * _751_normal_uv.xy, fa_fx_ddy * _751_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3156 = fa_tex_fix(param, param_1);\n        float3 _3159 = (_3156 * 2.0f) - 1.0f.xxx;\n        float _3166 = cos(params.y);\n        float _3168 = sin(params.y);\n        n = normalize(float3((float2(_3166, _3168) * _3159.x) + ((float2(-_3168, _3166) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3159.y), max(_3159.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3201 = !_3120;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = _751_lit.z > 0.5f;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    float3 _3210;\n    if (_3207)\n    {\n        _3210 = _751_flat_ambient.xyz;\n    }\n    else\n    {\n        _3210 = _751_ambient.xyz;\n    }\n    float3 total = _3210;\n    if (_751_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3235;\n    if (_3207)\n    {\n        _3235 = _751_lit.z < 1.5f;\n    }\n    else\n    {\n        _3235 = _3207;\n    }\n    if (_3235)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _751_light_map.xy, 0.0f).xyz * _751_light_map.z);\n    }\n    float3 l;\n    float _3361;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3272;\n        if (!_3207)\n        {\n            _3272 = float(i) >= _751_lit.x;\n        }\n        else\n        {\n            _3272 = _3207;\n        }\n        if (_3272)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_751_light_pos[i].w < 0.0f)\n        {\n            l = _751_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3298 = _751_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3298) / max(_751_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _751_light_color[i].w);\n            float3 _3317 = float3(_3298, _751_light_pos[i].z);\n            l = _3317 / max(length(_3317), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_751_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _751_light_shadow_v[i].x;\n                float param_3 = _751_light_shadow_v[i].y;\n                float2 param_4 = -_3298;\n                float param_5 = _751_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3298;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3120)\n        {\n            _3361 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3361 = 1.0f;\n        }\n        total += (_751_light_color[i].xyz * (att * _3361));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3620 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3624 = uv * _3620;\n    float _3630 = _3620.x;\n    float _3632 = _3620.y;\n    float _3634 = clamp(shape_rs.x, 0.0f, min(_3630, _3632));\n    float2 _3645 = (abs(_3624) - _3620) + _3634.xx;\n    float d = (length(max(_3645, 0.0f.xx)) + min(max(_3645.x, _3645.y), 0.0f)) - _3634;\n    float ax = params.y;\n    bool _3666 = params.y > 15.0f;\n    if (_3666)\n    {\n        ax -= 20.0f;\n    }\n    float _3677;\n    if (ax <= (-1.5f))\n    {\n        _3677 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3677 = 0.0f;\n    }\n    if (_3677 > 0.0f)\n    {\n        float _3691 = _3677 * 0.5f;\n        d = abs(d + _3691) - _3691;\n    }\n    float _3699 = fwidth(d);\n    float _3700 = max(_3699, 9.9999997473787516355514526367188e-05f);\n    float _3710 = clamp(0.5f - (d / max(shape_rs.y, _3700)), 0.0f, 1.0f);\n    float _3715;\n    if (shape_rs.y > _3700)\n    {\n        _3715 = (_3710 * _3710) * (3.0f - (2.0f * _3710));\n    }\n    else\n    {\n        _3715 = _3710;\n    }\n    float4 c = color;\n    bool _3735 = (_3677 <= 0.0f) && (ax > (-0.5f));\n    if (_3735)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3749 = cos(ax);\n            float _3751 = sin(ax);\n            g = ((dot(_3624, float2(_3749, _3751)) / max((abs(_3749) * _3630) + (abs(_3751) * _3632), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3666)\n        {\n            float4 _3794 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3794;\n            float3 param = _3794.xyz;\n            float param_1 = xform.y;\n            float3 _3801 = fa_tex_fix(param, param_1);\n            float4 _4739 = c;\n            _4739.x = _3801.x;\n            _4739.y = _3801.y;\n            _4739.z = _3801.z;\n            c = _4739;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3813 = scene_rgb(param_2);\n            float4 _3838 = lerp(float4(color.xyz * color.w, color.w), float4(_3813 * color2.w, color2.w), g.xxxx);\n            float _3840 = _3838.w;\n            float3 _3842;\n            if (_3840 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3842 = _3838.xyz / _3840.xxx;\n            }\n            else\n            {\n                _3842 = color.xyz;\n            }\n            c = float4(_3842, _3840);\n        }\n    }\n    float4 _4748 = c;\n    _4748.w = _4748.w * _3715;\n    c = _4748;\n    if (_3735 || (shape_rs.y > 0.0f))\n    {\n        float _3887 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_751_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3896 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3896 + (_3887 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3902 = fa_srgb_to_linear(param_4);\n            float4 _4751 = c;\n            _4751.x = _3902.x;\n            _4751.y = _3902.y;\n            _4751.z = _3902.z;\n            c = _4751;\n        }\n        else\n        {\n            float4 _3912 = c;\n            float3 _3915 = _3912.xyz + (_3887 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4758 = _3912;\n            _4758.x = _3915.x;\n            _4758.y = _3915.y;\n            _4758.z = _3915.z;\n            c = _4758;\n        }\n        float4 _4763 = c;\n        _4763.w = clamp(_4763.w + ((_3887 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4763.w)), 0.0f, 1.0f);\n        c = _4763;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3398 = float2(_751_fx_rim_uv.x, 0.0f);\n    float4 _3402 = tex.SampleGrad(smp, fa_fx_p - _3398, fa_fx_ddx, fa_fx_ddy);\n    float _3403 = _3402.w;\n    float4 _3415 = tex.SampleGrad(smp, fa_fx_p + _3398, fa_fx_ddx, fa_fx_ddy);\n    float _3416 = _3415.w;\n    float2 _3424 = float2(0.0f, _751_fx_rim_uv.y);\n    float4 _3428 = tex.SampleGrad(smp, fa_fx_p - _3424, fa_fx_ddx, fa_fx_ddy);\n    float _3429 = _3428.w;\n    float4 _3441 = tex.SampleGrad(smp, fa_fx_p + _3424, fa_fx_ddx, fa_fx_ddy);\n    float _3442 = _3441.w;\n    float _3457 = _3403 - _3416;\n    float _3460 = _3442 - _3429;\n    float _3470 = cos(params.y);\n    float _3472 = sin(params.y);\n    float2 _3498 = ((float2(_3470, _3472) * _3457) + ((float2(-_3472, _3470) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3460)) / max(length(float2(_3457, _3460)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _751_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_751_light_pos[i].w < 0.0f)\n        {\n            to_l = _751_light_pos[i].xy / max(length(_751_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3544 = _751_light_pos[i].xy - world_xy;\n            float _3547 = length(_3544);\n            att = pow(clamp(1.0f - (_3547 / max(_751_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _751_light_color[i].w);\n            to_l = _3544 / max(_3547, 9.9999997473787516355514526367188e-05f).xx;\n            if (_751_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _751_light_shadow_v[i].x;\n                float param_1 = _751_light_shadow_v[i].y;\n                float2 param_2 = -_3544;\n                float param_3 = _751_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3544;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_751_light_color[i].xyz * (att * max(dot(_3498, to_l), 0.0f)));\n    }\n    return (sum * _751_fx_rim.xyz) * (a0 * (1.0f - min(min(_3403, _3416), min(_3429, _3442))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _806 = (gl_FragCoord.xy - float2(_751_fa_target.w, 0.0f)) * _751_fa_target.xy;\n    float _810 = _806.y;\n    return float2(_806.x, lerp(_810, 1.0f - _810, _751_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _846 = base_mode < 0.5f;\n    bool _857;\n    if (!_846)\n    {\n        _857 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _857 = _846;\n    }\n    float _858;\n    if (_857)\n    {\n        _858 = shape_half.x;\n    }\n    else\n    {\n        _858 = 0.0f;\n    }\n    QuadInput _4593 = { uv, color, world_xy, fa_screen_uv(), _751_fa_time.x, base_mode, 0.0f.xxxx, _858 };\n    return _4593;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_751_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _771 = (uv_1 * _751_fa_scene.xy) + _751_fa_scene.zw;\n    float _773 = _771.y;\n    _771.y = lerp(_773, 1.0f - _773, _751_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_771, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + float2(_875_dx, _875_dy);\n    s.color = float4(lerp(s.color.xyz, fa_scene_color(param).xyz, _875_amount.xxx), s.color.w);\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _926 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _931;\n    if (fa_fx_glyph)\n    {\n        _931 = _926.x;\n    }\n    else\n    {\n        _931 = _926.w;\n    }\n    bool _944 = p.x >= lo.x;\n    bool _952;\n    if (_944)\n    {\n        _952 = p.y >= lo.y;\n    }\n    else\n    {\n        _952 = _944;\n    }\n    bool _960;\n    if (_952)\n    {\n        _960 = p.x <= hi.x;\n    }\n    else\n    {\n        _960 = _952;\n    }\n    bool _968;\n    if (_960)\n    {\n        _968 = p.y <= hi.y;\n    }\n    else\n    {\n        _968 = _960;\n    }\n    return _968 ? _931 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1192 = floor(p);\n    float2 _1195 = frac(p);\n    float2 _1204 = (_1195 * _1195) * (3.0f.xx - (_1195 * 2.0f));\n    float2 param = _1192;\n    float2 param_1 = _1192 + float2(1.0f, 0.0f);\n    float _1215 = _1204.x;\n    float2 param_2 = _1192 + float2(0.0f, 1.0f);\n    float2 param_3 = _1192 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1215), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1215), _1204.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _977 = float((i % 3) - 1);\n    float2 d = float2(_977, float((i / 3) - 1));\n    bool _985 = _977 != 0.0f;\n    bool _991;\n    if (_985)\n    {\n        _991 = d.y != 0.0f;\n    }\n    else\n    {\n        _991 = _985;\n    }\n    if (_991 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1021;\n    float _1072;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _1021 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1021 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1021;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1021) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1070 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1072 = min(m, _1070);\n            }\n            else\n            {\n                _1072 = max(m, _1070);\n            }\n            m = _1072;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1093 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1109 = (radius * float(k)) / _1093;\n        float _1116 = 1.0f - (float(k - 1) / _1093);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1109) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1116 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1093 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2262 = fa_fx_p - fa_fx_lo;\n    float2 _2267 = _2262 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2271 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2272 = fa_fx_lo - _2271;\n    float2 _2277 = fa_fx_hi + _2271;\n    bool _2283 = fa_fx_p.x >= _2272.x;\n    bool _2291;\n    if (_2283)\n    {\n        _2291 = fa_fx_p.y >= _2272.y;\n    }\n    else\n    {\n        _2291 = _2283;\n    }\n    bool _2299;\n    if (_2291)\n    {\n        _2299 = fa_fx_p.x <= _2277.x;\n    }\n    else\n    {\n        _2299 = _2291;\n    }\n    bool _2307;\n    if (_2299)\n    {\n        _2307 = fa_fx_p.y <= _2277.y;\n    }\n    else\n    {\n        _2307 = _2299;\n    }\n    bool inside = _2307;\n    bool _2309 = !_2307;\n    bool _2315;\n    if (_2309)\n    {\n        _2315 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2315 = _2309;\n    }\n    if (_2315)\n    {\n        float2 _2322 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2322;\n        bool _2327 = fa_fx_in(param);\n        bool _2336;\n        if (!_2327)\n        {\n            float2 param_1 = fa_fx_p + _2322;\n            _2336 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2336 = _2327;\n        }\n        inside = _2336;\n    }\n    float _2339;\n    if (inside)\n    {\n        _2339 = c.w;\n    }\n    else\n    {\n        _2339 = 0.0f;\n    }\n    float alpha = _2339;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2272;\n    float2 param_4 = _2277;\n    float _2356 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2262) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2399 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2406 = smoothstep(_2399, _2399 + 0.0199999995529651641845703125f, n);\n        float _2410 = _2399 + fa_fx_dis_b.x;\n        alpha *= _2406;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2430 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2430, (((1.0f - smoothstep(_2410, _2410 + 0.0199999995529651641845703125f, n)) * _2406) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2469 = ((dot(_2267 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2480 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2486 = smoothstep(_2480, _2480 + 0.0199999995529651641845703125f, _2469);\n        float _2490 = _2480 + fa_fx_burn_c.x;\n        alpha *= _2486;\n        float3 _2530 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2534 = scene_rgb(param_7);\n        float3 _2537 = lerp(_2530, _2534, ((((1.0f - smoothstep(_2490, _2490 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2469)) * _2486) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2537;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2542 = scene_rgb(param_8);\n        rgb = lerp(_2537, _2542, (((1.0f - smoothstep(_2490, _2490 + 0.0199999995529651641845703125f, _2469)) * _2486) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2563 = cos(fa_fx_grad_b.w);\n            float _2566 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2267 - 0.5f.xx, float2(_2563, _2566)) / ((abs(_2563) + abs(_2566)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2594 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2594, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2629 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2645 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2645 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2629))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2629), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2272;\n            float2 param_14 = _2277;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2704 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2704, ((_2356 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2723 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2723, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2756 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2761 = 0.5f * _2756;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2779 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2779, ((1.0f - smoothstep(0.0f, _2761, abs(((dot(_2267 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2756, 1.0f + _2761, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2795 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2813 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2817 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2817;\n            float2 param_23 = _2272;\n            float2 param_24 = _2277;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2813; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2817 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2272;\n                float2 param_29 = _2277;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2869 = ((s / (2.0f + float(_2813))) * fa_fx_shad_a.w) * _2795;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2873 = scene_rgb(param_30);\n            acc = float4(_2873 * _2869, _2869);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2272;\n            float2 param_33 = _2277;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2909 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2795;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2913 = scene_rgb(param_37);\n            acc = float4(_2913 * _2909, _2909) + (acc * (1.0f - _2909));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2272;\n            float2 param_40 = _2277;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2958 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2356)) * fa_fx_outl_a.w) * _2795;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2962 = scene_rgb(param_45);\n            acc = float4(_2962 * _2958, _2958) + (acc * (1.0f - _2958));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2987 = acc;\n    float4 _2991 = float4(rgb * alpha, alpha) + (_2987 * (1.0f - alpha));\n    acc = _2991;\n    float3 _2995;\n    if (_2991.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2995 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2995 = rgb;\n    }\n    return float4(_2995, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3941 = fa_fx_v > 0.5f;\n    if (_3941)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3953 = params.x > 31.5f;\n    if (_3953)\n    {\n        mode -= 32.0f;\n    }\n    float _3961 = mode;\n    bool _3963 = _3961 > 15.5f;\n    if (_3963)\n    {\n        mode -= 16.0f;\n    }\n    float _3971 = mode;\n    bool _3973 = _3971 > 7.5f;\n    if (_3973)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3963)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3963)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4031 = fa_fx_color();\n                float4 _4033 = _4031 * color;\n                float4 param_4 = _4033;\n                float param_5 = mode;\n                float _4040 = _4033.w;\n                frag_color = float4(lit_color(param_4, param_5), _4040);\n                if (_751_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4040;\n                    float param_7 = mode;\n                    float4 _4056 = frag_color;\n                    float3 _4058 = _4056.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4058.x;\n                    frag_color.y = _4058.y;\n                    frag_color.z = _4058.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3941)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4080 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4084 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4084 * _4080.xyz, color.w * _4080.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4116 = length(uv);\n                    float _4119 = fwidth(_4116);\n                    float _4120 = max(_4119, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4116) / _4120) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4116) / _4120) + 0.5f, 0.0f, 1.0f) * clamp(((_4116 - params.y) / _4120) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4160 = clamp(1.0f - _4116, 0.0f, 1.0f);\n                            cov = (_4160 * _4160) * (3.0f - (2.0f * _4160));\n                        }\n                    }\n                    float3 _4169;\n                    if (_3963)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4169 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4169 = color.xyz;\n                    }\n                    frag_color = float4(_4169, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_751_fx_emit.w > 0.5f)\n    {\n        float3 e = _751_fx_emit.xyz;\n        if (_751_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _751_fx_emit_uv.xy) + _751_fx_emit_uv.zw, fa_fx_ddx * _751_fx_emit_uv.xy, fa_fx_ddy * _751_fx_emit_uv.xy).xyz;\n            float param_12 = _751_fx_emit.w - 2.0f;\n            float3 _4233 = fa_tex_fix(param_11, param_12);\n            e *= _4233;\n        }\n        float4 _4237 = frag_color;\n        float3 _4239 = _4237.xyz + e;\n        frag_color.x = _4239.x;\n        frag_color.y = _4239.y;\n        frag_color.z = _4239.z;\n    }\n    float param_13 = mode;\n    QuadInput _4249 = fa_quad_input(param_13);\n    float4 _4573 = frag_color;\n    fa_inst_load();\n    QuadInput _4572 = { fa_fx_p, _4249.color, _4249.world_pos, _4249.screen_uv, _4249.time, _4249.mode, _4249.custom, _4249.life };\n    QuadInput param_14 = _4572;\n    QuadSurface _4575 = { _4573 };\n    QuadSurface param_15 = _4575;\n    fragment(param_14, param_15);\n    _4573 = param_15.color;\n    frag_color = param_15.color;\n    if (_3941)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3953)\n    {\n        float4 _4274 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4279 = scene_rgb(param_17);\n        float3 _4283 = lerp(_4274.xyz, _4279, color2.w.xxx);\n        frag_color.x = _4283.x;\n        frag_color.y = _4283.y;\n        frag_color.z = _4283.z;\n    }\n    if (_3973)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4306 = _751_fog_col.w > 0.0f;\n    bool _4314;\n    if (!_4306)\n    {\n        _4314 = _751_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4314 = _4306;\n    }\n    if (_4314)\n    {\n        float3 _4328 = float3(world_xy, world_z) - _751_fog_eye.xyz;\n        float _4334 = dot(_4328, _751_fog_c.xyz);\n        bool _4338 = _751_fog_c.w > 0.5f;\n        float _4339;\n        if (_4338)\n        {\n            _4339 = _4334;\n        }\n        else\n        {\n            _4339 = length(_4328);\n        }\n        float _4351 = _4339 - _751_fog_b.x;\n        if (_4351 > 0.0f)\n        {\n            float _4360 = _751_fog_col.w * _4351;\n            float tau = _4360 * _4360;\n            if (_751_fog_b.y > 0.0f)\n            {\n                float _4376;\n                if (_4338)\n                {\n                    _4376 = world_xy.y - (_751_fog_c.y * _4334);\n                }\n                else\n                {\n                    _4376 = _751_fog_eye.y;\n                }\n                float _4397 = lerp(_4376, world_xy.y, clamp(_751_fog_b.x / _4339, 0.0f, 1.0f));\n                float _4401 = world_xy.y - _4397;\n                float _4406 = _4397 - _751_fog_b.z;\n                float _4411 = world_xy.y - _751_fog_b.z;\n                bool _4414 = _4406 <= 0.0f;\n                bool _4415 = !_4414;\n                bool _4421;\n                if (_4415)\n                {\n                    _4421 = _751_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4421 = _4414;\n                }\n                float _4422;\n                if (_4421)\n                {\n                    _4422 = _751_fog_b.y;\n                }\n                else\n                {\n                    _4422 = _751_fog_b.y * exp(-min(_751_fog_b.w * _4406, 80.0f));\n                }\n                bool _4449;\n                if (_4415)\n                {\n                    _4449 = _751_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4449 = _4414;\n                }\n                float _4450;\n                if (_4449)\n                {\n                    _4450 = _751_fog_b.y * _4406;\n                }\n                else\n                {\n                    _4450 = (_751_fog_b.y * (1.0f - exp(-min(_751_fog_b.w * _4406, 80.0f)))) / _751_fog_b.w;\n                }\n                bool _4475 = _4411 <= 0.0f;\n                bool _4482;\n                if (!_4475)\n                {\n                    _4482 = _751_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4482 = _4475;\n                }\n                float _4483;\n                if (_4482)\n                {\n                    _4483 = _751_fog_b.y * _4411;\n                }\n                else\n                {\n                    _4483 = (_751_fog_b.y * (1.0f - exp(-min(_751_fog_b.w * _4411, 80.0f)))) / _751_fog_b.w;\n                }\n                float _4510;\n                if (abs(_4401) < 0.001000000047497451305389404296875f)\n                {\n                    _4510 = _4422;\n                }\n                else\n                {\n                    _4510 = (_4483 - _4450) / _4401;\n                }\n                tau += (_4351 * max(_4510, 0.0f));\n            }\n            float4 _4533 = frag_color;\n            float3 _4541 = lerp(_4533.xyz, _751_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4541.x;\n            frag_color.y = _4541.y;\n            frag_color.z = _4541.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_751",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_875",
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
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _130_lit : packoffset(c0);\n    float4 _130_ambient : packoffset(c1);\n    float4 _130_normal_uv : packoffset(c2);\n    float4 _130_flat_ambient : packoffset(c3);\n    float4 _130_light_map : packoffset(c4);\n    float4 _130_light_pos[16] : packoffset(c5);\n    float4 _130_light_color[16] : packoffset(c21);\n    float4 _130_light_shadow_v[16] : packoffset(c37);\n    float4 _130_fog_col : packoffset(c53);\n    float4 _130_fog_b : packoffset(c54);\n    float4 _130_fog_c : packoffset(c55);\n    float4 _130_fog_eye : packoffset(c56);\n    float4 _130_fa_time : packoffset(c57);\n    float4 _130_fa_weather : packoffset(c58);\n    float4 _130_fa_weather2 : packoffset(c59);\n    float4 _130_fa_target : packoffset(c60);\n    float4 _130_fx_emit : packoffset(c61);\n    float4 _130_fx_emit_uv : packoffset(c62);\n    float4 _130_fx_rim : packoffset(c63);\n    float4 _130_fx_rim_uv : packoffset(c64);\n    float4 _130_light_cookie[16] : packoffset(c65);\n    float4 _130_light_cookie_xf[16] : packoffset(c81);\n    float4 _130_fa_scene : packoffset(c97);\n    float4 _130_fa_world_uv[3] : packoffset(c98);\n    float4 _130_gi_xf : packoffset(c101);\n    float4 _130_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _269_amount : packoffset(c0);\n    float _269_fa_pad0 : packoffset(c0.y);\n    float _269_fa_pad1 : packoffset(c0.z);\n    float _269_fa_pad2 : packoffset(c0.w);\n    float _269_dx : packoffset(c1);\n    float _269_fa_pad3 : packoffset(c1.y);\n    float _269_fa_pad4 : packoffset(c1.z);\n    float _269_fa_pad5 : packoffset(c1.w);\n    float _269_dy : packoffset(c2);\n    float _269_fa_pad6 : packoffset(c2.y);\n    float _269_fa_pad7 : packoffset(c2.z);\n    float _269_fa_pad8 : packoffset(c2.w);\n};\n\nTexture2D<float4> fa_scene_tex : register(t1);\nSamplerState light_smp : register(s1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _195 = (gl_FragCoord.xy - float2(_130_fa_target.w, 0.0f)) * _130_fa_target.xy;\n    float _199 = _195.y;\n    return float2(_195.x, lerp(_199, 1.0f - _199, _130_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _239 = base_mode < 0.5f;\n    bool _250;\n    if (!_239)\n    {\n        _250 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _250 = _239;\n    }\n    float _251;\n    if (_250)\n    {\n        _251 = shape_half.x;\n    }\n    else\n    {\n        _251 = 0.0f;\n    }\n    QuadInput _387 = { uv, color, world_xy, fa_screen_uv(), _130_fa_time.x, base_mode, 0.0f.xxxx, _251 };\n    return _387;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_130_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _152 = (uv_1 * _130_fa_scene.xy) + _130_fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = lerp(_155, 1.0f - _155, _130_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_152, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + float2(_269_dx, _269_dy);\n    s.color = float4(lerp(s.color.xyz, fa_scene_color(param).xyz, _269_amount.xxx), s.color.w);\n}\n\nvoid frag_main()\n{\n    float4 _302 = tex.Sample(smp, uv);\n    float3 param = _302.xyz;\n    float param_1 = xform.y;\n    float3 _313 = fa_tex_fix(param, param_1);\n    frag_color = float4(_313, _302.w) * color;\n    float param_2 = 0.0f;\n    float4 _367 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _369 = { _367 };\n    QuadSurface param_4 = _369;\n    fragment(param_3, param_4);\n    _367 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_269",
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
