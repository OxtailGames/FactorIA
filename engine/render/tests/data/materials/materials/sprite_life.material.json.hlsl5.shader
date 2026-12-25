{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _171 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _171;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_weather : packoffset(c58);\n    float4 _753_fa_weather2 : packoffset(c59);\n    float4 _753_fa_target : packoffset(c60);\n    float4 _753_fx_emit : packoffset(c61);\n    float4 _753_fx_emit_uv : packoffset(c62);\n    float4 _753_fx_rim : packoffset(c63);\n    float4 _753_fx_rim_uv : packoffset(c64);\n    float4 _753_light_cookie[16] : packoffset(c65);\n    float4 _753_light_cookie_xf[16] : packoffset(c81);\n    float4 _753_fa_scene : packoffset(c97);\n    float4 _753_fa_world_uv[3] : packoffset(c98);\n    float4 _753_gi_xf : packoffset(c101);\n    float4 _753_gi_p : packoffset(c102);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1106 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1116 = _1106 + dot(_1106, _1106.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1116.x + _1116.y) * _1116.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1201 = int(fa_fx_v + 0.5f);\n    int t = _1201;\n    int param = _1201;\n    float4 _1205 = fa_fx_texel(param);\n    float4 h0 = _1205;\n    fa_fx_glyph = _1205.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1232 = t;\n        int _1233 = _1232 + int(h0.x - 0.5f);\n        t = _1233;\n        int param_2 = _1233;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1241 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1246 = fa_fx_texel(param_4);\n    t += 3;\n    int _1253 = int(h0.x + 0.5f);\n    fa_fx_mask = _1253;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1246.xy;\n    float2 cell = gcell;\n    float2 _1268;\n    if (fa_fx_glyph)\n    {\n        _1268 = gframe.xy;\n    }\n    else\n    {\n        _1268 = _1241.xy;\n    }\n    float2 lo = _1268;\n    float2 _1279;\n    if (fa_fx_glyph)\n    {\n        _1279 = gframe.zw;\n    }\n    else\n    {\n        _1279 = _1241.zw;\n    }\n    float2 hi = _1279;\n    if (h0.y > 0.5f)\n    {\n        float2 _1295 = _1241.xy;\n        float2 _1298 = _1241.zw;\n        float2 _1302 = floor(((uv - _1295) / _1298) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1302;\n        float2 _1309 = _1295 + (_1302 * _1298);\n        lo = _1309;\n        hi = _1309 + _1246.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1253 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1253 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1253 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1253 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1253 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1253 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1253 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1253 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1457 = (_1253 & 256) != 0;\n    if (_1457)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1253 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1481 = (_1253 & 1024) != 0;\n    if (_1481)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1493 = (_1253 & 2048) != 0;\n    if (_1493)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1505 = (_1253 & 4096) != 0;\n    if (_1505)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1253 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1253 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1253 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1253 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1584 = (_1253 & 131072) != 0;\n    if (_1584)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1253 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1613 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1493)\n        {\n            float _1627 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1632 = (lo + hi) * 0.5f;\n            p = _1632 + ((p - _1632) * float2(1.0f / _1627, _1627));\n        }\n        if (_1584)\n        {\n            float _1652;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1652 = 1.0f - _1613.y;\n            }\n            else\n            {\n                _1652 = _1613.y;\n            }\n            float _1662 = clamp(_1652, 0.0f, 1.0f);\n            float2 _4572 = p;\n            _4572.x = _4572.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1662) * _1662) * fa_fx_upp.x);\n            p = _4572;\n        }\n        if (_1481)\n        {\n            float2 _1696 = (p - lo) / fa_fx_upp;\n            float _1701 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1705 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1696.y * _1701) + _1705), fa_fx_wave.y * sin((_1696.x * _1701) + _1705)) * fa_fx_upp);\n        }\n        if (_1457)\n        {\n            float _1750 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1750, fa_fx_glitch.w);\n            float2 param_34 = float2(_1750 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4581 = p;\n                _4581.x = _4581.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4581;\n            }\n        }\n        if (_1505)\n        {\n            float2 _1799 = (p - lo) / fa_fx_upp;\n            float2 _1805 = (hi - lo) / fa_fx_upp;\n            float2 _1824 = lo + ((floor((floor(_1799 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1827 = _1799.x;\n            bool _1828 = _1827 >= 0.0f;\n            bool _1834;\n            if (_1828)\n            {\n                _1834 = _1799.y >= 0.0f;\n            }\n            else\n            {\n                _1834 = _1828;\n            }\n            bool _1842;\n            if (_1834)\n            {\n                _1842 = _1827 <= _1805.x;\n            }\n            else\n            {\n                _1842 = _1834;\n            }\n            bool _1850;\n            if (_1842)\n            {\n                _1850 = _1799.y <= _1805.y;\n            }\n            else\n            {\n                _1850 = _1842;\n            }\n            float2 _1852;\n            if (_1850)\n            {\n                float2 _1858 = fa_fx_upp * 0.5f;\n                _1852 = clamp(_1824, lo + _1858, hi - _1858);\n            }\n            else\n            {\n                _1852 = _1824;\n            }\n            p = _1852;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1874 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1874.x);\n    }\n    float3 param = _1874.xyz;\n    float param_1 = xform.y;\n    float3 _1888 = fa_tex_fix(param, param_1);\n    return float4(_1888, _1874.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1900 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1906 = _1900.x;\n    bool _1908 = p.x >= (fa_fx_lo.x - _1906);\n    bool _1919;\n    if (_1908)\n    {\n        _1919 = p.y >= (fa_fx_lo.y - _1900.y);\n    }\n    else\n    {\n        _1919 = _1908;\n    }\n    bool _1930;\n    if (_1919)\n    {\n        _1930 = p.x <= (fa_fx_hi.x + _1906);\n    }\n    else\n    {\n        _1930 = _1919;\n    }\n    bool _1941;\n    if (_1930)\n    {\n        _1941 = p.y <= (fa_fx_hi.y + _1900.y);\n    }\n    else\n    {\n        _1941 = _1930;\n    }\n    return _1941;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1955;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1961 = fa_linear_to_srgb(param);\n            _1955 = _1961;\n        }\n        else\n        {\n            _1955 = c;\n        }\n        float3 res = c;\n        int _1974 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1974; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _1998 = fa_fx_texel(param_2);\n            float3 param_3 = _1998.xyz;\n            float3 _2013 = scene_rgb(param_3);\n            res = lerp(res, _2013, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1955, fa_fx_texel(param_1).xyz))) * _1998.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4597 = t;\n        _4597.w = 0.0f;\n        t = _4597;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2083 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2087 = fa_fx_p - _2083;\n        float2 param_2 = _2087;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2093 = fa_fx_p + _2083;\n        float2 param_3 = _2093;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2087;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4599 = tr;\n            _4599.w = 0.0f;\n            tr = _4599;\n        }\n        float2 param_5 = _2093;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4601 = tb;\n            _4601.w = 0.0f;\n            tb = _4601;\n        }\n        float _2122 = max(t.w, max(tr.w, tb.w));\n        float3 _2143;\n        if (_2122 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2143 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2122.xxx;\n        }\n        else\n        {\n            _2143 = t.xyz;\n        }\n        t = float4(_2143, _2122);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2166 = fa_fx_recolor(param_6);\n        float4 _4612 = t;\n        _4612.x = _2166.x;\n        _4612.y = _2166.y;\n        _4612.z = _2166.z;\n        t = _4612;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2178;\n    if (fa_fx_v > 0.5f)\n    {\n        _2178 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2178 = tex_color(param);\n    }\n    return _2178;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3002 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _3009 = fx_gi_tex.SampleLevel(light_smp, _3002, 0.0f);\n    float _3012 = _3002.x;\n    bool _3013 = _3012 >= 0.0f;\n    bool _3019;\n    if (_3013)\n    {\n        _3019 = _3002.y >= 0.0f;\n    }\n    else\n    {\n        _3019 = _3013;\n    }\n    bool _3025;\n    if (_3019)\n    {\n        _3025 = _3012 <= 1.0f;\n    }\n    else\n    {\n        _3025 = _3019;\n    }\n    bool _3031;\n    if (_3025)\n    {\n        _3031 = _3002.y <= 1.0f;\n    }\n    else\n    {\n        _3031 = _3025;\n    }\n    bool _3038;\n    if (_3031)\n    {\n        _3038 = _3009.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3038 = _3031;\n    }\n    float3 _3039;\n    if (_3038)\n    {\n        _3039 = (_3009.xyz / _3009.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3039 = 0.0f.xxx;\n    }\n    return _3039;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2976 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2976.xy, 0.0f);\n    return cookie_value(param_3) * _2976.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3061 = _753_lit.y > 0.5f;\n    if (_3061)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3097 = fa_tex_fix(param, param_1);\n        float3 _3100 = (_3097 * 2.0f) - 1.0f.xxx;\n        float _3107 = cos(params.y);\n        float _3109 = sin(params.y);\n        n = normalize(float3((float2(_3107, _3109) * _3100.x) + ((float2(-_3109, _3107) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3100.y), max(_3100.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3142 = !_3061;\n    bool _3148;\n    if (_3142)\n    {\n        _3148 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3148 = _3142;\n    }\n    float3 _3151;\n    if (_3148)\n    {\n        _3151 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3151 = _753_ambient.xyz;\n    }\n    float3 total = _3151;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3176;\n    if (_3148)\n    {\n        _3176 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3176 = _3148;\n    }\n    if (_3176)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3302;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3213;\n        if (!_3148)\n        {\n            _3213 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3213 = _3148;\n        }\n        if (_3213)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3239 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3239) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3258 = float3(_3239, _753_light_pos[i].z);\n            l = _3258 / max(length(_3258), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3239;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3239;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3061)\n        {\n            _3302 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3302 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3302));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3561 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3565 = uv * _3561;\n    float _3571 = _3561.x;\n    float _3573 = _3561.y;\n    float _3575 = clamp(shape_rs.x, 0.0f, min(_3571, _3573));\n    float2 _3586 = (abs(_3565) - _3561) + _3575.xx;\n    float d = (length(max(_3586, 0.0f.xx)) + min(max(_3586.x, _3586.y), 0.0f)) - _3575;\n    float ax = params.y;\n    bool _3607 = params.y > 15.0f;\n    if (_3607)\n    {\n        ax -= 20.0f;\n    }\n    float _3618;\n    if (ax <= (-1.5f))\n    {\n        _3618 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3618 = 0.0f;\n    }\n    if (_3618 > 0.0f)\n    {\n        float _3632 = _3618 * 0.5f;\n        d = abs(d + _3632) - _3632;\n    }\n    float _3640 = fwidth(d);\n    float _3641 = max(_3640, 9.9999997473787516355514526367188e-05f);\n    float _3651 = clamp(0.5f - (d / max(shape_rs.y, _3641)), 0.0f, 1.0f);\n    float _3656;\n    if (shape_rs.y > _3641)\n    {\n        _3656 = (_3651 * _3651) * (3.0f - (2.0f * _3651));\n    }\n    else\n    {\n        _3656 = _3651;\n    }\n    float4 c = color;\n    bool _3676 = (_3618 <= 0.0f) && (ax > (-0.5f));\n    if (_3676)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3690 = cos(ax);\n            float _3692 = sin(ax);\n            g = ((dot(_3565, float2(_3690, _3692)) / max((abs(_3690) * _3571) + (abs(_3692) * _3573), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3607)\n        {\n            float4 _3735 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3735;\n            float3 param = _3735.xyz;\n            float param_1 = xform.y;\n            float3 _3742 = fa_tex_fix(param, param_1);\n            float4 _4677 = c;\n            _4677.x = _3742.x;\n            _4677.y = _3742.y;\n            _4677.z = _3742.z;\n            c = _4677;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3754 = scene_rgb(param_2);\n            float4 _3779 = lerp(float4(color.xyz * color.w, color.w), float4(_3754 * color2.w, color2.w), g.xxxx);\n            float _3781 = _3779.w;\n            float3 _3783;\n            if (_3781 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3783 = _3779.xyz / _3781.xxx;\n            }\n            else\n            {\n                _3783 = color.xyz;\n            }\n            c = float4(_3783, _3781);\n        }\n    }\n    float4 _4686 = c;\n    _4686.w = _4686.w * _3656;\n    c = _4686;\n    if (_3676 || (shape_rs.y > 0.0f))\n    {\n        float _3828 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_753_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3837 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3837 + (_3828 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3843 = fa_srgb_to_linear(param_4);\n            float4 _4689 = c;\n            _4689.x = _3843.x;\n            _4689.y = _3843.y;\n            _4689.z = _3843.z;\n            c = _4689;\n        }\n        else\n        {\n            float4 _3853 = c;\n            float3 _3856 = _3853.xyz + (_3828 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4696 = _3853;\n            _4696.x = _3856.x;\n            _4696.y = _3856.y;\n            _4696.z = _3856.z;\n            c = _4696;\n        }\n        float4 _4701 = c;\n        _4701.w = clamp(_4701.w + ((_3828 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4701.w)), 0.0f, 1.0f);\n        c = _4701;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3339 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3343 = tex.SampleGrad(smp, fa_fx_p - _3339, fa_fx_ddx, fa_fx_ddy);\n    float _3344 = _3343.w;\n    float4 _3356 = tex.SampleGrad(smp, fa_fx_p + _3339, fa_fx_ddx, fa_fx_ddy);\n    float _3357 = _3356.w;\n    float2 _3365 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3369 = tex.SampleGrad(smp, fa_fx_p - _3365, fa_fx_ddx, fa_fx_ddy);\n    float _3370 = _3369.w;\n    float4 _3382 = tex.SampleGrad(smp, fa_fx_p + _3365, fa_fx_ddx, fa_fx_ddy);\n    float _3383 = _3382.w;\n    float _3398 = _3344 - _3357;\n    float _3401 = _3383 - _3370;\n    float _3411 = cos(params.y);\n    float _3413 = sin(params.y);\n    float2 _3439 = ((float2(_3411, _3413) * _3398) + ((float2(-_3413, _3411) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3401)) / max(length(float2(_3398, _3401)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3485 = _753_light_pos[i].xy - world_xy;\n            float _3488 = length(_3485);\n            att = pow(clamp(1.0f - (_3488 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3485 / max(_3488, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3485;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3485;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3439, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3344, _3357), min(_3370, _3383))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _764 = (gl_FragCoord.xy - float2(_753_fa_target.w, 0.0f)) * _753_fa_target.xy;\n    float _768 = _764.y;\n    return float2(_764.x, lerp(_768, 1.0f - _768, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5f;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0f;\n    }\n    QuadInput _4535 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _817 };\n    return _4535;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _863 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _868;\n    if (fa_fx_glyph)\n    {\n        _868 = _863.x;\n    }\n    else\n    {\n        _868 = _863.w;\n    }\n    bool _881 = p.x >= lo.x;\n    bool _889;\n    if (_881)\n    {\n        _889 = p.y >= lo.y;\n    }\n    else\n    {\n        _889 = _881;\n    }\n    bool _897;\n    if (_889)\n    {\n        _897 = p.x <= hi.x;\n    }\n    else\n    {\n        _897 = _889;\n    }\n    bool _905;\n    if (_897)\n    {\n        _905 = p.y <= hi.y;\n    }\n    else\n    {\n        _905 = _897;\n    }\n    return _905 ? _868 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1130 = floor(p);\n    float2 _1133 = frac(p);\n    float2 _1142 = (_1133 * _1133) * (3.0f.xx - (_1133 * 2.0f));\n    float2 param = _1130;\n    float2 param_1 = _1130 + float2(1.0f, 0.0f);\n    float _1153 = _1142.x;\n    float2 param_2 = _1130 + float2(0.0f, 1.0f);\n    float2 param_3 = _1130 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1153), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1153), _1142.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _914 = float((i % 3) - 1);\n    float2 d = float2(_914, float((i / 3) - 1));\n    bool _922 = _914 != 0.0f;\n    bool _928;\n    if (_922)\n    {\n        _928 = d.y != 0.0f;\n    }\n    else\n    {\n        _928 = _922;\n    }\n    if (_928 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _958;\n    float _1010;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _958 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _958 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _958;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _958) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1008 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1010 = min(m, _1008);\n            }\n            else\n            {\n                _1010 = max(m, _1008);\n            }\n            m = _1010;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1031 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1047 = (radius * float(k)) / _1031;\n        float _1054 = 1.0f - (float(k - 1) / _1031);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1047) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1054 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1031 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2202 = fa_fx_p - fa_fx_lo;\n    float2 _2207 = _2202 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2211 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2212 = fa_fx_lo - _2211;\n    float2 _2217 = fa_fx_hi + _2211;\n    bool _2223 = fa_fx_p.x >= _2212.x;\n    bool _2231;\n    if (_2223)\n    {\n        _2231 = fa_fx_p.y >= _2212.y;\n    }\n    else\n    {\n        _2231 = _2223;\n    }\n    bool _2239;\n    if (_2231)\n    {\n        _2239 = fa_fx_p.x <= _2217.x;\n    }\n    else\n    {\n        _2239 = _2231;\n    }\n    bool _2247;\n    if (_2239)\n    {\n        _2247 = fa_fx_p.y <= _2217.y;\n    }\n    else\n    {\n        _2247 = _2239;\n    }\n    bool inside = _2247;\n    bool _2249 = !_2247;\n    bool _2255;\n    if (_2249)\n    {\n        _2255 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2255 = _2249;\n    }\n    if (_2255)\n    {\n        float2 _2262 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2262;\n        bool _2267 = fa_fx_in(param);\n        bool _2276;\n        if (!_2267)\n        {\n            float2 param_1 = fa_fx_p + _2262;\n            _2276 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2276 = _2267;\n        }\n        inside = _2276;\n    }\n    float _2279;\n    if (inside)\n    {\n        _2279 = c.w;\n    }\n    else\n    {\n        _2279 = 0.0f;\n    }\n    float alpha = _2279;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2212;\n    float2 param_4 = _2217;\n    float _2296 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2202) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2339 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2346 = smoothstep(_2339, _2339 + 0.0199999995529651641845703125f, n);\n        float _2350 = _2339 + fa_fx_dis_b.x;\n        alpha *= _2346;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2370 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2370, (((1.0f - smoothstep(_2350, _2350 + 0.0199999995529651641845703125f, n)) * _2346) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2409 = ((dot(_2207 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2420 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2426 = smoothstep(_2420, _2420 + 0.0199999995529651641845703125f, _2409);\n        float _2430 = _2420 + fa_fx_burn_c.x;\n        alpha *= _2426;\n        float3 _2470 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2474 = scene_rgb(param_7);\n        float3 _2477 = lerp(_2470, _2474, ((((1.0f - smoothstep(_2430, _2430 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2409)) * _2426) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2477;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2482 = scene_rgb(param_8);\n        rgb = lerp(_2477, _2482, (((1.0f - smoothstep(_2430, _2430 + 0.0199999995529651641845703125f, _2409)) * _2426) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2503 = cos(fa_fx_grad_b.w);\n            float _2506 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2207 - 0.5f.xx, float2(_2503, _2506)) / ((abs(_2503) + abs(_2506)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2534 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2534, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2569 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2585 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2585 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2569))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2569), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2212;\n            float2 param_14 = _2217;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2644 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2644, ((_2296 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2663 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2663, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2696 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2701 = 0.5f * _2696;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2719 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2719, ((1.0f - smoothstep(0.0f, _2701, abs(((dot(_2207 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2696, 1.0f + _2701, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2735 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2753 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2757 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2757;\n            float2 param_23 = _2212;\n            float2 param_24 = _2217;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2753; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2757 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2212;\n                float2 param_29 = _2217;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2809 = ((s / (2.0f + float(_2753))) * fa_fx_shad_a.w) * _2735;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2813 = scene_rgb(param_30);\n            acc = float4(_2813 * _2809, _2809);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2212;\n            float2 param_33 = _2217;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2849 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2735;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2853 = scene_rgb(param_37);\n            acc = float4(_2853 * _2849, _2849) + (acc * (1.0f - _2849));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2212;\n            float2 param_40 = _2217;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2898 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2296)) * fa_fx_outl_a.w) * _2735;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2902 = scene_rgb(param_45);\n            acc = float4(_2902 * _2898, _2898) + (acc * (1.0f - _2898));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2927 = acc;\n    float4 _2931 = float4(rgb * alpha, alpha) + (_2927 * (1.0f - alpha));\n    acc = _2931;\n    float3 _2935;\n    if (_2931.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2935 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2935 = rgb;\n    }\n    return float4(_2935, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3882 = fa_fx_v > 0.5f;\n    if (_3882)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3894 = params.x > 31.5f;\n    if (_3894)\n    {\n        mode -= 32.0f;\n    }\n    float _3902 = mode;\n    bool _3904 = _3902 > 15.5f;\n    if (_3904)\n    {\n        mode -= 16.0f;\n    }\n    float _3912 = mode;\n    bool _3914 = _3912 > 7.5f;\n    if (_3914)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3904)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3904)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3972 = fa_fx_color();\n                float4 _3974 = _3972 * color;\n                float4 param_4 = _3974;\n                float param_5 = mode;\n                float _3981 = _3974.w;\n                frag_color = float4(lit_color(param_4, param_5), _3981);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3981;\n                    float param_7 = mode;\n                    float4 _3997 = frag_color;\n                    float3 _3999 = _3997.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3999.x;\n                    frag_color.y = _3999.y;\n                    frag_color.z = _3999.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3882)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4021 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4025 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4025 * _4021.xyz, color.w * _4021.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4057 = length(uv);\n                    float _4060 = fwidth(_4057);\n                    float _4061 = max(_4060, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4057) / _4061) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4057) / _4061) + 0.5f, 0.0f, 1.0f) * clamp(((_4057 - params.y) / _4061) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4101 = clamp(1.0f - _4057, 0.0f, 1.0f);\n                            cov = (_4101 * _4101) * (3.0f - (2.0f * _4101));\n                        }\n                    }\n                    float3 _4110;\n                    if (_3904)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4110 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4110 = color.xyz;\n                    }\n                    frag_color = float4(_4110, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4174 = fa_tex_fix(param_11, param_12);\n            e *= _4174;\n        }\n        float4 _4178 = frag_color;\n        float3 _4180 = _4178.xyz + e;\n        frag_color.x = _4180.x;\n        frag_color.y = _4180.y;\n        frag_color.z = _4180.z;\n    }\n    float param_13 = mode;\n    QuadInput _4190 = fa_quad_input(param_13);\n    float4 _4515 = frag_color;\n    fa_inst_load();\n    QuadInput _4514 = { fa_fx_p, _4190.color, _4190.world_pos, _4190.screen_uv, _4190.time, _4190.mode, _4190.custom, _4190.life };\n    QuadInput param_14 = _4514;\n    QuadSurface _4517 = { _4515 };\n    QuadSurface param_15 = _4517;\n    fragment(param_14, param_15);\n    _4515 = param_15.color;\n    frag_color = param_15.color;\n    if (_3882)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3894)\n    {\n        float4 _4215 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4220 = scene_rgb(param_17);\n        float3 _4224 = lerp(_4215.xyz, _4220, color2.w.xxx);\n        frag_color.x = _4224.x;\n        frag_color.y = _4224.y;\n        frag_color.z = _4224.z;\n    }\n    if (_3914)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4247 = _753_fog_col.w > 0.0f;\n    bool _4255;\n    if (!_4247)\n    {\n        _4255 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4255 = _4247;\n    }\n    if (_4255)\n    {\n        float3 _4269 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4275 = dot(_4269, _753_fog_c.xyz);\n        bool _4279 = _753_fog_c.w > 0.5f;\n        float _4280;\n        if (_4279)\n        {\n            _4280 = _4275;\n        }\n        else\n        {\n            _4280 = length(_4269);\n        }\n        float _4292 = _4280 - _753_fog_b.x;\n        if (_4292 > 0.0f)\n        {\n            float _4301 = _753_fog_col.w * _4292;\n            float tau = _4301 * _4301;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4317;\n                if (_4279)\n                {\n                    _4317 = world_xy.y - (_753_fog_c.y * _4275);\n                }\n                else\n                {\n                    _4317 = _753_fog_eye.y;\n                }\n                float _4338 = lerp(_4317, world_xy.y, clamp(_753_fog_b.x / _4280, 0.0f, 1.0f));\n                float _4342 = world_xy.y - _4338;\n                float _4347 = _4338 - _753_fog_b.z;\n                float _4352 = world_xy.y - _753_fog_b.z;\n                bool _4355 = _4347 <= 0.0f;\n                bool _4356 = !_4355;\n                bool _4362;\n                if (_4356)\n                {\n                    _4362 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4362 = _4355;\n                }\n                float _4363;\n                if (_4362)\n                {\n                    _4363 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4363 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4347, 80.0f));\n                }\n                bool _4390;\n                if (_4356)\n                {\n                    _4390 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4390 = _4355;\n                }\n                float _4391;\n                if (_4390)\n                {\n                    _4391 = _753_fog_b.y * _4347;\n                }\n                else\n                {\n                    _4391 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4347, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4416 = _4352 <= 0.0f;\n                bool _4423;\n                if (!_4416)\n                {\n                    _4423 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4423 = _4416;\n                }\n                float _4424;\n                if (_4423)\n                {\n                    _4424 = _753_fog_b.y * _4352;\n                }\n                else\n                {\n                    _4424 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4352, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4451;\n                if (abs(_4342) < 0.001000000047497451305389404296875f)\n                {\n                    _4451 = _4363;\n                }\n                else\n                {\n                    _4451 = (_4424 - _4391) / _4342;\n                }\n                tau += (_4292 * max(_4451, 0.0f));\n            }\n            float4 _4474 = frag_color;\n            float3 _4482 = lerp(_4474.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4482.x;\n            frag_color.y = _4482.y;\n            frag_color.z = _4482.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_weather : packoffset(c58);\n    float4 _131_fa_weather2 : packoffset(c59);\n    float4 _131_fa_target : packoffset(c60);\n    float4 _131_fx_emit : packoffset(c61);\n    float4 _131_fx_emit_uv : packoffset(c62);\n    float4 _131_fx_rim : packoffset(c63);\n    float4 _131_fx_rim_uv : packoffset(c64);\n    float4 _131_light_cookie[16] : packoffset(c65);\n    float4 _131_light_cookie_xf[16] : packoffset(c81);\n    float4 _131_fa_scene : packoffset(c97);\n    float4 _131_fa_world_uv[3] : packoffset(c98);\n    float4 _131_gi_xf : packoffset(c101);\n    float4 _131_gi_p : packoffset(c102);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131_fa_target.w, 0.0f)) * _131_fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, lerp(_149, 1.0f - _149, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5f;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0f;\n    }\n    QuadInput _325 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _204 };\n    return _325;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvoid frag_main()\n{\n    float4 _238 = tex.Sample(smp, uv);\n    float3 param = _238.xyz;\n    float param_1 = xform.y;\n    float3 _249 = fa_tex_fix(param, param_1);\n    frag_color = float4(_249, _238.w) * color;\n    float param_2 = 0.0f;\n    float4 _305 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _307 = { _305 };\n    QuadSurface param_4 = _307;\n    fragment(param_3, param_4);\n    _305 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
