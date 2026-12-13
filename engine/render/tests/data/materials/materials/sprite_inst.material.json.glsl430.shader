{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "c3bc46b53327944aca6d6f09486c3359dafcd9a822b64afdd90f1996a2c43c68",
  "slang": "glsl430",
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
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nuniform vec4 vs_params[6];\nlayout(location = 7) in vec4 fa_inst_d0;\nlayout(location = 8) in vec4 fa_inst_d1;\nlayout(location = 9) flat out vec4 fa_inst_v0;\nlayout(location = 10) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 11) flat out float fa_fx_v;\nfloat shift;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += shift;\n}\n\nvoid main()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n    vec3 _211 = position;\n    vec2 _212 = texcoord0;\n    vec4 _213 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param_3 = color0.xyz;\n        vec3 _119 = fa_srgb_to_linear(param_3);\n        vec4 _225 = _213;\n        _225.x = _119.x;\n        _225.y = _119.y;\n        _225.z = _119.z;\n        _213 = _225;\n    }\n    QuadVertex param_4 = QuadVertex(_211, _212, _213);\n    vertex(param_4);\n    _211 = param_4.world_pos;\n    _212 = param_4.uv;\n    _213 = param_4.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_4.world_pos, 1.0);\n    uv = param_4.uv;\n    color = param_4.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_4.world_pos.xy;\n    world_z = param_4.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _186 = mod(params0.x, 8.0);\n    bool _189 = _186 < 0.5;\n    bool _200;\n    if (!_189)\n    {\n        _200 = (_186 > 3.5) && (_186 < 6.5);\n    }\n    else\n    {\n        _200 = _189;\n    }\n    float _201;\n    if (_200)\n    {\n        _201 = shape_half0.y;\n    }\n    else\n    {\n        _201 = 0.0;\n    }\n    fa_fx_v = _201;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 11) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nfloat shift;\nvec4 tint;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1138 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1148 = _1138 + vec3(dot(_1138, _1138.yzx + vec3(33.3300018310546875)));\n    return fract((_1148.x + _1148.y) * _1148.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1233 = int(fa_fx_v + 0.5);\n    int t = _1233;\n    int param = _1233;\n    vec4 _1237 = fa_fx_texel(param);\n    vec4 h0 = _1237;\n    fa_fx_glyph = _1237.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1264 = t;\n        int _1265 = _1264 + int(h0.x - 0.5);\n        t = _1265;\n        int param_2 = _1265;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1273 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1278 = fa_fx_texel(param_4);\n    t += 3;\n    int _1285 = int(h0.x + 0.5);\n    fa_fx_mask = _1285;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1278.xy;\n    vec2 cell = gcell;\n    vec2 _1299;\n    if (fa_fx_glyph)\n    {\n        _1299 = gframe.xy;\n    }\n    else\n    {\n        _1299 = _1273.xy;\n    }\n    vec2 lo = _1299;\n    vec2 _1310;\n    if (fa_fx_glyph)\n    {\n        _1310 = gframe.zw;\n    }\n    else\n    {\n        _1310 = _1273.zw;\n    }\n    vec2 hi = _1310;\n    if (h0.y > 0.5)\n    {\n        vec2 _1326 = _1273.xy;\n        vec2 _1329 = _1273.zw;\n        vec2 _1333 = floor(((uv - _1326) / _1329) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1333;\n        vec2 _1340 = _1326 + (_1333 * _1329);\n        lo = _1340;\n        hi = _1340 + _1278.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1285 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1285 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1285 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1285 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1285 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1285 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1285 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1285 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1487 = (_1285 & 256) != 0;\n    if (_1487)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1285 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1511 = (_1285 & 1024) != 0;\n    if (_1511)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1523 = (_1285 & 2048) != 0;\n    if (_1523)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1535 = (_1285 & 4096) != 0;\n    if (_1535)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1285 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1285 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1285 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1285 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1614 = (_1285 & 131072) != 0;\n    if (_1614)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1285 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1643 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1523)\n        {\n            float _1657 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1662 = (lo + hi) * 0.5;\n            p = _1662 + ((p - _1662) * vec2(1.0 / _1657, _1657));\n        }\n        if (_1614)\n        {\n            float _1682;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1682 = 1.0 - _1643.y;\n            }\n            else\n            {\n                _1682 = _1643.y;\n            }\n            float _1692 = clamp(_1682, 0.0, 1.0);\n            vec2 _4592 = p;\n            _4592.x = _4592.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1692) * _1692) * fa_fx_upp.x);\n            p = _4592;\n        }\n        if (_1511)\n        {\n            vec2 _1726 = (p - lo) / fa_fx_upp;\n            float _1731 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1735 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1726.y * _1731) + _1735), fa_fx_wave.y * sin((_1726.x * _1731) + _1735)) * fa_fx_upp);\n        }\n        if (_1487)\n        {\n            float _1780 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1780, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1780 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4601 = p;\n                _4601.x = _4601.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4601;\n            }\n        }\n        if (_1535)\n        {\n            vec2 _1829 = (p - lo) / fa_fx_upp;\n            vec2 _1835 = (hi - lo) / fa_fx_upp;\n            vec2 _1854 = lo + ((floor((floor(_1829 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1857 = _1829.x;\n            bool _1858 = _1857 >= 0.0;\n            bool _1864;\n            if (_1858)\n            {\n                _1864 = _1829.y >= 0.0;\n            }\n            else\n            {\n                _1864 = _1858;\n            }\n            bool _1872;\n            if (_1864)\n            {\n                _1872 = _1857 <= _1835.x;\n            }\n            else\n            {\n                _1872 = _1864;\n            }\n            bool _1880;\n            if (_1872)\n            {\n                _1880 = _1829.y <= _1835.y;\n            }\n            else\n            {\n                _1880 = _1872;\n            }\n            vec2 _1882;\n            if (_1880)\n            {\n                vec2 _1888 = fa_fx_upp * 0.5;\n                _1882 = clamp(_1854, lo + _1888, hi - _1888);\n            }\n            else\n            {\n                _1882 = _1854;\n            }\n            p = _1882;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _699 = fa_linear_to_srgb(param);\n        c = _699;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _707 = fa_srgb_to_linear(param_1);\n            c = _707;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1904 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1904.x);\n    }\n    vec3 param = _1904.xyz;\n    float param_1 = xform.y;\n    vec3 _1918 = fa_tex_fix(param, param_1);\n    return vec4(_1918, _1904.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1930 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1936 = _1930.x;\n    bool _1938 = p.x >= (fa_fx_lo.x - _1936);\n    bool _1949;\n    if (_1938)\n    {\n        _1949 = p.y >= (fa_fx_lo.y - _1930.y);\n    }\n    else\n    {\n        _1949 = _1938;\n    }\n    bool _1960;\n    if (_1949)\n    {\n        _1960 = p.x <= (fa_fx_hi.x + _1936);\n    }\n    else\n    {\n        _1960 = _1949;\n    }\n    bool _1971;\n    if (_1960)\n    {\n        _1971 = p.y <= (fa_fx_hi.y + _1930.y);\n    }\n    else\n    {\n        _1971 = _1960;\n    }\n    return _1971;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _744 = fa_srgb_to_linear(param);\n        c = _744;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1985;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1991 = fa_linear_to_srgb(param);\n            _1985 = _1991;\n        }\n        else\n        {\n            _1985 = c;\n        }\n        vec3 res = c;\n        int _2004 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2004; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2028 = fa_fx_texel(param_2);\n            vec3 param_3 = _2028.xyz;\n            vec3 _2043 = scene_rgb(param_3);\n            res = mix(res, _2043, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1985, fa_fx_texel(param_1).xyz))) * _2028.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4617 = t;\n        _4617.w = 0.0;\n        t = _4617;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2113 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2117 = fa_fx_p - _2113;\n        vec2 param_2 = _2117;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2123 = fa_fx_p + _2113;\n        vec2 param_3 = _2123;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2117;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4619 = tr;\n            _4619.w = 0.0;\n            tr = _4619;\n        }\n        vec2 param_5 = _2123;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4621 = tb;\n            _4621.w = 0.0;\n            tb = _4621;\n        }\n        float _2152 = max(t.w, max(tr.w, tb.w));\n        vec3 _2173;\n        if (_2152 > 9.9999997473787516355514526367188e-06)\n        {\n            _2173 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2152);\n        }\n        else\n        {\n            _2173 = t.xyz;\n        }\n        t = vec4(_2173, _2152);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2196 = fa_fx_recolor(param_6);\n        vec4 _4632 = t;\n        _4632.x = _2196.x;\n        _4632.y = _2196.y;\n        _4632.z = _2196.z;\n        t = _4632;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _718 = texture(tex_smp, p);\n    vec3 param = _718.xyz;\n    float param_1 = xform.y;\n    vec3 _728 = fa_tex_fix(param, param_1);\n    return vec4(_728, _718.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2208;\n    if (fa_fx_v > 0.5)\n    {\n        _2208 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2208 = tex_color(param);\n    }\n    return _2208;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3031 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _3038 = textureLod(fx_gi_tex_light_smp, _3031, 0.0);\n    float _3041 = _3031.x;\n    bool _3042 = _3041 >= 0.0;\n    bool _3048;\n    if (_3042)\n    {\n        _3048 = _3031.y >= 0.0;\n    }\n    else\n    {\n        _3048 = _3042;\n    }\n    bool _3054;\n    if (_3048)\n    {\n        _3054 = _3041 <= 1.0;\n    }\n    else\n    {\n        _3054 = _3048;\n    }\n    bool _3060;\n    if (_3054)\n    {\n        _3060 = _3031.y <= 1.0;\n    }\n    else\n    {\n        _3060 = _3054;\n    }\n    bool _3067;\n    if (_3060)\n    {\n        _3067 = _3038.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3067 = _3060;\n    }\n    vec3 _3068;\n    if (_3067)\n    {\n        _3068 = (_3038.xyz / vec3(_3038.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _3068 = vec3(0.0);\n    }\n    return _3068;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _209 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_209.x * 255.0) + 0.5) * 256.0) + floor((_209.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _311 = floor(tt);\n    float _321 = _311 - (1024.0 * floor(_311 * 0.0009765625));\n    float _324 = _321 + 1.0;\n    float i1 = _324;\n    if (_324 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _321;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _311);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _361 = length(d);\n    float result = 1.0;\n    if (_361 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _372 = atan(d.y, d.x);\n        float a = _372;\n        float _375;\n        if (_372 < 0.0)\n        {\n            _375 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _375 = a;\n        }\n        a = _375;\n        float _385 = _375 * 162.9746551513671875;\n        float _394 = min((size * 10.0) / _361, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _420 = floor(_385 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _394));\n            float param = v;\n            float param_1 = _420 - (1024.0 * floor(_420 * 0.0009765625));\n            float _434 = shadow_texel(param, param_1) * radius;\n            if (_434 < _361)\n            {\n                sum += _434;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _466 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _361)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _484 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _490 = 1.0 - (0.800000011920928955078125 * abs(_484));\n                float param_2 = v;\n                float param_3 = _385 + (_484 * _466);\n                float param_4 = _361;\n                float param_5 = radius;\n                acc += (_490 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _490;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _233 = length(d);\n    if (_233 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _246 = atan(d.y, d.x);\n    float a = _246;\n    float _249;\n    if (_246 < 0.0)\n    {\n        _249 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _249 = a;\n    }\n    a = _249;\n    float _261 = _249 * 162.9746551513671875;\n    float _266 = min(floor(_261), 1023.0);\n    float _273 = _266 + 1.0;\n    float i1 = _273;\n    if (_273 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _266;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _233) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _233) + 0.5, 0.0, 1.0), _261 - _266);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _571 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _575 = _571.x + 0.5;\n    vec2 c = vec2(_575, 0.5 - _571.y);\n    bool _583 = _575 >= 0.0;\n    bool _589;\n    if (_583)\n    {\n        _589 = c.x <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y >= 0.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    bool _601;\n    if (_595)\n    {\n        _601 = c.y <= 1.0;\n    }\n    else\n    {\n        _601 = _595;\n    }\n    vec2 _603 = c;\n    vec2 _608 = clamp(_603, vec2(0.001953125), vec2(0.998046875));\n    c = _608;\n    return vec3(cell.x + (_608.x * cell.w), cell.y + (_608.y * cell.z), float(_601));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _3005 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3005.xy, 0.0);\n    return cookie_value(param_3) * _3005.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3090 = quad_fs_params[0].y > 0.5;\n    if (_3090)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3126 = fa_tex_fix(param, param_1);\n        vec3 _3129 = (_3126 * 2.0) - vec3(1.0);\n        float _3136 = cos(params.y);\n        float _3138 = sin(params.y);\n        n = normalize(vec3((vec2(_3136, _3138) * _3129.x) + ((vec2(-_3138, _3136) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3129.y), max(_3129.z, 0.0500000007450580596923828125)));\n    }\n    bool _3171 = !_3090;\n    bool _3177;\n    if (_3171)\n    {\n        _3177 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3177 = _3171;\n    }\n    vec3 _3180;\n    if (_3177)\n    {\n        _3180 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3180 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3180;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3205;\n    if (_3177)\n    {\n        _3205 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3205 = _3177;\n    }\n    if (_3205)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3331;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3242;\n        if (!_3177)\n        {\n            _3242 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3242 = _3177;\n        }\n        if (_3242)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3268 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3268) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3287 = vec3(_3268, quad_fs_params[i * 1 + 5].z);\n            l = _3287 / vec3(max(length(_3287), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3268;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3268;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3090)\n        {\n            _3331 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3331 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3331));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3589 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3593 = uv * _3589;\n    float _3599 = _3589.x;\n    float _3601 = _3589.y;\n    float _3603 = clamp(shape_rs.x, 0.0, min(_3599, _3601));\n    vec2 _3614 = (abs(_3593) - _3589) + vec2(_3603);\n    float d = (length(max(_3614, vec2(0.0))) + min(max(_3614.x, _3614.y), 0.0)) - _3603;\n    float ax = params.y;\n    bool _3635 = params.y > 15.0;\n    if (_3635)\n    {\n        ax -= 20.0;\n    }\n    float _3646;\n    if (ax <= (-1.5))\n    {\n        _3646 = (-2.0) - ax;\n    }\n    else\n    {\n        _3646 = 0.0;\n    }\n    if (_3646 > 0.0)\n    {\n        float _3660 = _3646 * 0.5;\n        d = abs(d + _3660) - _3660;\n    }\n    float _3668 = fwidth(d);\n    float _3669 = max(_3668, 9.9999997473787516355514526367188e-05);\n    float _3679 = clamp(0.5 - (d / max(shape_rs.y, _3669)), 0.0, 1.0);\n    float _3684;\n    if (shape_rs.y > _3669)\n    {\n        _3684 = (_3679 * _3679) * (3.0 - (2.0 * _3679));\n    }\n    else\n    {\n        _3684 = _3679;\n    }\n    vec4 c = color;\n    bool _3704 = (_3646 <= 0.0) && (ax > (-0.5));\n    if (_3704)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3718 = cos(ax);\n            float _3720 = sin(ax);\n            g = ((dot(_3593, vec2(_3718, _3720)) / max((abs(_3718) * _3599) + (abs(_3720) * _3601), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3635)\n        {\n            vec4 _3763 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3763;\n            vec3 param = _3763.xyz;\n            float param_1 = xform.y;\n            vec3 _3770 = fa_tex_fix(param, param_1);\n            vec4 _4697 = c;\n            _4697.x = _3770.x;\n            _4697.y = _3770.y;\n            _4697.z = _3770.z;\n            c = _4697;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3782 = scene_rgb(param_2);\n            vec4 _3807 = mix(vec4(color.xyz * color.w, color.w), vec4(_3782 * color2.w, color2.w), vec4(g));\n            float _3809 = _3807.w;\n            vec3 _3811;\n            if (_3809 > 9.9999997473787516355514526367188e-06)\n            {\n                _3811 = _3807.xyz / vec3(_3809);\n            }\n            else\n            {\n                _3811 = color.xyz;\n            }\n            c = vec4(_3811, _3809);\n        }\n    }\n    vec4 _4706 = c;\n    _4706.w = _4706.w * _3684;\n    c = _4706;\n    if (_3704 || (shape_rs.y > 0.0))\n    {\n        float _3852 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3861 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3861 + vec3(_3852 * 0.0039215688593685626983642578125);\n            vec3 _3867 = fa_srgb_to_linear(param_4);\n            vec4 _4709 = c;\n            _4709.x = _3867.x;\n            _4709.y = _3867.y;\n            _4709.z = _3867.z;\n            c = _4709;\n        }\n        else\n        {\n            vec4 _3877 = c;\n            vec3 _3880 = _3877.xyz + vec3(_3852 * 0.0039215688593685626983642578125);\n            vec4 _4716 = _3877;\n            _4716.x = _3880.x;\n            _4716.y = _3880.y;\n            _4716.z = _3880.z;\n            c = _4716;\n        }\n        vec4 _4721 = c;\n        _4721.w = clamp(_4721.w + ((_3852 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4721.w)), 0.0, 1.0);\n        c = _4721;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3368 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3372 = textureGrad(tex_smp, fa_fx_p - _3368, fa_fx_ddx, fa_fx_ddy);\n    float _3373 = _3372.w;\n    vec4 _3385 = textureGrad(tex_smp, fa_fx_p + _3368, fa_fx_ddx, fa_fx_ddy);\n    float _3386 = _3385.w;\n    vec2 _3394 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3398 = textureGrad(tex_smp, fa_fx_p - _3394, fa_fx_ddx, fa_fx_ddy);\n    float _3399 = _3398.w;\n    vec4 _3411 = textureGrad(tex_smp, fa_fx_p + _3394, fa_fx_ddx, fa_fx_ddy);\n    float _3412 = _3411.w;\n    float _3427 = _3373 - _3386;\n    float _3430 = _3412 - _3399;\n    float _3440 = cos(params.y);\n    float _3442 = sin(params.y);\n    vec2 _3468 = ((vec2(_3440, _3442) * _3427) + ((vec2(-_3442, _3440) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3430)) / vec2(max(length(vec2(_3427, _3430)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3514 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3517 = length(_3514);\n            att = pow(clamp(1.0 - (_3517 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3514 / vec2(max(_3517, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3514;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3514;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3468, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3373, _3386), min(_3399, _3412))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _773 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _777 = _773.y;\n    return vec2(_773.x, mix(_777, 1.0 - _777, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _815 = base_mode < 0.5;\n    bool _826;\n    if (!_815)\n    {\n        _826 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _826 = _815;\n    }\n    float _827;\n    if (_826)\n    {\n        _827 = shape_half.x;\n    }\n    else\n    {\n        _827 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _827);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _750 = scene_rgb(param);\n    return _750;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _855 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _855.x;\n    s.color.y = _855.y;\n    s.color.z = _855.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _895 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _900;\n    if (fa_fx_glyph)\n    {\n        _900 = _895.x;\n    }\n    else\n    {\n        _900 = _895.w;\n    }\n    bool _913 = p.x >= lo.x;\n    bool _921;\n    if (_913)\n    {\n        _921 = p.y >= lo.y;\n    }\n    else\n    {\n        _921 = _913;\n    }\n    bool _929;\n    if (_921)\n    {\n        _929 = p.x <= hi.x;\n    }\n    else\n    {\n        _929 = _921;\n    }\n    bool _937;\n    if (_929)\n    {\n        _937 = p.y <= hi.y;\n    }\n    else\n    {\n        _937 = _929;\n    }\n    return _937 ? _900 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1162 = floor(p);\n    vec2 _1165 = fract(p);\n    vec2 _1174 = (_1165 * _1165) * (vec2(3.0) - (_1165 * 2.0));\n    vec2 param = _1162;\n    vec2 param_1 = _1162 + vec2(1.0, 0.0);\n    float _1185 = _1174.x;\n    vec2 param_2 = _1162 + vec2(0.0, 1.0);\n    vec2 param_3 = _1162 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1185), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1185), _1174.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _946 = float((i % 3) - 1);\n    vec2 d = vec2(_946, float((i / 3) - 1));\n    bool _954 = _946 != 0.0;\n    bool _960;\n    if (_954)\n    {\n        _960 = d.y != 0.0;\n    }\n    else\n    {\n        _960 = _954;\n    }\n    if (_960 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _990;\n    float _1042;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _990 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _990 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _990;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _990) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1040 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1042 = min(m, _1040);\n            }\n            else\n            {\n                _1042 = max(m, _1040);\n            }\n            m = _1042;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1063 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1079 = (radius * float(k)) / _1063;\n        float _1086 = 1.0 - (float(k - 1) / _1063);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1079) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1086 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1063 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2232 = fa_fx_p - fa_fx_lo;\n    vec2 _2237 = _2232 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2241 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2242 = fa_fx_lo - _2241;\n    vec2 _2247 = fa_fx_hi + _2241;\n    bool _2253 = fa_fx_p.x >= _2242.x;\n    bool _2261;\n    if (_2253)\n    {\n        _2261 = fa_fx_p.y >= _2242.y;\n    }\n    else\n    {\n        _2261 = _2253;\n    }\n    bool _2269;\n    if (_2261)\n    {\n        _2269 = fa_fx_p.x <= _2247.x;\n    }\n    else\n    {\n        _2269 = _2261;\n    }\n    bool _2277;\n    if (_2269)\n    {\n        _2277 = fa_fx_p.y <= _2247.y;\n    }\n    else\n    {\n        _2277 = _2269;\n    }\n    bool inside = _2277;\n    bool _2279 = !_2277;\n    bool _2285;\n    if (_2279)\n    {\n        _2285 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2285 = _2279;\n    }\n    if (_2285)\n    {\n        vec2 _2292 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2292;\n        bool _2297 = fa_fx_in(param);\n        bool _2306;\n        if (!_2297)\n        {\n            vec2 param_1 = fa_fx_p + _2292;\n            _2306 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2306 = _2297;\n        }\n        inside = _2306;\n    }\n    float _2309;\n    if (inside)\n    {\n        _2309 = c.w;\n    }\n    else\n    {\n        _2309 = 0.0;\n    }\n    float alpha = _2309;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2242;\n    vec2 param_4 = _2247;\n    float _2326 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2232) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2369 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2376 = smoothstep(_2369, _2369 + 0.0199999995529651641845703125, n);\n        float _2380 = _2369 + fa_fx_dis_b.x;\n        alpha *= _2376;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2400 = scene_rgb(param_6);\n        rgb = mix(rgb, _2400, vec3(((1.0 - smoothstep(_2380, _2380 + 0.0199999995529651641845703125, n)) * _2376) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2439 = ((dot(_2237 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2450 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2456 = smoothstep(_2450, _2450 + 0.0199999995529651641845703125, _2439);\n        float _2460 = _2450 + fa_fx_burn_c.x;\n        alpha *= _2456;\n        vec3 _2500 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2504 = scene_rgb(param_7);\n        vec3 _2507 = mix(_2500, _2504, vec3((((1.0 - smoothstep(_2460, _2460 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2439)) * _2456) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2507;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2512 = scene_rgb(param_8);\n        rgb = mix(_2507, _2512, vec3(((1.0 - smoothstep(_2460, _2460 + 0.0199999995529651641845703125, _2439)) * _2456) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2529 = cos(fa_fx_grad_b.w);\n        float _2532 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2237 - vec2(0.5), vec2(_2529, _2532)) / ((abs(_2529) + abs(_2532)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2560 = scene_rgb(param_9);\n        rgb = mix(rgb, _2560, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2595 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n        vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2611 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2611 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2595))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2595), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2242;\n        vec2 param_14 = _2247;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2670 = scene_rgb(param_19);\n        rgb = mix(rgb, _2670, vec3((_2326 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2689 = scene_rgb(param_20);\n        rgb = mix(rgb, _2689, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2722 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2727 = 0.5 * _2722;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2745 = scene_rgb(param_21);\n        rgb = mix(rgb, _2745, vec3((1.0 - smoothstep(0.0, _2727, abs(((dot(_2237 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2722, 1.0 + _2727, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2755;\n    if (fa_fx_pass == 2)\n    {\n        _2755 = 0.0;\n    }\n    else\n    {\n        _2755 = color.w * fade;\n    }\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2782 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2786 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2786;\n        vec2 param_23 = _2242;\n        vec2 param_24 = _2247;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2782; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2786 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2242;\n            vec2 param_29 = _2247;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2838 = ((s / (2.0 + float(_2782))) * fa_fx_shad_a.w) * _2755;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2842 = scene_rgb(param_30);\n        acc = vec4(_2842 * _2838, _2838);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2242;\n        vec2 param_33 = _2247;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2878 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2755;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2882 = scene_rgb(param_37);\n        acc = vec4(_2882 * _2878, _2878) + (acc * (1.0 - _2878));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2242;\n        vec2 param_40 = _2247;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2927 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2326)) * fa_fx_outl_a.w) * _2755;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2931 = scene_rgb(param_45);\n        acc = vec4(_2931 * _2927, _2927) + (acc * (1.0 - _2927));\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2956 = acc;\n    vec4 _2960 = vec4(rgb * alpha, alpha) + (_2956 * (1.0 - alpha));\n    acc = _2960;\n    vec3 _2964;\n    if (_2960.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2964 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2964 = rgb;\n    }\n    return vec4(_2964, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3906 = fa_fx_v > 0.5;\n    if (_3906)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3918 = params.x > 31.5;\n    if (_3918)\n    {\n        mode -= 32.0;\n    }\n    float _3926 = mode;\n    bool _3928 = _3926 > 15.5;\n    if (_3928)\n    {\n        mode -= 16.0;\n    }\n    float _3936 = mode;\n    bool _3938 = _3936 > 7.5;\n    if (_3938)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3928)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3928)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3996 = fa_fx_color();\n                vec4 _3998 = _3996 * color;\n                vec4 param_4 = _3998;\n                float param_5 = mode;\n                float _4005 = _3998.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4005);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _4005;\n                    float param_7 = mode;\n                    vec4 _4021 = frag_color;\n                    vec3 _4023 = _4021.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4023.x;\n                    frag_color.y = _4023.y;\n                    frag_color.z = _4023.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3906)\n                    {\n                        vec4 _4040 = fa_fx_picture();\n                        vec3 param_8 = color.xyz;\n                        vec3 _4044 = fa_fx_recolor(param_8);\n                        frag_color = vec4(_4044 * _4040.xyz, color.w * _4040.w);\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4076 = length(uv);\n                    float _4079 = fwidth(_4076);\n                    float _4080 = max(_4079, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4076) / _4080) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4076) / _4080) + 0.5, 0.0, 1.0) * clamp(((_4076 - params.y) / _4080) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4120 = clamp(1.0 - _4076, 0.0, 1.0);\n                            cov = (_4120 * _4120) * (3.0 - (2.0 * _4120));\n                        }\n                    }\n                    vec3 _4129;\n                    if (_3928)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4129 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4129 = color.xyz;\n                    }\n                    frag_color = vec4(_4129, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw, fa_fx_ddx * quad_fs_params[60].xy, fa_fx_ddy * quad_fs_params[60].xy).xyz;\n            float param_12 = quad_fs_params[59].w - 2.0;\n            vec3 _4194 = fa_tex_fix(param_11, param_12);\n            e *= _4194;\n        }\n        vec4 _4198 = frag_color;\n        vec3 _4200 = _4198.xyz + e;\n        frag_color.x = _4200.x;\n        frag_color.y = _4200.y;\n        frag_color.z = _4200.z;\n    }\n    float param_13 = mode;\n    QuadInput _4210 = fa_quad_input(param_13);\n    vec2 _4211 = fa_fx_p;\n    vec4 _4535 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(_4211, _4210.color, _4210.world_pos, _4210.screen_uv, _4210.time, _4210.mode, _4210.custom, _4210.life);\n    QuadSurface param_15 = QuadSurface(_4535);\n    fragment(param_14, param_15);\n    _4535 = param_15.color;\n    frag_color = param_15.color;\n    if (_3906)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3918)\n    {\n        vec4 _4235 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4240 = scene_rgb(param_17);\n        vec3 _4244 = mix(_4235.xyz, _4240, vec3(color2.w));\n        frag_color.x = _4244.x;\n        frag_color.y = _4244.y;\n        frag_color.z = _4244.z;\n    }\n    if (_3938)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4267 = quad_fs_params[53].w > 0.0;\n    bool _4275;\n    if (!_4267)\n    {\n        _4275 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4275 = _4267;\n    }\n    if (_4275)\n    {\n        vec3 _4289 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4295 = dot(_4289, quad_fs_params[55].xyz);\n        bool _4299 = quad_fs_params[55].w > 0.5;\n        float _4300;\n        if (_4299)\n        {\n            _4300 = _4295;\n        }\n        else\n        {\n            _4300 = length(_4289);\n        }\n        float _4312 = _4300 - quad_fs_params[54].x;\n        if (_4312 > 0.0)\n        {\n            float _4321 = quad_fs_params[53].w * _4312;\n            float tau = _4321 * _4321;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4337;\n                if (_4299)\n                {\n                    _4337 = world_xy.y - (quad_fs_params[55].y * _4295);\n                }\n                else\n                {\n                    _4337 = quad_fs_params[56].y;\n                }\n                float _4358 = mix(_4337, world_xy.y, clamp(quad_fs_params[54].x / _4300, 0.0, 1.0));\n                float _4362 = world_xy.y - _4358;\n                float _4367 = _4358 - quad_fs_params[54].z;\n                float _4372 = world_xy.y - quad_fs_params[54].z;\n                bool _4375 = _4367 <= 0.0;\n                bool _4376 = !_4375;\n                bool _4382;\n                if (_4376)\n                {\n                    _4382 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4382 = _4375;\n                }\n                float _4383;\n                if (_4382)\n                {\n                    _4383 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4383 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4367, 80.0));\n                }\n                bool _4410;\n                if (_4376)\n                {\n                    _4410 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4410 = _4375;\n                }\n                float _4411;\n                if (_4410)\n                {\n                    _4411 = quad_fs_params[54].y * _4367;\n                }\n                else\n                {\n                    _4411 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4367, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4436 = _4372 <= 0.0;\n                bool _4443;\n                if (!_4436)\n                {\n                    _4443 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4443 = _4436;\n                }\n                float _4444;\n                if (_4443)\n                {\n                    _4444 = quad_fs_params[54].y * _4372;\n                }\n                else\n                {\n                    _4444 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4372, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4471;\n                if (abs(_4362) < 0.001000000047497451305389404296875)\n                {\n                    _4471 = _4383;\n                }\n                else\n                {\n                    _4471 = (_4444 - _4411) / _4362;\n                }\n                tau += (_4312 * max(_4471, 0.0));\n            }\n            vec4 _4494 = frag_color;\n            vec3 _4502 = mix(_4494.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4502.x;\n            frag_color.y = _4502.y;\n            frag_color.z = _4502.z;\n        }\n    }\n}\n\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 6,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_767",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 101,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_852",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 11) flat in float fa_fx_v;\nfloat shift;\nvec4 tint;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _171 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _176 = _171.y;\n    return vec2(_171.x, mix(_176, 1.0 - _176, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _219 = base_mode < 0.5;\n    bool _230;\n    if (!_219)\n    {\n        _230 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _230 = _219;\n    }\n    float _231;\n    if (_230)\n    {\n        _231 = shape_half.x;\n    }\n    else\n    {\n        _231 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _231);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _259 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _259.x;\n    s.color.y = _259.y;\n    s.color.z = _259.z;\n}\n\nvoid main()\n{\n    vec4 _286 = texture(tex_smp, uv);\n    vec3 param = _286.xyz;\n    float param_1 = xform.y;\n    vec3 _295 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_295, _286.w) * color;\n    float param_2 = 0.0;\n    vec4 _351 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_351);\n    fragment(param_3, param_4);\n    _351 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d0"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_d1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_107",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 6,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_164",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 101,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_256",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material"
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
