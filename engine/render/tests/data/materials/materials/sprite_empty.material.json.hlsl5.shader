{
  "format": "factoria.shader/1",
  "engine": "0.66.0",
  "template": "f78722a69f0cd603ead2cf49f01dae5492ac6ea0d7c99a1cfbcdc1394eb0a5a7",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _171 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _171;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_weather : packoffset(c58);\n    float4 _753_fa_weather2 : packoffset(c59);\n    float4 _753_fa_target : packoffset(c60);\n    float4 _753_fx_emit : packoffset(c61);\n    float4 _753_fx_emit_uv : packoffset(c62);\n    float4 _753_fx_rim : packoffset(c63);\n    float4 _753_fx_rim_uv : packoffset(c64);\n    float4 _753_light_cookie[16] : packoffset(c65);\n    float4 _753_light_cookie_xf[16] : packoffset(c81);\n    float4 _753_fa_scene : packoffset(c97);\n    float4 _753_fa_world_uv[3] : packoffset(c98);\n    float4 _753_gi_xf : packoffset(c101);\n    float4 _753_gi_p : packoffset(c102);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1093 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1103 = _1093 + dot(_1093, _1093.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1103.x + _1103.y) * _1103.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1188 = int(fa_fx_v + 0.5f);\n    int t = _1188;\n    int param = _1188;\n    float4 _1192 = fa_fx_texel(param);\n    float4 h0 = _1192;\n    fa_fx_glyph = _1192.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1219 = t;\n        int _1220 = _1219 + int(h0.x - 0.5f);\n        t = _1220;\n        int param_2 = _1220;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1228 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1233 = fa_fx_texel(param_4);\n    t += 3;\n    int _1240 = int(h0.x + 0.5f);\n    fa_fx_mask = _1240;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1233.xy;\n    float2 cell = gcell;\n    float2 _1255;\n    if (fa_fx_glyph)\n    {\n        _1255 = gframe.xy;\n    }\n    else\n    {\n        _1255 = _1228.xy;\n    }\n    float2 lo = _1255;\n    float2 _1266;\n    if (fa_fx_glyph)\n    {\n        _1266 = gframe.zw;\n    }\n    else\n    {\n        _1266 = _1228.zw;\n    }\n    float2 hi = _1266;\n    if (h0.y > 0.5f)\n    {\n        float2 _1282 = _1228.xy;\n        float2 _1285 = _1228.zw;\n        float2 _1289 = floor(((uv - _1282) / _1285) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1289;\n        float2 _1296 = _1282 + (_1289 * _1285);\n        lo = _1296;\n        hi = _1296 + _1233.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1240 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1240 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1240 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1240 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1240 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1240 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1240 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1240 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1444 = (_1240 & 256) != 0;\n    if (_1444)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1240 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1468 = (_1240 & 1024) != 0;\n    if (_1468)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1480 = (_1240 & 2048) != 0;\n    if (_1480)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1492 = (_1240 & 4096) != 0;\n    if (_1492)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1240 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1240 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1240 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1240 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1571 = (_1240 & 131072) != 0;\n    if (_1571)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1240 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1600 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1480)\n        {\n            float _1614 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1619 = (lo + hi) * 0.5f;\n            p = _1619 + ((p - _1619) * float2(1.0f / _1614, _1614));\n        }\n        if (_1571)\n        {\n            float _1639;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1639 = 1.0f - _1600.y;\n            }\n            else\n            {\n                _1639 = _1600.y;\n            }\n            float _1649 = clamp(_1639, 0.0f, 1.0f);\n            float2 _4555 = p;\n            _4555.x = _4555.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1649) * _1649) * fa_fx_upp.x);\n            p = _4555;\n        }\n        if (_1468)\n        {\n            float2 _1683 = (p - lo) / fa_fx_upp;\n            float _1688 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1692 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1683.y * _1688) + _1692), fa_fx_wave.y * sin((_1683.x * _1688) + _1692)) * fa_fx_upp);\n        }\n        if (_1444)\n        {\n            float _1737 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1737, fa_fx_glitch.w);\n            float2 param_34 = float2(_1737 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4564 = p;\n                _4564.x = _4564.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4564;\n            }\n        }\n        if (_1492)\n        {\n            float2 _1786 = (p - lo) / fa_fx_upp;\n            float2 _1792 = (hi - lo) / fa_fx_upp;\n            float2 _1811 = lo + ((floor((floor(_1786 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1814 = _1786.x;\n            bool _1815 = _1814 >= 0.0f;\n            bool _1821;\n            if (_1815)\n            {\n                _1821 = _1786.y >= 0.0f;\n            }\n            else\n            {\n                _1821 = _1815;\n            }\n            bool _1829;\n            if (_1821)\n            {\n                _1829 = _1814 <= _1792.x;\n            }\n            else\n            {\n                _1829 = _1821;\n            }\n            bool _1837;\n            if (_1829)\n            {\n                _1837 = _1786.y <= _1792.y;\n            }\n            else\n            {\n                _1837 = _1829;\n            }\n            float2 _1839;\n            if (_1837)\n            {\n                float2 _1845 = fa_fx_upp * 0.5f;\n                _1839 = clamp(_1811, lo + _1845, hi - _1845);\n            }\n            else\n            {\n                _1839 = _1811;\n            }\n            p = _1839;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1861 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1861.x);\n    }\n    float3 param = _1861.xyz;\n    float param_1 = xform.y;\n    float3 _1875 = fa_tex_fix(param, param_1);\n    return float4(_1875, _1861.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1887 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1893 = _1887.x;\n    bool _1895 = p.x >= (fa_fx_lo.x - _1893);\n    bool _1906;\n    if (_1895)\n    {\n        _1906 = p.y >= (fa_fx_lo.y - _1887.y);\n    }\n    else\n    {\n        _1906 = _1895;\n    }\n    bool _1917;\n    if (_1906)\n    {\n        _1917 = p.x <= (fa_fx_hi.x + _1893);\n    }\n    else\n    {\n        _1917 = _1906;\n    }\n    bool _1928;\n    if (_1917)\n    {\n        _1928 = p.y <= (fa_fx_hi.y + _1887.y);\n    }\n    else\n    {\n        _1928 = _1917;\n    }\n    return _1928;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1942;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1948 = fa_linear_to_srgb(param);\n            _1942 = _1948;\n        }\n        else\n        {\n            _1942 = c;\n        }\n        float3 res = c;\n        int _1961 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1961; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _1985 = fa_fx_texel(param_2);\n            float3 param_3 = _1985.xyz;\n            float3 _2000 = scene_rgb(param_3);\n            res = lerp(res, _2000, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1942, fa_fx_texel(param_1).xyz))) * _1985.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4580 = t;\n        _4580.w = 0.0f;\n        t = _4580;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2070 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2074 = fa_fx_p - _2070;\n        float2 param_2 = _2074;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2080 = fa_fx_p + _2070;\n        float2 param_3 = _2080;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2074;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4582 = tr;\n            _4582.w = 0.0f;\n            tr = _4582;\n        }\n        float2 param_5 = _2080;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4584 = tb;\n            _4584.w = 0.0f;\n            tb = _4584;\n        }\n        float _2109 = max(t.w, max(tr.w, tb.w));\n        float3 _2130;\n        if (_2109 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2130 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2109.xxx;\n        }\n        else\n        {\n            _2130 = t.xyz;\n        }\n        t = float4(_2130, _2109);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2153 = fa_fx_recolor(param_6);\n        float4 _4595 = t;\n        _4595.x = _2153.x;\n        _4595.y = _2153.y;\n        _4595.z = _2153.z;\n        t = _4595;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2165;\n    if (fa_fx_v > 0.5f)\n    {\n        _2165 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2165 = tex_color(param);\n    }\n    return _2165;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2989 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _2996 = fx_gi_tex.SampleLevel(light_smp, _2989, 0.0f);\n    float _2999 = _2989.x;\n    bool _3000 = _2999 >= 0.0f;\n    bool _3006;\n    if (_3000)\n    {\n        _3006 = _2989.y >= 0.0f;\n    }\n    else\n    {\n        _3006 = _3000;\n    }\n    bool _3012;\n    if (_3006)\n    {\n        _3012 = _2999 <= 1.0f;\n    }\n    else\n    {\n        _3012 = _3006;\n    }\n    bool _3018;\n    if (_3012)\n    {\n        _3018 = _2989.y <= 1.0f;\n    }\n    else\n    {\n        _3018 = _3012;\n    }\n    bool _3025;\n    if (_3018)\n    {\n        _3025 = _2996.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    float3 _3026;\n    if (_3025)\n    {\n        _3026 = (_2996.xyz / _2996.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3026 = 0.0f.xxx;\n    }\n    return _3026;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2963 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2963.xy, 0.0f);\n    return cookie_value(param_3) * _2963.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3048 = _753_lit.y > 0.5f;\n    if (_3048)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3084 = fa_tex_fix(param, param_1);\n        float3 _3087 = (_3084 * 2.0f) - 1.0f.xxx;\n        float _3094 = cos(params.y);\n        float _3096 = sin(params.y);\n        n = normalize(float3((float2(_3094, _3096) * _3087.x) + ((float2(-_3096, _3094) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3087.y), max(_3087.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3129 = !_3048;\n    bool _3135;\n    if (_3129)\n    {\n        _3135 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3135 = _3129;\n    }\n    float3 _3138;\n    if (_3135)\n    {\n        _3138 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3138 = _753_ambient.xyz;\n    }\n    float3 total = _3138;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3163;\n    if (_3135)\n    {\n        _3163 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3163 = _3135;\n    }\n    if (_3163)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3289;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3200;\n        if (!_3135)\n        {\n            _3200 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3200 = _3135;\n        }\n        if (_3200)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3226 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3226) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3245 = float3(_3226, _753_light_pos[i].z);\n            l = _3245 / max(length(_3245), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3226;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3226;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3048)\n        {\n            _3289 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3289 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3289));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3548 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3552 = uv * _3548;\n    float _3558 = _3548.x;\n    float _3560 = _3548.y;\n    float _3562 = clamp(shape_rs.x, 0.0f, min(_3558, _3560));\n    float2 _3573 = (abs(_3552) - _3548) + _3562.xx;\n    float d = (length(max(_3573, 0.0f.xx)) + min(max(_3573.x, _3573.y), 0.0f)) - _3562;\n    float ax = params.y;\n    bool _3594 = params.y > 15.0f;\n    if (_3594)\n    {\n        ax -= 20.0f;\n    }\n    float _3605;\n    if (ax <= (-1.5f))\n    {\n        _3605 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3605 = 0.0f;\n    }\n    if (_3605 > 0.0f)\n    {\n        float _3619 = _3605 * 0.5f;\n        d = abs(d + _3619) - _3619;\n    }\n    float _3627 = fwidth(d);\n    float _3628 = max(_3627, 9.9999997473787516355514526367188e-05f);\n    float _3638 = clamp(0.5f - (d / max(shape_rs.y, _3628)), 0.0f, 1.0f);\n    float _3643;\n    if (shape_rs.y > _3628)\n    {\n        _3643 = (_3638 * _3638) * (3.0f - (2.0f * _3638));\n    }\n    else\n    {\n        _3643 = _3638;\n    }\n    float4 c = color;\n    bool _3663 = (_3605 <= 0.0f) && (ax > (-0.5f));\n    if (_3663)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3677 = cos(ax);\n            float _3679 = sin(ax);\n            g = ((dot(_3552, float2(_3677, _3679)) / max((abs(_3677) * _3558) + (abs(_3679) * _3560), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3594)\n        {\n            float4 _3722 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3722;\n            float3 param = _3722.xyz;\n            float param_1 = xform.y;\n            float3 _3729 = fa_tex_fix(param, param_1);\n            float4 _4660 = c;\n            _4660.x = _3729.x;\n            _4660.y = _3729.y;\n            _4660.z = _3729.z;\n            c = _4660;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3741 = scene_rgb(param_2);\n            float4 _3766 = lerp(float4(color.xyz * color.w, color.w), float4(_3741 * color2.w, color2.w), g.xxxx);\n            float _3768 = _3766.w;\n            float3 _3770;\n            if (_3768 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3770 = _3766.xyz / _3768.xxx;\n            }\n            else\n            {\n                _3770 = color.xyz;\n            }\n            c = float4(_3770, _3768);\n        }\n    }\n    float4 _4669 = c;\n    _4669.w = _4669.w * _3643;\n    c = _4669;\n    if (_3663 || (shape_rs.y > 0.0f))\n    {\n        float _3811 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3820 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3820 + (_3811 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3826 = fa_srgb_to_linear(param_4);\n            float4 _4672 = c;\n            _4672.x = _3826.x;\n            _4672.y = _3826.y;\n            _4672.z = _3826.z;\n            c = _4672;\n        }\n        else\n        {\n            float4 _3836 = c;\n            float3 _3839 = _3836.xyz + (_3811 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4679 = _3836;\n            _4679.x = _3839.x;\n            _4679.y = _3839.y;\n            _4679.z = _3839.z;\n            c = _4679;\n        }\n        float4 _4684 = c;\n        _4684.w = clamp(_4684.w + ((_3811 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4684.w)), 0.0f, 1.0f);\n        c = _4684;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3326 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3330 = tex.SampleGrad(smp, fa_fx_p - _3326, fa_fx_ddx, fa_fx_ddy);\n    float _3331 = _3330.w;\n    float4 _3343 = tex.SampleGrad(smp, fa_fx_p + _3326, fa_fx_ddx, fa_fx_ddy);\n    float _3344 = _3343.w;\n    float2 _3352 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3356 = tex.SampleGrad(smp, fa_fx_p - _3352, fa_fx_ddx, fa_fx_ddy);\n    float _3357 = _3356.w;\n    float4 _3369 = tex.SampleGrad(smp, fa_fx_p + _3352, fa_fx_ddx, fa_fx_ddy);\n    float _3370 = _3369.w;\n    float _3385 = _3331 - _3344;\n    float _3388 = _3370 - _3357;\n    float _3398 = cos(params.y);\n    float _3400 = sin(params.y);\n    float2 _3426 = ((float2(_3398, _3400) * _3385) + ((float2(-_3400, _3398) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3388)) / max(length(float2(_3385, _3388)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3472 = _753_light_pos[i].xy - world_xy;\n            float _3475 = length(_3472);\n            att = pow(clamp(1.0f - (_3475 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3472 / max(_3475, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3472;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3472;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3426, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3331, _3344), min(_3357, _3370))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _759 = gl_FragCoord.xy * _753_fa_target.xy;\n    float _763 = _759.y;\n    return float2(_759.x, lerp(_763, 1.0f - _763, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _801 = base_mode < 0.5f;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0f;\n    }\n    QuadInput _4518 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _813 };\n    return _4518;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _850 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _855;\n    if (fa_fx_glyph)\n    {\n        _855 = _850.x;\n    }\n    else\n    {\n        _855 = _850.w;\n    }\n    bool _868 = p.x >= lo.x;\n    bool _876;\n    if (_868)\n    {\n        _876 = p.y >= lo.y;\n    }\n    else\n    {\n        _876 = _868;\n    }\n    bool _884;\n    if (_876)\n    {\n        _884 = p.x <= hi.x;\n    }\n    else\n    {\n        _884 = _876;\n    }\n    bool _892;\n    if (_884)\n    {\n        _892 = p.y <= hi.y;\n    }\n    else\n    {\n        _892 = _884;\n    }\n    return _892 ? _855 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1117 = floor(p);\n    float2 _1120 = frac(p);\n    float2 _1129 = (_1120 * _1120) * (3.0f.xx - (_1120 * 2.0f));\n    float2 param = _1117;\n    float2 param_1 = _1117 + float2(1.0f, 0.0f);\n    float _1140 = _1129.x;\n    float2 param_2 = _1117 + float2(0.0f, 1.0f);\n    float2 param_3 = _1117 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1140), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1140), _1129.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _901 = float((i % 3) - 1);\n    float2 d = float2(_901, float((i / 3) - 1));\n    bool _909 = _901 != 0.0f;\n    bool _915;\n    if (_909)\n    {\n        _915 = d.y != 0.0f;\n    }\n    else\n    {\n        _915 = _909;\n    }\n    if (_915 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _945;\n    float _997;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _945 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _945 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _945;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _945) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _995 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _997 = min(m, _995);\n            }\n            else\n            {\n                _997 = max(m, _995);\n            }\n            m = _997;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1018 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1034 = (radius * float(k)) / _1018;\n        float _1041 = 1.0f - (float(k - 1) / _1018);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1034) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1041 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1018 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2189 = fa_fx_p - fa_fx_lo;\n    float2 _2194 = _2189 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2198 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2199 = fa_fx_lo - _2198;\n    float2 _2204 = fa_fx_hi + _2198;\n    bool _2210 = fa_fx_p.x >= _2199.x;\n    bool _2218;\n    if (_2210)\n    {\n        _2218 = fa_fx_p.y >= _2199.y;\n    }\n    else\n    {\n        _2218 = _2210;\n    }\n    bool _2226;\n    if (_2218)\n    {\n        _2226 = fa_fx_p.x <= _2204.x;\n    }\n    else\n    {\n        _2226 = _2218;\n    }\n    bool _2234;\n    if (_2226)\n    {\n        _2234 = fa_fx_p.y <= _2204.y;\n    }\n    else\n    {\n        _2234 = _2226;\n    }\n    bool inside = _2234;\n    bool _2236 = !_2234;\n    bool _2242;\n    if (_2236)\n    {\n        _2242 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2242 = _2236;\n    }\n    if (_2242)\n    {\n        float2 _2249 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2249;\n        bool _2254 = fa_fx_in(param);\n        bool _2263;\n        if (!_2254)\n        {\n            float2 param_1 = fa_fx_p + _2249;\n            _2263 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2263 = _2254;\n        }\n        inside = _2263;\n    }\n    float _2266;\n    if (inside)\n    {\n        _2266 = c.w;\n    }\n    else\n    {\n        _2266 = 0.0f;\n    }\n    float alpha = _2266;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2199;\n    float2 param_4 = _2204;\n    float _2283 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2189) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2326 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2333 = smoothstep(_2326, _2326 + 0.0199999995529651641845703125f, n);\n        float _2337 = _2326 + fa_fx_dis_b.x;\n        alpha *= _2333;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2357 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2357, (((1.0f - smoothstep(_2337, _2337 + 0.0199999995529651641845703125f, n)) * _2333) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2396 = ((dot(_2194 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2407 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2413 = smoothstep(_2407, _2407 + 0.0199999995529651641845703125f, _2396);\n        float _2417 = _2407 + fa_fx_burn_c.x;\n        alpha *= _2413;\n        float3 _2457 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2461 = scene_rgb(param_7);\n        float3 _2464 = lerp(_2457, _2461, ((((1.0f - smoothstep(_2417, _2417 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2396)) * _2413) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2464;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2469 = scene_rgb(param_8);\n        rgb = lerp(_2464, _2469, (((1.0f - smoothstep(_2417, _2417 + 0.0199999995529651641845703125f, _2396)) * _2413) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2490 = cos(fa_fx_grad_b.w);\n            float _2493 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2194 - 0.5f.xx, float2(_2490, _2493)) / ((abs(_2490) + abs(_2493)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2521 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2521, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2556 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2572 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2572 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2556))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2556), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2199;\n            float2 param_14 = _2204;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2631 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2631, ((_2283 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2650 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2650, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2683 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2688 = 0.5f * _2683;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2706 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2706, ((1.0f - smoothstep(0.0f, _2688, abs(((dot(_2194 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2683, 1.0f + _2688, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2722 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2740 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2744 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2744;\n            float2 param_23 = _2199;\n            float2 param_24 = _2204;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2740; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2744 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2199;\n                float2 param_29 = _2204;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2796 = ((s / (2.0f + float(_2740))) * fa_fx_shad_a.w) * _2722;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2800 = scene_rgb(param_30);\n            acc = float4(_2800 * _2796, _2796);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2199;\n            float2 param_33 = _2204;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2836 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2722;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2840 = scene_rgb(param_37);\n            acc = float4(_2840 * _2836, _2836) + (acc * (1.0f - _2836));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2199;\n            float2 param_40 = _2204;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2885 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2283)) * fa_fx_outl_a.w) * _2722;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2889 = scene_rgb(param_45);\n            acc = float4(_2889 * _2885, _2885) + (acc * (1.0f - _2885));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2914 = acc;\n    float4 _2918 = float4(rgb * alpha, alpha) + (_2914 * (1.0f - alpha));\n    acc = _2918;\n    float3 _2922;\n    if (_2918.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2922 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2922 = rgb;\n    }\n    return float4(_2922, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3865 = fa_fx_v > 0.5f;\n    if (_3865)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3877 = params.x > 31.5f;\n    if (_3877)\n    {\n        mode -= 32.0f;\n    }\n    float _3885 = mode;\n    bool _3887 = _3885 > 15.5f;\n    if (_3887)\n    {\n        mode -= 16.0f;\n    }\n    float _3895 = mode;\n    bool _3897 = _3895 > 7.5f;\n    if (_3897)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3887)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3887)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3955 = fa_fx_color();\n                float4 _3957 = _3955 * color;\n                float4 param_4 = _3957;\n                float param_5 = mode;\n                float _3964 = _3957.w;\n                frag_color = float4(lit_color(param_4, param_5), _3964);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3964;\n                    float param_7 = mode;\n                    float4 _3980 = frag_color;\n                    float3 _3982 = _3980.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3982.x;\n                    frag_color.y = _3982.y;\n                    frag_color.z = _3982.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3865)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4004 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4008 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4008 * _4004.xyz, color.w * _4004.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4040 = length(uv);\n                    float _4043 = fwidth(_4040);\n                    float _4044 = max(_4043, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4040) / _4044) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4040) / _4044) + 0.5f, 0.0f, 1.0f) * clamp(((_4040 - params.y) / _4044) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4084 = clamp(1.0f - _4040, 0.0f, 1.0f);\n                            cov = (_4084 * _4084) * (3.0f - (2.0f * _4084));\n                        }\n                    }\n                    float3 _4093;\n                    if (_3887)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4093 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4093 = color.xyz;\n                    }\n                    frag_color = float4(_4093, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4157 = fa_tex_fix(param_11, param_12);\n            e *= _4157;\n        }\n        float4 _4161 = frag_color;\n        float3 _4163 = _4161.xyz + e;\n        frag_color.x = _4163.x;\n        frag_color.y = _4163.y;\n        frag_color.z = _4163.z;\n    }\n    float param_13 = mode;\n    QuadInput _4173 = fa_quad_input(param_13);\n    float4 _4498 = frag_color;\n    fa_inst_load();\n    QuadInput _4497 = { fa_fx_p, _4173.color, _4173.world_pos, _4173.screen_uv, _4173.time, _4173.mode, _4173.custom, _4173.life };\n    QuadInput param_14 = _4497;\n    QuadSurface _4500 = { _4498 };\n    QuadSurface param_15 = _4500;\n    fragment(param_14, param_15);\n    _4498 = param_15.color;\n    frag_color = param_15.color;\n    if (_3865)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3877)\n    {\n        float4 _4198 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4203 = scene_rgb(param_17);\n        float3 _4207 = lerp(_4198.xyz, _4203, color2.w.xxx);\n        frag_color.x = _4207.x;\n        frag_color.y = _4207.y;\n        frag_color.z = _4207.z;\n    }\n    if (_3897)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4230 = _753_fog_col.w > 0.0f;\n    bool _4238;\n    if (!_4230)\n    {\n        _4238 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4238 = _4230;\n    }\n    if (_4238)\n    {\n        float3 _4252 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4258 = dot(_4252, _753_fog_c.xyz);\n        bool _4262 = _753_fog_c.w > 0.5f;\n        float _4263;\n        if (_4262)\n        {\n            _4263 = _4258;\n        }\n        else\n        {\n            _4263 = length(_4252);\n        }\n        float _4275 = _4263 - _753_fog_b.x;\n        if (_4275 > 0.0f)\n        {\n            float _4284 = _753_fog_col.w * _4275;\n            float tau = _4284 * _4284;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4300;\n                if (_4262)\n                {\n                    _4300 = world_xy.y - (_753_fog_c.y * _4258);\n                }\n                else\n                {\n                    _4300 = _753_fog_eye.y;\n                }\n                float _4321 = lerp(_4300, world_xy.y, clamp(_753_fog_b.x / _4263, 0.0f, 1.0f));\n                float _4325 = world_xy.y - _4321;\n                float _4330 = _4321 - _753_fog_b.z;\n                float _4335 = world_xy.y - _753_fog_b.z;\n                bool _4338 = _4330 <= 0.0f;\n                bool _4339 = !_4338;\n                bool _4345;\n                if (_4339)\n                {\n                    _4345 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4345 = _4338;\n                }\n                float _4346;\n                if (_4345)\n                {\n                    _4346 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4346 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4330, 80.0f));\n                }\n                bool _4373;\n                if (_4339)\n                {\n                    _4373 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4373 = _4338;\n                }\n                float _4374;\n                if (_4373)\n                {\n                    _4374 = _753_fog_b.y * _4330;\n                }\n                else\n                {\n                    _4374 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4330, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4399 = _4335 <= 0.0f;\n                bool _4406;\n                if (!_4399)\n                {\n                    _4406 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4406 = _4399;\n                }\n                float _4407;\n                if (_4406)\n                {\n                    _4407 = _753_fog_b.y * _4335;\n                }\n                else\n                {\n                    _4407 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4335, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4434;\n                if (abs(_4325) < 0.001000000047497451305389404296875f)\n                {\n                    _4434 = _4346;\n                }\n                else\n                {\n                    _4434 = (_4407 - _4374) / _4325;\n                }\n                tau += (_4275 * max(_4434, 0.0f));\n            }\n            float4 _4457 = frag_color;\n            float3 _4465 = lerp(_4457.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4465.x;\n            frag_color.y = _4465.y;\n            frag_color.z = _4465.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_weather : packoffset(c58);\n    float4 _131_fa_weather2 : packoffset(c59);\n    float4 _131_fa_target : packoffset(c60);\n    float4 _131_fx_emit : packoffset(c61);\n    float4 _131_fx_emit_uv : packoffset(c62);\n    float4 _131_fx_rim : packoffset(c63);\n    float4 _131_fx_rim_uv : packoffset(c64);\n    float4 _131_light_cookie[16] : packoffset(c65);\n    float4 _131_light_cookie_xf[16] : packoffset(c81);\n    float4 _131_fa_scene : packoffset(c97);\n    float4 _131_fa_world_uv[3] : packoffset(c98);\n    float4 _131_gi_xf : packoffset(c101);\n    float4 _131_gi_p : packoffset(c102);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _312 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _312;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nvoid frag_main()\n{\n    float4 _225 = tex.Sample(smp, uv);\n    float3 param = _225.xyz;\n    float param_1 = xform.y;\n    float3 _236 = fa_tex_fix(param, param_1);\n    frag_color = float4(_236, _225.w) * color;\n    float param_2 = 0.0f;\n    float4 _292 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _294 = { _292 };\n    QuadSurface param_4 = _294;\n    fragment(param_3, param_4);\n    _292 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
