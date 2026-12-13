{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "c3bc46b53327944aca6d6f09486c3359dafcd9a822b64afdd90f1996a2c43c68",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _171 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _171;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_target : packoffset(c58);\n    float4 _753_fx_emit : packoffset(c59);\n    float4 _753_fx_emit_uv : packoffset(c60);\n    float4 _753_fx_rim : packoffset(c61);\n    float4 _753_fx_rim_uv : packoffset(c62);\n    float4 _753_light_cookie[16] : packoffset(c63);\n    float4 _753_light_cookie_xf[16] : packoffset(c79);\n    float4 _753_fa_scene : packoffset(c95);\n    float4 _753_fa_world_uv[3] : packoffset(c96);\n    float4 _753_gi_xf : packoffset(c99);\n    float4 _753_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1102 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1112 = _1102 + dot(_1102, _1102.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1112.x + _1112.y) * _1112.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1197 = int(fa_fx_v + 0.5f);\n    int t = _1197;\n    int param = _1197;\n    float4 _1201 = fa_fx_texel(param);\n    float4 h0 = _1201;\n    fa_fx_glyph = _1201.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1228 = t;\n        int _1229 = _1228 + int(h0.x - 0.5f);\n        t = _1229;\n        int param_2 = _1229;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1237 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1242 = fa_fx_texel(param_4);\n    t += 3;\n    int _1249 = int(h0.x + 0.5f);\n    fa_fx_mask = _1249;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1242.xy;\n    float2 cell = gcell;\n    float2 _1264;\n    if (fa_fx_glyph)\n    {\n        _1264 = gframe.xy;\n    }\n    else\n    {\n        _1264 = _1237.xy;\n    }\n    float2 lo = _1264;\n    float2 _1275;\n    if (fa_fx_glyph)\n    {\n        _1275 = gframe.zw;\n    }\n    else\n    {\n        _1275 = _1237.zw;\n    }\n    float2 hi = _1275;\n    if (h0.y > 0.5f)\n    {\n        float2 _1291 = _1237.xy;\n        float2 _1294 = _1237.zw;\n        float2 _1298 = floor(((uv - _1291) / _1294) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1298;\n        float2 _1305 = _1291 + (_1298 * _1294);\n        lo = _1305;\n        hi = _1305 + _1242.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1249 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1249 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1249 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1249 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1249 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1249 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1249 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1249 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1453 = (_1249 & 256) != 0;\n    if (_1453)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1249 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1477 = (_1249 & 1024) != 0;\n    if (_1477)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1489 = (_1249 & 2048) != 0;\n    if (_1489)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1501 = (_1249 & 4096) != 0;\n    if (_1501)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1249 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1249 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1249 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1249 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1580 = (_1249 & 131072) != 0;\n    if (_1580)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1249 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1609 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1489)\n        {\n            float _1623 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1628 = (lo + hi) * 0.5f;\n            p = _1628 + ((p - _1628) * float2(1.0f / _1623, _1623));\n        }\n        if (_1580)\n        {\n            float _1648;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1648 = 1.0f - _1609.y;\n            }\n            else\n            {\n                _1648 = _1609.y;\n            }\n            float _1658 = clamp(_1648, 0.0f, 1.0f);\n            float2 _4558 = p;\n            _4558.x = _4558.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1658) * _1658) * fa_fx_upp.x);\n            p = _4558;\n        }\n        if (_1477)\n        {\n            float2 _1692 = (p - lo) / fa_fx_upp;\n            float _1697 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1701 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1692.y * _1697) + _1701), fa_fx_wave.y * sin((_1692.x * _1697) + _1701)) * fa_fx_upp);\n        }\n        if (_1453)\n        {\n            float _1746 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1746, fa_fx_glitch.w);\n            float2 param_34 = float2(_1746 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4567 = p;\n                _4567.x = _4567.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4567;\n            }\n        }\n        if (_1501)\n        {\n            float2 _1795 = (p - lo) / fa_fx_upp;\n            float2 _1801 = (hi - lo) / fa_fx_upp;\n            float2 _1820 = lo + ((floor((floor(_1795 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1823 = _1795.x;\n            bool _1824 = _1823 >= 0.0f;\n            bool _1830;\n            if (_1824)\n            {\n                _1830 = _1795.y >= 0.0f;\n            }\n            else\n            {\n                _1830 = _1824;\n            }\n            bool _1838;\n            if (_1830)\n            {\n                _1838 = _1823 <= _1801.x;\n            }\n            else\n            {\n                _1838 = _1830;\n            }\n            bool _1846;\n            if (_1838)\n            {\n                _1846 = _1795.y <= _1801.y;\n            }\n            else\n            {\n                _1846 = _1838;\n            }\n            float2 _1848;\n            if (_1846)\n            {\n                float2 _1854 = fa_fx_upp * 0.5f;\n                _1848 = clamp(_1820, lo + _1854, hi - _1854);\n            }\n            else\n            {\n                _1848 = _1820;\n            }\n            p = _1848;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1870 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1870.x);\n    }\n    float3 param = _1870.xyz;\n    float param_1 = xform.y;\n    float3 _1884 = fa_tex_fix(param, param_1);\n    return float4(_1884, _1870.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1896 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1902 = _1896.x;\n    bool _1904 = p.x >= (fa_fx_lo.x - _1902);\n    bool _1915;\n    if (_1904)\n    {\n        _1915 = p.y >= (fa_fx_lo.y - _1896.y);\n    }\n    else\n    {\n        _1915 = _1904;\n    }\n    bool _1926;\n    if (_1915)\n    {\n        _1926 = p.x <= (fa_fx_hi.x + _1902);\n    }\n    else\n    {\n        _1926 = _1915;\n    }\n    bool _1937;\n    if (_1926)\n    {\n        _1937 = p.y <= (fa_fx_hi.y + _1896.y);\n    }\n    else\n    {\n        _1937 = _1926;\n    }\n    return _1937;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1951;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1957 = fa_linear_to_srgb(param);\n            _1951 = _1957;\n        }\n        else\n        {\n            _1951 = c;\n        }\n        float3 res = c;\n        int _1970 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1970; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _1994 = fa_fx_texel(param_2);\n            float3 param_3 = _1994.xyz;\n            float3 _2009 = scene_rgb(param_3);\n            res = lerp(res, _2009, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1951, fa_fx_texel(param_1).xyz))) * _1994.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4583 = t;\n        _4583.w = 0.0f;\n        t = _4583;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2079 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2083 = fa_fx_p - _2079;\n        float2 param_2 = _2083;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2089 = fa_fx_p + _2079;\n        float2 param_3 = _2089;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2083;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4585 = tr;\n            _4585.w = 0.0f;\n            tr = _4585;\n        }\n        float2 param_5 = _2089;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4587 = tb;\n            _4587.w = 0.0f;\n            tb = _4587;\n        }\n        float _2118 = max(t.w, max(tr.w, tb.w));\n        float3 _2139;\n        if (_2118 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2139 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2118.xxx;\n        }\n        else\n        {\n            _2139 = t.xyz;\n        }\n        t = float4(_2139, _2118);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2162 = fa_fx_recolor(param_6);\n        float4 _4598 = t;\n        _4598.x = _2162.x;\n        _4598.y = _2162.y;\n        _4598.z = _2162.z;\n        t = _4598;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2174;\n    if (fa_fx_v > 0.5f)\n    {\n        _2174 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2174 = tex_color(param);\n    }\n    return _2174;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2997 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _3004 = fx_gi_tex.SampleLevel(light_smp, _2997, 0.0f);\n    float _3007 = _2997.x;\n    bool _3008 = _3007 >= 0.0f;\n    bool _3014;\n    if (_3008)\n    {\n        _3014 = _2997.y >= 0.0f;\n    }\n    else\n    {\n        _3014 = _3008;\n    }\n    bool _3020;\n    if (_3014)\n    {\n        _3020 = _3007 <= 1.0f;\n    }\n    else\n    {\n        _3020 = _3014;\n    }\n    bool _3026;\n    if (_3020)\n    {\n        _3026 = _2997.y <= 1.0f;\n    }\n    else\n    {\n        _3026 = _3020;\n    }\n    bool _3033;\n    if (_3026)\n    {\n        _3033 = _3004.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3033 = _3026;\n    }\n    float3 _3034;\n    if (_3033)\n    {\n        _3034 = (_3004.xyz / _3004.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3034 = 0.0f.xxx;\n    }\n    return _3034;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2971 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2971.xy, 0.0f);\n    return cookie_value(param_3) * _2971.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3056 = _753_lit.y > 0.5f;\n    if (_3056)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3092 = fa_tex_fix(param, param_1);\n        float3 _3095 = (_3092 * 2.0f) - 1.0f.xxx;\n        float _3102 = cos(params.y);\n        float _3104 = sin(params.y);\n        n = normalize(float3((float2(_3102, _3104) * _3095.x) + ((float2(-_3104, _3102) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3095.y), max(_3095.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3137 = !_3056;\n    bool _3143;\n    if (_3137)\n    {\n        _3143 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3143 = _3137;\n    }\n    float3 _3146;\n    if (_3143)\n    {\n        _3146 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3146 = _753_ambient.xyz;\n    }\n    float3 total = _3146;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3171;\n    if (_3143)\n    {\n        _3171 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3171 = _3143;\n    }\n    if (_3171)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3297;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3208;\n        if (!_3143)\n        {\n            _3208 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3208 = _3143;\n        }\n        if (_3208)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3234 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3234) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3253 = float3(_3234, _753_light_pos[i].z);\n            l = _3253 / max(length(_3253), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3234;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3234;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3056)\n        {\n            _3297 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3297 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3297));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3555 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3559 = uv * _3555;\n    float _3565 = _3555.x;\n    float _3567 = _3555.y;\n    float _3569 = clamp(shape_rs.x, 0.0f, min(_3565, _3567));\n    float2 _3580 = (abs(_3559) - _3555) + _3569.xx;\n    float d = (length(max(_3580, 0.0f.xx)) + min(max(_3580.x, _3580.y), 0.0f)) - _3569;\n    float ax = params.y;\n    bool _3601 = params.y > 15.0f;\n    if (_3601)\n    {\n        ax -= 20.0f;\n    }\n    float _3612;\n    if (ax <= (-1.5f))\n    {\n        _3612 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3612 = 0.0f;\n    }\n    if (_3612 > 0.0f)\n    {\n        float _3626 = _3612 * 0.5f;\n        d = abs(d + _3626) - _3626;\n    }\n    float _3634 = fwidth(d);\n    float _3635 = max(_3634, 9.9999997473787516355514526367188e-05f);\n    float _3645 = clamp(0.5f - (d / max(shape_rs.y, _3635)), 0.0f, 1.0f);\n    float _3650;\n    if (shape_rs.y > _3635)\n    {\n        _3650 = (_3645 * _3645) * (3.0f - (2.0f * _3645));\n    }\n    else\n    {\n        _3650 = _3645;\n    }\n    float4 c = color;\n    bool _3670 = (_3612 <= 0.0f) && (ax > (-0.5f));\n    if (_3670)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3684 = cos(ax);\n            float _3686 = sin(ax);\n            g = ((dot(_3559, float2(_3684, _3686)) / max((abs(_3684) * _3565) + (abs(_3686) * _3567), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3601)\n        {\n            float4 _3729 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3729;\n            float3 param = _3729.xyz;\n            float param_1 = xform.y;\n            float3 _3736 = fa_tex_fix(param, param_1);\n            float4 _4663 = c;\n            _4663.x = _3736.x;\n            _4663.y = _3736.y;\n            _4663.z = _3736.z;\n            c = _4663;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3748 = scene_rgb(param_2);\n            float4 _3773 = lerp(float4(color.xyz * color.w, color.w), float4(_3748 * color2.w, color2.w), g.xxxx);\n            float _3775 = _3773.w;\n            float3 _3777;\n            if (_3775 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3777 = _3773.xyz / _3775.xxx;\n            }\n            else\n            {\n                _3777 = color.xyz;\n            }\n            c = float4(_3777, _3775);\n        }\n    }\n    float4 _4672 = c;\n    _4672.w = _4672.w * _3650;\n    c = _4672;\n    if (_3670 || (shape_rs.y > 0.0f))\n    {\n        float _3818 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3827 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3827 + (_3818 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3833 = fa_srgb_to_linear(param_4);\n            float4 _4675 = c;\n            _4675.x = _3833.x;\n            _4675.y = _3833.y;\n            _4675.z = _3833.z;\n            c = _4675;\n        }\n        else\n        {\n            float4 _3843 = c;\n            float3 _3846 = _3843.xyz + (_3818 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4682 = _3843;\n            _4682.x = _3846.x;\n            _4682.y = _3846.y;\n            _4682.z = _3846.z;\n            c = _4682;\n        }\n        float4 _4687 = c;\n        _4687.w = clamp(_4687.w + ((_3818 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4687.w)), 0.0f, 1.0f);\n        c = _4687;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3334 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3338 = tex.SampleGrad(smp, fa_fx_p - _3334, fa_fx_ddx, fa_fx_ddy);\n    float _3339 = _3338.w;\n    float4 _3351 = tex.SampleGrad(smp, fa_fx_p + _3334, fa_fx_ddx, fa_fx_ddy);\n    float _3352 = _3351.w;\n    float2 _3360 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3364 = tex.SampleGrad(smp, fa_fx_p - _3360, fa_fx_ddx, fa_fx_ddy);\n    float _3365 = _3364.w;\n    float4 _3377 = tex.SampleGrad(smp, fa_fx_p + _3360, fa_fx_ddx, fa_fx_ddy);\n    float _3378 = _3377.w;\n    float _3393 = _3339 - _3352;\n    float _3396 = _3378 - _3365;\n    float _3406 = cos(params.y);\n    float _3408 = sin(params.y);\n    float2 _3434 = ((float2(_3406, _3408) * _3393) + ((float2(-_3408, _3406) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3396)) / max(length(float2(_3393, _3396)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3480 = _753_light_pos[i].xy - world_xy;\n            float _3483 = length(_3480);\n            att = pow(clamp(1.0f - (_3483 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3480 / max(_3483, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3480;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3480;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3434, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3339, _3352), min(_3365, _3378))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _759 = gl_FragCoord.xy * _753_fa_target.xy;\n    float _763 = _759.y;\n    return float2(_759.x, lerp(_763, 1.0f - _763, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _801 = base_mode < 0.5f;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0f;\n    }\n    QuadInput _4521 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _813 };\n    return _4521;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _859 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _864;\n    if (fa_fx_glyph)\n    {\n        _864 = _859.x;\n    }\n    else\n    {\n        _864 = _859.w;\n    }\n    bool _877 = p.x >= lo.x;\n    bool _885;\n    if (_877)\n    {\n        _885 = p.y >= lo.y;\n    }\n    else\n    {\n        _885 = _877;\n    }\n    bool _893;\n    if (_885)\n    {\n        _893 = p.x <= hi.x;\n    }\n    else\n    {\n        _893 = _885;\n    }\n    bool _901;\n    if (_893)\n    {\n        _901 = p.y <= hi.y;\n    }\n    else\n    {\n        _901 = _893;\n    }\n    return _901 ? _864 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1126 = floor(p);\n    float2 _1129 = frac(p);\n    float2 _1138 = (_1129 * _1129) * (3.0f.xx - (_1129 * 2.0f));\n    float2 param = _1126;\n    float2 param_1 = _1126 + float2(1.0f, 0.0f);\n    float _1149 = _1138.x;\n    float2 param_2 = _1126 + float2(0.0f, 1.0f);\n    float2 param_3 = _1126 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1149), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1149), _1138.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _910 = float((i % 3) - 1);\n    float2 d = float2(_910, float((i / 3) - 1));\n    bool _918 = _910 != 0.0f;\n    bool _924;\n    if (_918)\n    {\n        _924 = d.y != 0.0f;\n    }\n    else\n    {\n        _924 = _918;\n    }\n    if (_924 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _954;\n    float _1006;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _954 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _954 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _954;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _954) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1004 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1006 = min(m, _1004);\n            }\n            else\n            {\n                _1006 = max(m, _1004);\n            }\n            m = _1006;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1027 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1043 = (radius * float(k)) / _1027;\n        float _1050 = 1.0f - (float(k - 1) / _1027);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1043) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1050 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1027 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2198 = fa_fx_p - fa_fx_lo;\n    float2 _2203 = _2198 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2207 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2208 = fa_fx_lo - _2207;\n    float2 _2213 = fa_fx_hi + _2207;\n    bool _2219 = fa_fx_p.x >= _2208.x;\n    bool _2227;\n    if (_2219)\n    {\n        _2227 = fa_fx_p.y >= _2208.y;\n    }\n    else\n    {\n        _2227 = _2219;\n    }\n    bool _2235;\n    if (_2227)\n    {\n        _2235 = fa_fx_p.x <= _2213.x;\n    }\n    else\n    {\n        _2235 = _2227;\n    }\n    bool _2243;\n    if (_2235)\n    {\n        _2243 = fa_fx_p.y <= _2213.y;\n    }\n    else\n    {\n        _2243 = _2235;\n    }\n    bool inside = _2243;\n    bool _2245 = !_2243;\n    bool _2251;\n    if (_2245)\n    {\n        _2251 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2251 = _2245;\n    }\n    if (_2251)\n    {\n        float2 _2258 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2258;\n        bool _2263 = fa_fx_in(param);\n        bool _2272;\n        if (!_2263)\n        {\n            float2 param_1 = fa_fx_p + _2258;\n            _2272 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2272 = _2263;\n        }\n        inside = _2272;\n    }\n    float _2275;\n    if (inside)\n    {\n        _2275 = c.w;\n    }\n    else\n    {\n        _2275 = 0.0f;\n    }\n    float alpha = _2275;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2208;\n    float2 param_4 = _2213;\n    float _2292 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2198) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2335 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2342 = smoothstep(_2335, _2335 + 0.0199999995529651641845703125f, n);\n        float _2346 = _2335 + fa_fx_dis_b.x;\n        alpha *= _2342;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2366 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2366, (((1.0f - smoothstep(_2346, _2346 + 0.0199999995529651641845703125f, n)) * _2342) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2405 = ((dot(_2203 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2416 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2422 = smoothstep(_2416, _2416 + 0.0199999995529651641845703125f, _2405);\n        float _2426 = _2416 + fa_fx_burn_c.x;\n        alpha *= _2422;\n        float3 _2466 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2470 = scene_rgb(param_7);\n        float3 _2473 = lerp(_2466, _2470, ((((1.0f - smoothstep(_2426, _2426 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2405)) * _2422) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2473;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2478 = scene_rgb(param_8);\n        rgb = lerp(_2473, _2478, (((1.0f - smoothstep(_2426, _2426 + 0.0199999995529651641845703125f, _2405)) * _2422) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2495 = cos(fa_fx_grad_b.w);\n        float _2498 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2203 - 0.5f.xx, float2(_2495, _2498)) / ((abs(_2495) + abs(_2498)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2526 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2526, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2561 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n        float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2577 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2577 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2561))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2561), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2208;\n        float2 param_14 = _2213;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2636 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2636, ((_2292 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2655 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2655, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2688 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2693 = 0.5f * _2688;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2711 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2711, ((1.0f - smoothstep(0.0f, _2693, abs(((dot(_2203 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2688, 1.0f + _2693, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2721;\n    if (fa_fx_pass == 2)\n    {\n        _2721 = 0.0f;\n    }\n    else\n    {\n        _2721 = color.w * fade;\n    }\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2748 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2752 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2752;\n        float2 param_23 = _2208;\n        float2 param_24 = _2213;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2748; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2752 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2208;\n            float2 param_29 = _2213;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2804 = ((s / (2.0f + float(_2748))) * fa_fx_shad_a.w) * _2721;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2808 = scene_rgb(param_30);\n        acc = float4(_2808 * _2804, _2804);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2208;\n        float2 param_33 = _2213;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2844 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2721;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2848 = scene_rgb(param_37);\n        acc = float4(_2848 * _2844, _2844) + (acc * (1.0f - _2844));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2208;\n        float2 param_40 = _2213;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2893 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2292)) * fa_fx_outl_a.w) * _2721;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2897 = scene_rgb(param_45);\n        acc = float4(_2897 * _2893, _2893) + (acc * (1.0f - _2893));\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2922 = acc;\n    float4 _2926 = float4(rgb * alpha, alpha) + (_2922 * (1.0f - alpha));\n    acc = _2926;\n    float3 _2930;\n    if (_2926.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2930 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2930 = rgb;\n    }\n    return float4(_2930, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3872 = fa_fx_v > 0.5f;\n    if (_3872)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3884 = params.x > 31.5f;\n    if (_3884)\n    {\n        mode -= 32.0f;\n    }\n    float _3892 = mode;\n    bool _3894 = _3892 > 15.5f;\n    if (_3894)\n    {\n        mode -= 16.0f;\n    }\n    float _3902 = mode;\n    bool _3904 = _3902 > 7.5f;\n    if (_3904)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3894)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3894)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3962 = fa_fx_color();\n                float4 _3964 = _3962 * color;\n                float4 param_4 = _3964;\n                float param_5 = mode;\n                float _3971 = _3964.w;\n                frag_color = float4(lit_color(param_4, param_5), _3971);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3971;\n                    float param_7 = mode;\n                    float4 _3987 = frag_color;\n                    float3 _3989 = _3987.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3989.x;\n                    frag_color.y = _3989.y;\n                    frag_color.z = _3989.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3872)\n                    {\n                        float4 _4006 = fa_fx_picture();\n                        float3 param_8 = color.xyz;\n                        float3 _4010 = fa_fx_recolor(param_8);\n                        frag_color = float4(_4010 * _4006.xyz, color.w * _4006.w);\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4042 = length(uv);\n                    float _4045 = fwidth(_4042);\n                    float _4046 = max(_4045, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4042) / _4046) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4042) / _4046) + 0.5f, 0.0f, 1.0f) * clamp(((_4042 - params.y) / _4046) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4086 = clamp(1.0f - _4042, 0.0f, 1.0f);\n                            cov = (_4086 * _4086) * (3.0f - (2.0f * _4086));\n                        }\n                    }\n                    float3 _4095;\n                    if (_3894)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4095 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4095 = color.xyz;\n                    }\n                    frag_color = float4(_4095, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4160 = fa_tex_fix(param_11, param_12);\n            e *= _4160;\n        }\n        float4 _4164 = frag_color;\n        float3 _4166 = _4164.xyz + e;\n        frag_color.x = _4166.x;\n        frag_color.y = _4166.y;\n        frag_color.z = _4166.z;\n    }\n    float param_13 = mode;\n    QuadInput _4176 = fa_quad_input(param_13);\n    float4 _4501 = frag_color;\n    fa_inst_load();\n    QuadInput _4500 = { fa_fx_p, _4176.color, _4176.world_pos, _4176.screen_uv, _4176.time, _4176.mode, _4176.custom, _4176.life };\n    QuadInput param_14 = _4500;\n    QuadSurface _4503 = { _4501 };\n    QuadSurface param_15 = _4503;\n    fragment(param_14, param_15);\n    _4501 = param_15.color;\n    frag_color = param_15.color;\n    if (_3872)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3884)\n    {\n        float4 _4201 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4206 = scene_rgb(param_17);\n        float3 _4210 = lerp(_4201.xyz, _4206, color2.w.xxx);\n        frag_color.x = _4210.x;\n        frag_color.y = _4210.y;\n        frag_color.z = _4210.z;\n    }\n    if (_3904)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4233 = _753_fog_col.w > 0.0f;\n    bool _4241;\n    if (!_4233)\n    {\n        _4241 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4241 = _4233;\n    }\n    if (_4241)\n    {\n        float3 _4255 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4261 = dot(_4255, _753_fog_c.xyz);\n        bool _4265 = _753_fog_c.w > 0.5f;\n        float _4266;\n        if (_4265)\n        {\n            _4266 = _4261;\n        }\n        else\n        {\n            _4266 = length(_4255);\n        }\n        float _4278 = _4266 - _753_fog_b.x;\n        if (_4278 > 0.0f)\n        {\n            float _4287 = _753_fog_col.w * _4278;\n            float tau = _4287 * _4287;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4303;\n                if (_4265)\n                {\n                    _4303 = world_xy.y - (_753_fog_c.y * _4261);\n                }\n                else\n                {\n                    _4303 = _753_fog_eye.y;\n                }\n                float _4324 = lerp(_4303, world_xy.y, clamp(_753_fog_b.x / _4266, 0.0f, 1.0f));\n                float _4328 = world_xy.y - _4324;\n                float _4333 = _4324 - _753_fog_b.z;\n                float _4338 = world_xy.y - _753_fog_b.z;\n                bool _4341 = _4333 <= 0.0f;\n                bool _4342 = !_4341;\n                bool _4348;\n                if (_4342)\n                {\n                    _4348 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4348 = _4341;\n                }\n                float _4349;\n                if (_4348)\n                {\n                    _4349 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4349 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4333, 80.0f));\n                }\n                bool _4376;\n                if (_4342)\n                {\n                    _4376 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4376 = _4341;\n                }\n                float _4377;\n                if (_4376)\n                {\n                    _4377 = _753_fog_b.y * _4333;\n                }\n                else\n                {\n                    _4377 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4333, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4402 = _4338 <= 0.0f;\n                bool _4409;\n                if (!_4402)\n                {\n                    _4409 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4409 = _4402;\n                }\n                float _4410;\n                if (_4409)\n                {\n                    _4410 = _753_fog_b.y * _4338;\n                }\n                else\n                {\n                    _4410 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4338, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4437;\n                if (abs(_4328) < 0.001000000047497451305389404296875f)\n                {\n                    _4437 = _4349;\n                }\n                else\n                {\n                    _4437 = (_4410 - _4377) / _4328;\n                }\n                tau += (_4278 * max(_4437, 0.0f));\n            }\n            float4 _4460 = frag_color;\n            float3 _4468 = lerp(_4460.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4468.x;\n            frag_color.y = _4468.y;\n            frag_color.z = _4468.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _321 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _321;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvoid frag_main()\n{\n    float4 _234 = tex.Sample(smp, uv);\n    float3 param = _234.xyz;\n    float param_1 = xform.y;\n    float3 _245 = fa_tex_fix(param, param_1);\n    frag_color = float4(_245, _234.w) * color;\n    float param_2 = 0.0f;\n    float4 _301 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _303 = { _301 };\n    QuadSurface param_4 = _303;\n    fragment(param_3, param_4);\n    _301 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
