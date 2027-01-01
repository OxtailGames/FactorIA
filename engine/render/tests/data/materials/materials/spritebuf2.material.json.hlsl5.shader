{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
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
      "vs": "struct QuadVertex\n{\n    float3 world_pos;\n    float2 uv;\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nByteAddressBuffer fa_vs_points : register(t1);\nByteAddressBuffer fa_vs_extra : register(t0);\ncbuffer vs_params : register(b0)\n{\n    row_major float4x4 _122_view_proj : packoffset(c0);\n    float4 _122_cspace : packoffset(c4);\n    float4 _122_fa_time : packoffset(c5);\n    float4 _122_fa_weather : packoffset(c6);\n    float4 _122_fa_weather2 : packoffset(c7);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic int fa_inst_index_v;\nstatic float3 position;\nstatic float2 texcoord0;\nstatic float4 color0;\nstatic float2 uv;\nstatic float4 color;\nstatic float3 xform;\nstatic float2 params;\nstatic float2 params0;\nstatic float2 world_xy;\nstatic float world_z;\nstatic float4 color2;\nstatic float4 color2_0;\nstatic float2 shape_half;\nstatic float2 shape_half0;\nstatic float2 shape_rs;\nstatic float2 shape_rs0;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float3 position : TEXCOORD0;\n    float2 texcoord0 : TEXCOORD1;\n    float4 color0 : TEXCOORD2;\n    float2 params0 : TEXCOORD3;\n    float4 color2_0 : TEXCOORD4;\n    float2 shape_half0 : TEXCOORD5;\n    float2 shape_rs0 : TEXCOORD6;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    float3 _86 = v.world_pos;\n    float2 _93 = asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).xy + ((_86.xy * asfloat(fa_vs_points.Load4(gl_InstanceIndex * 32 + 0)).w) * ((asfloat(fa_vs_extra.Load(gl_InstanceIndex * 32 + 12)) < (-1.0f)) ? 0.0f : 1.0f));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvoid vert_main()\n{\n    fa_inst_index_v = gl_InstanceIndex;\n    float3 _219 = position;\n    float2 _220 = texcoord0;\n    float4 _221 = color0;\n    if (_122_cspace.x > 0.5f)\n    {\n        float3 param = color0.xyz;\n        float3 _132 = fa_srgb_to_linear(param);\n        float4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex _228 = { _219, _220, _221 };\n    QuadVertex param_1 = _228;\n    vertex(param_1);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    gl_Position = mul(float4(param_1.world_pos, 1.0f), _122_view_proj);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = _122_cspace.xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _197 = mod(params0.x, 8.0f);\n    bool _200 = _197 < 0.5f;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 3.5f) && (_197 < 6.5f);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0f;\n    }\n    fa_fx_v = _212;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    position = stage_input.position;\n    texcoord0 = stage_input.texcoord0;\n    color0 = stage_input.color0;\n    params0 = stage_input.params0;\n    color2_0 = stage_input.color2_0;\n    shape_half0 = stage_input.shape_half0;\n    shape_rs0 = stage_input.shape_rs0;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_inst_index_v = fa_inst_index_v;\n    stage_output.uv = uv;\n    stage_output.color = color;\n    stage_output.xform = xform;\n    stage_output.params = params;\n    stage_output.world_xy = world_xy;\n    stage_output.world_z = world_z;\n    stage_output.color2 = color2;\n    stage_output.shape_half = shape_half;\n    stage_output.shape_rs = shape_rs;\n    stage_output.fa_fx_v = fa_fx_v;\n    return stage_output;\n}\n",
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _1045_lit : packoffset(c0);\n    float4 _1045_ambient : packoffset(c1);\n    float4 _1045_normal_uv : packoffset(c2);\n    float4 _1045_flat_ambient : packoffset(c3);\n    float4 _1045_light_map : packoffset(c4);\n    float4 _1045_light_pos[16] : packoffset(c5);\n    float4 _1045_light_color[16] : packoffset(c21);\n    float4 _1045_light_shadow_v[16] : packoffset(c37);\n    float4 _1045_fog_col : packoffset(c53);\n    float4 _1045_fog_b : packoffset(c54);\n    float4 _1045_fog_c : packoffset(c55);\n    float4 _1045_fog_eye : packoffset(c56);\n    float4 _1045_fa_time : packoffset(c57);\n    float4 _1045_fa_weather : packoffset(c58);\n    float4 _1045_fa_weather2 : packoffset(c59);\n    float4 _1045_fa_target : packoffset(c60);\n    float4 _1045_fx_emit : packoffset(c61);\n    float4 _1045_fx_emit_uv : packoffset(c62);\n    float4 _1045_fx_rim : packoffset(c63);\n    float4 _1045_fx_rim_uv : packoffset(c64);\n    float4 _1045_light_cookie[16] : packoffset(c65);\n    float4 _1045_light_cookie_xf[16] : packoffset(c81);\n    float4 _1045_fa_scene : packoffset(c97);\n    float4 _1045_fa_world_uv[3] : packoffset(c98);\n    float4 _1045_gi_xf : packoffset(c101);\n    float4 _1045_gi_p : packoffset(c102);\n    float4 _1045_fa_fg0 : packoffset(c103);\n    float4 _1045_fa_fg1 : packoffset(c104);\n    float4 _1045_fa_fg_rect : packoffset(c105);\n    float4 _1045_fa_fg_eye : packoffset(c106);\n};\n\nByteAddressBuffer points : register(t7);\nTexture2D<float4> fa_fg_tex : register(t8);\nSamplerState shadow_smp : register(s2);\nTexture2D<float4> shadow_tex : register(t3);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\nTexture2D<float4> fa_fx_tex : register(t9);\nSamplerState fa_fx_smp : register(s11);\nTexture2D<float4> fx_cookie_tex : register(t5);\nSamplerState light_smp : register(s1);\nTexture2D<float4> fx_gi_tex : register(t6);\nTexture2D<float4> normal_tex : register(t1);\nTexture2D<float4> light_tex : register(t2);\nTexture2D<float4> fx_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic float3 xform;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float fa_fx_v;\nstatic float2 params;\nstatic float2 shape_rs;\nstatic float4 color2;\nstatic float4 frag_color;\nstatic float world_z;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nstatic bool fa_fx_glyph;\nstatic int fa_fx_pass;\nstatic int fa_fx_mask;\nstatic float fa_fx_grain;\nstatic float2 fa_fx_upp;\nstatic float2 fa_fx_cell;\nstatic float2 fa_fx_p;\nstatic float2 fa_fx_lo;\nstatic float2 fa_fx_hi;\nstatic float4 fa_fx_outl_a;\nstatic float4 fa_fx_outl_b;\nstatic float4 fa_fx_inner_a;\nstatic float4 fa_fx_inner_b;\nstatic float4 fa_fx_flash_a;\nstatic float4 fa_fx_shine_a;\nstatic float4 fa_fx_shine_b;\nstatic float4 fa_fx_glow_a;\nstatic float4 fa_fx_glow_b;\nstatic float4 fa_fx_dis_a;\nstatic float4 fa_fx_dis_b;\nstatic float4 fa_fx_burn_a;\nstatic float4 fa_fx_burn_b;\nstatic float4 fa_fx_burn_c;\nstatic float4 fa_fx_shad_a;\nstatic float4 fa_fx_shad_b;\nstatic float4 fa_fx_glitch;\nstatic float4 fa_fx_split;\nstatic float4 fa_fx_wave;\nstatic float4 fa_fx_wob;\nstatic float4 fa_fx_pix;\nstatic float4 fa_fx_hue;\nstatic float4 fa_fx_pal_h;\nstatic int fa_fx_pal_t;\nstatic float4 fa_fx_holo_a;\nstatic float4 fa_fx_holo_b;\nstatic float4 fa_fx_grad_a;\nstatic float4 fa_fx_grad_b;\nstatic float4 fa_fx_wind;\nstatic float2 fa_fx_ddx;\nstatic float2 fa_fx_ddy;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 fa_fx_texel(int t)\n{\n    return fa_fx_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_fx_hash(float2 p)\n{\n    float3 _1404 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _1414 = _1404 + dot(_1404, _1404.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_1414.x + _1414.y) * _1414.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1499 = int(fa_fx_v + 0.5f);\n    int t = _1499;\n    int param = _1499;\n    float4 _1503 = fa_fx_texel(param);\n    float4 h0 = _1503;\n    fa_fx_glyph = _1503.x < (-0.5f);\n    float4 gframe = 0.0f.xxxx;\n    float2 gcell = 0.0f.xx;\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5f);\n        int _1529 = t;\n        int _1530 = _1529 + int(h0.x - 0.5f);\n        t = _1530;\n        int param_2 = _1530;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    float4 _1538 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    float4 _1543 = fa_fx_texel(param_4);\n    t += 3;\n    int _1550 = int(h0.x + 0.5f);\n    fa_fx_mask = _1550;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1543.xy;\n    float2 cell = gcell;\n    float2 _1565;\n    if (fa_fx_glyph)\n    {\n        _1565 = gframe.xy;\n    }\n    else\n    {\n        _1565 = _1538.xy;\n    }\n    float2 lo = _1565;\n    float2 _1576;\n    if (fa_fx_glyph)\n    {\n        _1576 = gframe.zw;\n    }\n    else\n    {\n        _1576 = _1538.zw;\n    }\n    float2 hi = _1576;\n    if (h0.y > 0.5f)\n    {\n        float2 _1592 = _1538.xy;\n        float2 _1595 = _1538.zw;\n        float2 _1599 = floor(((uv - _1592) / _1595) + 9.9999997473787516355514526367188e-05f.xx);\n        cell = _1599;\n        float2 _1606 = _1592 + (_1599 * _1595);\n        lo = _1606;\n        hi = _1606 + _1543.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1550 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1550 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1550 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1550 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1550 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1550 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1550 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1550 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1754 = (_1550 & 256) != 0;\n    if (_1754)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1550 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1778 = (_1550 & 1024) != 0;\n    if (_1778)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1790 = (_1550 & 2048) != 0;\n    if (_1790)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1802 = (_1550 & 4096) != 0;\n    if (_1802)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1550 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1550 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5f)));\n    }\n    if ((_1550 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1550 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1881 = (_1550 & 131072) != 0;\n    if (_1881)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1550 & 138496) != 0)\n    {\n        float2 p = uv;\n        float2 _1910 = (uv - lo) / max(hi - lo, 9.9999999747524270787835121154785e-07f.xx);\n        if (_1790)\n        {\n            float _1924 = 1.0f + (fa_fx_wob.x * sin(6.283185482025146484375f * fa_fx_wob.y));\n            float2 _1929 = (lo + hi) * 0.5f;\n            p = _1929 + ((p - _1929) * float2(1.0f / _1924, _1924));\n        }\n        if (_1881)\n        {\n            float _1949;\n            if (fa_fx_wind.w > 0.5f)\n            {\n                _1949 = 1.0f - _1910.y;\n            }\n            else\n            {\n                _1949 = _1910.y;\n            }\n            float _1959 = clamp(_1949, 0.0f, 1.0f);\n            float2 _4964 = p;\n            _4964.x = _4964.x - (((((fa_fx_wind.x * sin(6.283185482025146484375f * fa_fx_wind.y)) + fa_fx_wind.z) * _1959) * _1959) * fa_fx_upp.x);\n            p = _4964;\n        }\n        if (_1778)\n        {\n            float2 _1993 = (p - lo) / fa_fx_upp;\n            float _1998 = 6.283185482025146484375f / max(fa_fx_wave.z, 1.0f);\n            float _2002 = 6.283185482025146484375f * fa_fx_wave.w;\n            p += (float2(fa_fx_wave.x * sin((_1993.y * _1998) + _2002), fa_fx_wave.y * sin((_1993.x * _1998) + _2002)) * fa_fx_upp);\n        }\n        if (_1754)\n        {\n            float _2047 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0f);\n            float2 param_33 = float2(_2047, fa_fx_glitch.w);\n            float2 param_34 = float2(_2047 + 37.0f, fa_fx_glitch.w + 11.0f);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                float2 _4973 = p;\n                _4973.x = _4973.x + ((((fa_fx_hash(param_34) * 2.0f) - 1.0f) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4973;\n            }\n        }\n        if (_1802)\n        {\n            float2 _2096 = (p - lo) / fa_fx_upp;\n            float2 _2102 = (hi - lo) / fa_fx_upp;\n            float2 _2121 = lo + ((floor((floor(_2096 / fa_fx_pix.x.xx) + 0.5f.xx) * fa_fx_pix.x) + 0.5f.xx) * fa_fx_upp);\n            float _2124 = _2096.x;\n            bool _2125 = _2124 >= 0.0f;\n            bool _2131;\n            if (_2125)\n            {\n                _2131 = _2096.y >= 0.0f;\n            }\n            else\n            {\n                _2131 = _2125;\n            }\n            bool _2139;\n            if (_2131)\n            {\n                _2139 = _2124 <= _2102.x;\n            }\n            else\n            {\n                _2139 = _2131;\n            }\n            bool _2147;\n            if (_2139)\n            {\n                _2147 = _2096.y <= _2102.y;\n            }\n            else\n            {\n                _2147 = _2139;\n            }\n            float2 _2149;\n            if (_2147)\n            {\n                float2 _2155 = fa_fx_upp * 0.5f;\n                _2149 = clamp(_2121, lo + _2155, hi - _2155);\n            }\n            else\n            {\n                _2149 = _2121;\n            }\n            p = _2149;\n        }\n        fa_fx_p = p;\n    }\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nfloat4 fa_fx_tex_color(float2 p)\n{\n    float4 _2171 = tex.SampleLevel(smp, p, 0.0f);\n    if (fa_fx_glyph)\n    {\n        return float4(1.0f, 1.0f, 1.0f, _2171.x);\n    }\n    float3 param = _2171.xyz;\n    float param_1 = xform.y;\n    float3 _2185 = fa_tex_fix(param, param_1);\n    return float4(_2185, _2171.w);\n}\n\nbool fa_fx_in(float2 p)\n{\n    float2 _2197 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float _2203 = _2197.x;\n    bool _2205 = p.x >= (fa_fx_lo.x - _2203);\n    bool _2216;\n    if (_2205)\n    {\n        _2216 = p.y >= (fa_fx_lo.y - _2197.y);\n    }\n    else\n    {\n        _2216 = _2205;\n    }\n    bool _2227;\n    if (_2216)\n    {\n        _2227 = p.x <= (fa_fx_hi.x + _2203);\n    }\n    else\n    {\n        _2227 = _2216;\n    }\n    bool _2238;\n    if (_2227)\n    {\n        _2238 = p.y <= (fa_fx_hi.y + _2197.y);\n    }\n    else\n    {\n        _2238 = _2227;\n    }\n    return _2238;\n}\n\nfloat3 scene_rgb(inout float3 c)\n{\n    if (xform.x > 0.5f)\n    {\n        float3 param = c;\n        float3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nfloat3 fa_fx_recolor(inout float3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        float3 _2252;\n        if (xform.x > 0.5f)\n        {\n            float3 param = max(c, 0.0f.xxx);\n            float3 _2258 = fa_linear_to_srgb(param);\n            _2252 = _2258;\n        }\n        else\n        {\n            _2252 = c;\n        }\n        float3 res = c;\n        int _2271 = int(fa_fx_pal_h.z + 0.5f);\n        for (int i = 0; i < _2271; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            float4 _2295 = fa_fx_texel(param_2);\n            float3 param_3 = _2295.xyz;\n            float3 _2310 = scene_rgb(param_3);\n            res = lerp(res, _2310, (((1.0f - smoothstep(0.5f * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2252, fa_fx_texel(param_1).xyz))) * _2295.w) * fa_fx_pal_h.x).xxx);\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(0.57735025882720947265625f.xxx, c) * fa_fx_hue.y)) + (0.57735025882720947265625f.xxx * (dot(0.57735025882720947265625f.xxx, c) * (1.0f - fa_fx_hue.x))), 0.0f.xxx);\n    }\n    return c;\n}\n\nfloat4 fa_fx_picture()\n{\n    float2 param = fa_fx_p;\n    float4 t = fa_fx_tex_color(param);\n    float2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        float4 _4989 = t;\n        _4989.w = 0.0f;\n        t = _4989;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        float2 _2380 = fa_fx_split.xy * fa_fx_upp;\n        float2 _2384 = fa_fx_p - _2380;\n        float2 param_2 = _2384;\n        float4 tr = fa_fx_tex_color(param_2);\n        float2 _2390 = fa_fx_p + _2380;\n        float2 param_3 = _2390;\n        float4 tb = fa_fx_tex_color(param_3);\n        float2 param_4 = _2384;\n        if (!fa_fx_in(param_4))\n        {\n            float4 _4991 = tr;\n            _4991.w = 0.0f;\n            tr = _4991;\n        }\n        float2 param_5 = _2390;\n        if (!fa_fx_in(param_5))\n        {\n            float4 _4993 = tb;\n            _4993.w = 0.0f;\n            tb = _4993;\n        }\n        float _2419 = max(t.w, max(tr.w, tb.w));\n        float3 _2440;\n        if (_2419 > 9.9999997473787516355514526367188e-06f)\n        {\n            _2440 = float3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / _2419.xxx;\n        }\n        else\n        {\n            _2440 = t.xyz;\n        }\n        t = float4(_2440, _2419);\n    }\n    if (!fa_fx_glyph)\n    {\n        float3 param_6 = t.xyz;\n        float3 _2463 = fa_fx_recolor(param_6);\n        float4 _5004 = t;\n        _5004.x = _2463.x;\n        _5004.y = _2463.y;\n        _5004.z = _2463.z;\n        t = _5004;\n    }\n    return t;\n}\n\nfloat4 tex_color(float2 p)\n{\n    float4 _1001 = tex.Sample(smp, p);\n    float3 param = _1001.xyz;\n    float param_1 = xform.y;\n    float3 _1011 = fa_tex_fix(param, param_1);\n    return float4(_1011, _1001.w);\n}\n\nfloat4 fa_fx_color()\n{\n    float4 _2475;\n    if (fa_fx_v > 0.5f)\n    {\n        _2475 = fa_fx_picture();\n    }\n    else\n    {\n        float2 param = uv;\n        _2475 = tex_color(param);\n    }\n    return _2475;\n}\n\nfloat3 gi_irradiance()\n{\n    float2 _3299 = (world_xy * _1045_gi_xf.xy) + _1045_gi_xf.zw;\n    float4 _3306 = fx_gi_tex.SampleLevel(light_smp, _3299, 0.0f);\n    float _3309 = _3299.x;\n    bool _3310 = _3309 >= 0.0f;\n    bool _3316;\n    if (_3310)\n    {\n        _3316 = _3299.y >= 0.0f;\n    }\n    else\n    {\n        _3316 = _3310;\n    }\n    bool _3322;\n    if (_3316)\n    {\n        _3322 = _3309 <= 1.0f;\n    }\n    else\n    {\n        _3322 = _3316;\n    }\n    bool _3328;\n    if (_3322)\n    {\n        _3328 = _3299.y <= 1.0f;\n    }\n    else\n    {\n        _3328 = _3322;\n    }\n    bool _3335;\n    if (_3328)\n    {\n        _3335 = _3306.w > 0.0199999995529651641845703125f;\n    }\n    else\n    {\n        _3335 = _3328;\n    }\n    float3 _3336;\n    if (_3335)\n    {\n        _3336 = (_3306.xyz / _3306.w.xxx) * _1045_gi_p.x;\n    }\n    else\n    {\n        _3336 = 0.0f.xxx;\n    }\n    return _3336;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    float4 _501 = shadow_tex.SampleLevel(shadow_smp, float2((i + 0.5f) * 0.0009765625f, v), 0.0f);\n    return ((floor((_501.x * 255.0f) + 0.5f) * 256.0f) + floor((_501.y * 255.0f) + 0.5f)) * 1.525902189314365386962890625e-05f;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0f * floor(_598 * 0.0009765625f));\n    float _611 = _608 + 1.0f;\n    float i1 = _611;\n    if (_611 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5f, 0.0f, 1.0f), tt - _598);\n}\n\nfloat light_shadow_soft(float v, float size, float2 d, float radius)\n{\n    float _648 = length(d);\n    float result = 1.0f;\n    if (_648 >= 9.9999997473787516355514526367188e-05f)\n    {\n        float _659 = atan2(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0f)\n        {\n            _662 = a + 6.283185482025146484375f;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875f;\n        float _681 = min((size * 10.0f) / _648, 0.699999988079071044921875f) * 162.9746551513671875f;\n        float sum = 0.0f;\n        float n = 0.0f;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5f) * 0.16666667163372039794921875f) - 1.0f) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0f * floor(_706 * 0.0009765625f));\n            float _720 = shadow_texel(param, param_1) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0f;\n            }\n        }\n        if (n > 0.5f)\n        {\n            float _751 = min(size * ((1.0f / max(sum / n, 1.0f)) - (1.0f / _648)), 0.699999988079071044921875f) * 162.9746551513671875f;\n            float acc = 0.0f;\n            float wsum = 0.0f;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5f) * 0.125f) - 1.0f;\n                float _775 = 1.0f - (0.800000011920928955078125f * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, float2 d, float radius)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05f)\n    {\n        return 1.0f;\n    }\n    float _533 = atan2(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0f)\n    {\n        _536 = a + 6.283185482025146484375f;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875f;\n    float _553 = min(floor(_548), 1023.0f);\n    float _560 = _553 + 1.0f;\n    float i1 = _560;\n    if (_560 > 1023.5f)\n    {\n        i1 = 0.0f;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return lerp(clamp(((shadow_texel(param, param_1) * radius) - _522) + 0.5f, 0.0f, 1.0f), clamp(((shadow_texel(param_2, param_3) * radius) - _522) + 0.5f, 0.0f, 1.0f), _548 - _553);\n}\n\nfloat light_shadow_sized(float v, float size, float2 d, float radius)\n{\n    float r = 1.0f;\n    if (size > 0.0f)\n    {\n        float param = v;\n        float param_1 = size;\n        float2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        float2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nfloat3 cookie_coord(float4 cell, float4 xf, float2 off)\n{\n    float2 _855 = float2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5f;\n    float2 c = float2(_859, 0.5f - _855.y);\n    bool _867 = _859 >= 0.0f;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0f;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0f;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0f;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    float2 _887 = c;\n    float2 _892 = clamp(_887, 0.001953125f.xx, 0.998046875f.xx);\n    c = _892;\n    return float3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nfloat cookie_value(float4 t)\n{\n    return dot(t.xyz, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) * t.w;\n}\n\nfloat cookie_att(int i, float2 d)\n{\n    if (_1045_light_cookie[i].w == 0.0f)\n    {\n        return 1.0f;\n    }\n    float4 param = _1045_light_cookie[i];\n    float4 param_1 = _1045_light_cookie_xf[i];\n    float2 param_2 = d;\n    float3 _3273 = cookie_coord(param, param_1, param_2);\n    float4 param_3 = fx_cookie_tex.SampleLevel(light_smp, _3273.xy, 0.0f);\n    return cookie_value(param_3) * _3273.z;\n}\n\nfloat3 lit_color(float4 base, float mode)\n{\n    float3 n = float3(0.0f, 0.0f, 1.0f);\n    bool _3358 = _1045_lit.y > 0.5f;\n    if (_3358)\n    {\n        float3 param = normal_tex.SampleGrad(smp, (fa_fx_p * _1045_normal_uv.xy) + _1045_normal_uv.zw, fa_fx_ddx * _1045_normal_uv.xy, fa_fx_ddy * _1045_normal_uv.xy).xyz;\n        float param_1 = xform.z;\n        float3 _3394 = fa_tex_fix(param, param_1);\n        float3 _3397 = (_3394 * 2.0f) - 1.0f.xxx;\n        float _3404 = cos(params.y);\n        float _3406 = sin(params.y);\n        n = normalize(float3((float2(_3404, _3406) * _3397.x) + ((float2(-_3406, _3404) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3397.y), max(_3397.z, 0.0500000007450580596923828125f)));\n    }\n    bool _3439 = !_3358;\n    bool _3445;\n    if (_3439)\n    {\n        _3445 = _1045_lit.z > 0.5f;\n    }\n    else\n    {\n        _3445 = _3439;\n    }\n    float3 _3448;\n    if (_3445)\n    {\n        _3448 = _1045_flat_ambient.xyz;\n    }\n    else\n    {\n        _3448 = _1045_ambient.xyz;\n    }\n    float3 total = _3448;\n    if (_1045_gi_p.x > 0.0f)\n    {\n        total += gi_irradiance();\n    }\n    bool _3473;\n    if (_3445)\n    {\n        _3473 = _1045_lit.z < 1.5f;\n    }\n    else\n    {\n        _3473 = _3445;\n    }\n    if (_3473)\n    {\n        total += (light_tex.SampleLevel(light_smp, gl_FragCoord.xy * _1045_light_map.xy, 0.0f).xyz * _1045_light_map.z);\n    }\n    float3 l;\n    float _3599;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3510;\n        if (!_3445)\n        {\n            _3510 = float(i) >= _1045_lit.x;\n        }\n        else\n        {\n            _3510 = _3445;\n        }\n        if (_3510)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1045_light_pos[i].w < 0.0f)\n        {\n            l = _1045_light_pos[i].xyz;\n        }\n        else\n        {\n            float2 _3536 = _1045_light_pos[i].xy - world_xy;\n            att = pow(clamp(1.0f - (length(_3536) / max(_1045_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1045_light_color[i].w);\n            float3 _3555 = float3(_3536, _1045_light_pos[i].z);\n            l = _3555 / max(length(_3555), 9.9999997473787516355514526367188e-05f).xxx;\n            if (_1045_light_shadow_v[i].x >= 0.0f)\n            {\n                float param_2 = _1045_light_shadow_v[i].x;\n                float param_3 = _1045_light_shadow_v[i].y;\n                float2 param_4 = -_3536;\n                float param_5 = _1045_light_pos[i].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            float2 param_7 = -_3536;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3358)\n        {\n            _3599 = max(dot(n, l), 0.0f);\n        }\n        else\n        {\n            _3599 = 1.0f;\n        }\n        total += (_1045_light_color[i].xyz * (att * _3599));\n    }\n    return base.xyz * total;\n}\n\nfloat4 shape_color()\n{\n    float2 _3858 = max(shape_half, 9.9999997473787516355514526367188e-05f.xx);\n    float2 _3862 = uv * _3858;\n    float _3868 = _3858.x;\n    float _3870 = _3858.y;\n    float _3872 = clamp(shape_rs.x, 0.0f, min(_3868, _3870));\n    float2 _3883 = (abs(_3862) - _3858) + _3872.xx;\n    float d = (length(max(_3883, 0.0f.xx)) + min(max(_3883.x, _3883.y), 0.0f)) - _3872;\n    float ax = params.y;\n    bool _3904 = params.y > 15.0f;\n    if (_3904)\n    {\n        ax -= 20.0f;\n    }\n    float _3915;\n    if (ax <= (-1.5f))\n    {\n        _3915 = (-2.0f) - ax;\n    }\n    else\n    {\n        _3915 = 0.0f;\n    }\n    if (_3915 > 0.0f)\n    {\n        float _3929 = _3915 * 0.5f;\n        d = abs(d + _3929) - _3929;\n    }\n    float _3937 = fwidth(d);\n    float _3938 = max(_3937, 9.9999997473787516355514526367188e-05f);\n    float _3948 = clamp(0.5f - (d / max(shape_rs.y, _3938)), 0.0f, 1.0f);\n    float _3953;\n    if (shape_rs.y > _3938)\n    {\n        _3953 = (_3948 * _3948) * (3.0f - (2.0f * _3948));\n    }\n    else\n    {\n        _3953 = _3948;\n    }\n    float4 c = color;\n    bool _3973 = (_3915 <= 0.0f) && (ax > (-0.5f));\n    if (_3973)\n    {\n        float g;\n        if (ax > 7.0f)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3987 = cos(ax);\n            float _3989 = sin(ax);\n            g = ((dot(_3862, float2(_3987, _3989)) / max((abs(_3987) * _3868) + (abs(_3989) * _3870), 9.9999997473787516355514526367188e-05f)) * 0.5f) + 0.5f;\n        }\n        g = clamp(g, 0.0f, 1.0f);\n        if (_3904)\n        {\n            float4 _4032 = tex.SampleLevel(smp, float2((0.5f + (g * 255.0f)) * 0.00390625f, (floor((color2.x * 255.0f) + 0.5f) + 0.5f) * 0.00390625f), 0.0f);\n            c = _4032;\n            float3 param = _4032.xyz;\n            float param_1 = xform.y;\n            float3 _4039 = fa_tex_fix(param, param_1);\n            float4 _5069 = c;\n            _5069.x = _4039.x;\n            _5069.y = _4039.y;\n            _5069.z = _4039.z;\n            c = _5069;\n        }\n        else\n        {\n            float3 param_2 = color2.xyz;\n            float3 _4051 = scene_rgb(param_2);\n            float4 _4076 = lerp(float4(color.xyz * color.w, color.w), float4(_4051 * color2.w, color2.w), g.xxxx);\n            float _4078 = _4076.w;\n            float3 _4080;\n            if (_4078 > 9.9999997473787516355514526367188e-06f)\n            {\n                _4080 = _4076.xyz / _4078.xxx;\n            }\n            else\n            {\n                _4080 = color.xyz;\n            }\n            c = float4(_4080, _4078);\n        }\n    }\n    float4 _5078 = c;\n    _5078.w = _5078.w * _3953;\n    c = _5078;\n    if (_3973 || (shape_rs.y > 0.0f))\n    {\n        float _4125 = frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1045_fa_target.w, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f)))) - 0.5f;\n        if (xform.x > 0.5f)\n        {\n            float3 param_3 = c.xyz;\n            float3 _4134 = fa_linear_to_srgb(param_3);\n            float3 param_4 = _4134 + (_4125 * 0.0039215688593685626983642578125f).xxx;\n            float3 _4140 = fa_srgb_to_linear(param_4);\n            float4 _5081 = c;\n            _5081.x = _4140.x;\n            _5081.y = _4140.y;\n            _5081.z = _4140.z;\n            c = _5081;\n        }\n        else\n        {\n            float4 _4150 = c;\n            float3 _4153 = _4150.xyz + (_4125 * 0.0039215688593685626983642578125f).xxx;\n            float4 _5088 = _4150;\n            _5088.x = _4153.x;\n            _5088.y = _4153.y;\n            _5088.z = _4153.z;\n            c = _5088;\n        }\n        float4 _5093 = c;\n        _5093.w = clamp(_5093.w + ((_4125 * 0.0039215688593685626983642578125f) * step(0.001000000047497451305389404296875f, _5093.w)), 0.0f, 1.0f);\n        c = _5093;\n    }\n    return c;\n}\n\nfloat3 rim_color(float a0, float mode)\n{\n    float2 _3636 = float2(_1045_fx_rim_uv.x, 0.0f);\n    float4 _3640 = tex.SampleGrad(smp, fa_fx_p - _3636, fa_fx_ddx, fa_fx_ddy);\n    float _3641 = _3640.w;\n    float4 _3653 = tex.SampleGrad(smp, fa_fx_p + _3636, fa_fx_ddx, fa_fx_ddy);\n    float _3654 = _3653.w;\n    float2 _3662 = float2(0.0f, _1045_fx_rim_uv.y);\n    float4 _3666 = tex.SampleGrad(smp, fa_fx_p - _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3667 = _3666.w;\n    float4 _3679 = tex.SampleGrad(smp, fa_fx_p + _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3680 = _3679.w;\n    float _3695 = _3641 - _3654;\n    float _3698 = _3680 - _3667;\n    float _3708 = cos(params.y);\n    float _3710 = sin(params.y);\n    float2 _3736 = ((float2(_3708, _3710) * _3695) + ((float2(-_3710, _3708) * ((mode > 5.5f) ? (-1.0f) : 1.0f)) * _3698)) / max(length(float2(_3695, _3698)), 9.9999997473787516355514526367188e-05f).xx;\n    float3 sum = 0.0f.xxx;\n    float2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= _1045_lit.x)\n        {\n            break;\n        }\n        float att = 1.0f;\n        if (_1045_light_pos[i].w < 0.0f)\n        {\n            to_l = _1045_light_pos[i].xy / max(length(_1045_light_pos[i].xy), 9.9999997473787516355514526367188e-05f).xx;\n        }\n        else\n        {\n            float2 _3782 = _1045_light_pos[i].xy - world_xy;\n            float _3785 = length(_3782);\n            att = pow(clamp(1.0f - (_3785 / max(_1045_light_pos[i].w, 0.001000000047497451305389404296875f)), 0.0f, 1.0f), _1045_light_color[i].w);\n            to_l = _3782 / max(_3785, 9.9999997473787516355514526367188e-05f).xx;\n            if (_1045_light_shadow_v[i].x >= 0.0f)\n            {\n                float param = _1045_light_shadow_v[i].x;\n                float param_1 = _1045_light_shadow_v[i].y;\n                float2 param_2 = -_3782;\n                float param_3 = _1045_light_pos[i].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            float2 param_5 = -_3782;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (_1045_light_color[i].xyz * (att * max(dot(_3736, to_l), 0.0f)));\n    }\n    return (sum * _1045_fx_rim.xyz) * (a0 * (1.0f - min(min(_3641, _3654), min(_3667, _3680))));\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _1056 = (gl_FragCoord.xy - float2(_1045_fa_target.w, 0.0f)) * _1045_fa_target.xy;\n    float _1060 = _1056.y;\n    return float2(_1056.x, lerp(_1060, 1.0f - _1060, _1045_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1096 = base_mode < 0.5f;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0f;\n    }\n    QuadInput _4914 = { uv, color, world_xy, fa_screen_uv(), _1045_fa_time.x, base_mode, 0.0f.xxxx, _1108 };\n    return _4914;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nfloat fa_fx_a(float2 p, float2 lo, float2 hi)\n{\n    float4 _1161 = tex.SampleLevel(smp, clamp(p, lo, hi), 0.0f);\n    float _1166;\n    if (fa_fx_glyph)\n    {\n        _1166 = _1161.x;\n    }\n    else\n    {\n        _1166 = _1161.w;\n    }\n    bool _1179 = p.x >= lo.x;\n    bool _1187;\n    if (_1179)\n    {\n        _1187 = p.y >= lo.y;\n    }\n    else\n    {\n        _1187 = _1179;\n    }\n    bool _1195;\n    if (_1187)\n    {\n        _1195 = p.x <= hi.x;\n    }\n    else\n    {\n        _1195 = _1187;\n    }\n    bool _1203;\n    if (_1195)\n    {\n        _1203 = p.y <= hi.y;\n    }\n    else\n    {\n        _1203 = _1195;\n    }\n    return _1203 ? _1166 : 0.0f;\n}\n\nfloat fa_fx_noise(float2 p)\n{\n    float2 _1428 = floor(p);\n    float2 _1431 = frac(p);\n    float2 _1440 = (_1431 * _1431) * (3.0f.xx - (_1431 * 2.0f));\n    float2 param = _1428;\n    float2 param_1 = _1428 + float2(1.0f, 0.0f);\n    float _1451 = _1440.x;\n    float2 param_2 = _1428 + float2(0.0f, 1.0f);\n    float2 param_3 = _1428 + 1.0f.xx;\n    return lerp(lerp(fa_fx_hash(param), fa_fx_hash(param_1), _1451), lerp(fa_fx_hash(param_2), fa_fx_hash(param_3), _1451), _1440.y);\n}\n\nfloat fa_fx_noise2(float2 p)\n{\n    float2 param = p;\n    float2 param_1 = (p * 2.13000011444091796875f) + 17.0f.xx;\n    return smoothstep(0.1500000059604644775390625f, 0.85000002384185791015625f, (0.64999997615814208984375f * fa_fx_noise(param)) + (0.3499999940395355224609375f * fa_fx_noise(param_1)));\n}\n\nfloat2 fa_fx_dir(int i, float r)\n{\n    float _1212 = float((i % 3) - 1);\n    float2 d = float2(_1212, float((i / 3) - 1));\n    bool _1220 = _1212 != 0.0f;\n    bool _1226;\n    if (_1220)\n    {\n        _1226 = d.y != 0.0f;\n    }\n    else\n    {\n        _1226 = _1220;\n    }\n    if (_1226 && (r > 1.5f))\n    {\n        d *= 0.707106769084930419921875f;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(float2 p, float2 lo, float2 hi, float2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1256;\n    float _1308;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0f) && (rings > 1))\n        {\n            _1256 = lerp(1.0f, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1256 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1256;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1256) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            float _1306 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1308 = min(m, _1306);\n            }\n            else\n            {\n                _1308 = max(m, _1306);\n            }\n            m = _1308;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(float2 p, float2 lo, float2 hi, float2 upp, float radius, int rings)\n{\n    float s = 0.0f;\n    float _1329 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1345 = (radius * float(k)) / _1329;\n        float _1352 = 1.0f - (float(k - 1) / _1329);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0f;\n            float2 param_2 = p + ((fa_fx_dir(param, param_1) * _1345) * upp);\n            float2 param_3 = lo;\n            float2 param_4 = hi;\n            s += (_1352 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0f * (_1329 + 1.0f))) * 2.0f;\n}\n\nfloat4 fa_fx_apply(float4 c)\n{\n    float2 _2499 = fa_fx_p - fa_fx_lo;\n    float2 _2504 = _2499 / max(fa_fx_hi - fa_fx_lo, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _2508 = fa_fx_upp * 0.00999999977648258209228515625f;\n    float2 _2509 = fa_fx_lo - _2508;\n    float2 _2514 = fa_fx_hi + _2508;\n    bool _2520 = fa_fx_p.x >= _2509.x;\n    bool _2528;\n    if (_2520)\n    {\n        _2528 = fa_fx_p.y >= _2509.y;\n    }\n    else\n    {\n        _2528 = _2520;\n    }\n    bool _2536;\n    if (_2528)\n    {\n        _2536 = fa_fx_p.x <= _2514.x;\n    }\n    else\n    {\n        _2536 = _2528;\n    }\n    bool _2544;\n    if (_2536)\n    {\n        _2544 = fa_fx_p.y <= _2514.y;\n    }\n    else\n    {\n        _2544 = _2536;\n    }\n    bool inside = _2544;\n    bool _2546 = !_2544;\n    bool _2552;\n    if (_2546)\n    {\n        _2552 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2552 = _2546;\n    }\n    if (_2552)\n    {\n        float2 _2559 = fa_fx_split.xy * fa_fx_upp;\n        float2 param = fa_fx_p - _2559;\n        bool _2564 = fa_fx_in(param);\n        bool _2573;\n        if (!_2564)\n        {\n            float2 param_1 = fa_fx_p + _2559;\n            _2573 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2573 = _2564;\n        }\n        inside = _2573;\n    }\n    float _2576;\n    if (inside)\n    {\n        _2576 = c.w;\n    }\n    else\n    {\n        _2576 = 0.0f;\n    }\n    float alpha = _2576;\n    float3 rgb = c.xyz;\n    float2 param_2 = fa_fx_p;\n    float2 param_3 = _2509;\n    float2 param_4 = _2514;\n    float _2593 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0f;\n    float n = 0.0f;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        float2 param_5 = (floor(abs(_2499) / fa_fx_upp) / max(fa_fx_grain, 0.5f).xx) + (fa_fx_cell * 17.3099994659423828125f);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2636 = lerp((-0.039999999105930328369140625f) - fa_fx_dis_b.x, 1.0f, fa_fx_dis_a.w);\n        float _2643 = smoothstep(_2636, _2636 + 0.0199999995529651641845703125f, n);\n        float _2647 = _2636 + fa_fx_dis_b.x;\n        alpha *= _2643;\n        float3 param_6 = fa_fx_dis_a.xyz;\n        float3 _2667 = scene_rgb(param_6);\n        rgb = lerp(rgb, _2667, (((1.0f - smoothstep(_2647, _2647 + 0.0199999995529651641845703125f, n)) * _2643) * fa_fx_dis_b.y).xxx);\n        fade *= (1.0f - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2706 = ((dot(_2504 - 0.5f.xx, fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) + ((n - 0.5f) * 0.300000011920928955078125f);\n        float _2717 = lerp((-0.1500000059604644775390625f) - fa_fx_burn_c.x, 1.14999997615814208984375f, fa_fx_burn_a.w);\n        float _2723 = smoothstep(_2717, _2717 + 0.0199999995529651641845703125f, _2706);\n        float _2727 = _2717 + fa_fx_burn_c.x;\n        alpha *= _2723;\n        float3 _2767 = rgb;\n        float3 param_7 = fa_fx_burn_b.xyz;\n        float3 _2771 = scene_rgb(param_7);\n        float3 _2774 = lerp(_2767, _2771, ((((1.0f - smoothstep(_2727, _2727 + max(2.0f * fa_fx_burn_c.x, 0.00999999977648258209228515625f), _2706)) * _2723) * fa_fx_burn_b.w) * smoothstep(0.0f, 0.0500000007450580596923828125f, fa_fx_burn_a.w)).xxx);\n        rgb = _2774;\n        float3 param_8 = fa_fx_burn_a.xyz;\n        float3 _2779 = scene_rgb(param_8);\n        rgb = lerp(_2774, _2779, (((1.0f - smoothstep(_2727, _2727 + 0.0199999995529651641845703125f, _2706)) * _2723) * fa_fx_burn_c.w).xxx);\n        fade *= (1.0f - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2800 = cos(fa_fx_grad_b.w);\n            float _2803 = sin(fa_fx_grad_b.w);\n            float3 param_9 = lerp(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, clamp((dot(_2504 - 0.5f.xx, float2(_2800, _2803)) / ((abs(_2800) + abs(_2803)) + 9.9999997473787516355514526367188e-05f)) + 0.5f, 0.0f, 1.0f).xxx);\n            float3 _2831 = scene_rgb(param_9);\n            rgb = lerp(rgb, _2831, fa_fx_grad_a.w.xxx);\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2866 = step(0.5f, frac(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            float2 param_10 = float2(fa_fx_holo_b.w, 7.0f);\n            float3 param_11 = fa_fx_holo_a.xyz;\n            float3 _2882 = scene_rgb(param_11);\n            rgb = lerp(rgb, ((_2882 * (0.25f + (1.10000002384185791015625f * dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f))))) * (1.0f - (0.449999988079071044921875f * _2866))) * (1.0f - (fa_fx_holo_b.y * fa_fx_hash(param_10))), fa_fx_holo_a.w.xxx);\n            alpha *= lerp(1.0f, 0.89999997615814208984375f - (0.4000000059604644775390625f * _2866), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            float2 param_12 = fa_fx_p;\n            float2 param_13 = _2509;\n            float2 param_14 = _2514;\n            float2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5f);\n            bool param_18 = true;\n            float3 param_19 = fa_fx_inner_a.xyz;\n            float3 _2941 = scene_rgb(param_19);\n            rgb = lerp(rgb, _2941, ((_2593 * (1.0f - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w).xxx);\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            float3 param_20 = fa_fx_flash_a.xyz;\n            float3 _2960 = scene_rgb(param_20);\n            rgb = lerp(rgb, _2960, fa_fx_flash_a.w.xxx);\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2993 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875f);\n            float _2998 = 0.5f * _2993;\n            float3 param_21 = fa_fx_shine_a.xyz;\n            float3 _3016 = scene_rgb(param_21);\n            rgb = lerp(rgb, _3016, ((1.0f - smoothstep(0.0f, _2998, abs(((dot(_2504 - 0.5f.xx, fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05f)) + 0.5f) - lerp((-0.5f) * _2993, 1.0f + _2998, fa_fx_shine_b.x)))) * fa_fx_shine_a.w).xxx);\n        }\n    }\n    float4 acc = 0.0f.xxxx;\n    if (fa_fx_pass != 2)\n    {\n        float _3032 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3050 = int(fa_fx_shad_b.w + 0.5f);\n            float2 _3054 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            float2 param_22 = _3054;\n            float2 param_23 = _2509;\n            float2 param_24 = _2514;\n            float s = 2.0f * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3050; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0f;\n                float2 param_27 = _3054 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                float2 param_28 = _2509;\n                float2 param_29 = _2514;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3106 = ((s / (2.0f + float(_3050))) * fa_fx_shad_a.w) * _3032;\n            float3 param_30 = fa_fx_shad_a.xyz;\n            float3 _3110 = scene_rgb(param_30);\n            acc = float4(_3110 * _3106, _3106);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            float2 param_31 = fa_fx_p;\n            float2 param_32 = _2509;\n            float2 param_33 = _2514;\n            float2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5f);\n            float _3146 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0f, 1.0f) * _3032;\n            float3 param_37 = fa_fx_glow_a.xyz;\n            float3 _3150 = scene_rgb(param_37);\n            acc = float4(_3150 * _3146, _3146) + (acc * (1.0f - _3146));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            float2 param_38 = fa_fx_p;\n            float2 param_39 = _2509;\n            float2 param_40 = _2514;\n            float2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5f);\n            bool param_44 = false;\n            float _3195 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0f - _2593)) * fa_fx_outl_a.w) * _3032;\n            float3 param_45 = fa_fx_outl_a.xyz;\n            float3 _3199 = scene_rgb(param_45);\n            acc = float4(_3199 * _3195, _3195) + (acc * (1.0f - _3195));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0f;\n    }\n    float4 _3224 = acc;\n    float4 _3228 = float4(rgb * alpha, alpha) + (_3224 * (1.0f - alpha));\n    acc = _3228;\n    float3 _3232;\n    if (_3228.w > 9.9999997473787516355514526367188e-06f)\n    {\n        _3232 = acc.xyz / acc.w.xxx;\n    }\n    else\n    {\n        _3232 = rgb;\n    }\n    return float4(_3232, acc.w);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _200 = int(g0.w);\n    float2 _216 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _221 = int2(_216);\n    int2 _232 = min((_221 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _237 = _216 - float2(_221);\n    int2 _263 = int2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    float4 _295 = _237.x.xxxx;\n    return lerp(lerp(fa_fg_tex.Load(int3(_263 + _221, 0)), fa_fg_tex.Load(int3(_263 + int2(_232.x, _221.y), 0)), _295), lerp(fa_fg_tex.Load(int3(_263 + int2(_221.x, _232.y), 0)), fa_fg_tex.Load(int3(_263 + _232, 0)), _295), _237.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _341 = clamp(r, 0.0f, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0f + (((g0.z - 1.0f) * log(_341 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _371 = g0.z - 1.0f;\n    int _373 = int(clamp(floor(_346), 0.0f, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0f;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = clamp((_341 - _377) / max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_373 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _373 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _373;\n    float2 param_7 = s;\n    float4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _444 = _441.w;\n    float _448 = max(_444 - lo.w, 0.0f);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _456 = -_448;\n        _452 = (1.0f - exp(_456 * _415)) / (1.0f - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return float4(lerp(lo.xyz, _441.xyz, _452.xxx), exp(-lerp(lo.w, _444, _415)));\n}\n\nvoid frag_main()\n{\n    fa_fx_ddx = ddx(uv);\n    fa_fx_ddy = ddy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4179 = fa_fx_v > 0.5f;\n    if (_4179)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4191 = params.x > 31.5f;\n    if (_4191)\n    {\n        mode -= 32.0f;\n    }\n    float _4199 = mode;\n    bool _4201 = _4199 > 15.5f;\n    if (_4201)\n    {\n        mode -= 16.0f;\n    }\n    float _4209 = mode;\n    bool _4211 = _4209 > 7.5f;\n    if (_4211)\n    {\n        mode -= 8.0f;\n    }\n    if (mode < 0.5f)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4201)\n        {\n            float4 param = frag_color;\n            float param_1 = 5.0f;\n            frag_color = float4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5f)\n        {\n            frag_color = shape_color();\n            if (_4201)\n            {\n                float4 param_2 = frag_color;\n                float param_3 = 5.0f;\n                frag_color = float4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5f)\n            {\n                float4 _4269 = fa_fx_color();\n                float4 _4271 = _4269 * color;\n                float4 param_4 = _4271;\n                float param_5 = mode;\n                float _4278 = _4271.w;\n                frag_color = float4(lit_color(param_4, param_5), _4278);\n                if (_1045_fx_rim.w > 0.5f)\n                {\n                    float param_6 = _4278;\n                    float param_7 = mode;\n                    float4 _4294 = frag_color;\n                    float3 _4296 = _4294.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4296.x;\n                    frag_color.y = _4296.y;\n                    frag_color.z = _4296.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5f)\n                {\n                    if (_4179)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = 0.0f.xxxx;\n                        }\n                        else\n                        {\n                            float4 _4318 = fa_fx_picture();\n                            float3 param_8 = color.xyz;\n                            float3 _4322 = fa_fx_recolor(param_8);\n                            frag_color = float4(_4322 * _4318.xyz, color.w * _4318.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = float4(color.xyz, color.w * tex.Sample(smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4354 = length(uv);\n                    float _4357 = fwidth(_4354);\n                    float _4358 = max(_4357, 9.9999997473787516355514526367188e-05f);\n                    float cov;\n                    if (mode < 1.5f)\n                    {\n                        cov = clamp(((1.0f - _4354) / _4358) + 0.5f, 0.0f, 1.0f);\n                    }\n                    else\n                    {\n                        if (mode < 2.5f)\n                        {\n                            cov = clamp(((1.0f - _4354) / _4358) + 0.5f, 0.0f, 1.0f) * clamp(((_4354 - params.y) / _4358) + 0.5f, 0.0f, 1.0f);\n                        }\n                        else\n                        {\n                            float _4398 = clamp(1.0f - _4354, 0.0f, 1.0f);\n                            cov = (_4398 * _4398) * (3.0f - (2.0f * _4398));\n                        }\n                    }\n                    float3 _4407;\n                    if (_4201)\n                    {\n                        float4 param_9 = color;\n                        float param_10 = 5.0f;\n                        _4407 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4407 = color.xyz;\n                    }\n                    frag_color = float4(_4407, color.w * cov);\n                }\n            }\n        }\n    }\n    if (_1045_fx_emit.w > 0.5f)\n    {\n        float3 e = _1045_fx_emit.xyz;\n        if (_1045_fx_emit.w > 1.5f)\n        {\n            float3 param_11 = fx_emissive_tex.SampleGrad(smp, (fa_fx_p * _1045_fx_emit_uv.xy) + _1045_fx_emit_uv.zw, fa_fx_ddx * _1045_fx_emit_uv.xy, fa_fx_ddy * _1045_fx_emit_uv.xy).xyz;\n            float param_12 = _1045_fx_emit.w - 2.0f;\n            float3 _4471 = fa_tex_fix(param_11, param_12);\n            e *= _4471;\n        }\n        float4 _4475 = frag_color;\n        float3 _4477 = _4475.xyz + e;\n        frag_color.x = _4477.x;\n        frag_color.y = _4477.y;\n        frag_color.z = _4477.z;\n    }\n    float param_13 = mode;\n    QuadInput _4487 = fa_quad_input(param_13);\n    float4 _4894 = frag_color;\n    fa_inst_load();\n    QuadInput _4893 = { fa_fx_p, _4487.color, _4487.world_pos, _4487.screen_uv, _4487.time, _4487.mode, _4487.custom, _4487.life };\n    QuadInput param_14 = _4893;\n    QuadSurface _4896 = { _4894 };\n    QuadSurface param_15 = _4896;\n    fragment(param_14, param_15);\n    _4894 = param_15.color;\n    frag_color = param_15.color;\n    if (_4179)\n    {\n        float4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4191)\n    {\n        float4 _4512 = frag_color;\n        float3 param_17 = color2.xyz;\n        float3 _4517 = scene_rgb(param_17);\n        float3 _4521 = lerp(_4512.xyz, _4517, color2.w.xxx);\n        frag_color.x = _4521.x;\n        frag_color.y = _4521.y;\n        frag_color.z = _4521.z;\n    }\n    if (_4211)\n    {\n        frag_color = float4(lerp(1.0f.xxx, frag_color.xyz, frag_color.w.xxx), 1.0f);\n    }\n    bool _4544 = _1045_fog_col.w > 0.0f;\n    bool _4552;\n    if (!_4544)\n    {\n        _4552 = _1045_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4552 = _4544;\n    }\n    if (_4552)\n    {\n        float3 _4566 = float3(world_xy, world_z) - _1045_fog_eye.xyz;\n        float _4572 = dot(_4566, _1045_fog_c.xyz);\n        bool _4576 = _1045_fog_c.w > 0.5f;\n        float _4577;\n        if (_4576)\n        {\n            _4577 = _4572;\n        }\n        else\n        {\n            _4577 = length(_4566);\n        }\n        float _4589 = _4577 - _1045_fog_b.x;\n        if (_4589 > 0.0f)\n        {\n            float _4598 = _1045_fog_col.w * _4589;\n            float tau = _4598 * _4598;\n            if (_1045_fog_b.y > 0.0f)\n            {\n                float _4614;\n                if (_4576)\n                {\n                    _4614 = world_xy.y - (_1045_fog_c.y * _4572);\n                }\n                else\n                {\n                    _4614 = _1045_fog_eye.y;\n                }\n                float _4635 = lerp(_4614, world_xy.y, clamp(_1045_fog_b.x / _4577, 0.0f, 1.0f));\n                float _4639 = world_xy.y - _4635;\n                float _4644 = _4635 - _1045_fog_b.z;\n                float _4649 = world_xy.y - _1045_fog_b.z;\n                bool _4652 = _4644 <= 0.0f;\n                bool _4653 = !_4652;\n                bool _4659;\n                if (_4653)\n                {\n                    _4659 = _1045_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4659 = _4652;\n                }\n                float _4660;\n                if (_4659)\n                {\n                    _4660 = _1045_fog_b.y;\n                }\n                else\n                {\n                    _4660 = _1045_fog_b.y * exp(-min(_1045_fog_b.w * _4644, 80.0f));\n                }\n                bool _4687;\n                if (_4653)\n                {\n                    _4687 = _1045_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4687 = _4652;\n                }\n                float _4688;\n                if (_4687)\n                {\n                    _4688 = _1045_fog_b.y * _4644;\n                }\n                else\n                {\n                    _4688 = (_1045_fog_b.y * (1.0f - exp(-min(_1045_fog_b.w * _4644, 80.0f)))) / _1045_fog_b.w;\n                }\n                bool _4713 = _4649 <= 0.0f;\n                bool _4720;\n                if (!_4713)\n                {\n                    _4720 = _1045_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4720 = _4713;\n                }\n                float _4721;\n                if (_4720)\n                {\n                    _4721 = _1045_fog_b.y * _4649;\n                }\n                else\n                {\n                    _4721 = (_1045_fog_b.y * (1.0f - exp(-min(_1045_fog_b.w * _4649, 80.0f)))) / _1045_fog_b.w;\n                }\n                float _4748;\n                if (abs(_4639) < 0.001000000047497451305389404296875f)\n                {\n                    _4748 = _4660;\n                }\n                else\n                {\n                    _4748 = (_4721 - _4688) / _4639;\n                }\n                tau += (_4589 * max(_4748, 0.0f));\n            }\n            float4 _4771 = frag_color;\n            float3 _4779 = lerp(_4771.xyz, _1045_fog_col.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n            frag_color.x = _4779.x;\n            frag_color.y = _4779.y;\n            frag_color.z = _4779.z;\n        }\n    }\n    if (_1045_fa_fg0.x > 0.0f)\n    {\n        float4 param_18 = _1045_fa_fg0;\n        float4 param_19 = _1045_fa_fg1;\n        float2 param_20 = (gl_FragCoord.xy - _1045_fa_fg_rect.xy) * _1045_fa_fg_rect.zw;\n        float param_21 = length(float3(world_xy, world_z) - _1045_fa_fg_eye.xyz);\n        float4 _4826 = fa_fog_read(param_18, param_19, param_20, param_21);\n        float3 _4831;\n        if (_1045_fa_fg_eye.w < 0.5f)\n        {\n            _4831 = _4826.xyz;\n        }\n        else\n        {\n            float3 _4840;\n            if (_1045_fa_fg_eye.w < 1.5f)\n            {\n                _4840 = 0.0f.xxx;\n            }\n            else\n            {\n                _4840 = (1.0f - _4826.w).xxx;\n            }\n            _4831 = _4840;\n        }\n        float4 _4850 = frag_color;\n        float3 _4856 = (_4850.xyz * _4826.w) + _4831;\n        frag_color.x = _4856.x;\n        frag_color.y = _4856.y;\n        frag_color.z = _4856.z;\n    }\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    xform = stage_input.xform;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    fa_fx_v = stage_input.fa_fx_v;\n    params = stage_input.params;\n    shape_rs = stage_input.shape_rs;\n    color2 = stage_input.color2;\n    world_z = stage_input.world_z;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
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
      "fs": "struct QuadInput\n{\n    float2 uv;\n    float4 color;\n    float2 world_pos;\n    float2 screen_uv;\n    float time;\n    float mode;\n    float4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    float4 color;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\ncbuffer quad_fs_params : register(b1)\n{\n    float4 _131_lit : packoffset(c0);\n    float4 _131_ambient : packoffset(c1);\n    float4 _131_normal_uv : packoffset(c2);\n    float4 _131_flat_ambient : packoffset(c3);\n    float4 _131_light_map : packoffset(c4);\n    float4 _131_light_pos[16] : packoffset(c5);\n    float4 _131_light_color[16] : packoffset(c21);\n    float4 _131_light_shadow_v[16] : packoffset(c37);\n    float4 _131_fog_col : packoffset(c53);\n    float4 _131_fog_b : packoffset(c54);\n    float4 _131_fog_c : packoffset(c55);\n    float4 _131_fog_eye : packoffset(c56);\n    float4 _131_fa_time : packoffset(c57);\n    float4 _131_fa_weather : packoffset(c58);\n    float4 _131_fa_weather2 : packoffset(c59);\n    float4 _131_fa_target : packoffset(c60);\n    float4 _131_fx_emit : packoffset(c61);\n    float4 _131_fx_emit_uv : packoffset(c62);\n    float4 _131_fx_rim : packoffset(c63);\n    float4 _131_fx_rim_uv : packoffset(c64);\n    float4 _131_light_cookie[16] : packoffset(c65);\n    float4 _131_light_cookie_xf[16] : packoffset(c81);\n    float4 _131_fa_scene : packoffset(c97);\n    float4 _131_fa_world_uv[3] : packoffset(c98);\n    float4 _131_gi_xf : packoffset(c101);\n    float4 _131_gi_p : packoffset(c102);\n    float4 _131_fa_fg0 : packoffset(c103);\n    float4 _131_fa_fg1 : packoffset(c104);\n    float4 _131_fa_fg_rect : packoffset(c105);\n    float4 _131_fa_fg_eye : packoffset(c106);\n};\n\nByteAddressBuffer points : register(t1);\nTexture2D<float4> tex : register(t0);\nSamplerState smp : register(s0);\n\nstatic float4 gl_FragCoord;\nstatic float2 uv;\nstatic float4 color;\nstatic float2 world_xy;\nstatic float2 shape_half;\nstatic int fa_inst_index_v;\nstatic float4 frag_color;\nstatic float3 xform;\nstatic float2 params;\nstatic float4 color2;\nstatic float2 shape_rs;\nstatic float world_z;\nstatic float fa_fx_v;\n\nstruct SPIRV_Cross_Input\n{\n    float2 uv : TEXCOORD0;\n    float4 color : TEXCOORD1;\n    float2 params : TEXCOORD2;\n    float2 world_xy : TEXCOORD3;\n    float4 color2 : TEXCOORD4;\n    float2 shape_half : TEXCOORD5;\n    float2 shape_rs : TEXCOORD6;\n    float3 xform : TEXCOORD7;\n    float world_z : TEXCOORD8;\n    nointerpolation int fa_inst_index_v : TEXCOORD9;\n    nointerpolation float fa_fx_v : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 frag_color : SV_Target0;\n};\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nfloat2 fa_screen_uv()\n{\n    float2 _143 = (gl_FragCoord.xy - float2(_131_fa_target.w, 0.0f)) * _131_fa_target.xy;\n    float _149 = _143.y;\n    return float2(_143.x, lerp(_149, 1.0f - _149, _131_fa_target.z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5f;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5f) && (base_mode < 3.5f);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0f;\n    }\n    QuadInput _338 = { uv, color, world_xy, fa_screen_uv(), _131_fa_time.x, base_mode, 0.0f.xxxx, _204 };\n    return _338;\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).x;\n    s.color.y = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).y;\n    s.color.z = asfloat(points.Load4(fa_inst_index_v * 32 + 16)).z;\n}\n\nvoid frag_main()\n{\n    float4 _246 = tex.Sample(smp, uv);\n    float3 param = _246.xyz;\n    float param_1 = xform.y;\n    float3 _257 = fa_tex_fix(param, param_1);\n    frag_color = float4(_257, _246.w) * color;\n    float param_2 = 0.0f;\n    float4 _318 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface _320 = { _318 };\n    QuadSurface param_4 = _320;\n    fragment(param_3, param_4);\n    _318 = param_4.color;\n    frag_color = param_4.color;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    uv = stage_input.uv;\n    color = stage_input.color;\n    world_xy = stage_input.world_xy;\n    shape_half = stage_input.shape_half;\n    fa_inst_index_v = stage_input.fa_inst_index_v;\n    xform = stage_input.xform;\n    params = stage_input.params;\n    color2 = stage_input.color2;\n    shape_rs = stage_input.shape_rs;\n    world_z = stage_input.world_z;\n    fa_fx_v = stage_input.fa_fx_v;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.frag_color = frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_122",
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
