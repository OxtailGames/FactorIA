{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
  "slang": "hlsl5",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _761_lit : packoffset(c0);\n    float4 _761_ambient : packoffset(c1);\n    float4 _761_normal_uv : packoffset(c2);\n    float4 _761_flat_ambient : packoffset(c3);\n    float4 _761_light_map : packoffset(c4);\n    float4 _761_light_pos[16] : packoffset(c5);\n    float4 _761_light_color[16] : packoffset(c21);\n    float4 _761_light_shadow_v[16] : packoffset(c37);\n    float4 _761_fog_col : packoffset(c53);\n    float4 _761_fog_b : packoffset(c54);\n    float4 _761_fog_c : packoffset(c55);\n    float4 _761_fog_eye : packoffset(c56);\n    float4 _761_fa_time : packoffset(c57);\n    float4 _761_fa_weather : packoffset(c58);\n    float4 _761_fa_weather2 : packoffset(c59);\n    float4 _761_fa_target : packoffset(c60);\n    float4 _761_fx_emit : packoffset(c61);\n    float4 _761_fx_emit_uv : packoffset(c62);\n    float4 _761_fx_rim : packoffset(c63);\n    float4 _761_fx_rim_uv : packoffset(c64);\n    float4 _761_light_cookie[16] : packoffset(c65);\n    float4 _761_light_cookie_xf[16] : packoffset(c81);\n    float4 _761_fa_scene : packoffset(c97);\n    float4 _761_fa_world_uv[3] : packoffset(c98);\n    float4 _761_gi_xf : packoffset(c101);\n    float4 _761_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _839_tint : packoffset(c0);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1123 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1133 = _1123 + dot(_1123, _1123.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1133.x + _1133.y) * _1133.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1218 = int(fa_fx_v + 0.5f);\n    int t = _1218;\n    int param = _1218;\n    float4 _1222 = fa_fx_texel(param);\n    float4 h0 = _1222;\n    fa_fx_glyph = _1222.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1249 = t;\n        int _1250 = _1249 + int(h0.x - 0.5f);\n        t = _1250;\n        int param_2 = _1250;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1258 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1263 = fa_fx_texel(param_4);\n    t += 3;\n    int _1270 = int(h0.x + 0.5f);\n    fa_fx_mask = _1270;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1263.xy;\n    float2 cell = gcell;\n    float2 _1285;\n    if (fa_fx_glyph)\n    {\n        _1285 = gframe.xy;\n    }\n    else\n    {\n        _1285 = _1258.xy;\n    }\n    float2 lo = _1285;\n    float2 _1296;\n    if (fa_fx_glyph)\n    {\n        _1296 = gframe.zw;\n    }\n    else\n    {\n        _1296 = _1258.zw;\n    }\n    float2 hi = _1296;\n    if (h0.y > 0.5f)\n    {\n        float2 _1312 = _1258.xy;\n        float2 _1315 = _1258.zw;\n        float2 _1319 = floor(((uv - _1312) / _1315) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1319;\n        float2 _1326 = _1312 + (_1319 * _1315);\n        lo = _1326;\n        hi = _1326 + _1263.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1270 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1270 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1270 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1270 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1270 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1270 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1270 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1270 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1474 = (_1270 & 256) != 0;\n    if (_1474)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1270 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1498 = (_1270 & 1024) != 0;\n    if (_1498)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1510 = (_1270 & 2048) != 0;\n    if (_1510)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1522 = (_1270 & 4096) != 0;\n    if (_1522)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1270 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1270 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1270 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1270 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1601 = (_1270 & 131072) != 0;\n    if (_1601)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1270 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1630 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1510)\n        {\n            float _1644 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1649 = (lo + hi) * 0.5f;\n            p = _1649 + ((p - _1649) * float2(1.0f / _1644, _1644));\n        }\n        if (_1601)\n        {\n            float _1669;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1669 = 1.0f - _1630.y;\n            }\n            else\n            {\n                _1669 = _1630.y;\n            }\n            float _1679 = clamp(_1669, 0.0f, 1.0f);\n            float2 _4589 = p;\n            _4589.x = _4589.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1679) * _1679) * fa_fx_upp.x);\n            p = _4589;\n        }\n        if (_1498)\n        {\n            float2 _1713 = (p - lo) / fa_fx_upp;\n            float _1718 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1722 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1713.y * _1718) + _1722), fa_fx_wave.y * sin((_1713.x * _1718) + _1722)) * fa_fx_upp);\n        }\n        if (_1474)\n        {\n            float _1767 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1767, fa_fx_glitch.w);\n            float2 param_34 = float2(_1767 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4598 = p;\n                _4598.x = _4598.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4598;\n            }\n        }\n        if (_1522)\n        {\n            float2 _1816 = (p - lo) / fa_fx_upp;\n            float2 _1822 = (hi - lo) / fa_fx_upp;\n            float2 _1841 = lo + ((floor((floor(_1816 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1844 = _1816.x;\n            bool _1845 = _1844 >= 0.0f;\n            bool _1851;\n            if (_1845)\n            {\n                _1851 = _1816.y >= 0.0f;\n            }\n            else\n            {\n                _1851 = _1845;\n            }\n            bool _1859;\n            if (_1851)\n            {\n                _1859 = _1844 <= _1822.x;\n            }\n            else\n            {\n                _1859 = _1851;\n            }\n            bool _1867;\n            if (_1859)\n            {\n                _1867 = _1816.y <= _1822.y;\n            }\n            else\n            {\n                _1867 = _1859;\n            }\n            float2 _1869;\n            if (_1867)\n            {\n                float2 _1875 = fa_fx_upp * 0.5f;\n                _1869 = clamp(_1841, lo + _1875, hi - _1875);\n            }\n            else\n            {\n                _1869 = _1841;\n            }\n            p = _1869;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1891 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1891.x);\n    }\n    float3 param = _1891.xyz;\n    float param_1 = xform.y;\n    float3 _1905 = fa_tex_fix(param, param_1);\n    return float4(_1905, _1891.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1917 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1923 = _1917.x;\n    bool _1925 = p.x >= (fa_fx_lo.x - _1923);\n    bool _1936;\n    if (_1925)\n    {\n        _1936 = p.y >= (fa_fx_lo.y - _1917.y);\n    }\n    else\n    {\n        _1936 = _1925;\n    }\n    bool _1947;\n    if (_1936)\n    {\n        _1947 = p.x <= (fa_fx_hi.x + _1923);\n    }\n    else\n    {\n        _1947 = _1936;\n    }\n    bool _1958;\n    if (_1947)\n    {\n        _1958 = p.y <= (fa_fx_hi.y + _1917.y);\n    }\n    else\n    {\n        _1958 = _1947;\n    }\n    return _1958;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1972;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1978 = fa_linear_to_srgb(param);\n            _1972 = _1978;\n        }\n        else\n        {\n            _1972 = c;\n        }\n        float3 res = c;\n        int _1991 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1991; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2015 = fa_fx_texel(param_2);\n            float3 param_3 = _2015.xyz;\n            float3 _2030 = scene_rgb(param_3);\n            res = lerp(res, _2030, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1972, fa_fx_texel(param_1).xyz))) * _2015.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4614 = t;\n        _4614.w = 0.0f;\n        t = _4614;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2100 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2104 = fa_fx_p - _2100;\n        float2 param_2 = _2104;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2110 = fa_fx_p + _2100;\n        float2 param_3 = _2110;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2104;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4616 = tr;\n            _4616.w = 0.0f;\n            tr = _4616;\n        }\n        float2 param_5 = _2110;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4618 = tb;\n            _4618.w = 0.0f;\n            tb = _4618;\n        }\n        float _2139 = max(t.w, max(tr.w, tb.w));\n        float3 _2160;\n        if (_2139 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2160 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2139.xxx;\n        }\n        else\n        {\n            _2160 = t.xyz;\n        }\n        t = float4(_2160, _2139);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2183 = fa_fx_recolor(param_6);\n        float4 _4629 = t;\n        _4629.x = _2183.x;\n        _4629.y = _2183.y;\n        _4629.z = _2183.z;\n        t = _4629;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _712 = tex.Sample(smp, p);\n    float3 param = _712.xyz;\n    float param_1 = xform.y;\n    float3 _722 = fa_tex_fix(param, param_1);\n    return float4(_722, _712.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2195;\n    if (fa_fx_v > 0.5f)\n    {\n        _2195 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2195 = tex_color(param);\n    }\n    return _2195;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3019 = (world_xy * _761_gi_xf.xy) + _761_gi_xf.zw;\n    float4 _3026 = fx_gi_tex.SampleLevel(light_smp, _3019, 0.0f);\n    float _3029 = _3019.x;\n    bool _3030 = _3029 >= 0.0f;\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3019.y >= 0.0f;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3042;\n    if (_3036)\n    {\n        _3042 = _3029 <= 1.0f;\n    }\n    else\n    {\n        _3042 = _3036;\n    }\n    bool _3048;\n    if (_3042)\n    {\n        _3048 = _3019.y <= 1.0f;\n    }\n    else\n    {\n        _3048 = _3042;\n    }\n    bool _3055;\n    if (_3048)\n    {\n        _3055 = _3026.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3055 = _3048;\n    }\n    float3 _3056;\n    if (_3055)\n    {\n        _3056 = (_3026.xyz / _3026.w.xxx) * _761_gi_p.x;\n    }\n    else\n    {\n        _3056 = 0.0f.xxx;\n    }\n    return _3056;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _203 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_203.x * 255.0f) + 0.5f) * 256.0f) + floor((_203.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0f * floor(_305 * 0.0009765625f));\n    float _318 = _315 + 1.0f;\n    float i1 = _318;\n    if (_318 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0f;\n    if (_355 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _366 = atan2(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0f)\n        {\n            _369 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875f;\n        float _388 = min((size * 10.0f) / _355, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0f * floor(_414 * 0.0009765625f));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _460 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _355)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _484 = 1.0f - (0.800000011920928955078125f * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _240 = atan2(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0f)\n    {\n        _243 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875f;\n    float _260 = min(floor(_255), 1023.0f);\n    float _267 = _260 + 1.0f;\n    float i1 = _267;\n    if (_267 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5f, 0.0f, 1.0f), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _565 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5f;\n    float2 c = float2(_569, 0.5f - _565.y);\n    bool _577 = _569 >= 0.0f;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0f;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0f;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    float2 _597 = c;\n    float2 _602 = clamp(_597, 0.001953125f.xx, 0.998046875f.xx);\n    c = _602;\n    return float3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_761_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _761_light_cookie[i];\n    float4 param_1 = _761_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2993 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2993.xy, 0.0f);\n    return cookie_value(param_3) * _2993.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3078 = _761_lit.y > 0.5f;\n    if (_3078)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _761_normal_uv.xy) + _761_normal_uv.zw, fa_fx_ddx * _761_normal_uv.xy, fa_fx_ddy * _761_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3114 = fa_tex_fix(param, param_1);\n        float3 _3117 = (_3114 * 2.0f) - 1.0f.xxx;\n        float _3124 = cos(params.y);\n        float _3126 = sin(params.y);\n        n = normalize(float3((float2(_3124, _3126) * _3117.x) + ((float2(-_3126, _3124) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3117.y), max(_3117.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3159 = !_3078;\n    bool _3165;\n    if (_3159)\n    {\n        _3165 = _761_lit.z > 0.5f;\n    }\n    else\n    {\n        _3165 = _3159;\n    }\n    float3 _3168;\n    if (_3165)\n    {\n        _3168 = _761_flat_ambient.xyz;\n    }\n    else\n    {\n        _3168 = _761_ambient.xyz;\n    }\n    float3 total = _3168;\n    if (_761_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3193;\n    if (_3165)\n    {\n        _3193 = _761_lit.z < 1.5f;\n    }\n    else\n    {\n        _3193 = _3165;\n    }\n    if (_3193)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _761_light_map.xy, 0.0f).xyz * _761_light_map.z);\n    }\n    float3 l;\n    float _3319;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3230;\n        if (!_3165)\n        {\n            _3230 = float(i) >= _761_lit.x;\n        }\n        else\n        {\n            _3230 = _3165;\n        }\n        if (_3230)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_761_light_pos[i].w < 0.0f)\n        {\n            l = _761_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3256 = _761_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3256) / max(_761_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _761_light_color[i].w);\n            float3 _3275 = float3(_3256, _761_light_pos[i].z);\n            l = _3275 / max(length(_3275), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_761_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _761_light_shadow_v[i].x;\n                float param_3 = _761_light_shadow_v[i].y;\n                float2 param_4 = -_3256;\n                float param_5 = _761_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3256;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3078)\n        {\n            _3319 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3319 = 1.0f;\n        }\n        total += (_761_light_color[i].xyz * (att * _3319));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3578 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3582 = uv * _3578;\n    float _3588 = _3578.x;\n    float _3590 = _3578.y;\n    float _3592 = clamp(shape_rs.x, 0.0f, min(_3588, _3590));\n    float2 _3603 = (abs(_3582) - _3578) + _3592.xx;\n    float d = (length(max(_3603, 0.0f.xx)) + min(max(_3603.x, _3603.y), 0.0f)) - _3592;\n    float ax = params.y;\n    bool _3624 = params.y > 15.0f;\n    if (_3624)\n    {\n        ax -= 20.0f;\n    }\n    float _3635;\n    if (ax <= (-1.5f))\n    {\n        _3635 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3635 = 0.0f;\n    }\n    if (_3635 > 0.0f)\n    {\n        float _3649 = _3635 * 0.5f;\n        d = abs(d + _3649) - _3649;\n    }\n    float _3657 = fwidth(d);\n    float _3658 = max(_3657, 9.9999997473787516355514526367188e-05f);\n    float _3668 = clamp(0.5f - (d / max(shape_rs.y, _3658)), 0.0f, 1.0f);\n    float _3673;\n    if (shape_rs.y > _3658)\n    {\n        _3673 = (_3668 * _3668) * (3.0f - (2.0f * _3668));\n    }\n    else\n    {\n        _3673 = _3668;\n    }\n    float4 c = color;\n    bool _3693 = (_3635 <= 0.0f) && (ax > (-0.5f));\n    if (_3693)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3707 = cos(ax);\n            float _3709 = sin(ax);\n            g = ((dot(_3582, float2(_3707, _3709)) / max((abs(_3707) * _3588) + (abs(_3709) * _3590), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3624)\n        {\n            float4 _3752 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3752;\n            float3 param = _3752.xyz;\n            float param_1 = xform.y;\n            float3 _3759 = fa_tex_fix(param, param_1);\n            float4 _4694 = c;\n            _4694.x = _3759.x;\n            _4694.y = _3759.y;\n            _4694.z = _3759.z;\n            c = _4694;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3771 = scene_rgb(param_2);\n            float4 _3796 = lerp(float4(color.xyz * color.w, color.w), float4(_3771 * color2.w, color2.w), g.xxxx);\n            float _3798 = _3796.w;\n            float3 _3800;\n            if (_3798 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3800 = _3796.xyz / _3798.xxx;\n            }\n            else\n            {\n                _3800 = color.xyz;\n            }\n            c = float4(_3800, _3798);\n        }\n    }\n    float4 _4703 = c;\n    _4703.w = _4703.w * _3673;\n    c = _4703;\n    if (_3693 || (shape_rs.y > 0.0f))\n    {\n        float _3845 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_761_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3854 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3854 + (_3845 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3860 = fa_srgb_to_linear(param_4);\n            float4 _4706 = c;\n            _4706.x = _3860.x;\n            _4706.y = _3860.y;\n            _4706.z = _3860.z;\n            c = _4706;\n        }\n        else\n        {\n            float4 _3870 = c;\n            float3 _3873 = _3870.xyz + (_3845 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4713 = _3870;\n            _4713.x = _3873.x;\n            _4713.y = _3873.y;\n            _4713.z = _3873.z;\n            c = _4713;\n        }\n        float4 _4718 = c;\n        _4718.w = clamp(_4718.w + ((_3845 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4718.w)), 0.0f, 1.0f);\n        c = _4718;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3356 = float2(_761_fx_rim_uv.x, 0.0f);\n    float4 _3360 = tex.SampleGrad(smp, fa_fx_p - _3356, fa_fx_ddx, fa_fx_ddy);\n    float _3361 = _3360.w;\n    float4 _3373 = tex.SampleGrad(smp, fa_fx_p + _3356, fa_fx_ddx, fa_fx_ddy);\n    float _3374 = _3373.w;\n    float2 _3382 = float2(0.0f, _761_fx_rim_uv.y);\n    float4 _3386 = tex.SampleGrad(smp, fa_fx_p - _3382, fa_fx_ddx, fa_fx_ddy);\n    float _3387 = _3386.w;\n    float4 _3399 = tex.SampleGrad(smp, fa_fx_p + _3382, fa_fx_ddx, fa_fx_ddy);\n    float _3400 = _3399.w;\n    float _3415 = _3361 - _3374;\n    float _3418 = _3400 - _3387;\n    float _3428 = cos(params.y);\n    float _3430 = sin(params.y);\n    float2 _3456 = ((float2(_3428, _3430) * _3415) + ((float2(-_3430, _3428) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3418)) / max(length(float2(_3415, _3418)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _761_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_761_light_pos[i].w < 0.0f)\n        {\n            to_l = _761_light_pos[i].xy / max(length(_761_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3502 = _761_light_pos[i].xy - world_xy;\n            float _3505 = length(_3502);\n            att = pow(clamp(1.0f - (_3505 / max(_761_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _761_light_color[i].w);\n            to_l = _3502 / max(_3505, 9.9999997473787516355514526367188e-05f).xx;\n            if (_761_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _761_light_shadow_v[i].x;\n                float param_1 = _761_light_shadow_v[i].y;\n                float2 param_2 = -_3502;\n                float param_3 = _761_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3502;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_761_light_color[i].xyz * (att * max(dot(_3456, to_l), 0.0f)));\n    }\n    return (sum * _761_fx_rim.xyz) * (a0 * (1.0f - min(min(_3361, _3374), min(_3387, _3400))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _772 = (gl_FragCoord.xy - float2(_761_fa_target.w, 0.0f)) * _761_fa_target.xy;\n    float _776 = _772.y;\n    return float2(_772.x, lerp(_776, 1.0f - _776, _761_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _813 = base_mode < 0.5f;\n    bool _824;\n    if (!_813)\n    {\n        _824 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _824 = _813;\n    }\n    float _825;\n    if (_824)\n    {\n        _825 = shape_half.x;\n    }\n    else\n    {\n        _825 = 0.0f;\n    }\n    QuadInput _4552 = { uv, color, world_xy, fa_screen_uv(), _761_fa_time.x, base_mode, 0.0f.xxxx, _825 };\n    return _4552;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _744 = scene_rgb(param);\n    return _744;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = _839_tint.xyz;\n    float4 _846 = s.color;\n    float3 _848 = _846.xyz * fa_scene_rgb(param);\n    s.color.x = _848.x;\n    s.color.y = _848.y;\n    s.color.z = _848.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _880 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _885;\n    if (fa_fx_glyph)\n    {\n        _885 = _880.x;\n    }\n    else\n    {\n        _885 = _880.w;\n    }\n    bool _898 = p.x >= lo.x;\n    bool _906;\n    if (_898)\n    {\n        _906 = p.y >= lo.y;\n    }\n    else\n    {\n        _906 = _898;\n    }\n    bool _914;\n    if (_906)\n    {\n        _914 = p.x <= hi.x;\n    }\n    else\n    {\n        _914 = _906;\n    }\n    bool _922;\n    if (_914)\n    {\n        _922 = p.y <= hi.y;\n    }\n    else\n    {\n        _922 = _914;\n    }\n    return _922 ? _885 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1147 = floor(p);\n    float2 _1150 = frac(p);\n    float2 _1159 = (_1150 * _1150) * (3.0f.xx - (_1150 * 2.0f));\n    float2 param = _1147;\n    float2 param_1 = _1147 + float2(1.0f, 0.0f);\n    float _1170 = _1159.x;\n    float2 param_2 = _1147 + float2(0.0f, 1.0f);\n    float2 param_3 = _1147 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1170), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1170), _1159.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _931 = float((i % 3) - 1);\n    float2 d = float2(_931, float((i / 3) - 1));\n    bool _939 = _931 != 0.0f;\n    bool _945;\n    if (_939)\n    {\n        _945 = d.y != 0.0f;\n    }\n    else\n    {\n        _945 = _939;\n    }\n    if (_945 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _975;\n    float _1027;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _975 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _975 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _975;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _975) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1025 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1027 = min(m, _1025);\n            }\n            else\n            {\n                _1027 = max(m, _1025);\n            }\n            m = _1027;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1048 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1064 = (radius * float(k)) / _1048;\n        float _1071 = 1.0f - (float(k - 1) / _1048);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1064) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1071 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1048 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2219 = fa_fx_p - fa_fx_lo;\n    float2 _2224 = _2219 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2228 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2229 = fa_fx_lo - _2228;\n    float2 _2234 = fa_fx_hi + _2228;\n    bool _2240 = fa_fx_p.x >= _2229.x;\n    bool _2248;\n    if (_2240)\n    {\n        _2248 = fa_fx_p.y >= _2229.y;\n    }\n    else\n    {\n        _2248 = _2240;\n    }\n    bool _2256;\n    if (_2248)\n    {\n        _2256 = fa_fx_p.x <= _2234.x;\n    }\n    else\n    {\n        _2256 = _2248;\n    }\n    bool _2264;\n    if (_2256)\n    {\n        _2264 = fa_fx_p.y <= _2234.y;\n    }\n    else\n    {\n        _2264 = _2256;\n    }\n    bool inside = _2264;\n    bool _2266 = !_2264;\n    bool _2272;\n    if (_2266)\n    {\n        _2272 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2272 = _2266;\n    }\n    if (_2272)\n    {\n        float2 _2279 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2279;\n        bool _2284 = fa_fx_in(param);\n        bool _2293;\n        if (!_2284)\n        {\n            float2 param_1 = fa_fx_p + _2279;\n            _2293 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2293 = _2284;\n        }\n        inside = _2293;\n    }\n    float _2296;\n    if (inside)\n    {\n        _2296 = c.w;\n    }\n    else\n    {\n        _2296 = 0.0f;\n    }\n    float alpha = _2296;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2229;\n    float2 param_4 = _2234;\n    float _2313 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2219) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2356 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2363 = smoothstep(_2356, _2356 + 0.0199999995529651641845703125f, n);\n        float _2367 = _2356 + fa_fx_dis_b.x;\n        alpha *= _2363;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2387 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2387, (((1.0f - smoothstep(_2367, _2367 + 0.0199999995529651641845703125f, n)) * _2363) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2426 = ((dot(_2224 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2437 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2443 = smoothstep(_2437, _2437 + 0.0199999995529651641845703125f, _2426);\n        float _2447 = _2437 + fa_fx_burn_c.x;\n        alpha *= _2443;\n        float3 _2487 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2491 = scene_rgb(param_7);\n        float3 _2494 = lerp(_2487, _2491, ((((1.0f - smoothstep(_2447, _2447 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2426)) * _2443) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2494;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2499 = scene_rgb(param_8);\n        rgb = lerp(_2494, _2499, (((1.0f - smoothstep(_2447, _2447 + 0.0199999995529651641845703125f, _2426)) * _2443) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2520 = cos(fa_fx_grad_b.w);\n            float _2523 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2224 - 0.5f.xx, float2(_2520, _2523)) / ((abs(_2520) + abs(_2523)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2551 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2551, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2586 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2602 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2602 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2586))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2586), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2229;\n            float2 param_14 = _2234;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2661 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2661, ((_2313 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2680 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2680, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2713 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2718 = 0.5f * _2713;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2736 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2736, ((1.0f - smoothstep(0.0f, _2718, abs(((dot(_2224 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2713, 1.0f + _2718, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2752 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2770 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2774 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2774;\n            float2 param_23 = _2229;\n            float2 param_24 = _2234;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2770; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2774 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2229;\n                float2 param_29 = _2234;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2826 = ((s / (2.0f + float(_2770))) * fa_fx_shad_a.w) * _2752;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2830 = scene_rgb(param_30);\n            acc = float4(_2830 * _2826, _2826);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2229;\n            float2 param_33 = _2234;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2866 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2752;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2870 = scene_rgb(param_37);\n            acc = float4(_2870 * _2866, _2866) + (acc * (1.0f - _2866));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2229;\n            float2 param_40 = _2234;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2915 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2313)) * fa_fx_outl_a.w) * _2752;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2919 = scene_rgb(param_45);\n            acc = float4(_2919 * _2915, _2915) + (acc * (1.0f - _2915));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2944 = acc;\n    float4 _2948 = float4(rgb * alpha, alpha) + (_2944 * (1.0f - alpha));\n    acc = _2948;\n    float3 _2952;\n    if (_2948.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2952 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2952 = rgb;\n    }\n    return float4(_2952, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3899 = fa_fx_v > 0.5f;\n    if (_3899)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3911 = params.x > 31.5f;\n    if (_3911)\n    {\n        mode -= 32.0f;\n    }\n    float _3919 = mode;\n    bool _3921 = _3919 > 15.5f;\n    if (_3921)\n    {\n        mode -= 16.0f;\n    }\n    float _3929 = mode;\n    bool _3931 = _3929 > 7.5f;\n    if (_3931)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3921)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3921)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3989 = fa_fx_color();\n                float4 _3991 = _3989 * color;\n                float4 param_4 = _3991;\n                float param_5 = mode;\n                float _3998 = _3991.w;\n                frag_color = float4(lit_color(param_4, param_5), _3998);\n                if (_761_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3998;\n                    float param_7 = mode;\n                    float4 _4014 = frag_color;\n                    float3 _4016 = _4014.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4016.x;\n                    frag_color.y = _4016.y;\n                    frag_color.z = _4016.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3899)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4038 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4042 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4042 * _4038.xyz, color.w * _4038.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4074 = length(uv);\n                    float _4077 = fwidth(_4074);\n                    float _4078 = max(_4077, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4074) / _4078) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4074) / _4078) + 0.5f, 0.0f, 1.0f) * clamp(((_4074 - params.y) / _4078) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4118 = clamp(1.0f - _4074, 0.0f, 1.0f);\n                            cov = (_4118 * _4118) * (3.0f - (2.0f * _4118));\n                        }\n                    }\n                    float3 _4127;\n                    if (_3921)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4127 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4127 = color.xyz;\n                    }\n                    frag_color = float4(_4127, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_761_fx_emit.w > 0.5f)\n    {\n        float3 e = _761_fx_emit.xyz;\n        if (_761_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _761_fx_emit_uv.xy) + _761_fx_emit_uv.zw, fa_fx_ddx * _761_fx_emit_uv.xy, fa_fx_ddy * _761_fx_emit_uv.xy).xyz;\n            float param_12 = _761_fx_emit.w - 2.0f;\n            float3 _4191 = fa_tex_fix(param_11, param_12);\n            e *= _4191;\n        }\n        float4 _4195 = frag_color;\n        float3 _4197 = _4195.xyz + e;\n        frag_color.x = _4197.x;\n        frag_color.y = _4197.y;\n        frag_color.z = _4197.z;\n    }\n    float param_13 = mode;\n    QuadInput _4207 = fa_quad_input(param_13);\n    float4 _4532 = frag_color;\n    fa_inst_load();\n    QuadInput _4531 = { fa_fx_p, _4207.color, _4207.world_pos, _4207.screen_uv, _4207.time, _4207.mode, _4207.custom, _4207.life };\n    QuadInput param_14 = _4531;\n    QuadSurface _4534 = { _4532 };\n    QuadSurface param_15 = _4534;\n    fragment(param_14, param_15);\n    _4532 = param_15.color;\n    frag_color = param_15.color;\n    if (_3899)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3911)\n    {\n        float4 _4232 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4237 = scene_rgb(param_17);\n        float3 _4241 = lerp(_4232.xyz, _4237, color2.w.xxx);\n        frag_color.x = _4241.x;\n        frag_color.y = _4241.y;\n        frag_color.z = _4241.z;\n    }\n    if (_3931)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4264 = _761_fog_col.w > 0.0f;\n    bool _4272;\n    if (!_4264)\n    {\n        _4272 = _761_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4272 = _4264;\n    }\n    if (_4272)\n    {\n        float3 _4286 = float3(world_xy, world_z) - _761_fog_eye.xyz;\n        float _4292 = dot(_4286, _761_fog_c.xyz);\n        bool _4296 = _761_fog_c.w > 0.5f;\n        float _4297;\n        if (_4296)\n        {\n            _4297 = _4292;\n        }\n        else\n        {\n            _4297 = length(_4286);\n        }\n        float _4309 = _4297 - _761_fog_b.x;\n        if (_4309 > 0.0f)\n        {\n            float _4318 = _761_fog_col.w * _4309;\n            float tau = _4318 * _4318;\n            if (_761_fog_b.y > 0.0f)\n            {\n                float _4334;\n                if (_4296)\n                {\n                    _4334 = world_xy.y - (_761_fog_c.y * _4292);\n                }\n                else\n                {\n                    _4334 = _761_fog_eye.y;\n                }\n                float _4355 = lerp(_4334, world_xy.y, clamp(_761_fog_b.x / _4297, 0.0f, 1.0f));\n                float _4359 = world_xy.y - _4355;\n                float _4364 = _4355 - _761_fog_b.z;\n                float _4369 = world_xy.y - _761_fog_b.z;\n                bool _4372 = _4364 <= 0.0f;\n                bool _4373 = !_4372;\n                bool _4379;\n                if (_4373)\n                {\n                    _4379 = _761_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4379 = _4372;\n                }\n                float _4380;\n                if (_4379)\n                {\n                    _4380 = _761_fog_b.y;\n                }\n                else\n                {\n                    _4380 = _761_fog_b.y * exp(-min(_761_fog_b.w * _4364, 80.0f));\n                }\n                bool _4407;\n                if (_4373)\n                {\n                    _4407 = _761_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4407 = _4372;\n                }\n                float _4408;\n                if (_4407)\n                {\n                    _4408 = _761_fog_b.y * _4364;\n                }\n                else\n                {\n                    _4408 = (_761_fog_b.y * (1.0f - exp(-min(_761_fog_b.w * _4364, 80.0f)))) / _761_fog_b.w;\n                }\n                bool _4433 = _4369 <= 0.0f;\n                bool _4440;\n                if (!_4433)\n                {\n                    _4440 = _761_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4440 = _4433;\n                }\n                float _4441;\n                if (_4440)\n                {\n                    _4441 = _761_fog_b.y * _4369;\n                }\n                else\n                {\n                    _4441 = (_761_fog_b.y * (1.0f - exp(-min(_761_fog_b.w * _4369, 80.0f)))) / _761_fog_b.w;\n                }\n                float _4468;\n                if (abs(_4359) < 0.001000000047497451305389404296875f)\n                {\n                    _4468 = _4380;\n                }\n                else\n                {\n                    _4468 = (_4441 - _4408) / _4359;\n                }\n                tau += (_4309 * max(_4468, 0.0f));\n            }\n            float4 _4491 = frag_color;\n            float3 _4499 = lerp(_4491.xyz, _761_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4499.x;\n            frag_color.y = _4499.y;\n            frag_color.z = _4499.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_761",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_839",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _157_lit : packoffset(c0);\n    float4 _157_ambient : packoffset(c1);\n    float4 _157_normal_uv : packoffset(c2);\n    float4 _157_flat_ambient : packoffset(c3);\n    float4 _157_light_map : packoffset(c4);\n    float4 _157_light_pos[16] : packoffset(c5);\n    float4 _157_light_color[16] : packoffset(c21);\n    float4 _157_light_shadow_v[16] : packoffset(c37);\n    float4 _157_fog_col : packoffset(c53);\n    float4 _157_fog_b : packoffset(c54);\n    float4 _157_fog_c : packoffset(c55);\n    float4 _157_fog_eye : packoffset(c56);\n    float4 _157_fa_time : packoffset(c57);\n    float4 _157_fa_weather : packoffset(c58);\n    float4 _157_fa_weather2 : packoffset(c59);\n    float4 _157_fa_target : packoffset(c60);\n    float4 _157_fx_emit : packoffset(c61);\n    float4 _157_fx_emit_uv : packoffset(c62);\n    float4 _157_fx_rim : packoffset(c63);\n    float4 _157_fx_rim_uv : packoffset(c64);\n    float4 _157_light_cookie[16] : packoffset(c65);\n    float4 _157_light_cookie_xf[16] : packoffset(c81);\n    float4 _157_fa_scene : packoffset(c97);\n    float4 _157_fa_world_uv[3] : packoffset(c98);\n    float4 _157_gi_xf : packoffset(c101);\n    float4 _157_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _243_tint : packoffset(c0);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _169 = (gl_FragCoord.xy - float2(_157_fa_target.w, 0.0f)) * _157_fa_target.xy;\n    float _174 = _169.y;\n    return float2(_169.x, lerp(_174, 1.0f - _174, _157_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _217 = base_mode < 0.5f;\n    bool _228;\n    if (!_217)\n    {\n        _228 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _228 = _217;\n    }\n    float _229;\n    if (_228)\n    {\n        _229 = shape_half.x;\n    }\n    else\n    {\n        _229 = 0.0f;\n    }\n    QuadInput _356 = { uv, color, world_xy, fa_screen_uv(), _157_fa_time.x, base_mode, 0.0f.xxxx, _229 };\n    return _356;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = _243_tint.xyz;\n    float4 _250 = s.color;\n    float3 _252 = _250.xyz * fa_scene_rgb(param);\n    s.color.x = _252.x;\n    s.color.y = _252.y;\n    s.color.z = _252.z;\n}\n\nvoid frag_main()\n{\n    float4 _271 = tex.Sample(smp, uv);\n    float3 param = _271.xyz;\n    float param_1 = xform.y;\n    float3 _280 = fa_tex_fix(param, param_1);\n    frag_color = float4(_280, _271.w) * color;\n    float param_2 = 0.0f;\n    float4 _336 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _338 = { _336 };\n    QuadSurface param_4 = _338;\n    fragment(param_3, param_4);\n    _336 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_243",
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
