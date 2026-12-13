{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "c3bc46b53327944aca6d6f09486c3359dafcd9a822b64afdd90f1996a2c43c68",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "buffers": [
    {
      "name": "extra",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    },
    {
      "name": "points",
      "binding": 1,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "quad": {
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _122_view_proj : packoffset(c0);\n    float4 _122_cspace : packoffset(c4);\n    float4 _122_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic int fa_inst_index_v;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    float3 _86 = v.world_pos;\n    float2 _93 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xy + ((_86.xy * asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w) * ((asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f)) ? 0.0f : 1.0f));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvoid vert_main()\n{\n    fa_inst_index_v = gl_InstanceIndex;\n    float3 _219 = position;\n    float2 _220 = texcoord0;\n    float4 _221 = color0;\n    if (_122_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _132 = fa_srgb_to_linear(param);\n        float4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex _228 = { _219, _220, _221 };\n    QuadVertex param_1 = _228;\n    vertex(param_1);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _122_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _122_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _197 = mod(params0.x, 8.0f);\n    bool _200 = _197 < 0.5f;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 3.5f) && (_197 < 6.5f);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0f;\n    }\n    fa_fx_v = _212;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_inst_index_v = fa_inst_index_v;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _753_lit : packoffset(c0);\n    float4 _753_ambient : packoffset(c1);\n    float4 _753_normal_uv : packoffset(c2);\n    float4 _753_flat_ambient : packoffset(c3);\n    float4 _753_light_map : packoffset(c4);\n    float4 _753_light_pos[16] : packoffset(c5);\n    float4 _753_light_color[16] : packoffset(c21);\n    float4 _753_light_shadow_v[16] : packoffset(c37);\n    float4 _753_fog_col : packoffset(c53);\n    float4 _753_fog_b : packoffset(c54);\n    float4 _753_fog_c : packoffset(c55);\n    float4 _753_fog_eye : packoffset(c56);\n    float4 _753_fa_time : packoffset(c57);\n    float4 _753_fa_target : packoffset(c58);\n    float4 _753_fx_emit : packoffset(c59);\n    float4 _753_fx_emit_uv : packoffset(c60);\n    float4 _753_fx_rim : packoffset(c61);\n    float4 _753_fx_rim_uv : packoffset(c62);\n    float4 _753_light_cookie[16] : packoffset(c63);\n    float4 _753_light_cookie_xf[16] : packoffset(c79);\n    float4 _753_fa_scene : packoffset(c95);\n    float4 _753_fa_world_uv[3] : packoffset(c96);\n    float4 _753_gi_xf : packoffset(c99);\n    float4 _753_gi_p : packoffset(c100);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1110 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1120 = _1110 + dot(_1110, _1110.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1120.x + _1120.y) * _1120.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1205 = int(fa_fx_v + 0.5f);\n    int t = _1205;\n    int param = _1205;\n    float4 _1209 = fa_fx_texel(param);\n    float4 h0 = _1209;\n    fa_fx_glyph = _1209.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1236 = t;\n        int _1237 = _1236 + int(h0.x - 0.5f);\n        t = _1237;\n        int param_2 = _1237;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1245 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1250 = fa_fx_texel(param_4);\n    t += 3;\n    int _1257 = int(h0.x + 0.5f);\n    fa_fx_mask = _1257;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1250.xy;\n    float2 cell = gcell;\n    float2 _1272;\n    if (fa_fx_glyph)\n    {\n        _1272 = gframe.xy;\n    }\n    else\n    {\n        _1272 = _1245.xy;\n    }\n    float2 lo = _1272;\n    float2 _1283;\n    if (fa_fx_glyph)\n    {\n        _1283 = gframe.zw;\n    }\n    else\n    {\n        _1283 = _1245.zw;\n    }\n    float2 hi = _1283;\n    if (h0.y > 0.5f)\n    {\n        float2 _1299 = _1245.xy;\n        float2 _1302 = _1245.zw;\n        float2 _1306 = floor(((uv - _1299) / _1302) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1306;\n        float2 _1313 = _1299 + (_1306 * _1302);\n        lo = _1313;\n        hi = _1313 + _1250.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1257 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1257 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1257 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1257 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1257 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1257 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1257 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1257 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1461 = (_1257 & 256) != 0;\n    if (_1461)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1257 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1485 = (_1257 & 1024) != 0;\n    if (_1485)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1497 = (_1257 & 2048) != 0;\n    if (_1497)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1509 = (_1257 & 4096) != 0;\n    if (_1509)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1257 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1257 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1257 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1257 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1588 = (_1257 & 131072) != 0;\n    if (_1588)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1257 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1617 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1497)\n        {\n            float _1631 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1636 = (lo + hi) * 0.5f;\n            p = _1636 + ((p - _1636) * float2(1.0f / _1631, _1631));\n        }\n        if (_1588)\n        {\n            float _1656;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1656 = 1.0f - _1617.y;\n            }\n            else\n            {\n                _1656 = _1617.y;\n            }\n            float _1666 = clamp(_1656, 0.0f, 1.0f);\n            float2 _4571 = p;\n            _4571.x = _4571.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1666) * _1666) * fa_fx_upp.x);\n            p = _4571;\n        }\n        if (_1485)\n        {\n            float2 _1700 = (p - lo) / fa_fx_upp;\n            float _1705 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1709 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1700.y * _1705) + _1709), fa_fx_wave.y * sin((_1700.x * _1705) + _1709)) * fa_fx_upp);\n        }\n        if (_1461)\n        {\n            float _1754 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_1754, fa_fx_glitch.w);\n            float2 param_34 = float2(_1754 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4580 = p;\n                _4580.x = _4580.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4580;\n            }\n        }\n        if (_1509)\n        {\n            float2 _1803 = (p - lo) / fa_fx_upp;\n            float2 _1809 = (hi - lo) / fa_fx_upp;\n            float2 _1828 = lo + ((floor((floor(_1803 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1831 = _1803.x;\n            bool _1832 = _1831 >= 0.0f;\n            bool _1838;\n            if (_1832)\n            {\n                _1838 = _1803.y >= 0.0f;\n            }\n            else\n            {\n                _1838 = _1832;\n            }\n            bool _1846;\n            if (_1838)\n            {\n                _1846 = _1831 <= _1809.x;\n            }\n            else\n            {\n                _1846 = _1838;\n            }\n            bool _1854;\n            if (_1846)\n            {\n                _1854 = _1803.y <= _1809.y;\n            }\n            else\n            {\n                _1854 = _1846;\n            }\n            float2 _1856;\n            if (_1854)\n            {\n                float2 _1862 = fa_fx_upp * 0.5f;\n                _1856 = clamp(_1828, lo + _1862, hi - _1862);\n            }\n            else\n            {\n                _1856 = _1828;\n            }\n            p = _1856;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1878 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _1878.x);\n    }\n    float3 param = _1878.xyz;\n    float param_1 = xform.y;\n    float3 _1892 = fa_tex_fix(param, param_1);\n    return float4(_1892, _1878.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1904 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1910 = _1904.x;\n    bool _1912 = p.x >= (fa_fx_lo.x - _1910);\n    bool _1923;\n    if (_1912)\n    {\n        _1923 = p.y >= (fa_fx_lo.y - _1904.y);\n    }\n    else\n    {\n        _1923 = _1912;\n    }\n    bool _1934;\n    if (_1923)\n    {\n        _1934 = p.x <= (fa_fx_hi.x + _1910);\n    }\n    else\n    {\n        _1934 = _1923;\n    }\n    bool _1945;\n    if (_1934)\n    {\n        _1945 = p.y <= (fa_fx_hi.y + _1904.y);\n    }\n    else\n    {\n        _1945 = _1934;\n    }\n    return _1945;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1959;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _1965 = fa_linear_to_srgb(param);\n            _1959 = _1965;\n        }\n        else\n        {\n            _1959 = c;\n        }\n        float3 res = c;\n        int _1978 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _1978; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2002 = fa_fx_texel(param_2);\n            float3 param_3 = _2002.xyz;\n            float3 _2017 = scene_rgb(param_3);\n            res = lerp(res, _2017, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1959, fa_fx_texel(param_1).xyz))) * _2002.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4596 = t;\n        _4596.w = 0.0f;\n        t = _4596;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2087 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2091 = fa_fx_p - _2087;\n        float2 param_2 = _2091;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2097 = fa_fx_p + _2087;\n        float2 param_3 = _2097;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2091;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4598 = tr;\n            _4598.w = 0.0f;\n            tr = _4598;\n        }\n        float2 param_5 = _2097;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4600 = tb;\n            _4600.w = 0.0f;\n            tb = _4600;\n        }\n        float _2126 = max(t.w, max(tr.w, tb.w));\n        float3 _2147;\n        if (_2126 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2147 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2126.xxx;\n        }\n        else\n        {\n            _2147 = t.xyz;\n        }\n        t = float4(_2147, _2126);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2170 = fa_fx_recolor(param_6);\n        float4 _4611 = t;\n        _4611.x = _2170.x;\n        _4611.y = _2170.y;\n        _4611.z = _2170.z;\n        t = _4611;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _709 = tex.Sample(smp, p);\n    float3 param = _709.xyz;\n    float param_1 = xform.y;\n    float3 _719 = fa_tex_fix(param, param_1);\n    return float4(_719, _709.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2182;\n    if (fa_fx_v > 0.5f)\n    {\n        _2182 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2182 = tex_color(param);\n    }\n    return _2182;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3005 = (world_xy * _753_gi_xf.xy) + _753_gi_xf.zw;\n    float4 _3012 = fx_gi_tex.SampleLevel(light_smp, _3005, 0.0f);\n    float _3015 = _3005.x;\n    bool _3016 = _3015 >= 0.0f;\n    bool _3022;\n    if (_3016)\n    {\n        _3022 = _3005.y >= 0.0f;\n    }\n    else\n    {\n        _3022 = _3016;\n    }\n    bool _3028;\n    if (_3022)\n    {\n        _3028 = _3015 <= 1.0f;\n    }\n    else\n    {\n        _3028 = _3022;\n    }\n    bool _3034;\n    if (_3028)\n    {\n        _3034 = _3005.y <= 1.0f;\n    }\n    else\n    {\n        _3034 = _3028;\n    }\n    bool _3041;\n    if (_3034)\n    {\n        _3041 = _3012.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3041 = _3034;\n    }\n    float3 _3042;\n    if (_3041)\n    {\n        _3042 = (_3012.xyz / _3012.w.xxx) * _753_gi_p.x;\n    }\n    else\n    {\n        _3042 = 0.0f.xxx;\n    }\n    return _3042;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _200 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_200.x * 255.0f) + 0.5f) * 256.0f) + floor((_200.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0f * floor(_302 * 0.0009765625f));\n    float _315 = _312 + 1.0f;\n    float i1 = _315;\n    if (_315 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0f;\n    if (_352 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _363 = atan2(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0f)\n        {\n            _366 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875f;\n        float _385 = min((size * 10.0f) / _352, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0f * floor(_411 * 0.0009765625f));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _457 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _352)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _481 = 1.0f - (0.800000011920928955078125f * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _237 = atan2(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0f)\n    {\n        _240 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875f;\n    float _257 = min(floor(_252), 1023.0f);\n    float _264 = _257 + 1.0f;\n    float i1 = _264;\n    if (_264 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5f, 0.0f, 1.0f), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _562 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5f;\n    float2 c = float2(_566, 0.5f - _562.y);\n    bool _574 = _566 >= 0.0f;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0f;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0f;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0f;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    float2 _594 = c;\n    float2 _599 = clamp(_594, 0.001953125f.xx, 0.998046875f.xx);\n    c = _599;\n    return float3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_753_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _753_light_cookie[i];\n    float4 param_1 = _753_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2979 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2979.xy, 0.0f);\n    return cookie_value(param_3) * _2979.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3064 = _753_lit.y > 0.5f;\n    if (_3064)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _753_normal_uv.xy) + _753_normal_uv.zw, fa_fx_ddx * _753_normal_uv.xy, fa_fx_ddy * _753_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3100 = fa_tex_fix(param, param_1);\n        float3 _3103 = (_3100 * 2.0f) - 1.0f.xxx;\n        float _3110 = cos(params.y);\n        float _3112 = sin(params.y);\n        n = normalize(float3((float2(_3110, _3112) * _3103.x) + ((float2(-_3112, _3110) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3103.y), max(_3103.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3145 = !_3064;\n    bool _3151;\n    if (_3145)\n    {\n        _3151 = _753_lit.z > 0.5f;\n    }\n    else\n    {\n        _3151 = _3145;\n    }\n    float3 _3154;\n    if (_3151)\n    {\n        _3154 = _753_flat_ambient.xyz;\n    }\n    else\n    {\n        _3154 = _753_ambient.xyz;\n    }\n    float3 total = _3154;\n    if (_753_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3179;\n    if (_3151)\n    {\n        _3179 = _753_lit.z < 1.5f;\n    }\n    else\n    {\n        _3179 = _3151;\n    }\n    if (_3179)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _753_light_map.xy, 0.0f).xyz * _753_light_map.z);\n    }\n    float3 l;\n    float _3305;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3216;\n        if (!_3151)\n        {\n            _3216 = float(i) >= _753_lit.x;\n        }\n        else\n        {\n            _3216 = _3151;\n        }\n        if (_3216)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            l = _753_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3242 = _753_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3242) / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            float3 _3261 = float3(_3242, _753_light_pos[i].z);\n            l = _3261 / max(length(_3261), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _753_light_shadow_v[i].x;\n                float param_3 = _753_light_shadow_v[i].y;\n                float2 param_4 = -_3242;\n                float param_5 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3242;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3064)\n        {\n            _3305 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3305 = 1.0f;\n        }\n        total += (_753_light_color[i].xyz * (att * _3305));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3563 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3567 = uv * _3563;\n    float _3573 = _3563.x;\n    float _3575 = _3563.y;\n    float _3577 = clamp(shape_rs.x, 0.0f, min(_3573, _3575));\n    float2 _3588 = (abs(_3567) - _3563) + _3577.xx;\n    float d = (length(max(_3588, 0.0f.xx)) + min(max(_3588.x, _3588.y), 0.0f)) - _3577;\n    float ax = params.y;\n    bool _3609 = params.y > 15.0f;\n    if (_3609)\n    {\n        ax -= 20.0f;\n    }\n    float _3620;\n    if (ax <= (-1.5f))\n    {\n        _3620 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3620 = 0.0f;\n    }\n    if (_3620 > 0.0f)\n    {\n        float _3634 = _3620 * 0.5f;\n        d = abs(d + _3634) - _3634;\n    }\n    float _3642 = fwidth(d);\n    float _3643 = max(_3642, 9.9999997473787516355514526367188e-05f);\n    float _3653 = clamp(0.5f - (d / max(shape_rs.y, _3643)), 0.0f, 1.0f);\n    float _3658;\n    if (shape_rs.y > _3643)\n    {\n        _3658 = (_3653 * _3653) * (3.0f - (2.0f * _3653));\n    }\n    else\n    {\n        _3658 = _3653;\n    }\n    float4 c = color;\n    bool _3678 = (_3620 <= 0.0f) && (ax > (-0.5f));\n    if (_3678)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3692 = cos(ax);\n            float _3694 = sin(ax);\n            g = ((dot(_3567, float2(_3692, _3694)) / max((abs(_3692) * _3573) + (abs(_3694) * _3575), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3609)\n        {\n            float4 _3737 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3737;\n            float3 param = _3737.xyz;\n            float param_1 = xform.y;\n            float3 _3744 = fa_tex_fix(param, param_1);\n            float4 _4676 = c;\n            _4676.x = _3744.x;\n            _4676.y = _3744.y;\n            _4676.z = _3744.z;\n            c = _4676;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3756 = scene_rgb(param_2);\n            float4 _3781 = lerp(float4(color.xyz * color.w, color.w), float4(_3756 * color2.w, color2.w), g.xxxx);\n            float _3783 = _3781.w;\n            float3 _3785;\n            if (_3783 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3785 = _3781.xyz / _3783.xxx;\n            }\n            else\n            {\n                _3785 = color.xyz;\n            }\n            c = float4(_3785, _3783);\n        }\n    }\n    float4 _4685 = c;\n    _4685.w = _4685.w * _3658;\n    c = _4685;\n    if (_3678 || (shape_rs.y > 0.0f))\n    {\n        float _3826 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3835 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3835 + (_3826 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3841 = fa_srgb_to_linear(param_4);\n            float4 _4688 = c;\n            _4688.x = _3841.x;\n            _4688.y = _3841.y;\n            _4688.z = _3841.z;\n            c = _4688;\n        }\n        else\n        {\n            float4 _3851 = c;\n            float3 _3854 = _3851.xyz + (_3826 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4695 = _3851;\n            _4695.x = _3854.x;\n            _4695.y = _3854.y;\n            _4695.z = _3854.z;\n            c = _4695;\n        }\n        float4 _4700 = c;\n        _4700.w = clamp(_4700.w + ((_3826 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4700.w)), 0.0f, 1.0f);\n        c = _4700;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3342 = float2(_753_fx_rim_uv.x, 0.0f);\n    float4 _3346 = tex.SampleGrad(smp, fa_fx_p - _3342, fa_fx_ddx, fa_fx_ddy);\n    float _3347 = _3346.w;\n    float4 _3359 = tex.SampleGrad(smp, fa_fx_p + _3342, fa_fx_ddx, fa_fx_ddy);\n    float _3360 = _3359.w;\n    float2 _3368 = float2(0.0f, _753_fx_rim_uv.y);\n    float4 _3372 = tex.SampleGrad(smp, fa_fx_p - _3368, fa_fx_ddx, fa_fx_ddy);\n    float _3373 = _3372.w;\n    float4 _3385 = tex.SampleGrad(smp, fa_fx_p + _3368, fa_fx_ddx, fa_fx_ddy);\n    float _3386 = _3385.w;\n    float _3401 = _3347 - _3360;\n    float _3404 = _3386 - _3373;\n    float _3414 = cos(params.y);\n    float _3416 = sin(params.y);\n    float2 _3442 = ((float2(_3414, _3416) * _3401) + ((float2(-_3416, _3414) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3404)) / max(length(float2(_3401, _3404)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _753_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_753_light_pos[i].w < 0.0f)\n        {\n            to_l = _753_light_pos[i].xy / max(length(_753_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3488 = _753_light_pos[i].xy - world_xy;\n            float _3491 = length(_3488);\n            att = pow(clamp(1.0f - (_3491 / max(_753_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _753_light_color[i].w);\n            to_l = _3488 / max(_3491, 9.9999997473787516355514526367188e-05f).xx;\n            if (_753_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _753_light_shadow_v[i].x;\n                float param_1 = _753_light_shadow_v[i].y;\n                float2 param_2 = -_3488;\n                float param_3 = _753_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3488;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_753_light_color[i].xyz * (att * max(dot(_3442, to_l), 0.0f)));\n    }\n    return (sum * _753_fx_rim.xyz) * (a0 * (1.0f - min(min(_3347, _3360), min(_3373, _3386))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _759 = gl_FragCoord.xy * _753_fa_target.xy;\n    float _763 = _759.y;\n    return float2(_759.x, lerp(_763, 1.0f - _763, _753_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _801 = base_mode < 0.5f;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0f;\n    }\n    QuadInput _4534 = { uv, color, world_xy, fa_screen_uv(), _753_fa_time.x, base_mode, 0.0f.xxxx, _813 };\n    return _4534;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _867 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _872;\n    if (fa_fx_glyph)\n    {\n        _872 = _867.x;\n    }\n    else\n    {\n        _872 = _867.w;\n    }\n    bool _885 = p.x >= lo.x;\n    bool _893;\n    if (_885)\n    {\n        _893 = p.y >= lo.y;\n    }\n    else\n    {\n        _893 = _885;\n    }\n    bool _901;\n    if (_893)\n    {\n        _901 = p.x <= hi.x;\n    }\n    else\n    {\n        _901 = _893;\n    }\n    bool _909;\n    if (_901)\n    {\n        _909 = p.y <= hi.y;\n    }\n    else\n    {\n        _909 = _901;\n    }\n    return _909 ? _872 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1134 = floor(p);\n    float2 _1137 = frac(p);\n    float2 _1146 = (_1137 * _1137) * (3.0f.xx - (_1137 * 2.0f));\n    float2 param = _1134;\n    float2 param_1 = _1134 + float2(1.0f, 0.0f);\n    float _1157 = _1146.x;\n    float2 param_2 = _1134 + float2(0.0f, 1.0f);\n    float2 param_3 = _1134 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1157), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1157), _1146.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _918 = float((i % 3) - 1);\n    float2 d = float2(_918, float((i / 3) - 1));\n    bool _926 = _918 != 0.0f;\n    bool _932;\n    if (_926)\n    {\n        _932 = d.y != 0.0f;\n    }\n    else\n    {\n        _932 = _926;\n    }\n    if (_932 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _962;\n    float _1014;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _962 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _962 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _962;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _962) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1012 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1014 = min(m, _1012);\n            }\n            else\n            {\n                _1014 = max(m, _1012);\n            }\n            m = _1014;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1035 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1051 = (radius * float(k)) / _1035;\n        float _1058 = 1.0f - (float(k - 1) / _1035);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1051) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1058 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1035 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2206 = fa_fx_p - fa_fx_lo;\n    float2 _2211 = _2206 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2215 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2216 = fa_fx_lo - _2215;\n    float2 _2221 = fa_fx_hi + _2215;\n    bool _2227 = fa_fx_p.x >= _2216.x;\n    bool _2235;\n    if (_2227)\n    {\n        _2235 = fa_fx_p.y >= _2216.y;\n    }\n    else\n    {\n        _2235 = _2227;\n    }\n    bool _2243;\n    if (_2235)\n    {\n        _2243 = fa_fx_p.x <= _2221.x;\n    }\n    else\n    {\n        _2243 = _2235;\n    }\n    bool _2251;\n    if (_2243)\n    {\n        _2251 = fa_fx_p.y <= _2221.y;\n    }\n    else\n    {\n        _2251 = _2243;\n    }\n    bool inside = _2251;\n    bool _2253 = !_2251;\n    bool _2259;\n    if (_2253)\n    {\n        _2259 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2259 = _2253;\n    }\n    if (_2259)\n    {\n        float2 _2266 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2266;\n        bool _2271 = fa_fx_in(param);\n        bool _2280;\n        if (!_2271)\n        {\n            float2 param_1 = fa_fx_p + _2266;\n            _2280 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2280 = _2271;\n        }\n        inside = _2280;\n    }\n    float _2283;\n    if (inside)\n    {\n        _2283 = c.w;\n    }\n    else\n    {\n        _2283 = 0.0f;\n    }\n    float alpha = _2283;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2216;\n    float2 param_4 = _2221;\n    float _2300 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2206) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2343 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2350 = smoothstep(_2343, _2343 + 0.0199999995529651641845703125f, n);\n        float _2354 = _2343 + fa_fx_dis_b.x;\n        alpha *= _2350;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2374 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2374, (((1.0f - smoothstep(_2354, _2354 + 0.0199999995529651641845703125f, n)) * _2350) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2413 = ((dot(_2211 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2424 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2430 = smoothstep(_2424, _2424 + 0.0199999995529651641845703125f, _2413);\n        float _2434 = _2424 + fa_fx_burn_c.x;\n        alpha *= _2430;\n        float3 _2474 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2478 = scene_rgb(param_7);\n        float3 _2481 = lerp(_2474, _2478, ((((1.0f - smoothstep(_2434, _2434 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2413)) * _2430) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2481;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2486 = scene_rgb(param_8);\n        rgb = lerp(_2481, _2486, (((1.0f - smoothstep(_2434, _2434 + 0.0199999995529651641845703125f, _2413)) * _2430) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2503 = cos(fa_fx_grad_b.w);\n        float _2506 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2211 - 0.5f.xx, float2(_2503, _2506)) / ((abs(_2503) + abs(_2506)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2534 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2534, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2569 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n        float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2585 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2585 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2569))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2569), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2216;\n        float2 param_14 = _2221;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2644 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2644, ((_2300 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2663 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2663, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2696 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2701 = 0.5f * _2696;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2719 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2719, ((1.0f - smoothstep(0.0f, _2701, abs(((dot(_2211 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2696, 1.0f + _2701, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2729;\n    if (fa_fx_pass == 2)\n    {\n        _2729 = 0.0f;\n    }\n    else\n    {\n        _2729 = color.w * fade;\n    }\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2756 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2760 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2760;\n        float2 param_23 = _2216;\n        float2 param_24 = _2221;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2756; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2760 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2216;\n            float2 param_29 = _2221;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2812 = ((s / (2.0f + float(_2756))) * fa_fx_shad_a.w) * _2729;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2816 = scene_rgb(param_30);\n        acc = float4(_2816 * _2812, _2812);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2216;\n        float2 param_33 = _2221;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2852 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2729;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2856 = scene_rgb(param_37);\n        acc = float4(_2856 * _2852, _2852) + (acc * (1.0f - _2852));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2216;\n        float2 param_40 = _2221;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2901 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2300)) * fa_fx_outl_a.w) * _2729;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2905 = scene_rgb(param_45);\n        acc = float4(_2905 * _2901, _2901) + (acc * (1.0f - _2901));\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _2930 = acc;\n    float4 _2934 = float4(rgb * alpha, alpha) + (_2930 * (1.0f - alpha));\n    acc = _2934;\n    float3 _2938;\n    if (_2934.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2938 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2938 = rgb;\n    }\n    return float4(_2938, acc.w);\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3880 = fa_fx_v > 0.5f;\n    if (_3880)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3892 = params.x > 31.5f;\n    if (_3892)\n    {\n        mode -= 32.0f;\n    }\n    float _3900 = mode;\n    bool _3902 = _3900 > 15.5f;\n    if (_3902)\n    {\n        mode -= 16.0f;\n    }\n    float _3910 = mode;\n    bool _3912 = _3910 > 7.5f;\n    if (_3912)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3902)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3902)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3970 = fa_fx_color();\n                float4 _3972 = _3970 * color;\n                float4 param_4 = _3972;\n                float param_5 = mode;\n                float _3979 = _3972.w;\n                frag_color = float4(lit_color(param_4, param_5), _3979);\n                if (_753_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3979;\n                    float param_7 = mode;\n                    float4 _3995 = frag_color;\n                    float3 _3997 = _3995.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3997.x;\n                    frag_color.y = _3997.y;\n                    frag_color.z = _3997.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_3880)\n                    {\n                        float4 _4014 = fa_fx_picture();\n                        float3 param_8 = color.xyz;\n                        float3 _4018 = fa_fx_recolor(param_8);\n                        frag_color = float4(_4018 * _4014.xyz, color.w * _4014.w);\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4050 = length(uv);\n                    float _4053 = fwidth(_4050);\n                    float _4054 = max(_4053, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4050) / _4054) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4050) / _4054) + 0.5f, 0.0f, 1.0f) * clamp(((_4050 - params.y) / _4054) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4094 = clamp(1.0f - _4050, 0.0f, 1.0f);\n                            cov = (_4094 * _4094) * (3.0f - (2.0f * _4094));\n                        }\n                    }\n                    float3 _4103;\n                    if (_3902)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4103 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4103 = color.xyz;\n                    }\n                    frag_color = float4(_4103, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_753_fx_emit.w > 0.5f)\n    {\n        float3 e = _753_fx_emit.xyz;\n        if (_753_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _753_fx_emit_uv.xy) + _753_fx_emit_uv.zw, fa_fx_ddx * _753_fx_emit_uv.xy, fa_fx_ddy * _753_fx_emit_uv.xy).xyz;\n            float param_12 = _753_fx_emit.w - 2.0f;\n            float3 _4168 = fa_tex_fix(param_11, param_12);\n            e *= _4168;\n        }\n        float4 _4172 = frag_color;\n        float3 _4174 = _4172.xyz + e;\n        frag_color.x = _4174.x;\n        frag_color.y = _4174.y;\n        frag_color.z = _4174.z;\n    }\n    float param_13 = mode;\n    QuadInput _4184 = fa_quad_input(param_13);\n    float4 _4514 = frag_color;\n    fa_inst_load();\n    QuadInput _4513 = { fa_fx_p, _4184.color, _4184.world_pos, _4184.screen_uv, _4184.time, _4184.mode, _4184.custom, _4184.life };\n    QuadInput param_14 = _4513;\n    QuadSurface _4516 = { _4514 };\n    QuadSurface param_15 = _4516;\n    fragment(param_14, param_15);\n    _4514 = param_15.color;\n    frag_color = param_15.color;\n    if (_3880)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3892)\n    {\n        float4 _4209 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4214 = scene_rgb(param_17);\n        float3 _4218 = lerp(_4209.xyz, _4214, color2.w.xxx);\n        frag_color.x = _4218.x;\n        frag_color.y = _4218.y;\n        frag_color.z = _4218.z;\n    }\n    if (_3912)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4241 = _753_fog_col.w > 0.0f;\n    bool _4249;\n    if (!_4241)\n    {\n        _4249 = _753_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4249 = _4241;\n    }\n    if (_4249)\n    {\n        float3 _4263 = float3(world_xy, world_z) - _753_fog_eye.xyz;\n        float _4269 = dot(_4263, _753_fog_c.xyz);\n        bool _4273 = _753_fog_c.w > 0.5f;\n        float _4274;\n        if (_4273)\n        {\n            _4274 = _4269;\n        }\n        else\n        {\n            _4274 = length(_4263);\n        }\n        float _4286 = _4274 - _753_fog_b.x;\n        if (_4286 > 0.0f)\n        {\n            float _4295 = _753_fog_col.w * _4286;\n            float tau = _4295 * _4295;\n            if (_753_fog_b.y > 0.0f)\n            {\n                float _4311;\n                if (_4273)\n                {\n                    _4311 = world_xy.y - (_753_fog_c.y * _4269);\n                }\n                else\n                {\n                    _4311 = _753_fog_eye.y;\n                }\n                float _4332 = lerp(_4311, world_xy.y, clamp(_753_fog_b.x / _4274, 0.0f, 1.0f));\n                float _4336 = world_xy.y - _4332;\n                float _4341 = _4332 - _753_fog_b.z;\n                float _4346 = world_xy.y - _753_fog_b.z;\n                bool _4349 = _4341 <= 0.0f;\n                bool _4350 = !_4349;\n                bool _4356;\n                if (_4350)\n                {\n                    _4356 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4356 = _4349;\n                }\n                float _4357;\n                if (_4356)\n                {\n                    _4357 = _753_fog_b.y;\n                }\n                else\n                {\n                    _4357 = _753_fog_b.y * exp(-min(_753_fog_b.w * _4341, 80.0f));\n                }\n                bool _4384;\n                if (_4350)\n                {\n                    _4384 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4384 = _4349;\n                }\n                float _4385;\n                if (_4384)\n                {\n                    _4385 = _753_fog_b.y * _4341;\n                }\n                else\n                {\n                    _4385 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4341, 80.0f)))) / _753_fog_b.w;\n                }\n                bool _4410 = _4346 <= 0.0f;\n                bool _4417;\n                if (!_4410)\n                {\n                    _4417 = _753_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4417 = _4410;\n                }\n                float _4418;\n                if (_4417)\n                {\n                    _4418 = _753_fog_b.y * _4346;\n                }\n                else\n                {\n                    _4418 = (_753_fog_b.y * (1.0f - exp(-min(_753_fog_b.w * _4346, 80.0f)))) / _753_fog_b.w;\n                }\n                float _4445;\n                if (abs(_4336) < 0.001000000047497451305389404296875f)\n                {\n                    _4445 = _4357;\n                }\n                else\n                {\n                    _4445 = (_4418 - _4385) / _4336;\n                }\n                tau += (_4286 * max(_4445, 0.0f));\n            }\n            float4 _4468 = frag_color;\n            float3 _4476 = lerp(_4468.xyz, _753_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4476.x;\n            frag_color.y = _4476.y;\n            frag_color.z = _4476.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_target : packoffset(c58);\n    float4 _131_fx_emit : packoffset(c59);\n    float4 _131_fx_emit_uv : packoffset(c60);\n    float4 _131_fx_rim : packoffset(c61);\n    float4 _131_fx_rim_uv : packoffset(c62);\n    float4 _131_light_cookie[16] : packoffset(c63);\n    float4 _131_light_cookie_xf[16] : packoffset(c79);\n    float4 _131_fa_scene : packoffset(c95);\n    float4 _131_fa_world_uv[3] : packoffset(c96);\n    float4 _131_gi_xf : packoffset(c99);\n    float4 _131_gi_p : packoffset(c100);\n};\n\nByteAddressBuffer points : register(t1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _138 = gl_FragCoord.xy * _131_fa_target.xy;\n    float _144 = _138.y;\n    return float2(_138.x, lerp(_144, 1.0f - _144, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5f;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0f;\n    }\n    QuadInput _334 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _200 };\n    return _334;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nvoid frag_main()\n{\n    float4 _242 = tex.Sample(smp, uv);\n    float3 param = _242.xyz;\n    float param_1 = xform.y;\n    float3 _253 = fa_tex_fix(param, param_1);\n    frag_color = float4(_253, _242.w) * color;\n    float param_2 = 0.0f;\n    float4 _314 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _316 = { _314 };\n    QuadSurface param_4 = _316;\n    fragment(param_3, param_4);\n    _314 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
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
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "hlsl_register_t_n": 0
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "hlsl_register_t_n": 1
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
