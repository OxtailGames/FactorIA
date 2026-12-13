{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "c3bc46b53327944aca6d6f09486c3359dafcd9a822b64afdd90f1996a2c43c68",
  "slang": "hlsl5",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_target : packoffset(c58);\n    float4 _753_fx_emit : packoffset(c59);\n    float4 _753_fx_emit_uv : packoffset(c60);\n    float4 _753_fx_rim : packoffset(c61);\n    float4 _753_fx_rim_uv : packoffset(c62);\n    float4 _753_light_cookie[16] : packoffset(c63);\n    float4 _753_light_cookie_xf[16] : packoffset(c79);\n    float4 _753_fa_scene : packoffset(c95);\n    float4 _753_fa_world_uv[3] : packoffset(c96);\n    float4 _753_gi_xf : packoffset(c99);\n    float4 _753_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _829_cut : packoffset(c0);\n    float _829_fa_pad0 : packoffset(c0.y);\n    float _829_fa_pad1 : packoffset(c0.z);\n    float _829_fa_pad2 : packoffset(c0.w);\n    float _829_cutY : packoffset(c1);\n    float _829_fa_pad3 : packoffset(c1.y);\n    float _829_fa_pad4 : packoffset(c1.z);\n    float _829_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1113 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1123 = _1113 + dot(_1113, _1113.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1123.x + _1123.y) * _1123.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1208 = int(fa_fx_v + 0.5f);\n    int t = _1208;\n    int param = _1208;\n    float4 _1212 = fa_fx_texel(param);\n    float4 h0 = _1212;\n    fa_fx_glyph = _1212.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1239 = t;\n        int _1240 = _1239 + int(h0.x - 0.5f);\n        t = _1240;\n        int param_2 = _1240;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1248 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1253 = fa_fx_texel(param_4);\n    t += 3;\n    int _1260 = int(h0.x + 0.5f);\n    fa_fx_mask = _1260;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1253.xy;\n    float2 cell = gcell;\n    float2 _1275;\n    if (fa_fx_glyph)\n    {\n        _1275 = gframe.xy;\n    }\n    else\n    {\n        _1275 = _1248.xy;\n    }\n    float2 lo = _1275;\n    float2 _1286;\n    if (fa_fx_glyph)\n    {\n        _1286 = gframe.zw;\n    }\n    else\n    {\n        _1286 = _1248.zw;\n    }\n    float2 hi = _1286;\n    if (h0.y > 0.5f)\n    {\n        float2 _1302 = _1248.xy;\n        float2 _1305 = _1248.zw;\n        float2 _1309 = floor(((uv - _1302) / _1305) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1309;\n        float2 _1316 = _1302 + (_1309 * _1305);\n        lo = _1316;\n        hi = _1316 + _1253.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1260 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1260 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1260 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1260 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1260 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1260 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1260 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1260 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1464 = (_1260 & 256) != 0;\n    if (_1464)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1260 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1488 = (_1260 & 1024) != 0;\n    if (_1488)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1500 = (_1260 & 2048) != 0;\n    if (_1500)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1512 = (_1260 & 4096) != 0;\n    if (_1512)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1260 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1260 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1260 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1260 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1591 = (_1260 & 131072) != 0;\n    if (_1591)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1260 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1620 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1500)\n        {\n            float _1634 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1639 = (lo + hi) * 0.5f;\n            p = _1639 + ((p - _1639) * float2(1.0f / _1634, _1634));\n        }\n        if (_1591)\n        {\n            float _1659;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1659 = 1.0f - _1620.y;\n            }\n            else\n            {\n                _1659 = _1620.y;\n            }\n            float _1669 = clamp(_1659, 0.0f, 1.0f);\n            float2 _4569 = p;\n            _4569.x = _4569.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1669) * _1669) * fa_fx_upp.x);\n            p = _4569;\n        }\n        if (_1488)\n        {\n            float2 _1703 = (p - lo) / fa_fx_upp;\n            float _1708 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1712 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1703.y * _1708) + _1712), fa_fx_wave.y * sin((_1703.x * _1708) + _1712)) * fa_fx_upp);\n        }\n        if (_1464)\n        {\n            float _1757 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1757, fa_fx_glitch.w);\n            float2 param_34 = float2(_1757 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4578 = p;\n                _4578.x = _4578.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4578;\n            }\n        }\n        if (_1512)\n        {\n            float2 _1806 = (p - lo) / fa_fx_upp;\n            float2 _1812 = (hi - lo) / fa_fx_upp;\n            float2 _1831 = lo + ((floor((floor(_1806 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1834 = _1806.x;\n            bool _1835 = _1834 >= 0.0f;\n            bool _1841;\n            if (_1835)\n            {\n                _1841 = _1806.y >= 0.0f;\n            }\n            else\n            {\n                _1841 = _1835;\n            }\n            bool _1849;\n            if (_1841)\n            {\n                _1849 = _1834 <= _1812.x;\n            }\n            else\n            {\n                _1849 = _1841;\n            }\n            bool _1857;\n            if (_1849)\n            {\n                _1857 = _1806.y <= _1812.y;\n            }\n            else\n            {\n                _1857 = _1849;\n            }\n            float2 _1859;\n            if (_1857)\n            {\n                float2 _1865 = fa_fx_upp * 0.5f;\n                _1859 = clamp(_1831, lo + _1865, hi - _1865);\n            }\n            else\n            {\n                _1859 = _1831;\n            }\n            p = _1859;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1881 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1881.x);\n    }\n    float3 param = _1881.xyz;\n    float param_1 = xform.y;\n    float3 _1895 = fa_tex_fix(param, param_1);\n    return float4(_1895, _1881.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1907 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1913 = _1907.x;\n    bool _1915 = p.x >= (fa_fx_lo.x - _1913);\n    bool _1926;\n    if (_1915)\n    {\n        _1926 = p.y >= (fa_fx_lo.y - _1907.y);\n    }\n    else\n    {\n        _1926 = _1915;\n    }\n    bool _1937;\n    if (_1926)\n    {\n        _1937 = p.x <= (fa_fx_hi.x + _1913);\n    }\n    else\n    {\n        _1937 = _1926;\n    }\n    bool _1948;\n    if (_1937)\n    {\n        _1948 = p.y <= (fa_fx_hi.y + _1907.y);\n    }\n    else\n    {\n        _1948 = _1937;\n    }\n    return _1948;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1962;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1968 = fa_linear_to_srgb(param);\n            _1962 = _1968;\n        }\n        else\n        {\n            _1962 = c;\n        }\n        float3 res = c;\n        int _1981 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1981; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2005 = fa_fx_texel(param_2);\n            float3 param_3 = _2005.xyz;\n            float3 _2020 = scene_rgb(param_3);\n            res = lerp(res, _2020, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1962, fa_fx_texel(param_1).xyz))) * _2005.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4594 = t;\n        _4594.w = 0.0f;\n        t = _4594;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2090 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2094 = fa_fx_p - _2090;\n        float2 param_2 = _2094;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2100 = fa_fx_p + _2090;\n        float2 param_3 = _2100;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2094;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4596 = tr;\n            _4596.w = 0.0f;\n            tr = _4596;\n        }\n        float2 param_5 = _2100;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4598 = tb;\n            _4598.w = 0.0f;\n            tb = _4598;\n        }\n        float _2129 = max(t.w, max(tr.w, tb.w));\n        float3 _2150;\n        if (_2129 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2150 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2129.xxx;\n        }\n        else\n        {\n            _2150 = t.xyz;\n        }\n        t = float4(_2150, _2129);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2173 = fa_fx_recolor(param_6);\n        float4 _4609 = t;\n        _4609.x = _2173.x;\n        _4609.y = _2173.y;\n        _4609.z = _2173.z;\n        t = _4609;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2185;\n    if (fa_fx_v > 0.5f)\n    {\n        _2185 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2185 = tex_color(param);\n    }\n    return _2185;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3008 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _3015 = fx_gi_tex.SampleLevel(light_smp, _3008, 0.0f);\n    float _3018 = _3008.x;\n    bool _3019 = _3018 >= 0.0f;\n    bool _3025;\n    if (_3019)\n    {\n        _3025 = _3008.y >= 0.0f;\n    }\n    else\n    {\n        _3025 = _3019;\n    }\n    bool _3031;\n    if (_3025)\n    {\n        _3031 = _3018 <= 1.0f;\n    }\n    else\n    {\n        _3031 = _3025;\n    }\n    bool _3037;\n    if (_3031)\n    {\n        _3037 = _3008.y <= 1.0f;\n    }\n    else\n    {\n        _3037 = _3031;\n    }\n    bool _3044;\n    if (_3037)\n    {\n        _3044 = _3015.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3044 = _3037;\n    }\n    float3 _3045;\n    if (_3044)\n    {\n        _3045 = (_3015.xyz / _3015.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3045 = 0.0f.xxx;\n    }\n    return _3045;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2982 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2982.xy, 0.0f);\n    return cookie_value(param_3) * _2982.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3067 = _753_lit.y > 0.5f;\n    if (_3067)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3103 = fa_tex_fix(param, param_1);\n        float3 _3106 = (_3103 * 2.0f) - 1.0f.xxx;\n        float _3113 = cos(params.y);\n        float _3115 = sin(params.y);\n        n = normalize(float3((float2(_3113, _3115) * _3106.x) + ((float2(-_3115, _3113) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3106.y), max(_3106.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3148 = !_3067;\n    bool _3154;\n    if (_3148)\n    {\n        _3154 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3154 = _3148;\n    }\n    float3 _3157;\n    if (_3154)\n    {\n        _3157 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3157 = _753_ambient.xyz;\n    }\n    float3 total = _3157;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3182;\n    if (_3154)\n    {\n        _3182 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3182 = _3154;\n    }\n    if (_3182)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3308;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3219;\n        if (!_3154)\n        {\n            _3219 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3219 = _3154;\n        }\n        if (_3219)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3245 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3245) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3264 = float3(_3245, _753_light_pos[i].z);\n            l = _3264 / max(length(_3264), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3245;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3245;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3067)\n        {\n            _3308 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3308 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3308));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3566 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3570 = uv * _3566;\n    float _3576 = _3566.x;\n    float _3578 = _3566.y;\n    float _3580 = clamp(shape_rs.x, 0.0f, min(_3576, _3578));\n    float2 _3591 = (abs(_3570) - _3566) + _3580.xx;\n    float d = (length(max(_3591, 0.0f.xx)) + min(max(_3591.x, _3591.y), 0.0f)) - _3580;\n    float ax = params.y;\n    bool _3612 = params.y > 15.0f;\n    if (_3612)\n    {\n        ax -= 20.0f;\n    }\n    float _3623;\n    if (ax <= (-1.5f))\n    {\n        _3623 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3623 = 0.0f;\n    }\n    if (_3623 > 0.0f)\n    {\n        float _3637 = _3623 * 0.5f;\n        d = abs(d + _3637) - _3637;\n    }\n    float _3645 = fwidth(d);\n    float _3646 = max(_3645, 9.9999997473787516355514526367188e-05f);\n    float _3656 = clamp(0.5f - (d / max(shape_rs.y, _3646)), 0.0f, 1.0f);\n    float _3661;\n    if (shape_rs.y > _3646)\n    {\n        _3661 = (_3656 * _3656) * (3.0f - (2.0f * _3656));\n    }\n    else\n    {\n        _3661 = _3656;\n    }\n    float4 c = color;\n    bool _3681 = (_3623 <= 0.0f) && (ax > (-0.5f));\n    if (_3681)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3695 = cos(ax);\n            float _3697 = sin(ax);\n            g = ((dot(_3570, float2(_3695, _3697)) / max((abs(_3695) * _3576) + (abs(_3697) * _3578), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3612)\n        {\n            float4 _3740 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3740;\n            float3 param = _3740.xyz;\n            float param_1 = xform.y;\n            float3 _3747 = fa_tex_fix(param, param_1);\n            float4 _4674 = c;\n            _4674.x = _3747.x;\n            _4674.y = _3747.y;\n            _4674.z = _3747.z;\n            c = _4674;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3759 = scene_rgb(param_2);\n            float4 _3784 = lerp(float4(color.xyz * color.w, color.w), float4(_3759 * color2.w, color2.w), g.xxxx);\n            float _3786 = _3784.w;\n            float3 _3788;\n            if (_3786 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3788 = _3784.xyz / _3786.xxx;\n            }\n            else\n            {\n                _3788 = color.xyz;\n            }\n            c = float4(_3788, _3786);\n        }\n    }\n    float4 _4683 = c;\n    _4683.w = _4683.w * _3661;\n    c = _4683;\n    if (_3681 || (shape_rs.y > 0.0f))\n    {\n        float _3829 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3838 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3838 + (_3829 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3844 = fa_srgb_to_linear(param_4);\n            float4 _4686 = c;\n            _4686.x = _3844.x;\n            _4686.y = _3844.y;\n            _4686.z = _3844.z;\n            c = _4686;\n        }\n        else\n        {\n            float4 _3854 = c;\n            float3 _3857 = _3854.xyz + (_3829 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4693 = _3854;\n            _4693.x = _3857.x;\n            _4693.y = _3857.y;\n            _4693.z = _3857.z;\n            c = _4693;\n        }\n        float4 _4698 = c;\n        _4698.w = clamp(_4698.w + ((_3829 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4698.w)), 0.0f, 1.0f);\n        c = _4698;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3345 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3349 = tex.SampleGrad(smp, fa_fx_p - _3345, fa_fx_ddx, fa_fx_ddy);\n    float _3350 = _3349.w;\n    float4 _3362 = tex.SampleGrad(smp, fa_fx_p + _3345, fa_fx_ddx, fa_fx_ddy);\n    float _3363 = _3362.w;\n    float2 _3371 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3375 = tex.SampleGrad(smp, fa_fx_p - _3371, fa_fx_ddx, fa_fx_ddy);\n    float _3376 = _3375.w;\n    float4 _3388 = tex.SampleGrad(smp, fa_fx_p + _3371, fa_fx_ddx, fa_fx_ddy);\n    float _3389 = _3388.w;\n    float _3404 = _3350 - _3363;\n    float _3407 = _3389 - _3376;\n    float _3417 = cos(params.y);\n    float _3419 = sin(params.y);\n    float2 _3445 = ((float2(_3417, _3419) * _3404) + ((float2(-_3419, _3417) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3407)) / max(length(float2(_3404, _3407)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3491 = _753_light_pos[i].xy - world_xy;\n            float _3494 = length(_3491);\n            att = pow(clamp(1.0f - (_3494 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3491 / max(_3494, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3491;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3491;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3445, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3350, _3363), min(_3376, _3389))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _759 = gl_FragCoord.xy * _753_fa_target.xy;\n    float _763 = _759.y;\n    return float2(_759.x, lerp(_763, 1.0f - _763, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _801 = base_mode < 0.5f;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0f;\n    }\n    QuadInput _4532 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _813 };\n    return _4532;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _832 = i.screen_uv.x < _829_cut;\n    bool _841;\n    if (!_832)\n    {\n        _841 = i.screen_uv.y < _829_cutY;\n    }\n    else\n    {\n        _841 = _832;\n    }\n    if (_841)\n    {\n        discard;\n    }\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _870 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _875;\n    if (fa_fx_glyph)\n    {\n        _875 = _870.x;\n    }\n    else\n    {\n        _875 = _870.w;\n    }\n    bool _888 = p.x >= lo.x;\n    bool _896;\n    if (_888)\n    {\n        _896 = p.y >= lo.y;\n    }\n    else\n    {\n        _896 = _888;\n    }\n    bool _904;\n    if (_896)\n    {\n        _904 = p.x <= hi.x;\n    }\n    else\n    {\n        _904 = _896;\n    }\n    bool _912;\n    if (_904)\n    {\n        _912 = p.y <= hi.y;\n    }\n    else\n    {\n        _912 = _904;\n    }\n    return _912 ? _875 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1137 = floor(p);\n    float2 _1140 = frac(p);\n    float2 _1149 = (_1140 * _1140) * (3.0f.xx - (_1140 * 2.0f));\n    float2 param = _1137;\n    float2 param_1 = _1137 + float2(1.0f, 0.0f);\n    float _1160 = _1149.x;\n    float2 param_2 = _1137 + float2(0.0f, 1.0f);\n    float2 param_3 = _1137 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1160), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1160), _1149.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _921 = float((i % 3) - 1);\n    float2 d = float2(_921, float((i / 3) - 1));\n    bool _929 = _921 != 0.0f;\n    bool _935;\n    if (_929)\n    {\n        _935 = d.y != 0.0f;\n    }\n    else\n    {\n        _935 = _929;\n    }\n    if (_935 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _965;\n    float _1017;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _965 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _965 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _965;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _965) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1015 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1017 = min(m, _1015);\n            }\n            else\n            {\n                _1017 = max(m, _1015);\n            }\n            m = _1017;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1038 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1054 = (radius * float(k)) / _1038;\n        float _1061 = 1.0f - (float(k - 1) / _1038);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1054) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1061 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1038 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2209 = fa_fx_p - fa_fx_lo;\n    float2 _2214 = _2209 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2218 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2219 = fa_fx_lo - _2218;\n    float2 _2224 = fa_fx_hi + _2218;\n    bool _2230 = fa_fx_p.x >= _2219.x;\n    bool _2238;\n    if (_2230)\n    {\n        _2238 = fa_fx_p.y >= _2219.y;\n    }\n    else\n    {\n        _2238 = _2230;\n    }\n    bool _2246;\n    if (_2238)\n    {\n        _2246 = fa_fx_p.x <= _2224.x;\n    }\n    else\n    {\n        _2246 = _2238;\n    }\n    bool _2254;\n    if (_2246)\n    {\n        _2254 = fa_fx_p.y <= _2224.y;\n    }\n    else\n    {\n        _2254 = _2246;\n    }\n    bool inside = _2254;\n    bool _2256 = !_2254;\n    bool _2262;\n    if (_2256)\n    {\n        _2262 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2262 = _2256;\n    }\n    if (_2262)\n    {\n        float2 _2269 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2269;\n        bool _2274 = fa_fx_in(param);\n        bool _2283;\n        if (!_2274)\n        {\n            float2 param_1 = fa_fx_p + _2269;\n            _2283 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2283 = _2274;\n        }\n        inside = _2283;\n    }\n    float _2286;\n    if (inside)\n    {\n        _2286 = c.w;\n    }\n    else\n    {\n        _2286 = 0.0f;\n    }\n    float alpha = _2286;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2219;\n    float2 param_4 = _2224;\n    float _2303 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2209) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2346 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2353 = smoothstep(_2346, _2346 + 0.0199999995529651641845703125f, n);\n        float _2357 = _2346 + fa_fx_dis_b.x;\n        alpha *= _2353;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2377 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2377, (((1.0f - smoothstep(_2357, _2357 + 0.0199999995529651641845703125f, n)) * _2353) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2416 = ((dot(_2214 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2427 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2433 = smoothstep(_2427, _2427 + 0.0199999995529651641845703125f, _2416);\n        float _2437 = _2427 + fa_fx_burn_c.x;\n        alpha *= _2433;\n        float3 _2477 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2481 = scene_rgb(param_7);\n        float3 _2484 = lerp(_2477, _2481, ((((1.0f - smoothstep(_2437, _2437 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2416)) * _2433) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2484;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2489 = scene_rgb(param_8);\n        rgb = lerp(_2484, _2489, (((1.0f - smoothstep(_2437, _2437 + 0.0199999995529651641845703125f, _2416)) * _2433) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2506 = cos(fa_fx_grad_b.w);\n        float _2509 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2214 - 0.5f.xx, float2(_2506, _2509)) / ((abs(_2506) + abs(_2509)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2537 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2537, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2572 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n        float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2588 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2588 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2572))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2572), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2219;\n        float2 param_14 = _2224;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2647 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2647, ((_2303 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2666 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2666, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2699 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2704 = 0.5f * _2699;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2722 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2722, ((1.0f - smoothstep(0.0f, _2704, abs(((dot(_2214 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2699, 1.0f + _2704, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2732;\n    if (fa_fx_pass == 2)\n    {\n        _2732 = 0.0f;\n    }\n    else\n    {\n        _2732 = color.w * fade;\n    }\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2759 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2763 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2763;\n        float2 param_23 = _2219;\n        float2 param_24 = _2224;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2759; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2763 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2219;\n            float2 param_29 = _2224;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2815 = ((s / (2.0f + float(_2759))) * fa_fx_shad_a.w) * _2732;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2819 = scene_rgb(param_30);\n        acc = float4(_2819 * _2815, _2815);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2219;\n        float2 param_33 = _2224;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2855 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2732;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2859 = scene_rgb(param_37);\n        acc = float4(_2859 * _2855, _2855) + (acc * (1.0f - _2855));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2219;\n        float2 param_40 = _2224;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2904 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2303)) * fa_fx_outl_a.w) * _2732;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2908 = scene_rgb(param_45);\n        acc = float4(_2908 * _2904, _2904) + (acc * (1.0f - _2904));\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2933 = acc;\n    float4 _2937 = float4(rgb * alpha, alpha) + (_2933 * (1.0f - alpha));\n    acc = _2937;\n    float3 _2941;\n    if (_2937.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2941 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2941 = rgb;\n    }\n    return float4(_2941, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3883 = fa_fx_v > 0.5f;\n    if (_3883)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3895 = params.x > 31.5f;\n    if (_3895)\n    {\n        mode -= 32.0f;\n    }\n    float _3903 = mode;\n    bool _3905 = _3903 > 15.5f;\n    if (_3905)\n    {\n        mode -= 16.0f;\n    }\n    float _3913 = mode;\n    bool _3915 = _3913 > 7.5f;\n    if (_3915)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3905)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3905)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3973 = fa_fx_color();\n                float4 _3975 = _3973 * color;\n                float4 param_4 = _3975;\n                float param_5 = mode;\n                float _3982 = _3975.w;\n                frag_color = float4(lit_color(param_4, param_5), _3982);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3982;\n                    float param_7 = mode;\n                    float4 _3998 = frag_color;\n                    float3 _4000 = _3998.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4000.x;\n                    frag_color.y = _4000.y;\n                    frag_color.z = _4000.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3883)\n                    {\n                        float4 _4017 = fa_fx_picture();\n                        float3 param_8 = color.xyz;\n                        float3 _4021 = fa_fx_recolor(param_8);\n                        frag_color = float4(_4021 * _4017.xyz, color.w * _4017.w);\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4053 = length(uv);\n                    float _4056 = fwidth(_4053);\n                    float _4057 = max(_4056, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4053) / _4057) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4053) / _4057) + 0.5f, 0.0f, 1.0f) * clamp(((_4053 - params.y) / _4057) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4097 = clamp(1.0f - _4053, 0.0f, 1.0f);\n                            cov = (_4097 * _4097) * (3.0f - (2.0f * _4097));\n                        }\n                    }\n                    float3 _4106;\n                    if (_3905)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4106 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4106 = color.xyz;\n                    }\n                    frag_color = float4(_4106, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4171 = fa_tex_fix(param_11, param_12);\n            e *= _4171;\n        }\n        float4 _4175 = frag_color;\n        float3 _4177 = _4175.xyz + e;\n        frag_color.x = _4177.x;\n        frag_color.y = _4177.y;\n        frag_color.z = _4177.z;\n    }\n    float param_13 = mode;\n    QuadInput _4187 = fa_quad_input(param_13);\n    float4 _4512 = frag_color;\n    fa_inst_load();\n    QuadInput _4511 = { fa_fx_p, _4187.color, _4187.world_pos, _4187.screen_uv, _4187.time, _4187.mode, _4187.custom, _4187.life };\n    QuadInput param_14 = _4511;\n    QuadSurface _4514 = { _4512 };\n    QuadSurface param_15 = _4514;\n    fragment(param_14, param_15);\n    _4512 = param_15.color;\n    frag_color = param_15.color;\n    if (_3883)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3895)\n    {\n        float4 _4212 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4217 = scene_rgb(param_17);\n        float3 _4221 = lerp(_4212.xyz, _4217, color2.w.xxx);\n        frag_color.x = _4221.x;\n        frag_color.y = _4221.y;\n        frag_color.z = _4221.z;\n    }\n    if (_3915)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4244 = _753_fog_col.w > 0.0f;\n    bool _4252;\n    if (!_4244)\n    {\n        _4252 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4252 = _4244;\n    }\n    if (_4252)\n    {\n        float3 _4266 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4272 = dot(_4266, _753_fog_c.xyz);\n        bool _4276 = _753_fog_c.w > 0.5f;\n        float _4277;\n        if (_4276)\n        {\n            _4277 = _4272;\n        }\n        else\n        {\n            _4277 = length(_4266);\n        }\n        float _4289 = _4277 - _753_fog_b.x;\n        if (_4289 > 0.0f)\n        {\n            float _4298 = _753_fog_col.w * _4289;\n            float tau = _4298 * _4298;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4314;\n                if (_4276)\n                {\n                    _4314 = world_xy.y - (_753_fog_c.y * _4272);\n                }\n                else\n                {\n                    _4314 = _753_fog_eye.y;\n                }\n                float _4335 = lerp(_4314, world_xy.y, clamp(_753_fog_b.x / _4277, 0.0f, 1.0f));\n                float _4339 = world_xy.y - _4335;\n                float _4344 = _4335 - _753_fog_b.z;\n                float _4349 = world_xy.y - _753_fog_b.z;\n                bool _4352 = _4344 <= 0.0f;\n                bool _4353 = !_4352;\n                bool _4359;\n                if (_4353)\n                {\n                    _4359 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4359 = _4352;\n                }\n                float _4360;\n                if (_4359)\n                {\n                    _4360 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4360 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4344, 80.0f));\n                }\n                bool _4387;\n                if (_4353)\n                {\n                    _4387 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4387 = _4352;\n                }\n                float _4388;\n                if (_4387)\n                {\n                    _4388 = _753_fog_b.y * _4344;\n                }\n                else\n                {\n                    _4388 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4344, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4413 = _4349 <= 0.0f;\n                bool _4420;\n                if (!_4413)\n                {\n                    _4420 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4420 = _4413;\n                }\n                float _4421;\n                if (_4420)\n                {\n                    _4421 = _753_fog_b.y * _4349;\n                }\n                else\n                {\n                    _4421 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4349, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4448;\n                if (abs(_4339) < 0.001000000047497451305389404296875f)\n                {\n                    _4448 = _4360;\n                }\n                else\n                {\n                    _4448 = (_4421 - _4388) / _4339;\n                }\n                tau += (_4289 * max(_4448, 0.0f));\n            }\n            float4 _4471 = frag_color;\n            float3 _4479 = lerp(_4471.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4479.x;\n            frag_color.y = _4479.y;\n            frag_color.z = _4479.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_753",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_829",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _217_cut : packoffset(c0);\n    float _217_fa_pad0 : packoffset(c0.y);\n    float _217_fa_pad1 : packoffset(c0.z);\n    float _217_fa_pad2 : packoffset(c0.w);\n    float _217_cutY : packoffset(c1);\n    float _217_fa_pad3 : packoffset(c1.y);\n    float _217_fa_pad4 : packoffset(c1.z);\n    float _217_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _332 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _332;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _220 = i.screen_uv.x < _217_cut;\n    bool _229;\n    if (!_220)\n    {\n        _229 = i.screen_uv.y < _217_cutY;\n    }\n    else\n    {\n        _229 = _220;\n    }\n    if (_229)\n    {\n        discard;\n    }\n}\n\nvoid frag_main()\n{\n    float4 _245 = tex.Sample(smp, uv);\n    float3 param = _245.xyz;\n    float param_1 = xform.y;\n    float3 _256 = fa_tex_fix(param, param_1);\n    frag_color = float4(_256, _245.w) * color;\n    float param_2 = 0.0f;\n    float4 _312 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _314 = { _312 };\n    QuadSurface param_4 = _314;\n    fragment(param_3, param_4);\n    _312 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_217",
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
