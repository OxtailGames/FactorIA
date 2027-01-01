{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "hlsl5",
  "params": [
    "reflection",
    "refraction",
    "size",
    "strength",
    "tint",
    "waveAmplitude",
    "waveLength",
    "waveSpeed"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "cbuffer vs_params : register(b0)\n{\n    row_major float4x4 _68_view_proj : packoffset(c0);\n    float4 _68_cspace : packoffset(c4);\n    float4 _68_fa_time : packoffset(c5);\n    float4 _68_fa_weather : packoffset(c6);\n    float4 _68_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vert_main()\n{\n    float4 _174 = color0;\n    if (_68_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _82 = fa_srgb_to_linear(param);\n        float4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mul(float4(position, 1.0f), _68_view_proj);\n    uv = texcoord0;\n    color = _174;\n    xform = _68_cspace.xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0f);\n    bool _150 = _147 < 0.5f;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5f) && (_147 < 6.5f);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0f;\n    }\n    fa_fx_v = _162;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _1043_lit : packoffset(c0);\n    float4 _1043_ambient : packoffset(c1);\n    float4 _1043_normal_uv : packoffset(c2);\n    float4 _1043_flat_ambient : packoffset(c3);\n    float4 _1043_light_map : packoffset(c4);\n    float4 _1043_light_pos[16] : packoffset(c5);\n    float4 _1043_light_color[16] : packoffset(c21);\n    float4 _1043_light_shadow_v[16] : packoffset(c37);\n    float4 _1043_fog_col : packoffset(c53);\n    float4 _1043_fog_b : packoffset(c54);\n    float4 _1043_fog_c : packoffset(c55);\n    float4 _1043_fog_eye : packoffset(c56);\n    float4 _1043_fa_time : packoffset(c57);\n    float4 _1043_fa_weather : packoffset(c58);\n    float4 _1043_fa_weather2 : packoffset(c59);\n    float4 _1043_fa_target : packoffset(c60);\n    float4 _1043_fx_emit : packoffset(c61);\n    float4 _1043_fx_emit_uv : packoffset(c62);\n    float4 _1043_fx_rim : packoffset(c63);\n    float4 _1043_fx_rim_uv : packoffset(c64);\n    float4 _1043_light_cookie[16] : packoffset(c65);\n    float4 _1043_light_cookie_xf[16] : packoffset(c81);\n    float4 _1043_fa_scene : packoffset(c97);\n    float4 _1043_fa_world_uv[3] : packoffset(c98);\n    float4 _1043_gi_xf : packoffset(c101);\n    float4 _1043_gi_p : packoffset(c102);\n    float4 _1043_fa_fg0 : packoffset(c103);\n    float4 _1043_fa_fg1 : packoffset(c104);\n    float4 _1043_fa_fg_rect : packoffset(c105);\n    float4 _1043_fa_fg_eye : packoffset(c106);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _1163_reflection : packoffset(c0);\n    float _1163_fa_pad0 : packoffset(c0.y);\n    float _1163_fa_pad1 : packoffset(c0.z);\n    float _1163_fa_pad2 : packoffset(c0.w);\n    float _1163_refraction : packoffset(c1);\n    float _1163_fa_pad3 : packoffset(c1.y);\n    float _1163_fa_pad4 : packoffset(c1.z);\n    float _1163_fa_pad5 : packoffset(c1.w);\n    float2 _1163_size : packoffset(c2);\n    float _1163_fa_pad6 : packoffset(c2.z);\n    float _1163_fa_pad7 : packoffset(c2.w);\n    float _1163_strength : packoffset(c3);\n    float _1163_fa_pad8 : packoffset(c3.y);\n    float _1163_fa_pad9 : packoffset(c3.z);\n    float _1163_fa_pad10 : packoffset(c3.w);\n    float4 _1163_tint : packoffset(c4);\n    float _1163_waveAmplitude : packoffset(c5);\n    float _1163_fa_pad11 : packoffset(c5.y);\n    float _1163_fa_pad12 : packoffset(c5.z);\n    float _1163_fa_pad13 : packoffset(c5.w);\n    float _1163_waveLength : packoffset(c6);\n    float _1163_fa_pad14 : packoffset(c6.y);\n    float _1163_fa_pad15 : packoffset(c6.z);\n    float _1163_fa_pad16 : packoffset(c6.w);\n    float _1163_waveSpeed : packoffset(c7);\n    float _1163_fa_pad17 : packoffset(c7.y);\n    float _1163_fa_pad18 : packoffset(c7.z);\n    float _1163_fa_pad19 : packoffset(c7.w);\n};\n\nTexture2D<float4> fa_fg_tex : register(t8);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> shadow_tex : register(t3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_scene_tex : register(t7);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fa_fx_tex : register(t9);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1488 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1498 = _1488 + dot(_1488, _1488.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1498.x + _1498.y) * _1498.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1582 = int(fa_fx_v + 0.5f);\n    int t = _1582;\n    int param = _1582;\n    float4 _1586 = fa_fx_texel(param);\n    float4 h0 = _1586;\n    fa_fx_glyph = _1586.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1612 = t;\n        int _1613 = _1612 + int(h0.x - 0.5f);\n        t = _1613;\n        int param_2 = _1613;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1621 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1626 = fa_fx_texel(param_4);\n    t += 3;\n    int _1633 = int(h0.x + 0.5f);\n    fa_fx_mask = _1633;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1626.xy;\n    float2 cell = gcell;\n    float2 _1648;\n    if (fa_fx_glyph)\n    {\n        _1648 = gframe.xy;\n    }\n    else\n    {\n        _1648 = _1621.xy;\n    }\n    float2 lo = _1648;\n    float2 _1659;\n    if (fa_fx_glyph)\n    {\n        _1659 = gframe.zw;\n    }\n    else\n    {\n        _1659 = _1621.zw;\n    }\n    float2 hi = _1659;\n    if (h0.y > 0.5f)\n    {\n        float2 _1675 = _1621.xy;\n        float2 _1678 = _1621.zw;\n        float2 _1682 = floor(((uv - _1675) / _1678) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1682;\n        float2 _1689 = _1675 + (_1682 * _1678);\n        lo = _1689;\n        hi = _1689 + _1626.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1633 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1633 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1633 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1633 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1633 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1633 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1633 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1633 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1837 = (_1633 & 256) != 0;\n    if (_1837)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1633 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1861 = (_1633 & 1024) != 0;\n    if (_1861)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1873 = (_1633 & 2048) != 0;\n    if (_1873)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1885 = (_1633 & 4096) != 0;\n    if (_1885)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1633 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1633 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1633 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1633 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1964 = (_1633 & 131072) != 0;\n    if (_1964)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1633 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1993 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1873)\n        {\n            float _2007 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _2012 = (lo + hi) * 0.5f;\n            p = _2012 + ((p - _2012) * float2(1.0f / _2007, _2007));\n        }\n        if (_1964)\n        {\n            float _2032;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _2032 = 1.0f - _1993.y;\n            }\n            else\n            {\n                _2032 = _1993.y;\n            }\n            float _2042 = clamp(_2032, 0.0f, 1.0f);\n            float2 _5041 = p;\n            _5041.x = _5041.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _2042) * _2042) * fa_fx_upp.x);\n            p = _5041;\n        }\n        if (_1861)\n        {\n            float2 _2076 = (p - lo) / fa_fx_upp;\n            float _2081 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _2085 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_2076.y * _2081) + _2085), fa_fx_wave.y * sin((_2076.x * _2081) + _2085)) * fa_fx_upp);\n        }\n        if (_1837)\n        {\n            float _2130 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_2130, fa_fx_glitch.w);\n            float2 param_34 = float2(_2130 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _5050 = p;\n                _5050.x = _5050.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _5050;\n            }\n        }\n        if (_1885)\n        {\n            float2 _2179 = (p - lo) / fa_fx_upp;\n            float2 _2185 = (hi - lo) / fa_fx_upp;\n            float2 _2204 = lo + ((floor((floor(_2179 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _2207 = _2179.x;\n            bool _2208 = _2207 >= 0.0f;\n            bool _2214;\n            if (_2208)\n            {\n                _2214 = _2179.y >= 0.0f;\n            }\n            else\n            {\n                _2214 = _2208;\n            }\n            bool _2222;\n            if (_2214)\n            {\n                _2222 = _2207 <= _2185.x;\n            }\n            else\n            {\n                _2222 = _2214;\n            }\n            bool _2230;\n            if (_2222)\n            {\n                _2230 = _2179.y <= _2185.y;\n            }\n            else\n            {\n                _2230 = _2222;\n            }\n            float2 _2232;\n            if (_2230)\n            {\n                float2 _2238 = fa_fx_upp * 0.5f;\n                _2232 = clamp(_2204, lo + _2238, hi - _2238);\n            }\n            else\n            {\n                _2232 = _2204;\n            }\n            p = _2232;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _985 = fa_linear_to_srgb(param);\n        c = _985;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _993 = fa_srgb_to_linear(param_1);\n            c = _993;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _2254 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _2254.x);\n    }\n    float3 param = _2254.xyz;\n    float param_1 = xform.y;\n    float3 _2268 = fa_tex_fix(param, param_1);\n    return float4(_2268, _2254.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _2280 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _2286 = _2280.x;\n    bool _2288 = p.x >= (fa_fx_lo.x - _2286);\n    bool _2299;\n    if (_2288)\n    {\n        _2299 = p.y >= (fa_fx_lo.y - _2280.y);\n    }\n    else\n    {\n        _2299 = _2288;\n    }\n    bool _2310;\n    if (_2299)\n    {\n        _2310 = p.x <= (fa_fx_hi.x + _2286);\n    }\n    else\n    {\n        _2310 = _2299;\n    }\n    bool _2321;\n    if (_2310)\n    {\n        _2321 = p.y <= (fa_fx_hi.y + _2280.y);\n    }\n    else\n    {\n        _2321 = _2310;\n    }\n    return _2321;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _1030 = fa_srgb_to_linear(param);\n        c = _1030;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2335;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _2341 = fa_linear_to_srgb(param);\n            _2335 = _2341;\n        }\n        else\n        {\n            _2335 = c;\n        }\n        float3 res = c;\n        int _2354 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2354; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2378 = fa_fx_texel(param_2);\n            float3 param_3 = _2378.xyz;\n            float3 _2393 = scene_rgb(param_3);\n            res = lerp(res, _2393, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2335, fa_fx_texel(param_1).xyz))) * _2378.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _5066 = t;\n        _5066.w = 0.0f;\n        t = _5066;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2463 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2467 = fa_fx_p - _2463;\n        float2 param_2 = _2467;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2473 = fa_fx_p + _2463;\n        float2 param_3 = _2473;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2467;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _5068 = tr;\n            _5068.w = 0.0f;\n            tr = _5068;\n        }\n        float2 param_5 = _2473;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _5070 = tb;\n            _5070.w = 0.0f;\n            tb = _5070;\n        }\n        float _2502 = max(t.w, max(tr.w, tb.w));\n        float3 _2523;\n        if (_2502 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2523 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2502.xxx;\n        }\n        else\n        {\n            _2523 = t.xyz;\n        }\n        t = float4(_2523, _2502);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2546 = fa_fx_recolor(param_6);\n        float4 _5081 = t;\n        _5081.x = _2546.x;\n        _5081.y = _2546.y;\n        _5081.z = _2546.z;\n        t = _5081;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _1004 = tex.Sample(smp, p);\n    float3 param = _1004.xyz;\n    float param_1 = xform.y;\n    float3 _1014 = fa_tex_fix(param, param_1);\n    return float4(_1014, _1004.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2558;\n    if (fa_fx_v > 0.5f)\n    {\n        _2558 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2558 = tex_color(param);\n    }\n    return _2558;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3379 = (world_xy * _1043_gi_xf.xy) + _1043_gi_xf.zw;\n    float4 _3386 = fx_gi_tex.SampleLevel(light_smp, _3379, 0.0f);\n    float _3389 = _3379.x;\n    bool _3390 = _3389 >= 0.0f;\n    bool _3396;\n    if (_3390)\n    {\n        _3396 = _3379.y >= 0.0f;\n    }\n    else\n    {\n        _3396 = _3390;\n    }\n    bool _3402;\n    if (_3396)\n    {\n        _3402 = _3389 <= 1.0f;\n    }\n    else\n    {\n        _3402 = _3396;\n    }\n    bool _3408;\n    if (_3402)\n    {\n        _3408 = _3379.y <= 1.0f;\n    }\n    else\n    {\n        _3408 = _3402;\n    }\n    bool _3415;\n    if (_3408)\n    {\n        _3415 = _3386.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3415 = _3408;\n    }\n    float3 _3416;\n    if (_3415)\n    {\n        _3416 = (_3386.xyz / _3386.w.xxx) * _1043_gi_p.x;\n    }\n    else\n    {\n        _3416 = 0.0f.xxx;\n    }\n    return _3416;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _504 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_504.x * 255.0f) + 0.5f) * 256.0f) + floor((_504.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _601 = floor(tt);\n    float _611 = _601 - (1024.0f * floor(_601 * 0.0009765625f));\n    float _614 = _611 + 1.0f;\n    float i1 = _614;\n    if (_614 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _611;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _601);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _651 = length(d);\n    float result = 1.0f;\n    if (_651 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _662 = atan2(d.y, d.x);\n        float a = _662;\n        float _665;\n        if (_662 < 0.0f)\n        {\n            _665 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _665 = a;\n        }\n        a = _665;\n        float _675 = _665 * 162.9746551513671875f;\n        float _684 = min((size * 10.0f) / _651, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _709 = floor(_675 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _684));\n            float param = v;\n            float param_1 = _709 - (1024.0f * floor(_709 * 0.0009765625f));\n            float _723 = shadow_texel(param, param_1) * radius;\n            if (_723 < _651)\n            {\n                sum += _723;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _754 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _651)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _772 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _778 = 1.0f - (0.800000011920928955078125f * abs(_772));\n                float param_2 = v;\n                float param_3 = _675 + (_772 * _754);\n                float param_4 = _651;\n                float param_5 = radius;\n                acc += (_778 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _778;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _525 = length(d);\n    if (_525 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _536 = atan2(d.y, d.x);\n    float a = _536;\n    float _539;\n    if (_536 < 0.0f)\n    {\n        _539 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _539 = a;\n    }\n    a = _539;\n    float _551 = _539 * 162.9746551513671875f;\n    float _556 = min(floor(_551), 1023.0f);\n    float _563 = _556 + 1.0f;\n    float i1 = _563;\n    if (_563 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _556;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _525) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _525) + 0.5f, 0.0f, 1.0f), _551 - _556);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _858 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _862 = _858.x + 0.5f;\n    float2 c = float2(_862, 0.5f - _858.y);\n    bool _870 = _862 >= 0.0f;\n    bool _876;\n    if (_870)\n    {\n        _876 = c.x <= 1.0f;\n    }\n    else\n    {\n        _876 = _870;\n    }\n    bool _882;\n    if (_876)\n    {\n        _882 = c.y >= 0.0f;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y <= 1.0f;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    float2 _890 = c;\n    float2 _895 = clamp(_890, 0.001953125f.xx, 0.998046875f.xx);\n    c = _895;\n    return float3(cell.x + (_895.x * cell.w), cell.y + (_895.y * cell.z), float(_888));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_1043_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _1043_light_cookie[i];\n    float4 param_1 = _1043_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3355 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3355.xy, 0.0f);\n    return cookie_value(param_3) * _3355.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3438 = _1043_lit.y > 0.5f;\n    if (_3438)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _1043_normal_uv.xy) + _1043_normal_uv.zw, fa_fx_ddx * _1043_normal_uv.xy, fa_fx_ddy * _1043_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3474 = fa_tex_fix(param, param_1);\n        float3 _3477 = (_3474 * 2.0f) - 1.0f.xxx;\n        float _3484 = cos(params.y);\n        float _3486 = sin(params.y);\n        n = normalize(float3((float2(_3484, _3486) * _3477.x) + ((float2(-_3486, _3484) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3477.y), max(_3477.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3519 = !_3438;\n    bool _3525;\n    if (_3519)\n    {\n        _3525 = _1043_lit.z > 0.5f;\n    }\n    else\n    {\n        _3525 = _3519;\n    }\n    float3 _3528;\n    if (_3525)\n    {\n        _3528 = _1043_flat_ambient.xyz;\n    }\n    else\n    {\n        _3528 = _1043_ambient.xyz;\n    }\n    float3 total = _3528;\n    if (_1043_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3553;\n    if (_3525)\n    {\n        _3553 = _1043_lit.z < 1.5f;\n    }\n    else\n    {\n        _3553 = _3525;\n    }\n    if (_3553)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _1043_light_map.xy, 0.0f).xyz * _1043_light_map.z);\n    }\n    float3 l;\n    float _3679;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3590;\n        if (!_3525)\n        {\n            _3590 = float(i) >= _1043_lit.x;\n        }\n        else\n        {\n            _3590 = _3525;\n        }\n        if (_3590)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1043_light_pos[i].w < 0.0f)\n        {\n            l = _1043_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3616 = _1043_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3616) / max(_1043_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1043_light_color[i].w);\n            float3 _3635 = float3(_3616, _1043_light_pos[i].z);\n            l = _3635 / max(length(_3635), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_1043_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _1043_light_shadow_v[i].x;\n                float param_3 = _1043_light_shadow_v[i].y;\n                float2 param_4 = -_3616;\n                float param_5 = _1043_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3616;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3438)\n        {\n            _3679 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3679 = 1.0f;\n        }\n        total += (_1043_light_color[i].xyz * (att * _3679));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3938 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3942 = uv * _3938;\n    float _3948 = _3938.x;\n    float _3950 = _3938.y;\n    float _3952 = clamp(shape_rs.x, 0.0f, min(_3948, _3950));\n    float2 _3963 = (abs(_3942) - _3938) + _3952.xx;\n    float d = (length(max(_3963, 0.0f.xx)) + min(max(_3963.x, _3963.y), 0.0f)) - _3952;\n    float ax = params.y;\n    bool _3984 = params.y > 15.0f;\n    if (_3984)\n    {\n        ax -= 20.0f;\n    }\n    float _3995;\n    if (ax <= (-1.5f))\n    {\n        _3995 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3995 = 0.0f;\n    }\n    if (_3995 > 0.0f)\n    {\n        float _4009 = _3995 * 0.5f;\n        d = abs(d + _4009) - _4009;\n    }\n    float _4017 = fwidth(d);\n    float _4018 = max(_4017, 9.9999997473787516355514526367188e-05f);\n    float _4028 = clamp(0.5f - (d / max(shape_rs.y, _4018)), 0.0f, 1.0f);\n    float _4033;\n    if (shape_rs.y > _4018)\n    {\n        _4033 = (_4028 * _4028) * (3.0f - (2.0f * _4028));\n    }\n    else\n    {\n        _4033 = _4028;\n    }\n    float4 c = color;\n    bool _4053 = (_3995 <= 0.0f) && (ax > (-0.5f));\n    if (_4053)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _4067 = cos(ax);\n            float _4069 = sin(ax);\n            g = ((dot(_3942, float2(_4067, _4069)) / max((abs(_4067) * _3948) + (abs(_4069) * _3950), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3984)\n        {\n            float4 _4112 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _4112;\n            float3 param = _4112.xyz;\n            float param_1 = xform.y;\n            float3 _4119 = fa_tex_fix(param, param_1);\n            float4 _5146 = c;\n            _5146.x = _4119.x;\n            _5146.y = _4119.y;\n            _5146.z = _4119.z;\n            c = _5146;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _4131 = scene_rgb(param_2);\n            float4 _4156 = lerp(float4(color.xyz * color.w, color.w), float4(_4131 * color2.w, color2.w), g.xxxx);\n            float _4158 = _4156.w;\n            float3 _4160;\n            if (_4158 > 9.9999997473787516355514526367188e-06f)\n            {\n                _4160 = _4156.xyz / _4158.xxx;\n            }\n            else\n            {\n                _4160 = color.xyz;\n            }\n            c = float4(_4160, _4158);\n        }\n    }\n    float4 _5155 = c;\n    _5155.w = _5155.w * _4033;\n    c = _5155;\n    if (_4053 || (shape_rs.y > 0.0f))\n    {\n        float _4205 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1043_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _4214 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _4214 + (_4205 * 0.0039215688593685626983642578125f).xxx;\n            float3 _4220 = fa_srgb_to_linear(param_4);\n            float4 _5158 = c;\n            _5158.x = _4220.x;\n            _5158.y = _4220.y;\n            _5158.z = _4220.z;\n            c = _5158;\n        }\n        else\n        {\n            float4 _4230 = c;\n            float3 _4233 = _4230.xyz + (_4205 * 0.0039215688593685626983642578125f).xxx;\n            float4 _5165 = _4230;\n            _5165.x = _4233.x;\n            _5165.y = _4233.y;\n            _5165.z = _4233.z;\n            c = _5165;\n        }\n        float4 _5170 = c;\n        _5170.w = clamp(_5170.w + ((_4205 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _5170.w)), 0.0f, 1.0f);\n        c = _5170;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3716 = float2(_1043_fx_rim_uv.x, 0.0f);\n    float4 _3720 = tex.SampleGrad(smp, fa_fx_p - _3716, fa_fx_ddx, fa_fx_ddy);\n    float _3721 = _3720.w;\n    float4 _3733 = tex.SampleGrad(smp, fa_fx_p + _3716, fa_fx_ddx, fa_fx_ddy);\n    float _3734 = _3733.w;\n    float2 _3742 = float2(0.0f, _1043_fx_rim_uv.y);\n    float4 _3746 = tex.SampleGrad(smp, fa_fx_p - _3742, fa_fx_ddx, fa_fx_ddy);\n    float _3747 = _3746.w;\n    float4 _3759 = tex.SampleGrad(smp, fa_fx_p + _3742, fa_fx_ddx, fa_fx_ddy);\n    float _3760 = _3759.w;\n    float _3775 = _3721 - _3734;\n    float _3778 = _3760 - _3747;\n    float _3788 = cos(params.y);\n    float _3790 = sin(params.y);\n    float2 _3816 = ((float2(_3788, _3790) * _3775) + ((float2(-_3790, _3788) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3778)) / max(length(float2(_3775, _3778)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _1043_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1043_light_pos[i].w < 0.0f)\n        {\n            to_l = _1043_light_pos[i].xy / max(length(_1043_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3862 = _1043_light_pos[i].xy - world_xy;\n            float _3865 = length(_3862);\n            att = pow(clamp(1.0f - (_3865 / max(_1043_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1043_light_color[i].w);\n            to_l = _3862 / max(_3865, 9.9999997473787516355514526367188e-05f).xx;\n            if (_1043_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _1043_light_shadow_v[i].x;\n                float param_1 = _1043_light_shadow_v[i].y;\n                float2 param_2 = -_3862;\n                float param_3 = _1043_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3862;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_1043_light_color[i].xyz * (att * max(dot(_3816, to_l), 0.0f)));\n    }\n    return (sum * _1043_fx_rim.xyz) * (a0 * (1.0f - min(min(_3721, _3734), min(_3747, _3760))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _1096 = (gl_FragCoord.xy - float2(_1043_fa_target.w, 0.0f)) * _1043_fa_target.xy;\n    float _1100 = _1096.y;\n    return float2(_1096.x, lerp(_1100, 1.0f - _1100, _1043_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1136 = base_mode < 0.5f;\n    bool _1147;\n    if (!_1136)\n    {\n        _1147 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _1147 = _1136;\n    }\n    float _1148;\n    if (_1147)\n    {\n        _1148 = shape_half.x;\n    }\n    else\n    {\n        _1148 = 0.0f;\n    }\n    QuadInput _4987 = { uv, color, world_xy, fa_screen_uv(), _1043_fa_time.x, base_mode, 0.0f.xxxx, _1148 };\n    return _4987;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_1043_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1062 = (uv_1 * _1043_fa_scene.xy) + _1043_fa_scene.zw;\n    float _1064 = _1062.y;\n    _1062.y = lerp(_1064, 1.0f - _1064, _1043_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_1062, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + (float2(_1163_refraction + _1163_strength, 0.0f) * _1043_fa_target.xy);\n    s.color = float4(lerp(fa_scene_color(param).xyz, _1163_tint.xyz, _1163_tint.w.xxx), 1.0f);\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _1246 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _1251;\n    if (fa_fx_glyph)\n    {\n        _1251 = _1246.x;\n    }\n    else\n    {\n        _1251 = _1246.w;\n    }\n    bool _1264 = p.x >= lo.x;\n    bool _1272;\n    if (_1264)\n    {\n        _1272 = p.y >= lo.y;\n    }\n    else\n    {\n        _1272 = _1264;\n    }\n    bool _1280;\n    if (_1272)\n    {\n        _1280 = p.x <= hi.x;\n    }\n    else\n    {\n        _1280 = _1272;\n    }\n    bool _1288;\n    if (_1280)\n    {\n        _1288 = p.y <= hi.y;\n    }\n    else\n    {\n        _1288 = _1280;\n    }\n    return _1288 ? _1251 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1512 = floor(p);\n    float2 _1515 = frac(p);\n    float2 _1524 = (_1515 * _1515) * (3.0f.xx - (_1515 * 2.0f));\n    float2 param = _1512;\n    float2 param_1 = _1512 + float2(1.0f, 0.0f);\n    float _1535 = _1524.x;\n    float2 param_2 = _1512 + float2(0.0f, 1.0f);\n    float2 param_3 = _1512 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1535), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1535), _1524.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _1297 = float((i % 3) - 1);\n    float2 d = float2(_1297, float((i / 3) - 1));\n    bool _1305 = _1297 != 0.0f;\n    bool _1311;\n    if (_1305)\n    {\n        _1311 = d.y != 0.0f;\n    }\n    else\n    {\n        _1311 = _1305;\n    }\n    if (_1311 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1341;\n    float _1392;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _1341 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1341 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1341;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1341) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1390 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1392 = min(m, _1390);\n            }\n            else\n            {\n                _1392 = max(m, _1390);\n            }\n            m = _1392;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1413 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1429 = (radius * float(k)) / _1413;\n        float _1436 = 1.0f - (float(k - 1) / _1413);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1429) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1436 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1413 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2582 = fa_fx_p - fa_fx_lo;\n    float2 _2587 = _2582 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2591 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2592 = fa_fx_lo - _2591;\n    float2 _2597 = fa_fx_hi + _2591;\n    bool _2603 = fa_fx_p.x >= _2592.x;\n    bool _2611;\n    if (_2603)\n    {\n        _2611 = fa_fx_p.y >= _2592.y;\n    }\n    else\n    {\n        _2611 = _2603;\n    }\n    bool _2619;\n    if (_2611)\n    {\n        _2619 = fa_fx_p.x <= _2597.x;\n    }\n    else\n    {\n        _2619 = _2611;\n    }\n    bool _2627;\n    if (_2619)\n    {\n        _2627 = fa_fx_p.y <= _2597.y;\n    }\n    else\n    {\n        _2627 = _2619;\n    }\n    bool inside = _2627;\n    bool _2629 = !_2627;\n    bool _2635;\n    if (_2629)\n    {\n        _2635 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2635 = _2629;\n    }\n    if (_2635)\n    {\n        float2 _2642 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2642;\n        bool _2647 = fa_fx_in(param);\n        bool _2656;\n        if (!_2647)\n        {\n            float2 param_1 = fa_fx_p + _2642;\n            _2656 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2656 = _2647;\n        }\n        inside = _2656;\n    }\n    float _2659;\n    if (inside)\n    {\n        _2659 = c.w;\n    }\n    else\n    {\n        _2659 = 0.0f;\n    }\n    float alpha = _2659;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2592;\n    float2 param_4 = _2597;\n    float _2676 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2582) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2719 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2726 = smoothstep(_2719, _2719 + 0.0199999995529651641845703125f, n);\n        float _2730 = _2719 + fa_fx_dis_b.x;\n        alpha *= _2726;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2750 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2750, (((1.0f - smoothstep(_2730, _2730 + 0.0199999995529651641845703125f, n)) * _2726) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2789 = ((dot(_2587 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2800 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2806 = smoothstep(_2800, _2800 + 0.0199999995529651641845703125f, _2789);\n        float _2810 = _2800 + fa_fx_burn_c.x;\n        alpha *= _2806;\n        float3 _2850 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2854 = scene_rgb(param_7);\n        float3 _2857 = lerp(_2850, _2854, ((((1.0f - smoothstep(_2810, _2810 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2789)) * _2806) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2857;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2862 = scene_rgb(param_8);\n        rgb = lerp(_2857, _2862, (((1.0f - smoothstep(_2810, _2810 + 0.0199999995529651641845703125f, _2789)) * _2806) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2883 = cos(fa_fx_grad_b.w);\n            float _2886 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2587 - 0.5f.xx, float2(_2883, _2886)) / ((abs(_2883) + abs(_2886)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2914 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2914, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2949 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2965 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2965 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2949))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2949), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2592;\n            float2 param_14 = _2597;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _3024 = scene_rgb(param_19);\n            rgb = lerp(rgb, _3024, ((_2676 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _3043 = scene_rgb(param_20);\n            rgb = lerp(rgb, _3043, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3076 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _3081 = 0.5f * _3076;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _3099 = scene_rgb(param_21);\n            rgb = lerp(rgb, _3099, ((1.0f - smoothstep(0.0f, _3081, abs(((dot(_2587 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _3076, 1.0f + _3081, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _3115 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3133 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _3137 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _3137;\n            float2 param_23 = _2592;\n            float2 param_24 = _2597;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3133; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _3137 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2592;\n                float2 param_29 = _2597;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3189 = ((s / (2.0f + float(_3133))) * fa_fx_shad_a.w) * _3115;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _3193 = scene_rgb(param_30);\n            acc = float4(_3193 * _3189, _3189);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2592;\n            float2 param_33 = _2597;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _3229 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _3115;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _3233 = scene_rgb(param_37);\n            acc = float4(_3233 * _3229, _3229) + (acc * (1.0f - _3229));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2592;\n            float2 param_40 = _2597;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _3278 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2676)) * fa_fx_outl_a.w) * _3115;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _3282 = scene_rgb(param_45);\n            acc = float4(_3282 * _3278, _3278) + (acc * (1.0f - _3278));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _3307 = acc;\n    float4 _3311 = float4(rgb * alpha, alpha) + (_3307 * (1.0f - alpha));\n    acc = _3311;\n    float3 _3315;\n    if (_3311.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _3315 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _3315 = rgb;\n    }\n    return float4(_3315, acc.w);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _203 = int(g0.w);\n    float2 _219 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _224 = int2(_219);\n    int2 _235 = min((_224 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _240 = _219 - float2(_224);\n    int2 _266 = int2((k - ((k / _203) * _203)) * int(g0.x), ((k / _203) * int(g0.y)) + int(g1.w));\n    float4 _298 = _240.x.xxxx;\n    return lerp(lerp(fa_fg_tex.Load(int3(_266 + _224, 0)), fa_fg_tex.Load(int3(_266 + int2(_235.x, _224.y), 0)), _298), lerp(fa_fg_tex.Load(int3(_266 + int2(_224.x, _235.y), 0)), fa_fg_tex.Load(int3(_266 + _235, 0)), _298), _240.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _344 = clamp(r, 0.0f, g1.y);\n    float _349;\n    if (_344 < g1.x)\n    {\n        _349 = _344 / g1.x;\n    }\n    else\n    {\n        _349 = 1.0f + (((g0.z - 1.0f) * log(_344 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _374 = g0.z - 1.0f;\n    int _376 = int(clamp(floor(_349), 0.0f, _374));\n    float _380;\n    if (_376 == 0)\n    {\n        _380 = 0.0f;\n    }\n    else\n    {\n        _380 = g1.x * exp((g1.z * float(_376 - 1)) / _374);\n    }\n    float _418 = clamp((_344 - _380) / max((g1.x * exp((g1.z * float(_376)) / _374)) - _380, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_376 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _376 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _376;\n    float2 param_7 = s;\n    float4 _444 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _447 = _444.w;\n    float _451 = max(_447 - lo.w, 0.0f);\n    float _455;\n    if (_451 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _459 = -_451;\n        _455 = (1.0f - exp(_459 * _418)) / (1.0f - exp(_459));\n    }\n    else\n    {\n        _455 = _418;\n    }\n    return float4(lerp(lo.xyz, _444.xyz, _455.xxx), exp(-lerp(lo.w, _447, _418)));\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4259 = fa_fx_v > 0.5f;\n    if (_4259)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4271 = params.x > 31.5f;\n    if (_4271)\n    {\n        mode -= 32.0f;\n    }\n    float _4279 = mode;\n    bool _4281 = _4279 > 15.5f;\n    if (_4281)\n    {\n        mode -= 16.0f;\n    }\n    float _4289 = mode;\n    bool _4291 = _4289 > 7.5f;\n    if (_4291)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4281)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_4281)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4349 = fa_fx_color();\n                float4 _4351 = _4349 * color;\n                float4 param_4 = _4351;\n                float param_5 = mode;\n                float _4358 = _4351.w;\n                frag_color = float4(lit_color(param_4, param_5), _4358);\n                if (_1043_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4358;\n                    float param_7 = mode;\n                    float4 _4374 = frag_color;\n                    float3 _4376 = _4374.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4376.x;\n                    frag_color.y = _4376.y;\n                    frag_color.z = _4376.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_4259)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4398 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4402 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4402 * _4398.xyz, color.w * _4398.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4434 = length(uv);\n                    float _4437 = fwidth(_4434);\n                    float _4438 = max(_4437, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4434) / _4438) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4434) / _4438) + 0.5f, 0.0f, 1.0f) * clamp(((_4434 - params.y) / _4438) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4478 = clamp(1.0f - _4434, 0.0f, 1.0f);\n                            cov = (_4478 * _4478) * (3.0f - (2.0f * _4478));\n                        }\n                    }\n                    float3 _4487;\n                    if (_4281)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4487 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4487 = color.xyz;\n                    }\n                    frag_color = float4(_4487, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_1043_fx_emit.w > 0.5f)\n    {\n        float3 e = _1043_fx_emit.xyz;\n        if (_1043_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _1043_fx_emit_uv.xy) + _1043_fx_emit_uv.zw, fa_fx_ddx * _1043_fx_emit_uv.xy, fa_fx_ddy * _1043_fx_emit_uv.xy).xyz;\n            float param_12 = _1043_fx_emit.w - 2.0f;\n            float3 _4551 = fa_tex_fix(param_11, param_12);\n            e *= _4551;\n        }\n        float4 _4555 = frag_color;\n        float3 _4557 = _4555.xyz + e;\n        frag_color.x = _4557.x;\n        frag_color.y = _4557.y;\n        frag_color.z = _4557.z;\n    }\n    float param_13 = mode;\n    QuadInput _4567 = fa_quad_input(param_13);\n    float4 _4967 = frag_color;\n    fa_inst_load();\n    QuadInput _4966 = { fa_fx_p, _4567.color, _4567.world_pos, _4567.screen_uv, _4567.time, _4567.mode, _4567.custom, _4567.life };\n    QuadInput param_14 = _4966;\n    QuadSurface _4969 = { _4967 };\n    QuadSurface param_15 = _4969;\n    fragment(param_14, param_15);\n    _4967 = param_15.color;\n    frag_color = param_15.color;\n    if (_4259)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4271)\n    {\n        float4 _4592 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4597 = scene_rgb(param_17);\n        float3 _4601 = lerp(_4592.xyz, _4597, color2.w.xxx);\n        frag_color.x = _4601.x;\n        frag_color.y = _4601.y;\n        frag_color.z = _4601.z;\n    }\n    if (_4291)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4624 = _1043_fog_col.w > 0.0f;\n    bool _4632;\n    if (!_4624)\n    {\n        _4632 = _1043_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4632 = _4624;\n    }\n    if (_4632)\n    {\n        float3 _4645 = float3(world_xy, world_z) - _1043_fog_eye.xyz;\n        float _4651 = dot(_4645, _1043_fog_c.xyz);\n        bool _4655 = _1043_fog_c.w > 0.5f;\n        float _4656;\n        if (_4655)\n        {\n            _4656 = _4651;\n        }\n        else\n        {\n            _4656 = length(_4645);\n        }\n        float _4668 = _4656 - _1043_fog_b.x;\n        if (_4668 > 0.0f)\n        {\n            float _4677 = _1043_fog_col.w * _4668;\n            float tau = _4677 * _4677;\n            if (_1043_fog_b.y > 0.0f)\n            {\n                float _4693;\n                if (_4655)\n                {\n                    _4693 = world_xy.y - (_1043_fog_c.y * _4651);\n                }\n                else\n                {\n                    _4693 = _1043_fog_eye.y;\n                }\n                float _4714 = lerp(_4693, world_xy.y, clamp(_1043_fog_b.x / _4656, 0.0f, 1.0f));\n                float _4718 = world_xy.y - _4714;\n                float _4723 = _4714 - _1043_fog_b.z;\n                float _4728 = world_xy.y - _1043_fog_b.z;\n                bool _4731 = _4723 <= 0.0f;\n                bool _4732 = !_4731;\n                bool _4738;\n                if (_4732)\n                {\n                    _4738 = _1043_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4738 = _4731;\n                }\n                float _4739;\n                if (_4738)\n                {\n                    _4739 = _1043_fog_b.y;\n                }\n                else\n                {\n                    _4739 = _1043_fog_b.y * exp(-min(_1043_fog_b.w * _4723, 80.0f));\n                }\n                bool _4766;\n                if (_4732)\n                {\n                    _4766 = _1043_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4766 = _4731;\n                }\n                float _4767;\n                if (_4766)\n                {\n                    _4767 = _1043_fog_b.y * _4723;\n                }\n                else\n                {\n                    _4767 = (_1043_fog_b.y * (1.0f - exp(-min(_1043_fog_b.w * _4723, 80.0f)))) / _1043_fog_b.w;\n                }\n                bool _4792 = _4728 <= 0.0f;\n                bool _4799;\n                if (!_4792)\n                {\n                    _4799 = _1043_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4799 = _4792;\n                }\n                float _4800;\n                if (_4799)\n                {\n                    _4800 = _1043_fog_b.y * _4728;\n                }\n                else\n                {\n                    _4800 = (_1043_fog_b.y * (1.0f - exp(-min(_1043_fog_b.w * _4728, 80.0f)))) / _1043_fog_b.w;\n                }\n                float _4827;\n                if (abs(_4718) < 0.001000000047497451305389404296875f)\n                {\n                    _4827 = _4739;\n                }\n                else\n                {\n                    _4827 = (_4800 - _4767) / _4718;\n                }\n                tau += (_4668 * max(_4827, 0.0f));\n            }\n            float4 _4850 = frag_color;\n            float3 _4858 = lerp(_4850.xyz, _1043_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4858.x;\n            frag_color.y = _4858.y;\n            frag_color.z = _4858.z;\n        }\n    }\n    if (_1043_fa_fg0.x > 0.0f)\n    {\n        float4 param_18 = _1043_fa_fg0;\n        float4 param_19 = _1043_fa_fg1;\n        float2 param_20 = (gl_FragCoord.xy - _1043_fa_fg_rect.xy) * _1043_fa_fg_rect.zw;\n        float param_21 = length(float3(world_xy, world_z) - _1043_fa_fg_eye.xyz);\n        float4 _4905 = fa_fog_read(param_18, param_19, param_20, param_21);\n        float3 _4910;\n        if (_1043_fa_fg_eye.w < 0.5f)\n        {\n            _4910 = _4905.xyz;\n        }\n        else\n        {\n            float3 _4919;\n            if (_1043_fa_fg_eye.w < 1.5f)\n            {\n                _4919 = 0.0f.xxx;\n            }\n            else\n            {\n                _4919 = (1.0f - _4905.w).xxx;\n            }\n            _4910 = _4919;\n        }\n        float4 _4929 = frag_color;\n        float3 _4935 = (_4929.xyz * _4905.w) + _4910;\n        frag_color.x = _4935.x;\n        frag_color.y = _4935.y;\n        frag_color.z = _4935.z;\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1043",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_1163",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "shadow_smp",
            "sampler_type": "nonfiltering",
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_fg_tex_shadow_smp",
            "view_name": "fa_fg_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 24,
            "sampler_slot": 2
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _130_lit : packoffset(c0);\n    float4 _130_ambient : packoffset(c1);\n    float4 _130_normal_uv : packoffset(c2);\n    float4 _130_flat_ambient : packoffset(c3);\n    float4 _130_light_map : packoffset(c4);\n    float4 _130_light_pos[16] : packoffset(c5);\n    float4 _130_light_color[16] : packoffset(c21);\n    float4 _130_light_shadow_v[16] : packoffset(c37);\n    float4 _130_fog_col : packoffset(c53);\n    float4 _130_fog_b : packoffset(c54);\n    float4 _130_fog_c : packoffset(c55);\n    float4 _130_fog_eye : packoffset(c56);\n    float4 _130_fa_time : packoffset(c57);\n    float4 _130_fa_weather : packoffset(c58);\n    float4 _130_fa_weather2 : packoffset(c59);\n    float4 _130_fa_target : packoffset(c60);\n    float4 _130_fx_emit : packoffset(c61);\n    float4 _130_fx_emit_uv : packoffset(c62);\n    float4 _130_fx_rim : packoffset(c63);\n    float4 _130_fx_rim_uv : packoffset(c64);\n    float4 _130_light_cookie[16] : packoffset(c65);\n    float4 _130_light_cookie_xf[16] : packoffset(c81);\n    float4 _130_fa_scene : packoffset(c97);\n    float4 _130_fa_world_uv[3] : packoffset(c98);\n    float4 _130_gi_xf : packoffset(c101);\n    float4 _130_gi_p : packoffset(c102);\n    float4 _130_fa_fg0 : packoffset(c103);\n    float4 _130_fa_fg1 : packoffset(c104);\n    float4 _130_fa_fg_rect : packoffset(c105);\n    float4 _130_fa_fg_eye : packoffset(c106);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _267_reflection : packoffset(c0);\n    float _267_fa_pad0 : packoffset(c0.y);\n    float _267_fa_pad1 : packoffset(c0.z);\n    float _267_fa_pad2 : packoffset(c0.w);\n    float _267_refraction : packoffset(c1);\n    float _267_fa_pad3 : packoffset(c1.y);\n    float _267_fa_pad4 : packoffset(c1.z);\n    float _267_fa_pad5 : packoffset(c1.w);\n    float2 _267_size : packoffset(c2);\n    float _267_fa_pad6 : packoffset(c2.z);\n    float _267_fa_pad7 : packoffset(c2.w);\n    float _267_strength : packoffset(c3);\n    float _267_fa_pad8 : packoffset(c3.y);\n    float _267_fa_pad9 : packoffset(c3.z);\n    float _267_fa_pad10 : packoffset(c3.w);\n    float4 _267_tint : packoffset(c4);\n    float _267_waveAmplitude : packoffset(c5);\n    float _267_fa_pad11 : packoffset(c5.y);\n    float _267_fa_pad12 : packoffset(c5.z);\n    float _267_fa_pad13 : packoffset(c5.w);\n    float _267_waveLength : packoffset(c6);\n    float _267_fa_pad14 : packoffset(c6.y);\n    float _267_fa_pad15 : packoffset(c6.z);\n    float _267_fa_pad16 : packoffset(c6.w);\n    float _267_waveSpeed : packoffset(c7);\n    float _267_fa_pad17 : packoffset(c7.y);\n    float _267_fa_pad18 : packoffset(c7.z);\n    float _267_fa_pad19 : packoffset(c7.w);\n};\n\nTexture2D<float4> fa_scene_tex : register(t1);\nSamplerState light_smp : register(s1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _195 = (gl_FragCoord.xy - float2(_130_fa_target.w, 0.0f)) * _130_fa_target.xy;\n    float _199 = _195.y;\n    return float2(_195.x, lerp(_199, 1.0f - _199, _130_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _239 = base_mode < 0.5f;\n    bool _250;\n    if (!_239)\n    {\n        _250 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _250 = _239;\n    }\n    float _251;\n    if (_250)\n    {\n        _251 = shape_half.x;\n    }\n    else\n    {\n        _251 = 0.0f;\n    }\n    QuadInput _419 = { uv, color, world_xy, fa_screen_uv(), _130_fa_time.x, base_mode, 0.0f.xxxx, _251 };\n    return _419;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_scene_color(float2 uv_1)\n{\n    if (_130_fa_scene.x <= 0.0f)\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _152 = (uv_1 * _130_fa_scene.xy) + _130_fa_scene.zw;\n    float _155 = _152.y;\n    _152.y = lerp(_155, 1.0f - _155, _130_fa_target.z);\n    return fa_scene_tex.SampleLevel(light_smp, clamp(_152, 0.0f.xx, 1.0f.xx), 0.0f);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float2 param = i.screen_uv + (float2(_267_refraction + _267_strength, 0.0f) * _130_fa_target.xy);\n    s.color = float4(lerp(fa_scene_color(param).xyz, _267_tint.xyz, _267_tint.w.xxx), 1.0f);\n}\n\nvoid frag_main()\n{\n    float4 _334 = tex.Sample(smp, uv);\n    float3 param = _334.xyz;\n    float param_1 = xform.y;\n    float3 _345 = fa_tex_fix(param, param_1);\n    frag_color = float4(_345, _334.w) * color;\n    float param_2 = 0.0f;\n    float4 _399 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _401 = { _399 };\n    QuadSurface param_4 = _401;\n    fragment(param_3, param_4);\n    _399 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_267",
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
