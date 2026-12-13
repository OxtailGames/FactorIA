{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "hlsl5",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _96_view_proj : packoffset(c0);\n    float4 _96_cspace : packoffset(c4);\n    float4 _96_fa_time : packoffset(c5);\n};\n\nTexture2D<float4> fa_vs_mask : register(t0);\nSamplerState fa_vs_mask_smp : register(s7);\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += (fa_vs_mask.SampleLevel(fa_vs_mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f), 0.0f).x * 40.0f);\n}\n\nvoid vert_main()\n{\n    float3 _198 = position;\n    float2 _199 = texcoord0;\n    float4 _200 = color0;\n    if (_96_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex _207 = { _198, _199, _200 };\n    QuadVertex param_1 = _207;\n    vertex(param_1);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _96_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _96_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _176 = mod(params0.x, 8.0f);\n    bool _179 = _176 < 0.5f;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 4.5f) && (_176 < 6.5f);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0f;\n    }\n    fa_fx_v = _191;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _750_lit : packoffset(c0);\n    float4 _750_ambient : packoffset(c1);\n    float4 _750_normal_uv : packoffset(c2);\n    float4 _750_flat_ambient : packoffset(c3);\n    float4 _750_light_map : packoffset(c4);\n    float4 _750_light_pos[16] : packoffset(c5);\n    float4 _750_light_color[16] : packoffset(c21);\n    float4 _750_light_shadow_v[16] : packoffset(c37);\n    float4 _750_fog_col : packoffset(c53);\n    float4 _750_fog_b : packoffset(c54);\n    float4 _750_fog_c : packoffset(c55);\n    float4 _750_fog_eye : packoffset(c56);\n    float4 _750_fa_time : packoffset(c57);\n    float4 _750_fa_target : packoffset(c58);\n    float4 _750_fx_emit : packoffset(c59);\n    float4 _750_fx_emit_uv : packoffset(c60);\n    float4 _750_fx_rim : packoffset(c61);\n    float4 _750_fx_rim_uv : packoffset(c62);\n    float4 _750_light_cookie[16] : packoffset(c63);\n    float4 _750_light_cookie_xf[16] : packoffset(c79);\n    float4 _750_fa_scene : packoffset(c95);\n    float4 _750_fa_world_uv[3] : packoffset(c96);\n    float4 _750_gi_xf : packoffset(c99);\n    float4 _750_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> mask : register(t4);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t6);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t7);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float fa_fx_time;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1075 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1085 = _1075 + dot(_1075, _1075.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1085.x + _1085.y) * _1085.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1170 = int(fa_fx_v + 0.5f);\n    int t = _1170;\n    int param = _1170;\n    float4 _1174 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1179 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1184 = fa_fx_texel(param_2);\n    t += 3;\n    int _1191 = int(_1174.x + 0.5f);\n    fa_fx_mask = _1191;\n    fa_fx_grain = _1174.z;\n    fa_fx_time = _1174.w;\n    fa_fx_upp = _1184.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1210 = _1179.xy;\n    float2 lo = _1210;\n    float2 _1213 = _1179.zw;\n    float2 hi = _1213;\n    if (_1174.y > 0.5f)\n    {\n        float2 _1228 = floor(((uv - _1210) / _1213) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1228;\n        float2 _1235 = _1210 + (_1228 * _1213);\n        lo = _1235;\n        hi = _1235 + _1184.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1191 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1191 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1191 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1191 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1191 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1191 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1191 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1191 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1383 = (_1191 & 256) != 0;\n    if (_1383)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1191 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1407 = (_1191 & 1024) != 0;\n    if (_1407)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1419 = (_1191 & 2048) != 0;\n    if (_1419)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1431 = (_1191 & 4096) != 0;\n    if (_1431)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1191 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1191 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1191 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1191 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1510 = (_1191 & 131072) != 0;\n    if (_1510)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1191 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1539 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1419)\n        {\n            float _1557 = 1.0f + (fa_fx_wob.x * sin((6.283185482025146484375f * fa_fx_wob.y) * fa_fx_time));\n            float2 _1562 = (lo + hi) * 0.5f;\n            p = _1562 + ((p - _1562) * float2(1.0f / _1557, _1557));\n        }\n        if (_1510)\n        {\n            float _1582;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1582 = 1.0f - _1539.y;\n            }\n            else\n            {\n                _1582 = _1539.y;\n            }\n            float _1592 = clamp(_1582, 0.0f, 1.0f);\n            float2 _4428 = p;\n            _4428.x = _4428.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375f * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125f))) + fa_fx_wind.z) * _1592) * _1592) * fa_fx_upp.x);\n            p = _4428;\n        }\n        if (_1407)\n        {\n            float2 _1632 = (p - lo) / fa_fx_upp;\n            float _1637 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1643 = (6.283185482025146484375f * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1632.y * _1637) + _1643), fa_fx_wave.y * sin((_1632.x * _1637) + _1643)) * fa_fx_upp);\n        }\n        if (_1383)\n        {\n            float _1688 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float _1695 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0f);\n            float2 param_31 = float2(_1688, _1695);\n            float2 param_32 = float2(_1688 + 37.0f, _1695 + 11.0f);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4437 = p;\n                _4437.x = _4437.x + ((((fa_fx_hash(param_32) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4437;\n            }\n        }\n        if (_1431)\n        {\n            float2 _1741 = (p - lo) / fa_fx_upp;\n            float2 _1747 = (hi - lo) / fa_fx_upp;\n            float2 _1766 = lo + ((floor((floor(_1741 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1769 = _1741.x;\n            bool _1770 = _1769 >= 0.0f;\n            bool _1776;\n            if (_1770)\n            {\n                _1776 = _1741.y >= 0.0f;\n            }\n            else\n            {\n                _1776 = _1770;\n            }\n            bool _1784;\n            if (_1776)\n            {\n                _1784 = _1769 <= _1747.x;\n            }\n            else\n            {\n                _1784 = _1776;\n            }\n            bool _1792;\n            if (_1784)\n            {\n                _1792 = _1741.y <= _1747.y;\n            }\n            else\n            {\n                _1792 = _1784;\n            }\n            float2 _1794;\n            if (_1792)\n            {\n                float2 _1800 = fa_fx_upp * 0.5f;\n                _1794 = clamp(_1766, lo + _1800, hi - _1800);\n            }\n            else\n            {\n                _1794 = _1766;\n            }\n            p = _1794;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1816 = tex.SampleLevel(smp, p, 0.0f);\n    float3 param = _1816.xyz;\n    float param_1 = xform.y;\n    float3 _1823 = fa_tex_fix(param, param_1);\n    return float4(_1823, _1816.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1835 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1841 = _1835.x;\n    bool _1843 = p.x >= (fa_fx_lo.x - _1841);\n    bool _1854;\n    if (_1843)\n    {\n        _1854 = p.y >= (fa_fx_lo.y - _1835.y);\n    }\n    else\n    {\n        _1854 = _1843;\n    }\n    bool _1865;\n    if (_1854)\n    {\n        _1865 = p.x <= (fa_fx_hi.x + _1841);\n    }\n    else\n    {\n        _1865 = _1854;\n    }\n    bool _1876;\n    if (_1865)\n    {\n        _1876 = p.y <= (fa_fx_hi.y + _1835.y);\n    }\n    else\n    {\n        _1876 = _1865;\n    }\n    return _1876;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4451 = t;\n        _4451.w = 0.0f;\n        t = _4451;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1903 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1907 = fa_fx_p - _1903;\n        float2 param_2 = _1907;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _1913 = fa_fx_p + _1903;\n        float2 param_3 = _1913;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _1907;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4453 = tr;\n            _4453.w = 0.0f;\n            tr = _4453;\n        }\n        float2 param_5 = _1913;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4455 = tb;\n            _4455.w = 0.0f;\n            tb = _4455;\n        }\n        float _1942 = max(t.w, max(tr.w, tb.w));\n        float3 _1963;\n        if (_1942 > 9.9999997473787516355514526367188e-06f)\n        {\n            _1963 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _1942.xxx;\n        }\n        else\n        {\n            _1963 = t.xyz;\n        }\n        t = float4(_1963, _1942);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1988;\n        if (xform.x > 0.5f)\n        {\n            float3 param_6 = max(t.xyz, 0.0f.xxx);\n            float3 _1995 = fa_linear_to_srgb(param_6);\n            _1988 = _1995;\n        }\n        else\n        {\n            _1988 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2010 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2010; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2034 = fa_fx_texel(param_8);\n            float3 param_9 = _2034.xyz;\n            float3 _2049 = scene_rgb(param_9);\n            res = lerp(res, _2049, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1988, fa_fx_texel(param_7).xyz))) * _2034.w) * fa_fx_pal_h.x).xxx);\n        }\n        float4 _4467 = t;\n        _4467.x = res.x;\n        _4467.y = res.y;\n        _4467.z = res.z;\n        t = _4467;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2076 = t;\n        float3 _2099 = ((_2076.xyz * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, _2076.xyz) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, _2076.xyz) * (1.0f - fa_fx_hue.x)));\n        float4 _4474 = _2076;\n        _4474.x = _2099.x;\n        _4474.y = _2099.y;\n        _4474.z = _2099.z;\n        t = _4474;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _706 = tex.Sample(smp, p);\n    float3 param = _706.xyz;\n    float param_1 = xform.y;\n    float3 _716 = fa_tex_fix(param, param_1);\n    return float4(_716, _706.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2111;\n    if (fa_fx_v > 0.5f)\n    {\n        _2111 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2111 = tex_color(param);\n    }\n    return _2111;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2929 = (world_xy * _750_gi_xf.xy) + _750_gi_xf.zw;\n    float4 _2936 = fx_gi_tex.SampleLevel(light_smp, _2929, 0.0f);\n    float _2939 = _2929.x;\n    bool _2940 = _2939 >= 0.0f;\n    bool _2946;\n    if (_2940)\n    {\n        _2946 = _2929.y >= 0.0f;\n    }\n    else\n    {\n        _2946 = _2940;\n    }\n    bool _2952;\n    if (_2946)\n    {\n        _2952 = _2939 <= 1.0f;\n    }\n    else\n    {\n        _2952 = _2946;\n    }\n    bool _2958;\n    if (_2952)\n    {\n        _2958 = _2929.y <= 1.0f;\n    }\n    else\n    {\n        _2958 = _2952;\n    }\n    bool _2965;\n    if (_2958)\n    {\n        _2965 = _2936.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    float3 _2966;\n    if (_2965)\n    {\n        _2966 = (_2936.xyz / _2936.w.xxx) * _750_gi_p.x;\n    }\n    else\n    {\n        _2966 = 0.0f.xxx;\n    }\n    return _2966;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _197 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_197.x * 255.0f) + 0.5f) * 256.0f) + floor((_197.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0f * floor(_299 * 0.0009765625f));\n    float _312 = _309 + 1.0f;\n    float i1 = _312;\n    if (_312 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _299);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _349 = length(d);\n    float result = 1.0f;\n    if (_349 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _360 = atan2(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0f)\n        {\n            _363 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875f;\n        float _382 = min((size * 10.0f) / _349, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0f * floor(_408 * 0.0009765625f));\n            float _422 = shadow_texel(param, param_1) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _454 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _349)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _478 = 1.0f - (0.800000011920928955078125f * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _234 = atan2(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0f)\n    {\n        _237 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875f;\n    float _254 = min(floor(_249), 1023.0f);\n    float _261 = _254 + 1.0f;\n    float i1 = _261;\n    if (_261 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _221) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _221) + 0.5f, 0.0f, 1.0f), _249 - _254);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _559 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5f;\n    float2 c = float2(_563, 0.5f - _559.y);\n    bool _571 = _563 >= 0.0f;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0f;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    float2 _591 = c;\n    float2 _596 = clamp(_591, 0.001953125f.xx, 0.998046875f.xx);\n    c = _596;\n    return float3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_750_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _750_light_cookie[i];\n    float4 param_1 = _750_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2903 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2903.xy, 0.0f);\n    return cookie_value(param_3) * _2903.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2988 = _750_lit.y > 0.5f;\n    if (_2988)\n    {\n        float3 param = normal_tex.Sample(smp, (fa_fx_p * _750_normal_uv.xy) + _750_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _3012 = fa_tex_fix(param, param_1);\n        float3 _3015 = (_3012 * 2.0f) - 1.0f.xxx;\n        float _3022 = cos(params.y);\n        float _3024 = sin(params.y);\n        n = normalize(float3((float2(_3022, _3024) * _3015.x) + ((float2(-_3024, _3022) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3015.y), max(_3015.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3057 = !_2988;\n    bool _3063;\n    if (_3057)\n    {\n        _3063 = _750_lit.z > 0.5f;\n    }\n    else\n    {\n        _3063 = _3057;\n    }\n    float3 _3066;\n    if (_3063)\n    {\n        _3066 = _750_flat_ambient.xyz;\n    }\n    else\n    {\n        _3066 = _750_ambient.xyz;\n    }\n    float3 total = _3066;\n    if (_750_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3091;\n    if (_3063)\n    {\n        _3091 = _750_lit.z < 1.5f;\n    }\n    else\n    {\n        _3091 = _3063;\n    }\n    if (_3091)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _750_light_map.xy, 0.0f).xyz * _750_light_map.z);\n    }\n    float3 l;\n    float _3217;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3128;\n        if (!_3063)\n        {\n            _3128 = float(i) >= _750_lit.x;\n        }\n        else\n        {\n            _3128 = _3063;\n        }\n        if (_3128)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_750_light_pos[i].w < 0.0f)\n        {\n            l = _750_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3154 = _750_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3154) / max(_750_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _750_light_color[i].w);\n            float3 _3173 = float3(_3154, _750_light_pos[i].z);\n            l = _3173 / max(length(_3173), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_750_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _750_light_shadow_v[i].x;\n                float param_3 = _750_light_shadow_v[i].y;\n                float2 param_4 = -_3154;\n                float param_5 = _750_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3154;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2988)\n        {\n            _3217 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3217 = 1.0f;\n        }\n        total += (_750_light_color[i].xyz * (att * _3217));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3467 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3471 = uv * _3467;\n    float _3477 = _3467.x;\n    float _3479 = _3467.y;\n    float _3481 = clamp(shape_rs.x, 0.0f, min(_3477, _3479));\n    float2 _3492 = (abs(_3471) - _3467) + _3481.xx;\n    float d = (length(max(_3492, 0.0f.xx)) + min(max(_3492.x, _3492.y), 0.0f)) - _3481;\n    float ax = params.y;\n    bool _3513 = params.y > 15.0f;\n    if (_3513)\n    {\n        ax -= 20.0f;\n    }\n    float _3524;\n    if (ax <= (-1.5f))\n    {\n        _3524 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3524 = 0.0f;\n    }\n    if (_3524 > 0.0f)\n    {\n        float _3538 = _3524 * 0.5f;\n        d = abs(d + _3538) - _3538;\n    }\n    float _3546 = fwidth(d);\n    float _3547 = max(_3546, 9.9999997473787516355514526367188e-05f);\n    float _3557 = clamp(0.5f - (d / max(shape_rs.y, _3547)), 0.0f, 1.0f);\n    float _3562;\n    if (shape_rs.y > _3547)\n    {\n        _3562 = (_3557 * _3557) * (3.0f - (2.0f * _3557));\n    }\n    else\n    {\n        _3562 = _3557;\n    }\n    float4 c = color;\n    bool _3582 = (_3524 <= 0.0f) && (ax > (-0.5f));\n    if (_3582)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3596 = cos(ax);\n            float _3598 = sin(ax);\n            g = ((dot(_3471, float2(_3596, _3598)) / max((abs(_3596) * _3477) + (abs(_3598) * _3479), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3513)\n        {\n            float4 _3641 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3641;\n            float3 param = _3641.xyz;\n            float param_1 = xform.y;\n            float3 _3648 = fa_tex_fix(param, param_1);\n            float4 _4538 = c;\n            _4538.x = _3648.x;\n            _4538.y = _3648.y;\n            _4538.z = _3648.z;\n            c = _4538;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3660 = scene_rgb(param_2);\n            float4 _3685 = lerp(float4(color.xyz * color.w, color.w), float4(_3660 * color2.w, color2.w), g.xxxx);\n            float _3687 = _3685.w;\n            float3 _3689;\n            if (_3687 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3689 = _3685.xyz / _3687.xxx;\n            }\n            else\n            {\n                _3689 = color.xyz;\n            }\n            c = float4(_3689, _3687);\n        }\n    }\n    float4 _4547 = c;\n    _4547.w = _4547.w * _3562;\n    c = _4547;\n    if (_3582 || (shape_rs.y > 0.0f))\n    {\n        float _3730 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3739 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3739 + (_3730 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3745 = fa_srgb_to_linear(param_4);\n            float4 _4550 = c;\n            _4550.x = _3745.x;\n            _4550.y = _3745.y;\n            _4550.z = _3745.z;\n            c = _4550;\n        }\n        else\n        {\n            float4 _3755 = c;\n            float3 _3758 = _3755.xyz + (_3730 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4557 = _3755;\n            _4557.x = _3758.x;\n            _4557.y = _3758.y;\n            _4557.z = _3758.z;\n            c = _4557;\n        }\n        float4 _4562 = c;\n        _4562.w = clamp(_4562.w + ((_3730 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4562.w)), 0.0f, 1.0f);\n        c = _4562;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3254 = float2(_750_fx_rim_uv.x, 0.0f);\n    float4 _3256 = tex.Sample(smp, fa_fx_p - _3254);\n    float _3257 = _3256.w;\n    float4 _3267 = tex.Sample(smp, fa_fx_p + _3254);\n    float _3268 = _3267.w;\n    float2 _3276 = float2(0.0f, _750_fx_rim_uv.y);\n    float4 _3278 = tex.Sample(smp, fa_fx_p - _3276);\n    float _3279 = _3278.w;\n    float4 _3289 = tex.Sample(smp, fa_fx_p + _3276);\n    float _3290 = _3289.w;\n    float _3305 = _3257 - _3268;\n    float _3308 = _3290 - _3279;\n    float _3318 = cos(params.y);\n    float _3320 = sin(params.y);\n    float2 _3346 = ((float2(_3318, _3320) * _3305) + ((float2(-_3320, _3318) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3308)) / max(length(float2(_3305, _3308)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _750_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_750_light_pos[i].w < 0.0f)\n        {\n            to_l = _750_light_pos[i].xy / max(length(_750_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3392 = _750_light_pos[i].xy - world_xy;\n            float _3395 = length(_3392);\n            att = pow(clamp(1.0f - (_3395 / max(_750_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _750_light_color[i].w);\n            to_l = _3392 / max(_3395, 9.9999997473787516355514526367188e-05f).xx;\n            if (_750_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _750_light_shadow_v[i].x;\n                float param_1 = _750_light_shadow_v[i].y;\n                float2 param_2 = -_3392;\n                float param_3 = _750_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3392;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_750_light_color[i].xyz * (att * max(dot(_3346, to_l), 0.0f)));\n    }\n    return (sum * _750_fx_rim.xyz) * (a0 * (1.0f - min(min(_3257, _3268), min(_3279, _3290))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _756 = gl_FragCoord.xy * _750_fa_target.xy;\n    float _760 = _756.y;\n    return float2(_756.x, lerp(_760, 1.0f - _760, _750_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _798 = base_mode < 0.5f;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0f;\n    }\n    QuadInput _4396 = { uv, color, world_xy, fa_screen_uv(), _750_fa_time.x, base_mode, 0.0f.xxxx, _810 };\n    return _4396;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _830 = mask.Sample(mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f));\n    s.color.x = _830.x;\n    s.color.y = _830.y;\n    s.color.z = _830.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _869 = p.x >= lo.x;\n    bool _877;\n    if (_869)\n    {\n        _877 = p.y >= lo.y;\n    }\n    else\n    {\n        _877 = _869;\n    }\n    bool _885;\n    if (_877)\n    {\n        _885 = p.x <= hi.x;\n    }\n    else\n    {\n        _885 = _877;\n    }\n    bool _893;\n    if (_885)\n    {\n        _893 = p.y <= hi.y;\n    }\n    else\n    {\n        _893 = _885;\n    }\n    return _893 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1099 = floor(p);\n    float2 _1102 = frac(p);\n    float2 _1111 = (_1102 * _1102) * (3.0f.xx - (_1102 * 2.0f));\n    float2 param = _1099;\n    float2 param_1 = _1099 + float2(1.0f, 0.0f);\n    float _1122 = _1111.x;\n    float2 param_2 = _1099 + float2(0.0f, 1.0f);\n    float2 param_3 = _1099 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1122), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1122), _1111.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _902 = float((i % 3) - 1);\n    float2 d = float2(_902, float((i / 3) - 1));\n    bool _910 = _902 != 0.0f;\n    bool _916;\n    if (_910)\n    {\n        _916 = d.y != 0.0f;\n    }\n    else\n    {\n        _916 = _910;\n    }\n    if (_916 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _979;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _947 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _947;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _947) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _977 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _979 = min(m, _977);\n            }\n            else\n            {\n                _979 = max(m, _977);\n            }\n            m = _979;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1000 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1016 = (radius * float(k)) / _1000;\n        float _1023 = 1.0f - (float(k - 1) / _1000);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1016) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1023 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1000 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2135 = fa_fx_p - fa_fx_lo;\n    float2 _2140 = _2135 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2144 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2145 = fa_fx_lo - _2144;\n    float2 _2150 = fa_fx_hi + _2144;\n    bool _2158 = fa_fx_p.x >= _2145.x;\n    bool _2166;\n    if (_2158)\n    {\n        _2166 = fa_fx_p.y >= _2145.y;\n    }\n    else\n    {\n        _2166 = _2158;\n    }\n    bool _2174;\n    if (_2166)\n    {\n        _2174 = fa_fx_p.x <= _2150.x;\n    }\n    else\n    {\n        _2174 = _2166;\n    }\n    bool _2182;\n    if (_2174)\n    {\n        _2182 = fa_fx_p.y <= _2150.y;\n    }\n    else\n    {\n        _2182 = _2174;\n    }\n    bool inside = _2182;\n    bool _2184 = !_2182;\n    bool _2190;\n    if (_2184)\n    {\n        _2190 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2190 = _2184;\n    }\n    if (_2190)\n    {\n        float2 _2197 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2197;\n        bool _2202 = fa_fx_in(param);\n        bool _2211;\n        if (!_2202)\n        {\n            float2 param_1 = fa_fx_p + _2197;\n            _2211 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2211 = _2202;\n        }\n        inside = _2211;\n    }\n    float _2214;\n    if (inside)\n    {\n        _2214 = c.w;\n    }\n    else\n    {\n        _2214 = 0.0f;\n    }\n    float alpha = _2214;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2145;\n    float2 param_4 = _2150;\n    float _2231 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2135) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2274 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2281 = smoothstep(_2274, _2274 + 0.0199999995529651641845703125f, n);\n        float _2285 = _2274 + fa_fx_dis_b.x;\n        alpha *= _2281;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2305 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2305, (((1.0f - smoothstep(_2285, _2285 + 0.0199999995529651641845703125f, n)) * _2281) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2344 = ((dot(_2140 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2355 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2361 = smoothstep(_2355, _2355 + 0.0199999995529651641845703125f, _2344);\n        float _2365 = _2355 + fa_fx_burn_c.x;\n        alpha *= _2361;\n        float3 _2404 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2408 = scene_rgb(param_7);\n        float3 _2411 = lerp(_2404, _2408, ((((1.0f - smoothstep(_2365, _2365 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2344)) * _2361) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2411;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2416 = scene_rgb(param_8);\n        rgb = lerp(_2411, _2416, (((1.0f - smoothstep(_2365, _2365 + 0.0199999995529651641845703125f, _2344)) * _2361) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2433 = cos(fa_fx_grad_b.w);\n        float _2436 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2140 - 0.5f.xx, float2(_2433, _2436)) / ((abs(_2433) + abs(_2436)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2464 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2464, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2501 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0f), 1024.0f), 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2520 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2520 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2501))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2501), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2145;\n        float2 param_14 = _2150;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2578 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2578, ((_2231 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2597 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2597, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2630 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2636 = 0.5f * _2630;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2654 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2654, ((1.0f - smoothstep(0.0f, _2636, abs(((dot(_2140 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2630, 1.0f + _2636, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2665 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2684 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2688 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2688;\n        float2 param_23 = _2145;\n        float2 param_24 = _2150;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2684; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2688 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2145;\n            float2 param_29 = _2150;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2740 = ((s / (2.0f + float(_2684))) * fa_fx_shad_a.w) * _2665;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2744 = scene_rgb(param_30);\n        acc = float4(_2744 * _2740, _2740);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2145;\n        float2 param_33 = _2150;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2780 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2665;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2784 = scene_rgb(param_37);\n        acc = float4(_2784 * _2780, _2780) + (acc * (1.0f - _2780));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2145;\n        float2 param_40 = _2150;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2829 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2231)) * fa_fx_outl_a.w) * _2665;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2833 = scene_rgb(param_45);\n        acc = float4(_2833 * _2829, _2829) + (acc * (1.0f - _2829));\n    }\n    float4 _2854 = acc;\n    float4 _2858 = float4(rgb * alpha, alpha) + (_2854 * (1.0f - alpha));\n    acc = _2858;\n    float3 _2862;\n    if (_2858.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2862 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2862 = rgb;\n    }\n    return float4(_2862, acc.w);\n}\n\nvoid frag_main()\n{\n    bool _3780 = fa_fx_v > 0.5f;\n    if (_3780)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3792 = params.x > 31.5f;\n    if (_3792)\n    {\n        mode -= 32.0f;\n    }\n    float _3800 = mode;\n    bool _3802 = _3800 > 15.5f;\n    if (_3802)\n    {\n        mode -= 16.0f;\n    }\n    float _3810 = mode;\n    bool _3812 = _3810 > 7.5f;\n    if (_3812)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3802)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3802)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3870 = fa_fx_color();\n                float4 _3872 = _3870 * color;\n                float4 param_4 = _3872;\n                float param_5 = mode;\n                float _3879 = _3872.w;\n                frag_color = float4(lit_color(param_4, param_5), _3879);\n                if (_750_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3879;\n                    float param_7 = mode;\n                    float4 _3895 = frag_color;\n                    float3 _3897 = _3895.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3897.x;\n                    frag_color.y = _3897.y;\n                    frag_color.z = _3897.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _3927 = length(uv);\n                    float _3930 = fwidth(_3927);\n                    float _3931 = max(_3930, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _3927) / _3931) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _3927) / _3931) + 0.5f, 0.0f, 1.0f) * clamp(((_3927 - params.y) / _3931) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3971 = clamp(1.0f - _3927, 0.0f, 1.0f);\n                            cov = (_3971 * _3971) * (3.0f - (2.0f * _3971));\n                        }\n                    }\n                    float3 _3980;\n                    if (_3802)\n                    {\n                        float4 param_8 = color;\n                        float param_9 = 5.0f;\n                        _3980 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3980 = color.xyz;\n                    }\n                    frag_color = float4(_3980, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_750_fx_emit.w > 0.5f)\n    {\n        float3 e = _750_fx_emit.xyz;\n        if (_750_fx_emit.w > 1.5f)\n        {\n            float3 param_10 = fx_emissive_tex.Sample(smp, (fa_fx_p * _750_fx_emit_uv.xy) + _750_fx_emit_uv.zw).xyz;\n            float param_11 = _750_fx_emit.w - 2.0f;\n            float3 _4035 = fa_tex_fix(param_10, param_11);\n            e *= _4035;\n        }\n        float4 _4039 = frag_color;\n        float3 _4041 = _4039.xyz + e;\n        frag_color.x = _4041.x;\n        frag_color.y = _4041.y;\n        frag_color.z = _4041.z;\n    }\n    float param_12 = mode;\n    QuadInput _4051 = fa_quad_input(param_12);\n    float4 _4376 = frag_color;\n    fa_inst_load();\n    QuadInput _4375 = { fa_fx_p, _4051.color, _4051.world_pos, _4051.screen_uv, _4051.time, _4051.mode, _4051.custom, _4051.life };\n    QuadInput param_13 = _4375;\n    QuadSurface _4378 = { _4376 };\n    QuadSurface param_14 = _4378;\n    fragment(param_13, param_14);\n    _4376 = param_14.color;\n    frag_color = param_14.color;\n    if (_3780)\n    {\n        float4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3792)\n    {\n        float4 _4076 = frag_color;\n        float3 param_16 = color2.xyz;\n        float3 _4081 = scene_rgb(param_16);\n        float3 _4085 = lerp(_4076.xyz, _4081, color2.w.xxx);\n        frag_color.x = _4085.x;\n        frag_color.y = _4085.y;\n        frag_color.z = _4085.z;\n    }\n    if (_3812)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4108 = _750_fog_col.w > 0.0f;\n    bool _4116;\n    if (!_4108)\n    {\n        _4116 = _750_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4116 = _4108;\n    }\n    if (_4116)\n    {\n        float3 _4130 = float3(world_xy, world_z) - _750_fog_eye.xyz;\n        float _4136 = dot(_4130, _750_fog_c.xyz);\n        bool _4140 = _750_fog_c.w > 0.5f;\n        float _4141;\n        if (_4140)\n        {\n            _4141 = _4136;\n        }\n        else\n        {\n            _4141 = length(_4130);\n        }\n        float _4153 = _4141 - _750_fog_b.x;\n        if (_4153 > 0.0f)\n        {\n            float _4162 = _750_fog_col.w * _4153;\n            float tau = _4162 * _4162;\n            if (_750_fog_b.y > 0.0f)\n            {\n                float _4178;\n                if (_4140)\n                {\n                    _4178 = world_xy.y - (_750_fog_c.y * _4136);\n                }\n                else\n                {\n                    _4178 = _750_fog_eye.y;\n                }\n                float _4199 = lerp(_4178, world_xy.y, clamp(_750_fog_b.x / _4141, 0.0f, 1.0f));\n                float _4203 = world_xy.y - _4199;\n                float _4208 = _4199 - _750_fog_b.z;\n                float _4213 = world_xy.y - _750_fog_b.z;\n                bool _4216 = _4208 <= 0.0f;\n                bool _4217 = !_4216;\n                bool _4223;\n                if (_4217)\n                {\n                    _4223 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4223 = _4216;\n                }\n                float _4224;\n                if (_4223)\n                {\n                    _4224 = _750_fog_b.y;\n                }\n                else\n                {\n                    _4224 = _750_fog_b.y * exp(-min(_750_fog_b.w * _4208, 80.0f));\n                }\n                bool _4251;\n                if (_4217)\n                {\n                    _4251 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4251 = _4216;\n                }\n                float _4252;\n                if (_4251)\n                {\n                    _4252 = _750_fog_b.y * _4208;\n                }\n                else\n                {\n                    _4252 = (_750_fog_b.y * (1.0f - exp(-min(_750_fog_b.w * _4208, 80.0f)))) / _750_fog_b.w;\n                }\n                bool _4277 = _4213 <= 0.0f;\n                bool _4284;\n                if (!_4277)\n                {\n                    _4284 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4284 = _4277;\n                }\n                float _4285;\n                if (_4284)\n                {\n                    _4285 = _750_fog_b.y * _4213;\n                }\n                else\n                {\n                    _4285 = (_750_fog_b.y * (1.0f - exp(-min(_750_fog_b.w * _4213, 80.0f)))) / _750_fog_b.w;\n                }\n                float _4312;\n                if (abs(_4203) < 0.001000000047497451305389404296875f)\n                {\n                    _4312 = _4224;\n                }\n                else\n                {\n                    _4312 = (_4285 - _4252) / _4203;\n                }\n                tau += (_4153 * max(_4312, 0.0f));\n            }\n            float4 _4335 = frag_color;\n            float3 _4343 = lerp(_4335.xyz, _750_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4343.x;\n            frag_color.y = _4343.y;\n            frag_color.z = _4343.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 4
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 7
          },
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
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nTexture2D<float4> mask : register(t1);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _328 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _328;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _226 = mask.Sample(mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f));\n    s.color.x = _226.x;\n    s.color.y = _226.y;\n    s.color.z = _226.z;\n}\n\nvoid frag_main()\n{\n    float4 _241 = tex.Sample(smp, uv);\n    float3 param = _241.xyz;\n    float param_1 = xform.y;\n    float3 _252 = fa_tex_fix(param, param_1);\n    frag_color = float4(_252, _241.w) * color;\n    float param_2 = 0.0f;\n    float4 _308 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _310 = { _308 };\n    QuadSurface param_4 = _310;\n    fragment(param_3, param_4);\n    _308 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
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
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 1
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 7
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 3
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
