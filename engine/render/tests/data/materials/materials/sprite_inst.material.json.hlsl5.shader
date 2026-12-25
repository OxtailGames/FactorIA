{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _767_lit : packoffset(c0);\n    float4 _767_ambient : packoffset(c1);\n    float4 _767_normal_uv : packoffset(c2);\n    float4 _767_flat_ambient : packoffset(c3);\n    float4 _767_light_map : packoffset(c4);\n    float4 _767_light_pos[16] : packoffset(c5);\n    float4 _767_light_color[16] : packoffset(c21);\n    float4 _767_light_shadow_v[16] : packoffset(c37);\n    float4 _767_fog_col : packoffset(c53);\n    float4 _767_fog_b : packoffset(c54);\n    float4 _767_fog_c : packoffset(c55);\n    float4 _767_fog_eye : packoffset(c56);\n    float4 _767_fa_time : packoffset(c57);\n    float4 _767_fa_weather : packoffset(c58);\n    float4 _767_fa_weather2 : packoffset(c59);\n    float4 _767_fa_target : packoffset(c60);\n    float4 _767_fx_emit : packoffset(c61);\n    float4 _767_fx_emit_uv : packoffset(c62);\n    float4 _767_fx_rim : packoffset(c63);\n    float4 _767_fx_rim_uv : packoffset(c64);\n    float4 _767_light_cookie[16] : packoffset(c65);\n    float4 _767_light_cookie_xf[16] : packoffset(c81);\n    float4 _767_fa_scene : packoffset(c97);\n    float4 _767_fa_world_uv[3] : packoffset(c98);\n    float4 _767_gi_xf : packoffset(c101);\n    float4 _767_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _856_boost : packoffset(c0);\n    float _856_fa_pad0 : packoffset(c0.y);\n    float _856_fa_pad1 : packoffset(c0.z);\n    float _856_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t7);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1142 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1152 = _1142 + dot(_1142, _1142.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1152.x + _1152.y) * _1152.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1237 = int(fa_fx_v + 0.5f);\n    int t = _1237;\n    int param = _1237;\n    float4 _1241 = fa_fx_texel(param);\n    float4 h0 = _1241;\n    fa_fx_glyph = _1241.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1268 = t;\n        int _1269 = _1268 + int(h0.x - 0.5f);\n        t = _1269;\n        int param_2 = _1269;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1277 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1282 = fa_fx_texel(param_4);\n    t += 3;\n    int _1289 = int(h0.x + 0.5f);\n    fa_fx_mask = _1289;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1282.xy;\n    float2 cell = gcell;\n    float2 _1303;\n    if (fa_fx_glyph)\n    {\n        _1303 = gframe.xy;\n    }\n    else\n    {\n        _1303 = _1277.xy;\n    }\n    float2 lo = _1303;\n    float2 _1314;\n    if (fa_fx_glyph)\n    {\n        _1314 = gframe.zw;\n    }\n    else\n    {\n        _1314 = _1277.zw;\n    }\n    float2 hi = _1314;\n    if (h0.y > 0.5f)\n    {\n        float2 _1330 = _1277.xy;\n        float2 _1333 = _1277.zw;\n        float2 _1337 = floor(((uv - _1330) / _1333) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1337;\n        float2 _1344 = _1330 + (_1337 * _1333);\n        lo = _1344;\n        hi = _1344 + _1282.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1289 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1289 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1289 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1289 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1289 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1289 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1289 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1289 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1491 = (_1289 & 256) != 0;\n    if (_1491)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1289 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1515 = (_1289 & 1024) != 0;\n    if (_1515)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1527 = (_1289 & 2048) != 0;\n    if (_1527)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1539 = (_1289 & 4096) != 0;\n    if (_1539)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1289 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1289 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1289 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1289 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1618 = (_1289 & 131072) != 0;\n    if (_1618)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1289 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1647 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1527)\n        {\n            float _1661 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1666 = (lo + hi) * 0.5f;\n            p = _1666 + ((p - _1666) * float2(1.0f / _1661, _1661));\n        }\n        if (_1618)\n        {\n            float _1686;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1686 = 1.0f - _1647.y;\n            }\n            else\n            {\n                _1686 = _1647.y;\n            }\n            float _1696 = clamp(_1686, 0.0f, 1.0f);\n            float2 _4606 = p;\n            _4606.x = _4606.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1696) * _1696) * fa_fx_upp.x);\n            p = _4606;\n        }\n        if (_1515)\n        {\n            float2 _1730 = (p - lo) / fa_fx_upp;\n            float _1735 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1739 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1730.y * _1735) + _1739), fa_fx_wave.y * sin((_1730.x * _1735) + _1739)) * fa_fx_upp);\n        }\n        if (_1491)\n        {\n            float _1784 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1784, fa_fx_glitch.w);\n            float2 param_34 = float2(_1784 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4615 = p;\n                _4615.x = _4615.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4615;\n            }\n        }\n        if (_1539)\n        {\n            float2 _1833 = (p - lo) / fa_fx_upp;\n            float2 _1839 = (hi - lo) / fa_fx_upp;\n            float2 _1858 = lo + ((floor((floor(_1833 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1861 = _1833.x;\n            bool _1862 = _1861 >= 0.0f;\n            bool _1868;\n            if (_1862)\n            {\n                _1868 = _1833.y >= 0.0f;\n            }\n            else\n            {\n                _1868 = _1862;\n            }\n            bool _1876;\n            if (_1868)\n            {\n                _1876 = _1861 <= _1839.x;\n            }\n            else\n            {\n                _1876 = _1868;\n            }\n            bool _1884;\n            if (_1876)\n            {\n                _1884 = _1833.y <= _1839.y;\n            }\n            else\n            {\n                _1884 = _1876;\n            }\n            float2 _1886;\n            if (_1884)\n            {\n                float2 _1892 = fa_fx_upp * 0.5f;\n                _1886 = clamp(_1858, lo + _1892, hi - _1892);\n            }\n            else\n            {\n                _1886 = _1858;\n            }\n            p = _1886;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _699 = fa_linear_to_srgb(param);\n        c = _699;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _707 = fa_srgb_to_linear(param_1);\n            c = _707;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1908 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1908.x);\n    }\n    float3 param = _1908.xyz;\n    float param_1 = xform.y;\n    float3 _1922 = fa_tex_fix(param, param_1);\n    return float4(_1922, _1908.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1934 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1940 = _1934.x;\n    bool _1942 = p.x >= (fa_fx_lo.x - _1940);\n    bool _1953;\n    if (_1942)\n    {\n        _1953 = p.y >= (fa_fx_lo.y - _1934.y);\n    }\n    else\n    {\n        _1953 = _1942;\n    }\n    bool _1964;\n    if (_1953)\n    {\n        _1964 = p.x <= (fa_fx_hi.x + _1940);\n    }\n    else\n    {\n        _1964 = _1953;\n    }\n    bool _1975;\n    if (_1964)\n    {\n        _1975 = p.y <= (fa_fx_hi.y + _1934.y);\n    }\n    else\n    {\n        _1975 = _1964;\n    }\n    return _1975;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _744 = fa_srgb_to_linear(param);\n        c = _744;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1989;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1995 = fa_linear_to_srgb(param);\n            _1989 = _1995;\n        }\n        else\n        {\n            _1989 = c;\n        }\n        float3 res = c;\n        int _2008 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2008; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2032 = fa_fx_texel(param_2);\n            float3 param_3 = _2032.xyz;\n            float3 _2047 = scene_rgb(param_3);\n            res = lerp(res, _2047, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1989, fa_fx_texel(param_1).xyz))) * _2032.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4631 = t;\n        _4631.w = 0.0f;\n        t = _4631;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2117 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2121 = fa_fx_p - _2117;\n        float2 param_2 = _2121;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2127 = fa_fx_p + _2117;\n        float2 param_3 = _2127;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2121;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4633 = tr;\n            _4633.w = 0.0f;\n            tr = _4633;\n        }\n        float2 param_5 = _2127;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4635 = tb;\n            _4635.w = 0.0f;\n            tb = _4635;\n        }\n        float _2156 = max(t.w, max(tr.w, tb.w));\n        float3 _2177;\n        if (_2156 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2177 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2156.xxx;\n        }\n        else\n        {\n            _2177 = t.xyz;\n        }\n        t = float4(_2177, _2156);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2200 = fa_fx_recolor(param_6);\n        float4 _4646 = t;\n        _4646.x = _2200.x;\n        _4646.y = _2200.y;\n        _4646.z = _2200.z;\n        t = _4646;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _718 = tex.Sample(smp, p);\n    float3 param = _718.xyz;\n    float param_1 = xform.y;\n    float3 _728 = fa_tex_fix(param, param_1);\n    return float4(_728, _718.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2212;\n    if (fa_fx_v > 0.5f)\n    {\n        _2212 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2212 = tex_color(param);\n    }\n    return _2212;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3036 = (world_xy * _767_gi_xf.xy) + _767_gi_xf.zw;\n    float4 _3043 = fx_gi_tex.SampleLevel(light_smp, _3036, 0.0f);\n    float _3046 = _3036.x;\n    bool _3047 = _3046 >= 0.0f;\n    bool _3053;\n    if (_3047)\n    {\n        _3053 = _3036.y >= 0.0f;\n    }\n    else\n    {\n        _3053 = _3047;\n    }\n    bool _3059;\n    if (_3053)\n    {\n        _3059 = _3046 <= 1.0f;\n    }\n    else\n    {\n        _3059 = _3053;\n    }\n    bool _3065;\n    if (_3059)\n    {\n        _3065 = _3036.y <= 1.0f;\n    }\n    else\n    {\n        _3065 = _3059;\n    }\n    bool _3072;\n    if (_3065)\n    {\n        _3072 = _3043.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3072 = _3065;\n    }\n    float3 _3073;\n    if (_3072)\n    {\n        _3073 = (_3043.xyz / _3043.w.xxx) * _767_gi_p.x;\n    }\n    else\n    {\n        _3073 = 0.0f.xxx;\n    }\n    return _3073;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _209 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_209.x * 255.0f) + 0.5f) * 256.0f) + floor((_209.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _311 = floor(tt);\n    float _321 = _311 - (1024.0f * floor(_311 * 0.0009765625f));\n    float _324 = _321 + 1.0f;\n    float i1 = _324;\n    if (_324 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _321;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _311);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _361 = length(d);\n    float result = 1.0f;\n    if (_361 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _372 = atan2(d.y, d.x);\n        float a = _372;\n        float _375;\n        if (_372 < 0.0f)\n        {\n            _375 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _375 = a;\n        }\n        a = _375;\n        float _385 = _375 * 162.9746551513671875f;\n        float _394 = min((size * 10.0f) / _361, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _420 = floor(_385 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _394));\n            float param = v;\n            float param_1 = _420 - (1024.0f * floor(_420 * 0.0009765625f));\n            float _434 = shadow_texel(param, param_1) * radius;\n            if (_434 < _361)\n            {\n                sum += _434;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _466 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _361)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _484 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _490 = 1.0f - (0.800000011920928955078125f * abs(_484));\n                float param_2 = v;\n                float param_3 = _385 + (_484 * _466);\n                float param_4 = _361;\n                float param_5 = radius;\n                acc += (_490 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _490;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _233 = length(d);\n    if (_233 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _246 = atan2(d.y, d.x);\n    float a = _246;\n    float _249;\n    if (_246 < 0.0f)\n    {\n        _249 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _249 = a;\n    }\n    a = _249;\n    float _261 = _249 * 162.9746551513671875f;\n    float _266 = min(floor(_261), 1023.0f);\n    float _273 = _266 + 1.0f;\n    float i1 = _273;\n    if (_273 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _266;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _233) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _233) + 0.5f, 0.0f, 1.0f), _261 - _266);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _571 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _575 = _571.x + 0.5f;\n    float2 c = float2(_575, 0.5f - _571.y);\n    bool _583 = _575 >= 0.0f;\n    bool _589;\n    if (_583)\n    {\n        _589 = c.x <= 1.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y >= 0.0f;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    bool _601;\n    if (_595)\n    {\n        _601 = c.y <= 1.0f;\n    }\n    else\n    {\n        _601 = _595;\n    }\n    float2 _603 = c;\n    float2 _608 = clamp(_603, 0.001953125f.xx, 0.998046875f.xx);\n    c = _608;\n    return float3(cell.x + (_608.x * cell.w), cell.y + (_608.y * cell.z), float(_601));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_767_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _767_light_cookie[i];\n    float4 param_1 = _767_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3010 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3010.xy, 0.0f);\n    return cookie_value(param_3) * _3010.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3095 = _767_lit.y > 0.5f;\n    if (_3095)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _767_normal_uv.xy) + _767_normal_uv.zw, fa_fx_ddx * _767_normal_uv.xy, fa_fx_ddy * _767_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3131 = fa_tex_fix(param, param_1);\n        float3 _3134 = (_3131 * 2.0f) - 1.0f.xxx;\n        float _3141 = cos(params.y);\n        float _3143 = sin(params.y);\n        n = normalize(float3((float2(_3141, _3143) * _3134.x) + ((float2(-_3143, _3141) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3134.y), max(_3134.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3176 = !_3095;\n    bool _3182;\n    if (_3176)\n    {\n        _3182 = _767_lit.z > 0.5f;\n    }\n    else\n    {\n        _3182 = _3176;\n    }\n    float3 _3185;\n    if (_3182)\n    {\n        _3185 = _767_flat_ambient.xyz;\n    }\n    else\n    {\n        _3185 = _767_ambient.xyz;\n    }\n    float3 total = _3185;\n    if (_767_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3210;\n    if (_3182)\n    {\n        _3210 = _767_lit.z < 1.5f;\n    }\n    else\n    {\n        _3210 = _3182;\n    }\n    if (_3210)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _767_light_map.xy, 0.0f).xyz * _767_light_map.z);\n    }\n    float3 l;\n    float _3336;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3247;\n        if (!_3182)\n        {\n            _3247 = float(i) >= _767_lit.x;\n        }\n        else\n        {\n            _3247 = _3182;\n        }\n        if (_3247)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_767_light_pos[i].w < 0.0f)\n        {\n            l = _767_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3273 = _767_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3273) / max(_767_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _767_light_color[i].w);\n            float3 _3292 = float3(_3273, _767_light_pos[i].z);\n            l = _3292 / max(length(_3292), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_767_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _767_light_shadow_v[i].x;\n                float param_3 = _767_light_shadow_v[i].y;\n                float2 param_4 = -_3273;\n                float param_5 = _767_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3273;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3095)\n        {\n            _3336 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3336 = 1.0f;\n        }\n        total += (_767_light_color[i].xyz * (att * _3336));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3595 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3599 = uv * _3595;\n    float _3605 = _3595.x;\n    float _3607 = _3595.y;\n    float _3609 = clamp(shape_rs.x, 0.0f, min(_3605, _3607));\n    float2 _3620 = (abs(_3599) - _3595) + _3609.xx;\n    float d = (length(max(_3620, 0.0f.xx)) + min(max(_3620.x, _3620.y), 0.0f)) - _3609;\n    float ax = params.y;\n    bool _3641 = params.y > 15.0f;\n    if (_3641)\n    {\n        ax -= 20.0f;\n    }\n    float _3652;\n    if (ax <= (-1.5f))\n    {\n        _3652 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3652 = 0.0f;\n    }\n    if (_3652 > 0.0f)\n    {\n        float _3666 = _3652 * 0.5f;\n        d = abs(d + _3666) - _3666;\n    }\n    float _3674 = fwidth(d);\n    float _3675 = max(_3674, 9.9999997473787516355514526367188e-05f);\n    float _3685 = clamp(0.5f - (d / max(shape_rs.y, _3675)), 0.0f, 1.0f);\n    float _3690;\n    if (shape_rs.y > _3675)\n    {\n        _3690 = (_3685 * _3685) * (3.0f - (2.0f * _3685));\n    }\n    else\n    {\n        _3690 = _3685;\n    }\n    float4 c = color;\n    bool _3710 = (_3652 <= 0.0f) && (ax > (-0.5f));\n    if (_3710)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3724 = cos(ax);\n            float _3726 = sin(ax);\n            g = ((dot(_3599, float2(_3724, _3726)) / max((abs(_3724) * _3605) + (abs(_3726) * _3607), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3641)\n        {\n            float4 _3769 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3769;\n            float3 param = _3769.xyz;\n            float param_1 = xform.y;\n            float3 _3776 = fa_tex_fix(param, param_1);\n            float4 _4711 = c;\n            _4711.x = _3776.x;\n            _4711.y = _3776.y;\n            _4711.z = _3776.z;\n            c = _4711;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3788 = scene_rgb(param_2);\n            float4 _3813 = lerp(float4(color.xyz * color.w, color.w), float4(_3788 * color2.w, color2.w), g.xxxx);\n            float _3815 = _3813.w;\n            float3 _3817;\n            if (_3815 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3817 = _3813.xyz / _3815.xxx;\n            }\n            else\n            {\n                _3817 = color.xyz;\n            }\n            c = float4(_3817, _3815);\n        }\n    }\n    float4 _4720 = c;\n    _4720.w = _4720.w * _3690;\n    c = _4720;\n    if (_3710 || (shape_rs.y > 0.0f))\n    {\n        float _3862 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_767_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3871 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3871 + (_3862 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3877 = fa_srgb_to_linear(param_4);\n            float4 _4723 = c;\n            _4723.x = _3877.x;\n            _4723.y = _3877.y;\n            _4723.z = _3877.z;\n            c = _4723;\n        }\n        else\n        {\n            float4 _3887 = c;\n            float3 _3890 = _3887.xyz + (_3862 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4730 = _3887;\n            _4730.x = _3890.x;\n            _4730.y = _3890.y;\n            _4730.z = _3890.z;\n            c = _4730;\n        }\n        float4 _4735 = c;\n        _4735.w = clamp(_4735.w + ((_3862 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4735.w)), 0.0f, 1.0f);\n        c = _4735;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3373 = float2(_767_fx_rim_uv.x, 0.0f);\n    float4 _3377 = tex.SampleGrad(smp, fa_fx_p - _3373, fa_fx_ddx, fa_fx_ddy);\n    float _3378 = _3377.w;\n    float4 _3390 = tex.SampleGrad(smp, fa_fx_p + _3373, fa_fx_ddx, fa_fx_ddy);\n    float _3391 = _3390.w;\n    float2 _3399 = float2(0.0f, _767_fx_rim_uv.y);\n    float4 _3403 = tex.SampleGrad(smp, fa_fx_p - _3399, fa_fx_ddx, fa_fx_ddy);\n    float _3404 = _3403.w;\n    float4 _3416 = tex.SampleGrad(smp, fa_fx_p + _3399, fa_fx_ddx, fa_fx_ddy);\n    float _3417 = _3416.w;\n    float _3432 = _3378 - _3391;\n    float _3435 = _3417 - _3404;\n    float _3445 = cos(params.y);\n    float _3447 = sin(params.y);\n    float2 _3473 = ((float2(_3445, _3447) * _3432) + ((float2(-_3447, _3445) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3435)) / max(length(float2(_3432, _3435)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _767_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_767_light_pos[i].w < 0.0f)\n        {\n            to_l = _767_light_pos[i].xy / max(length(_767_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3519 = _767_light_pos[i].xy - world_xy;\n            float _3522 = length(_3519);\n            att = pow(clamp(1.0f - (_3522 / max(_767_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _767_light_color[i].w);\n            to_l = _3519 / max(_3522, 9.9999997473787516355514526367188e-05f).xx;\n            if (_767_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _767_light_shadow_v[i].x;\n                float param_1 = _767_light_shadow_v[i].y;\n                float2 param_2 = -_3519;\n                float param_3 = _767_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3519;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_767_light_color[i].xyz * (att * max(dot(_3473, to_l), 0.0f)));\n    }\n    return (sum * _767_fx_rim.xyz) * (a0 * (1.0f - min(min(_3378, _3391), min(_3404, _3417))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _778 = (gl_FragCoord.xy - float2(_767_fa_target.w, 0.0f)) * _767_fa_target.xy;\n    float _782 = _778.y;\n    return float2(_778.x, lerp(_782, 1.0f - _782, _767_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _819 = base_mode < 0.5f;\n    bool _830;\n    if (!_819)\n    {\n        _830 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _830 = _819;\n    }\n    float _831;\n    if (_830)\n    {\n        _831 = shape_half.x;\n    }\n    else\n    {\n        _831 = 0.0f;\n    }\n    QuadInput _4569 = { uv, color, world_xy, fa_screen_uv(), _767_fa_time.x, base_mode, 0.0f.xxxx, _831 };\n    return _4569;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _750 = scene_rgb(param);\n    return _750;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _859 = fa_scene_rgb(param) * _856_boost;\n    s.color.x = _859.x;\n    s.color.y = _859.y;\n    s.color.z = _859.z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _899 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _904;\n    if (fa_fx_glyph)\n    {\n        _904 = _899.x;\n    }\n    else\n    {\n        _904 = _899.w;\n    }\n    bool _917 = p.x >= lo.x;\n    bool _925;\n    if (_917)\n    {\n        _925 = p.y >= lo.y;\n    }\n    else\n    {\n        _925 = _917;\n    }\n    bool _933;\n    if (_925)\n    {\n        _933 = p.x <= hi.x;\n    }\n    else\n    {\n        _933 = _925;\n    }\n    bool _941;\n    if (_933)\n    {\n        _941 = p.y <= hi.y;\n    }\n    else\n    {\n        _941 = _933;\n    }\n    return _941 ? _904 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1166 = floor(p);\n    float2 _1169 = frac(p);\n    float2 _1178 = (_1169 * _1169) * (3.0f.xx - (_1169 * 2.0f));\n    float2 param = _1166;\n    float2 param_1 = _1166 + float2(1.0f, 0.0f);\n    float _1189 = _1178.x;\n    float2 param_2 = _1166 + float2(0.0f, 1.0f);\n    float2 param_3 = _1166 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1189), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1189), _1178.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _950 = float((i % 3) - 1);\n    float2 d = float2(_950, float((i / 3) - 1));\n    bool _958 = _950 != 0.0f;\n    bool _964;\n    if (_958)\n    {\n        _964 = d.y != 0.0f;\n    }\n    else\n    {\n        _964 = _958;\n    }\n    if (_964 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _994;\n    float _1046;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _994 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _994 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _994;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _994) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1044 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1046 = min(m, _1044);\n            }\n            else\n            {\n                _1046 = max(m, _1044);\n            }\n            m = _1046;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1067 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1083 = (radius * float(k)) / _1067;\n        float _1090 = 1.0f - (float(k - 1) / _1067);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1083) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1090 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1067 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2236 = fa_fx_p - fa_fx_lo;\n    float2 _2241 = _2236 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2245 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2246 = fa_fx_lo - _2245;\n    float2 _2251 = fa_fx_hi + _2245;\n    bool _2257 = fa_fx_p.x >= _2246.x;\n    bool _2265;\n    if (_2257)\n    {\n        _2265 = fa_fx_p.y >= _2246.y;\n    }\n    else\n    {\n        _2265 = _2257;\n    }\n    bool _2273;\n    if (_2265)\n    {\n        _2273 = fa_fx_p.x <= _2251.x;\n    }\n    else\n    {\n        _2273 = _2265;\n    }\n    bool _2281;\n    if (_2273)\n    {\n        _2281 = fa_fx_p.y <= _2251.y;\n    }\n    else\n    {\n        _2281 = _2273;\n    }\n    bool inside = _2281;\n    bool _2283 = !_2281;\n    bool _2289;\n    if (_2283)\n    {\n        _2289 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2289 = _2283;\n    }\n    if (_2289)\n    {\n        float2 _2296 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2296;\n        bool _2301 = fa_fx_in(param);\n        bool _2310;\n        if (!_2301)\n        {\n            float2 param_1 = fa_fx_p + _2296;\n            _2310 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2310 = _2301;\n        }\n        inside = _2310;\n    }\n    float _2313;\n    if (inside)\n    {\n        _2313 = c.w;\n    }\n    else\n    {\n        _2313 = 0.0f;\n    }\n    float alpha = _2313;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2246;\n    float2 param_4 = _2251;\n    float _2330 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2236) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2373 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2380 = smoothstep(_2373, _2373 + 0.0199999995529651641845703125f, n);\n        float _2384 = _2373 + fa_fx_dis_b.x;\n        alpha *= _2380;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2404 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2404, (((1.0f - smoothstep(_2384, _2384 + 0.0199999995529651641845703125f, n)) * _2380) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2443 = ((dot(_2241 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2454 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2460 = smoothstep(_2454, _2454 + 0.0199999995529651641845703125f, _2443);\n        float _2464 = _2454 + fa_fx_burn_c.x;\n        alpha *= _2460;\n        float3 _2504 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2508 = scene_rgb(param_7);\n        float3 _2511 = lerp(_2504, _2508, ((((1.0f - smoothstep(_2464, _2464 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2443)) * _2460) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2511;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2516 = scene_rgb(param_8);\n        rgb = lerp(_2511, _2516, (((1.0f - smoothstep(_2464, _2464 + 0.0199999995529651641845703125f, _2443)) * _2460) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2537 = cos(fa_fx_grad_b.w);\n            float _2540 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2241 - 0.5f.xx, float2(_2537, _2540)) / ((abs(_2537) + abs(_2540)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2568 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2568, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2603 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2619 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2619 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2603))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2603), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2246;\n            float2 param_14 = _2251;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2678 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2678, ((_2330 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2697 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2697, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2730 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2735 = 0.5f * _2730;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _2753 = scene_rgb(param_21);\n            rgb = lerp(rgb, _2753, ((1.0f - smoothstep(0.0f, _2735, abs(((dot(_2241 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2730, 1.0f + _2735, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _2769 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2787 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _2791 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _2791;\n            float2 param_23 = _2246;\n            float2 param_24 = _2251;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2787; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _2791 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2246;\n                float2 param_29 = _2251;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2843 = ((s / (2.0f + float(_2787))) * fa_fx_shad_a.w) * _2769;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _2847 = scene_rgb(param_30);\n            acc = float4(_2847 * _2843, _2843);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2246;\n            float2 param_33 = _2251;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _2883 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2769;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _2887 = scene_rgb(param_37);\n            acc = float4(_2887 * _2883, _2883) + (acc * (1.0f - _2883));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2246;\n            float2 param_40 = _2251;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _2932 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2330)) * fa_fx_outl_a.w) * _2769;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _2936 = scene_rgb(param_45);\n            acc = float4(_2936 * _2932, _2932) + (acc * (1.0f - _2932));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2961 = acc;\n    float4 _2965 = float4(rgb * alpha, alpha) + (_2961 * (1.0f - alpha));\n    acc = _2965;\n    float3 _2969;\n    if (_2965.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2969 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2969 = rgb;\n    }\n    return float4(_2969, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3916 = fa_fx_v > 0.5f;\n    if (_3916)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3928 = params.x > 31.5f;\n    if (_3928)\n    {\n        mode -= 32.0f;\n    }\n    float _3936 = mode;\n    bool _3938 = _3936 > 15.5f;\n    if (_3938)\n    {\n        mode -= 16.0f;\n    }\n    float _3946 = mode;\n    bool _3948 = _3946 > 7.5f;\n    if (_3948)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3938)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3938)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4006 = fa_fx_color();\n                float4 _4008 = _4006 * color;\n                float4 param_4 = _4008;\n                float param_5 = mode;\n                float _4015 = _4008.w;\n                frag_color = float4(lit_color(param_4, param_5), _4015);\n                if (_767_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4015;\n                    float param_7 = mode;\n                    float4 _4031 = frag_color;\n                    float3 _4033 = _4031.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4033.x;\n                    frag_color.y = _4033.y;\n                    frag_color.z = _4033.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3916)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4055 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4059 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4059 * _4055.xyz, color.w * _4055.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4091 = length(uv);\n                    float _4094 = fwidth(_4091);\n                    float _4095 = max(_4094, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4091) / _4095) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4091) / _4095) + 0.5f, 0.0f, 1.0f) * clamp(((_4091 - params.y) / _4095) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4135 = clamp(1.0f - _4091, 0.0f, 1.0f);\n                            cov = (_4135 * _4135) * (3.0f - (2.0f * _4135));\n                        }\n                    }\n                    float3 _4144;\n                    if (_3938)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4144 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4144 = color.xyz;\n                    }\n                    frag_color = float4(_4144, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_767_fx_emit.w > 0.5f)\n    {\n        float3 e = _767_fx_emit.xyz;\n        if (_767_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _767_fx_emit_uv.xy) + _767_fx_emit_uv.zw, fa_fx_ddx * _767_fx_emit_uv.xy, fa_fx_ddy * _767_fx_emit_uv.xy).xyz;\n            float param_12 = _767_fx_emit.w - 2.0f;\n            float3 _4208 = fa_tex_fix(param_11, param_12);\n            e *= _4208;\n        }\n        float4 _4212 = frag_color;\n        float3 _4214 = _4212.xyz + e;\n        frag_color.x = _4214.x;\n        frag_color.y = _4214.y;\n        frag_color.z = _4214.z;\n    }\n    float param_13 = mode;\n    QuadInput _4224 = fa_quad_input(param_13);\n    float2 _4225 = fa_fx_p;\n    float4 _4549 = frag_color;\n    fa_inst_load();\n    QuadInput _4548 = { _4225, _4224.color, _4224.world_pos, _4224.screen_uv, _4224.time, _4224.mode, _4224.custom, _4224.life };\n    QuadInput param_14 = _4548;\n    QuadSurface _4551 = { _4549 };\n    QuadSurface param_15 = _4551;\n    fragment(param_14, param_15);\n    _4549 = param_15.color;\n    frag_color = param_15.color;\n    if (_3916)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3928)\n    {\n        float4 _4249 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4254 = scene_rgb(param_17);\n        float3 _4258 = lerp(_4249.xyz, _4254, color2.w.xxx);\n        frag_color.x = _4258.x;\n        frag_color.y = _4258.y;\n        frag_color.z = _4258.z;\n    }\n    if (_3948)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4281 = _767_fog_col.w > 0.0f;\n    bool _4289;\n    if (!_4281)\n    {\n        _4289 = _767_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4289 = _4281;\n    }\n    if (_4289)\n    {\n        float3 _4303 = float3(world_xy, world_z) - _767_fog_eye.xyz;\n        float _4309 = dot(_4303, _767_fog_c.xyz);\n        bool _4313 = _767_fog_c.w > 0.5f;\n        float _4314;\n        if (_4313)\n        {\n            _4314 = _4309;\n        }\n        else\n        {\n            _4314 = length(_4303);\n        }\n        float _4326 = _4314 - _767_fog_b.x;\n        if (_4326 > 0.0f)\n        {\n            float _4335 = _767_fog_col.w * _4326;\n            float tau = _4335 * _4335;\n            if (_767_fog_b.y > 0.0f)\n            {\n                float _4351;\n                if (_4313)\n                {\n                    _4351 = world_xy.y - (_767_fog_c.y * _4309);\n                }\n                else\n                {\n                    _4351 = _767_fog_eye.y;\n                }\n                float _4372 = lerp(_4351, world_xy.y, clamp(_767_fog_b.x / _4314, 0.0f, 1.0f));\n                float _4376 = world_xy.y - _4372;\n                float _4381 = _4372 - _767_fog_b.z;\n                float _4386 = world_xy.y - _767_fog_b.z;\n                bool _4389 = _4381 <= 0.0f;\n                bool _4390 = !_4389;\n                bool _4396;\n                if (_4390)\n                {\n                    _4396 = _767_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4396 = _4389;\n                }\n                float _4397;\n                if (_4396)\n                {\n                    _4397 = _767_fog_b.y;\n                }\n                else\n                {\n                    _4397 = _767_fog_b.y * exp(-min(_767_fog_b.w * _4381, 80.0f));\n                }\n                bool _4424;\n                if (_4390)\n                {\n                    _4424 = _767_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4424 = _4389;\n                }\n                float _4425;\n                if (_4424)\n                {\n                    _4425 = _767_fog_b.y * _4381;\n                }\n                else\n                {\n                    _4425 = (_767_fog_b.y * (1.0f - exp(-min(_767_fog_b.w * _4381, 80.0f)))) / _767_fog_b.w;\n                }\n                bool _4450 = _4386 <= 0.0f;\n                bool _4457;\n                if (!_4450)\n                {\n                    _4457 = _767_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4457 = _4450;\n                }\n                float _4458;\n                if (_4457)\n                {\n                    _4458 = _767_fog_b.y * _4386;\n                }\n                else\n                {\n                    _4458 = (_767_fog_b.y * (1.0f - exp(-min(_767_fog_b.w * _4386, 80.0f)))) / _767_fog_b.w;\n                }\n                float _4485;\n                if (abs(_4376) < 0.001000000047497451305389404296875f)\n                {\n                    _4485 = _4397;\n                }\n                else\n                {\n                    _4485 = (_4458 - _4425) / _4376;\n                }\n                tau += (_4326 * max(_4485, 0.0f));\n            }\n            float4 _4508 = frag_color;\n            float3 _4516 = lerp(_4508.xyz, _767_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4516.x;\n            frag_color.y = _4516.y;\n            frag_color.z = _4516.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_856",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _164_lit : packoffset(c0);\n    float4 _164_ambient : packoffset(c1);\n    float4 _164_normal_uv : packoffset(c2);\n    float4 _164_flat_ambient : packoffset(c3);\n    float4 _164_light_map : packoffset(c4);\n    float4 _164_light_pos[16] : packoffset(c5);\n    float4 _164_light_color[16] : packoffset(c21);\n    float4 _164_light_shadow_v[16] : packoffset(c37);\n    float4 _164_fog_col : packoffset(c53);\n    float4 _164_fog_b : packoffset(c54);\n    float4 _164_fog_c : packoffset(c55);\n    float4 _164_fog_eye : packoffset(c56);\n    float4 _164_fa_time : packoffset(c57);\n    float4 _164_fa_weather : packoffset(c58);\n    float4 _164_fa_weather2 : packoffset(c59);\n    float4 _164_fa_target : packoffset(c60);\n    float4 _164_fx_emit : packoffset(c61);\n    float4 _164_fx_emit_uv : packoffset(c62);\n    float4 _164_fx_rim : packoffset(c63);\n    float4 _164_fx_rim_uv : packoffset(c64);\n    float4 _164_light_cookie[16] : packoffset(c65);\n    float4 _164_light_cookie_xf[16] : packoffset(c81);\n    float4 _164_fa_scene : packoffset(c97);\n    float4 _164_fa_world_uv[3] : packoffset(c98);\n    float4 _164_gi_xf : packoffset(c101);\n    float4 _164_gi_p : packoffset(c102);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _260_boost : packoffset(c0);\n    float _260_fa_pad0 : packoffset(c0.y);\n    float _260_fa_pad1 : packoffset(c0.z);\n    float _260_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 frag_color;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation float4 fa_inst_v0 : TEXCOORD9;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD10;\n    nointerpolation float fa_fx_v : TEXCOORD11;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic float shift;\nstatic float4 tint;\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _176 = (gl_FragCoord.xy - float2(_164_fa_target.w, 0.0f)) * _164_fa_target.xy;\n    float _181 = _176.y;\n    return float2(_176.x, lerp(_181, 1.0f - _181, _164_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _223 = base_mode < 0.5f;\n    bool _234;\n    if (!_223)\n    {\n        _234 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _234 = _223;\n    }\n    float _235;\n    if (_234)\n    {\n        _235 = shape_half.x;\n    }\n    else\n    {\n        _235 = 0.0f;\n    }\n    QuadInput _375 = { uv, color, world_xy, fa_screen_uv(), _164_fa_time.x, base_mode, 0.0f.xxxx, _235 };\n    return _375;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nfloat3 fa_scene_rgb(float3 c)\n{\n    float3 param = c;\n    float3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    float3 param = tint.xyz;\n    float3 _263 = fa_scene_rgb(param) * _260_boost;\n    s.color.x = _263.x;\n    s.color.y = _263.y;\n    s.color.z = _263.z;\n}\n\nvoid frag_main()\n{\n    float4 _290 = tex.Sample(smp, uv);\n    float3 param = _290.xyz;\n    float param_1 = xform.y;\n    float3 _299 = fa_tex_fix(param, param_1);\n    frag_color = float4(_299, _290.w) * color;\n    float param_2 = 0.0f;\n    float4 _355 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _357 = { _355 };\n    QuadSurface param_4 = _357;\n    fragment(param_3, param_4);\n    _355 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
