{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "glsl430",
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
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 vs_params[8];\nlayout(location = 9) flat out int fa_inst_index_v;\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 10) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    vec3 _86 = v.world_pos;\n    vec2 _93 = fa_vs_points.data[gl_InstanceID].pos.xy + ((_86.xy * fa_vs_points.data[gl_InstanceID].pos.w) * ((fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0)) ? 0.0 : 1.0));\n    v.world_pos.x = _93.x;\n    v.world_pos.y = _93.y;\n}\n\nvoid main()\n{\n    fa_inst_index_v = gl_InstanceID;\n    vec3 _219 = position;\n    vec2 _220 = texcoord0;\n    vec4 _221 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _132 = fa_srgb_to_linear(param);\n        vec4 _233 = _221;\n        _233.x = _132.x;\n        _233.y = _132.y;\n        _233.z = _132.z;\n        _221 = _233;\n    }\n    QuadVertex param_1 = QuadVertex(_219, _220, _221);\n    vertex(param_1);\n    _219 = param_1.world_pos;\n    _220 = param_1.uv;\n    _221 = param_1.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_1.world_pos, 1.0);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _197 = mod(params0.x, 8.0);\n    bool _200 = _197 < 0.5;\n    bool _211;\n    if (!_200)\n    {\n        _211 = (_197 > 3.5) && (_197 < 6.5);\n    }\n    else\n    {\n        _211 = _200;\n    }\n    float _212;\n    if (_211)\n    {\n        _212 = shape_half0.y;\n    }\n    else\n    {\n        _212 = 0.0;\n    }\n    fa_fx_v = _212;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 quad_fs_params[107];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in int fa_inst_index_v;\nlayout(location = 10) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1404 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1414 = _1404 + vec3(dot(_1404, _1404.yzx + vec3(33.3300018310546875)));\n    return fract((_1414.x + _1414.y) * _1414.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1499 = int(fa_fx_v + 0.5);\n    int t = _1499;\n    int param = _1499;\n    vec4 _1503 = fa_fx_texel(param);\n    vec4 h0 = _1503;\n    fa_fx_glyph = _1503.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1529 = t;\n        int _1530 = _1529 + int(h0.x - 0.5);\n        t = _1530;\n        int param_2 = _1530;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1538 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1543 = fa_fx_texel(param_4);\n    t += 3;\n    int _1550 = int(h0.x + 0.5);\n    fa_fx_mask = _1550;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1543.xy;\n    vec2 cell = gcell;\n    vec2 _1565;\n    if (fa_fx_glyph)\n    {\n        _1565 = gframe.xy;\n    }\n    else\n    {\n        _1565 = _1538.xy;\n    }\n    vec2 lo = _1565;\n    vec2 _1576;\n    if (fa_fx_glyph)\n    {\n        _1576 = gframe.zw;\n    }\n    else\n    {\n        _1576 = _1538.zw;\n    }\n    vec2 hi = _1576;\n    if (h0.y > 0.5)\n    {\n        vec2 _1592 = _1538.xy;\n        vec2 _1595 = _1538.zw;\n        vec2 _1599 = floor(((uv - _1592) / _1595) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1599;\n        vec2 _1606 = _1592 + (_1599 * _1595);\n        lo = _1606;\n        hi = _1606 + _1543.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1550 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1550 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1550 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1550 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1550 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1550 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1550 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1550 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1754 = (_1550 & 256) != 0;\n    if (_1754)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1550 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1778 = (_1550 & 1024) != 0;\n    if (_1778)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1790 = (_1550 & 2048) != 0;\n    if (_1790)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1802 = (_1550 & 4096) != 0;\n    if (_1802)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1550 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1550 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1550 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1550 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1881 = (_1550 & 131072) != 0;\n    if (_1881)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1550 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1910 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1790)\n        {\n            float _1924 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1929 = (lo + hi) * 0.5;\n            p = _1929 + ((p - _1929) * vec2(1.0 / _1924, _1924));\n        }\n        if (_1881)\n        {\n            float _1949;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1949 = 1.0 - _1910.y;\n            }\n            else\n            {\n                _1949 = _1910.y;\n            }\n            float _1959 = clamp(_1949, 0.0, 1.0);\n            vec2 _4964 = p;\n            _4964.x = _4964.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1959) * _1959) * fa_fx_upp.x);\n            p = _4964;\n        }\n        if (_1778)\n        {\n            vec2 _1993 = (p - lo) / fa_fx_upp;\n            float _1998 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2002 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1993.y * _1998) + _2002), fa_fx_wave.y * sin((_1993.x * _1998) + _2002)) * fa_fx_upp);\n        }\n        if (_1754)\n        {\n            float _2047 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2047, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2047 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4973 = p;\n                _4973.x = _4973.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4973;\n            }\n        }\n        if (_1802)\n        {\n            vec2 _2096 = (p - lo) / fa_fx_upp;\n            vec2 _2102 = (hi - lo) / fa_fx_upp;\n            vec2 _2121 = lo + ((floor((floor(_2096 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2124 = _2096.x;\n            bool _2125 = _2124 >= 0.0;\n            bool _2131;\n            if (_2125)\n            {\n                _2131 = _2096.y >= 0.0;\n            }\n            else\n            {\n                _2131 = _2125;\n            }\n            bool _2139;\n            if (_2131)\n            {\n                _2139 = _2124 <= _2102.x;\n            }\n            else\n            {\n                _2139 = _2131;\n            }\n            bool _2147;\n            if (_2139)\n            {\n                _2147 = _2096.y <= _2102.y;\n            }\n            else\n            {\n                _2147 = _2139;\n            }\n            vec2 _2149;\n            if (_2147)\n            {\n                vec2 _2155 = fa_fx_upp * 0.5;\n                _2149 = clamp(_2121, lo + _2155, hi - _2155);\n            }\n            else\n            {\n                _2149 = _2121;\n            }\n            p = _2149;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2171 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2171.x);\n    }\n    vec3 param = _2171.xyz;\n    float param_1 = xform.y;\n    vec3 _2185 = fa_tex_fix(param, param_1);\n    return vec4(_2185, _2171.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2197 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2203 = _2197.x;\n    bool _2205 = p.x >= (fa_fx_lo.x - _2203);\n    bool _2216;\n    if (_2205)\n    {\n        _2216 = p.y >= (fa_fx_lo.y - _2197.y);\n    }\n    else\n    {\n        _2216 = _2205;\n    }\n    bool _2227;\n    if (_2216)\n    {\n        _2227 = p.x <= (fa_fx_hi.x + _2203);\n    }\n    else\n    {\n        _2227 = _2216;\n    }\n    bool _2238;\n    if (_2227)\n    {\n        _2238 = p.y <= (fa_fx_hi.y + _2197.y);\n    }\n    else\n    {\n        _2238 = _2227;\n    }\n    return _2238;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2252;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2258 = fa_linear_to_srgb(param);\n            _2252 = _2258;\n        }\n        else\n        {\n            _2252 = c;\n        }\n        vec3 res = c;\n        int _2271 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2271; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2295 = fa_fx_texel(param_2);\n            vec3 param_3 = _2295.xyz;\n            vec3 _2310 = scene_rgb(param_3);\n            res = mix(res, _2310, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2252, fa_fx_texel(param_1).xyz))) * _2295.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4989 = t;\n        _4989.w = 0.0;\n        t = _4989;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2380 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2384 = fa_fx_p - _2380;\n        vec2 param_2 = _2384;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2390 = fa_fx_p + _2380;\n        vec2 param_3 = _2390;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2384;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4991 = tr;\n            _4991.w = 0.0;\n            tr = _4991;\n        }\n        vec2 param_5 = _2390;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4993 = tb;\n            _4993.w = 0.0;\n            tb = _4993;\n        }\n        float _2419 = max(t.w, max(tr.w, tb.w));\n        vec3 _2440;\n        if (_2419 > 9.9999997473787516355514526367188e-06)\n        {\n            _2440 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2419);\n        }\n        else\n        {\n            _2440 = t.xyz;\n        }\n        t = vec4(_2440, _2419);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2463 = fa_fx_recolor(param_6);\n        vec4 _5004 = t;\n        _5004.x = _2463.x;\n        _5004.y = _2463.y;\n        _5004.z = _2463.z;\n        t = _5004;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1001 = texture(tex_smp, p);\n    vec3 param = _1001.xyz;\n    float param_1 = xform.y;\n    vec3 _1011 = fa_tex_fix(param, param_1);\n    return vec4(_1011, _1001.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2475;\n    if (fa_fx_v > 0.5)\n    {\n        _2475 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2475 = tex_color(param);\n    }\n    return _2475;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3299 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3306 = textureLod(fx_gi_tex_light_smp, _3299, 0.0);\n    float _3309 = _3299.x;\n    bool _3310 = _3309 >= 0.0;\n    bool _3316;\n    if (_3310)\n    {\n        _3316 = _3299.y >= 0.0;\n    }\n    else\n    {\n        _3316 = _3310;\n    }\n    bool _3322;\n    if (_3316)\n    {\n        _3322 = _3309 <= 1.0;\n    }\n    else\n    {\n        _3322 = _3316;\n    }\n    bool _3328;\n    if (_3322)\n    {\n        _3328 = _3299.y <= 1.0;\n    }\n    else\n    {\n        _3328 = _3322;\n    }\n    bool _3335;\n    if (_3328)\n    {\n        _3335 = _3306.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3335 = _3328;\n    }\n    vec3 _3336;\n    if (_3335)\n    {\n        _3336 = (_3306.xyz / vec3(_3306.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3336 = vec3(0.0);\n    }\n    return _3336;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _501 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_501.x * 255.0) + 0.5) * 256.0) + floor((_501.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0 * floor(_598 * 0.0009765625));\n    float _611 = _608 + 1.0;\n    float i1 = _611;\n    if (_611 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _598);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _648 = length(d);\n    float result = 1.0;\n    if (_648 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _659 = atan(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0)\n        {\n            _662 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875;\n        float _681 = min((size * 10.0) / _648, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0 * floor(_706 * 0.0009765625));\n            float _720 = shadow_texel(param, param_1) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _751 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _648)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _775 = 1.0 - (0.800000011920928955078125 * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _533 = atan(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0)\n    {\n        _536 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875;\n    float _553 = min(floor(_548), 1023.0);\n    float _560 = _553 + 1.0;\n    float i1 = _560;\n    if (_560 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _522) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _522) + 0.5, 0.0, 1.0), _548 - _553);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _855 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5;\n    vec2 c = vec2(_859, 0.5 - _855.y);\n    bool _867 = _859 >= 0.0;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    vec2 _887 = c;\n    vec2 _892 = clamp(_887, vec2(0.001953125), vec2(0.998046875));\n    c = _892;\n    return vec3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3273 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3273.xy, 0.0);\n    return cookie_value(param_3) * _3273.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3358 = quad_fs_params[0].y > 0.5;\n    if (_3358)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3394 = fa_tex_fix(param, param_1);\n        vec3 _3397 = (_3394 * 2.0) - vec3(1.0);\n        float _3404 = cos(params.y);\n        float _3406 = sin(params.y);\n        n = normalize(vec3((vec2(_3404, _3406) * _3397.x) + ((vec2(-_3406, _3404) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3397.y), max(_3397.z, 0.0500000007450580596923828125)));\n    }\n    bool _3439 = !_3358;\n    bool _3445;\n    if (_3439)\n    {\n        _3445 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3445 = _3439;\n    }\n    vec3 _3448;\n    if (_3445)\n    {\n        _3448 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3448 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3448;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3473;\n    if (_3445)\n    {\n        _3473 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3473 = _3445;\n    }\n    if (_3473)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3599;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3510;\n        if (!_3445)\n        {\n            _3510 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3510 = _3445;\n        }\n        if (_3510)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3536 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3536) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3555 = vec3(_3536, quad_fs_params[i * 1 + 5].z);\n            l = _3555 / vec3(max(length(_3555), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3536;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3536;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3358)\n        {\n            _3599 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3599 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3599));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3858 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3862 = uv * _3858;\n    float _3868 = _3858.x;\n    float _3870 = _3858.y;\n    float _3872 = clamp(shape_rs.x, 0.0, min(_3868, _3870));\n    vec2 _3883 = (abs(_3862) - _3858) + vec2(_3872);\n    float d = (length(max(_3883, vec2(0.0))) + min(max(_3883.x, _3883.y), 0.0)) - _3872;\n    float ax = params.y;\n    bool _3904 = params.y > 15.0;\n    if (_3904)\n    {\n        ax -= 20.0;\n    }\n    float _3915;\n    if (ax <= (-1.5))\n    {\n        _3915 = (-2.0) - ax;\n    }\n    else\n    {\n        _3915 = 0.0;\n    }\n    if (_3915 > 0.0)\n    {\n        float _3929 = _3915 * 0.5;\n        d = abs(d + _3929) - _3929;\n    }\n    float _3937 = fwidth(d);\n    float _3938 = max(_3937, 9.9999997473787516355514526367188e-05);\n    float _3948 = clamp(0.5 - (d / max(shape_rs.y, _3938)), 0.0, 1.0);\n    float _3953;\n    if (shape_rs.y > _3938)\n    {\n        _3953 = (_3948 * _3948) * (3.0 - (2.0 * _3948));\n    }\n    else\n    {\n        _3953 = _3948;\n    }\n    vec4 c = color;\n    bool _3973 = (_3915 <= 0.0) && (ax > (-0.5));\n    if (_3973)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3987 = cos(ax);\n            float _3989 = sin(ax);\n            g = ((dot(_3862, vec2(_3987, _3989)) / max((abs(_3987) * _3868) + (abs(_3989) * _3870), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3904)\n        {\n            vec4 _4032 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4032;\n            vec3 param = _4032.xyz;\n            float param_1 = xform.y;\n            vec3 _4039 = fa_tex_fix(param, param_1);\n            vec4 _5069 = c;\n            _5069.x = _4039.x;\n            _5069.y = _4039.y;\n            _5069.z = _4039.z;\n            c = _5069;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4051 = scene_rgb(param_2);\n            vec4 _4076 = mix(vec4(color.xyz * color.w, color.w), vec4(_4051 * color2.w, color2.w), vec4(g));\n            float _4078 = _4076.w;\n            vec3 _4080;\n            if (_4078 > 9.9999997473787516355514526367188e-06)\n            {\n                _4080 = _4076.xyz / vec3(_4078);\n            }\n            else\n            {\n                _4080 = color.xyz;\n            }\n            c = vec4(_4080, _4078);\n        }\n    }\n    vec4 _5078 = c;\n    _5078.w = _5078.w * _3953;\n    c = _5078;\n    if (_3973 || (shape_rs.y > 0.0))\n    {\n        float _4125 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4134 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4134 + vec3(_4125 * 0.0039215688593685626983642578125);\n            vec3 _4140 = fa_srgb_to_linear(param_4);\n            vec4 _5081 = c;\n            _5081.x = _4140.x;\n            _5081.y = _4140.y;\n            _5081.z = _4140.z;\n            c = _5081;\n        }\n        else\n        {\n            vec4 _4150 = c;\n            vec3 _4153 = _4150.xyz + vec3(_4125 * 0.0039215688593685626983642578125);\n            vec4 _5088 = _4150;\n            _5088.x = _4153.x;\n            _5088.y = _4153.y;\n            _5088.z = _4153.z;\n            c = _5088;\n        }\n        vec4 _5093 = c;\n        _5093.w = clamp(_5093.w + ((_4125 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5093.w)), 0.0, 1.0);\n        c = _5093;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3636 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3640 = textureGrad(tex_smp, fa_fx_p - _3636, fa_fx_ddx, fa_fx_ddy);\n    float _3641 = _3640.w;\n    vec4 _3653 = textureGrad(tex_smp, fa_fx_p + _3636, fa_fx_ddx, fa_fx_ddy);\n    float _3654 = _3653.w;\n    vec2 _3662 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3666 = textureGrad(tex_smp, fa_fx_p - _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3667 = _3666.w;\n    vec4 _3679 = textureGrad(tex_smp, fa_fx_p + _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3680 = _3679.w;\n    float _3695 = _3641 - _3654;\n    float _3698 = _3680 - _3667;\n    float _3708 = cos(params.y);\n    float _3710 = sin(params.y);\n    vec2 _3736 = ((vec2(_3708, _3710) * _3695) + ((vec2(-_3710, _3708) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3698)) / vec2(max(length(vec2(_3695, _3698)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3782 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3785 = length(_3782);\n            att = pow(clamp(1.0 - (_3785 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3782 / vec2(max(_3785, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3782;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3782;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3736, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3641, _3654), min(_3667, _3680))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1056 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1060 = _1056.y;\n    return vec2(_1056.x, mix(_1060, 1.0 - _1060, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1096 = base_mode < 0.5;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1108);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1161 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1166;\n    if (fa_fx_glyph)\n    {\n        _1166 = _1161.x;\n    }\n    else\n    {\n        _1166 = _1161.w;\n    }\n    bool _1179 = p.x >= lo.x;\n    bool _1187;\n    if (_1179)\n    {\n        _1187 = p.y >= lo.y;\n    }\n    else\n    {\n        _1187 = _1179;\n    }\n    bool _1195;\n    if (_1187)\n    {\n        _1195 = p.x <= hi.x;\n    }\n    else\n    {\n        _1195 = _1187;\n    }\n    bool _1203;\n    if (_1195)\n    {\n        _1203 = p.y <= hi.y;\n    }\n    else\n    {\n        _1203 = _1195;\n    }\n    return _1203 ? _1166 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1428 = floor(p);\n    vec2 _1431 = fract(p);\n    vec2 _1440 = (_1431 * _1431) * (vec2(3.0) - (_1431 * 2.0));\n    vec2 param = _1428;\n    vec2 param_1 = _1428 + vec2(1.0, 0.0);\n    float _1451 = _1440.x;\n    vec2 param_2 = _1428 + vec2(0.0, 1.0);\n    vec2 param_3 = _1428 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1451), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1451), _1440.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1212 = float((i % 3) - 1);\n    vec2 d = vec2(_1212, float((i / 3) - 1));\n    bool _1220 = _1212 != 0.0;\n    bool _1226;\n    if (_1220)\n    {\n        _1226 = d.y != 0.0;\n    }\n    else\n    {\n        _1226 = _1220;\n    }\n    if (_1226 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1256;\n    float _1308;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1256 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1256 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1256;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1256) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1306 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1308 = min(m, _1306);\n            }\n            else\n            {\n                _1308 = max(m, _1306);\n            }\n            m = _1308;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1329 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1345 = (radius * float(k)) / _1329;\n        float _1352 = 1.0 - (float(k - 1) / _1329);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1345) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1352 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1329 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2499 = fa_fx_p - fa_fx_lo;\n    vec2 _2504 = _2499 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2508 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2509 = fa_fx_lo - _2508;\n    vec2 _2514 = fa_fx_hi + _2508;\n    bool _2520 = fa_fx_p.x >= _2509.x;\n    bool _2528;\n    if (_2520)\n    {\n        _2528 = fa_fx_p.y >= _2509.y;\n    }\n    else\n    {\n        _2528 = _2520;\n    }\n    bool _2536;\n    if (_2528)\n    {\n        _2536 = fa_fx_p.x <= _2514.x;\n    }\n    else\n    {\n        _2536 = _2528;\n    }\n    bool _2544;\n    if (_2536)\n    {\n        _2544 = fa_fx_p.y <= _2514.y;\n    }\n    else\n    {\n        _2544 = _2536;\n    }\n    bool inside = _2544;\n    bool _2546 = !_2544;\n    bool _2552;\n    if (_2546)\n    {\n        _2552 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2552 = _2546;\n    }\n    if (_2552)\n    {\n        vec2 _2559 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2559;\n        bool _2564 = fa_fx_in(param);\n        bool _2573;\n        if (!_2564)\n        {\n            vec2 param_1 = fa_fx_p + _2559;\n            _2573 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2573 = _2564;\n        }\n        inside = _2573;\n    }\n    float _2576;\n    if (inside)\n    {\n        _2576 = c.w;\n    }\n    else\n    {\n        _2576 = 0.0;\n    }\n    float alpha = _2576;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2509;\n    vec2 param_4 = _2514;\n    float _2593 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2499) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2636 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2643 = smoothstep(_2636, _2636 + 0.0199999995529651641845703125, n);\n        float _2647 = _2636 + fa_fx_dis_b.x;\n        alpha *= _2643;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2667 = scene_rgb(param_6);\n        rgb = mix(rgb, _2667, vec3(((1.0 - smoothstep(_2647, _2647 + 0.0199999995529651641845703125, n)) * _2643) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2706 = ((dot(_2504 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2717 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2723 = smoothstep(_2717, _2717 + 0.0199999995529651641845703125, _2706);\n        float _2727 = _2717 + fa_fx_burn_c.x;\n        alpha *= _2723;\n        vec3 _2767 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2771 = scene_rgb(param_7);\n        vec3 _2774 = mix(_2767, _2771, vec3((((1.0 - smoothstep(_2727, _2727 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2706)) * _2723) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2774;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2779 = scene_rgb(param_8);\n        rgb = mix(_2774, _2779, vec3(((1.0 - smoothstep(_2727, _2727 + 0.0199999995529651641845703125, _2706)) * _2723) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2800 = cos(fa_fx_grad_b.w);\n            float _2803 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2504 - vec2(0.5), vec2(_2800, _2803)) / ((abs(_2800) + abs(_2803)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2831 = scene_rgb(param_9);\n            rgb = mix(rgb, _2831, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2866 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2882 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2882 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2866))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2866), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2509;\n            vec2 param_14 = _2514;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2941 = scene_rgb(param_19);\n            rgb = mix(rgb, _2941, vec3((_2593 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2960 = scene_rgb(param_20);\n            rgb = mix(rgb, _2960, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2993 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2998 = 0.5 * _2993;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3016 = scene_rgb(param_21);\n            rgb = mix(rgb, _3016, vec3((1.0 - smoothstep(0.0, _2998, abs(((dot(_2504 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2993, 1.0 + _2998, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3032 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3050 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3054 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3054;\n            vec2 param_23 = _2509;\n            vec2 param_24 = _2514;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3050; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3054 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2509;\n                vec2 param_29 = _2514;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3106 = ((s / (2.0 + float(_3050))) * fa_fx_shad_a.w) * _3032;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3110 = scene_rgb(param_30);\n            acc = vec4(_3110 * _3106, _3106);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2509;\n            vec2 param_33 = _2514;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3146 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3032;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3150 = scene_rgb(param_37);\n            acc = vec4(_3150 * _3146, _3146) + (acc * (1.0 - _3146));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2509;\n            vec2 param_40 = _2514;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3195 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2593)) * fa_fx_outl_a.w) * _3032;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3199 = scene_rgb(param_45);\n            acc = vec4(_3199 * _3195, _3195) + (acc * (1.0 - _3195));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3224 = acc;\n    vec4 _3228 = vec4(rgb * alpha, alpha) + (_3224 * (1.0 - alpha));\n    acc = _3228;\n    vec3 _3232;\n    if (_3228.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3232 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3232 = rgb;\n    }\n    return vec4(_3232, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _200 = int(g0.w);\n    vec2 _216 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _221 = ivec2(_216);\n    ivec2 _232 = min((_221 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _237 = _216 - vec2(_221);\n    ivec2 _263 = ivec2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    vec4 _295 = vec4(_237.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _263 + _221, 0), texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_232.x, _221.y), 0), _295), mix(texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_221.x, _232.y), 0), texelFetch(fa_fg_tex_shadow_smp, _263 + _232, 0), _295), vec4(_237.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _341 = clamp(r, 0.0, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0 + (((g0.z - 1.0) * log(_341 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _371 = g0.z - 1.0;\n    int _373 = int(clamp(floor(_346), 0.0, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = clamp((_341 - _377) / max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_373 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _373 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _373;\n    vec2 param_7 = s;\n    vec4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _444 = _441.w;\n    float _448 = max(_444 - lo.w, 0.0);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05)\n    {\n        float _456 = -_448;\n        _452 = (1.0 - exp(_456 * _415)) / (1.0 - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return vec4(mix(lo.xyz, _441.xyz, vec3(_452)), exp(-mix(lo.w, _444, _415)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4179 = fa_fx_v > 0.5;\n    if (_4179)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4191 = params.x > 31.5;\n    if (_4191)\n    {\n        mode -= 32.0;\n    }\n    float _4199 = mode;\n    bool _4201 = _4199 > 15.5;\n    if (_4201)\n    {\n        mode -= 16.0;\n    }\n    float _4209 = mode;\n    bool _4211 = _4209 > 7.5;\n    if (_4211)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4201)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4201)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4269 = fa_fx_color();\n                vec4 _4271 = _4269 * color;\n                vec4 param_4 = _4271;\n                float param_5 = mode;\n                float _4278 = _4271.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4278);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4278;\n                    float param_7 = mode;\n                    vec4 _4294 = frag_color;\n                    vec3 _4296 = _4294.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4296.x;\n                    frag_color.y = _4296.y;\n                    frag_color.z = _4296.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4179)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4318 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4322 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4322 * _4318.xyz, color.w * _4318.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4354 = length(uv);\n                    float _4357 = fwidth(_4354);\n                    float _4358 = max(_4357, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4354) / _4358) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4354) / _4358) + 0.5, 0.0, 1.0) * clamp(((_4354 - params.y) / _4358) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4398 = clamp(1.0 - _4354, 0.0, 1.0);\n                            cov = (_4398 * _4398) * (3.0 - (2.0 * _4398));\n                        }\n                    }\n                    vec3 _4407;\n                    if (_4201)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4407 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4407 = color.xyz;\n                    }\n                    frag_color = vec4(_4407, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4471 = fa_tex_fix(param_11, param_12);\n            e *= _4471;\n        }\n        vec4 _4475 = frag_color;\n        vec3 _4477 = _4475.xyz + e;\n        frag_color.x = _4477.x;\n        frag_color.y = _4477.y;\n        frag_color.z = _4477.z;\n    }\n    float param_13 = mode;\n    QuadInput _4487 = fa_quad_input(param_13);\n    vec4 _4894 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4487.color, _4487.world_pos, _4487.screen_uv, _4487.time, _4487.mode, _4487.custom, _4487.life);\n    QuadSurface param_15 = QuadSurface(_4894);\n    fragment(param_14, param_15);\n    _4894 = param_15.color;\n    frag_color = param_15.color;\n    if (_4179)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4191)\n    {\n        vec4 _4512 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4517 = scene_rgb(param_17);\n        vec3 _4521 = mix(_4512.xyz, _4517, vec3(color2.w));\n        frag_color.x = _4521.x;\n        frag_color.y = _4521.y;\n        frag_color.z = _4521.z;\n    }\n    if (_4211)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4544 = quad_fs_params[53].w > 0.0;\n    bool _4552;\n    if (!_4544)\n    {\n        _4552 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4552 = _4544;\n    }\n    if (_4552)\n    {\n        vec3 _4566 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4572 = dot(_4566, quad_fs_params[55].xyz);\n        bool _4576 = quad_fs_params[55].w > 0.5;\n        float _4577;\n        if (_4576)\n        {\n            _4577 = _4572;\n        }\n        else\n        {\n            _4577 = length(_4566);\n        }\n        float _4589 = _4577 - quad_fs_params[54].x;\n        if (_4589 > 0.0)\n        {\n            float _4598 = quad_fs_params[53].w * _4589;\n            float tau = _4598 * _4598;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4614;\n                if (_4576)\n                {\n                    _4614 = world_xy.y - (quad_fs_params[55].y * _4572);\n                }\n                else\n                {\n                    _4614 = quad_fs_params[56].y;\n                }\n                float _4635 = mix(_4614, world_xy.y, clamp(quad_fs_params[54].x / _4577, 0.0, 1.0));\n                float _4639 = world_xy.y - _4635;\n                float _4644 = _4635 - quad_fs_params[54].z;\n                float _4649 = world_xy.y - quad_fs_params[54].z;\n                bool _4652 = _4644 <= 0.0;\n                bool _4653 = !_4652;\n                bool _4659;\n                if (_4653)\n                {\n                    _4659 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4659 = _4652;\n                }\n                float _4660;\n                if (_4659)\n                {\n                    _4660 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4660 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4644, 80.0));\n                }\n                bool _4687;\n                if (_4653)\n                {\n                    _4687 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4687 = _4652;\n                }\n                float _4688;\n                if (_4687)\n                {\n                    _4688 = quad_fs_params[54].y * _4644;\n                }\n                else\n                {\n                    _4688 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4644, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4713 = _4649 <= 0.0;\n                bool _4720;\n                if (!_4713)\n                {\n                    _4720 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4720 = _4713;\n                }\n                float _4721;\n                if (_4720)\n                {\n                    _4721 = quad_fs_params[54].y * _4649;\n                }\n                else\n                {\n                    _4721 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4649, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4748;\n                if (abs(_4639) < 0.001000000047497451305389404296875)\n                {\n                    _4748 = _4660;\n                }\n                else\n                {\n                    _4748 = (_4721 - _4688) / _4639;\n                }\n                tau += (_4589 * max(_4748, 0.0));\n            }\n            vec4 _4771 = frag_color;\n            vec3 _4779 = mix(_4771.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4779.x;\n            frag_color.y = _4779.y;\n            frag_color.z = _4779.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4826 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4831;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4831 = _4826.xyz;\n        }\n        else\n        {\n            vec3 _4840;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4840 = vec3(0.0);\n            }\n            else\n            {\n                _4840 = vec3(1.0 - _4826.w);\n            }\n            _4831 = _4840;\n        }\n        vec4 _4850 = frag_color;\n        vec3 _4856 = (_4850.xyz * _4826.w) + _4831;\n        frag_color.x = _4856.x;\n        frag_color.y = _4856.y;\n        frag_color.z = _4856.z;\n    }\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "position"
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "texcoord0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color0"
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "params0"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color2_0"
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_half0"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_rs0"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_122",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1045",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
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
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 12,
              "stage": "fragment",
              "name": "fx_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 13,
              "stage": "fragment",
              "name": "fx_cookie_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fx_gi_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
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
              "glsl_binding_n": 0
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
              "glsl_binding_n": 1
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
              "glsl_binding_n": 3
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "fragment",
              "name": "fa_fx_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering"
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
            "sampler_slot": 11,
            "glsl_name": "fa_fx_tex_fa_fx_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0,
            "glsl_name": "normal_tex_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1,
            "glsl_name": "fx_gi_tex_light_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1,
            "glsl_name": "light_tex_light_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2,
            "glsl_name": "shadow_tex_shadow_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1,
            "glsl_name": "fx_cookie_tex_light_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0,
            "glsl_name": "fx_emissive_tex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_fg_tex_shadow_smp",
            "view_name": "fa_fg_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 24,
            "sampler_slot": 2,
            "glsl_name": "fa_fg_tex_shadow_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 quad_fs_params[107];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in int fa_inst_index_v;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 10) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nvoid main()\n{\n    vec4 _246 = texture(tex_smp, uv);\n    vec3 param = _246.xyz;\n    float param_1 = xform.y;\n    vec3 _257 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_257, _246.w) * color;\n    float param_2 = 0.0;\n    vec4 _318 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_318);\n    fragment(param_3, param_4);\n    _318 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main"
        },
        "fragment_func": {
          "entry_point": "main"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "position"
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "texcoord0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color0"
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "params0"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color2_0"
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_half0"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_rs0"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_122",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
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
              "sample_type": "float"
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
              "glsl_binding_n": 0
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
              "glsl_binding_n": 1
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
              "glsl_binding_n": 3
            }
          }
        ],
        "samplers": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering"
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
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
