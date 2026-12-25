{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
  "slang": "hlsl5",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_weather : packoffset(c58);\n    float4 _753_fa_weather2 : packoffset(c59);\n    float4 _753_fa_target : packoffset(c60);\n    float4 _753_fx_emit : packoffset(c61);\n    float4 _753_fx_emit_uv : packoffset(c62);\n    float4 _753_fx_rim : packoffset(c63);\n    float4 _753_fx_rim_uv : packoffset(c64);\n    float4 _753_light_cookie[16] : packoffset(c65);\n    float4 _753_light_cookie_xf[16] : packoffset(c81);\n    float4 _753_fa_scene : packoffset(c97);\n    float4 _753_fa_world_uv[3] : packoffset(c98);\n    float4 _753_gi_xf : packoffset(c101);\n    float4 _753_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _833_cut : packoffset(c0);\n    float _833_fa_pad0 : packoffset(c0.y);\n    float _833_fa_pad1 : packoffset(c0.z);\n    float _833_fa_pad2 : packoffset(c0.w);\n    float _833_cutY : packoffset(c1);\n    float _833_fa_pad3 : packoffset(c1.y);\n    float _833_fa_pad4 : packoffset(c1.z);\n    float _833_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1117 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1127 = _1117 + dot(_1117, _1117.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1127.x + _1127.y) * _1127.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1212 = int(fa_fx_v + 0.5f);\n    int t = _1212;\n    int param = _1212;\n    float4 _1216 = fa_fx_texel(param);\n    float4 h0 = _1216;\n    fa_fx_glyph = _1216.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1243 = t;\n        int _1244 = _1243 + int(h0.x - 0.5f);\n        t = _1244;\n        int param_2 = _1244;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1252 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1257 = fa_fx_texel(param_4);\n    t += 3;\n    int _1264 = int(h0.x + 0.5f);\n    fa_fx_mask = _1264;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1257.xy;\n    float2 cell = gcell;\n    float2 _1279;\n    if (fa_fx_glyph)\n    {\n        _1279 = gframe.xy;\n    }\n    else\n    {\n        _1279 = _1252.xy;\n    }\n    float2 lo = _1279;\n    float2 _1290;\n    if (fa_fx_glyph)\n    {\n        _1290 = gframe.zw;\n    }\n    else\n    {\n        _1290 = _1252.zw;\n    }\n    float2 hi = _1290;\n    if (h0.y > 0.5f)\n    {\n        float2 _1306 = _1252.xy;\n        float2 _1309 = _1252.zw;\n        float2 _1313 = floor(((uv - _1306) / _1309) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1313;\n        float2 _1320 = _1306 + (_1313 * _1309);\n        lo = _1320;\n        hi = _1320 + _1257.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1264 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1264 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1264 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1264 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1264 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1264 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1264 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1264 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1468 = (_1264 & 256) != 0;\n    if (_1468)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1264 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1492 = (_1264 & 1024) != 0;\n    if (_1492)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1504 = (_1264 & 2048) != 0;\n    if (_1504)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1516 = (_1264 & 4096) != 0;\n    if (_1516)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1264 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1264 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1264 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1264 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1595 = (_1264 & 131072) != 0;\n    if (_1595)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1264 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1624 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1504)\n        {\n            float _1638 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1643 = (lo + hi) * 0.5f;\n            p = _1643 + ((p - _1643) * float2(1.0f / _1638, _1638));\n        }\n        if (_1595)\n        {\n            float _1663;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1663 = 1.0f - _1624.y;\n            }\n            else\n            {\n                _1663 = _1624.y;\n            }\n            float _1673 = clamp(_1663, 0.0f, 1.0f);\n            float2 _4583 = p;\n            _4583.x = _4583.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1673) * _1673) * fa_fx_upp.x);\n            p = _4583;\n        }\n        if (_1492)\n        {\n            float2 _1707 = (p - lo) / fa_fx_upp;\n            float _1712 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1716 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1707.y * _1712) + _1716), fa_fx_wave.y * sin((_1707.x * _1712) + _1716)) * fa_fx_upp);\n        }\n        if (_1468)\n        {\n            float _1761 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1761, fa_fx_glitch.w);\n            float2 param_34 = float2(_1761 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4592 = p;\n                _4592.x = _4592.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4592;\n            }\n        }\n        if (_1516)\n        {\n            float2 _1810 = (p - lo) / fa_fx_upp;\n            float2 _1816 = (hi - lo) / fa_fx_upp;\n            float2 _1835 = lo + ((floor((floor(_1810 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1838 = _1810.x;\n            bool _1839 = _1838 >= 0.0f;\n            bool _1845;\n            if (_1839)\n            {\n                _1845 = _1810.y >= 0.0f;\n            }\n            else\n            {\n                _1845 = _1839;\n            }\n            bool _1853;\n            if (_1845)\n            {\n                _1853 = _1838 <= _1816.x;\n            }\n            else\n            {\n                _1853 = _1845;\n            }\n            bool _1861;\n            if (_1853)\n            {\n                _1861 = _1810.y <= _1816.y;\n            }\n            else\n            {\n                _1861 = _1853;\n            }\n            float2 _1863;\n            if (_1861)\n            {\n                float2 _1869 = fa_fx_upp * 0.5f;\n                _1863 = clamp(_1835, lo + _1869, hi - _1869);\n            }\n            else\n            {\n                _1863 = _1835;\n            }\n            p = _1863;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1885 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1885.x);\n    }\n    float3 param = _1885.xyz;\n    float param_1 = xform.y;\n    float3 _1899 = fa_tex_fix(param, param_1);\n    return float4(_1899, _1885.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1911 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1917 = _1911.x;\n    bool _1919 = p.x >= (fa_fx_lo.x - _1917);\n    bool _1930;\n    if (_1919)\n    {\n        _1930 = p.y >= (fa_fx_lo.y - _1911.y);\n    }\n    else\n    {\n        _1930 = _1919;\n    }\n    bool _1941;\n    if (_1930)\n    {\n        _1941 = p.x <= (fa_fx_hi.x + _1917);\n    }\n    else\n    {\n        _1941 = _1930;\n    }\n    bool _1952;\n    if (_1941)\n    {\n        _1952 = p.y <= (fa_fx_hi.y + _1911.y);\n    }\n    else\n    {\n        _1952 = _1941;\n    }\n    return _1952;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1966;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1972 = fa_linear_to_srgb(param);\n            _1966 = _1972;\n        }\n        else\n        {\n            _1966 = c;\n        }\n        float3 res = c;\n        int _1985 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1985; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2009 = fa_fx_texel(param_2);\n            float3 param_3 = _2009.xyz;\n            float3 _2024 = scene_rgb(param_3);\n            res = lerp(res, _2024, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1966, fa_fx_texel(param_1).xyz))) * _2009.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4608 = t;\n        _4608.w = 0.0f;\n        t = _4608;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2094 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2098 = fa_fx_p - _2094;\n        float2 param_2 = _2098;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2104 = fa_fx_p + _2094;\n        float2 param_3 = _2104;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2098;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4610 = tr;\n            _4610.w = 0.0f;\n            tr = _4610;\n        }\n        float2 param_5 = _2104;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4612 = tb;\n            _4612.w = 0.0f;\n            tb = _4612;\n        }\n        float _2133 = max(t.w, max(tr.w, tb.w));\n        float3 _2154;\n        if (_2133 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2154 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2133.xxx;\n        }\n        else\n        {\n            _2154 = t.xyz;\n        }\n        t = float4(_2154, _2133);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2177 = fa_fx_recolor(param_6);\n        float4 _4623 = t;\n        _4623.x = _2177.x;\n        _4623.y = _2177.y;\n        _4623.z = _2177.z;\n        t = _4623;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2189;\n    if (fa_fx_v > 0.5f)\n    {\n        _2189 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2189 = tex_color(param);\n    }\n    return _2189;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3013 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _3020 = fx_gi_tex.SampleLevel(light_smp, _3013, 0.0f);\n    float _3023 = _3013.x;\n    bool _3024 = _3023 >= 0.0f;\n    bool _3030;\n    if (_3024)\n    {\n        _3030 = _3013.y >= 0.0f;\n    }\n    else\n    {\n        _3030 = _3024;\n    }\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3023 <= 1.0f;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3042;\n    if (_3036)\n    {\n        _3042 = _3013.y <= 1.0f;\n    }\n    else\n    {\n        _3042 = _3036;\n    }\n    bool _3049;\n    if (_3042)\n    {\n        _3049 = _3020.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3049 = _3042;\n    }\n    float3 _3050;\n    if (_3049)\n    {\n        _3050 = (_3020.xyz / _3020.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3050 = 0.0f.xxx;\n    }\n    return _3050;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2987 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2987.xy, 0.0f);\n    return cookie_value(param_3) * _2987.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3072 = _753_lit.y > 0.5f;\n    if (_3072)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3108 = fa_tex_fix(param, param_1);\n        float3 _3111 = (_3108 * 2.0f) - 1.0f.xxx;\n        float _3118 = cos(params.y);\n        float _3120 = sin(params.y);\n        n = normalize(float3((float2(_3118, _3120) * _3111.x) + ((float2(-_3120, _3118) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3111.y), max(_3111.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3153 = !_3072;\n    bool _3159;\n    if (_3153)\n    {\n        _3159 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3159 = _3153;\n    }\n    float3 _3162;\n    if (_3159)\n    {\n        _3162 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3162 = _753_ambient.xyz;\n    }\n    float3 total = _3162;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3187;\n    if (_3159)\n    {\n        _3187 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3187 = _3159;\n    }\n    if (_3187)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3313;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3224;\n        if (!_3159)\n        {\n            _3224 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3224 = _3159;\n        }\n        if (_3224)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3250 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3250) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3269 = float3(_3250, _753_light_pos[i].z);\n            l = _3269 / max(length(_3269), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3250;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3250;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3072)\n        {\n            _3313 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3313 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3313));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3572 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3576 = uv * _3572;\n    float _3582 = _3572.x;\n    float _3584 = _3572.y;\n    float _3586 = clamp(shape_rs.x, 0.0f, min(_3582, _3584));\n    float2 _3597 = (abs(_3576) - _3572) + _3586.xx;\n    float d = (length(max(_3597, 0.0f.xx)) + min(max(_3597.x, _3597.y), 0.0f)) - _3586;\n    float ax = params.y;\n    bool _3618 = params.y > 15.0f;\n    if (_3618)\n    {\n        ax -= 20.0f;\n    }\n    float _3629;\n    if (ax <= (-1.5f))\n    {\n        _3629 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3629 = 0.0f;\n    }\n    if (_3629 > 0.0f)\n    {\n        float _3643 = _3629 * 0.5f;\n        d = abs(d + _3643) - _3643;\n    }\n    float _3651 = fwidth(d);\n    float _3652 = max(_3651, 9.9999997473787516355514526367188e-05f);\n    float _3662 = clamp(0.5f - (d / max(shape_rs.y, _3652)), 0.0f, 1.0f);\n    float _3667;\n    if (shape_rs.y > _3652)\n    {\n        _3667 = (_3662 * _3662) * (3.0f - (2.0f * _3662));\n    }\n    else\n    {\n        _3667 = _3662;\n    }\n    float4 c = color;\n    bool _3687 = (_3629 <= 0.0f) && (ax > (-0.5f));\n    if (_3687)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3701 = cos(ax);\n            float _3703 = sin(ax);\n            g = ((dot(_3576, float2(_3701, _3703)) / max((abs(_3701) * _3582) + (abs(_3703) * _3584), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3618)\n        {\n            float4 _3746 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3746;\n            float3 param = _3746.xyz;\n            float param_1 = xform.y;\n            float3 _3753 = fa_tex_fix(param, param_1);\n            float4 _4688 = c;\n            _4688.x = _3753.x;\n            _4688.y = _3753.y;\n            _4688.z = _3753.z;\n            c = _4688;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3765 = scene_rgb(param_2);\n            float4 _3790 = lerp(float4(color.xyz * color.w, color.w), float4(_3765 * color2.w, color2.w), g.xxxx);\n            float _3792 = _3790.w;\n            float3 _3794;\n            if (_3792 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3794 = _3790.xyz / _3792.xxx;\n            }\n            else\n            {\n                _3794 = color.xyz;\n            }\n            c = float4(_3794, _3792);\n        }\n    }\n    float4 _4697 = c;\n    _4697.w = _4697.w * _3667;\n    c = _4697;\n    if (_3687 || (shape_rs.y > 0.0f))\n    {\n        float _3839 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_753_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3848 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3848 + (_3839 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3854 = fa_srgb_to_linear(param_4);\n            float4 _4700 = c;\n            _4700.x = _3854.x;\n            _4700.y = _3854.y;\n            _4700.z = _3854.z;\n            c = _4700;\n        }\n        else\n        {\n            float4 _3864 = c;\n            float3 _3867 = _3864.xyz + (_3839 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4707 = _3864;\n            _4707.x = _3867.x;\n            _4707.y = _3867.y;\n            _4707.z = _3867.z;\n            c = _4707;\n        }\n        float4 _4712 = c;\n        _4712.w = clamp(_4712.w + ((_3839 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4712.w)), 0.0f, 1.0f);\n        c = _4712;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3350 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3354 = tex.SampleGrad(smp, fa_fx_p - _3350, fa_fx_ddx, fa_fx_ddy);\n    float _3355 = _3354.w;\n    float4 _3367 = tex.SampleGrad(smp, fa_fx_p + _3350, fa_fx_ddx, fa_fx_ddy);\n    float _3368 = _3367.w;\n    float2 _3376 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3380 = tex.SampleGrad(smp, fa_fx_p - _3376, fa_fx_ddx, fa_fx_ddy);\n    float _3381 = _3380.w;\n    float4 _3393 = tex.SampleGrad(smp, fa_fx_p + _3376, fa_fx_ddx, fa_fx_ddy);\n    float _3394 = _3393.w;\n    float _3409 = _3355 - _3368;\n    float _3412 = _3394 - _3381;\n    float _3422 = cos(params.y);\n    float _3424 = sin(params.y);\n    float2 _3450 = ((float2(_3422, _3424) * _3409) + ((float2(-_3424, _3422) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3412)) / max(length(float2(_3409, _3412)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3496 = _753_light_pos[i].xy - world_xy;\n            float _3499 = length(_3496);\n            att = pow(clamp(1.0f - (_3499 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3496 / max(_3499, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3496;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3496;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3450, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3355, _3368), min(_3381, _3394))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _764 = (gl_FragCoord.xy - float2(_753_fa_target.w, 0.0f)) * _753_fa_target.xy;\n    float _768 = _764.y;\n    return float2(_764.x, lerp(_768, 1.0f - _768, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5f;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0f;\n    }\n    QuadInput _4546 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _817 };\n    return _4546;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _836 = i.screen_uv.x < _833_cut;\n    bool _845;\n    if (!_836)\n    {\n        _845 = i.screen_uv.y < _833_cutY;\n    }\n    else\n    {\n        _845 = _836;\n    }\n    if (_845)\n    {\n        discard;\n    }\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _874 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _879;\n    if (fa_fx_glyph)\n    {\n        _879 = _874.x;\n    }\n    else\n    {\n        _879 = _874.w;\n    }\n    bool _892 = p.x >= lo.x;\n    bool _900;\n    if (_892)\n    {\n        _900 = p.y >= lo.y;\n    }\n    else\n    {\n        _900 = _892;\n    }\n    bool _908;\n    if (_900)\n    {\n        _908 = p.x <= hi.x;\n    }\n    else\n    {\n        _908 = _900;\n    }\n    bool _916;\n    if (_908)\n    {\n        _916 = p.y <= hi.y;\n    }\n    else\n    {\n        _916 = _908;\n    }\n    return _916 ? _879 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1141 = floor(p);\n    float2 _1144 = frac(p);\n    float2 _1153 = (_1144 * _1144) * (3.0f.xx - (_1144 * 2.0f));\n    float2 param = _1141;\n    float2 param_1 = _1141 + float2(1.0f, 0.0f);\n    float _1164 = _1153.x;\n    float2 param_2 = _1141 + float2(0.0f, 1.0f);\n    float2 param_3 = _1141 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1164), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1164), _1153.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _925 = float((i % 3) - 1);\n    float2 d = float2(_925, float((i / 3) - 1));\n    bool _933 = _925 != 0.0f;\n    bool _939;\n    if (_933)\n    {\n        _939 = d.y != 0.0f;\n    }\n    else\n    {\n        _939 = _933;\n    }\n    if (_939 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _969;\n    float _1021;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _969 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _969 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _969;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _969) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1019 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1021 = min(m, _1019);\n            }\n            else\n            {\n                _1021 = max(m, _1019);\n            }\n            m = _1021;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1042 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1058 = (radius * float(k)) / _1042;\n        float _1065 = 1.0f - (float(k - 1) / _1042);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1058) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1065 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1042 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2213 = fa_fx_p - fa_fx_lo;\n    float2 _2218 = _2213 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2222 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2223 = fa_fx_lo - _2222;\n    float2 _2228 = fa_fx_hi + _2222;\n    bool _2234 = fa_fx_p.x >= _2223.x;\n    bool _2242;\n    if (_2234)\n    {\n        _2242 = fa_fx_p.y >= _2223.y;\n    }\n    else\n    {\n        _2242 = _2234;\n    }\n    bool _2250;\n    if (_2242)\n    {\n        _2250 = fa_fx_p.x <= _2228.x;\n    }\n    else\n    {\n        _2250 = _2242;\n    }\n    bool _2258;\n    if (_2250)\n    {\n        _2258 = fa_fx_p.y <= _2228.y;\n    }\n    else\n    {\n        _2258 = _2250;\n    }\n    bool inside = _2258;\n    bool _2260 = !_2258;\n    bool _2266;\n    if (_2260)\n    {\n        _2266 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2266 = _2260;\n    }\n    if (_2266)\n    {\n        float2 _2273 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2273;\n        bool _2278 = fa_fx_in(param);\n        bool _2287;\n        if (!_2278)\n        {\n            float2 param_1 = fa_fx_p + _2273;\n            _2287 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2287 = _2278;\n        }\n        inside = _2287;\n    }\n    float _2290;\n    if (inside)\n    {\n        _2290 = c.w;\n    }\n    else\n    {\n        _2290 = 0.0f;\n    }\n    float alpha = _2290;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2223;\n    float2 param_4 = _2228;\n    float _2307 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2213) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2350 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2357 = smoothstep(_2350, _2350 + 0.0199999995529651641845703125f, n);\n        float _2361 = _2350 + fa_fx_dis_b.x;\n        alpha *= _2357;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2381 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2381, (((1.0f - smoothstep(_2361, _2361 + 0.0199999995529651641845703125f, n)) * _2357) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2420 = ((dot(_2218 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2431 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2437 = smoothstep(_2431, _2431 + 0.0199999995529651641845703125f, _2420);\n        float _2441 = _2431 + fa_fx_burn_c.x;\n        alpha *= _2437;\n        float3 _2481 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2485 = scene_rgb(param_7);\n        float3 _2488 = lerp(_2481, _2485, ((((1.0f - smoothstep(_2441, _2441 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2420)) * _2437) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2488;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2493 = scene_rgb(param_8);\n        rgb = lerp(_2488, _2493, (((1.0f - smoothstep(_2441, _2441 + 0.0199999995529651641845703125f, _2420)) * _2437) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2514 = cos(fa_fx_grad_b.w);\n            float _2517 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2218 - 0.5f.xx, float2(_2514, _2517)) / ((abs(_2514) + abs(_2517)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2545 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2545, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2580 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2596 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2596 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2580))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2580), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2223;\n            float2 param_14 = _2228;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2655 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2655, ((_2307 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2674 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2674, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2707 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2712 = 0.5f * _2707;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2730 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2730, ((1.0f - smoothstep(0.0f, _2712, abs(((dot(_2218 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2707, 1.0f + _2712, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2746 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2764 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2768 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2768;\n            float2 param_23 = _2223;\n            float2 param_24 = _2228;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2764; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2768 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2223;\n                float2 param_29 = _2228;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2820 = ((s / (2.0f + float(_2764))) * fa_fx_shad_a.w) * _2746;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2824 = scene_rgb(param_30);\n            acc = float4(_2824 * _2820, _2820);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2223;\n            float2 param_33 = _2228;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2860 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2746;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2864 = scene_rgb(param_37);\n            acc = float4(_2864 * _2860, _2860) + (acc * (1.0f - _2860));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2223;\n            float2 param_40 = _2228;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2909 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2307)) * fa_fx_outl_a.w) * _2746;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2913 = scene_rgb(param_45);\n            acc = float4(_2913 * _2909, _2909) + (acc * (1.0f - _2909));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2938 = acc;\n    float4 _2942 = float4(rgb * alpha, alpha) + (_2938 * (1.0f - alpha));\n    acc = _2942;\n    float3 _2946;\n    if (_2942.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2946 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2946 = rgb;\n    }\n    return float4(_2946, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3893 = fa_fx_v > 0.5f;\n    if (_3893)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3905 = params.x > 31.5f;\n    if (_3905)\n    {\n        mode -= 32.0f;\n    }\n    float _3913 = mode;\n    bool _3915 = _3913 > 15.5f;\n    if (_3915)\n    {\n        mode -= 16.0f;\n    }\n    float _3923 = mode;\n    bool _3925 = _3923 > 7.5f;\n    if (_3925)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3915)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3915)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3983 = fa_fx_color();\n                float4 _3985 = _3983 * color;\n                float4 param_4 = _3985;\n                float param_5 = mode;\n                float _3992 = _3985.w;\n                frag_color = float4(lit_color(param_4, param_5), _3992);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3992;\n                    float param_7 = mode;\n                    float4 _4008 = frag_color;\n                    float3 _4010 = _4008.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4010.x;\n                    frag_color.y = _4010.y;\n                    frag_color.z = _4010.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3893)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4032 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4036 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4036 * _4032.xyz, color.w * _4032.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4068 = length(uv);\n                    float _4071 = fwidth(_4068);\n                    float _4072 = max(_4071, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4068) / _4072) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4068) / _4072) + 0.5f, 0.0f, 1.0f) * clamp(((_4068 - params.y) / _4072) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4112 = clamp(1.0f - _4068, 0.0f, 1.0f);\n                            cov = (_4112 * _4112) * (3.0f - (2.0f * _4112));\n                        }\n                    }\n                    float3 _4121;\n                    if (_3915)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4121 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4121 = color.xyz;\n                    }\n                    frag_color = float4(_4121, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4185 = fa_tex_fix(param_11, param_12);\n            e *= _4185;\n        }\n        float4 _4189 = frag_color;\n        float3 _4191 = _4189.xyz + e;\n        frag_color.x = _4191.x;\n        frag_color.y = _4191.y;\n        frag_color.z = _4191.z;\n    }\n    float param_13 = mode;\n    QuadInput _4201 = fa_quad_input(param_13);\n    float4 _4526 = frag_color;\n    fa_inst_load();\n    QuadInput _4525 = { fa_fx_p, _4201.color, _4201.world_pos, _4201.screen_uv, _4201.time, _4201.mode, _4201.custom, _4201.life };\n    QuadInput param_14 = _4525;\n    QuadSurface _4528 = { _4526 };\n    QuadSurface param_15 = _4528;\n    fragment(param_14, param_15);\n    _4526 = param_15.color;\n    frag_color = param_15.color;\n    if (_3893)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3905)\n    {\n        float4 _4226 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4231 = scene_rgb(param_17);\n        float3 _4235 = lerp(_4226.xyz, _4231, color2.w.xxx);\n        frag_color.x = _4235.x;\n        frag_color.y = _4235.y;\n        frag_color.z = _4235.z;\n    }\n    if (_3925)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4258 = _753_fog_col.w > 0.0f;\n    bool _4266;\n    if (!_4258)\n    {\n        _4266 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4266 = _4258;\n    }\n    if (_4266)\n    {\n        float3 _4280 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4286 = dot(_4280, _753_fog_c.xyz);\n        bool _4290 = _753_fog_c.w > 0.5f;\n        float _4291;\n        if (_4290)\n        {\n            _4291 = _4286;\n        }\n        else\n        {\n            _4291 = length(_4280);\n        }\n        float _4303 = _4291 - _753_fog_b.x;\n        if (_4303 > 0.0f)\n        {\n            float _4312 = _753_fog_col.w * _4303;\n            float tau = _4312 * _4312;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4328;\n                if (_4290)\n                {\n                    _4328 = world_xy.y - (_753_fog_c.y * _4286);\n                }\n                else\n                {\n                    _4328 = _753_fog_eye.y;\n                }\n                float _4349 = lerp(_4328, world_xy.y, clamp(_753_fog_b.x / _4291, 0.0f, 1.0f));\n                float _4353 = world_xy.y - _4349;\n                float _4358 = _4349 - _753_fog_b.z;\n                float _4363 = world_xy.y - _753_fog_b.z;\n                bool _4366 = _4358 <= 0.0f;\n                bool _4367 = !_4366;\n                bool _4373;\n                if (_4367)\n                {\n                    _4373 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4373 = _4366;\n                }\n                float _4374;\n                if (_4373)\n                {\n                    _4374 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4374 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4358, 80.0f));\n                }\n                bool _4401;\n                if (_4367)\n                {\n                    _4401 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4401 = _4366;\n                }\n                float _4402;\n                if (_4401)\n                {\n                    _4402 = _753_fog_b.y * _4358;\n                }\n                else\n                {\n                    _4402 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4358, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4427 = _4363 <= 0.0f;\n                bool _4434;\n                if (!_4427)\n                {\n                    _4434 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4434 = _4427;\n                }\n                float _4435;\n                if (_4434)\n                {\n                    _4435 = _753_fog_b.y * _4363;\n                }\n                else\n                {\n                    _4435 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4363, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4462;\n                if (abs(_4353) < 0.001000000047497451305389404296875f)\n                {\n                    _4462 = _4374;\n                }\n                else\n                {\n                    _4462 = (_4435 - _4402) / _4353;\n                }\n                tau += (_4303 * max(_4462, 0.0f));\n            }\n            float4 _4485 = frag_color;\n            float3 _4493 = lerp(_4485.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4493.x;\n            frag_color.y = _4493.y;\n            frag_color.z = _4493.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_753",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_833",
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
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_weather : packoffset(c58);\n    float4 _131_fa_weather2 : packoffset(c59);\n    float4 _131_fa_target : packoffset(c60);\n    float4 _131_fx_emit : packoffset(c61);\n    float4 _131_fx_emit_uv : packoffset(c62);\n    float4 _131_fx_rim : packoffset(c63);\n    float4 _131_fx_rim_uv : packoffset(c64);\n    float4 _131_light_cookie[16] : packoffset(c65);\n    float4 _131_light_cookie_xf[16] : packoffset(c81);\n    float4 _131_fa_scene : packoffset(c97);\n    float4 _131_fa_world_uv[3] : packoffset(c98);\n    float4 _131_gi_xf : packoffset(c101);\n    float4 _131_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _221_cut : packoffset(c0);\n    float _221_fa_pad0 : packoffset(c0.y);\n    float _221_fa_pad1 : packoffset(c0.z);\n    float _221_fa_pad2 : packoffset(c0.w);\n    float _221_cutY : packoffset(c1);\n    float _221_fa_pad3 : packoffset(c1.y);\n    float _221_fa_pad4 : packoffset(c1.z);\n    float _221_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131_fa_target.w, 0.0f)) * _131_fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, lerp(_149, 1.0f - _149, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5f;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0f;\n    }\n    QuadInput _336 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _204 };\n    return _336;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _224 = i.screen_uv.x < _221_cut;\n    bool _233;\n    if (!_224)\n    {\n        _233 = i.screen_uv.y < _221_cutY;\n    }\n    else\n    {\n        _233 = _224;\n    }\n    if (_233)\n    {\n        discard;\n    }\n}\n\nvoid frag_main()\n{\n    float4 _249 = tex.Sample(smp, uv);\n    float3 param = _249.xyz;\n    float param_1 = xform.y;\n    float3 _260 = fa_tex_fix(param, param_1);\n    frag_color = float4(_260, _249.w) * color;\n    float param_2 = 0.0f;\n    float4 _316 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _318 = { _316 };\n    QuadSurface param_4 = _318;\n    fragment(param_3, param_4);\n    _316 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_131",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_221",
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
