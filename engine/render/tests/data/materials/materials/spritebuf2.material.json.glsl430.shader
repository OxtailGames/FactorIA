{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in int fa_inst_index_v;\nlayout(location = 10) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1114 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1124 = _1114 + vec3(dot(_1114, _1114.yzx + vec3(33.3300018310546875)));\n    return fract((_1124.x + _1124.y) * _1124.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1209 = int(fa_fx_v + 0.5);\n    int t = _1209;\n    int param = _1209;\n    vec4 _1213 = fa_fx_texel(param);\n    vec4 h0 = _1213;\n    fa_fx_glyph = _1213.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1240 = t;\n        int _1241 = _1240 + int(h0.x - 0.5);\n        t = _1241;\n        int param_2 = _1241;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1249 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1254 = fa_fx_texel(param_4);\n    t += 3;\n    int _1261 = int(h0.x + 0.5);\n    fa_fx_mask = _1261;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1254.xy;\n    vec2 cell = gcell;\n    vec2 _1276;\n    if (fa_fx_glyph)\n    {\n        _1276 = gframe.xy;\n    }\n    else\n    {\n        _1276 = _1249.xy;\n    }\n    vec2 lo = _1276;\n    vec2 _1287;\n    if (fa_fx_glyph)\n    {\n        _1287 = gframe.zw;\n    }\n    else\n    {\n        _1287 = _1249.zw;\n    }\n    vec2 hi = _1287;\n    if (h0.y > 0.5)\n    {\n        vec2 _1303 = _1249.xy;\n        vec2 _1306 = _1249.zw;\n        vec2 _1310 = floor(((uv - _1303) / _1306) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1310;\n        vec2 _1317 = _1303 + (_1310 * _1306);\n        lo = _1317;\n        hi = _1317 + _1254.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1261 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1261 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1261 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1261 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1261 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1261 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1261 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1261 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1465 = (_1261 & 256) != 0;\n    if (_1465)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1261 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1489 = (_1261 & 1024) != 0;\n    if (_1489)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1501 = (_1261 & 2048) != 0;\n    if (_1501)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1513 = (_1261 & 4096) != 0;\n    if (_1513)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1261 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1261 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1261 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1261 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1592 = (_1261 & 131072) != 0;\n    if (_1592)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1261 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1621 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1501)\n        {\n            float _1635 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1640 = (lo + hi) * 0.5;\n            p = _1640 + ((p - _1640) * vec2(1.0 / _1635, _1635));\n        }\n        if (_1592)\n        {\n            float _1660;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1660 = 1.0 - _1621.y;\n            }\n            else\n            {\n                _1660 = _1621.y;\n            }\n            float _1670 = clamp(_1660, 0.0, 1.0);\n            vec2 _4585 = p;\n            _4585.x = _4585.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1670) * _1670) * fa_fx_upp.x);\n            p = _4585;\n        }\n        if (_1489)\n        {\n            vec2 _1704 = (p - lo) / fa_fx_upp;\n            float _1709 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1713 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1704.y * _1709) + _1713), fa_fx_wave.y * sin((_1704.x * _1709) + _1713)) * fa_fx_upp);\n        }\n        if (_1465)\n        {\n            float _1758 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1758, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1758 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4594 = p;\n                _4594.x = _4594.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4594;\n            }\n        }\n        if (_1513)\n        {\n            vec2 _1807 = (p - lo) / fa_fx_upp;\n            vec2 _1813 = (hi - lo) / fa_fx_upp;\n            vec2 _1832 = lo + ((floor((floor(_1807 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1835 = _1807.x;\n            bool _1836 = _1835 >= 0.0;\n            bool _1842;\n            if (_1836)\n            {\n                _1842 = _1807.y >= 0.0;\n            }\n            else\n            {\n                _1842 = _1836;\n            }\n            bool _1850;\n            if (_1842)\n            {\n                _1850 = _1835 <= _1813.x;\n            }\n            else\n            {\n                _1850 = _1842;\n            }\n            bool _1858;\n            if (_1850)\n            {\n                _1858 = _1807.y <= _1813.y;\n            }\n            else\n            {\n                _1858 = _1850;\n            }\n            vec2 _1860;\n            if (_1858)\n            {\n                vec2 _1866 = fa_fx_upp * 0.5;\n                _1860 = clamp(_1832, lo + _1866, hi - _1866);\n            }\n            else\n            {\n                _1860 = _1832;\n            }\n            p = _1860;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1882 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1882.x);\n    }\n    vec3 param = _1882.xyz;\n    float param_1 = xform.y;\n    vec3 _1896 = fa_tex_fix(param, param_1);\n    return vec4(_1896, _1882.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1908 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1914 = _1908.x;\n    bool _1916 = p.x >= (fa_fx_lo.x - _1914);\n    bool _1927;\n    if (_1916)\n    {\n        _1927 = p.y >= (fa_fx_lo.y - _1908.y);\n    }\n    else\n    {\n        _1927 = _1916;\n    }\n    bool _1938;\n    if (_1927)\n    {\n        _1938 = p.x <= (fa_fx_hi.x + _1914);\n    }\n    else\n    {\n        _1938 = _1927;\n    }\n    bool _1949;\n    if (_1938)\n    {\n        _1949 = p.y <= (fa_fx_hi.y + _1908.y);\n    }\n    else\n    {\n        _1949 = _1938;\n    }\n    return _1949;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1963;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1969 = fa_linear_to_srgb(param);\n            _1963 = _1969;\n        }\n        else\n        {\n            _1963 = c;\n        }\n        vec3 res = c;\n        int _1982 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1982; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2006 = fa_fx_texel(param_2);\n            vec3 param_3 = _2006.xyz;\n            vec3 _2021 = scene_rgb(param_3);\n            res = mix(res, _2021, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1963, fa_fx_texel(param_1).xyz))) * _2006.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4610 = t;\n        _4610.w = 0.0;\n        t = _4610;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2091 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2095 = fa_fx_p - _2091;\n        vec2 param_2 = _2095;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2101 = fa_fx_p + _2091;\n        vec2 param_3 = _2101;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2095;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4612 = tr;\n            _4612.w = 0.0;\n            tr = _4612;\n        }\n        vec2 param_5 = _2101;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4614 = tb;\n            _4614.w = 0.0;\n            tb = _4614;\n        }\n        float _2130 = max(t.w, max(tr.w, tb.w));\n        vec3 _2151;\n        if (_2130 > 9.9999997473787516355514526367188e-06)\n        {\n            _2151 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2130);\n        }\n        else\n        {\n            _2151 = t.xyz;\n        }\n        t = vec4(_2151, _2130);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2174 = fa_fx_recolor(param_6);\n        vec4 _4625 = t;\n        _4625.x = _2174.x;\n        _4625.y = _2174.y;\n        _4625.z = _2174.z;\n        t = _4625;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2186;\n    if (fa_fx_v > 0.5)\n    {\n        _2186 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2186 = tex_color(param);\n    }\n    return _2186;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3010 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3017 = textureLod(fx_gi_tex_light_smp, _3010, 0.0);\n    float _3020 = _3010.x;\n    bool _3021 = _3020 >= 0.0;\n    bool _3027;\n    if (_3021)\n    {\n        _3027 = _3010.y >= 0.0;\n    }\n    else\n    {\n        _3027 = _3021;\n    }\n    bool _3033;\n    if (_3027)\n    {\n        _3033 = _3020 <= 1.0;\n    }\n    else\n    {\n        _3033 = _3027;\n    }\n    bool _3039;\n    if (_3033)\n    {\n        _3039 = _3010.y <= 1.0;\n    }\n    else\n    {\n        _3039 = _3033;\n    }\n    bool _3046;\n    if (_3039)\n    {\n        _3046 = _3017.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3046 = _3039;\n    }\n    vec3 _3047;\n    if (_3046)\n    {\n        _3047 = (_3017.xyz / vec3(_3017.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3047 = vec3(0.0);\n    }\n    return _3047;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _2984 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2984.xy, 0.0);\n    return cookie_value(param_3) * _2984.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3069 = quad_fs_params[0].y > 0.5;\n    if (_3069)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3105 = fa_tex_fix(param, param_1);\n        vec3 _3108 = (_3105 * 2.0) - vec3(1.0);\n        float _3115 = cos(params.y);\n        float _3117 = sin(params.y);\n        n = normalize(vec3((vec2(_3115, _3117) * _3108.x) + ((vec2(-_3117, _3115) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3108.y), max(_3108.z, 0.0500000007450580596923828125)));\n    }\n    bool _3150 = !_3069;\n    bool _3156;\n    if (_3150)\n    {\n        _3156 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3156 = _3150;\n    }\n    vec3 _3159;\n    if (_3156)\n    {\n        _3159 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3159 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3159;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3184;\n    if (_3156)\n    {\n        _3184 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3184 = _3156;\n    }\n    if (_3184)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3310;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3221;\n        if (!_3156)\n        {\n            _3221 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3221 = _3156;\n        }\n        if (_3221)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3247 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3247) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3266 = vec3(_3247, quad_fs_params[i * 1 + 5].z);\n            l = _3266 / vec3(max(length(_3266), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3247;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3247;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3069)\n        {\n            _3310 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3310 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3310));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3569 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3573 = uv * _3569;\n    float _3579 = _3569.x;\n    float _3581 = _3569.y;\n    float _3583 = clamp(shape_rs.x, 0.0, min(_3579, _3581));\n    vec2 _3594 = (abs(_3573) - _3569) + vec2(_3583);\n    float d = (length(max(_3594, vec2(0.0))) + min(max(_3594.x, _3594.y), 0.0)) - _3583;\n    float ax = params.y;\n    bool _3615 = params.y > 15.0;\n    if (_3615)\n    {\n        ax -= 20.0;\n    }\n    float _3626;\n    if (ax <= (-1.5))\n    {\n        _3626 = (-2.0) - ax;\n    }\n    else\n    {\n        _3626 = 0.0;\n    }\n    if (_3626 > 0.0)\n    {\n        float _3640 = _3626 * 0.5;\n        d = abs(d + _3640) - _3640;\n    }\n    float _3648 = fwidth(d);\n    float _3649 = max(_3648, 9.9999997473787516355514526367188e-05);\n    float _3659 = clamp(0.5 - (d / max(shape_rs.y, _3649)), 0.0, 1.0);\n    float _3664;\n    if (shape_rs.y > _3649)\n    {\n        _3664 = (_3659 * _3659) * (3.0 - (2.0 * _3659));\n    }\n    else\n    {\n        _3664 = _3659;\n    }\n    vec4 c = color;\n    bool _3684 = (_3626 <= 0.0) && (ax > (-0.5));\n    if (_3684)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3698 = cos(ax);\n            float _3700 = sin(ax);\n            g = ((dot(_3573, vec2(_3698, _3700)) / max((abs(_3698) * _3579) + (abs(_3700) * _3581), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3615)\n        {\n            vec4 _3743 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3743;\n            vec3 param = _3743.xyz;\n            float param_1 = xform.y;\n            vec3 _3750 = fa_tex_fix(param, param_1);\n            vec4 _4690 = c;\n            _4690.x = _3750.x;\n            _4690.y = _3750.y;\n            _4690.z = _3750.z;\n            c = _4690;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3762 = scene_rgb(param_2);\n            vec4 _3787 = mix(vec4(color.xyz * color.w, color.w), vec4(_3762 * color2.w, color2.w), vec4(g));\n            float _3789 = _3787.w;\n            vec3 _3791;\n            if (_3789 > 9.9999997473787516355514526367188e-06)\n            {\n                _3791 = _3787.xyz / vec3(_3789);\n            }\n            else\n            {\n                _3791 = color.xyz;\n            }\n            c = vec4(_3791, _3789);\n        }\n    }\n    vec4 _4699 = c;\n    _4699.w = _4699.w * _3664;\n    c = _4699;\n    if (_3684 || (shape_rs.y > 0.0))\n    {\n        float _3836 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3845 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3845 + vec3(_3836 * 0.0039215688593685626983642578125);\n            vec3 _3851 = fa_srgb_to_linear(param_4);\n            vec4 _4702 = c;\n            _4702.x = _3851.x;\n            _4702.y = _3851.y;\n            _4702.z = _3851.z;\n            c = _4702;\n        }\n        else\n        {\n            vec4 _3861 = c;\n            vec3 _3864 = _3861.xyz + vec3(_3836 * 0.0039215688593685626983642578125);\n            vec4 _4709 = _3861;\n            _4709.x = _3864.x;\n            _4709.y = _3864.y;\n            _4709.z = _3864.z;\n            c = _4709;\n        }\n        vec4 _4714 = c;\n        _4714.w = clamp(_4714.w + ((_3836 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4714.w)), 0.0, 1.0);\n        c = _4714;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3347 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3351 = textureGrad(tex_smp, fa_fx_p - _3347, fa_fx_ddx, fa_fx_ddy);\n    float _3352 = _3351.w;\n    vec4 _3364 = textureGrad(tex_smp, fa_fx_p + _3347, fa_fx_ddx, fa_fx_ddy);\n    float _3365 = _3364.w;\n    vec2 _3373 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3377 = textureGrad(tex_smp, fa_fx_p - _3373, fa_fx_ddx, fa_fx_ddy);\n    float _3378 = _3377.w;\n    vec4 _3390 = textureGrad(tex_smp, fa_fx_p + _3373, fa_fx_ddx, fa_fx_ddy);\n    float _3391 = _3390.w;\n    float _3406 = _3352 - _3365;\n    float _3409 = _3391 - _3378;\n    float _3419 = cos(params.y);\n    float _3421 = sin(params.y);\n    vec2 _3447 = ((vec2(_3419, _3421) * _3406) + ((vec2(-_3421, _3419) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3409)) / vec2(max(length(vec2(_3406, _3409)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3493 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3496 = length(_3493);\n            att = pow(clamp(1.0 - (_3496 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3493 / vec2(max(_3496, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3493;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3493;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3447, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3352, _3365), min(_3378, _3391))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _764 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _768 = _764.y;\n    return vec2(_764.x, mix(_768, 1.0 - _768, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _817);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _871 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _876;\n    if (fa_fx_glyph)\n    {\n        _876 = _871.x;\n    }\n    else\n    {\n        _876 = _871.w;\n    }\n    bool _889 = p.x >= lo.x;\n    bool _897;\n    if (_889)\n    {\n        _897 = p.y >= lo.y;\n    }\n    else\n    {\n        _897 = _889;\n    }\n    bool _905;\n    if (_897)\n    {\n        _905 = p.x <= hi.x;\n    }\n    else\n    {\n        _905 = _897;\n    }\n    bool _913;\n    if (_905)\n    {\n        _913 = p.y <= hi.y;\n    }\n    else\n    {\n        _913 = _905;\n    }\n    return _913 ? _876 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1138 = floor(p);\n    vec2 _1141 = fract(p);\n    vec2 _1150 = (_1141 * _1141) * (vec2(3.0) - (_1141 * 2.0));\n    vec2 param = _1138;\n    vec2 param_1 = _1138 + vec2(1.0, 0.0);\n    float _1161 = _1150.x;\n    vec2 param_2 = _1138 + vec2(0.0, 1.0);\n    vec2 param_3 = _1138 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1161), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1161), _1150.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _922 = float((i % 3) - 1);\n    vec2 d = vec2(_922, float((i / 3) - 1));\n    bool _930 = _922 != 0.0;\n    bool _936;\n    if (_930)\n    {\n        _936 = d.y != 0.0;\n    }\n    else\n    {\n        _936 = _930;\n    }\n    if (_936 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _966;\n    float _1018;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _966 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _966 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _966;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _966) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1016 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1018 = min(m, _1016);\n            }\n            else\n            {\n                _1018 = max(m, _1016);\n            }\n            m = _1018;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1039 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1055 = (radius * float(k)) / _1039;\n        float _1062 = 1.0 - (float(k - 1) / _1039);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1055) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1062 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1039 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2210 = fa_fx_p - fa_fx_lo;\n    vec2 _2215 = _2210 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2219 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2220 = fa_fx_lo - _2219;\n    vec2 _2225 = fa_fx_hi + _2219;\n    bool _2231 = fa_fx_p.x >= _2220.x;\n    bool _2239;\n    if (_2231)\n    {\n        _2239 = fa_fx_p.y >= _2220.y;\n    }\n    else\n    {\n        _2239 = _2231;\n    }\n    bool _2247;\n    if (_2239)\n    {\n        _2247 = fa_fx_p.x <= _2225.x;\n    }\n    else\n    {\n        _2247 = _2239;\n    }\n    bool _2255;\n    if (_2247)\n    {\n        _2255 = fa_fx_p.y <= _2225.y;\n    }\n    else\n    {\n        _2255 = _2247;\n    }\n    bool inside = _2255;\n    bool _2257 = !_2255;\n    bool _2263;\n    if (_2257)\n    {\n        _2263 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2263 = _2257;\n    }\n    if (_2263)\n    {\n        vec2 _2270 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2270;\n        bool _2275 = fa_fx_in(param);\n        bool _2284;\n        if (!_2275)\n        {\n            vec2 param_1 = fa_fx_p + _2270;\n            _2284 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2284 = _2275;\n        }\n        inside = _2284;\n    }\n    float _2287;\n    if (inside)\n    {\n        _2287 = c.w;\n    }\n    else\n    {\n        _2287 = 0.0;\n    }\n    float alpha = _2287;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2220;\n    vec2 param_4 = _2225;\n    float _2304 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2210) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2347 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2354 = smoothstep(_2347, _2347 + 0.0199999995529651641845703125, n);\n        float _2358 = _2347 + fa_fx_dis_b.x;\n        alpha *= _2354;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2378 = scene_rgb(param_6);\n        rgb = mix(rgb, _2378, vec3(((1.0 - smoothstep(_2358, _2358 + 0.0199999995529651641845703125, n)) * _2354) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2417 = ((dot(_2215 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2428 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2434 = smoothstep(_2428, _2428 + 0.0199999995529651641845703125, _2417);\n        float _2438 = _2428 + fa_fx_burn_c.x;\n        alpha *= _2434;\n        vec3 _2478 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2482 = scene_rgb(param_7);\n        vec3 _2485 = mix(_2478, _2482, vec3((((1.0 - smoothstep(_2438, _2438 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2417)) * _2434) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2485;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2490 = scene_rgb(param_8);\n        rgb = mix(_2485, _2490, vec3(((1.0 - smoothstep(_2438, _2438 + 0.0199999995529651641845703125, _2417)) * _2434) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2511 = cos(fa_fx_grad_b.w);\n            float _2514 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2215 - vec2(0.5), vec2(_2511, _2514)) / ((abs(_2511) + abs(_2514)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2542 = scene_rgb(param_9);\n            rgb = mix(rgb, _2542, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2577 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2593 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2593 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2577))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2577), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2220;\n            vec2 param_14 = _2225;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2652 = scene_rgb(param_19);\n            rgb = mix(rgb, _2652, vec3((_2304 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2671 = scene_rgb(param_20);\n            rgb = mix(rgb, _2671, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2704 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2709 = 0.5 * _2704;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2727 = scene_rgb(param_21);\n            rgb = mix(rgb, _2727, vec3((1.0 - smoothstep(0.0, _2709, abs(((dot(_2215 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2704, 1.0 + _2709, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2743 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2761 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2765 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2765;\n            vec2 param_23 = _2220;\n            vec2 param_24 = _2225;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2761; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2765 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2220;\n                vec2 param_29 = _2225;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2817 = ((s / (2.0 + float(_2761))) * fa_fx_shad_a.w) * _2743;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2821 = scene_rgb(param_30);\n            acc = vec4(_2821 * _2817, _2817);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2220;\n            vec2 param_33 = _2225;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2857 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2743;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2861 = scene_rgb(param_37);\n            acc = vec4(_2861 * _2857, _2857) + (acc * (1.0 - _2857));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2220;\n            vec2 param_40 = _2225;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2906 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2304)) * fa_fx_outl_a.w) * _2743;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2910 = scene_rgb(param_45);\n            acc = vec4(_2910 * _2906, _2906) + (acc * (1.0 - _2906));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2935 = acc;\n    vec4 _2939 = vec4(rgb * alpha, alpha) + (_2935 * (1.0 - alpha));\n    acc = _2939;\n    vec3 _2943;\n    if (_2939.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2943 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2943 = rgb;\n    }\n    return vec4(_2943, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3890 = fa_fx_v > 0.5;\n    if (_3890)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3902 = params.x > 31.5;\n    if (_3902)\n    {\n        mode -= 32.0;\n    }\n    float _3910 = mode;\n    bool _3912 = _3910 > 15.5;\n    if (_3912)\n    {\n        mode -= 16.0;\n    }\n    float _3920 = mode;\n    bool _3922 = _3920 > 7.5;\n    if (_3922)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3912)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3912)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3980 = fa_fx_color();\n                vec4 _3982 = _3980 * color;\n                vec4 param_4 = _3982;\n                float param_5 = mode;\n                float _3989 = _3982.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3989);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _3989;\n                    float param_7 = mode;\n                    vec4 _4005 = frag_color;\n                    vec3 _4007 = _4005.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4007.x;\n                    frag_color.y = _4007.y;\n                    frag_color.z = _4007.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3890)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4029 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4033 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4033 * _4029.xyz, color.w * _4029.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4065 = length(uv);\n                    float _4068 = fwidth(_4065);\n                    float _4069 = max(_4068, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4065) / _4069) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4065) / _4069) + 0.5, 0.0, 1.0) * clamp(((_4065 - params.y) / _4069) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4109 = clamp(1.0 - _4065, 0.0, 1.0);\n                            cov = (_4109 * _4109) * (3.0 - (2.0 * _4109));\n                        }\n                    }\n                    vec3 _4118;\n                    if (_3912)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4118 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4118 = color.xyz;\n                    }\n                    frag_color = vec4(_4118, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4182 = fa_tex_fix(param_11, param_12);\n            e *= _4182;\n        }\n        vec4 _4186 = frag_color;\n        vec3 _4188 = _4186.xyz + e;\n        frag_color.x = _4188.x;\n        frag_color.y = _4188.y;\n        frag_color.z = _4188.z;\n    }\n    float param_13 = mode;\n    QuadInput _4198 = fa_quad_input(param_13);\n    vec4 _4528 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4198.color, _4198.world_pos, _4198.screen_uv, _4198.time, _4198.mode, _4198.custom, _4198.life);\n    QuadSurface param_15 = QuadSurface(_4528);\n    fragment(param_14, param_15);\n    _4528 = param_15.color;\n    frag_color = param_15.color;\n    if (_3890)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3902)\n    {\n        vec4 _4223 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4228 = scene_rgb(param_17);\n        vec3 _4232 = mix(_4223.xyz, _4228, vec3(color2.w));\n        frag_color.x = _4232.x;\n        frag_color.y = _4232.y;\n        frag_color.z = _4232.z;\n    }\n    if (_3922)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4255 = quad_fs_params[53].w > 0.0;\n    bool _4263;\n    if (!_4255)\n    {\n        _4263 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4263 = _4255;\n    }\n    if (_4263)\n    {\n        vec3 _4277 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4283 = dot(_4277, quad_fs_params[55].xyz);\n        bool _4287 = quad_fs_params[55].w > 0.5;\n        float _4288;\n        if (_4287)\n        {\n            _4288 = _4283;\n        }\n        else\n        {\n            _4288 = length(_4277);\n        }\n        float _4300 = _4288 - quad_fs_params[54].x;\n        if (_4300 > 0.0)\n        {\n            float _4309 = quad_fs_params[53].w * _4300;\n            float tau = _4309 * _4309;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4325;\n                if (_4287)\n                {\n                    _4325 = world_xy.y - (quad_fs_params[55].y * _4283);\n                }\n                else\n                {\n                    _4325 = quad_fs_params[56].y;\n                }\n                float _4346 = mix(_4325, world_xy.y, clamp(quad_fs_params[54].x / _4288, 0.0, 1.0));\n                float _4350 = world_xy.y - _4346;\n                float _4355 = _4346 - quad_fs_params[54].z;\n                float _4360 = world_xy.y - quad_fs_params[54].z;\n                bool _4363 = _4355 <= 0.0;\n                bool _4364 = !_4363;\n                bool _4370;\n                if (_4364)\n                {\n                    _4370 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4370 = _4363;\n                }\n                float _4371;\n                if (_4370)\n                {\n                    _4371 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4371 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4355, 80.0));\n                }\n                bool _4398;\n                if (_4364)\n                {\n                    _4398 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4398 = _4363;\n                }\n                float _4399;\n                if (_4398)\n                {\n                    _4399 = quad_fs_params[54].y * _4355;\n                }\n                else\n                {\n                    _4399 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4355, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4424 = _4360 <= 0.0;\n                bool _4431;\n                if (!_4424)\n                {\n                    _4431 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4431 = _4424;\n                }\n                float _4432;\n                if (_4431)\n                {\n                    _4432 = quad_fs_params[54].y * _4360;\n                }\n                else\n                {\n                    _4432 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4360, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4459;\n                if (abs(_4350) < 0.001000000047497451305389404296875)\n                {\n                    _4459 = _4371;\n                }\n                else\n                {\n                    _4459 = (_4432 - _4399) / _4350;\n                }\n                tau += (_4300 * max(_4459, 0.0));\n            }\n            vec4 _4482 = frag_color;\n            vec3 _4490 = mix(_4482.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4490.x;\n            frag_color.y = _4490.y;\n            frag_color.z = _4490.z;\n        }\n    }\n}\n\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_753",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 103,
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
            "sampler_type": "filtering"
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
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in int fa_inst_index_v;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 10) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = points.data[fa_inst_index_v].tint.x;\n    s.color.y = points.data[fa_inst_index_v].tint.y;\n    s.color.z = points.data[fa_inst_index_v].tint.z;\n}\n\nvoid main()\n{\n    vec4 _246 = texture(tex_smp, uv);\n    vec3 param = _246.xyz;\n    float param_1 = xform.y;\n    vec3 _257 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_257, _246.w) * color;\n    float param_2 = 0.0;\n    vec4 _318 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_318);\n    fragment(param_3, param_4);\n    _318 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 103,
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
