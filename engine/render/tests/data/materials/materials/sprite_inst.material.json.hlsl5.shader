{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "hlsl5",
  "params": [
    "boost"
  ],
  "textures": [],
  "kind": "sprite",
  "instanced": [
    {
      "name": "shift",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "quad": {
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _107_view_proj : packoffset(c0);\n    float4 _107_cspace : packoffset(c4);\n    float4 _107_fa_time : packoffset(c5);\n    float4 _107_fa_weather : packoffset(c6);\n    float4 _107_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n    float4 fa_inst_d0 : TEXCOORD7;\n    float4 fa_inst_d1 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += shift;\n}\n\nvoid vert_main()\n{\n    float4 param = fa_inst_d0;\n    float4 param_1 = fa_inst_d1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n    float3 _211 = position;\n    float2 _212 = texcoord0;\n    float4 _213 = color0;\n    if (_107_cspace.x > 0.5f)\n    {\n        float3 param_3 = color0.xyz;\n        float3 _119 = fa_srgb_to_linear(param_3);\n        float4 _225 = _213;\n        _225.x = _119.x;\n        _225.y = _119.y;\n        _225.z = _119.z;\n        _213 = _225;\n    }\n    QuadVertex _220 = { _211, _212, _213 };\n    QuadVertex param_4 = _220;\n    vertex(param_4);\n    _211 = param_4.world_pos;\n    _212 = param_4.uv;\n    _213 = param_4.color;\n    gl_Position = mul(float4(param_4.world_pos, 1.0f), _107_view_proj);\n    uv = param_4.uv;\n    color = param_4.color;\n    xform = _107_cspace.xyz;\n    params = params0;\n    world_xy = param_4.world_pos.xy;\n    world_z = param_4.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _186 = mod(params0.x, 8.0f);\n    bool _189 = _186 < 0.5f;\n    bool _200;\n    if (!_189)\n    {\n        _200 = (_186 > 3.5f) && (_186 < 6.5f);\n    }\n    else\n    {\n        _200 = _189;\n    }\n    float _201;\n    if (_200)\n    {\n        _201 = shape_half0.y;\n    }\n    else\n    {\n        _201 = 0.0f;\n    }\n    fa_fx_v = _201;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _1059_lit : packoffset(c0);\n    float4 _1059_ambient : packoffset(c1);\n    float4 _1059_normal_uv : packoffset(c2);\n    float4 _1059_flat_ambient : packoffset(c3);\n    float4 _1059_light_map : packoffset(c4);\n    float4 _1059_light_pos[16] : packoffset(c5);\n    float4 _1059_light_color[16] : packoffset(c21);\n    float4 _1059_light_shadow_v[16] : packoffset(c37);\n    float4 _1059_fog_col : packoffset(c53);\n    float4 _1059_fog_b : packoffset(c54);\n    float4 _1059_fog_c : packoffset(c55);\n    float4 _1059_fog_eye : packoffset(c56);\n    float4 _1059_fa_time : packoffset(c57);\n    float4 _1059_fa_weather : packoffset(c58);\n    float4 _1059_fa_weather2 : packoffset(c59);\n    float4 _1059_fa_target : packoffset(c60);\n    float4 _1059_fx_emit : packoffset(c61);\n    float4 _1059_fx_emit_uv : packoffset(c62);\n    float4 _1059_fx_rim : packoffset(c63);\n    float4 _1059_fx_rim_uv : packoffset(c64);\n    float4 _1059_light_cookie[16] : packoffset(c65);\n    float4 _1059_light_cookie_xf[16] : packoffset(c81);\n    float4 _1059_fa_scene : packoffset(c97);\n    float4 _1059_fa_world_uv[3] : packoffset(c98);\n    float4 _1059_gi_xf : packoffset(c101);\n    float4 _1059_gi_p : packoffset(c102);\n    float4 _1059_fa_fg0 : packoffset(c103);\n    float4 _1059_fa_fg1 : packoffset(c104);\n    float4 _1059_fa_fg_rect : packoffset(c105);\n    float4 _1059_fa_fg_eye : packoffset(c106);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _1147_boost : packoffset(c0);\n    float _1147_fa_pad0 : packoffset(c0.y);\n    float _1147_fa_pad1 : packoffset(c0.z);\n    float _1147_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_fg_tex : register(t7);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> shadow_tex : register(t3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1432 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1442 = _1432 + dot(_1432, _1432.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1442.x + _1442.y) * _1442.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1527 = int(fa_fx_v + 0.5f);\n    int t = _1527;\n    int param = _1527;\n    float4 _1531 = fa_fx_texel(param);\n    float4 h0 = _1531;\n    fa_fx_glyph = _1531.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1557 = t;\n        int _1558 = _1557 + int(h0.x - 0.5f);\n        t = _1558;\n        int param_2 = _1558;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1566 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1571 = fa_fx_texel(param_4);\n    t += 3;\n    int _1578 = int(h0.x + 0.5f);\n    fa_fx_mask = _1578;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1571.xy;\n    float2 cell = gcell;\n    float2 _1592;\n    if (fa_fx_glyph)\n    {\n        _1592 = gframe.xy;\n    }\n    else\n    {\n        _1592 = _1566.xy;\n    }\n    float2 lo = _1592;\n    float2 _1603;\n    if (fa_fx_glyph)\n    {\n        _1603 = gframe.zw;\n    }\n    else\n    {\n        _1603 = _1566.zw;\n    }\n    float2 hi = _1603;\n    if (h0.y > 0.5f)\n    {\n        float2 _1619 = _1566.xy;\n        float2 _1622 = _1566.zw;\n        float2 _1626 = floor(((uv - _1619) / _1622) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1626;\n        float2 _1633 = _1619 + (_1626 * _1622);\n        lo = _1633;\n        hi = _1633 + _1571.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1578 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1578 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1578 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1578 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1578 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1578 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1578 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1578 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1780 = (_1578 & 256) != 0;\n    if (_1780)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1578 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1804 = (_1578 & 1024) != 0;\n    if (_1804)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1816 = (_1578 & 2048) != 0;\n    if (_1816)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1828 = (_1578 & 4096) != 0;\n    if (_1828)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1578 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1578 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1578 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1578 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1907 = (_1578 & 131072) != 0;\n    if (_1907)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1578 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1936 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1816)\n        {\n            float _1950 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1955 = (lo + hi) * 0.5f;\n            p = _1955 + ((p - _1955) * float2(1.0f / _1950, _1950));\n        }\n        if (_1907)\n        {\n            float _1975;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1975 = 1.0f - _1936.y;\n            }\n            else\n            {\n                _1975 = _1936.y;\n            }\n            float _1985 = clamp(_1975, 0.0f, 1.0f);\n            float2 _4985 = p;\n            _4985.x = _4985.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1985) * _1985) * fa_fx_upp.x);\n            p = _4985;\n        }\n        if (_1804)\n        {\n            float2 _2019 = (p - lo) / fa_fx_upp;\n            float _2024 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _2028 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_2019.y * _2024) + _2028), fa_fx_wave.y * sin((_2019.x * _2024) + _2028)) * fa_fx_upp);\n        }\n        if (_1780)\n        {\n            float _2073 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_2073, fa_fx_glitch.w);\n            float2 param_34 = float2(_2073 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4994 = p;\n                _4994.x = _4994.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4994;\n            }\n        }\n        if (_1828)\n        {\n            float2 _2122 = (p - lo) / fa_fx_upp;\n            float2 _2128 = (hi - lo) / fa_fx_upp;\n            float2 _2147 = lo + ((floor((floor(_2122 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _2150 = _2122.x;\n            bool _2151 = _2150 >= 0.0f;\n            bool _2157;\n            if (_2151)\n            {\n                _2157 = _2122.y >= 0.0f;\n            }\n            else\n            {\n                _2157 = _2151;\n            }\n            bool _2165;\n            if (_2157)\n            {\n                _2165 = _2150 <= _2128.x;\n            }\n            else\n            {\n                _2165 = _2157;\n            }\n            bool _2173;\n            if (_2165)\n            {\n                _2173 = _2122.y <= _2128.y;\n            }\n            else\n            {\n                _2173 = _2165;\n            }\n            float2 _2175;\n            if (_2173)\n            {\n                float2 _2181 = fa_fx_upp * 0.5f;\n                _2175 = clamp(_2147, lo + _2181, hi - _2181);\n            }\n            else\n            {\n                _2175 = _2147;\n            }\n            p = _2175;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _991 = fa_linear_to_srgb(param);\n        c = _991;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _999 = fa_srgb_to_linear(param_1);\n            c = _999;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _2197 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _2197.x);\n    }\n    float3 param = _2197.xyz;\n    float param_1 = xform.y;\n    float3 _2211 = fa_tex_fix(param, param_1);\n    return float4(_2211, _2197.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _2223 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _2229 = _2223.x;\n    bool _2231 = p.x >= (fa_fx_lo.x - _2229);\n    bool _2242;\n    if (_2231)\n    {\n        _2242 = p.y >= (fa_fx_lo.y - _2223.y);\n    }\n    else\n    {\n        _2242 = _2231;\n    }\n    bool _2253;\n    if (_2242)\n    {\n        _2253 = p.x <= (fa_fx_hi.x + _2229);\n    }\n    else\n    {\n        _2253 = _2242;\n    }\n    bool _2264;\n    if (_2253)\n    {\n        _2264 = p.y <= (fa_fx_hi.y + _2223.y);\n    }\n    else\n    {\n        _2264 = _2253;\n    }\n    return _2264;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _1036 = fa_srgb_to_linear(param);\n        c = _1036;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2278;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _2284 = fa_linear_to_srgb(param);\n            _2278 = _2284;\n        }\n        else\n        {\n            _2278 = c;\n        }\n        float3 res = c;\n        int _2297 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2297; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2321 = fa_fx_texel(param_2);\n            float3 param_3 = _2321.xyz;\n            float3 _2336 = scene_rgb(param_3);\n            res = lerp(res, _2336, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2278, fa_fx_texel(param_1).xyz))) * _2321.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _5010 = t;\n        _5010.w = 0.0f;\n        t = _5010;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2406 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2410 = fa_fx_p - _2406;\n        float2 param_2 = _2410;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2416 = fa_fx_p + _2406;\n        float2 param_3 = _2416;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2410;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _5012 = tr;\n            _5012.w = 0.0f;\n            tr = _5012;\n        }\n        float2 param_5 = _2416;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _5014 = tb;\n            _5014.w = 0.0f;\n            tb = _5014;\n        }\n        float _2445 = max(t.w, max(tr.w, tb.w));\n        float3 _2466;\n        if (_2445 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2466 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2445.xxx;\n        }\n        else\n        {\n            _2466 = t.xyz;\n        }\n        t = float4(_2466, _2445);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2489 = fa_fx_recolor(param_6);\n        float4 _5025 = t;\n        _5025.x = _2489.x;\n        _5025.y = _2489.y;\n        _5025.z = _2489.z;\n        t = _5025;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _1010 = tex.Sample(smp, p);\n    float3 param = _1010.xyz;\n    float param_1 = xform.y;\n    float3 _1020 = fa_tex_fix(param, param_1);\n    return float4(_1020, _1010.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2501;\n    if (fa_fx_v > 0.5f)\n    {\n        _2501 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2501 = tex_color(param);\n    }\n    return _2501;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3325 = (world_xy * _1059_gi_xf.xy) + _1059_gi_xf.zw;\n    float4 _3332 = fx_gi_tex.SampleLevel(light_smp, _3325, 0.0f);\n    float _3335 = _3325.x;\n    bool _3336 = _3335 >= 0.0f;\n    bool _3342;\n    if (_3336)\n    {\n        _3342 = _3325.y >= 0.0f;\n    }\n    else\n    {\n        _3342 = _3336;\n    }\n    bool _3348;\n    if (_3342)\n    {\n        _3348 = _3335 <= 1.0f;\n    }\n    else\n    {\n        _3348 = _3342;\n    }\n    bool _3354;\n    if (_3348)\n    {\n        _3354 = _3325.y <= 1.0f;\n    }\n    else\n    {\n        _3354 = _3348;\n    }\n    bool _3361;\n    if (_3354)\n    {\n        _3361 = _3332.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3361 = _3354;\n    }\n    float3 _3362;\n    if (_3361)\n    {\n        _3362 = (_3332.xyz / _3332.w.xxx) * _1059_gi_p.x;\n    }\n    else\n    {\n        _3362 = 0.0f.xxx;\n    }\n    return _3362;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _510 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_510.x * 255.0f) + 0.5f) * 256.0f) + floor((_510.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _607 = floor(tt);\n    float _617 = _607 - (1024.0f * floor(_607 * 0.0009765625f));\n    float _620 = _617 + 1.0f;\n    float i1 = _620;\n    if (_620 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _617;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _607);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _657 = length(d);\n    float result = 1.0f;\n    if (_657 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _668 = atan2(d.y, d.x);\n        float a = _668;\n        float _671;\n        if (_668 < 0.0f)\n        {\n            _671 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _671 = a;\n        }\n        a = _671;\n        float _681 = _671 * 162.9746551513671875f;\n        float _690 = min((size * 10.0f) / _657, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _715 = floor(_681 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _690));\n            float param = v;\n            float param_1 = _715 - (1024.0f * floor(_715 * 0.0009765625f));\n            float _729 = shadow_texel(param, param_1) * radius;\n            if (_729 < _657)\n            {\n                sum += _729;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _760 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _657)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _778 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _784 = 1.0f - (0.800000011920928955078125f * abs(_778));\n                float param_2 = v;\n                float param_3 = _681 + (_778 * _760);\n                float param_4 = _657;\n                float param_5 = radius;\n                acc += (_784 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _784;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _531 = length(d);\n    if (_531 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _542 = atan2(d.y, d.x);\n    float a = _542;\n    float _545;\n    if (_542 < 0.0f)\n    {\n        _545 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _545 = a;\n    }\n    a = _545;\n    float _557 = _545 * 162.9746551513671875f;\n    float _562 = min(floor(_557), 1023.0f);\n    float _569 = _562 + 1.0f;\n    float i1 = _569;\n    if (_569 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _562;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _531) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _531) + 0.5f, 0.0f, 1.0f), _557 - _562);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _864 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _868 = _864.x + 0.5f;\n    float2 c = float2(_868, 0.5f - _864.y);\n    bool _876 = _868 >= 0.0f;\n    bool _882;\n    if (_876)\n    {\n        _882 = c.x <= 1.0f;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y >= 0.0f;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    bool _894;\n    if (_888)\n    {\n        _894 = c.y <= 1.0f;\n    }\n    else\n    {\n        _894 = _888;\n    }\n    float2 _896 = c;\n    float2 _901 = clamp(_896, 0.001953125f.xx, 0.998046875f.xx);\n    c = _901;\n    return float3(cell.x + (_901.x * cell.w), cell.y + (_901.y * cell.z), float(_894));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_1059_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _1059_light_cookie[i];\n    float4 param_1 = _1059_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3299 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3299.xy, 0.0f);\n    return cookie_value(param_3) * _3299.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3384 = _1059_lit.y > 0.5f;\n    if (_3384)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _1059_normal_uv.xy) + _1059_normal_uv.zw, fa_fx_ddx * _1059_normal_uv.xy, fa_fx_ddy * _1059_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3420 = fa_tex_fix(param, param_1);\n        float3 _3423 = (_3420 * 2.0f) - 1.0f.xxx;\n        float _3430 = cos(params.y);\n        float _3432 = sin(params.y);\n        n = normalize(float3((float2(_3430, _3432) * _3423.x) + ((float2(-_3432, _3430) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3423.y), max(_3423.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3465 = !_3384;\n    bool _3471;\n    if (_3465)\n    {\n        _3471 = _1059_lit.z > 0.5f;\n    }\n    else\n    {\n        _3471 = _3465;\n    }\n    float3 _3474;\n    if (_3471)\n    {\n        _3474 = _1059_flat_ambient.xyz;\n    }\n    else\n    {\n        _3474 = _1059_ambient.xyz;\n    }\n    float3 total = _3474;\n    if (_1059_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3499;\n    if (_3471)\n    {\n        _3499 = _1059_lit.z < 1.5f;\n    }\n    else\n    {\n        _3499 = _3471;\n    }\n    if (_3499)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _1059_light_map.xy, 0.0f).xyz * _1059_light_map.z);\n    }\n    float3 l;\n    float _3625;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3536;\n        if (!_3471)\n        {\n            _3536 = float(i) >= _1059_lit.x;\n        }\n        else\n        {\n            _3536 = _3471;\n        }\n        if (_3536)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1059_light_pos[i].w < 0.0f)\n        {\n            l = _1059_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3562 = _1059_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3562) / max(_1059_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1059_light_color[i].w);\n            float3 _3581 = float3(_3562, _1059_light_pos[i].z);\n            l = _3581 / max(length(_3581), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_1059_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _1059_light_shadow_v[i].x;\n                float param_3 = _1059_light_shadow_v[i].y;\n                float2 param_4 = -_3562;\n                float param_5 = _1059_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3562;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3384)\n        {\n            _3625 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3625 = 1.0f;\n        }\n        total += (_1059_light_color[i].xyz * (att * _3625));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3884 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3888 = uv * _3884;\n    float _3894 = _3884.x;\n    float _3896 = _3884.y;\n    float _3898 = clamp(shape_rs.x, 0.0f, min(_3894, _3896));\n    float2 _3909 = (abs(_3888) - _3884) + _3898.xx;\n    float d = (length(max(_3909, 0.0f.xx)) + min(max(_3909.x, _3909.y), 0.0f)) - _3898;\n    float ax = params.y;\n    bool _3930 = params.y > 15.0f;\n    if (_3930)\n    {\n        ax -= 20.0f;\n    }\n    float _3941;\n    if (ax <= (-1.5f))\n    {\n        _3941 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3941 = 0.0f;\n    }\n    if (_3941 > 0.0f)\n    {\n        float _3955 = _3941 * 0.5f;\n        d = abs(d + _3955) - _3955;\n    }\n    float _3963 = fwidth(d);\n    float _3964 = max(_3963, 9.9999997473787516355514526367188e-05f);\n    float _3974 = clamp(0.5f - (d / max(shape_rs.y, _3964)), 0.0f, 1.0f);\n    float _3979;\n    if (shape_rs.y > _3964)\n    {\n        _3979 = (_3974 * _3974) * (3.0f - (2.0f * _3974));\n    }\n    else\n    {\n        _3979 = _3974;\n    }\n    float4 c = color;\n    bool _3999 = (_3941 <= 0.0f) && (ax > (-0.5f));\n    if (_3999)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _4013 = cos(ax);\n            float _4015 = sin(ax);\n            g = ((dot(_3888, float2(_4013, _4015)) / max((abs(_4013) * _3894) + (abs(_4015) * _3896), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3930)\n        {\n            float4 _4058 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _4058;\n            float3 param = _4058.xyz;\n            float param_1 = xform.y;\n            float3 _4065 = fa_tex_fix(param, param_1);\n            float4 _5090 = c;\n            _5090.x = _4065.x;\n            _5090.y = _4065.y;\n            _5090.z = _4065.z;\n            c = _5090;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _4077 = scene_rgb(param_2);\n            float4 _4102 = lerp(float4(color.xyz * color.w, color.w), float4(_4077 * color2.w, color2.w), g.xxxx);\n            float _4104 = _4102.w;\n            float3 _4106;\n            if (_4104 > 9.9999997473787516355514526367188e-06f)\n            {\n                _4106 = _4102.xyz / _4104.xxx;\n            }\n            else\n            {\n                _4106 = color.xyz;\n            }\n            c = float4(_4106, _4104);\n        }\n    }\n    float4 _5099 = c;\n    _5099.w = _5099.w * _3979;\n    c = _5099;\n    if (_3999 || (shape_rs.y > 0.0f))\n    {\n        float _4151 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1059_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _4160 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _4160 + (_4151 * 0.0039215688593685626983642578125f).xxx;\n            float3 _4166 = fa_srgb_to_linear(param_4);\n            float4 _5102 = c;\n            _5102.x = _4166.x;\n            _5102.y = _4166.y;\n            _5102.z = _4166.z;\n            c = _5102;\n        }\n        else\n        {\n            float4 _4176 = c;\n            float3 _4179 = _4176.xyz + (_4151 * 0.0039215688593685626983642578125f).xxx;\n            float4 _5109 = _4176;\n            _5109.x = _4179.x;\n            _5109.y = _4179.y;\n            _5109.z = _4179.z;\n            c = _5109;\n        }\n        float4 _5114 = c;\n        _5114.w = clamp(_5114.w + ((_4151 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _5114.w)), 0.0f, 1.0f);\n        c = _5114;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3662 = float2(_1059_fx_rim_uv.x, 0.0f);\n    float4 _3666 = tex.SampleGrad(smp, fa_fx_p - _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3667 = _3666.w;\n    float4 _3679 = tex.SampleGrad(smp, fa_fx_p + _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3680 = _3679.w;\n    float2 _3688 = float2(0.0f, _1059_fx_rim_uv.y);\n    float4 _3692 = tex.SampleGrad(smp, fa_fx_p - _3688, fa_fx_ddx, fa_fx_ddy);\n    float _3693 = _3692.w;\n    float4 _3705 = tex.SampleGrad(smp, fa_fx_p + _3688, fa_fx_ddx, fa_fx_ddy);\n    float _3706 = _3705.w;\n    float _3721 = _3667 - _3680;\n    float _3724 = _3706 - _3693;\n    float _3734 = cos(params.y);\n    float _3736 = sin(params.y);\n    float2 _3762 = ((float2(_3734, _3736) * _3721) + ((float2(-_3736, _3734) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3724)) / max(length(float2(_3721, _3724)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _1059_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1059_light_pos[i].w < 0.0f)\n        {\n            to_l = _1059_light_pos[i].xy / max(length(_1059_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3808 = _1059_light_pos[i].xy - world_xy;\n            float _3811 = length(_3808);\n            att = pow(clamp(1.0f - (_3811 / max(_1059_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1059_light_color[i].w);\n            to_l = _3808 / max(_3811, 9.9999997473787516355514526367188e-05f).xx;\n            if (_1059_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _1059_light_shadow_v[i].x;\n                float param_1 = _1059_light_shadow_v[i].y;\n                float2 param_2 = -_3808;\n                float param_3 = _1059_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3808;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_1059_light_color[i].xyz * (att * max(dot(_3762, to_l), 0.0f)));\n    }\n    return (sum * _1059_fx_rim.xyz) * (a0 * (1.0f - min(min(_3667, _3680), min(_3693, _3706))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _1070 = (gl_FragCoord.xy - float2(_1059_fa_target.w, 0.0f)) * _1059_fa_target.xy;\n    float _1074 = _1070.y;\n    return float2(_1070.x, lerp(_1074, 1.0f - _1074, _1059_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1110 = base_mode < 0.5f;\n    bool _1121;\n    if (!_1110)\n    {\n        _1121 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _1121 = _1110;\n    }\n    float _1122;\n    if (_1121)\n    {\n        _1122 = shape_half.x;\n    }\n    else\n    {\n        _1122 = 0.0f;\n    }\n    QuadInput _4935 = { uv, color, world_xy, fa_screen_uv(), _1059_fa_time.x, base_mode, 0.0f.xxxx, _1122 };\n    return _4935;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _1042 = scene_rgb(param);\n    return _1042;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _1150 = fa_scene_rgb(param) * _1147_boost;\n    s.color.x = _1150.x;\n    s.color.y = _1150.y;\n    s.color.z = _1150.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _1189 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _1194;\n    if (fa_fx_glyph)\n    {\n        _1194 = _1189.x;\n    }\n    else\n    {\n        _1194 = _1189.w;\n    }\n    bool _1207 = p.x >= lo.x;\n    bool _1215;\n    if (_1207)\n    {\n        _1215 = p.y >= lo.y;\n    }\n    else\n    {\n        _1215 = _1207;\n    }\n    bool _1223;\n    if (_1215)\n    {\n        _1223 = p.x <= hi.x;\n    }\n    else\n    {\n        _1223 = _1215;\n    }\n    bool _1231;\n    if (_1223)\n    {\n        _1231 = p.y <= hi.y;\n    }\n    else\n    {\n        _1231 = _1223;\n    }\n    return _1231 ? _1194 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1456 = floor(p);\n    float2 _1459 = frac(p);\n    float2 _1468 = (_1459 * _1459) * (3.0f.xx - (_1459 * 2.0f));\n    float2 param = _1456;\n    float2 param_1 = _1456 + float2(1.0f, 0.0f);\n    float _1479 = _1468.x;\n    float2 param_2 = _1456 + float2(0.0f, 1.0f);\n    float2 param_3 = _1456 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1479), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1479), _1468.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _1240 = float((i % 3) - 1);\n    float2 d = float2(_1240, float((i / 3) - 1));\n    bool _1248 = _1240 != 0.0f;\n    bool _1254;\n    if (_1248)\n    {\n        _1254 = d.y != 0.0f;\n    }\n    else\n    {\n        _1254 = _1248;\n    }\n    if (_1254 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1284;\n    float _1336;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _1284 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1284 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1284;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1284) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1334 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1336 = min(m, _1334);\n            }\n            else\n            {\n                _1336 = max(m, _1334);\n            }\n            m = _1336;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1357 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1373 = (radius * float(k)) / _1357;\n        float _1380 = 1.0f - (float(k - 1) / _1357);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1373) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1380 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1357 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2525 = fa_fx_p - fa_fx_lo;\n    float2 _2530 = _2525 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2534 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2535 = fa_fx_lo - _2534;\n    float2 _2540 = fa_fx_hi + _2534;\n    bool _2546 = fa_fx_p.x >= _2535.x;\n    bool _2554;\n    if (_2546)\n    {\n        _2554 = fa_fx_p.y >= _2535.y;\n    }\n    else\n    {\n        _2554 = _2546;\n    }\n    bool _2562;\n    if (_2554)\n    {\n        _2562 = fa_fx_p.x <= _2540.x;\n    }\n    else\n    {\n        _2562 = _2554;\n    }\n    bool _2570;\n    if (_2562)\n    {\n        _2570 = fa_fx_p.y <= _2540.y;\n    }\n    else\n    {\n        _2570 = _2562;\n    }\n    bool inside = _2570;\n    bool _2572 = !_2570;\n    bool _2578;\n    if (_2572)\n    {\n        _2578 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2578 = _2572;\n    }\n    if (_2578)\n    {\n        float2 _2585 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2585;\n        bool _2590 = fa_fx_in(param);\n        bool _2599;\n        if (!_2590)\n        {\n            float2 param_1 = fa_fx_p + _2585;\n            _2599 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2599 = _2590;\n        }\n        inside = _2599;\n    }\n    float _2602;\n    if (inside)\n    {\n        _2602 = c.w;\n    }\n    else\n    {\n        _2602 = 0.0f;\n    }\n    float alpha = _2602;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2535;\n    float2 param_4 = _2540;\n    float _2619 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2525) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2662 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2669 = smoothstep(_2662, _2662 + 0.0199999995529651641845703125f, n);\n        float _2673 = _2662 + fa_fx_dis_b.x;\n        alpha *= _2669;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2693 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2693, (((1.0f - smoothstep(_2673, _2673 + 0.0199999995529651641845703125f, n)) * _2669) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2732 = ((dot(_2530 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2743 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2749 = smoothstep(_2743, _2743 + 0.0199999995529651641845703125f, _2732);\n        float _2753 = _2743 + fa_fx_burn_c.x;\n        alpha *= _2749;\n        float3 _2793 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2797 = scene_rgb(param_7);\n        float3 _2800 = lerp(_2793, _2797, ((((1.0f - smoothstep(_2753, _2753 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2732)) * _2749) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2800;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2805 = scene_rgb(param_8);\n        rgb = lerp(_2800, _2805, (((1.0f - smoothstep(_2753, _2753 + 0.0199999995529651641845703125f, _2732)) * _2749) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2826 = cos(fa_fx_grad_b.w);\n            float _2829 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2530 - 0.5f.xx, float2(_2826, _2829)) / ((abs(_2826) + abs(_2829)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2857 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2857, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2892 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2908 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2908 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2892))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2892), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2535;\n            float2 param_14 = _2540;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2967 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2967, ((_2619 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2986 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2986, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3019 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _3024 = 0.5f * _3019;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _3042 = scene_rgb(param_21);\n            rgb = lerp(rgb, _3042, ((1.0f - smoothstep(0.0f, _3024, abs(((dot(_2530 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _3019, 1.0f + _3024, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _3058 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3076 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _3080 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _3080;\n            float2 param_23 = _2535;\n            float2 param_24 = _2540;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3076; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _3080 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2535;\n                float2 param_29 = _2540;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3132 = ((s / (2.0f + float(_3076))) * fa_fx_shad_a.w) * _3058;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _3136 = scene_rgb(param_30);\n            acc = float4(_3136 * _3132, _3132);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2535;\n            float2 param_33 = _2540;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _3172 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _3058;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _3176 = scene_rgb(param_37);\n            acc = float4(_3176 * _3172, _3172) + (acc * (1.0f - _3172));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2535;\n            float2 param_40 = _2540;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _3221 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2619)) * fa_fx_outl_a.w) * _3058;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _3225 = scene_rgb(param_45);\n            acc = float4(_3225 * _3221, _3221) + (acc * (1.0f - _3221));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _3250 = acc;\n    float4 _3254 = float4(rgb * alpha, alpha) + (_3250 * (1.0f - alpha));\n    acc = _3254;\n    float3 _3258;\n    if (_3254.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _3258 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _3258 = rgb;\n    }\n    return float4(_3258, acc.w);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _209 = int(g0.w);\n    float2 _225 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _230 = int2(_225);\n    int2 _241 = min((_230 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _246 = _225 - float2(_230);\n    int2 _272 = int2((k - ((k / _209) * _209)) * int(g0.x), ((k / _209) * int(g0.y)) + int(g1.w));\n    float4 _304 = _246.x.xxxx;\n    return lerp(lerp(fa_fg_tex.Load(int3(_272 + _230, 0)), fa_fg_tex.Load(int3(_272 + int2(_241.x, _230.y), 0)), _304), lerp(fa_fg_tex.Load(int3(_272 + int2(_230.x, _241.y), 0)), fa_fg_tex.Load(int3(_272 + _241, 0)), _304), _246.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _350 = clamp(r, 0.0f, g1.y);\n    float _355;\n    if (_350 < g1.x)\n    {\n        _355 = _350 / g1.x;\n    }\n    else\n    {\n        _355 = 1.0f + (((g0.z - 1.0f) * log(_350 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _380 = g0.z - 1.0f;\n    int _382 = int(clamp(floor(_355), 0.0f, _380));\n    float _386;\n    if (_382 == 0)\n    {\n        _386 = 0.0f;\n    }\n    else\n    {\n        _386 = g1.x * exp((g1.z * float(_382 - 1)) / _380);\n    }\n    float _424 = clamp((_350 - _386) / max((g1.x * exp((g1.z * float(_382)) / _380)) - _386, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_382 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _382 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _382;\n    float2 param_7 = s;\n    float4 _450 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _453 = _450.w;\n    float _457 = max(_453 - lo.w, 0.0f);\n    float _461;\n    if (_457 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _465 = -_457;\n        _461 = (1.0f - exp(_465 * _424)) / (1.0f - exp(_465));\n    }\n    else\n    {\n        _461 = _424;\n    }\n    return float4(lerp(lo.xyz, _450.xyz, _461.xxx), exp(-lerp(lo.w, _453, _424)));\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4205 = fa_fx_v > 0.5f;\n    if (_4205)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4217 = params.x > 31.5f;\n    if (_4217)\n    {\n        mode -= 32.0f;\n    }\n    float _4225 = mode;\n    bool _4227 = _4225 > 15.5f;\n    if (_4227)\n    {\n        mode -= 16.0f;\n    }\n    float _4235 = mode;\n    bool _4237 = _4235 > 7.5f;\n    if (_4237)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4227)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_4227)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4295 = fa_fx_color();\n                float4 _4297 = _4295 * color;\n                float4 param_4 = _4297;\n                float param_5 = mode;\n                float _4304 = _4297.w;\n                frag_color = float4(lit_color(param_4, param_5), _4304);\n                if (_1059_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4304;\n                    float param_7 = mode;\n                    float4 _4320 = frag_color;\n                    float3 _4322 = _4320.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4322.x;\n                    frag_color.y = _4322.y;\n                    frag_color.z = _4322.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_4205)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4344 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4348 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4348 * _4344.xyz, color.w * _4344.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4380 = length(uv);\n                    float _4383 = fwidth(_4380);\n                    float _4384 = max(_4383, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4380) / _4384) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4380) / _4384) + 0.5f, 0.0f, 1.0f) * clamp(((_4380 - params.y) / _4384) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4424 = clamp(1.0f - _4380, 0.0f, 1.0f);\n                            cov = (_4424 * _4424) * (3.0f - (2.0f * _4424));\n                        }\n                    }\n                    float3 _4433;\n                    if (_4227)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4433 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4433 = color.xyz;\n                    }\n                    frag_color = float4(_4433, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_1059_fx_emit.w > 0.5f)\n    {\n        float3 e = _1059_fx_emit.xyz;\n        if (_1059_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _1059_fx_emit_uv.xy) + _1059_fx_emit_uv.zw, fa_fx_ddx * _1059_fx_emit_uv.xy, fa_fx_ddy * _1059_fx_emit_uv.xy).xyz;\n            float param_12 = _1059_fx_emit.w - 2.0f;\n            float3 _4497 = fa_tex_fix(param_11, param_12);\n            e *= _4497;\n        }\n        float4 _4501 = frag_color;\n        float3 _4503 = _4501.xyz + e;\n        frag_color.x = _4503.x;\n        frag_color.y = _4503.y;\n        frag_color.z = _4503.z;\n    }\n    float param_13 = mode;\n    QuadInput _4513 = fa_quad_input(param_13);\n    float2 _4514 = fa_fx_p;\n    float4 _4915 = frag_color;\n    fa_inst_load();\n    QuadInput _4914 = { _4514, _4513.color, _4513.world_pos, _4513.screen_uv, _4513.time, _4513.mode, _4513.custom, _4513.life };\n    QuadInput param_14 = _4914;\n    QuadSurface _4917 = { _4915 };\n    QuadSurface param_15 = _4917;\n    fragment(param_14, param_15);\n    _4915 = param_15.color;\n    frag_color = param_15.color;\n    if (_4205)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4217)\n    {\n        float4 _4538 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4543 = scene_rgb(param_17);\n        float3 _4547 = lerp(_4538.xyz, _4543, color2.w.xxx);\n        frag_color.x = _4547.x;\n        frag_color.y = _4547.y;\n        frag_color.z = _4547.z;\n    }\n    if (_4237)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4570 = _1059_fog_col.w > 0.0f;\n    bool _4578;\n    if (!_4570)\n    {\n        _4578 = _1059_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4578 = _4570;\n    }\n    if (_4578)\n    {\n        float3 _4592 = float3(world_xy, world_z) - _1059_fog_eye.xyz;\n        float _4598 = dot(_4592, _1059_fog_c.xyz);\n        bool _4602 = _1059_fog_c.w > 0.5f;\n        float _4603;\n        if (_4602)\n        {\n            _4603 = _4598;\n        }\n        else\n        {\n            _4603 = length(_4592);\n        }\n        float _4615 = _4603 - _1059_fog_b.x;\n        if (_4615 > 0.0f)\n        {\n            float _4624 = _1059_fog_col.w * _4615;\n            float tau = _4624 * _4624;\n            if (_1059_fog_b.y > 0.0f)\n            {\n                float _4640;\n                if (_4602)\n                {\n                    _4640 = world_xy.y - (_1059_fog_c.y * _4598);\n                }\n                else\n                {\n                    _4640 = _1059_fog_eye.y;\n                }\n                float _4661 = lerp(_4640, world_xy.y, clamp(_1059_fog_b.x / _4603, 0.0f, 1.0f));\n                float _4665 = world_xy.y - _4661;\n                float _4670 = _4661 - _1059_fog_b.z;\n                float _4675 = world_xy.y - _1059_fog_b.z;\n                bool _4678 = _4670 <= 0.0f;\n                bool _4679 = !_4678;\n                bool _4685;\n                if (_4679)\n                {\n                    _4685 = _1059_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4685 = _4678;\n                }\n                float _4686;\n                if (_4685)\n                {\n                    _4686 = _1059_fog_b.y;\n                }\n                else\n                {\n                    _4686 = _1059_fog_b.y * exp(-min(_1059_fog_b.w * _4670, 80.0f));\n                }\n                bool _4713;\n                if (_4679)\n                {\n                    _4713 = _1059_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4713 = _4678;\n                }\n                float _4714;\n                if (_4713)\n                {\n                    _4714 = _1059_fog_b.y * _4670;\n                }\n                else\n                {\n                    _4714 = (_1059_fog_b.y * (1.0f - exp(-min(_1059_fog_b.w * _4670, 80.0f)))) / _1059_fog_b.w;\n                }\n                bool _4739 = _4675 <= 0.0f;\n                bool _4746;\n                if (!_4739)\n                {\n                    _4746 = _1059_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4746 = _4739;\n                }\n                float _4747;\n                if (_4746)\n                {\n                    _4747 = _1059_fog_b.y * _4675;\n                }\n                else\n                {\n                    _4747 = (_1059_fog_b.y * (1.0f - exp(-min(_1059_fog_b.w * _4675, 80.0f)))) / _1059_fog_b.w;\n                }\n                float _4774;\n                if (abs(_4665) < 0.001000000047497451305389404296875f)\n                {\n                    _4774 = _4686;\n                }\n                else\n                {\n                    _4774 = (_4747 - _4714) / _4665;\n                }\n                tau += (_4615 * max(_4774, 0.0f));\n            }\n            float4 _4797 = frag_color;\n            float3 _4805 = lerp(_4797.xyz, _1059_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4805.x;\n            frag_color.y = _4805.y;\n            frag_color.z = _4805.z;\n        }\n    }\n    if (_1059_fa_fg0.x > 0.0f)\n    {\n        float4 param_18 = _1059_fa_fg0;\n        float4 param_19 = _1059_fa_fg1;\n        float2 param_20 = (gl_FragCoord.xy - _1059_fa_fg_rect.xy) * _1059_fa_fg_rect.zw;\n        float param_21 = length(float3(world_xy, world_z) - _1059_fa_fg_eye.xyz);\n        float4 _4852 = fa_fog_read(param_18, param_19, param_20, param_21);\n        float3 _4857;\n        if (_1059_fa_fg_eye.w < 0.5f)\n        {\n            _4857 = _4852.xyz;\n        }\n        else\n        {\n            float3 _4866;\n            if (_1059_fa_fg_eye.w < 1.5f)\n            {\n                _4866 = 0.0f.xxx;\n            }\n            else\n            {\n                _4866 = (1.0f - _4852.w).xxx;\n            }\n            _4857 = _4866;\n        }\n        float4 _4876 = frag_color;\n        float3 _4882 = (_4876.xyz * _4852.w) + _4857;\n        frag_color.x = _4882.x;\n        frag_color.y = _4882.y;\n        frag_color.z = _4882.z;\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1059",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1147",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _164_lit : packoffset(c0);\n    float4 _164_ambient : packoffset(c1);\n    float4 _164_normal_uv : packoffset(c2);\n    float4 _164_flat_ambient : packoffset(c3);\n    float4 _164_light_map : packoffset(c4);\n    float4 _164_light_pos[16] : packoffset(c5);\n    float4 _164_light_color[16] : packoffset(c21);\n    float4 _164_light_shadow_v[16] : packoffset(c37);\n    float4 _164_fog_col : packoffset(c53);\n    float4 _164_fog_b : packoffset(c54);\n    float4 _164_fog_c : packoffset(c55);\n    float4 _164_fog_eye : packoffset(c56);\n    float4 _164_fa_time : packoffset(c57);\n    float4 _164_fa_weather : packoffset(c58);\n    float4 _164_fa_weather2 : packoffset(c59);\n    float4 _164_fa_target : packoffset(c60);\n    float4 _164_fx_emit : packoffset(c61);\n    float4 _164_fx_emit_uv : packoffset(c62);\n    float4 _164_fx_rim : packoffset(c63);\n    float4 _164_fx_rim_uv : packoffset(c64);\n    float4 _164_light_cookie[16] : packoffset(c65);\n    float4 _164_light_cookie_xf[16] : packoffset(c81);\n    float4 _164_fa_scene : packoffset(c97);\n    float4 _164_fa_world_uv[3] : packoffset(c98);\n    float4 _164_gi_xf : packoffset(c101);\n    float4 _164_gi_p : packoffset(c102);\n    float4 _164_fa_fg0 : packoffset(c103);\n    float4 _164_fa_fg1 : packoffset(c104);\n    float4 _164_fa_fg_rect : packoffset(c105);\n    float4 _164_fa_fg_eye : packoffset(c106);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _260_boost : packoffset(c0);\n    float _260_fa_pad0 : packoffset(c0.y);\n    float _260_fa_pad1 : packoffset(c0.z);\n    float _260_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _176 = (gl_FragCoord.xy - float2(_164_fa_target.w, 0.0f)) * _164_fa_target.xy;\n    float _181 = _176.y;\n    return float2(_176.x, lerp(_181, 1.0f - _181, _164_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _223 = base_mode < 0.5f;\n    bool _234;\n    if (!_223)\n    {\n        _234 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _234 = _223;\n    }\n    float _235;\n    if (_234)\n    {\n        _235 = shape_half.x;\n    }\n    else\n    {\n        _235 = 0.0f;\n    }\n    QuadInput _375 = { uv, color, world_xy, fa_screen_uv(), _164_fa_time.x, base_mode, 0.0f.xxxx, _235 };\n    return _375;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _263 = fa_scene_rgb(param) * _260_boost;\n    s.color.x = _263.x;\n    s.color.y = _263.y;\n    s.color.z = _263.z;\n}\n\nvoid frag_main()\n{\n    float4 _290 = tex.Sample(smp, uv);\n    float3 param = _290.xyz;\n    float param_1 = xform.y;\n    float3 _299 = fa_tex_fix(param, param_1);\n    frag_color = float4(_299, _290.w) * color;\n    float param_2 = 0.0f;\n    float4 _355 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _357 = { _355 };\n    QuadSurface param_4 = _357;\n    fragment(param_3, param_4);\n    _355 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_164",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_260",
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
