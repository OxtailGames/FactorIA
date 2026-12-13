{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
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
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _748_lit : packoffset(c0);\n    float4 _748_ambient : packoffset(c1);\n    float4 _748_normal_uv : packoffset(c2);\n    float4 _748_flat_ambient : packoffset(c3);\n    float4 _748_light_map : packoffset(c4);\n    float4 _748_light_pos[16] : packoffset(c5);\n    float4 _748_light_color[16] : packoffset(c21);\n    float4 _748_light_shadow_v[16] : packoffset(c37);\n    float4 _748_fog_col : packoffset(c53);\n    float4 _748_fog_b : packoffset(c54);\n    float4 _748_fog_c : packoffset(c55);\n    float4 _748_fog_eye : packoffset(c56);\n    float4 _748_fa_time : packoffset(c57);\n    float4 _748_fa_target : packoffset(c58);\n    float4 _748_fx_emit : packoffset(c59);\n    float4 _748_fx_emit_uv : packoffset(c60);\n    float4 _748_fx_rim : packoffset(c61);\n    float4 _748_fx_rim_uv : packoffset(c62);\n    float4 _748_light_cookie[16] : packoffset(c63);\n    float4 _748_light_cookie_xf[16] : packoffset(c79);\n    float4 _748_fa_scene : packoffset(c95);\n    float4 _748_fa_world_uv[3] : packoffset(c96);\n    float4 _748_gi_xf : packoffset(c99);\n    float4 _748_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _868_amount : packoffset(c0);\n    float _868_fa_pad0 : packoffset(c0.y);\n    float _868_fa_pad1 : packoffset(c0.z);\n    float _868_fa_pad2 : packoffset(c0.w);\n    float _868_dx : packoffset(c1);\n    float _868_fa_pad3 : packoffset(c1.y);\n    float _868_fa_pad4 : packoffset(c1.z);\n    float _868_fa_pad5 : packoffset(c1.w);\n    float _868_dy : packoffset(c2);\n    float _868_fa_pad6 : packoffset(c2.y);\n    float _868_fa_pad7 : packoffset(c2.z);\n    float _868_fa_pad8 : packoffset(c2.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_scene_tex : register(t7);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float fa_fx_time;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1130 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1140 = _1130 + dot(_1130, _1130.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1140.x + _1140.y) * _1140.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1224 = int(fa_fx_v + 0.5f);\n    int t = _1224;\n    int param = _1224;\n    float4 _1228 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1233 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1238 = fa_fx_texel(param_2);\n    t += 3;\n    int _1245 = int(_1228.x + 0.5f);\n    fa_fx_mask = _1245;\n    fa_fx_grain = _1228.z;\n    fa_fx_time = _1228.w;\n    fa_fx_upp = _1238.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1263 = _1233.xy;\n    float2 lo = _1263;\n    float2 _1266 = _1233.zw;\n    float2 hi = _1266;\n    if (_1228.y > 0.5f)\n    {\n        float2 _1281 = floor(((uv - _1263) / _1266) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1281;\n        float2 _1288 = _1263 + (_1281 * _1266);\n        lo = _1288;\n        hi = _1288 + _1238.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1245 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1245 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1245 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1245 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1245 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1245 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1245 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1245 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1436 = (_1245 & 256) != 0;\n    if (_1436)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1245 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1460 = (_1245 & 1024) != 0;\n    if (_1460)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1472 = (_1245 & 2048) != 0;\n    if (_1472)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1484 = (_1245 & 4096) != 0;\n    if (_1484)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1245 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1245 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1245 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1245 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1563 = (_1245 & 131072) != 0;\n    if (_1563)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1245 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1592 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1472)\n        {\n            float _1610 = 1.0f + (fa_fx_wob.x * sin((6.283185482025146484375f * fa_fx_wob.y) * fa_fx_time));\n            float2 _1615 = (lo + hi) * 0.5f;\n            p = _1615 + ((p - _1615) * float2(1.0f / _1610, _1610));\n        }\n        if (_1563)\n        {\n            float _1635;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1635 = 1.0f - _1592.y;\n            }\n            else\n            {\n                _1635 = _1592.y;\n            }\n            float _1645 = clamp(_1635, 0.0f, 1.0f);\n            float2 _4485 = p;\n            _4485.x = _4485.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375f * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125f))) + fa_fx_wind.z) * _1645) * _1645) * fa_fx_upp.x);\n            p = _4485;\n        }\n        if (_1460)\n        {\n            float2 _1686 = (p - lo) / fa_fx_upp;\n            float _1691 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1697 = (6.283185482025146484375f * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1686.y * _1691) + _1697), fa_fx_wave.y * sin((_1686.x * _1691) + _1697)) * fa_fx_upp);\n        }\n        if (_1436)\n        {\n            float _1742 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float _1749 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0f);\n            float2 param_31 = float2(_1742, _1749);\n            float2 param_32 = float2(_1742 + 37.0f, _1749 + 11.0f);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4494 = p;\n                _4494.x = _4494.x + ((((fa_fx_hash(param_32) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4494;\n            }\n        }\n        if (_1484)\n        {\n            float2 _1795 = (p - lo) / fa_fx_upp;\n            float2 _1801 = (hi - lo) / fa_fx_upp;\n            float2 _1820 = lo + ((floor((floor(_1795 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1823 = _1795.x;\n            bool _1824 = _1823 >= 0.0f;\n            bool _1830;\n            if (_1824)\n            {\n                _1830 = _1795.y >= 0.0f;\n            }\n            else\n            {\n                _1830 = _1824;\n            }\n            bool _1838;\n            if (_1830)\n            {\n                _1838 = _1823 <= _1801.x;\n            }\n            else\n            {\n                _1838 = _1830;\n            }\n            bool _1846;\n            if (_1838)\n            {\n                _1846 = _1795.y <= _1801.y;\n            }\n            else\n            {\n                _1846 = _1838;\n            }\n            float2 _1848;\n            if (_1846)\n            {\n                float2 _1854 = fa_fx_upp * 0.5f;\n                _1848 = clamp(_1820, lo + _1854, hi - _1854);\n            }\n            else\n            {\n                _1848 = _1820;\n            }\n            p = _1848;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1870 = tex.SampleLevel(smp, p, 0.0f);\n    float3 param = _1870.xyz;\n    float param_1 = xform.y;\n    float3 _1877 = fa_tex_fix(param, param_1);\n    return float4(_1877, _1870.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1889 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1895 = _1889.x;\n    bool _1897 = p.x >= (fa_fx_lo.x - _1895);\n    bool _1908;\n    if (_1897)\n    {\n        _1908 = p.y >= (fa_fx_lo.y - _1889.y);\n    }\n    else\n    {\n        _1908 = _1897;\n    }\n    bool _1919;\n    if (_1908)\n    {\n        _1919 = p.x <= (fa_fx_hi.x + _1895);\n    }\n    else\n    {\n        _1919 = _1908;\n    }\n    bool _1930;\n    if (_1919)\n    {\n        _1930 = p.y <= (fa_fx_hi.y + _1889.y);\n    }\n    else\n    {\n        _1930 = _1919;\n    }\n    return _1930;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4508 = t;\n        _4508.w = 0.0f;\n        t = _4508;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1957 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1961 = fa_fx_p - _1957;\n        float2 param_2 = _1961;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _1967 = fa_fx_p + _1957;\n        float2 param_3 = _1967;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _1961;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4510 = tr;\n            _4510.w = 0.0f;\n            tr = _4510;\n        }\n        float2 param_5 = _1967;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4512 = tb;\n            _4512.w = 0.0f;\n            tb = _4512;\n        }\n        float _1996 = max(t.w, max(tr.w, tb.w));\n        float3 _2017;\n        if (_1996 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2017 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _1996.xxx;\n        }\n        else\n        {\n            _2017 = t.xyz;\n        }\n        t = float4(_2017, _1996);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2042;\n        if (xform.x > 0.5f)\n        {\n            float3 param_6 = max(t.xyz, 0.0f.xxx);\n            float3 _2049 = fa_linear_to_srgb(param_6);\n            _2042 = _2049;\n        }\n        else\n        {\n            _2042 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2064 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2064; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2088 = fa_fx_texel(param_8);\n            float3 param_9 = _2088.xyz;\n            float3 _2103 = scene_rgb(param_9);\n            res = lerp(res, _2103, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2042, fa_fx_texel(param_7).xyz))) * _2088.w) * fa_fx_pal_h.x).xxx);\n        }\n        float4 _4524 = t;\n        _4524.x = res.x;\n        _4524.y = res.y;\n        _4524.z = res.z;\n        t = _4524;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2130 = t;\n        float3 _2153 = ((_2130.xyz * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, _2130.xyz) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, _2130.xyz) * (1.0f - fa_fx_hue.x)));\n        float4 _4531 = _2130;\n        _4531.x = _2153.x;\n        _4531.y = _2153.y;\n        _4531.z = _2153.z;\n        t = _4531;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2165;\n    if (fa_fx_v > 0.5f)\n    {\n        _2165 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2165 = tex_color(param);\n    }\n    return _2165;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2983 = (world_xy * _748_gi_xf.xy) + _748_gi_xf.zw;\n    float4 _2990 = fx_gi_tex.SampleLevel(light_smp, _2983, 0.0f);\n    float _2993 = _2983.x;\n    bool _2994 = _2993 >= 0.0f;\n    bool _3000;\n    if (_2994)\n    {\n        _3000 = _2983.y >= 0.0f;\n    }\n    else\n    {\n        _3000 = _2994;\n    }\n    bool _3006;\n    if (_3000)\n    {\n        _3006 = _2993 <= 1.0f;\n    }\n    else\n    {\n        _3006 = _3000;\n    }\n    bool _3012;\n    if (_3006)\n    {\n        _3012 = _2983.y <= 1.0f;\n    }\n    else\n    {\n        _3012 = _3006;\n    }\n    bool _3019;\n    if (_3012)\n    {\n        _3019 = _2990.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3019 = _3012;\n    }\n    float3 _3020;\n    if (_3019)\n    {\n        _3020 = (_2990.xyz / _2990.w.xxx) * _748_gi_p.x;\n    }\n    else\n    {\n        _3020 = 0.0f.xxx;\n    }\n    return _3020;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_748_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _748_light_cookie[i];\n    float4 param_1 = _748_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2958 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2958.xy, 0.0f);\n    return cookie_value(param_3) * _2958.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3042 = _748_lit.y > 0.5f;\n    if (_3042)\n    {\n        float3 param = normal_tex.Sample(smp, (fa_fx_p * _748_normal_uv.xy) + _748_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _3066 = fa_tex_fix(param, param_1);\n        float3 _3069 = (_3066 * 2.0f) - 1.0f.xxx;\n        float _3076 = cos(params.y);\n        float _3078 = sin(params.y);\n        n = normalize(float3((float2(_3076, _3078) * _3069.x) + ((float2(-_3078, _3076) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3069.y), max(_3069.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3111 = !_3042;\n    bool _3117;\n    if (_3111)\n    {\n        _3117 = _748_lit.z > 0.5f;\n    }\n    else\n    {\n        _3117 = _3111;\n    }\n    float3 _3120;\n    if (_3117)\n    {\n        _3120 = _748_flat_ambient.xyz;\n    }\n    else\n    {\n        _3120 = _748_ambient.xyz;\n    }\n    float3 total = _3120;\n    if (_748_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3145;\n    if (_3117)\n    {\n        _3145 = _748_lit.z < 1.5f;\n    }\n    else\n    {\n        _3145 = _3117;\n    }\n    if (_3145)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _748_light_map.xy, 0.0f).xyz * _748_light_map.z);\n    }\n    float3 l;\n    float _3271;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3182;\n        if (!_3117)\n        {\n            _3182 = float(i) >= _748_lit.x;\n        }\n        else\n        {\n            _3182 = _3117;\n        }\n        if (_3182)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_748_light_pos[i].w < 0.0f)\n        {\n            l = _748_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3208 = _748_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3208) / max(_748_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _748_light_color[i].w);\n            float3 _3227 = float3(_3208, _748_light_pos[i].z);\n            l = _3227 / max(length(_3227), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_748_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _748_light_shadow_v[i].x;\n                float param_3 = _748_light_shadow_v[i].y;\n                float2 param_4 = -_3208;\n                float param_5 = _748_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3208;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3042)\n        {\n            _3271 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3271 = 1.0f;\n        }\n        total += (_748_light_color[i].xyz * (att * _3271));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3521 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3525 = uv * _3521;\n    float _3531 = _3521.x;\n    float _3533 = _3521.y;\n    float _3535 = clamp(shape_rs.x, 0.0f, min(_3531, _3533));\n    float2 _3546 = (abs(_3525) - _3521) + _3535.xx;\n    float d = (length(max(_3546, 0.0f.xx)) + min(max(_3546.x, _3546.y), 0.0f)) - _3535;\n    float ax = params.y;\n    bool _3567 = params.y > 15.0f;\n    if (_3567)\n    {\n        ax -= 20.0f;\n    }\n    float _3578;\n    if (ax <= (-1.5f))\n    {\n        _3578 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3578 = 0.0f;\n    }\n    if (_3578 > 0.0f)\n    {\n        float _3592 = _3578 * 0.5f;\n        d = abs(d + _3592) - _3592;\n    }\n    float _3600 = fwidth(d);\n    float _3601 = max(_3600, 9.9999997473787516355514526367188e-05f);\n    float _3611 = clamp(0.5f - (d / max(shape_rs.y, _3601)), 0.0f, 1.0f);\n    float _3616;\n    if (shape_rs.y > _3601)\n    {\n        _3616 = (_3611 * _3611) * (3.0f - (2.0f * _3611));\n    }\n    else\n    {\n        _3616 = _3611;\n    }\n    float4 c = color;\n    bool _3636 = (_3578 <= 0.0f) && (ax > (-0.5f));\n    if (_3636)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3650 = cos(ax);\n            float _3652 = sin(ax);\n            g = ((dot(_3525, float2(_3650, _3652)) / max((abs(_3650) * _3531) + (abs(_3652) * _3533), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3567)\n        {\n            float4 _3695 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3695;\n            float3 param = _3695.xyz;\n            float param_1 = xform.y;\n            float3 _3702 = fa_tex_fix(param, param_1);\n            float4 _4595 = c;\n            _4595.x = _3702.x;\n            _4595.y = _3702.y;\n            _4595.z = _3702.z;\n            c = _4595;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3714 = scene_rgb(param_2);\n            float4 _3739 = lerp(float4(color.xyz * color.w, color.w), float4(_3714 * color2.w, color2.w), g.xxxx);\n            float _3741 = _3739.w;\n            float3 _3743;\n            if (_3741 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3743 = _3739.xyz / _3741.xxx;\n            }\n            else\n            {\n                _3743 = color.xyz;\n            }\n            c = float4(_3743, _3741);\n        }\n    }\n    float4 _4604 = c;\n    _4604.w = _4604.w * _3616;\n    c = _4604;\n    if (_3636 || (shape_rs.y > 0.0f))\n    {\n        float _3784 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3793 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3793 + (_3784 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3799 = fa_srgb_to_linear(param_4);\n            float4 _4607 = c;\n            _4607.x = _3799.x;\n            _4607.y = _3799.y;\n            _4607.z = _3799.z;\n            c = _4607;\n        }\n        else\n        {\n            float4 _3809 = c;\n            float3 _3812 = _3809.xyz + (_3784 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4614 = _3809;\n            _4614.x = _3812.x;\n            _4614.y = _3812.y;\n            _4614.z = _3812.z;\n            c = _4614;\n        }\n        float4 _4619 = c;\n        _4619.w = clamp(_4619.w + ((_3784 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4619.w)), 0.0f, 1.0f);\n        c = _4619;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3308 = float2(_748_fx_rim_uv.x, 0.0f);\n    float4 _3310 = tex.Sample(smp, fa_fx_p - _3308);\n    float _3311 = _3310.w;\n    float4 _3321 = tex.Sample(smp, fa_fx_p + _3308);\n    float _3322 = _3321.w;\n    float2 _3330 = float2(0.0f, _748_fx_rim_uv.y);\n    float4 _3332 = tex.Sample(smp, fa_fx_p - _3330);\n    float _3333 = _3332.w;\n    float4 _3343 = tex.Sample(smp, fa_fx_p + _3330);\n    float _3344 = _3343.w;\n    float _3359 = _3311 - _3322;\n    float _3362 = _3344 - _3333;\n    float _3372 = cos(params.y);\n    float _3374 = sin(params.y);\n    float2 _3400 = ((float2(_3372, _3374) * _3359) + ((float2(-_3374, _3372) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3362)) / max(length(float2(_3359, _3362)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _748_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_748_light_pos[i].w < 0.0f)\n        {\n            to_l = _748_light_pos[i].xy / max(length(_748_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3446 = _748_light_pos[i].xy - world_xy;\n            float _3449 = length(_3446);\n            att = pow(clamp(1.0f - (_3449 / max(_748_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _748_light_color[i].w);\n            to_l = _3446 / max(_3449, 9.9999997473787516355514526367188e-05f).xx;\n            if (_748_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _748_light_shadow_v[i].x;\n                float param_1 = _748_light_shadow_v[i].y;\n                float2 param_2 = -_3446;\n                float param_3 = _748_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3446;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_748_light_color[i].xyz * (att * max(dot(_3400, to_l), 0.0f)));\n    }\n    return (sum * _748_fx_rim.xyz) * (a0 * (1.0f - min(min(_3311, _3322), min(_3333, _3344))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _799 = gl_FragCoord.xy * _748_fa_target.xy;\n    float _803 = _799.y;\n    return float2(_799.x, lerp(_803, 1.0f - _803, _748_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _839 = base_mode < 0.5f;\n    bool _850;\n    if (!_839)\n    {\n        _850 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _850 = _839;\n    }\n    float _851;\n    if (_850)\n    {\n        _851 = shape_half.x;\n    }\n    else\n    {\n        _851 = 0.0f;\n    }\n    QuadInput _4449 = { uv, color, world_xy, fa_screen_uv(), _748_fa_time.x, base_mode, 0.0f.xxxx, _851 };\n    return _4449;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_748_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _768 = (uv_1 * _748_fa_scene.xy) + _748_fa_scene.zw;\n    float _770 = _768.y;\n    _768.y = lerp(_770, 1.0f - _770, _748_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_768, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + float2(_868_dx, _868_dy);\n    s.color = float4(lerp(s.color.xyz, fa_scene_color(param).xyz, _868_amount.xxx), s.color.w);\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _925 = p.x >= lo.x;\n    bool _933;\n    if (_925)\n    {\n        _933 = p.y >= lo.y;\n    }\n    else\n    {\n        _933 = _925;\n    }\n    bool _941;\n    if (_933)\n    {\n        _941 = p.x <= hi.x;\n    }\n    else\n    {\n        _941 = _933;\n    }\n    bool _949;\n    if (_941)\n    {\n        _949 = p.y <= hi.y;\n    }\n    else\n    {\n        _949 = _941;\n    }\n    return _949 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1154 = floor(p);\n    float2 _1157 = frac(p);\n    float2 _1166 = (_1157 * _1157) * (3.0f.xx - (_1157 * 2.0f));\n    float2 param = _1154;\n    float2 param_1 = _1154 + float2(1.0f, 0.0f);\n    float _1177 = _1166.x;\n    float2 param_2 = _1154 + float2(0.0f, 1.0f);\n    float2 param_3 = _1154 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1177), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1177), _1166.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _958 = float((i % 3) - 1);\n    float2 d = float2(_958, float((i / 3) - 1));\n    bool _966 = _958 != 0.0f;\n    bool _972;\n    if (_966)\n    {\n        _972 = d.y != 0.0f;\n    }\n    else\n    {\n        _972 = _966;\n    }\n    if (_972 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1034;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1003 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1003;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1003) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1032 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1034 = min(m, _1032);\n            }\n            else\n            {\n                _1034 = max(m, _1032);\n            }\n            m = _1034;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1055 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1071 = (radius * float(k)) / _1055;\n        float _1078 = 1.0f - (float(k - 1) / _1055);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1071) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1078 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1055 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2189 = fa_fx_p - fa_fx_lo;\n    float2 _2194 = _2189 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2198 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2199 = fa_fx_lo - _2198;\n    float2 _2204 = fa_fx_hi + _2198;\n    bool _2212 = fa_fx_p.x >= _2199.x;\n    bool _2220;\n    if (_2212)\n    {\n        _2220 = fa_fx_p.y >= _2199.y;\n    }\n    else\n    {\n        _2220 = _2212;\n    }\n    bool _2228;\n    if (_2220)\n    {\n        _2228 = fa_fx_p.x <= _2204.x;\n    }\n    else\n    {\n        _2228 = _2220;\n    }\n    bool _2236;\n    if (_2228)\n    {\n        _2236 = fa_fx_p.y <= _2204.y;\n    }\n    else\n    {\n        _2236 = _2228;\n    }\n    bool inside = _2236;\n    bool _2238 = !_2236;\n    bool _2244;\n    if (_2238)\n    {\n        _2244 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2244 = _2238;\n    }\n    if (_2244)\n    {\n        float2 _2251 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2251;\n        bool _2256 = fa_fx_in(param);\n        bool _2265;\n        if (!_2256)\n        {\n            float2 param_1 = fa_fx_p + _2251;\n            _2265 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2265 = _2256;\n        }\n        inside = _2265;\n    }\n    float _2268;\n    if (inside)\n    {\n        _2268 = c.w;\n    }\n    else\n    {\n        _2268 = 0.0f;\n    }\n    float alpha = _2268;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2199;\n    float2 param_4 = _2204;\n    float _2285 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2189) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2328 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2335 = smoothstep(_2328, _2328 + 0.0199999995529651641845703125f, n);\n        float _2339 = _2328 + fa_fx_dis_b.x;\n        alpha *= _2335;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2359 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2359, (((1.0f - smoothstep(_2339, _2339 + 0.0199999995529651641845703125f, n)) * _2335) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2398 = ((dot(_2194 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2409 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2415 = smoothstep(_2409, _2409 + 0.0199999995529651641845703125f, _2398);\n        float _2419 = _2409 + fa_fx_burn_c.x;\n        alpha *= _2415;\n        float3 _2458 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2462 = scene_rgb(param_7);\n        float3 _2465 = lerp(_2458, _2462, ((((1.0f - smoothstep(_2419, _2419 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2398)) * _2415) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2465;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2470 = scene_rgb(param_8);\n        rgb = lerp(_2465, _2470, (((1.0f - smoothstep(_2419, _2419 + 0.0199999995529651641845703125f, _2398)) * _2415) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2487 = cos(fa_fx_grad_b.w);\n        float _2490 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2194 - 0.5f.xx, float2(_2487, _2490)) / ((abs(_2487) + abs(_2490)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2518 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2518, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2555 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0f), 1024.0f), 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2574 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2574 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2555))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2555), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2199;\n        float2 param_14 = _2204;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2633 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2633, ((_2285 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2652 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2652, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2685 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2691 = 0.5f * _2685;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2709 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2709, ((1.0f - smoothstep(0.0f, _2691, abs(((dot(_2194 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2685, 1.0f + _2691, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2720 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2739 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2743 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2743;\n        float2 param_23 = _2199;\n        float2 param_24 = _2204;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2739; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2743 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2199;\n            float2 param_29 = _2204;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2795 = ((s / (2.0f + float(_2739))) * fa_fx_shad_a.w) * _2720;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2799 = scene_rgb(param_30);\n        acc = float4(_2799 * _2795, _2795);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2199;\n        float2 param_33 = _2204;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2835 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2720;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2839 = scene_rgb(param_37);\n        acc = float4(_2839 * _2835, _2835) + (acc * (1.0f - _2835));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2199;\n        float2 param_40 = _2204;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2884 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2285)) * fa_fx_outl_a.w) * _2720;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2888 = scene_rgb(param_45);\n        acc = float4(_2888 * _2884, _2884) + (acc * (1.0f - _2884));\n    }\n    float4 _2909 = acc;\n    float4 _2913 = float4(rgb * alpha, alpha) + (_2909 * (1.0f - alpha));\n    acc = _2913;\n    float3 _2917;\n    if (_2913.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2917 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2917 = rgb;\n    }\n    return float4(_2917, acc.w);\n}\n\nvoid frag_main()\n{\n    bool _3834 = fa_fx_v > 0.5f;\n    if (_3834)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3846 = params.x > 31.5f;\n    if (_3846)\n    {\n        mode -= 32.0f;\n    }\n    float _3854 = mode;\n    bool _3856 = _3854 > 15.5f;\n    if (_3856)\n    {\n        mode -= 16.0f;\n    }\n    float _3864 = mode;\n    bool _3866 = _3864 > 7.5f;\n    if (_3866)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3856)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3856)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3924 = fa_fx_color();\n                float4 _3926 = _3924 * color;\n                float4 param_4 = _3926;\n                float param_5 = mode;\n                float _3933 = _3926.w;\n                frag_color = float4(lit_color(param_4, param_5), _3933);\n                if (_748_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3933;\n                    float param_7 = mode;\n                    float4 _3949 = frag_color;\n                    float3 _3951 = _3949.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3951.x;\n                    frag_color.y = _3951.y;\n                    frag_color.z = _3951.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _3981 = length(uv);\n                    float _3984 = fwidth(_3981);\n                    float _3985 = max(_3984, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _3981) / _3985) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _3981) / _3985) + 0.5f, 0.0f, 1.0f) * clamp(((_3981 - params.y) / _3985) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4025 = clamp(1.0f - _3981, 0.0f, 1.0f);\n                            cov = (_4025 * _4025) * (3.0f - (2.0f * _4025));\n                        }\n                    }\n                    float3 _4034;\n                    if (_3856)\n                    {\n                        float4 param_8 = color;\n                        float param_9 = 5.0f;\n                        _4034 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _4034 = color.xyz;\n                    }\n                    frag_color = float4(_4034, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_748_fx_emit.w > 0.5f)\n    {\n        float3 e = _748_fx_emit.xyz;\n        if (_748_fx_emit.w > 1.5f)\n        {\n            float3 param_10 = fx_emissive_tex.Sample(smp, (fa_fx_p * _748_fx_emit_uv.xy) + _748_fx_emit_uv.zw).xyz;\n            float param_11 = _748_fx_emit.w - 2.0f;\n            float3 _4089 = fa_tex_fix(param_10, param_11);\n            e *= _4089;\n        }\n        float4 _4093 = frag_color;\n        float3 _4095 = _4093.xyz + e;\n        frag_color.x = _4095.x;\n        frag_color.y = _4095.y;\n        frag_color.z = _4095.z;\n    }\n    float param_12 = mode;\n    QuadInput _4105 = fa_quad_input(param_12);\n    float4 _4429 = frag_color;\n    fa_inst_load();\n    QuadInput _4428 = { fa_fx_p, _4105.color, _4105.world_pos, _4105.screen_uv, _4105.time, _4105.mode, _4105.custom, _4105.life };\n    QuadInput param_13 = _4428;\n    QuadSurface _4431 = { _4429 };\n    QuadSurface param_14 = _4431;\n    fragment(param_13, param_14);\n    _4429 = param_14.color;\n    frag_color = param_14.color;\n    if (_3834)\n    {\n        float4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3846)\n    {\n        float4 _4130 = frag_color;\n        float3 param_16 = color2.xyz;\n        float3 _4135 = scene_rgb(param_16);\n        float3 _4139 = lerp(_4130.xyz, _4135, color2.w.xxx);\n        frag_color.x = _4139.x;\n        frag_color.y = _4139.y;\n        frag_color.z = _4139.z;\n    }\n    if (_3866)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4162 = _748_fog_col.w > 0.0f;\n    bool _4170;\n    if (!_4162)\n    {\n        _4170 = _748_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4170 = _4162;\n    }\n    if (_4170)\n    {\n        float3 _4184 = float3(world_xy, world_z) - _748_fog_eye.xyz;\n        float _4190 = dot(_4184, _748_fog_c.xyz);\n        bool _4194 = _748_fog_c.w > 0.5f;\n        float _4195;\n        if (_4194)\n        {\n            _4195 = _4190;\n        }\n        else\n        {\n            _4195 = length(_4184);\n        }\n        float _4207 = _4195 - _748_fog_b.x;\n        if (_4207 > 0.0f)\n        {\n            float _4216 = _748_fog_col.w * _4207;\n            float tau = _4216 * _4216;\n            if (_748_fog_b.y > 0.0f)\n            {\n                float _4232;\n                if (_4194)\n                {\n                    _4232 = world_xy.y - (_748_fog_c.y * _4190);\n                }\n                else\n                {\n                    _4232 = _748_fog_eye.y;\n                }\n                float _4253 = lerp(_4232, world_xy.y, clamp(_748_fog_b.x / _4195, 0.0f, 1.0f));\n                float _4257 = world_xy.y - _4253;\n                float _4262 = _4253 - _748_fog_b.z;\n                float _4267 = world_xy.y - _748_fog_b.z;\n                bool _4270 = _4262 <= 0.0f;\n                bool _4271 = !_4270;\n                bool _4277;\n                if (_4271)\n                {\n                    _4277 = _748_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4277 = _4270;\n                }\n                float _4278;\n                if (_4277)\n                {\n                    _4278 = _748_fog_b.y;\n                }\n                else\n                {\n                    _4278 = _748_fog_b.y * exp(-min(_748_fog_b.w * _4262, 80.0f));\n                }\n                bool _4305;\n                if (_4271)\n                {\n                    _4305 = _748_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4305 = _4270;\n                }\n                float _4306;\n                if (_4305)\n                {\n                    _4306 = _748_fog_b.y * _4262;\n                }\n                else\n                {\n                    _4306 = (_748_fog_b.y * (1.0f - exp(-min(_748_fog_b.w * _4262, 80.0f)))) / _748_fog_b.w;\n                }\n                bool _4331 = _4267 <= 0.0f;\n                bool _4338;\n                if (!_4331)\n                {\n                    _4338 = _748_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4338 = _4331;\n                }\n                float _4339;\n                if (_4338)\n                {\n                    _4339 = _748_fog_b.y * _4267;\n                }\n                else\n                {\n                    _4339 = (_748_fog_b.y * (1.0f - exp(-min(_748_fog_b.w * _4267, 80.0f)))) / _748_fog_b.w;\n                }\n                float _4366;\n                if (abs(_4257) < 0.001000000047497451305389404296875f)\n                {\n                    _4366 = _4278;\n                }\n                else\n                {\n                    _4366 = (_4339 - _4306) / _4257;\n                }\n                tau += (_4207 * max(_4366, 0.0f));\n            }\n            float4 _4389 = frag_color;\n            float3 _4397 = lerp(_4389.xyz, _748_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4397.x;\n            frag_color.y = _4397.y;\n            frag_color.z = _4397.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_748",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_868",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _130_lit : packoffset(c0);\n    float4 _130_ambient : packoffset(c1);\n    float4 _130_normal_uv : packoffset(c2);\n    float4 _130_flat_ambient : packoffset(c3);\n    float4 _130_light_map : packoffset(c4);\n    float4 _130_light_pos[16] : packoffset(c5);\n    float4 _130_light_color[16] : packoffset(c21);\n    float4 _130_light_shadow_v[16] : packoffset(c37);\n    float4 _130_fog_col : packoffset(c53);\n    float4 _130_fog_b : packoffset(c54);\n    float4 _130_fog_c : packoffset(c55);\n    float4 _130_fog_eye : packoffset(c56);\n    float4 _130_fa_time : packoffset(c57);\n    float4 _130_fa_target : packoffset(c58);\n    float4 _130_fx_emit : packoffset(c59);\n    float4 _130_fx_emit_uv : packoffset(c60);\n    float4 _130_fx_rim : packoffset(c61);\n    float4 _130_fx_rim_uv : packoffset(c62);\n    float4 _130_light_cookie[16] : packoffset(c63);\n    float4 _130_light_cookie_xf[16] : packoffset(c79);\n    float4 _130_fa_scene : packoffset(c95);\n    float4 _130_fa_world_uv[3] : packoffset(c96);\n    float4 _130_gi_xf : packoffset(c99);\n    float4 _130_gi_p : packoffset(c100);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _265_amount : packoffset(c0);\n    float _265_fa_pad0 : packoffset(c0.y);\n    float _265_fa_pad1 : packoffset(c0.z);\n    float _265_fa_pad2 : packoffset(c0.w);\n    float _265_dx : packoffset(c1);\n    float _265_fa_pad3 : packoffset(c1.y);\n    float _265_fa_pad4 : packoffset(c1.z);\n    float _265_fa_pad5 : packoffset(c1.w);\n    float _265_dy : packoffset(c2);\n    float _265_fa_pad6 : packoffset(c2.y);\n    float _265_fa_pad7 : packoffset(c2.z);\n    float _265_fa_pad8 : packoffset(c2.w);\n};\n\nTexture2D<float4> fa_scene_tex : register(t1);\nSamplerState light_smp : register(s1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _191 = gl_FragCoord.xy * _130_fa_target.xy;\n    float _195 = _191.y;\n    return float2(_191.x, lerp(_195, 1.0f - _195, _130_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5f;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0f;\n    }\n    QuadInput _383 = { uv, color, world_xy, fa_screen_uv(), _130_fa_time.x, base_mode, 0.0f.xxxx, _247 };\n    return _383;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_130_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _152 = (uv_1 * _130_fa_scene.xy) + _130_fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = lerp(_155, 1.0f - _155, _130_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_152, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + float2(_265_dx, _265_dy);\n    s.color = float4(lerp(s.color.xyz, fa_scene_color(param).xyz, _265_amount.xxx), s.color.w);\n}\n\nvoid frag_main()\n{\n    float4 _298 = tex.Sample(smp, uv);\n    float3 param = _298.xyz;\n    float param_1 = xform.y;\n    float3 _309 = fa_tex_fix(param, param_1);\n    frag_color = float4(_309, _298.w) * color;\n    float param_2 = 0.0f;\n    float4 _363 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _365 = { _363 };\n    QuadSurface param_4 = _365;\n    fragment(param_3, param_4);\n    _363 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_265",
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
