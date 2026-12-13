{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _171 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _171;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _750_lit : packoffset(c0);\n    float4 _750_ambient : packoffset(c1);\n    float4 _750_normal_uv : packoffset(c2);\n    float4 _750_flat_ambient : packoffset(c3);\n    float4 _750_light_map : packoffset(c4);\n    float4 _750_light_pos[16] : packoffset(c5);\n    float4 _750_light_color[16] : packoffset(c21);\n    float4 _750_light_shadow_v[16] : packoffset(c37);\n    float4 _750_fog_col : packoffset(c53);\n    float4 _750_fog_b : packoffset(c54);\n    float4 _750_fog_c : packoffset(c55);\n    float4 _750_fog_eye : packoffset(c56);\n    float4 _750_fa_time : packoffset(c57);\n    float4 _750_fa_target : packoffset(c58);\n    float4 _750_fx_emit : packoffset(c59);\n    float4 _750_fx_emit_uv : packoffset(c60);\n    float4 _750_fx_rim : packoffset(c61);\n    float4 _750_fx_rim_uv : packoffset(c62);\n    float4 _750_light_cookie[16] : packoffset(c63);\n    float4 _750_light_cookie_xf[16] : packoffset(c79);\n    float4 _750_fa_scene : packoffset(c95);\n    float4 _750_fa_world_uv[3] : packoffset(c96);\n    float4 _750_gi_xf : packoffset(c99);\n    float4 _750_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float fa_fx_time;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1071 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1081 = _1071 + dot(_1071, _1071.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1081.x + _1081.y) * _1081.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1166 = int(fa_fx_v + 0.5f);\n    int t = _1166;\n    int param = _1166;\n    float4 _1170 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1175 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1180 = fa_fx_texel(param_2);\n    t += 3;\n    int _1187 = int(_1170.x + 0.5f);\n    fa_fx_mask = _1187;\n    fa_fx_grain = _1170.z;\n    fa_fx_time = _1170.w;\n    fa_fx_upp = _1180.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1206 = _1175.xy;\n    float2 lo = _1206;\n    float2 _1209 = _1175.zw;\n    float2 hi = _1209;\n    if (_1170.y > 0.5f)\n    {\n        float2 _1224 = floor(((uv - _1206) / _1209) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1224;\n        float2 _1231 = _1206 + (_1224 * _1209);\n        lo = _1231;\n        hi = _1231 + _1180.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1187 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1187 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1187 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1187 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1187 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1187 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1187 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1187 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1379 = (_1187 & 256) != 0;\n    if (_1379)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1187 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1403 = (_1187 & 1024) != 0;\n    if (_1403)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1415 = (_1187 & 2048) != 0;\n    if (_1415)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1427 = (_1187 & 4096) != 0;\n    if (_1427)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1187 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1187 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1187 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1187 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1506 = (_1187 & 131072) != 0;\n    if (_1506)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1187 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1535 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1415)\n        {\n            float _1553 = 1.0f + (fa_fx_wob.x * sin((6.283185482025146484375f * fa_fx_wob.y) * fa_fx_time));\n            float2 _1558 = (lo + hi) * 0.5f;\n            p = _1558 + ((p - _1558) * float2(1.0f / _1553, _1553));\n        }\n        if (_1506)\n        {\n            float _1578;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1578 = 1.0f - _1535.y;\n            }\n            else\n            {\n                _1578 = _1535.y;\n            }\n            float _1588 = clamp(_1578, 0.0f, 1.0f);\n            float2 _4425 = p;\n            _4425.x = _4425.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375f * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125f))) + fa_fx_wind.z) * _1588) * _1588) * fa_fx_upp.x);\n            p = _4425;\n        }\n        if (_1403)\n        {\n            float2 _1629 = (p - lo) / fa_fx_upp;\n            float _1634 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1640 = (6.283185482025146484375f * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1629.y * _1634) + _1640), fa_fx_wave.y * sin((_1629.x * _1634) + _1640)) * fa_fx_upp);\n        }\n        if (_1379)\n        {\n            float _1685 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float _1692 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0f);\n            float2 param_31 = float2(_1685, _1692);\n            float2 param_32 = float2(_1685 + 37.0f, _1692 + 11.0f);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4434 = p;\n                _4434.x = _4434.x + ((((fa_fx_hash(param_32) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4434;\n            }\n        }\n        if (_1427)\n        {\n            float2 _1738 = (p - lo) / fa_fx_upp;\n            float2 _1744 = (hi - lo) / fa_fx_upp;\n            float2 _1763 = lo + ((floor((floor(_1738 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1766 = _1738.x;\n            bool _1767 = _1766 >= 0.0f;\n            bool _1773;\n            if (_1767)\n            {\n                _1773 = _1738.y >= 0.0f;\n            }\n            else\n            {\n                _1773 = _1767;\n            }\n            bool _1781;\n            if (_1773)\n            {\n                _1781 = _1766 <= _1744.x;\n            }\n            else\n            {\n                _1781 = _1773;\n            }\n            bool _1789;\n            if (_1781)\n            {\n                _1789 = _1738.y <= _1744.y;\n            }\n            else\n            {\n                _1789 = _1781;\n            }\n            float2 _1791;\n            if (_1789)\n            {\n                float2 _1797 = fa_fx_upp * 0.5f;\n                _1791 = clamp(_1763, lo + _1797, hi - _1797);\n            }\n            else\n            {\n                _1791 = _1763;\n            }\n            p = _1791;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1813 = tex.SampleLevel(smp, p, 0.0f);\n    float3 param = _1813.xyz;\n    float param_1 = xform.y;\n    float3 _1820 = fa_tex_fix(param, param_1);\n    return float4(_1820, _1813.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1832 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1838 = _1832.x;\n    bool _1840 = p.x >= (fa_fx_lo.x - _1838);\n    bool _1851;\n    if (_1840)\n    {\n        _1851 = p.y >= (fa_fx_lo.y - _1832.y);\n    }\n    else\n    {\n        _1851 = _1840;\n    }\n    bool _1862;\n    if (_1851)\n    {\n        _1862 = p.x <= (fa_fx_hi.x + _1838);\n    }\n    else\n    {\n        _1862 = _1851;\n    }\n    bool _1873;\n    if (_1862)\n    {\n        _1873 = p.y <= (fa_fx_hi.y + _1832.y);\n    }\n    else\n    {\n        _1873 = _1862;\n    }\n    return _1873;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4448 = t;\n        _4448.w = 0.0f;\n        t = _4448;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1900 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1904 = fa_fx_p - _1900;\n        float2 param_2 = _1904;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _1910 = fa_fx_p + _1900;\n        float2 param_3 = _1910;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _1904;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4450 = tr;\n            _4450.w = 0.0f;\n            tr = _4450;\n        }\n        float2 param_5 = _1910;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4452 = tb;\n            _4452.w = 0.0f;\n            tb = _4452;\n        }\n        float _1939 = max(t.w, max(tr.w, tb.w));\n        float3 _1960;\n        if (_1939 > 9.9999997473787516355514526367188e-06f)\n        {\n            _1960 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _1939.xxx;\n        }\n        else\n        {\n            _1960 = t.xyz;\n        }\n        t = float4(_1960, _1939);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1985;\n        if (xform.x > 0.5f)\n        {\n            float3 param_6 = max(t.xyz, 0.0f.xxx);\n            float3 _1992 = fa_linear_to_srgb(param_6);\n            _1985 = _1992;\n        }\n        else\n        {\n            _1985 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2007 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2007; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2031 = fa_fx_texel(param_8);\n            float3 param_9 = _2031.xyz;\n            float3 _2046 = scene_rgb(param_9);\n            res = lerp(res, _2046, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1985, fa_fx_texel(param_7).xyz))) * _2031.w) * fa_fx_pal_h.x).xxx);\n        }\n        float4 _4464 = t;\n        _4464.x = res.x;\n        _4464.y = res.y;\n        _4464.z = res.z;\n        t = _4464;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2073 = t;\n        float3 _2096 = ((_2073.xyz * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, _2073.xyz) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, _2073.xyz) * (1.0f - fa_fx_hue.x)));\n        float4 _4471 = _2073;\n        _4471.x = _2096.x;\n        _4471.y = _2096.y;\n        _4471.z = _2096.z;\n        t = _4471;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _706 = tex.Sample(smp, p);\n    float3 param = _706.xyz;\n    float param_1 = xform.y;\n    float3 _716 = fa_tex_fix(param, param_1);\n    return float4(_716, _706.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2108;\n    if (fa_fx_v > 0.5f)\n    {\n        _2108 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2108 = tex_color(param);\n    }\n    return _2108;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2926 = (world_xy * _750_gi_xf.xy) + _750_gi_xf.zw;\n    float4 _2933 = fx_gi_tex.SampleLevel(light_smp, _2926, 0.0f);\n    float _2936 = _2926.x;\n    bool _2937 = _2936 >= 0.0f;\n    bool _2943;\n    if (_2937)\n    {\n        _2943 = _2926.y >= 0.0f;\n    }\n    else\n    {\n        _2943 = _2937;\n    }\n    bool _2949;\n    if (_2943)\n    {\n        _2949 = _2936 <= 1.0f;\n    }\n    else\n    {\n        _2949 = _2943;\n    }\n    bool _2955;\n    if (_2949)\n    {\n        _2955 = _2926.y <= 1.0f;\n    }\n    else\n    {\n        _2955 = _2949;\n    }\n    bool _2962;\n    if (_2955)\n    {\n        _2962 = _2933.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2962 = _2955;\n    }\n    float3 _2963;\n    if (_2962)\n    {\n        _2963 = (_2933.xyz / _2933.w.xxx) * _750_gi_p.x;\n    }\n    else\n    {\n        _2963 = 0.0f.xxx;\n    }\n    return _2963;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _197 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_197.x * 255.0f) + 0.5f) * 256.0f) + floor((_197.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0f * floor(_299 * 0.0009765625f));\n    float _312 = _309 + 1.0f;\n    float i1 = _312;\n    if (_312 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _299);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _349 = length(d);\n    float result = 1.0f;\n    if (_349 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _360 = atan2(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0f)\n        {\n            _363 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875f;\n        float _382 = min((size * 10.0f) / _349, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0f * floor(_408 * 0.0009765625f));\n            float _422 = shadow_texel(param, param_1) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _454 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _349)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _478 = 1.0f - (0.800000011920928955078125f * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _234 = atan2(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0f)\n    {\n        _237 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875f;\n    float _254 = min(floor(_249), 1023.0f);\n    float _261 = _254 + 1.0f;\n    float i1 = _261;\n    if (_261 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _221) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _221) + 0.5f, 0.0f, 1.0f), _249 - _254);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _559 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5f;\n    float2 c = float2(_563, 0.5f - _559.y);\n    bool _571 = _563 >= 0.0f;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0f;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    float2 _591 = c;\n    float2 _596 = clamp(_591, 0.001953125f.xx, 0.998046875f.xx);\n    c = _596;\n    return float3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_750_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _750_light_cookie[i];\n    float4 param_1 = _750_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2900 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2900.xy, 0.0f);\n    return cookie_value(param_3) * _2900.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2985 = _750_lit.y > 0.5f;\n    if (_2985)\n    {\n        float3 param = normal_tex.Sample(smp, (fa_fx_p * _750_normal_uv.xy) + _750_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _3009 = fa_tex_fix(param, param_1);\n        float3 _3012 = (_3009 * 2.0f) - 1.0f.xxx;\n        float _3019 = cos(params.y);\n        float _3021 = sin(params.y);\n        n = normalize(float3((float2(_3019, _3021) * _3012.x) + ((float2(-_3021, _3019) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3012.y), max(_3012.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3054 = !_2985;\n    bool _3060;\n    if (_3054)\n    {\n        _3060 = _750_lit.z > 0.5f;\n    }\n    else\n    {\n        _3060 = _3054;\n    }\n    float3 _3063;\n    if (_3060)\n    {\n        _3063 = _750_flat_ambient.xyz;\n    }\n    else\n    {\n        _3063 = _750_ambient.xyz;\n    }\n    float3 total = _3063;\n    if (_750_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3088;\n    if (_3060)\n    {\n        _3088 = _750_lit.z < 1.5f;\n    }\n    else\n    {\n        _3088 = _3060;\n    }\n    if (_3088)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _750_light_map.xy, 0.0f).xyz * _750_light_map.z);\n    }\n    float3 l;\n    float _3214;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3125;\n        if (!_3060)\n        {\n            _3125 = float(i) >= _750_lit.x;\n        }\n        else\n        {\n            _3125 = _3060;\n        }\n        if (_3125)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_750_light_pos[i].w < 0.0f)\n        {\n            l = _750_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3151 = _750_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3151) / max(_750_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _750_light_color[i].w);\n            float3 _3170 = float3(_3151, _750_light_pos[i].z);\n            l = _3170 / max(length(_3170), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_750_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _750_light_shadow_v[i].x;\n                float param_3 = _750_light_shadow_v[i].y;\n                float2 param_4 = -_3151;\n                float param_5 = _750_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3151;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2985)\n        {\n            _3214 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3214 = 1.0f;\n        }\n        total += (_750_light_color[i].xyz * (att * _3214));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3464 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3468 = uv * _3464;\n    float _3474 = _3464.x;\n    float _3476 = _3464.y;\n    float _3478 = clamp(shape_rs.x, 0.0f, min(_3474, _3476));\n    float2 _3489 = (abs(_3468) - _3464) + _3478.xx;\n    float d = (length(max(_3489, 0.0f.xx)) + min(max(_3489.x, _3489.y), 0.0f)) - _3478;\n    float ax = params.y;\n    bool _3510 = params.y > 15.0f;\n    if (_3510)\n    {\n        ax -= 20.0f;\n    }\n    float _3521;\n    if (ax <= (-1.5f))\n    {\n        _3521 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3521 = 0.0f;\n    }\n    if (_3521 > 0.0f)\n    {\n        float _3535 = _3521 * 0.5f;\n        d = abs(d + _3535) - _3535;\n    }\n    float _3543 = fwidth(d);\n    float _3544 = max(_3543, 9.9999997473787516355514526367188e-05f);\n    float _3554 = clamp(0.5f - (d / max(shape_rs.y, _3544)), 0.0f, 1.0f);\n    float _3559;\n    if (shape_rs.y > _3544)\n    {\n        _3559 = (_3554 * _3554) * (3.0f - (2.0f * _3554));\n    }\n    else\n    {\n        _3559 = _3554;\n    }\n    float4 c = color;\n    bool _3579 = (_3521 <= 0.0f) && (ax > (-0.5f));\n    if (_3579)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3593 = cos(ax);\n            float _3595 = sin(ax);\n            g = ((dot(_3468, float2(_3593, _3595)) / max((abs(_3593) * _3474) + (abs(_3595) * _3476), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3510)\n        {\n            float4 _3638 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3638;\n            float3 param = _3638.xyz;\n            float param_1 = xform.y;\n            float3 _3645 = fa_tex_fix(param, param_1);\n            float4 _4535 = c;\n            _4535.x = _3645.x;\n            _4535.y = _3645.y;\n            _4535.z = _3645.z;\n            c = _4535;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3657 = scene_rgb(param_2);\n            float4 _3682 = lerp(float4(color.xyz * color.w, color.w), float4(_3657 * color2.w, color2.w), g.xxxx);\n            float _3684 = _3682.w;\n            float3 _3686;\n            if (_3684 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3686 = _3682.xyz / _3684.xxx;\n            }\n            else\n            {\n                _3686 = color.xyz;\n            }\n            c = float4(_3686, _3684);\n        }\n    }\n    float4 _4544 = c;\n    _4544.w = _4544.w * _3559;\n    c = _4544;\n    if (_3579 || (shape_rs.y > 0.0f))\n    {\n        float _3727 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3736 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3736 + (_3727 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3742 = fa_srgb_to_linear(param_4);\n            float4 _4547 = c;\n            _4547.x = _3742.x;\n            _4547.y = _3742.y;\n            _4547.z = _3742.z;\n            c = _4547;\n        }\n        else\n        {\n            float4 _3752 = c;\n            float3 _3755 = _3752.xyz + (_3727 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4554 = _3752;\n            _4554.x = _3755.x;\n            _4554.y = _3755.y;\n            _4554.z = _3755.z;\n            c = _4554;\n        }\n        float4 _4559 = c;\n        _4559.w = clamp(_4559.w + ((_3727 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4559.w)), 0.0f, 1.0f);\n        c = _4559;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3251 = float2(_750_fx_rim_uv.x, 0.0f);\n    float4 _3253 = tex.Sample(smp, fa_fx_p - _3251);\n    float _3254 = _3253.w;\n    float4 _3264 = tex.Sample(smp, fa_fx_p + _3251);\n    float _3265 = _3264.w;\n    float2 _3273 = float2(0.0f, _750_fx_rim_uv.y);\n    float4 _3275 = tex.Sample(smp, fa_fx_p - _3273);\n    float _3276 = _3275.w;\n    float4 _3286 = tex.Sample(smp, fa_fx_p + _3273);\n    float _3287 = _3286.w;\n    float _3302 = _3254 - _3265;\n    float _3305 = _3287 - _3276;\n    float _3315 = cos(params.y);\n    float _3317 = sin(params.y);\n    float2 _3343 = ((float2(_3315, _3317) * _3302) + ((float2(-_3317, _3315) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3305)) / max(length(float2(_3302, _3305)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _750_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_750_light_pos[i].w < 0.0f)\n        {\n            to_l = _750_light_pos[i].xy / max(length(_750_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3389 = _750_light_pos[i].xy - world_xy;\n            float _3392 = length(_3389);\n            att = pow(clamp(1.0f - (_3392 / max(_750_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _750_light_color[i].w);\n            to_l = _3389 / max(_3392, 9.9999997473787516355514526367188e-05f).xx;\n            if (_750_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _750_light_shadow_v[i].x;\n                float param_1 = _750_light_shadow_v[i].y;\n                float2 param_2 = -_3389;\n                float param_3 = _750_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3389;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_750_light_color[i].xyz * (att * max(dot(_3343, to_l), 0.0f)));\n    }\n    return (sum * _750_fx_rim.xyz) * (a0 * (1.0f - min(min(_3254, _3265), min(_3276, _3287))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _756 = gl_FragCoord.xy * _750_fa_target.xy;\n    float _760 = _756.y;\n    return float2(_756.x, lerp(_760, 1.0f - _760, _750_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _798 = base_mode < 0.5f;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0f;\n    }\n    QuadInput _4393 = { uv, color, world_xy, fa_screen_uv(), _750_fa_time.x, base_mode, 0.0f.xxxx, _810 };\n    return _4393;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25f, 0.0f, 1.0f);\n    s.color.y = 0.0f;\n    s.color.z = 0.0f;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _865 = p.x >= lo.x;\n    bool _873;\n    if (_865)\n    {\n        _873 = p.y >= lo.y;\n    }\n    else\n    {\n        _873 = _865;\n    }\n    bool _881;\n    if (_873)\n    {\n        _881 = p.x <= hi.x;\n    }\n    else\n    {\n        _881 = _873;\n    }\n    bool _889;\n    if (_881)\n    {\n        _889 = p.y <= hi.y;\n    }\n    else\n    {\n        _889 = _881;\n    }\n    return _889 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1095 = floor(p);\n    float2 _1098 = frac(p);\n    float2 _1107 = (_1098 * _1098) * (3.0f.xx - (_1098 * 2.0f));\n    float2 param = _1095;\n    float2 param_1 = _1095 + float2(1.0f, 0.0f);\n    float _1118 = _1107.x;\n    float2 param_2 = _1095 + float2(0.0f, 1.0f);\n    float2 param_3 = _1095 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1118), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1118), _1107.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _898 = float((i % 3) - 1);\n    float2 d = float2(_898, float((i / 3) - 1));\n    bool _906 = _898 != 0.0f;\n    bool _912;\n    if (_906)\n    {\n        _912 = d.y != 0.0f;\n    }\n    else\n    {\n        _912 = _906;\n    }\n    if (_912 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _975;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _943 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _943;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _943) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _973 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _975 = min(m, _973);\n            }\n            else\n            {\n                _975 = max(m, _973);\n            }\n            m = _975;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _996 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1012 = (radius * float(k)) / _996;\n        float _1019 = 1.0f - (float(k - 1) / _996);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1012) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1019 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_996 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2132 = fa_fx_p - fa_fx_lo;\n    float2 _2137 = _2132 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2141 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2142 = fa_fx_lo - _2141;\n    float2 _2147 = fa_fx_hi + _2141;\n    bool _2155 = fa_fx_p.x >= _2142.x;\n    bool _2163;\n    if (_2155)\n    {\n        _2163 = fa_fx_p.y >= _2142.y;\n    }\n    else\n    {\n        _2163 = _2155;\n    }\n    bool _2171;\n    if (_2163)\n    {\n        _2171 = fa_fx_p.x <= _2147.x;\n    }\n    else\n    {\n        _2171 = _2163;\n    }\n    bool _2179;\n    if (_2171)\n    {\n        _2179 = fa_fx_p.y <= _2147.y;\n    }\n    else\n    {\n        _2179 = _2171;\n    }\n    bool inside = _2179;\n    bool _2181 = !_2179;\n    bool _2187;\n    if (_2181)\n    {\n        _2187 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2187 = _2181;\n    }\n    if (_2187)\n    {\n        float2 _2194 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2194;\n        bool _2199 = fa_fx_in(param);\n        bool _2208;\n        if (!_2199)\n        {\n            float2 param_1 = fa_fx_p + _2194;\n            _2208 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2208 = _2199;\n        }\n        inside = _2208;\n    }\n    float _2211;\n    if (inside)\n    {\n        _2211 = c.w;\n    }\n    else\n    {\n        _2211 = 0.0f;\n    }\n    float alpha = _2211;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2142;\n    float2 param_4 = _2147;\n    float _2228 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2132) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2271 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2278 = smoothstep(_2271, _2271 + 0.0199999995529651641845703125f, n);\n        float _2282 = _2271 + fa_fx_dis_b.x;\n        alpha *= _2278;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2302 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2302, (((1.0f - smoothstep(_2282, _2282 + 0.0199999995529651641845703125f, n)) * _2278) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2341 = ((dot(_2137 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2352 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2358 = smoothstep(_2352, _2352 + 0.0199999995529651641845703125f, _2341);\n        float _2362 = _2352 + fa_fx_burn_c.x;\n        alpha *= _2358;\n        float3 _2401 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2405 = scene_rgb(param_7);\n        float3 _2408 = lerp(_2401, _2405, ((((1.0f - smoothstep(_2362, _2362 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2341)) * _2358) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2408;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2413 = scene_rgb(param_8);\n        rgb = lerp(_2408, _2413, (((1.0f - smoothstep(_2362, _2362 + 0.0199999995529651641845703125f, _2341)) * _2358) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2430 = cos(fa_fx_grad_b.w);\n        float _2433 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2137 - 0.5f.xx, float2(_2430, _2433)) / ((abs(_2430) + abs(_2433)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2461 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2461, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2498 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0f), 1024.0f), 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2517 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2517 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2498))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2498), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2142;\n        float2 param_14 = _2147;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2575 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2575, ((_2228 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2594 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2594, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2627 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2633 = 0.5f * _2627;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2651 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2651, ((1.0f - smoothstep(0.0f, _2633, abs(((dot(_2137 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2627, 1.0f + _2633, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2662 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2681 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2685 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2685;\n        float2 param_23 = _2142;\n        float2 param_24 = _2147;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2681; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2685 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2142;\n            float2 param_29 = _2147;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2737 = ((s / (2.0f + float(_2681))) * fa_fx_shad_a.w) * _2662;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2741 = scene_rgb(param_30);\n        acc = float4(_2741 * _2737, _2737);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2142;\n        float2 param_33 = _2147;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2777 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2662;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2781 = scene_rgb(param_37);\n        acc = float4(_2781 * _2777, _2777) + (acc * (1.0f - _2777));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2142;\n        float2 param_40 = _2147;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2826 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2228)) * fa_fx_outl_a.w) * _2662;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2830 = scene_rgb(param_45);\n        acc = float4(_2830 * _2826, _2826) + (acc * (1.0f - _2826));\n    }\n    float4 _2851 = acc;\n    float4 _2855 = float4(rgb * alpha, alpha) + (_2851 * (1.0f - alpha));\n    acc = _2855;\n    float3 _2859;\n    if (_2855.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2859 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2859 = rgb;\n    }\n    return float4(_2859, acc.w);\n}\n\nvoid frag_main()\n{\n    bool _3777 = fa_fx_v > 0.5f;\n    if (_3777)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3789 = params.x > 31.5f;\n    if (_3789)\n    {\n        mode -= 32.0f;\n    }\n    float _3797 = mode;\n    bool _3799 = _3797 > 15.5f;\n    if (_3799)\n    {\n        mode -= 16.0f;\n    }\n    float _3807 = mode;\n    bool _3809 = _3807 > 7.5f;\n    if (_3809)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3799)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3799)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3867 = fa_fx_color();\n                float4 _3869 = _3867 * color;\n                float4 param_4 = _3869;\n                float param_5 = mode;\n                float _3876 = _3869.w;\n                frag_color = float4(lit_color(param_4, param_5), _3876);\n                if (_750_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3876;\n                    float param_7 = mode;\n                    float4 _3892 = frag_color;\n                    float3 _3894 = _3892.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3894.x;\n                    frag_color.y = _3894.y;\n                    frag_color.z = _3894.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _3924 = length(uv);\n                    float _3927 = fwidth(_3924);\n                    float _3928 = max(_3927, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _3924) / _3928) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _3924) / _3928) + 0.5f, 0.0f, 1.0f) * clamp(((_3924 - params.y) / _3928) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3968 = clamp(1.0f - _3924, 0.0f, 1.0f);\n                            cov = (_3968 * _3968) * (3.0f - (2.0f * _3968));\n                        }\n                    }\n                    float3 _3977;\n                    if (_3799)\n                    {\n                        float4 param_8 = color;\n                        float param_9 = 5.0f;\n                        _3977 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3977 = color.xyz;\n                    }\n                    frag_color = float4(_3977, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_750_fx_emit.w > 0.5f)\n    {\n        float3 e = _750_fx_emit.xyz;\n        if (_750_fx_emit.w > 1.5f)\n        {\n            float3 param_10 = fx_emissive_tex.Sample(smp, (fa_fx_p * _750_fx_emit_uv.xy) + _750_fx_emit_uv.zw).xyz;\n            float param_11 = _750_fx_emit.w - 2.0f;\n            float3 _4032 = fa_tex_fix(param_10, param_11);\n            e *= _4032;\n        }\n        float4 _4036 = frag_color;\n        float3 _4038 = _4036.xyz + e;\n        frag_color.x = _4038.x;\n        frag_color.y = _4038.y;\n        frag_color.z = _4038.z;\n    }\n    float param_12 = mode;\n    QuadInput _4048 = fa_quad_input(param_12);\n    float4 _4373 = frag_color;\n    fa_inst_load();\n    QuadInput _4372 = { fa_fx_p, _4048.color, _4048.world_pos, _4048.screen_uv, _4048.time, _4048.mode, _4048.custom, _4048.life };\n    QuadInput param_13 = _4372;\n    QuadSurface _4375 = { _4373 };\n    QuadSurface param_14 = _4375;\n    fragment(param_13, param_14);\n    _4373 = param_14.color;\n    frag_color = param_14.color;\n    if (_3777)\n    {\n        float4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3789)\n    {\n        float4 _4073 = frag_color;\n        float3 param_16 = color2.xyz;\n        float3 _4078 = scene_rgb(param_16);\n        float3 _4082 = lerp(_4073.xyz, _4078, color2.w.xxx);\n        frag_color.x = _4082.x;\n        frag_color.y = _4082.y;\n        frag_color.z = _4082.z;\n    }\n    if (_3809)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4105 = _750_fog_col.w > 0.0f;\n    bool _4113;\n    if (!_4105)\n    {\n        _4113 = _750_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4113 = _4105;\n    }\n    if (_4113)\n    {\n        float3 _4127 = float3(world_xy, world_z) - _750_fog_eye.xyz;\n        float _4133 = dot(_4127, _750_fog_c.xyz);\n        bool _4137 = _750_fog_c.w > 0.5f;\n        float _4138;\n        if (_4137)\n        {\n            _4138 = _4133;\n        }\n        else\n        {\n            _4138 = length(_4127);\n        }\n        float _4150 = _4138 - _750_fog_b.x;\n        if (_4150 > 0.0f)\n        {\n            float _4159 = _750_fog_col.w * _4150;\n            float tau = _4159 * _4159;\n            if (_750_fog_b.y > 0.0f)\n            {\n                float _4175;\n                if (_4137)\n                {\n                    _4175 = world_xy.y - (_750_fog_c.y * _4133);\n                }\n                else\n                {\n                    _4175 = _750_fog_eye.y;\n                }\n                float _4196 = lerp(_4175, world_xy.y, clamp(_750_fog_b.x / _4138, 0.0f, 1.0f));\n                float _4200 = world_xy.y - _4196;\n                float _4205 = _4196 - _750_fog_b.z;\n                float _4210 = world_xy.y - _750_fog_b.z;\n                bool _4213 = _4205 <= 0.0f;\n                bool _4214 = !_4213;\n                bool _4220;\n                if (_4214)\n                {\n                    _4220 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4220 = _4213;\n                }\n                float _4221;\n                if (_4220)\n                {\n                    _4221 = _750_fog_b.y;\n                }\n                else\n                {\n                    _4221 = _750_fog_b.y * exp(-min(_750_fog_b.w * _4205, 80.0f));\n                }\n                bool _4248;\n                if (_4214)\n                {\n                    _4248 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4248 = _4213;\n                }\n                float _4249;\n                if (_4248)\n                {\n                    _4249 = _750_fog_b.y * _4205;\n                }\n                else\n                {\n                    _4249 = (_750_fog_b.y * (1.0f - exp(-min(_750_fog_b.w * _4205, 80.0f)))) / _750_fog_b.w;\n                }\n                bool _4274 = _4210 <= 0.0f;\n                bool _4281;\n                if (!_4274)\n                {\n                    _4281 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4281 = _4274;\n                }\n                float _4282;\n                if (_4281)\n                {\n                    _4282 = _750_fog_b.y * _4210;\n                }\n                else\n                {\n                    _4282 = (_750_fog_b.y * (1.0f - exp(-min(_750_fog_b.w * _4210, 80.0f)))) / _750_fog_b.w;\n                }\n                float _4309;\n                if (abs(_4200) < 0.001000000047497451305389404296875f)\n                {\n                    _4309 = _4221;\n                }\n                else\n                {\n                    _4309 = (_4282 - _4249) / _4200;\n                }\n                tau += (_4150 * max(_4309, 0.0f));\n            }\n            float4 _4332 = frag_color;\n            float3 _4340 = lerp(_4332.xyz, _750_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4340.x;\n            frag_color.y = _4340.y;\n            frag_color.z = _4340.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_750",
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
