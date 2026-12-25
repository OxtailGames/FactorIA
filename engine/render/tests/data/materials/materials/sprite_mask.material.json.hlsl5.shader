{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
  "slang": "hlsl5",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _177 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _182 = _177;\n        _182.x = _82.x;\n        _182.y = _82.y;\n        _182.z = _82.z;\n        _177 = _182;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _177;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_weather : packoffset(c58);\n    float4 _753_fa_weather2 : packoffset(c59);\n    float4 _753_fa_target : packoffset(c60);\n    float4 _753_fx_emit : packoffset(c61);\n    float4 _753_fx_emit_uv : packoffset(c62);\n    float4 _753_fx_rim : packoffset(c63);\n    float4 _753_fx_rim_uv : packoffset(c64);\n    float4 _753_light_cookie[16] : packoffset(c65);\n    float4 _753_light_cookie_xf[16] : packoffset(c81);\n    float4 _753_fa_scene : packoffset(c97);\n    float4 _753_fa_world_uv[3] : packoffset(c98);\n    float4 _753_gi_xf : packoffset(c101);\n    float4 _753_gi_p : packoffset(c102);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> mask : register(t4);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t6);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t7);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1112 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1122 = _1112 + dot(_1112, _1112.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1122.x + _1122.y) * _1122.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1207 = int(fa_fx_v + 0.5f);\n    int t = _1207;\n    int param = _1207;\n    float4 _1211 = fa_fx_texel(param);\n    float4 h0 = _1211;\n    fa_fx_glyph = _1211.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1238 = t;\n        int _1239 = _1238 + int(h0.x - 0.5f);\n        t = _1239;\n        int param_2 = _1239;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1247 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1252 = fa_fx_texel(param_4);\n    t += 3;\n    int _1259 = int(h0.x + 0.5f);\n    fa_fx_mask = _1259;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1252.xy;\n    float2 cell = gcell;\n    float2 _1274;\n    if (fa_fx_glyph)\n    {\n        _1274 = gframe.xy;\n    }\n    else\n    {\n        _1274 = _1247.xy;\n    }\n    float2 lo = _1274;\n    float2 _1285;\n    if (fa_fx_glyph)\n    {\n        _1285 = gframe.zw;\n    }\n    else\n    {\n        _1285 = _1247.zw;\n    }\n    float2 hi = _1285;\n    if (h0.y > 0.5f)\n    {\n        float2 _1301 = _1247.xy;\n        float2 _1304 = _1247.zw;\n        float2 _1308 = floor(((uv - _1301) / _1304) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1308;\n        float2 _1315 = _1301 + (_1308 * _1304);\n        lo = _1315;\n        hi = _1315 + _1252.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1259 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1259 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1259 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1259 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1259 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1259 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1259 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1259 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1463 = (_1259 & 256) != 0;\n    if (_1463)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1259 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1487 = (_1259 & 1024) != 0;\n    if (_1487)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1499 = (_1259 & 2048) != 0;\n    if (_1499)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1511 = (_1259 & 4096) != 0;\n    if (_1511)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1259 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1259 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1259 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1259 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1590 = (_1259 & 131072) != 0;\n    if (_1590)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1259 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1619 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1499)\n        {\n            float _1633 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1638 = (lo + hi) * 0.5f;\n            p = _1638 + ((p - _1638) * float2(1.0f / _1633, _1633));\n        }\n        if (_1590)\n        {\n            float _1658;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1658 = 1.0f - _1619.y;\n            }\n            else\n            {\n                _1658 = _1619.y;\n            }\n            float _1668 = clamp(_1658, 0.0f, 1.0f);\n            float2 _4577 = p;\n            _4577.x = _4577.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1668) * _1668) * fa_fx_upp.x);\n            p = _4577;\n        }\n        if (_1487)\n        {\n            float2 _1702 = (p - lo) / fa_fx_upp;\n            float _1707 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1711 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1702.y * _1707) + _1711), fa_fx_wave.y * sin((_1702.x * _1707) + _1711)) * fa_fx_upp);\n        }\n        if (_1463)\n        {\n            float _1756 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1756, fa_fx_glitch.w);\n            float2 param_34 = float2(_1756 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4586 = p;\n                _4586.x = _4586.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4586;\n            }\n        }\n        if (_1511)\n        {\n            float2 _1805 = (p - lo) / fa_fx_upp;\n            float2 _1811 = (hi - lo) / fa_fx_upp;\n            float2 _1830 = lo + ((floor((floor(_1805 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1833 = _1805.x;\n            bool _1834 = _1833 >= 0.0f;\n            bool _1840;\n            if (_1834)\n            {\n                _1840 = _1805.y >= 0.0f;\n            }\n            else\n            {\n                _1840 = _1834;\n            }\n            bool _1848;\n            if (_1840)\n            {\n                _1848 = _1833 <= _1811.x;\n            }\n            else\n            {\n                _1848 = _1840;\n            }\n            bool _1856;\n            if (_1848)\n            {\n                _1856 = _1805.y <= _1811.y;\n            }\n            else\n            {\n                _1856 = _1848;\n            }\n            float2 _1858;\n            if (_1856)\n            {\n                float2 _1864 = fa_fx_upp * 0.5f;\n                _1858 = clamp(_1830, lo + _1864, hi - _1864);\n            }\n            else\n            {\n                _1858 = _1830;\n            }\n            p = _1858;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1880 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1880.x);\n    }\n    float3 param = _1880.xyz;\n    float param_1 = xform.y;\n    float3 _1894 = fa_tex_fix(param, param_1);\n    return float4(_1894, _1880.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1906 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1912 = _1906.x;\n    bool _1914 = p.x >= (fa_fx_lo.x - _1912);\n    bool _1925;\n    if (_1914)\n    {\n        _1925 = p.y >= (fa_fx_lo.y - _1906.y);\n    }\n    else\n    {\n        _1925 = _1914;\n    }\n    bool _1936;\n    if (_1925)\n    {\n        _1936 = p.x <= (fa_fx_hi.x + _1912);\n    }\n    else\n    {\n        _1936 = _1925;\n    }\n    bool _1947;\n    if (_1936)\n    {\n        _1947 = p.y <= (fa_fx_hi.y + _1906.y);\n    }\n    else\n    {\n        _1947 = _1936;\n    }\n    return _1947;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1961;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1967 = fa_linear_to_srgb(param);\n            _1961 = _1967;\n        }\n        else\n        {\n            _1961 = c;\n        }\n        float3 res = c;\n        int _1980 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1980; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2004 = fa_fx_texel(param_2);\n            float3 param_3 = _2004.xyz;\n            float3 _2019 = scene_rgb(param_3);\n            res = lerp(res, _2019, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1961, fa_fx_texel(param_1).xyz))) * _2004.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4602 = t;\n        _4602.w = 0.0f;\n        t = _4602;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2089 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2093 = fa_fx_p - _2089;\n        float2 param_2 = _2093;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2099 = fa_fx_p + _2089;\n        float2 param_3 = _2099;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2093;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4604 = tr;\n            _4604.w = 0.0f;\n            tr = _4604;\n        }\n        float2 param_5 = _2099;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4606 = tb;\n            _4606.w = 0.0f;\n            tb = _4606;\n        }\n        float _2128 = max(t.w, max(tr.w, tb.w));\n        float3 _2149;\n        if (_2128 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2149 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2128.xxx;\n        }\n        else\n        {\n            _2149 = t.xyz;\n        }\n        t = float4(_2149, _2128);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2172 = fa_fx_recolor(param_6);\n        float4 _4617 = t;\n        _4617.x = _2172.x;\n        _4617.y = _2172.y;\n        _4617.z = _2172.z;\n        t = _4617;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2184;\n    if (fa_fx_v > 0.5f)\n    {\n        _2184 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2184 = tex_color(param);\n    }\n    return _2184;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3007 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _3014 = fx_gi_tex.SampleLevel(light_smp, _3007, 0.0f);\n    float _3017 = _3007.x;\n    bool _3018 = _3017 >= 0.0f;\n    bool _3024;\n    if (_3018)\n    {\n        _3024 = _3007.y >= 0.0f;\n    }\n    else\n    {\n        _3024 = _3018;\n    }\n    bool _3030;\n    if (_3024)\n    {\n        _3030 = _3017 <= 1.0f;\n    }\n    else\n    {\n        _3030 = _3024;\n    }\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3007.y <= 1.0f;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3043;\n    if (_3036)\n    {\n        _3043 = _3014.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3043 = _3036;\n    }\n    float3 _3044;\n    if (_3043)\n    {\n        _3044 = (_3014.xyz / _3014.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3044 = 0.0f.xxx;\n    }\n    return _3044;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2981 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2981.xy, 0.0f);\n    return cookie_value(param_3) * _2981.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3066 = _753_lit.y > 0.5f;\n    if (_3066)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3102 = fa_tex_fix(param, param_1);\n        float3 _3105 = (_3102 * 2.0f) - 1.0f.xxx;\n        float _3112 = cos(params.y);\n        float _3114 = sin(params.y);\n        n = normalize(float3((float2(_3112, _3114) * _3105.x) + ((float2(-_3114, _3112) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3105.y), max(_3105.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3147 = !_3066;\n    bool _3153;\n    if (_3147)\n    {\n        _3153 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3153 = _3147;\n    }\n    float3 _3156;\n    if (_3153)\n    {\n        _3156 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3156 = _753_ambient.xyz;\n    }\n    float3 total = _3156;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3181;\n    if (_3153)\n    {\n        _3181 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3181 = _3153;\n    }\n    if (_3181)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3307;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3218;\n        if (!_3153)\n        {\n            _3218 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3218 = _3153;\n        }\n        if (_3218)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3244 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3244) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3263 = float3(_3244, _753_light_pos[i].z);\n            l = _3263 / max(length(_3263), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3244;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3244;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3066)\n        {\n            _3307 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3307 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3307));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3566 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3570 = uv * _3566;\n    float _3576 = _3566.x;\n    float _3578 = _3566.y;\n    float _3580 = clamp(shape_rs.x, 0.0f, min(_3576, _3578));\n    float2 _3591 = (abs(_3570) - _3566) + _3580.xx;\n    float d = (length(max(_3591, 0.0f.xx)) + min(max(_3591.x, _3591.y), 0.0f)) - _3580;\n    float ax = params.y;\n    bool _3612 = params.y > 15.0f;\n    if (_3612)\n    {\n        ax -= 20.0f;\n    }\n    float _3623;\n    if (ax <= (-1.5f))\n    {\n        _3623 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3623 = 0.0f;\n    }\n    if (_3623 > 0.0f)\n    {\n        float _3637 = _3623 * 0.5f;\n        d = abs(d + _3637) - _3637;\n    }\n    float _3645 = fwidth(d);\n    float _3646 = max(_3645, 9.9999997473787516355514526367188e-05f);\n    float _3656 = clamp(0.5f - (d / max(shape_rs.y, _3646)), 0.0f, 1.0f);\n    float _3661;\n    if (shape_rs.y > _3646)\n    {\n        _3661 = (_3656 * _3656) * (3.0f - (2.0f * _3656));\n    }\n    else\n    {\n        _3661 = _3656;\n    }\n    float4 c = color;\n    bool _3681 = (_3623 <= 0.0f) && (ax > (-0.5f));\n    if (_3681)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3695 = cos(ax);\n            float _3697 = sin(ax);\n            g = ((dot(_3570, float2(_3695, _3697)) / max((abs(_3695) * _3576) + (abs(_3697) * _3578), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3612)\n        {\n            float4 _3740 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3740;\n            float3 param = _3740.xyz;\n            float param_1 = xform.y;\n            float3 _3747 = fa_tex_fix(param, param_1);\n            float4 _4682 = c;\n            _4682.x = _3747.x;\n            _4682.y = _3747.y;\n            _4682.z = _3747.z;\n            c = _4682;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3759 = scene_rgb(param_2);\n            float4 _3784 = lerp(float4(color.xyz * color.w, color.w), float4(_3759 * color2.w, color2.w), g.xxxx);\n            float _3786 = _3784.w;\n            float3 _3788;\n            if (_3786 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3788 = _3784.xyz / _3786.xxx;\n            }\n            else\n            {\n                _3788 = color.xyz;\n            }\n            c = float4(_3788, _3786);\n        }\n    }\n    float4 _4691 = c;\n    _4691.w = _4691.w * _3661;\n    c = _4691;\n    if (_3681 || (shape_rs.y > 0.0f))\n    {\n        float _3833 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_753_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3842 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3842 + (_3833 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3848 = fa_srgb_to_linear(param_4);\n            float4 _4694 = c;\n            _4694.x = _3848.x;\n            _4694.y = _3848.y;\n            _4694.z = _3848.z;\n            c = _4694;\n        }\n        else\n        {\n            float4 _3858 = c;\n            float3 _3861 = _3858.xyz + (_3833 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4701 = _3858;\n            _4701.x = _3861.x;\n            _4701.y = _3861.y;\n            _4701.z = _3861.z;\n            c = _4701;\n        }\n        float4 _4706 = c;\n        _4706.w = clamp(_4706.w + ((_3833 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4706.w)), 0.0f, 1.0f);\n        c = _4706;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3344 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3348 = tex.SampleGrad(smp, fa_fx_p - _3344, fa_fx_ddx, fa_fx_ddy);\n    float _3349 = _3348.w;\n    float4 _3361 = tex.SampleGrad(smp, fa_fx_p + _3344, fa_fx_ddx, fa_fx_ddy);\n    float _3362 = _3361.w;\n    float2 _3370 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3374 = tex.SampleGrad(smp, fa_fx_p - _3370, fa_fx_ddx, fa_fx_ddy);\n    float _3375 = _3374.w;\n    float4 _3387 = tex.SampleGrad(smp, fa_fx_p + _3370, fa_fx_ddx, fa_fx_ddy);\n    float _3388 = _3387.w;\n    float _3403 = _3349 - _3362;\n    float _3406 = _3388 - _3375;\n    float _3416 = cos(params.y);\n    float _3418 = sin(params.y);\n    float2 _3444 = ((float2(_3416, _3418) * _3403) + ((float2(-_3418, _3416) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3406)) / max(length(float2(_3403, _3406)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3490 = _753_light_pos[i].xy - world_xy;\n            float _3493 = length(_3490);\n            att = pow(clamp(1.0f - (_3493 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3490 / max(_3493, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3490;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3490;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3444, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3349, _3362), min(_3375, _3388))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _764 = (gl_FragCoord.xy - float2(_753_fa_target.w, 0.0f)) * _753_fa_target.xy;\n    float _768 = _764.y;\n    return float2(_764.x, lerp(_768, 1.0f - _768, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5f;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0f;\n    }\n    QuadInput _4540 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _817 };\n    return _4540;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _836 = mask.Sample(mask_smp, 0.0500000007450580596923828125f.xx);\n    s.color.x = _836.x;\n    s.color.y = _836.y;\n    s.color.z = _836.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _869 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _874;\n    if (fa_fx_glyph)\n    {\n        _874 = _869.x;\n    }\n    else\n    {\n        _874 = _869.w;\n    }\n    bool _887 = p.x >= lo.x;\n    bool _895;\n    if (_887)\n    {\n        _895 = p.y >= lo.y;\n    }\n    else\n    {\n        _895 = _887;\n    }\n    bool _903;\n    if (_895)\n    {\n        _903 = p.x <= hi.x;\n    }\n    else\n    {\n        _903 = _895;\n    }\n    bool _911;\n    if (_903)\n    {\n        _911 = p.y <= hi.y;\n    }\n    else\n    {\n        _911 = _903;\n    }\n    return _911 ? _874 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1136 = floor(p);\n    float2 _1139 = frac(p);\n    float2 _1148 = (_1139 * _1139) * (3.0f.xx - (_1139 * 2.0f));\n    float2 param = _1136;\n    float2 param_1 = _1136 + float2(1.0f, 0.0f);\n    float _1159 = _1148.x;\n    float2 param_2 = _1136 + float2(0.0f, 1.0f);\n    float2 param_3 = _1136 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1159), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1159), _1148.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _920 = float((i % 3) - 1);\n    float2 d = float2(_920, float((i / 3) - 1));\n    bool _928 = _920 != 0.0f;\n    bool _934;\n    if (_928)\n    {\n        _934 = d.y != 0.0f;\n    }\n    else\n    {\n        _934 = _928;\n    }\n    if (_934 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _964;\n    float _1016;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _964 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _964 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _964;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _964) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1014 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1016 = min(m, _1014);\n            }\n            else\n            {\n                _1016 = max(m, _1014);\n            }\n            m = _1016;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1037 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1053 = (radius * float(k)) / _1037;\n        float _1060 = 1.0f - (float(k - 1) / _1037);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1053) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1060 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1037 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2208 = fa_fx_p - fa_fx_lo;\n    float2 _2213 = _2208 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2217 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2218 = fa_fx_lo - _2217;\n    float2 _2223 = fa_fx_hi + _2217;\n    bool _2229 = fa_fx_p.x >= _2218.x;\n    bool _2237;\n    if (_2229)\n    {\n        _2237 = fa_fx_p.y >= _2218.y;\n    }\n    else\n    {\n        _2237 = _2229;\n    }\n    bool _2245;\n    if (_2237)\n    {\n        _2245 = fa_fx_p.x <= _2223.x;\n    }\n    else\n    {\n        _2245 = _2237;\n    }\n    bool _2253;\n    if (_2245)\n    {\n        _2253 = fa_fx_p.y <= _2223.y;\n    }\n    else\n    {\n        _2253 = _2245;\n    }\n    bool inside = _2253;\n    bool _2255 = !_2253;\n    bool _2261;\n    if (_2255)\n    {\n        _2261 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2261 = _2255;\n    }\n    if (_2261)\n    {\n        float2 _2268 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2268;\n        bool _2273 = fa_fx_in(param);\n        bool _2282;\n        if (!_2273)\n        {\n            float2 param_1 = fa_fx_p + _2268;\n            _2282 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2282 = _2273;\n        }\n        inside = _2282;\n    }\n    float _2285;\n    if (inside)\n    {\n        _2285 = c.w;\n    }\n    else\n    {\n        _2285 = 0.0f;\n    }\n    float alpha = _2285;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2218;\n    float2 param_4 = _2223;\n    float _2302 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2208) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2345 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2352 = smoothstep(_2345, _2345 + 0.0199999995529651641845703125f, n);\n        float _2356 = _2345 + fa_fx_dis_b.x;\n        alpha *= _2352;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2376 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2376, (((1.0f - smoothstep(_2356, _2356 + 0.0199999995529651641845703125f, n)) * _2352) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2415 = ((dot(_2213 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2426 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2432 = smoothstep(_2426, _2426 + 0.0199999995529651641845703125f, _2415);\n        float _2436 = _2426 + fa_fx_burn_c.x;\n        alpha *= _2432;\n        float3 _2475 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2479 = scene_rgb(param_7);\n        float3 _2482 = lerp(_2475, _2479, ((((1.0f - smoothstep(_2436, _2436 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2415)) * _2432) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2482;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2487 = scene_rgb(param_8);\n        rgb = lerp(_2482, _2487, (((1.0f - smoothstep(_2436, _2436 + 0.0199999995529651641845703125f, _2415)) * _2432) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2508 = cos(fa_fx_grad_b.w);\n            float _2511 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2213 - 0.5f.xx, float2(_2508, _2511)) / ((abs(_2508) + abs(_2511)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2539 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2539, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2574 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2590 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2590 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2574))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2574), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2218;\n            float2 param_14 = _2223;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2649 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2649, ((_2302 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2668 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2668, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2701 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2706 = 0.5f * _2701;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2724 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2724, ((1.0f - smoothstep(0.0f, _2706, abs(((dot(_2213 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2701, 1.0f + _2706, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2740 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2758 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2762 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2762;\n            float2 param_23 = _2218;\n            float2 param_24 = _2223;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2758; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2762 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2218;\n                float2 param_29 = _2223;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2814 = ((s / (2.0f + float(_2758))) * fa_fx_shad_a.w) * _2740;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2818 = scene_rgb(param_30);\n            acc = float4(_2818 * _2814, _2814);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2218;\n            float2 param_33 = _2223;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2854 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2740;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2858 = scene_rgb(param_37);\n            acc = float4(_2858 * _2854, _2854) + (acc * (1.0f - _2854));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2218;\n            float2 param_40 = _2223;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2903 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2302)) * fa_fx_outl_a.w) * _2740;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2907 = scene_rgb(param_45);\n            acc = float4(_2907 * _2903, _2903) + (acc * (1.0f - _2903));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2932 = acc;\n    float4 _2936 = float4(rgb * alpha, alpha) + (_2932 * (1.0f - alpha));\n    acc = _2936;\n    float3 _2940;\n    if (_2936.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2940 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2940 = rgb;\n    }\n    return float4(_2940, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3887 = fa_fx_v > 0.5f;\n    if (_3887)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3899 = params.x > 31.5f;\n    if (_3899)\n    {\n        mode -= 32.0f;\n    }\n    float _3907 = mode;\n    bool _3909 = _3907 > 15.5f;\n    if (_3909)\n    {\n        mode -= 16.0f;\n    }\n    float _3917 = mode;\n    bool _3919 = _3917 > 7.5f;\n    if (_3919)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3909)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3909)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3977 = fa_fx_color();\n                float4 _3979 = _3977 * color;\n                float4 param_4 = _3979;\n                float param_5 = mode;\n                float _3986 = _3979.w;\n                frag_color = float4(lit_color(param_4, param_5), _3986);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3986;\n                    float param_7 = mode;\n                    float4 _4002 = frag_color;\n                    float3 _4004 = _4002.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4004.x;\n                    frag_color.y = _4004.y;\n                    frag_color.z = _4004.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3887)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4026 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4030 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4030 * _4026.xyz, color.w * _4026.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4062 = length(uv);\n                    float _4065 = fwidth(_4062);\n                    float _4066 = max(_4065, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4062) / _4066) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4062) / _4066) + 0.5f, 0.0f, 1.0f) * clamp(((_4062 - params.y) / _4066) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4106 = clamp(1.0f - _4062, 0.0f, 1.0f);\n                            cov = (_4106 * _4106) * (3.0f - (2.0f * _4106));\n                        }\n                    }\n                    float3 _4115;\n                    if (_3909)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4115 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4115 = color.xyz;\n                    }\n                    frag_color = float4(_4115, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4179 = fa_tex_fix(param_11, param_12);\n            e *= _4179;\n        }\n        float4 _4183 = frag_color;\n        float3 _4185 = _4183.xyz + e;\n        frag_color.x = _4185.x;\n        frag_color.y = _4185.y;\n        frag_color.z = _4185.z;\n    }\n    float param_13 = mode;\n    QuadInput _4195 = fa_quad_input(param_13);\n    float4 _4520 = frag_color;\n    fa_inst_load();\n    QuadInput _4519 = { fa_fx_p, _4195.color, _4195.world_pos, _4195.screen_uv, _4195.time, _4195.mode, _4195.custom, _4195.life };\n    QuadInput param_14 = _4519;\n    QuadSurface _4522 = { _4520 };\n    QuadSurface param_15 = _4522;\n    fragment(param_14, param_15);\n    _4520 = param_15.color;\n    frag_color = param_15.color;\n    if (_3887)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3899)\n    {\n        float4 _4220 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4225 = scene_rgb(param_17);\n        float3 _4229 = lerp(_4220.xyz, _4225, color2.w.xxx);\n        frag_color.x = _4229.x;\n        frag_color.y = _4229.y;\n        frag_color.z = _4229.z;\n    }\n    if (_3919)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4252 = _753_fog_col.w > 0.0f;\n    bool _4260;\n    if (!_4252)\n    {\n        _4260 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4260 = _4252;\n    }\n    if (_4260)\n    {\n        float3 _4274 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4280 = dot(_4274, _753_fog_c.xyz);\n        bool _4284 = _753_fog_c.w > 0.5f;\n        float _4285;\n        if (_4284)\n        {\n            _4285 = _4280;\n        }\n        else\n        {\n            _4285 = length(_4274);\n        }\n        float _4297 = _4285 - _753_fog_b.x;\n        if (_4297 > 0.0f)\n        {\n            float _4306 = _753_fog_col.w * _4297;\n            float tau = _4306 * _4306;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4322;\n                if (_4284)\n                {\n                    _4322 = world_xy.y - (_753_fog_c.y * _4280);\n                }\n                else\n                {\n                    _4322 = _753_fog_eye.y;\n                }\n                float _4343 = lerp(_4322, world_xy.y, clamp(_753_fog_b.x / _4285, 0.0f, 1.0f));\n                float _4347 = world_xy.y - _4343;\n                float _4352 = _4343 - _753_fog_b.z;\n                float _4357 = world_xy.y - _753_fog_b.z;\n                bool _4360 = _4352 <= 0.0f;\n                bool _4361 = !_4360;\n                bool _4367;\n                if (_4361)\n                {\n                    _4367 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4367 = _4360;\n                }\n                float _4368;\n                if (_4367)\n                {\n                    _4368 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4368 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4352, 80.0f));\n                }\n                bool _4395;\n                if (_4361)\n                {\n                    _4395 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4395 = _4360;\n                }\n                float _4396;\n                if (_4395)\n                {\n                    _4396 = _753_fog_b.y * _4352;\n                }\n                else\n                {\n                    _4396 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4352, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4421 = _4357 <= 0.0f;\n                bool _4428;\n                if (!_4421)\n                {\n                    _4428 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4428 = _4421;\n                }\n                float _4429;\n                if (_4428)\n                {\n                    _4429 = _753_fog_b.y * _4357;\n                }\n                else\n                {\n                    _4429 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4357, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4456;\n                if (abs(_4347) < 0.001000000047497451305389404296875f)\n                {\n                    _4456 = _4368;\n                }\n                else\n                {\n                    _4456 = (_4429 - _4396) / _4347;\n                }\n                tau += (_4297 * max(_4456, 0.0f));\n            }\n            float4 _4479 = frag_color;\n            float3 _4487 = lerp(_4479.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4487.x;\n            frag_color.y = _4487.y;\n            frag_color.z = _4487.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_weather : packoffset(c58);\n    float4 _131_fa_weather2 : packoffset(c59);\n    float4 _131_fa_target : packoffset(c60);\n    float4 _131_fx_emit : packoffset(c61);\n    float4 _131_fx_emit_uv : packoffset(c62);\n    float4 _131_fx_rim : packoffset(c63);\n    float4 _131_fx_rim_uv : packoffset(c64);\n    float4 _131_light_cookie[16] : packoffset(c65);\n    float4 _131_light_cookie_xf[16] : packoffset(c81);\n    float4 _131_fa_scene : packoffset(c97);\n    float4 _131_fa_world_uv[3] : packoffset(c98);\n    float4 _131_gi_xf : packoffset(c101);\n    float4 _131_gi_p : packoffset(c102);\n};\n\nTexture2D<float4> mask : register(t1);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131_fa_target.w, 0.0f)) * _131_fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, lerp(_149, 1.0f - _149, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5f;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0f;\n    }\n    QuadInput _331 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _204 };\n    return _331;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _229 = mask.Sample(mask_smp, 0.0500000007450580596923828125f.xx);\n    s.color.x = _229.x;\n    s.color.y = _229.y;\n    s.color.z = _229.z;\n}\n\nvoid frag_main()\n{\n    float4 _244 = tex.Sample(smp, uv);\n    float3 param = _244.xyz;\n    float param_1 = xform.y;\n    float3 _255 = fa_tex_fix(param, param_1);\n    frag_color = float4(_255, _244.w) * color;\n    float param_2 = 0.0f;\n    float4 _311 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _313 = { _311 };\n    QuadSurface param_4 = _313;\n    fragment(param_3, param_4);\n    _311 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          }
        ],
        "samplers": [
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
