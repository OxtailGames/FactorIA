{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "hlsl5",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _96_view_proj : packoffset(c0);\n    float4 _96_cspace : packoffset(c4);\n    float4 _96_fa_time : packoffset(c5);\n    float4 _96_fa_weather : packoffset(c6);\n    float4 _96_fa_weather2 : packoffset(c7);\n};\n\nTexture2D<float4> fa_vs_mask : register(t0);\nSamplerState fa_vs_mask_smp : register(s7);\n\nstatic float4 gl_Position;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += (fa_vs_mask.SampleLevel(fa_vs_mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f), 0.0f).x * 40.0f);\n}\n\nvoid vert_main()\n{\n    float3 _198 = position;\n    float2 _199 = texcoord0;\n    float4 _200 = color0;\n    if (_96_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _108 = fa_srgb_to_linear(param);\n        float4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex _207 = { _198, _199, _200 };\n    QuadVertex param_1 = _207;\n    vertex(param_1);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _96_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _96_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _176 = mod(params0.x, 8.0f);\n    bool _179 = _176 < 0.5f;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 3.5f) && (_176 < 6.5f);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0f;\n    }\n    fa_fx_v = _191;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _1045_lit : packoffset(c0);\n    float4 _1045_ambient : packoffset(c1);\n    float4 _1045_normal_uv : packoffset(c2);\n    float4 _1045_flat_ambient : packoffset(c3);\n    float4 _1045_light_map : packoffset(c4);\n    float4 _1045_light_pos[16] : packoffset(c5);\n    float4 _1045_light_color[16] : packoffset(c21);\n    float4 _1045_light_shadow_v[16] : packoffset(c37);\n    float4 _1045_fog_col : packoffset(c53);\n    float4 _1045_fog_b : packoffset(c54);\n    float4 _1045_fog_c : packoffset(c55);\n    float4 _1045_fog_eye : packoffset(c56);\n    float4 _1045_fa_time : packoffset(c57);\n    float4 _1045_fa_weather : packoffset(c58);\n    float4 _1045_fa_weather2 : packoffset(c59);\n    float4 _1045_fa_target : packoffset(c60);\n    float4 _1045_fx_emit : packoffset(c61);\n    float4 _1045_fx_emit_uv : packoffset(c62);\n    float4 _1045_fx_rim : packoffset(c63);\n    float4 _1045_fx_rim_uv : packoffset(c64);\n    float4 _1045_light_cookie[16] : packoffset(c65);\n    float4 _1045_light_cookie_xf[16] : packoffset(c81);\n    float4 _1045_fa_scene : packoffset(c97);\n    float4 _1045_fa_world_uv[3] : packoffset(c98);\n    float4 _1045_gi_xf : packoffset(c101);\n    float4 _1045_gi_p : packoffset(c102);\n    float4 _1045_fa_fg0 : packoffset(c103);\n    float4 _1045_fa_fg1 : packoffset(c104);\n    float4 _1045_fa_fg_rect : packoffset(c105);\n    float4 _1045_fa_fg_eye : packoffset(c106);\n};\n\nTexture2D<float4> fa_fg_tex : register(t8);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> shadow_tex : register(t3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> mask : register(t4);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> fa_fx_tex : register(t9);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t6);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t7);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1403 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1413 = _1403 + dot(_1403, _1403.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1413.x + _1413.y) * _1413.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1498 = int(fa_fx_v + 0.5f);\n    int t = _1498;\n    int param = _1498;\n    float4 _1502 = fa_fx_texel(param);\n    float4 h0 = _1502;\n    fa_fx_glyph = _1502.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1528 = t;\n        int _1529 = _1528 + int(h0.x - 0.5f);\n        t = _1529;\n        int param_2 = _1529;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1537 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1542 = fa_fx_texel(param_4);\n    t += 3;\n    int _1549 = int(h0.x + 0.5f);\n    fa_fx_mask = _1549;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1542.xy;\n    float2 cell = gcell;\n    float2 _1564;\n    if (fa_fx_glyph)\n    {\n        _1564 = gframe.xy;\n    }\n    else\n    {\n        _1564 = _1537.xy;\n    }\n    float2 lo = _1564;\n    float2 _1575;\n    if (fa_fx_glyph)\n    {\n        _1575 = gframe.zw;\n    }\n    else\n    {\n        _1575 = _1537.zw;\n    }\n    float2 hi = _1575;\n    if (h0.y > 0.5f)\n    {\n        float2 _1591 = _1537.xy;\n        float2 _1594 = _1537.zw;\n        float2 _1598 = floor(((uv - _1591) / _1594) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1598;\n        float2 _1605 = _1591 + (_1598 * _1594);\n        lo = _1605;\n        hi = _1605 + _1542.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1549 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1549 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1549 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1549 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1549 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1549 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1549 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1549 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1753 = (_1549 & 256) != 0;\n    if (_1753)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1549 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1777 = (_1549 & 1024) != 0;\n    if (_1777)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1789 = (_1549 & 2048) != 0;\n    if (_1789)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1801 = (_1549 & 4096) != 0;\n    if (_1801)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1549 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1549 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1549 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1549 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1880 = (_1549 & 131072) != 0;\n    if (_1880)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1549 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1909 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1789)\n        {\n            float _1923 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1928 = (lo + hi) * 0.5f;\n            p = _1928 + ((p - _1928) * float2(1.0f / _1923, _1923));\n        }\n        if (_1880)\n        {\n            float _1948;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1948 = 1.0f - _1909.y;\n            }\n            else\n            {\n                _1948 = _1909.y;\n            }\n            float _1958 = clamp(_1948, 0.0f, 1.0f);\n            float2 _4956 = p;\n            _4956.x = _4956.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1958) * _1958) * fa_fx_upp.x);\n            p = _4956;\n        }\n        if (_1777)\n        {\n            float2 _1992 = (p - lo) / fa_fx_upp;\n            float _1997 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _2001 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1992.y * _1997) + _2001), fa_fx_wave.y * sin((_1992.x * _1997) + _2001)) * fa_fx_upp);\n        }\n        if (_1753)\n        {\n            float _2046 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_2046, fa_fx_glitch.w);\n            float2 param_34 = float2(_2046 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4965 = p;\n                _4965.x = _4965.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4965;\n            }\n        }\n        if (_1801)\n        {\n            float2 _2095 = (p - lo) / fa_fx_upp;\n            float2 _2101 = (hi - lo) / fa_fx_upp;\n            float2 _2120 = lo + ((floor((floor(_2095 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _2123 = _2095.x;\n            bool _2124 = _2123 >= 0.0f;\n            bool _2130;\n            if (_2124)\n            {\n                _2130 = _2095.y >= 0.0f;\n            }\n            else\n            {\n                _2130 = _2124;\n            }\n            bool _2138;\n            if (_2130)\n            {\n                _2138 = _2123 <= _2101.x;\n            }\n            else\n            {\n                _2138 = _2130;\n            }\n            bool _2146;\n            if (_2138)\n            {\n                _2146 = _2095.y <= _2101.y;\n            }\n            else\n            {\n                _2146 = _2138;\n            }\n            float2 _2148;\n            if (_2146)\n            {\n                float2 _2154 = fa_fx_upp * 0.5f;\n                _2148 = clamp(_2120, lo + _2154, hi - _2154);\n            }\n            else\n            {\n                _2148 = _2120;\n            }\n            p = _2148;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _2170 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _2170.x);\n    }\n    float3 param = _2170.xyz;\n    float param_1 = xform.y;\n    float3 _2184 = fa_tex_fix(param, param_1);\n    return float4(_2184, _2170.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _2196 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _2202 = _2196.x;\n    bool _2204 = p.x >= (fa_fx_lo.x - _2202);\n    bool _2215;\n    if (_2204)\n    {\n        _2215 = p.y >= (fa_fx_lo.y - _2196.y);\n    }\n    else\n    {\n        _2215 = _2204;\n    }\n    bool _2226;\n    if (_2215)\n    {\n        _2226 = p.x <= (fa_fx_hi.x + _2202);\n    }\n    else\n    {\n        _2226 = _2215;\n    }\n    bool _2237;\n    if (_2226)\n    {\n        _2237 = p.y <= (fa_fx_hi.y + _2196.y);\n    }\n    else\n    {\n        _2237 = _2226;\n    }\n    return _2237;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2251;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _2257 = fa_linear_to_srgb(param);\n            _2251 = _2257;\n        }\n        else\n        {\n            _2251 = c;\n        }\n        float3 res = c;\n        int _2270 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2270; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2294 = fa_fx_texel(param_2);\n            float3 param_3 = _2294.xyz;\n            float3 _2309 = scene_rgb(param_3);\n            res = lerp(res, _2309, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2251, fa_fx_texel(param_1).xyz))) * _2294.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4981 = t;\n        _4981.w = 0.0f;\n        t = _4981;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2379 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2383 = fa_fx_p - _2379;\n        float2 param_2 = _2383;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2389 = fa_fx_p + _2379;\n        float2 param_3 = _2389;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2383;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4983 = tr;\n            _4983.w = 0.0f;\n            tr = _4983;\n        }\n        float2 param_5 = _2389;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4985 = tb;\n            _4985.w = 0.0f;\n            tb = _4985;\n        }\n        float _2418 = max(t.w, max(tr.w, tb.w));\n        float3 _2439;\n        if (_2418 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2439 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2418.xxx;\n        }\n        else\n        {\n            _2439 = t.xyz;\n        }\n        t = float4(_2439, _2418);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2462 = fa_fx_recolor(param_6);\n        float4 _4996 = t;\n        _4996.x = _2462.x;\n        _4996.y = _2462.y;\n        _4996.z = _2462.z;\n        t = _4996;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _1001 = tex.Sample(smp, p);\n    float3 param = _1001.xyz;\n    float param_1 = xform.y;\n    float3 _1011 = fa_tex_fix(param, param_1);\n    return float4(_1011, _1001.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2474;\n    if (fa_fx_v > 0.5f)\n    {\n        _2474 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2474 = tex_color(param);\n    }\n    return _2474;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3296 = (world_xy * _1045_gi_xf.xy) + _1045_gi_xf.zw;\n    float4 _3303 = fx_gi_tex.SampleLevel(light_smp, _3296, 0.0f);\n    float _3306 = _3296.x;\n    bool _3307 = _3306 >= 0.0f;\n    bool _3313;\n    if (_3307)\n    {\n        _3313 = _3296.y >= 0.0f;\n    }\n    else\n    {\n        _3313 = _3307;\n    }\n    bool _3319;\n    if (_3313)\n    {\n        _3319 = _3306 <= 1.0f;\n    }\n    else\n    {\n        _3319 = _3313;\n    }\n    bool _3325;\n    if (_3319)\n    {\n        _3325 = _3296.y <= 1.0f;\n    }\n    else\n    {\n        _3325 = _3319;\n    }\n    bool _3332;\n    if (_3325)\n    {\n        _3332 = _3303.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3332 = _3325;\n    }\n    float3 _3333;\n    if (_3332)\n    {\n        _3333 = (_3303.xyz / _3303.w.xxx) * _1045_gi_p.x;\n    }\n    else\n    {\n        _3333 = 0.0f.xxx;\n    }\n    return _3333;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _501 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_501.x * 255.0f) + 0.5f) * 256.0f) + floor((_501.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0f * floor(_598 * 0.0009765625f));\n    float _611 = _608 + 1.0f;\n    float i1 = _611;\n    if (_611 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _598);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _648 = length(d);\n    float result = 1.0f;\n    if (_648 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _659 = atan2(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0f)\n        {\n            _662 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875f;\n        float _681 = min((size * 10.0f) / _648, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0f * floor(_706 * 0.0009765625f));\n            float _720 = shadow_texel(param, param_1) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _751 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _648)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _775 = 1.0f - (0.800000011920928955078125f * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _533 = atan2(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0f)\n    {\n        _536 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875f;\n    float _553 = min(floor(_548), 1023.0f);\n    float _560 = _553 + 1.0f;\n    float i1 = _560;\n    if (_560 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _522) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _522) + 0.5f, 0.0f, 1.0f), _548 - _553);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _855 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5f;\n    float2 c = float2(_859, 0.5f - _855.y);\n    bool _867 = _859 >= 0.0f;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0f;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0f;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0f;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    float2 _887 = c;\n    float2 _892 = clamp(_887, 0.001953125f.xx, 0.998046875f.xx);\n    c = _892;\n    return float3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_1045_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _1045_light_cookie[i];\n    float4 param_1 = _1045_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3270 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3270.xy, 0.0f);\n    return cookie_value(param_3) * _3270.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3355 = _1045_lit.y > 0.5f;\n    if (_3355)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _1045_normal_uv.xy) + _1045_normal_uv.zw, fa_fx_ddx * _1045_normal_uv.xy, fa_fx_ddy * _1045_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3391 = fa_tex_fix(param, param_1);\n        float3 _3394 = (_3391 * 2.0f) - 1.0f.xxx;\n        float _3401 = cos(params.y);\n        float _3403 = sin(params.y);\n        n = normalize(float3((float2(_3401, _3403) * _3394.x) + ((float2(-_3403, _3401) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3394.y), max(_3394.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3436 = !_3355;\n    bool _3442;\n    if (_3436)\n    {\n        _3442 = _1045_lit.z > 0.5f;\n    }\n    else\n    {\n        _3442 = _3436;\n    }\n    float3 _3445;\n    if (_3442)\n    {\n        _3445 = _1045_flat_ambient.xyz;\n    }\n    else\n    {\n        _3445 = _1045_ambient.xyz;\n    }\n    float3 total = _3445;\n    if (_1045_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3470;\n    if (_3442)\n    {\n        _3470 = _1045_lit.z < 1.5f;\n    }\n    else\n    {\n        _3470 = _3442;\n    }\n    if (_3470)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _1045_light_map.xy, 0.0f).xyz * _1045_light_map.z);\n    }\n    float3 l;\n    float _3596;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3507;\n        if (!_3442)\n        {\n            _3507 = float(i) >= _1045_lit.x;\n        }\n        else\n        {\n            _3507 = _3442;\n        }\n        if (_3507)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1045_light_pos[i].w < 0.0f)\n        {\n            l = _1045_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3533 = _1045_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3533) / max(_1045_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1045_light_color[i].w);\n            float3 _3552 = float3(_3533, _1045_light_pos[i].z);\n            l = _3552 / max(length(_3552), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_1045_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _1045_light_shadow_v[i].x;\n                float param_3 = _1045_light_shadow_v[i].y;\n                float2 param_4 = -_3533;\n                float param_5 = _1045_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3533;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3355)\n        {\n            _3596 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3596 = 1.0f;\n        }\n        total += (_1045_light_color[i].xyz * (att * _3596));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3855 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3859 = uv * _3855;\n    float _3865 = _3855.x;\n    float _3867 = _3855.y;\n    float _3869 = clamp(shape_rs.x, 0.0f, min(_3865, _3867));\n    float2 _3880 = (abs(_3859) - _3855) + _3869.xx;\n    float d = (length(max(_3880, 0.0f.xx)) + min(max(_3880.x, _3880.y), 0.0f)) - _3869;\n    float ax = params.y;\n    bool _3901 = params.y > 15.0f;\n    if (_3901)\n    {\n        ax -= 20.0f;\n    }\n    float _3912;\n    if (ax <= (-1.5f))\n    {\n        _3912 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3912 = 0.0f;\n    }\n    if (_3912 > 0.0f)\n    {\n        float _3926 = _3912 * 0.5f;\n        d = abs(d + _3926) - _3926;\n    }\n    float _3934 = fwidth(d);\n    float _3935 = max(_3934, 9.9999997473787516355514526367188e-05f);\n    float _3945 = clamp(0.5f - (d / max(shape_rs.y, _3935)), 0.0f, 1.0f);\n    float _3950;\n    if (shape_rs.y > _3935)\n    {\n        _3950 = (_3945 * _3945) * (3.0f - (2.0f * _3945));\n    }\n    else\n    {\n        _3950 = _3945;\n    }\n    float4 c = color;\n    bool _3970 = (_3912 <= 0.0f) && (ax > (-0.5f));\n    if (_3970)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3984 = cos(ax);\n            float _3986 = sin(ax);\n            g = ((dot(_3859, float2(_3984, _3986)) / max((abs(_3984) * _3865) + (abs(_3986) * _3867), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3901)\n        {\n            float4 _4029 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _4029;\n            float3 param = _4029.xyz;\n            float param_1 = xform.y;\n            float3 _4036 = fa_tex_fix(param, param_1);\n            float4 _5061 = c;\n            _5061.x = _4036.x;\n            _5061.y = _4036.y;\n            _5061.z = _4036.z;\n            c = _5061;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _4048 = scene_rgb(param_2);\n            float4 _4073 = lerp(float4(color.xyz * color.w, color.w), float4(_4048 * color2.w, color2.w), g.xxxx);\n            float _4075 = _4073.w;\n            float3 _4077;\n            if (_4075 > 9.9999997473787516355514526367188e-06f)\n            {\n                _4077 = _4073.xyz / _4075.xxx;\n            }\n            else\n            {\n                _4077 = color.xyz;\n            }\n            c = float4(_4077, _4075);\n        }\n    }\n    float4 _5070 = c;\n    _5070.w = _5070.w * _3950;\n    c = _5070;\n    if (_3970 || (shape_rs.y > 0.0f))\n    {\n        float _4122 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1045_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _4131 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _4131 + (_4122 * 0.0039215688593685626983642578125f).xxx;\n            float3 _4137 = fa_srgb_to_linear(param_4);\n            float4 _5073 = c;\n            _5073.x = _4137.x;\n            _5073.y = _4137.y;\n            _5073.z = _4137.z;\n            c = _5073;\n        }\n        else\n        {\n            float4 _4147 = c;\n            float3 _4150 = _4147.xyz + (_4122 * 0.0039215688593685626983642578125f).xxx;\n            float4 _5080 = _4147;\n            _5080.x = _4150.x;\n            _5080.y = _4150.y;\n            _5080.z = _4150.z;\n            c = _5080;\n        }\n        float4 _5085 = c;\n        _5085.w = clamp(_5085.w + ((_4122 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _5085.w)), 0.0f, 1.0f);\n        c = _5085;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3633 = float2(_1045_fx_rim_uv.x, 0.0f);\n    float4 _3637 = tex.SampleGrad(smp, fa_fx_p - _3633, fa_fx_ddx, fa_fx_ddy);\n    float _3638 = _3637.w;\n    float4 _3650 = tex.SampleGrad(smp, fa_fx_p + _3633, fa_fx_ddx, fa_fx_ddy);\n    float _3651 = _3650.w;\n    float2 _3659 = float2(0.0f, _1045_fx_rim_uv.y);\n    float4 _3663 = tex.SampleGrad(smp, fa_fx_p - _3659, fa_fx_ddx, fa_fx_ddy);\n    float _3664 = _3663.w;\n    float4 _3676 = tex.SampleGrad(smp, fa_fx_p + _3659, fa_fx_ddx, fa_fx_ddy);\n    float _3677 = _3676.w;\n    float _3692 = _3638 - _3651;\n    float _3695 = _3677 - _3664;\n    float _3705 = cos(params.y);\n    float _3707 = sin(params.y);\n    float2 _3733 = ((float2(_3705, _3707) * _3692) + ((float2(-_3707, _3705) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3695)) / max(length(float2(_3692, _3695)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _1045_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1045_light_pos[i].w < 0.0f)\n        {\n            to_l = _1045_light_pos[i].xy / max(length(_1045_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3779 = _1045_light_pos[i].xy - world_xy;\n            float _3782 = length(_3779);\n            att = pow(clamp(1.0f - (_3782 / max(_1045_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1045_light_color[i].w);\n            to_l = _3779 / max(_3782, 9.9999997473787516355514526367188e-05f).xx;\n            if (_1045_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _1045_light_shadow_v[i].x;\n                float param_1 = _1045_light_shadow_v[i].y;\n                float2 param_2 = -_3779;\n                float param_3 = _1045_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3779;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_1045_light_color[i].xyz * (att * max(dot(_3733, to_l), 0.0f)));\n    }\n    return (sum * _1045_fx_rim.xyz) * (a0 * (1.0f - min(min(_3638, _3651), min(_3664, _3677))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _1056 = (gl_FragCoord.xy - float2(_1045_fa_target.w, 0.0f)) * _1045_fa_target.xy;\n    float _1060 = _1056.y;\n    return float2(_1056.x, lerp(_1060, 1.0f - _1060, _1045_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1096 = base_mode < 0.5f;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0f;\n    }\n    QuadInput _4906 = { uv, color, world_xy, fa_screen_uv(), _1045_fa_time.x, base_mode, 0.0f.xxxx, _1108 };\n    return _4906;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _1128 = mask.Sample(mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f));\n    s.color.x = _1128.x;\n    s.color.y = _1128.y;\n    s.color.z = _1128.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _1160 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _1165;\n    if (fa_fx_glyph)\n    {\n        _1165 = _1160.x;\n    }\n    else\n    {\n        _1165 = _1160.w;\n    }\n    bool _1178 = p.x >= lo.x;\n    bool _1186;\n    if (_1178)\n    {\n        _1186 = p.y >= lo.y;\n    }\n    else\n    {\n        _1186 = _1178;\n    }\n    bool _1194;\n    if (_1186)\n    {\n        _1194 = p.x <= hi.x;\n    }\n    else\n    {\n        _1194 = _1186;\n    }\n    bool _1202;\n    if (_1194)\n    {\n        _1202 = p.y <= hi.y;\n    }\n    else\n    {\n        _1202 = _1194;\n    }\n    return _1202 ? _1165 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1427 = floor(p);\n    float2 _1430 = frac(p);\n    float2 _1439 = (_1430 * _1430) * (3.0f.xx - (_1430 * 2.0f));\n    float2 param = _1427;\n    float2 param_1 = _1427 + float2(1.0f, 0.0f);\n    float _1450 = _1439.x;\n    float2 param_2 = _1427 + float2(0.0f, 1.0f);\n    float2 param_3 = _1427 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1450), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1450), _1439.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _1211 = float((i % 3) - 1);\n    float2 d = float2(_1211, float((i / 3) - 1));\n    bool _1219 = _1211 != 0.0f;\n    bool _1225;\n    if (_1219)\n    {\n        _1225 = d.y != 0.0f;\n    }\n    else\n    {\n        _1225 = _1219;\n    }\n    if (_1225 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1255;\n    float _1307;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _1255 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1255 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1255;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1255) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1305 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1307 = min(m, _1305);\n            }\n            else\n            {\n                _1307 = max(m, _1305);\n            }\n            m = _1307;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1328 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1344 = (radius * float(k)) / _1328;\n        float _1351 = 1.0f - (float(k - 1) / _1328);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1344) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1351 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1328 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2498 = fa_fx_p - fa_fx_lo;\n    float2 _2503 = _2498 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2507 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2508 = fa_fx_lo - _2507;\n    float2 _2513 = fa_fx_hi + _2507;\n    bool _2519 = fa_fx_p.x >= _2508.x;\n    bool _2527;\n    if (_2519)\n    {\n        _2527 = fa_fx_p.y >= _2508.y;\n    }\n    else\n    {\n        _2527 = _2519;\n    }\n    bool _2535;\n    if (_2527)\n    {\n        _2535 = fa_fx_p.x <= _2513.x;\n    }\n    else\n    {\n        _2535 = _2527;\n    }\n    bool _2543;\n    if (_2535)\n    {\n        _2543 = fa_fx_p.y <= _2513.y;\n    }\n    else\n    {\n        _2543 = _2535;\n    }\n    bool inside = _2543;\n    bool _2545 = !_2543;\n    bool _2551;\n    if (_2545)\n    {\n        _2551 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2551 = _2545;\n    }\n    if (_2551)\n    {\n        float2 _2558 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2558;\n        bool _2563 = fa_fx_in(param);\n        bool _2572;\n        if (!_2563)\n        {\n            float2 param_1 = fa_fx_p + _2558;\n            _2572 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2572 = _2563;\n        }\n        inside = _2572;\n    }\n    float _2575;\n    if (inside)\n    {\n        _2575 = c.w;\n    }\n    else\n    {\n        _2575 = 0.0f;\n    }\n    float alpha = _2575;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2508;\n    float2 param_4 = _2513;\n    float _2592 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2498) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2635 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2642 = smoothstep(_2635, _2635 + 0.0199999995529651641845703125f, n);\n        float _2646 = _2635 + fa_fx_dis_b.x;\n        alpha *= _2642;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2666 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2666, (((1.0f - smoothstep(_2646, _2646 + 0.0199999995529651641845703125f, n)) * _2642) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2705 = ((dot(_2503 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2716 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2722 = smoothstep(_2716, _2716 + 0.0199999995529651641845703125f, _2705);\n        float _2726 = _2716 + fa_fx_burn_c.x;\n        alpha *= _2722;\n        float3 _2765 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2769 = scene_rgb(param_7);\n        float3 _2772 = lerp(_2765, _2769, ((((1.0f - smoothstep(_2726, _2726 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2705)) * _2722) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2772;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2777 = scene_rgb(param_8);\n        rgb = lerp(_2772, _2777, (((1.0f - smoothstep(_2726, _2726 + 0.0199999995529651641845703125f, _2705)) * _2722) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2798 = cos(fa_fx_grad_b.w);\n            float _2801 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2503 - 0.5f.xx, float2(_2798, _2801)) / ((abs(_2798) + abs(_2801)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2829 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2829, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2864 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2880 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2880 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2864))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2864), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2508;\n            float2 param_14 = _2513;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2938 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2938, ((_2592 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2957 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2957, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2990 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2995 = 0.5f * _2990;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _3013 = scene_rgb(param_21);\n            rgb = lerp(rgb, _3013, ((1.0f - smoothstep(0.0f, _2995, abs(((dot(_2503 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2990, 1.0f + _2995, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _3029 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3047 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _3051 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _3051;\n            float2 param_23 = _2508;\n            float2 param_24 = _2513;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3047; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _3051 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2508;\n                float2 param_29 = _2513;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3103 = ((s / (2.0f + float(_3047))) * fa_fx_shad_a.w) * _3029;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _3107 = scene_rgb(param_30);\n            acc = float4(_3107 * _3103, _3103);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2508;\n            float2 param_33 = _2513;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _3143 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _3029;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _3147 = scene_rgb(param_37);\n            acc = float4(_3147 * _3143, _3143) + (acc * (1.0f - _3143));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2508;\n            float2 param_40 = _2513;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _3192 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2592)) * fa_fx_outl_a.w) * _3029;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _3196 = scene_rgb(param_45);\n            acc = float4(_3196 * _3192, _3192) + (acc * (1.0f - _3192));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _3221 = acc;\n    float4 _3225 = float4(rgb * alpha, alpha) + (_3221 * (1.0f - alpha));\n    acc = _3225;\n    float3 _3229;\n    if (_3225.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _3229 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _3229 = rgb;\n    }\n    return float4(_3229, acc.w);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _200 = int(g0.w);\n    float2 _216 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _221 = int2(_216);\n    int2 _232 = min((_221 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _237 = _216 - float2(_221);\n    int2 _263 = int2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    float4 _295 = _237.x.xxxx;\n    return lerp(lerp(fa_fg_tex.Load(int3(_263 + _221, 0)), fa_fg_tex.Load(int3(_263 + int2(_232.x, _221.y), 0)), _295), lerp(fa_fg_tex.Load(int3(_263 + int2(_221.x, _232.y), 0)), fa_fg_tex.Load(int3(_263 + _232, 0)), _295), _237.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _341 = clamp(r, 0.0f, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0f + (((g0.z - 1.0f) * log(_341 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _371 = g0.z - 1.0f;\n    int _373 = int(clamp(floor(_346), 0.0f, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0f;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = clamp((_341 - _377) / max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_373 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _373 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _373;\n    float2 param_7 = s;\n    float4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _444 = _441.w;\n    float _448 = max(_444 - lo.w, 0.0f);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _456 = -_448;\n        _452 = (1.0f - exp(_456 * _415)) / (1.0f - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return float4(lerp(lo.xyz, _441.xyz, _452.xxx), exp(-lerp(lo.w, _444, _415)));\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4176 = fa_fx_v > 0.5f;\n    if (_4176)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4188 = params.x > 31.5f;\n    if (_4188)\n    {\n        mode -= 32.0f;\n    }\n    float _4196 = mode;\n    bool _4198 = _4196 > 15.5f;\n    if (_4198)\n    {\n        mode -= 16.0f;\n    }\n    float _4206 = mode;\n    bool _4208 = _4206 > 7.5f;\n    if (_4208)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4198)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_4198)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4266 = fa_fx_color();\n                float4 _4268 = _4266 * color;\n                float4 param_4 = _4268;\n                float param_5 = mode;\n                float _4275 = _4268.w;\n                frag_color = float4(lit_color(param_4, param_5), _4275);\n                if (_1045_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4275;\n                    float param_7 = mode;\n                    float4 _4291 = frag_color;\n                    float3 _4293 = _4291.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4293.x;\n                    frag_color.y = _4293.y;\n                    frag_color.z = _4293.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_4176)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4315 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4319 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4319 * _4315.xyz, color.w * _4315.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4351 = length(uv);\n                    float _4354 = fwidth(_4351);\n                    float _4355 = max(_4354, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4351) / _4355) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4351) / _4355) + 0.5f, 0.0f, 1.0f) * clamp(((_4351 - params.y) / _4355) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4395 = clamp(1.0f - _4351, 0.0f, 1.0f);\n                            cov = (_4395 * _4395) * (3.0f - (2.0f * _4395));\n                        }\n                    }\n                    float3 _4404;\n                    if (_4198)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4404 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4404 = color.xyz;\n                    }\n                    frag_color = float4(_4404, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_1045_fx_emit.w > 0.5f)\n    {\n        float3 e = _1045_fx_emit.xyz;\n        if (_1045_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _1045_fx_emit_uv.xy) + _1045_fx_emit_uv.zw, fa_fx_ddx * _1045_fx_emit_uv.xy, fa_fx_ddy * _1045_fx_emit_uv.xy).xyz;\n            float param_12 = _1045_fx_emit.w - 2.0f;\n            float3 _4468 = fa_tex_fix(param_11, param_12);\n            e *= _4468;\n        }\n        float4 _4472 = frag_color;\n        float3 _4474 = _4472.xyz + e;\n        frag_color.x = _4474.x;\n        frag_color.y = _4474.y;\n        frag_color.z = _4474.z;\n    }\n    float param_13 = mode;\n    QuadInput _4484 = fa_quad_input(param_13);\n    float4 _4886 = frag_color;\n    fa_inst_load();\n    QuadInput _4885 = { fa_fx_p, _4484.color, _4484.world_pos, _4484.screen_uv, _4484.time, _4484.mode, _4484.custom, _4484.life };\n    QuadInput param_14 = _4885;\n    QuadSurface _4888 = { _4886 };\n    QuadSurface param_15 = _4888;\n    fragment(param_14, param_15);\n    _4886 = param_15.color;\n    frag_color = param_15.color;\n    if (_4176)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4188)\n    {\n        float4 _4509 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4514 = scene_rgb(param_17);\n        float3 _4518 = lerp(_4509.xyz, _4514, color2.w.xxx);\n        frag_color.x = _4518.x;\n        frag_color.y = _4518.y;\n        frag_color.z = _4518.z;\n    }\n    if (_4208)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4541 = _1045_fog_col.w > 0.0f;\n    bool _4549;\n    if (!_4541)\n    {\n        _4549 = _1045_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4549 = _4541;\n    }\n    if (_4549)\n    {\n        float3 _4563 = float3(world_xy, world_z) - _1045_fog_eye.xyz;\n        float _4569 = dot(_4563, _1045_fog_c.xyz);\n        bool _4573 = _1045_fog_c.w > 0.5f;\n        float _4574;\n        if (_4573)\n        {\n            _4574 = _4569;\n        }\n        else\n        {\n            _4574 = length(_4563);\n        }\n        float _4586 = _4574 - _1045_fog_b.x;\n        if (_4586 > 0.0f)\n        {\n            float _4595 = _1045_fog_col.w * _4586;\n            float tau = _4595 * _4595;\n            if (_1045_fog_b.y > 0.0f)\n            {\n                float _4611;\n                if (_4573)\n                {\n                    _4611 = world_xy.y - (_1045_fog_c.y * _4569);\n                }\n                else\n                {\n                    _4611 = _1045_fog_eye.y;\n                }\n                float _4632 = lerp(_4611, world_xy.y, clamp(_1045_fog_b.x / _4574, 0.0f, 1.0f));\n                float _4636 = world_xy.y - _4632;\n                float _4641 = _4632 - _1045_fog_b.z;\n                float _4646 = world_xy.y - _1045_fog_b.z;\n                bool _4649 = _4641 <= 0.0f;\n                bool _4650 = !_4649;\n                bool _4656;\n                if (_4650)\n                {\n                    _4656 = _1045_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4656 = _4649;\n                }\n                float _4657;\n                if (_4656)\n                {\n                    _4657 = _1045_fog_b.y;\n                }\n                else\n                {\n                    _4657 = _1045_fog_b.y * exp(-min(_1045_fog_b.w * _4641, 80.0f));\n                }\n                bool _4684;\n                if (_4650)\n                {\n                    _4684 = _1045_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4684 = _4649;\n                }\n                float _4685;\n                if (_4684)\n                {\n                    _4685 = _1045_fog_b.y * _4641;\n                }\n                else\n                {\n                    _4685 = (_1045_fog_b.y * (1.0f - exp(-min(_1045_fog_b.w * _4641, 80.0f)))) / _1045_fog_b.w;\n                }\n                bool _4710 = _4646 <= 0.0f;\n                bool _4717;\n                if (!_4710)\n                {\n                    _4717 = _1045_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4717 = _4710;\n                }\n                float _4718;\n                if (_4717)\n                {\n                    _4718 = _1045_fog_b.y * _4646;\n                }\n                else\n                {\n                    _4718 = (_1045_fog_b.y * (1.0f - exp(-min(_1045_fog_b.w * _4646, 80.0f)))) / _1045_fog_b.w;\n                }\n                float _4745;\n                if (abs(_4636) < 0.001000000047497451305389404296875f)\n                {\n                    _4745 = _4657;\n                }\n                else\n                {\n                    _4745 = (_4718 - _4685) / _4636;\n                }\n                tau += (_4586 * max(_4745, 0.0f));\n            }\n            float4 _4768 = frag_color;\n            float3 _4776 = lerp(_4768.xyz, _1045_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4776.x;\n            frag_color.y = _4776.y;\n            frag_color.z = _4776.z;\n        }\n    }\n    if (_1045_fa_fg0.x > 0.0f)\n    {\n        float4 param_18 = _1045_fa_fg0;\n        float4 param_19 = _1045_fa_fg1;\n        float2 param_20 = (gl_FragCoord.xy - _1045_fa_fg_rect.xy) * _1045_fa_fg_rect.zw;\n        float param_21 = length(float3(world_xy, world_z) - _1045_fa_fg_eye.xyz);\n        float4 _4823 = fa_fog_read(param_18, param_19, param_20, param_21);\n        float3 _4828;\n        if (_1045_fa_fg_eye.w < 0.5f)\n        {\n            _4828 = _4823.xyz;\n        }\n        else\n        {\n            float3 _4837;\n            if (_1045_fa_fg_eye.w < 1.5f)\n            {\n                _4837 = 0.0f.xxx;\n            }\n            else\n            {\n                _4837 = (1.0f - _4823.w).xxx;\n            }\n            _4828 = _4837;\n        }\n        float4 _4847 = frag_color;\n        float3 _4853 = (_4847.xyz * _4823.w) + _4828;\n        frag_color.x = _4853.x;\n        frag_color.y = _4853.y;\n        frag_color.z = _4853.z;\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1045",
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
          },
          {
            "slot": 10,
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_weather : packoffset(c58);\n    float4 _131_fa_weather2 : packoffset(c59);\n    float4 _131_fa_target : packoffset(c60);\n    float4 _131_fx_emit : packoffset(c61);\n    float4 _131_fx_emit_uv : packoffset(c62);\n    float4 _131_fx_rim : packoffset(c63);\n    float4 _131_fx_rim_uv : packoffset(c64);\n    float4 _131_light_cookie[16] : packoffset(c65);\n    float4 _131_light_cookie_xf[16] : packoffset(c81);\n    float4 _131_fa_scene : packoffset(c97);\n    float4 _131_fa_world_uv[3] : packoffset(c98);\n    float4 _131_gi_xf : packoffset(c101);\n    float4 _131_gi_p : packoffset(c102);\n    float4 _131_fa_fg0 : packoffset(c103);\n    float4 _131_fa_fg1 : packoffset(c104);\n    float4 _131_fa_fg_rect : packoffset(c105);\n    float4 _131_fa_fg_eye : packoffset(c106);\n};\n\nTexture2D<float4> mask : register(t1);\nSamplerState mask_smp : register(s3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float fa_fx_v : TEXCOORD9;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131_fa_target.w, 0.0f)) * _131_fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, lerp(_149, 1.0f - _149, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5f;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0f;\n    }\n    QuadInput _332 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _204 };\n    return _332;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float4 _230 = mask.Sample(mask_smp, float2(0.4000000059604644775390625f, 0.0500000007450580596923828125f));\n    s.color.x = _230.x;\n    s.color.y = _230.y;\n    s.color.z = _230.z;\n}\n\nvoid frag_main()\n{\n    float4 _245 = tex.Sample(smp, uv);\n    float3 param = _245.xyz;\n    float param_1 = xform.y;\n    float3 _256 = fa_tex_fix(param, param_1);\n    frag_color = float4(_256, _245.w) * color;\n    float param_2 = 0.0f;\n    float4 _312 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _314 = { _312 };\n    QuadSurface param_4 = _314;\n    fragment(param_3, param_4);\n    _312 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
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
