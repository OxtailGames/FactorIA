{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "f78722a69f0cd603ead2cf49f01dae5492ac6ea0d7c99a1cfbcdc1394eb0a5a7",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _767_lit : packoffset(c0);\n    float4 _767_ambient : packoffset(c1);\n    float4 _767_normal_uv : packoffset(c2);\n    float4 _767_flat_ambient : packoffset(c3);\n    float4 _767_light_map : packoffset(c4);\n    float4 _767_light_pos[16] : packoffset(c5);\n    float4 _767_light_color[16] : packoffset(c21);\n    float4 _767_light_shadow_v[16] : packoffset(c37);\n    float4 _767_fog_col : packoffset(c53);\n    float4 _767_fog_b : packoffset(c54);\n    float4 _767_fog_c : packoffset(c55);\n    float4 _767_fog_eye : packoffset(c56);\n    float4 _767_fa_time : packoffset(c57);\n    float4 _767_fa_weather : packoffset(c58);\n    float4 _767_fa_weather2 : packoffset(c59);\n    float4 _767_fa_target : packoffset(c60);\n    float4 _767_fx_emit : packoffset(c61);\n    float4 _767_fx_emit_uv : packoffset(c62);\n    float4 _767_fx_rim : packoffset(c63);\n    float4 _767_fx_rim_uv : packoffset(c64);\n    float4 _767_light_cookie[16] : packoffset(c65);\n    float4 _767_light_cookie_xf[16] : packoffset(c81);\n    float4 _767_fa_scene : packoffset(c97);\n    float4 _767_fa_world_uv[3] : packoffset(c98);\n    float4 _767_gi_xf : packoffset(c101);\n    float4 _767_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _852_boost : packoffset(c0);\n    float _852_fa_pad0 : packoffset(c0.y);\n    float _852_fa_pad1 : packoffset(c0.z);\n    float _852_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1138 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1148 = _1138 + dot(_1138, _1138.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1148.x + _1148.y) * _1148.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1233 = int(fa_fx_v + 0.5f);\n    int t = _1233;\n    int param = _1233;\n    float4 _1237 = fa_fx_texel(param);\n    float4 h0 = _1237;\n    fa_fx_glyph = _1237.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1264 = t;\n        int _1265 = _1264 + int(h0.x - 0.5f);\n        t = _1265;\n        int param_2 = _1265;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1273 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1278 = fa_fx_texel(param_4);\n    t += 3;\n    int _1285 = int(h0.x + 0.5f);\n    fa_fx_mask = _1285;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1278.xy;\n    float2 cell = gcell;\n    float2 _1299;\n    if (fa_fx_glyph)\n    {\n        _1299 = gframe.xy;\n    }\n    else\n    {\n        _1299 = _1273.xy;\n    }\n    float2 lo = _1299;\n    float2 _1310;\n    if (fa_fx_glyph)\n    {\n        _1310 = gframe.zw;\n    }\n    else\n    {\n        _1310 = _1273.zw;\n    }\n    float2 hi = _1310;\n    if (h0.y > 0.5f)\n    {\n        float2 _1326 = _1273.xy;\n        float2 _1329 = _1273.zw;\n        float2 _1333 = floor(((uv - _1326) / _1329) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1333;\n        float2 _1340 = _1326 + (_1333 * _1329);\n        lo = _1340;\n        hi = _1340 + _1278.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1285 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1285 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1285 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1285 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1285 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1285 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1285 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1285 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1487 = (_1285 & 256) != 0;\n    if (_1487)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1285 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1511 = (_1285 & 1024) != 0;\n    if (_1511)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1523 = (_1285 & 2048) != 0;\n    if (_1523)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1535 = (_1285 & 4096) != 0;\n    if (_1535)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1285 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1285 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1285 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1285 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1614 = (_1285 & 131072) != 0;\n    if (_1614)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1285 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1643 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1523)\n        {\n            float _1657 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1662 = (lo + hi) * 0.5f;\n            p = _1662 + ((p - _1662) * float2(1.0f / _1657, _1657));\n        }\n        if (_1614)\n        {\n            float _1682;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1682 = 1.0f - _1643.y;\n            }\n            else\n            {\n                _1682 = _1643.y;\n            }\n            float _1692 = clamp(_1682, 0.0f, 1.0f);\n            float2 _4598 = p;\n            _4598.x = _4598.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1692) * _1692) * fa_fx_upp.x);\n            p = _4598;\n        }\n        if (_1511)\n        {\n            float2 _1726 = (p - lo) / fa_fx_upp;\n            float _1731 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1735 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1726.y * _1731) + _1735), fa_fx_wave.y * sin((_1726.x * _1731) + _1735)) * fa_fx_upp);\n        }\n        if (_1487)\n        {\n            float _1780 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1780, fa_fx_glitch.w);\n            float2 param_34 = float2(_1780 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4607 = p;\n                _4607.x = _4607.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4607;\n            }\n        }\n        if (_1535)\n        {\n            float2 _1829 = (p - lo) / fa_fx_upp;\n            float2 _1835 = (hi - lo) / fa_fx_upp;\n            float2 _1854 = lo + ((floor((floor(_1829 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1857 = _1829.x;\n            bool _1858 = _1857 >= 0.0f;\n            bool _1864;\n            if (_1858)\n            {\n                _1864 = _1829.y >= 0.0f;\n            }\n            else\n            {\n                _1864 = _1858;\n            }\n            bool _1872;\n            if (_1864)\n            {\n                _1872 = _1857 <= _1835.x;\n            }\n            else\n            {\n                _1872 = _1864;\n            }\n            bool _1880;\n            if (_1872)\n            {\n                _1880 = _1829.y <= _1835.y;\n            }\n            else\n            {\n                _1880 = _1872;\n            }\n            float2 _1882;\n            if (_1880)\n            {\n                float2 _1888 = fa_fx_upp * 0.5f;\n                _1882 = clamp(_1854, lo + _1888, hi - _1888);\n            }\n            else\n            {\n                _1882 = _1854;\n            }\n            p = _1882;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _699 = fa_linear_to_srgb(param);\n        c = _699;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _707 = fa_srgb_to_linear(param_1);\n            c = _707;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1904 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1904.x);\n    }\n    float3 param = _1904.xyz;\n    float param_1 = xform.y;\n    float3 _1918 = fa_tex_fix(param, param_1);\n    return float4(_1918, _1904.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1930 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1936 = _1930.x;\n    bool _1938 = p.x >= (fa_fx_lo.x - _1936);\n    bool _1949;\n    if (_1938)\n    {\n        _1949 = p.y >= (fa_fx_lo.y - _1930.y);\n    }\n    else\n    {\n        _1949 = _1938;\n    }\n    bool _1960;\n    if (_1949)\n    {\n        _1960 = p.x <= (fa_fx_hi.x + _1936);\n    }\n    else\n    {\n        _1960 = _1949;\n    }\n    bool _1971;\n    if (_1960)\n    {\n        _1971 = p.y <= (fa_fx_hi.y + _1930.y);\n    }\n    else\n    {\n        _1971 = _1960;\n    }\n    return _1971;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _744 = fa_srgb_to_linear(param);\n        c = _744;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1985;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1991 = fa_linear_to_srgb(param);\n            _1985 = _1991;\n        }\n        else\n        {\n            _1985 = c;\n        }\n        float3 res = c;\n        int _2004 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2004; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2028 = fa_fx_texel(param_2);\n            float3 param_3 = _2028.xyz;\n            float3 _2043 = scene_rgb(param_3);\n            res = lerp(res, _2043, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1985, fa_fx_texel(param_1).xyz))) * _2028.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4623 = t;\n        _4623.w = 0.0f;\n        t = _4623;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2113 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2117 = fa_fx_p - _2113;\n        float2 param_2 = _2117;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2123 = fa_fx_p + _2113;\n        float2 param_3 = _2123;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2117;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4625 = tr;\n            _4625.w = 0.0f;\n            tr = _4625;\n        }\n        float2 param_5 = _2123;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4627 = tb;\n            _4627.w = 0.0f;\n            tb = _4627;\n        }\n        float _2152 = max(t.w, max(tr.w, tb.w));\n        float3 _2173;\n        if (_2152 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2173 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2152.xxx;\n        }\n        else\n        {\n            _2173 = t.xyz;\n        }\n        t = float4(_2173, _2152);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2196 = fa_fx_recolor(param_6);\n        float4 _4638 = t;\n        _4638.x = _2196.x;\n        _4638.y = _2196.y;\n        _4638.z = _2196.z;\n        t = _4638;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _718 = tex.Sample(smp, p);\n    float3 param = _718.xyz;\n    float param_1 = xform.y;\n    float3 _728 = fa_tex_fix(param, param_1);\n    return float4(_728, _718.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2208;\n    if (fa_fx_v > 0.5f)\n    {\n        _2208 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2208 = tex_color(param);\n    }\n    return _2208;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3032 = (world_xy * _767_gi_xf.xy) + _767_gi_xf.zw;\n    float4 _3039 = fx_gi_tex.SampleLevel(light_smp, _3032, 0.0f);\n    float _3042 = _3032.x;\n    bool _3043 = _3042 >= 0.0f;\n    bool _3049;\n    if (_3043)\n    {\n        _3049 = _3032.y >= 0.0f;\n    }\n    else\n    {\n        _3049 = _3043;\n    }\n    bool _3055;\n    if (_3049)\n    {\n        _3055 = _3042 <= 1.0f;\n    }\n    else\n    {\n        _3055 = _3049;\n    }\n    bool _3061;\n    if (_3055)\n    {\n        _3061 = _3032.y <= 1.0f;\n    }\n    else\n    {\n        _3061 = _3055;\n    }\n    bool _3068;\n    if (_3061)\n    {\n        _3068 = _3039.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3068 = _3061;\n    }\n    float3 _3069;\n    if (_3068)\n    {\n        _3069 = (_3039.xyz / _3039.w.xxx) * _767_gi_p.x;\n    }\n    else\n    {\n        _3069 = 0.0f.xxx;\n    }\n    return _3069;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _209 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_209.x * 255.0f) + 0.5f) * 256.0f) + floor((_209.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _311 = floor(tt);\n    float _321 = _311 - (1024.0f * floor(_311 * 0.0009765625f));\n    float _324 = _321 + 1.0f;\n    float i1 = _324;\n    if (_324 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _321;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _311);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _361 = length(d);\n    float result = 1.0f;\n    if (_361 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _372 = atan2(d.y, d.x);\n        float a = _372;\n        float _375;\n        if (_372 < 0.0f)\n        {\n            _375 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _375 = a;\n        }\n        a = _375;\n        float _385 = _375 * 162.9746551513671875f;\n        float _394 = min((size * 10.0f) / _361, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _420 = floor(_385 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _394));\n            float param = v;\n            float param_1 = _420 - (1024.0f * floor(_420 * 0.0009765625f));\n            float _434 = shadow_texel(param, param_1) * radius;\n            if (_434 < _361)\n            {\n                sum += _434;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _466 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _361)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _484 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _490 = 1.0f - (0.800000011920928955078125f * abs(_484));\n                float param_2 = v;\n                float param_3 = _385 + (_484 * _466);\n                float param_4 = _361;\n                float param_5 = radius;\n                acc += (_490 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _490;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _233 = length(d);\n    if (_233 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _246 = atan2(d.y, d.x);\n    float a = _246;\n    float _249;\n    if (_246 < 0.0f)\n    {\n        _249 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _249 = a;\n    }\n    a = _249;\n    float _261 = _249 * 162.9746551513671875f;\n    float _266 = min(floor(_261), 1023.0f);\n    float _273 = _266 + 1.0f;\n    float i1 = _273;\n    if (_273 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _266;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _233) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _233) + 0.5f, 0.0f, 1.0f), _261 - _266);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _571 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _575 = _571.x + 0.5f;\n    float2 c = float2(_575, 0.5f - _571.y);\n    bool _583 = _575 >= 0.0f;\n    bool _589;\n    if (_583)\n    {\n        _589 = c.x <= 1.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y >= 0.0f;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    bool _601;\n    if (_595)\n    {\n        _601 = c.y <= 1.0f;\n    }\n    else\n    {\n        _601 = _595;\n    }\n    float2 _603 = c;\n    float2 _608 = clamp(_603, 0.001953125f.xx, 0.998046875f.xx);\n    c = _608;\n    return float3(cell.x + (_608.x * cell.w), cell.y + (_608.y * cell.z), float(_601));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_767_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _767_light_cookie[i];\n    float4 param_1 = _767_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3006 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3006.xy, 0.0f);\n    return cookie_value(param_3) * _3006.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3091 = _767_lit.y > 0.5f;\n    if (_3091)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _767_normal_uv.xy) + _767_normal_uv.zw, fa_fx_ddx * _767_normal_uv.xy, fa_fx_ddy * _767_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3127 = fa_tex_fix(param, param_1);\n        float3 _3130 = (_3127 * 2.0f) - 1.0f.xxx;\n        float _3137 = cos(params.y);\n        float _3139 = sin(params.y);\n        n = normalize(float3((float2(_3137, _3139) * _3130.x) + ((float2(-_3139, _3137) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3130.y), max(_3130.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3172 = !_3091;\n    bool _3178;\n    if (_3172)\n    {\n        _3178 = _767_lit.z > 0.5f;\n    }\n    else\n    {\n        _3178 = _3172;\n    }\n    float3 _3181;\n    if (_3178)\n    {\n        _3181 = _767_flat_ambient.xyz;\n    }\n    else\n    {\n        _3181 = _767_ambient.xyz;\n    }\n    float3 total = _3181;\n    if (_767_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3206;\n    if (_3178)\n    {\n        _3206 = _767_lit.z < 1.5f;\n    }\n    else\n    {\n        _3206 = _3178;\n    }\n    if (_3206)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _767_light_map.xy, 0.0f).xyz * _767_light_map.z);\n    }\n    float3 l;\n    float _3332;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3243;\n        if (!_3178)\n        {\n            _3243 = float(i) >= _767_lit.x;\n        }\n        else\n        {\n            _3243 = _3178;\n        }\n        if (_3243)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_767_light_pos[i].w < 0.0f)\n        {\n            l = _767_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3269 = _767_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3269) / max(_767_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _767_light_color[i].w);\n            float3 _3288 = float3(_3269, _767_light_pos[i].z);\n            l = _3288 / max(length(_3288), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_767_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _767_light_shadow_v[i].x;\n                float param_3 = _767_light_shadow_v[i].y;\n                float2 param_4 = -_3269;\n                float param_5 = _767_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3269;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3091)\n        {\n            _3332 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3332 = 1.0f;\n        }\n        total += (_767_light_color[i].xyz * (att * _3332));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3591 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3595 = uv * _3591;\n    float _3601 = _3591.x;\n    float _3603 = _3591.y;\n    float _3605 = clamp(shape_rs.x, 0.0f, min(_3601, _3603));\n    float2 _3616 = (abs(_3595) - _3591) + _3605.xx;\n    float d = (length(max(_3616, 0.0f.xx)) + min(max(_3616.x, _3616.y), 0.0f)) - _3605;\n    float ax = params.y;\n    bool _3637 = params.y > 15.0f;\n    if (_3637)\n    {\n        ax -= 20.0f;\n    }\n    float _3648;\n    if (ax <= (-1.5f))\n    {\n        _3648 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3648 = 0.0f;\n    }\n    if (_3648 > 0.0f)\n    {\n        float _3662 = _3648 * 0.5f;\n        d = abs(d + _3662) - _3662;\n    }\n    float _3670 = fwidth(d);\n    float _3671 = max(_3670, 9.9999997473787516355514526367188e-05f);\n    float _3681 = clamp(0.5f - (d / max(shape_rs.y, _3671)), 0.0f, 1.0f);\n    float _3686;\n    if (shape_rs.y > _3671)\n    {\n        _3686 = (_3681 * _3681) * (3.0f - (2.0f * _3681));\n    }\n    else\n    {\n        _3686 = _3681;\n    }\n    float4 c = color;\n    bool _3706 = (_3648 <= 0.0f) && (ax > (-0.5f));\n    if (_3706)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3720 = cos(ax);\n            float _3722 = sin(ax);\n            g = ((dot(_3595, float2(_3720, _3722)) / max((abs(_3720) * _3601) + (abs(_3722) * _3603), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3637)\n        {\n            float4 _3765 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3765;\n            float3 param = _3765.xyz;\n            float param_1 = xform.y;\n            float3 _3772 = fa_tex_fix(param, param_1);\n            float4 _4703 = c;\n            _4703.x = _3772.x;\n            _4703.y = _3772.y;\n            _4703.z = _3772.z;\n            c = _4703;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3784 = scene_rgb(param_2);\n            float4 _3809 = lerp(float4(color.xyz * color.w, color.w), float4(_3784 * color2.w, color2.w), g.xxxx);\n            float _3811 = _3809.w;\n            float3 _3813;\n            if (_3811 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3813 = _3809.xyz / _3811.xxx;\n            }\n            else\n            {\n                _3813 = color.xyz;\n            }\n            c = float4(_3813, _3811);\n        }\n    }\n    float4 _4712 = c;\n    _4712.w = _4712.w * _3686;\n    c = _4712;\n    if (_3706 || (shape_rs.y > 0.0f))\n    {\n        float _3854 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3863 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3863 + (_3854 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3869 = fa_srgb_to_linear(param_4);\n            float4 _4715 = c;\n            _4715.x = _3869.x;\n            _4715.y = _3869.y;\n            _4715.z = _3869.z;\n            c = _4715;\n        }\n        else\n        {\n            float4 _3879 = c;\n            float3 _3882 = _3879.xyz + (_3854 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4722 = _3879;\n            _4722.x = _3882.x;\n            _4722.y = _3882.y;\n            _4722.z = _3882.z;\n            c = _4722;\n        }\n        float4 _4727 = c;\n        _4727.w = clamp(_4727.w + ((_3854 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4727.w)), 0.0f, 1.0f);\n        c = _4727;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3369 = float2(_767_fx_rim_uv.x, 0.0f);\n    float4 _3373 = tex.SampleGrad(smp, fa_fx_p - _3369, fa_fx_ddx, fa_fx_ddy);\n    float _3374 = _3373.w;\n    float4 _3386 = tex.SampleGrad(smp, fa_fx_p + _3369, fa_fx_ddx, fa_fx_ddy);\n    float _3387 = _3386.w;\n    float2 _3395 = float2(0.0f, _767_fx_rim_uv.y);\n    float4 _3399 = tex.SampleGrad(smp, fa_fx_p - _3395, fa_fx_ddx, fa_fx_ddy);\n    float _3400 = _3399.w;\n    float4 _3412 = tex.SampleGrad(smp, fa_fx_p + _3395, fa_fx_ddx, fa_fx_ddy);\n    float _3413 = _3412.w;\n    float _3428 = _3374 - _3387;\n    float _3431 = _3413 - _3400;\n    float _3441 = cos(params.y);\n    float _3443 = sin(params.y);\n    float2 _3469 = ((float2(_3441, _3443) * _3428) + ((float2(-_3443, _3441) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3431)) / max(length(float2(_3428, _3431)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _767_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_767_light_pos[i].w < 0.0f)\n        {\n            to_l = _767_light_pos[i].xy / max(length(_767_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3515 = _767_light_pos[i].xy - world_xy;\n            float _3518 = length(_3515);\n            att = pow(clamp(1.0f - (_3518 / max(_767_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _767_light_color[i].w);\n            to_l = _3515 / max(_3518, 9.9999997473787516355514526367188e-05f).xx;\n            if (_767_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _767_light_shadow_v[i].x;\n                float param_1 = _767_light_shadow_v[i].y;\n                float2 param_2 = -_3515;\n                float param_3 = _767_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3515;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_767_light_color[i].xyz * (att * max(dot(_3469, to_l), 0.0f)));\n    }\n    return (sum * _767_fx_rim.xyz) * (a0 * (1.0f - min(min(_3374, _3387), min(_3400, _3413))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _773 = gl_FragCoord.xy * _767_fa_target.xy;\n    float _777 = _773.y;\n    return float2(_773.x, lerp(_777, 1.0f - _777, _767_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _815 = base_mode < 0.5f;\n    bool _826;\n    if (!_815)\n    {\n        _826 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _826 = _815;\n    }\n    float _827;\n    if (_826)\n    {\n        _827 = shape_half.x;\n    }\n    else\n    {\n        _827 = 0.0f;\n    }\n    QuadInput _4561 = { uv, color, world_xy, fa_screen_uv(), _767_fa_time.x, base_mode, 0.0f.xxxx, _827 };\n    return _4561;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _750 = scene_rgb(param);\n    return _750;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _855 = fa_scene_rgb(param) * _852_boost;\n    s.color.x = _855.x;\n    s.color.y = _855.y;\n    s.color.z = _855.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _895 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _900;\n    if (fa_fx_glyph)\n    {\n        _900 = _895.x;\n    }\n    else\n    {\n        _900 = _895.w;\n    }\n    bool _913 = p.x >= lo.x;\n    bool _921;\n    if (_913)\n    {\n        _921 = p.y >= lo.y;\n    }\n    else\n    {\n        _921 = _913;\n    }\n    bool _929;\n    if (_921)\n    {\n        _929 = p.x <= hi.x;\n    }\n    else\n    {\n        _929 = _921;\n    }\n    bool _937;\n    if (_929)\n    {\n        _937 = p.y <= hi.y;\n    }\n    else\n    {\n        _937 = _929;\n    }\n    return _937 ? _900 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1162 = floor(p);\n    float2 _1165 = frac(p);\n    float2 _1174 = (_1165 * _1165) * (3.0f.xx - (_1165 * 2.0f));\n    float2 param = _1162;\n    float2 param_1 = _1162 + float2(1.0f, 0.0f);\n    float _1185 = _1174.x;\n    float2 param_2 = _1162 + float2(0.0f, 1.0f);\n    float2 param_3 = _1162 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1185), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1185), _1174.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _946 = float((i % 3) - 1);\n    float2 d = float2(_946, float((i / 3) - 1));\n    bool _954 = _946 != 0.0f;\n    bool _960;\n    if (_954)\n    {\n        _960 = d.y != 0.0f;\n    }\n    else\n    {\n        _960 = _954;\n    }\n    if (_960 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _990;\n    float _1042;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _990 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _990 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _990;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _990) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1040 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1042 = min(m, _1040);\n            }\n            else\n            {\n                _1042 = max(m, _1040);\n            }\n            m = _1042;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1063 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1079 = (radius * float(k)) / _1063;\n        float _1086 = 1.0f - (float(k - 1) / _1063);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1079) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1086 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1063 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2232 = fa_fx_p - fa_fx_lo;\n    float2 _2237 = _2232 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2241 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2242 = fa_fx_lo - _2241;\n    float2 _2247 = fa_fx_hi + _2241;\n    bool _2253 = fa_fx_p.x >= _2242.x;\n    bool _2261;\n    if (_2253)\n    {\n        _2261 = fa_fx_p.y >= _2242.y;\n    }\n    else\n    {\n        _2261 = _2253;\n    }\n    bool _2269;\n    if (_2261)\n    {\n        _2269 = fa_fx_p.x <= _2247.x;\n    }\n    else\n    {\n        _2269 = _2261;\n    }\n    bool _2277;\n    if (_2269)\n    {\n        _2277 = fa_fx_p.y <= _2247.y;\n    }\n    else\n    {\n        _2277 = _2269;\n    }\n    bool inside = _2277;\n    bool _2279 = !_2277;\n    bool _2285;\n    if (_2279)\n    {\n        _2285 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2285 = _2279;\n    }\n    if (_2285)\n    {\n        float2 _2292 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2292;\n        bool _2297 = fa_fx_in(param);\n        bool _2306;\n        if (!_2297)\n        {\n            float2 param_1 = fa_fx_p + _2292;\n            _2306 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2306 = _2297;\n        }\n        inside = _2306;\n    }\n    float _2309;\n    if (inside)\n    {\n        _2309 = c.w;\n    }\n    else\n    {\n        _2309 = 0.0f;\n    }\n    float alpha = _2309;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2242;\n    float2 param_4 = _2247;\n    float _2326 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2232) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2369 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2376 = smoothstep(_2369, _2369 + 0.0199999995529651641845703125f, n);\n        float _2380 = _2369 + fa_fx_dis_b.x;\n        alpha *= _2376;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2400 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2400, (((1.0f - smoothstep(_2380, _2380 + 0.0199999995529651641845703125f, n)) * _2376) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2439 = ((dot(_2237 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2450 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2456 = smoothstep(_2450, _2450 + 0.0199999995529651641845703125f, _2439);\n        float _2460 = _2450 + fa_fx_burn_c.x;\n        alpha *= _2456;\n        float3 _2500 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2504 = scene_rgb(param_7);\n        float3 _2507 = lerp(_2500, _2504, ((((1.0f - smoothstep(_2460, _2460 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2439)) * _2456) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2507;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2512 = scene_rgb(param_8);\n        rgb = lerp(_2507, _2512, (((1.0f - smoothstep(_2460, _2460 + 0.0199999995529651641845703125f, _2439)) * _2456) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2533 = cos(fa_fx_grad_b.w);\n            float _2536 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2237 - 0.5f.xx, float2(_2533, _2536)) / ((abs(_2533) + abs(_2536)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2564 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2564, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2599 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2615 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2615 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2599))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2599), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2242;\n            float2 param_14 = _2247;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2674 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2674, ((_2326 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2693 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2693, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2726 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2731 = 0.5f * _2726;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2749 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2749, ((1.0f - smoothstep(0.0f, _2731, abs(((dot(_2237 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2726, 1.0f + _2731, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2765 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2783 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2787 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2787;\n            float2 param_23 = _2242;\n            float2 param_24 = _2247;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2783; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2787 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2242;\n                float2 param_29 = _2247;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2839 = ((s / (2.0f + float(_2783))) * fa_fx_shad_a.w) * _2765;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2843 = scene_rgb(param_30);\n            acc = float4(_2843 * _2839, _2839);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2242;\n            float2 param_33 = _2247;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2879 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2765;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2883 = scene_rgb(param_37);\n            acc = float4(_2883 * _2879, _2879) + (acc * (1.0f - _2879));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2242;\n            float2 param_40 = _2247;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2928 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2326)) * fa_fx_outl_a.w) * _2765;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2932 = scene_rgb(param_45);\n            acc = float4(_2932 * _2928, _2928) + (acc * (1.0f - _2928));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2957 = acc;\n    float4 _2961 = float4(rgb * alpha, alpha) + (_2957 * (1.0f - alpha));\n    acc = _2961;\n    float3 _2965;\n    if (_2961.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2965 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2965 = rgb;\n    }\n    return float4(_2965, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3908 = fa_fx_v > 0.5f;\n    if (_3908)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3920 = params.x > 31.5f;\n    if (_3920)\n    {\n        mode -= 32.0f;\n    }\n    float _3928 = mode;\n    bool _3930 = _3928 > 15.5f;\n    if (_3930)\n    {\n        mode -= 16.0f;\n    }\n    float _3938 = mode;\n    bool _3940 = _3938 > 7.5f;\n    if (_3940)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3930)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3930)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3998 = fa_fx_color();\n                float4 _4000 = _3998 * color;\n                float4 param_4 = _4000;\n                float param_5 = mode;\n                float _4007 = _4000.w;\n                frag_color = float4(lit_color(param_4, param_5), _4007);\n                if (_767_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4007;\n                    float param_7 = mode;\n                    float4 _4023 = frag_color;\n                    float3 _4025 = _4023.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4025.x;\n                    frag_color.y = _4025.y;\n                    frag_color.z = _4025.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3908)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4047 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4051 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4051 * _4047.xyz, color.w * _4047.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4083 = length(uv);\n                    float _4086 = fwidth(_4083);\n                    float _4087 = max(_4086, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4083) / _4087) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4083) / _4087) + 0.5f, 0.0f, 1.0f) * clamp(((_4083 - params.y) / _4087) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4127 = clamp(1.0f - _4083, 0.0f, 1.0f);\n                            cov = (_4127 * _4127) * (3.0f - (2.0f * _4127));\n                        }\n                    }\n                    float3 _4136;\n                    if (_3930)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4136 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4136 = color.xyz;\n                    }\n                    frag_color = float4(_4136, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_767_fx_emit.w > 0.5f)\n    {\n        float3 e = _767_fx_emit.xyz;\n        if (_767_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _767_fx_emit_uv.xy) + _767_fx_emit_uv.zw, fa_fx_ddx * _767_fx_emit_uv.xy, fa_fx_ddy * _767_fx_emit_uv.xy).xyz;\n            float param_12 = _767_fx_emit.w - 2.0f;\n            float3 _4200 = fa_tex_fix(param_11, param_12);\n            e *= _4200;\n        }\n        float4 _4204 = frag_color;\n        float3 _4206 = _4204.xyz + e;\n        frag_color.x = _4206.x;\n        frag_color.y = _4206.y;\n        frag_color.z = _4206.z;\n    }\n    float param_13 = mode;\n    QuadInput _4216 = fa_quad_input(param_13);\n    float2 _4217 = fa_fx_p;\n    float4 _4541 = frag_color;\n    fa_inst_load();\n    QuadInput _4540 = { _4217, _4216.color, _4216.world_pos, _4216.screen_uv, _4216.time, _4216.mode, _4216.custom, _4216.life };\n    QuadInput param_14 = _4540;\n    QuadSurface _4543 = { _4541 };\n    QuadSurface param_15 = _4543;\n    fragment(param_14, param_15);\n    _4541 = param_15.color;\n    frag_color = param_15.color;\n    if (_3908)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3920)\n    {\n        float4 _4241 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4246 = scene_rgb(param_17);\n        float3 _4250 = lerp(_4241.xyz, _4246, color2.w.xxx);\n        frag_color.x = _4250.x;\n        frag_color.y = _4250.y;\n        frag_color.z = _4250.z;\n    }\n    if (_3940)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4273 = _767_fog_col.w > 0.0f;\n    bool _4281;\n    if (!_4273)\n    {\n        _4281 = _767_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4281 = _4273;\n    }\n    if (_4281)\n    {\n        float3 _4295 = float3(world_xy, world_z) - _767_fog_eye.xyz;\n        float _4301 = dot(_4295, _767_fog_c.xyz);\n        bool _4305 = _767_fog_c.w > 0.5f;\n        float _4306;\n        if (_4305)\n        {\n            _4306 = _4301;\n        }\n        else\n        {\n            _4306 = length(_4295);\n        }\n        float _4318 = _4306 - _767_fog_b.x;\n        if (_4318 > 0.0f)\n        {\n            float _4327 = _767_fog_col.w * _4318;\n            float tau = _4327 * _4327;\n            if (_767_fog_b.y > 0.0f)\n            {\n                float _4343;\n                if (_4305)\n                {\n                    _4343 = world_xy.y - (_767_fog_c.y * _4301);\n                }\n                else\n                {\n                    _4343 = _767_fog_eye.y;\n                }\n                float _4364 = lerp(_4343, world_xy.y, clamp(_767_fog_b.x / _4306, 0.0f, 1.0f));\n                float _4368 = world_xy.y - _4364;\n                float _4373 = _4364 - _767_fog_b.z;\n                float _4378 = world_xy.y - _767_fog_b.z;\n                bool _4381 = _4373 <= 0.0f;\n                bool _4382 = !_4381;\n                bool _4388;\n                if (_4382)\n                {\n                    _4388 = _767_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4388 = _4381;\n                }\n                float _4389;\n                if (_4388)\n                {\n                    _4389 = _767_fog_b.y;\n                }\n                else\n                {\n                    _4389 = _767_fog_b.y * exp(-min(_767_fog_b.w * _4373, 80.0f));\n                }\n                bool _4416;\n                if (_4382)\n                {\n                    _4416 = _767_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4416 = _4381;\n                }\n                float _4417;\n                if (_4416)\n                {\n                    _4417 = _767_fog_b.y * _4373;\n                }\n                else\n                {\n                    _4417 = (_767_fog_b.y * (1.0f - exp(-min(_767_fog_b.w * _4373, 80.0f)))) / _767_fog_b.w;\n                }\n                bool _4442 = _4378 <= 0.0f;\n                bool _4449;\n                if (!_4442)\n                {\n                    _4449 = _767_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4449 = _4442;\n                }\n                float _4450;\n                if (_4449)\n                {\n                    _4450 = _767_fog_b.y * _4378;\n                }\n                else\n                {\n                    _4450 = (_767_fog_b.y * (1.0f - exp(-min(_767_fog_b.w * _4378, 80.0f)))) / _767_fog_b.w;\n                }\n                float _4477;\n                if (abs(_4368) < 0.001000000047497451305389404296875f)\n                {\n                    _4477 = _4389;\n                }\n                else\n                {\n                    _4477 = (_4450 - _4417) / _4368;\n                }\n                tau += (_4318 * max(_4477, 0.0f));\n            }\n            float4 _4500 = frag_color;\n            float3 _4508 = lerp(_4500.xyz, _767_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4508.x;\n            frag_color.y = _4508.y;\n            frag_color.z = _4508.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_767",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_852",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _164_lit : packoffset(c0);\n    float4 _164_ambient : packoffset(c1);\n    float4 _164_normal_uv : packoffset(c2);\n    float4 _164_flat_ambient : packoffset(c3);\n    float4 _164_light_map : packoffset(c4);\n    float4 _164_light_pos[16] : packoffset(c5);\n    float4 _164_light_color[16] : packoffset(c21);\n    float4 _164_light_shadow_v[16] : packoffset(c37);\n    float4 _164_fog_col : packoffset(c53);\n    float4 _164_fog_b : packoffset(c54);\n    float4 _164_fog_c : packoffset(c55);\n    float4 _164_fog_eye : packoffset(c56);\n    float4 _164_fa_time : packoffset(c57);\n    float4 _164_fa_weather : packoffset(c58);\n    float4 _164_fa_weather2 : packoffset(c59);\n    float4 _164_fa_target : packoffset(c60);\n    float4 _164_fx_emit : packoffset(c61);\n    float4 _164_fx_emit_uv : packoffset(c62);\n    float4 _164_fx_rim : packoffset(c63);\n    float4 _164_fx_rim_uv : packoffset(c64);\n    float4 _164_light_cookie[16] : packoffset(c65);\n    float4 _164_light_cookie_xf[16] : packoffset(c81);\n    float4 _164_fa_scene : packoffset(c97);\n    float4 _164_fa_world_uv[3] : packoffset(c98);\n    float4 _164_gi_xf : packoffset(c101);\n    float4 _164_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _256_boost : packoffset(c0);\n    float _256_fa_pad0 : packoffset(c0.y);\n    float _256_fa_pad1 : packoffset(c0.z);\n    float _256_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _171 = gl_FragCoord.xy * _164_fa_target.xy;\n    float _176 = _171.y;\n    return float2(_171.x, lerp(_176, 1.0f - _176, _164_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _219 = base_mode < 0.5f;\n    bool _230;\n    if (!_219)\n    {\n        _230 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _230 = _219;\n    }\n    float _231;\n    if (_230)\n    {\n        _231 = shape_half.x;\n    }\n    else\n    {\n        _231 = 0.0f;\n    }\n    QuadInput _371 = { uv, color, world_xy, fa_screen_uv(), _164_fa_time.x, base_mode, 0.0f.xxxx, _231 };\n    return _371;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _259 = fa_scene_rgb(param) * _256_boost;\n    s.color.x = _259.x;\n    s.color.y = _259.y;\n    s.color.z = _259.z;\n}\n\nvoid frag_main()\n{\n    float4 _286 = tex.Sample(smp, uv);\n    float3 param = _286.xyz;\n    float param_1 = xform.y;\n    float3 _295 = fa_tex_fix(param, param_1);\n    frag_color = float4(_295, _286.w) * color;\n    float param_2 = 0.0f;\n    float4 _351 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _353 = { _351 };\n    QuadSurface param_4 = _353;\n    fragment(param_3, param_4);\n    _351 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_164",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_256",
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
