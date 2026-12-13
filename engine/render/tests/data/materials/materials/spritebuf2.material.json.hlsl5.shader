{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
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
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _122_view_proj : packoffset(c0);\n    float4 _122_cspace : packoffset(c4);\n    float4 _122_fa_time : packoffset(c5);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic int fa_inst_index_v;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    float3 _86 = v.world_pos;\n    float2 _93 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xy + ((_86.xy * asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w) * ((asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f)) ? 0.0f : 1.0f));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvoid vert_main()\n{\n    fa_inst_index_v = gl_InstanceIndex;\n    float3 _219 = position;\n    float2 _220 = texcoord0;\n    float4 _221 = color0;\n    if (_122_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _132 = fa_srgb_to_linear(param);\n        float4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex _228 = { _219, _220, _221 };\n    QuadVertex param_1 = _228;\n    vertex(param_1);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _122_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _122_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _197 = mod(params0.x, 8.0f);\n    bool _200 = _197 < 0.5f;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 4.5f) && (_197 < 6.5f);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0f;\n    }\n    fa_fx_v = _212;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_inst_index_v = fa_inst_index_v;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _750_lit : packoffset(c0);\n    float4 _750_ambient : packoffset(c1);\n    float4 _750_normal_uv : packoffset(c2);\n    float4 _750_flat_ambient : packoffset(c3);\n    float4 _750_light_map : packoffset(c4);\n    float4 _750_light_pos[16] : packoffset(c5);\n    float4 _750_light_color[16] : packoffset(c21);\n    float4 _750_light_shadow_v[16] : packoffset(c37);\n    float4 _750_fog_col : packoffset(c53);\n    float4 _750_fog_b : packoffset(c54);\n    float4 _750_fog_c : packoffset(c55);\n    float4 _750_fog_eye : packoffset(c56);\n    float4 _750_fa_time : packoffset(c57);\n    float4 _750_fa_target : packoffset(c58);\n    float4 _750_fx_emit : packoffset(c59);\n    float4 _750_fx_emit_uv : packoffset(c60);\n    float4 _750_fx_rim : packoffset(c61);\n    float4 _750_fx_rim_uv : packoffset(c62);\n    float4 _750_light_cookie[16] : packoffset(c63);\n    float4 _750_light_cookie_xf[16] : packoffset(c79);\n    float4 _750_fa_scene : packoffset(c95);\n    float4 _750_fa_world_uv[3] : packoffset(c96);\n    float4 _750_gi_xf : packoffset(c99);\n    float4 _750_gi_p : packoffset(c100);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> shadow_tex : register(t3);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t8);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float fa_fx_time;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1076 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1086 = _1076 + dot(_1076, _1076.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1086.x + _1086.y) * _1086.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1171 = int(fa_fx_v + 0.5f);\n    int t = _1171;\n    int param = _1171;\n    float4 _1175 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    float4 _1180 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    float4 _1185 = fa_fx_texel(param_2);\n    t += 3;\n    int _1192 = int(_1175.x + 0.5f);\n    fa_fx_mask = _1192;\n    fa_fx_grain = _1175.z;\n    fa_fx_time = _1175.w;\n    fa_fx_upp = _1185.xy;\n    float2 cell = 0.0f.xx;\n    float2 _1211 = _1180.xy;\n    float2 lo = _1211;\n    float2 _1214 = _1180.zw;\n    float2 hi = _1214;\n    if (_1175.y > 0.5f)\n    {\n        float2 _1229 = floor(((uv - _1211) / _1214) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1229;\n        float2 _1236 = _1211 + (_1229 * _1214);\n        lo = _1236;\n        hi = _1236 + _1185.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1192 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1192 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1192 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1192 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1192 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1192 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1192 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1192 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1384 = (_1192 & 256) != 0;\n    if (_1384)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1192 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1408 = (_1192 & 1024) != 0;\n    if (_1408)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1420 = (_1192 & 2048) != 0;\n    if (_1420)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1432 = (_1192 & 4096) != 0;\n    if (_1432)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1192 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1192 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1192 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1192 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1511 = (_1192 & 131072) != 0;\n    if (_1511)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1192 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1540 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1420)\n        {\n            float _1558 = 1.0f + (fa_fx_wob.x * sin((6.283185482025146484375f * fa_fx_wob.y) * fa_fx_time));\n            float2 _1563 = (lo + hi) * 0.5f;\n            p = _1563 + ((p - _1563) * float2(1.0f / _1558, _1558));\n        }\n        if (_1511)\n        {\n            float _1583;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1583 = 1.0f - _1540.y;\n            }\n            else\n            {\n                _1583 = _1540.y;\n            }\n            float _1593 = clamp(_1583, 0.0f, 1.0f);\n            float2 _4436 = p;\n            _4436.x = _4436.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375f * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125f))) + fa_fx_wind.z) * _1593) * _1593) * fa_fx_upp.x);\n            p = _4436;\n        }\n        if (_1408)\n        {\n            float2 _1634 = (p - lo) / fa_fx_upp;\n            float _1639 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _1645 = (6.283185482025146484375f * fa_fx_wave.w) * fa_fx_time;\n            p += (float2(fa_fx_wave.x * sin((_1634.y * _1639) + _1645), fa_fx_wave.y * sin((_1634.x * _1639) + _1645)) * fa_fx_upp);\n        }\n        if (_1384)\n        {\n            float _1690 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float _1697 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0f);\n            float2 param_31 = float2(_1690, _1697);\n            float2 param_32 = float2(_1690 + 37.0f, _1697 + 11.0f);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                float2 _4445 = p;\n                _4445.x = _4445.x + ((((fa_fx_hash(param_32) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4445;\n            }\n        }\n        if (_1432)\n        {\n            float2 _1743 = (p - lo) / fa_fx_upp;\n            float2 _1749 = (hi - lo) / fa_fx_upp;\n            float2 _1768 = lo + ((floor((floor(_1743 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _1771 = _1743.x;\n            bool _1772 = _1771 >= 0.0f;\n            bool _1778;\n            if (_1772)\n            {\n                _1778 = _1743.y >= 0.0f;\n            }\n            else\n            {\n                _1778 = _1772;\n            }\n            bool _1786;\n            if (_1778)\n            {\n                _1786 = _1771 <= _1749.x;\n            }\n            else\n            {\n                _1786 = _1778;\n            }\n            bool _1794;\n            if (_1786)\n            {\n                _1794 = _1743.y <= _1749.y;\n            }\n            else\n            {\n                _1794 = _1786;\n            }\n            float2 _1796;\n            if (_1794)\n            {\n                float2 _1802 = fa_fx_upp * 0.5f;\n                _1796 = clamp(_1768, lo + _1802, hi - _1802);\n            }\n            else\n            {\n                _1796 = _1768;\n            }\n            p = _1796;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _1818 = tex.SampleLevel(smp, p, 0.0f);\n    float3 param = _1818.xyz;\n    float param_1 = xform.y;\n    float3 _1825 = fa_tex_fix(param, param_1);\n    return float4(_1825, _1818.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _1837 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _1843 = _1837.x;\n    bool _1845 = p.x >= (fa_fx_lo.x - _1843);\n    bool _1856;\n    if (_1845)\n    {\n        _1856 = p.y >= (fa_fx_lo.y - _1837.y);\n    }\n    else\n    {\n        _1856 = _1845;\n    }\n    bool _1867;\n    if (_1856)\n    {\n        _1867 = p.x <= (fa_fx_hi.x + _1843);\n    }\n    else\n    {\n        _1867 = _1856;\n    }\n    bool _1878;\n    if (_1867)\n    {\n        _1878 = p.y <= (fa_fx_hi.y + _1837.y);\n    }\n    else\n    {\n        _1878 = _1867;\n    }\n    return _1878;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4459 = t;\n        _4459.w = 0.0f;\n        t = _4459;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _1905 = fa_fx_split.xy * fa_fx_upp;\n        float2 _1909 = fa_fx_p - _1905;\n        float2 param_2 = _1909;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _1915 = fa_fx_p + _1905;\n        float2 param_3 = _1915;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _1909;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4461 = tr;\n            _4461.w = 0.0f;\n            tr = _4461;\n        }\n        float2 param_5 = _1915;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4463 = tb;\n            _4463.w = 0.0f;\n            tb = _4463;\n        }\n        float _1944 = max(t.w, max(tr.w, tb.w));\n        float3 _1965;\n        if (_1944 > 9.9999997473787516355514526367188e-06f)\n        {\n            _1965 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _1944.xxx;\n        }\n        else\n        {\n            _1965 = t.xyz;\n        }\n        t = float4(_1965, _1944);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _1990;\n        if (xform.x > 0.5f)\n        {\n            float3 param_6 = max(t.xyz, 0.0f.xxx);\n            float3 _1997 = fa_linear_to_srgb(param_6);\n            _1990 = _1997;\n        }\n        else\n        {\n            _1990 = t.xyz;\n        }\n        float3 res = t.xyz;\n        int _2012 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2012; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2036 = fa_fx_texel(param_8);\n            float3 param_9 = _2036.xyz;\n            float3 _2051 = scene_rgb(param_9);\n            res = lerp(res, _2051, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1990, fa_fx_texel(param_7).xyz))) * _2036.w) * fa_fx_pal_h.x).xxx);\n        }\n        float4 _4475 = t;\n        _4475.x = res.x;\n        _4475.y = res.y;\n        _4475.z = res.z;\n        t = _4475;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        float4 _2078 = t;\n        float3 _2101 = ((_2078.xyz * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, _2078.xyz) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, _2078.xyz) * (1.0f - fa_fx_hue.x)));\n        float4 _4482 = _2078;\n        _4482.x = _2101.x;\n        _4482.y = _2101.y;\n        _4482.z = _2101.z;\n        t = _4482;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _706 = tex.Sample(smp, p);\n    float3 param = _706.xyz;\n    float param_1 = xform.y;\n    float3 _716 = fa_tex_fix(param, param_1);\n    return float4(_716, _706.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2113;\n    if (fa_fx_v > 0.5f)\n    {\n        _2113 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2113 = tex_color(param);\n    }\n    return _2113;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _2932 = (world_xy * _750_gi_xf.xy) + _750_gi_xf.zw;\n    float4 _2939 = fx_gi_tex.SampleLevel(light_smp, _2932, 0.0f);\n    float _2942 = _2932.x;\n    bool _2943 = _2942 >= 0.0f;\n    bool _2949;\n    if (_2943)\n    {\n        _2949 = _2932.y >= 0.0f;\n    }\n    else\n    {\n        _2949 = _2943;\n    }\n    bool _2955;\n    if (_2949)\n    {\n        _2955 = _2942 <= 1.0f;\n    }\n    else\n    {\n        _2955 = _2949;\n    }\n    bool _2961;\n    if (_2955)\n    {\n        _2961 = _2932.y <= 1.0f;\n    }\n    else\n    {\n        _2961 = _2955;\n    }\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2939.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    float3 _2969;\n    if (_2968)\n    {\n        _2969 = (_2939.xyz / _2939.w.xxx) * _750_gi_p.x;\n    }\n    else\n    {\n        _2969 = 0.0f.xxx;\n    }\n    return _2969;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _197 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_197.x * 255.0f) + 0.5f) * 256.0f) + floor((_197.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0f * floor(_299 * 0.0009765625f));\n    float _312 = _309 + 1.0f;\n    float i1 = _312;\n    if (_312 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _299);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _349 = length(d);\n    float result = 1.0f;\n    if (_349 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _360 = atan2(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0f)\n        {\n            _363 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875f;\n        float _382 = min((size * 10.0f) / _349, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0f * floor(_408 * 0.0009765625f));\n            float _422 = shadow_texel(param, param_1) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _454 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _349)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _478 = 1.0f - (0.800000011920928955078125f * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _234 = atan2(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0f)\n    {\n        _237 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875f;\n    float _254 = min(floor(_249), 1023.0f);\n    float _261 = _254 + 1.0f;\n    float i1 = _261;\n    if (_261 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _221) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _221) + 0.5f, 0.0f, 1.0f), _249 - _254);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _559 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5f;\n    float2 c = float2(_563, 0.5f - _559.y);\n    bool _571 = _563 >= 0.0f;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0f;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0f;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0f;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    float2 _591 = c;\n    float2 _596 = clamp(_591, 0.001953125f.xx, 0.998046875f.xx);\n    c = _596;\n    return float3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_750_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _750_light_cookie[i];\n    float4 param_1 = _750_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _2906 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _2906.xy, 0.0f);\n    return cookie_value(param_3) * _2906.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _2991 = _750_lit.y > 0.5f;\n    if (_2991)\n    {\n        float3 param = normal_tex.Sample(smp, (fa_fx_p * _750_normal_uv.xy) + _750_normal_uv.zw).xyz;\n        float param_1 = xform.z;\n        float3 _3015 = fa_tex_fix(param, param_1);\n        float3 _3018 = (_3015 * 2.0f) - 1.0f.xxx;\n        float _3025 = cos(params.y);\n        float _3027 = sin(params.y);\n        n = normalize(float3((float2(_3025, _3027) * _3018.x) + ((float2(-_3027, _3025) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3018.y), max(_3018.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3060 = !_2991;\n    bool _3066;\n    if (_3060)\n    {\n        _3066 = _750_lit.z > 0.5f;\n    }\n    else\n    {\n        _3066 = _3060;\n    }\n    float3 _3069;\n    if (_3066)\n    {\n        _3069 = _750_flat_ambient.xyz;\n    }\n    else\n    {\n        _3069 = _750_ambient.xyz;\n    }\n    float3 total = _3069;\n    if (_750_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3094;\n    if (_3066)\n    {\n        _3094 = _750_lit.z < 1.5f;\n    }\n    else\n    {\n        _3094 = _3066;\n    }\n    if (_3094)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _750_light_map.xy, 0.0f).xyz * _750_light_map.z);\n    }\n    float3 l;\n    float _3220;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3131;\n        if (!_3066)\n        {\n            _3131 = float(i) >= _750_lit.x;\n        }\n        else\n        {\n            _3131 = _3066;\n        }\n        if (_3131)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_750_light_pos[i].w < 0.0f)\n        {\n            l = _750_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3157 = _750_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3157) / max(_750_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _750_light_color[i].w);\n            float3 _3176 = float3(_3157, _750_light_pos[i].z);\n            l = _3176 / max(length(_3176), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_750_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _750_light_shadow_v[i].x;\n                float param_3 = _750_light_shadow_v[i].y;\n                float2 param_4 = -_3157;\n                float param_5 = _750_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3157;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2991)\n        {\n            _3220 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3220 = 1.0f;\n        }\n        total += (_750_light_color[i].xyz * (att * _3220));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3470 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3474 = uv * _3470;\n    float _3480 = _3470.x;\n    float _3482 = _3470.y;\n    float _3484 = clamp(shape_rs.x, 0.0f, min(_3480, _3482));\n    float2 _3495 = (abs(_3474) - _3470) + _3484.xx;\n    float d = (length(max(_3495, 0.0f.xx)) + min(max(_3495.x, _3495.y), 0.0f)) - _3484;\n    float ax = params.y;\n    bool _3516 = params.y > 15.0f;\n    if (_3516)\n    {\n        ax -= 20.0f;\n    }\n    float _3527;\n    if (ax <= (-1.5f))\n    {\n        _3527 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3527 = 0.0f;\n    }\n    if (_3527 > 0.0f)\n    {\n        float _3541 = _3527 * 0.5f;\n        d = abs(d + _3541) - _3541;\n    }\n    float _3549 = fwidth(d);\n    float _3550 = max(_3549, 9.9999997473787516355514526367188e-05f);\n    float _3560 = clamp(0.5f - (d / max(shape_rs.y, _3550)), 0.0f, 1.0f);\n    float _3565;\n    if (shape_rs.y > _3550)\n    {\n        _3565 = (_3560 * _3560) * (3.0f - (2.0f * _3560));\n    }\n    else\n    {\n        _3565 = _3560;\n    }\n    float4 c = color;\n    bool _3585 = (_3527 <= 0.0f) && (ax > (-0.5f));\n    if (_3585)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3599 = cos(ax);\n            float _3601 = sin(ax);\n            g = ((dot(_3474, float2(_3599, _3601)) / max((abs(_3599) * _3480) + (abs(_3601) * _3482), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3516)\n        {\n            float4 _3644 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _3644;\n            float3 param = _3644.xyz;\n            float param_1 = xform.y;\n            float3 _3651 = fa_tex_fix(param, param_1);\n            float4 _4546 = c;\n            _4546.x = _3651.x;\n            _4546.y = _3651.y;\n            _4546.z = _3651.z;\n            c = _4546;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _3663 = scene_rgb(param_2);\n            float4 _3688 = lerp(float4(color.xyz * color.w, color.w), float4(_3663 * color2.w, color2.w), g.xxxx);\n            float _3690 = _3688.w;\n            float3 _3692;\n            if (_3690 > 9.9999997473787516355514526367188e-06f)\n            {\n                _3692 = _3688.xyz / _3690.xxx;\n            }\n            else\n            {\n                _3692 = color.xyz;\n            }\n            c = float4(_3692, _3690);\n        }\n    }\n    float4 _4555 = c;\n    _4555.w = _4555.w * _3565;\n    c = _4555;\n    if (_3585 || (shape_rs.y > 0.0f))\n    {\n        float _3733 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _3742 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _3742 + (_3733 * 0.0039215688593685626983642578125f).xxx;\n            float3 _3748 = fa_srgb_to_linear(param_4);\n            float4 _4558 = c;\n            _4558.x = _3748.x;\n            _4558.y = _3748.y;\n            _4558.z = _3748.z;\n            c = _4558;\n        }\n        else\n        {\n            float4 _3758 = c;\n            float3 _3761 = _3758.xyz + (_3733 * 0.0039215688593685626983642578125f).xxx;\n            float4 _4565 = _3758;\n            _4565.x = _3761.x;\n            _4565.y = _3761.y;\n            _4565.z = _3761.z;\n            c = _4565;\n        }\n        float4 _4570 = c;\n        _4570.w = clamp(_4570.w + ((_3733 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _4570.w)), 0.0f, 1.0f);\n        c = _4570;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3257 = float2(_750_fx_rim_uv.x, 0.0f);\n    float4 _3259 = tex.Sample(smp, fa_fx_p - _3257);\n    float _3260 = _3259.w;\n    float4 _3270 = tex.Sample(smp, fa_fx_p + _3257);\n    float _3271 = _3270.w;\n    float2 _3279 = float2(0.0f, _750_fx_rim_uv.y);\n    float4 _3281 = tex.Sample(smp, fa_fx_p - _3279);\n    float _3282 = _3281.w;\n    float4 _3292 = tex.Sample(smp, fa_fx_p + _3279);\n    float _3293 = _3292.w;\n    float _3308 = _3260 - _3271;\n    float _3311 = _3293 - _3282;\n    float _3321 = cos(params.y);\n    float _3323 = sin(params.y);\n    float2 _3349 = ((float2(_3321, _3323) * _3308) + ((float2(-_3323, _3321) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3311)) / max(length(float2(_3308, _3311)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _750_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_750_light_pos[i].w < 0.0f)\n        {\n            to_l = _750_light_pos[i].xy / max(length(_750_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3395 = _750_light_pos[i].xy - world_xy;\n            float _3398 = length(_3395);\n            att = pow(clamp(1.0f - (_3398 / max(_750_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _750_light_color[i].w);\n            to_l = _3395 / max(_3398, 9.9999997473787516355514526367188e-05f).xx;\n            if (_750_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _750_light_shadow_v[i].x;\n                float param_1 = _750_light_shadow_v[i].y;\n                float2 param_2 = -_3395;\n                float param_3 = _750_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3395;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_750_light_color[i].xyz * (att * max(dot(_3349, to_l), 0.0f)));\n    }\n    return (sum * _750_fx_rim.xyz) * (a0 * (1.0f - min(min(_3260, _3271), min(_3282, _3293))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _756 = gl_FragCoord.xy * _750_fa_target.xy;\n    float _760 = _756.y;\n    return float2(_756.x, lerp(_760, 1.0f - _760, _750_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _798 = base_mode < 0.5f;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0f;\n    }\n    QuadInput _4404 = { uv, color, world_xy, fa_screen_uv(), _750_fa_time.x, base_mode, 0.0f.xxxx, _810 };\n    return _4404;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    bool _870 = p.x >= lo.x;\n    bool _878;\n    if (_870)\n    {\n        _878 = p.y >= lo.y;\n    }\n    else\n    {\n        _878 = _870;\n    }\n    bool _886;\n    if (_878)\n    {\n        _886 = p.x <= hi.x;\n    }\n    else\n    {\n        _886 = _878;\n    }\n    bool _894;\n    if (_886)\n    {\n        _894 = p.y <= hi.y;\n    }\n    else\n    {\n        _894 = _886;\n    }\n    return _894 ? tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f).w : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1100 = floor(p);\n    float2 _1103 = frac(p);\n    float2 _1112 = (_1103 * _1103) * (3.0f.xx - (_1103 * 2.0f));\n    float2 param = _1100;\n    float2 param_1 = _1100 + float2(1.0f, 0.0f);\n    float _1123 = _1112.x;\n    float2 param_2 = _1100 + float2(0.0f, 1.0f);\n    float2 param_3 = _1100 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1123), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1123), _1112.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _903 = float((i % 3) - 1);\n    float2 d = float2(_903, float((i / 3) - 1));\n    bool _911 = _903 != 0.0f;\n    bool _917;\n    if (_911)\n    {\n        _917 = d.y != 0.0f;\n    }\n    else\n    {\n        _917 = _911;\n    }\n    if (_917 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _980;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _948 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _948;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _948) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _978 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _980 = min(m, _978);\n            }\n            else\n            {\n                _980 = max(m, _978);\n            }\n            m = _980;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1001 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1017 = (radius * float(k)) / _1001;\n        float _1024 = 1.0f - (float(k - 1) / _1001);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1017) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1024 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1001 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2137 = fa_fx_p - fa_fx_lo;\n    float2 _2142 = _2137 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2146 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2147 = fa_fx_lo - _2146;\n    float2 _2152 = fa_fx_hi + _2146;\n    bool _2160 = fa_fx_p.x >= _2147.x;\n    bool _2168;\n    if (_2160)\n    {\n        _2168 = fa_fx_p.y >= _2147.y;\n    }\n    else\n    {\n        _2168 = _2160;\n    }\n    bool _2176;\n    if (_2168)\n    {\n        _2176 = fa_fx_p.x <= _2152.x;\n    }\n    else\n    {\n        _2176 = _2168;\n    }\n    bool _2184;\n    if (_2176)\n    {\n        _2184 = fa_fx_p.y <= _2152.y;\n    }\n    else\n    {\n        _2184 = _2176;\n    }\n    bool inside = _2184;\n    bool _2186 = !_2184;\n    bool _2192;\n    if (_2186)\n    {\n        _2192 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2192 = _2186;\n    }\n    if (_2192)\n    {\n        float2 _2199 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2199;\n        bool _2204 = fa_fx_in(param);\n        bool _2213;\n        if (!_2204)\n        {\n            float2 param_1 = fa_fx_p + _2199;\n            _2213 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2213 = _2204;\n        }\n        inside = _2213;\n    }\n    float _2216;\n    if (inside)\n    {\n        _2216 = c.w;\n    }\n    else\n    {\n        _2216 = 0.0f;\n    }\n    float alpha = _2216;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2147;\n    float2 param_4 = _2152;\n    float _2233 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2137) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2276 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2283 = smoothstep(_2276, _2276 + 0.0199999995529651641845703125f, n);\n        float _2287 = _2276 + fa_fx_dis_b.x;\n        alpha *= _2283;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2307 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2307, (((1.0f - smoothstep(_2287, _2287 + 0.0199999995529651641845703125f, n)) * _2283) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2346 = ((dot(_2142 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2357 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2363 = smoothstep(_2357, _2357 + 0.0199999995529651641845703125f, _2346);\n        float _2367 = _2357 + fa_fx_burn_c.x;\n        alpha *= _2363;\n        float3 _2406 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2410 = scene_rgb(param_7);\n        float3 _2413 = lerp(_2406, _2410, ((((1.0f - smoothstep(_2367, _2367 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2346)) * _2363) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2413;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2418 = scene_rgb(param_8);\n        rgb = lerp(_2413, _2418, (((1.0f - smoothstep(_2367, _2367 + 0.0199999995529651641845703125f, _2346)) * _2363) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2435 = cos(fa_fx_grad_b.w);\n        float _2438 = sin(fa_fx_grad_b.w);\n        float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2142 - 0.5f.xx, float2(_2435, _2438)) / ((abs(_2435) + abs(_2438)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n        float3 _2466 = scene_rgb(param_9);\n        rgb = lerp(rgb, _2466, fa_fx_grad_a.w.xxx);\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2503 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        float2 param_10 = float2(mod(floor(fa_fx_time * 24.0f), 1024.0f), 7.0f);\n        float3 param_11 = fa_fx_holo_a.xyz;\n        float3 _2522 = scene_rgb(param_11);\n        rgb = lerp(rgb, ((_2522 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2503))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n        alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2503), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        float2 param_12 = fa_fx_p;\n        float2 param_13 = _2147;\n        float2 param_14 = _2152;\n        float2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5f);\n        bool param_18 = true;\n        float3 param_19 = fa_fx_inner_a.xyz;\n        float3 _2581 = scene_rgb(param_19);\n        rgb = lerp(rgb, _2581, ((_2233 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        float3 param_20 = fa_fx_flash_a.xyz;\n        float3 _2600 = scene_rgb(param_20);\n        rgb = lerp(rgb, _2600, fa_fx_flash_a.w.xxx);\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2633 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n        float _2639 = 0.5f * _2633;\n        float3 param_21 = fa_fx_shine_a.xyz;\n        float3 _2657 = scene_rgb(param_21);\n        rgb = lerp(rgb, _2657, ((1.0f - smoothstep(0.0f, _2639, abs(((dot(_2142 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2633, 1.0f + _2639, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n    }\n    float _2668 = color.w * fade;\n    float4 acc = 0.0f.xxxx;\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2687 = int(fa_fx_shad_b.w + 0.5f);\n        float2 _2691 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        float2 param_22 = _2691;\n        float2 param_23 = _2147;\n        float2 param_24 = _2152;\n        float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2687; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0f;\n            float2 param_27 = _2691 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            float2 param_28 = _2147;\n            float2 param_29 = _2152;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2743 = ((s / (2.0f + float(_2687))) * fa_fx_shad_a.w) * _2668;\n        float3 param_30 = fa_fx_shad_a.xyz;\n        float3 _2747 = scene_rgb(param_30);\n        acc = float4(_2747 * _2743, _2743);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        float2 param_31 = fa_fx_p;\n        float2 param_32 = _2147;\n        float2 param_33 = _2152;\n        float2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5f);\n        float _2783 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _2668;\n        float3 param_37 = fa_fx_glow_a.xyz;\n        float3 _2787 = scene_rgb(param_37);\n        acc = float4(_2787 * _2783, _2783) + (acc * (1.0f - _2783));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        float2 param_38 = fa_fx_p;\n        float2 param_39 = _2147;\n        float2 param_40 = _2152;\n        float2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5f);\n        bool param_44 = false;\n        float _2832 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2233)) * fa_fx_outl_a.w) * _2668;\n        float3 param_45 = fa_fx_outl_a.xyz;\n        float3 _2836 = scene_rgb(param_45);\n        acc = float4(_2836 * _2832, _2832) + (acc * (1.0f - _2832));\n    }\n    float4 _2857 = acc;\n    float4 _2861 = float4(rgb * alpha, alpha) + (_2857 * (1.0f - alpha));\n    acc = _2861;\n    float3 _2865;\n    if (_2861.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _2865 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _2865 = rgb;\n    }\n    return float4(_2865, acc.w);\n}\n\nvoid frag_main()\n{\n    bool _3783 = fa_fx_v > 0.5f;\n    if (_3783)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3795 = params.x > 31.5f;\n    if (_3795)\n    {\n        mode -= 32.0f;\n    }\n    float _3803 = mode;\n    bool _3805 = _3803 > 15.5f;\n    if (_3805)\n    {\n        mode -= 16.0f;\n    }\n    float _3813 = mode;\n    bool _3815 = _3813 > 7.5f;\n    if (_3815)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3805)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_3805)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _3873 = fa_fx_color();\n                float4 _3875 = _3873 * color;\n                float4 param_4 = _3875;\n                float param_5 = mode;\n                float _3882 = _3875.w;\n                frag_color = float4(lit_color(param_4, param_5), _3882);\n                if (_750_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _3882;\n                    float param_7 = mode;\n                    float4 _3898 = frag_color;\n                    float3 _3900 = _3898.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3900.x;\n                    frag_color.y = _3900.y;\n                    frag_color.z = _3900.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                }\n                else\n                {\n                    float _3930 = length(uv);\n                    float _3933 = fwidth(_3930);\n                    float _3934 = max(_3933, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _3930) / _3934) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _3930) / _3934) + 0.5f, 0.0f, 1.0f) * clamp(((_3930 - params.y) / _3934) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _3974 = clamp(1.0f - _3930, 0.0f, 1.0f);\n                            cov = (_3974 * _3974) * (3.0f - (2.0f * _3974));\n                        }\n                    }\n                    float3 _3983;\n                    if (_3805)\n                    {\n                        float4 param_8 = color;\n                        float param_9 = 5.0f;\n                        _3983 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3983 = color.xyz;\n                    }\n                    frag_color = float4(_3983, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_750_fx_emit.w > 0.5f)\n    {\n        float3 e = _750_fx_emit.xyz;\n        if (_750_fx_emit.w > 1.5f)\n        {\n            float3 param_10 = fx_emissive_tex.Sample(smp, (fa_fx_p * _750_fx_emit_uv.xy) + _750_fx_emit_uv.zw).xyz;\n            float param_11 = _750_fx_emit.w - 2.0f;\n            float3 _4038 = fa_tex_fix(param_10, param_11);\n            e *= _4038;\n        }\n        float4 _4042 = frag_color;\n        float3 _4044 = _4042.xyz + e;\n        frag_color.x = _4044.x;\n        frag_color.y = _4044.y;\n        frag_color.z = _4044.z;\n    }\n    float param_12 = mode;\n    QuadInput _4054 = fa_quad_input(param_12);\n    float4 _4384 = frag_color;\n    fa_inst_load();\n    QuadInput _4383 = { fa_fx_p, _4054.color, _4054.world_pos, _4054.screen_uv, _4054.time, _4054.mode, _4054.custom, _4054.life };\n    QuadInput param_13 = _4383;\n    QuadSurface _4386 = { _4384 };\n    QuadSurface param_14 = _4386;\n    fragment(param_13, param_14);\n    _4384 = param_14.color;\n    frag_color = param_14.color;\n    if (_3783)\n    {\n        float4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3795)\n    {\n        float4 _4079 = frag_color;\n        float3 param_16 = color2.xyz;\n        float3 _4084 = scene_rgb(param_16);\n        float3 _4088 = lerp(_4079.xyz, _4084, color2.w.xxx);\n        frag_color.x = _4088.x;\n        frag_color.y = _4088.y;\n        frag_color.z = _4088.z;\n    }\n    if (_3815)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4111 = _750_fog_col.w > 0.0f;\n    bool _4119;\n    if (!_4111)\n    {\n        _4119 = _750_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4119 = _4111;\n    }\n    if (_4119)\n    {\n        float3 _4133 = float3(world_xy, world_z) - _750_fog_eye.xyz;\n        float _4139 = dot(_4133, _750_fog_c.xyz);\n        bool _4143 = _750_fog_c.w > 0.5f;\n        float _4144;\n        if (_4143)\n        {\n            _4144 = _4139;\n        }\n        else\n        {\n            _4144 = length(_4133);\n        }\n        float _4156 = _4144 - _750_fog_b.x;\n        if (_4156 > 0.0f)\n        {\n            float _4165 = _750_fog_col.w * _4156;\n            float tau = _4165 * _4165;\n            if (_750_fog_b.y > 0.0f)\n            {\n                float _4181;\n                if (_4143)\n                {\n                    _4181 = world_xy.y - (_750_fog_c.y * _4139);\n                }\n                else\n                {\n                    _4181 = _750_fog_eye.y;\n                }\n                float _4202 = lerp(_4181, world_xy.y, clamp(_750_fog_b.x / _4144, 0.0f, 1.0f));\n                float _4206 = world_xy.y - _4202;\n                float _4211 = _4202 - _750_fog_b.z;\n                float _4216 = world_xy.y - _750_fog_b.z;\n                bool _4219 = _4211 <= 0.0f;\n                bool _4220 = !_4219;\n                bool _4226;\n                if (_4220)\n                {\n                    _4226 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4226 = _4219;\n                }\n                float _4227;\n                if (_4226)\n                {\n                    _4227 = _750_fog_b.y;\n                }\n                else\n                {\n                    _4227 = _750_fog_b.y * exp(-min(_750_fog_b.w * _4211, 80.0f));\n                }\n                bool _4254;\n                if (_4220)\n                {\n                    _4254 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4254 = _4219;\n                }\n                float _4255;\n                if (_4254)\n                {\n                    _4255 = _750_fog_b.y * _4211;\n                }\n                else\n                {\n                    _4255 = (_750_fog_b.y * (1.0f - exp(-min(_750_fog_b.w * _4211, 80.0f)))) / _750_fog_b.w;\n                }\n                bool _4280 = _4216 <= 0.0f;\n                bool _4287;\n                if (!_4280)\n                {\n                    _4287 = _750_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4287 = _4280;\n                }\n                float _4288;\n                if (_4287)\n                {\n                    _4288 = _750_fog_b.y * _4216;\n                }\n                else\n                {\n                    _4288 = (_750_fog_b.y * (1.0f - exp(-min(_750_fog_b.w * _4216, 80.0f)))) / _750_fog_b.w;\n                }\n                float _4315;\n                if (abs(_4206) < 0.001000000047497451305389404296875f)\n                {\n                    _4315 = _4227;\n                }\n                else\n                {\n                    _4315 = (_4288 - _4255) / _4206;\n                }\n                tau += (_4156 * max(_4315, 0.0f));\n            }\n            float4 _4338 = frag_color;\n            float3 _4346 = lerp(_4338.xyz, _750_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4346.x;\n            frag_color.y = _4346.y;\n            frag_color.z = _4346.z;\n        }\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_750",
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
