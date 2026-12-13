{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "glsl430",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nint fa_fx_mask;\nfloat fa_fx_grain;\nfloat fa_fx_time;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1079 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1089 = _1079 + vec3(dot(_1079, _1079.yzx + vec3(33.3300018310546875)));\n    return fract((_1089.x + _1089.y) * _1089.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1174 = int(fa_fx_v + 0.5);\n    int t = _1174;\n    int param = _1174;\n    vec4 _1178 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1183 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1188 = fa_fx_texel(param_2);\n    t += 3;\n    int _1195 = int(_1178.x + 0.5);\n    fa_fx_mask = _1195;\n    fa_fx_grain = _1178.z;\n    fa_fx_time = _1178.w;\n    fa_fx_upp = _1188.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1214 = _1183.xy;\n    vec2 lo = _1214;\n    vec2 _1217 = _1183.zw;\n    vec2 hi = _1217;\n    if (_1178.y > 0.5)\n    {\n        vec2 _1232 = floor(((uv - _1214) / _1217) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1232;\n        vec2 _1239 = _1214 + (_1232 * _1217);\n        lo = _1239;\n        hi = _1239 + _1188.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1195 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1195 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1195 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1195 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1195 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1195 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1195 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1195 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1387 = (_1195 & 256) != 0;\n    if (_1387)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1195 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1411 = (_1195 & 1024) != 0;\n    if (_1411)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1423 = (_1195 & 2048) != 0;\n    if (_1423)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1435 = (_1195 & 4096) != 0;\n    if (_1435)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1195 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1195 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1195 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1195 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1514 = (_1195 & 131072) != 0;\n    if (_1514)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1195 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1543 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1423)\n        {\n            float _1561 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            vec2 _1566 = (lo + hi) * 0.5;\n            p = _1566 + ((p - _1566) * vec2(1.0 / _1561, _1561));\n        }\n        if (_1514)\n        {\n            float _1586;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1586 = 1.0 - _1543.y;\n            }\n            else\n            {\n                _1586 = _1543.y;\n            }\n            float _1596 = clamp(_1586, 0.0, 1.0);\n            vec2 _4434 = p;\n            _4434.x = _4434.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1596) * _1596) * fa_fx_upp.x);\n            p = _4434;\n        }\n        if (_1411)\n        {\n            vec2 _1637 = (p - lo) / fa_fx_upp;\n            float _1642 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1648 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (vec2(fa_fx_wave.x * sin((_1637.y * _1642) + _1648), fa_fx_wave.y * sin((_1637.x * _1642) + _1648)) * fa_fx_upp);\n        }\n        if (_1387)\n        {\n            float _1693 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1700 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            vec2 param_31 = vec2(_1693, _1700);\n            vec2 param_32 = vec2(_1693 + 37.0, _1700 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                vec2 _4443 = p;\n                _4443.x = _4443.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4443;\n            }\n        }\n        if (_1435)\n        {\n            vec2 _1746 = (p - lo) / fa_fx_upp;\n            vec2 _1752 = (hi - lo) / fa_fx_upp;\n            vec2 _1771 = lo + ((floor((floor(_1746 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1774 = _1746.x;\n            bool _1775 = _1774 >= 0.0;\n            bool _1781;\n            if (_1775)\n            {\n                _1781 = _1746.y >= 0.0;\n            }\n            else\n            {\n                _1781 = _1775;\n            }\n            bool _1789;\n            if (_1781)\n            {\n                _1789 = _1774 <= _1752.x;\n            }\n            else\n            {\n                _1789 = _1781;\n            }\n            bool _1797;\n            if (_1789)\n            {\n                _1797 = _1746.y <= _1752.y;\n            }\n            else\n            {\n                _1797 = _1789;\n            }\n            vec2 _1799;\n            if (_1797)\n            {\n                vec2 _1805 = fa_fx_upp * 0.5;\n                _1799 = clamp(_1771, lo + _1805, hi - _1805);\n            }\n            else\n            {\n                _1799 = _1771;\n            }\n            p = _1799;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1821 = textureLod(tex_smp, p, 0.0);\n    vec3 param = _1821.xyz;\n    float param_1 = xform.y;\n    vec3 _1828 = fa_tex_fix(param, param_1);\n    return vec4(_1828, _1821.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1840 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1846 = _1840.x;\n    bool _1848 = p.x >= (fa_fx_lo.x - _1846);\n    bool _1859;\n    if (_1848)\n    {\n        _1859 = p.y >= (fa_fx_lo.y - _1840.y);\n    }\n    else\n    {\n        _1859 = _1848;\n    }\n    bool _1870;\n    if (_1859)\n    {\n        _1870 = p.x <= (fa_fx_hi.x + _1846);\n    }\n    else\n    {\n        _1870 = _1859;\n    }\n    bool _1881;\n    if (_1870)\n    {\n        _1881 = p.y <= (fa_fx_hi.y + _1840.y);\n    }\n    else\n    {\n        _1881 = _1870;\n    }\n    return _1881;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4457 = t;\n        _4457.w = 0.0;\n        t = _4457;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _1908 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _1912 = fa_fx_p - _1908;\n        vec2 param_2 = _1912;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _1918 = fa_fx_p + _1908;\n        vec2 param_3 = _1918;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _1912;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4459 = tr;\n            _4459.w = 0.0;\n            tr = _4459;\n        }\n        vec2 param_5 = _1918;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4461 = tb;\n            _4461.w = 0.0;\n            tb = _4461;\n        }\n        float _1947 = max(t.w, max(tr.w, tb.w));\n        vec3 _1968;\n        if (_1947 > 9.9999997473787516355514526367188e-06)\n        {\n            _1968 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_1947);\n        }\n        else\n        {\n            _1968 = t.xyz;\n        }\n        t = vec4(_1968, _1947);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1993;\n        if (xform.x > 0.5)\n        {\n            vec3 param_6 = max(t.xyz, vec3(0.0));\n            vec3 _2000 = fa_linear_to_srgb(param_6);\n            _1993 = _2000;\n        }\n        else\n        {\n            _1993 = t.xyz;\n        }\n        vec3 res = t.xyz;\n        int _2015 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2015; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2039 = fa_fx_texel(param_8);\n            vec3 param_9 = _2039.xyz;\n            vec3 _2054 = scene_rgb(param_9);\n            res = mix(res, _2054, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1993, fa_fx_texel(param_7).xyz))) * _2039.w) * fa_fx_pal_h.x));\n        }\n        vec4 _4473 = t;\n        _4473.x = res.x;\n        _4473.y = res.y;\n        _4473.z = res.z;\n        t = _4473;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        vec4 _2081 = t;\n        vec3 _2104 = ((_2081.xyz * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), _2081.xyz) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), _2081.xyz) * (1.0 - fa_fx_hue.x)));\n        vec4 _4480 = _2081;\n        _4480.x = _2104.x;\n        _4480.y = _2104.y;\n        _4480.z = _2104.z;\n        t = _4480;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _706 = texture(tex_smp, p);\n    vec3 param = _706.xyz;\n    float param_1 = xform.y;\n    vec3 _716 = fa_tex_fix(param, param_1);\n    return vec4(_716, _706.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2116;\n    if (fa_fx_v > 0.5)\n    {\n        _2116 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2116 = tex_color(param);\n    }\n    return _2116;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2935 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2942 = textureLod(fx_gi_tex_light_smp, _2935, 0.0);\n    float _2945 = _2935.x;\n    bool _2946 = _2945 >= 0.0;\n    bool _2952;\n    if (_2946)\n    {\n        _2952 = _2935.y >= 0.0;\n    }\n    else\n    {\n        _2952 = _2946;\n    }\n    bool _2958;\n    if (_2952)\n    {\n        _2958 = _2945 <= 1.0;\n    }\n    else\n    {\n        _2958 = _2952;\n    }\n    bool _2964;\n    if (_2958)\n    {\n        _2964 = _2935.y <= 1.0;\n    }\n    else\n    {\n        _2964 = _2958;\n    }\n    bool _2971;\n    if (_2964)\n    {\n        _2971 = _2942.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2971 = _2964;\n    }\n    vec3 _2972;\n    if (_2971)\n    {\n        _2972 = (_2942.xyz / vec3(_2942.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2972 = vec3(0.0);\n    }\n    return _2972;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _197 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_197.x * 255.0) + 0.5) * 256.0) + floor((_197.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0 * floor(_299 * 0.0009765625));\n    float _312 = _309 + 1.0;\n    float i1 = _312;\n    if (_312 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _299);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _349 = length(d);\n    float result = 1.0;\n    if (_349 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _360 = atan(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0)\n        {\n            _363 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875;\n        float _382 = min((size * 10.0) / _349, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0 * floor(_408 * 0.0009765625));\n            float _422 = shadow_texel(param, param_1) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _454 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _349)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _478 = 1.0 - (0.800000011920928955078125 * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _234 = atan(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0)\n    {\n        _237 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875;\n    float _254 = min(floor(_249), 1023.0);\n    float _261 = _254 + 1.0;\n    float i1 = _261;\n    if (_261 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _221) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _221) + 0.5, 0.0, 1.0), _249 - _254);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _559 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5;\n    vec2 c = vec2(_563, 0.5 - _559.y);\n    bool _571 = _563 >= 0.0;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    vec2 _591 = c;\n    vec2 _596 = clamp(_591, vec2(0.001953125), vec2(0.998046875));\n    c = _596;\n    return vec3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2909 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2909.xy, 0.0);\n    return cookie_value(param_3) * _2909.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2994 = quad_fs_params[0].y > 0.5;\n    if (_2994)\n    {\n        vec3 param = texture(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _3018 = fa_tex_fix(param, param_1);\n        vec3 _3021 = (_3018 * 2.0) - vec3(1.0);\n        float _3028 = cos(params.y);\n        float _3030 = sin(params.y);\n        n = normalize(vec3((vec2(_3028, _3030) * _3021.x) + ((vec2(-_3030, _3028) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3021.y), max(_3021.z, 0.0500000007450580596923828125)));\n    }\n    bool _3063 = !_2994;\n    bool _3069;\n    if (_3063)\n    {\n        _3069 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3069 = _3063;\n    }\n    vec3 _3072;\n    if (_3069)\n    {\n        _3072 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3072 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3072;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3097;\n    if (_3069)\n    {\n        _3097 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3097 = _3069;\n    }\n    if (_3097)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3223;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3134;\n        if (!_3069)\n        {\n            _3134 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3134 = _3069;\n        }\n        if (_3134)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3160 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3160) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3179 = vec3(_3160, quad_fs_params[i * 1 + 5].z);\n            l = _3179 / vec3(max(length(_3179), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3160;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3160;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2994)\n        {\n            _3223 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3223 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3223));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3473 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3477 = uv * _3473;\n    float _3483 = _3473.x;\n    float _3485 = _3473.y;\n    float _3487 = clamp(shape_rs.x, 0.0, min(_3483, _3485));\n    vec2 _3498 = (abs(_3477) - _3473) + vec2(_3487);\n    float d = (length(max(_3498, vec2(0.0))) + min(max(_3498.x, _3498.y), 0.0)) - _3487;\n    float ax = params.y;\n    bool _3519 = params.y > 15.0;\n    if (_3519)\n    {\n        ax -= 20.0;\n    }\n    float _3530;\n    if (ax <= (-1.5))\n    {\n        _3530 = (-2.0) - ax;\n    }\n    else\n    {\n        _3530 = 0.0;\n    }\n    if (_3530 > 0.0)\n    {\n        float _3544 = _3530 * 0.5;\n        d = abs(d + _3544) - _3544;\n    }\n    float _3552 = fwidth(d);\n    float _3553 = max(_3552, 9.9999997473787516355514526367188e-05);\n    float _3563 = clamp(0.5 - (d / max(shape_rs.y, _3553)), 0.0, 1.0);\n    float _3568;\n    if (shape_rs.y > _3553)\n    {\n        _3568 = (_3563 * _3563) * (3.0 - (2.0 * _3563));\n    }\n    else\n    {\n        _3568 = _3563;\n    }\n    vec4 c = color;\n    bool _3588 = (_3530 <= 0.0) && (ax > (-0.5));\n    if (_3588)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3602 = cos(ax);\n            float _3604 = sin(ax);\n            g = ((dot(_3477, vec2(_3602, _3604)) / max((abs(_3602) * _3483) + (abs(_3604) * _3485), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3519)\n        {\n            vec4 _3647 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3647;\n            vec3 param = _3647.xyz;\n            float param_1 = xform.y;\n            vec3 _3654 = fa_tex_fix(param, param_1);\n            vec4 _4544 = c;\n            _4544.x = _3654.x;\n            _4544.y = _3654.y;\n            _4544.z = _3654.z;\n            c = _4544;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3666 = scene_rgb(param_2);\n            vec4 _3691 = mix(vec4(color.xyz * color.w, color.w), vec4(_3666 * color2.w, color2.w), vec4(g));\n            float _3693 = _3691.w;\n            vec3 _3695;\n            if (_3693 > 9.9999997473787516355514526367188e-06)\n            {\n                _3695 = _3691.xyz / vec3(_3693);\n            }\n            else\n            {\n                _3695 = color.xyz;\n            }\n            c = vec4(_3695, _3693);\n        }\n    }\n    vec4 _4553 = c;\n    _4553.w = _4553.w * _3568;\n    c = _4553;\n    if (_3588 || (shape_rs.y > 0.0))\n    {\n        float _3736 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3745 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3745 + vec3(_3736 * 0.0039215688593685626983642578125);\n            vec3 _3751 = fa_srgb_to_linear(param_4);\n            vec4 _4556 = c;\n            _4556.x = _3751.x;\n            _4556.y = _3751.y;\n            _4556.z = _3751.z;\n            c = _4556;\n        }\n        else\n        {\n            vec4 _3761 = c;\n            vec3 _3764 = _3761.xyz + vec3(_3736 * 0.0039215688593685626983642578125);\n            vec4 _4563 = _3761;\n            _4563.x = _3764.x;\n            _4563.y = _3764.y;\n            _4563.z = _3764.z;\n            c = _4563;\n        }\n        vec4 _4568 = c;\n        _4568.w = clamp(_4568.w + ((_3736 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4568.w)), 0.0, 1.0);\n        c = _4568;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3260 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3262 = texture(tex_smp, fa_fx_p - _3260);\n    float _3263 = _3262.w;\n    vec4 _3273 = texture(tex_smp, fa_fx_p + _3260);\n    float _3274 = _3273.w;\n    vec2 _3282 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3284 = texture(tex_smp, fa_fx_p - _3282);\n    float _3285 = _3284.w;\n    vec4 _3295 = texture(tex_smp, fa_fx_p + _3282);\n    float _3296 = _3295.w;\n    float _3311 = _3263 - _3274;\n    float _3314 = _3296 - _3285;\n    float _3324 = cos(params.y);\n    float _3326 = sin(params.y);\n    vec2 _3352 = ((vec2(_3324, _3326) * _3311) + ((vec2(-_3326, _3324) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3314)) / vec2(max(length(vec2(_3311, _3314)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3398 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3401 = length(_3398);\n            att = pow(clamp(1.0 - (_3401 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3398 / vec2(max(_3401, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3398;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3398;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3352, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3263, _3274), min(_3285, _3296))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _756 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _760 = _756.y;\n    return vec2(_756.x, mix(_760, 1.0 - _760, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _798 = base_mode < 0.5;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _810);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _829 = i.screen_uv.x < fa_material[0].x;\n    bool _838;\n    if (!_829)\n    {\n        _838 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _838 = _829;\n    }\n    if (_838)\n    {\n        discard;\n    }\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _873 = p.x >= lo.x;\n    bool _881;\n    if (_873)\n    {\n        _881 = p.y >= lo.y;\n    }\n    else\n    {\n        _881 = _873;\n    }\n    bool _889;\n    if (_881)\n    {\n        _889 = p.x <= hi.x;\n    }\n    else\n    {\n        _889 = _881;\n    }\n    bool _897;\n    if (_889)\n    {\n        _897 = p.y <= hi.y;\n    }\n    else\n    {\n        _897 = _889;\n    }\n    return _897 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1103 = floor(p);\n    vec2 _1106 = fract(p);\n    vec2 _1115 = (_1106 * _1106) * (vec2(3.0) - (_1106 * 2.0));\n    vec2 param = _1103;\n    vec2 param_1 = _1103 + vec2(1.0, 0.0);\n    float _1126 = _1115.x;\n    vec2 param_2 = _1103 + vec2(0.0, 1.0);\n    vec2 param_3 = _1103 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1126), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1126), _1115.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _906 = float((i % 3) - 1);\n    vec2 d = vec2(_906, float((i / 3) - 1));\n    bool _914 = _906 != 0.0;\n    bool _920;\n    if (_914)\n    {\n        _920 = d.y != 0.0;\n    }\n    else\n    {\n        _920 = _914;\n    }\n    if (_920 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _983;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _951 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _951;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _951) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _981 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _983 = min(m, _981);\n            }\n            else\n            {\n                _983 = max(m, _981);\n            }\n            m = _983;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1004 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1020 = (radius * float(k)) / _1004;\n        float _1027 = 1.0 - (float(k - 1) / _1004);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1020) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1027 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1004 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2140 = fa_fx_p - fa_fx_lo;\n    vec2 _2145 = _2140 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2149 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2150 = fa_fx_lo - _2149;\n    vec2 _2155 = fa_fx_hi + _2149;\n    bool _2163 = fa_fx_p.x >= _2150.x;\n    bool _2171;\n    if (_2163)\n    {\n        _2171 = fa_fx_p.y >= _2150.y;\n    }\n    else\n    {\n        _2171 = _2163;\n    }\n    bool _2179;\n    if (_2171)\n    {\n        _2179 = fa_fx_p.x <= _2155.x;\n    }\n    else\n    {\n        _2179 = _2171;\n    }\n    bool _2187;\n    if (_2179)\n    {\n        _2187 = fa_fx_p.y <= _2155.y;\n    }\n    else\n    {\n        _2187 = _2179;\n    }\n    bool inside = _2187;\n    bool _2189 = !_2187;\n    bool _2195;\n    if (_2189)\n    {\n        _2195 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2195 = _2189;\n    }\n    if (_2195)\n    {\n        vec2 _2202 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2202;\n        bool _2207 = fa_fx_in(param);\n        bool _2216;\n        if (!_2207)\n        {\n            vec2 param_1 = fa_fx_p + _2202;\n            _2216 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2216 = _2207;\n        }\n        inside = _2216;\n    }\n    float _2219;\n    if (inside)\n    {\n        _2219 = c.w;\n    }\n    else\n    {\n        _2219 = 0.0;\n    }\n    float alpha = _2219;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2150;\n    vec2 param_4 = _2155;\n    float _2236 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2140) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2279 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2286 = smoothstep(_2279, _2279 + 0.0199999995529651641845703125, n);\n        float _2290 = _2279 + fa_fx_dis_b.x;\n        alpha *= _2286;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2310 = scene_rgb(param_6);\n        rgb = mix(rgb, _2310, vec3(((1.0 - smoothstep(_2290, _2290 + 0.0199999995529651641845703125, n)) * _2286) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2349 = ((dot(_2145 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2360 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2366 = smoothstep(_2360, _2360 + 0.0199999995529651641845703125, _2349);\n        float _2370 = _2360 + fa_fx_burn_c.x;\n        alpha *= _2366;\n        vec3 _2409 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2413 = scene_rgb(param_7);\n        vec3 _2416 = mix(_2409, _2413, vec3((((1.0 - smoothstep(_2370, _2370 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2349)) * _2366) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2416;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2421 = scene_rgb(param_8);\n        rgb = mix(_2416, _2421, vec3(((1.0 - smoothstep(_2370, _2370 + 0.0199999995529651641845703125, _2349)) * _2366) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2438 = cos(fa_fx_grad_b.w);\n        float _2441 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2145 - vec2(0.5), vec2(_2438, _2441)) / ((abs(_2438) + abs(_2441)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2469 = scene_rgb(param_9);\n        rgb = mix(rgb, _2469, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2506 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        vec2 param_10 = vec2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2525 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2525 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2506))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2506), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2150;\n        vec2 param_14 = _2155;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2584 = scene_rgb(param_19);\n        rgb = mix(rgb, _2584, vec3((_2236 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2603 = scene_rgb(param_20);\n        rgb = mix(rgb, _2603, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2636 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2642 = 0.5 * _2636;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2660 = scene_rgb(param_21);\n        rgb = mix(rgb, _2660, vec3((1.0 - smoothstep(0.0, _2642, abs(((dot(_2145 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2636, 1.0 + _2642, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2671 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2690 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2694 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2694;\n        vec2 param_23 = _2150;\n        vec2 param_24 = _2155;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2690; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2694 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2150;\n            vec2 param_29 = _2155;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2746 = ((s / (2.0 + float(_2690))) * fa_fx_shad_a.w) * _2671;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2750 = scene_rgb(param_30);\n        acc = vec4(_2750 * _2746, _2746);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2150;\n        vec2 param_33 = _2155;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2786 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2671;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2790 = scene_rgb(param_37);\n        acc = vec4(_2790 * _2786, _2786) + (acc * (1.0 - _2786));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2150;\n        vec2 param_40 = _2155;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2835 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2236)) * fa_fx_outl_a.w) * _2671;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2839 = scene_rgb(param_45);\n        acc = vec4(_2839 * _2835, _2835) + (acc * (1.0 - _2835));\n    }\n    vec4 _2860 = acc;\n    vec4 _2864 = vec4(rgb * alpha, alpha) + (_2860 * (1.0 - alpha));\n    acc = _2864;\n    vec3 _2868;\n    if (_2864.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2868 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2868 = rgb;\n    }\n    return vec4(_2868, acc.w);\n}\n\nvoid main()\n{\n    bool _3786 = fa_fx_v > 0.5;\n    if (_3786)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3798 = params.x > 31.5;\n    if (_3798)\n    {\n        mode -= 32.0;\n    }\n    float _3806 = mode;\n    bool _3808 = _3806 > 15.5;\n    if (_3808)\n    {\n        mode -= 16.0;\n    }\n    float _3816 = mode;\n    bool _3818 = _3816 > 7.5;\n    if (_3818)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3808)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3808)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3876 = fa_fx_color();\n                vec4 _3878 = _3876 * color;\n                vec4 param_4 = _3878;\n                float param_5 = mode;\n                float _3885 = _3878.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3885);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _3885;\n                    float param_7 = mode;\n                    vec4 _3901 = frag_color;\n                    vec3 _3903 = _3901.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3903.x;\n                    frag_color.y = _3903.y;\n                    frag_color.z = _3903.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3933 = length(uv);\n                    float _3936 = fwidth(_3933);\n                    float _3937 = max(_3936, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3933) / _3937) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3933) / _3937) + 0.5, 0.0, 1.0) * clamp(((_3933 - params.y) / _3937) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3977 = clamp(1.0 - _3933, 0.0, 1.0);\n                            cov = (_3977 * _3977) * (3.0 - (2.0 * _3977));\n                        }\n                    }\n                    vec3 _3986;\n                    if (_3808)\n                    {\n                        vec4 param_8 = color;\n                        float param_9 = 5.0;\n                        _3986 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3986 = color.xyz;\n                    }\n                    frag_color = vec4(_3986, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_10 = texture(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_11 = quad_fs_params[59].w - 2.0;\n            vec3 _4041 = fa_tex_fix(param_10, param_11);\n            e *= _4041;\n        }\n        vec4 _4045 = frag_color;\n        vec3 _4047 = _4045.xyz + e;\n        frag_color.x = _4047.x;\n        frag_color.y = _4047.y;\n        frag_color.z = _4047.z;\n    }\n    float param_12 = mode;\n    QuadInput _4057 = fa_quad_input(param_12);\n    vec4 _4382 = frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput(fa_fx_p, _4057.color, _4057.world_pos, _4057.screen_uv, _4057.time, _4057.mode, _4057.custom, _4057.life);\n    QuadSurface param_14 = QuadSurface(_4382);\n    fragment(param_13, param_14);\n    _4382 = param_14.color;\n    frag_color = param_14.color;\n    if (_3786)\n    {\n        vec4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3798)\n    {\n        vec4 _4082 = frag_color;\n        vec3 param_16 = color2.xyz;\n        vec3 _4087 = scene_rgb(param_16);\n        vec3 _4091 = mix(_4082.xyz, _4087, vec3(color2.w));\n        frag_color.x = _4091.x;\n        frag_color.y = _4091.y;\n        frag_color.z = _4091.z;\n    }\n    if (_3818)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4114 = quad_fs_params[53].w > 0.0;\n    bool _4122;\n    if (!_4114)\n    {\n        _4122 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4122 = _4114;\n    }\n    if (_4122)\n    {\n        vec3 _4136 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4142 = dot(_4136, quad_fs_params[55].xyz);\n        bool _4146 = quad_fs_params[55].w > 0.5;\n        float _4147;\n        if (_4146)\n        {\n            _4147 = _4142;\n        }\n        else\n        {\n            _4147 = length(_4136);\n        }\n        float _4159 = _4147 - quad_fs_params[54].x;\n        if (_4159 > 0.0)\n        {\n            float _4168 = quad_fs_params[53].w * _4159;\n            float tau = _4168 * _4168;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4184;\n                if (_4146)\n                {\n                    _4184 = world_xy.y - (quad_fs_params[55].y * _4142);\n                }\n                else\n                {\n                    _4184 = quad_fs_params[56].y;\n                }\n                float _4205 = mix(_4184, world_xy.y, clamp(quad_fs_params[54].x / _4147, 0.0, 1.0));\n                float _4209 = world_xy.y - _4205;\n                float _4214 = _4205 - quad_fs_params[54].z;\n                float _4219 = world_xy.y - quad_fs_params[54].z;\n                bool _4222 = _4214 <= 0.0;\n                bool _4223 = !_4222;\n                bool _4229;\n                if (_4223)\n                {\n                    _4229 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4229 = _4222;\n                }\n                float _4230;\n                if (_4229)\n                {\n                    _4230 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4230 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4214, 80.0));\n                }\n                bool _4257;\n                if (_4223)\n                {\n                    _4257 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4257 = _4222;\n                }\n                float _4258;\n                if (_4257)\n                {\n                    _4258 = quad_fs_params[54].y * _4214;\n                }\n                else\n                {\n                    _4258 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4214, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4283 = _4219 <= 0.0;\n                bool _4290;\n                if (!_4283)\n                {\n                    _4290 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4290 = _4283;\n                }\n                float _4291;\n                if (_4290)\n                {\n                    _4291 = quad_fs_params[54].y * _4219;\n                }\n                else\n                {\n                    _4291 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4219, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4318;\n                if (abs(_4209) < 0.001000000047497451305389404296875)\n                {\n                    _4318 = _4230;\n                }\n                else\n                {\n                    _4318 = (_4291 - _4258) / _4209;\n                }\n                tau += (_4159 * max(_4318, 0.0));\n            }\n            vec4 _4341 = frag_color;\n            vec3 _4349 = mix(_4341.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4349.x;\n            frag_color.y = _4349.y;\n            frag_color.z = _4349.z;\n        }\n    }\n}\n\n",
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
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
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
            "inst_name": "_750",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_826",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _220 = i.screen_uv.x < fa_material[0].x;\n    bool _229;\n    if (!_220)\n    {\n        _229 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _229 = _220;\n    }\n    if (_229)\n    {\n        discard;\n    }\n}\n\nvoid main()\n{\n    vec4 _245 = texture(tex_smp, uv);\n    vec3 param = _245.xyz;\n    float param_1 = xform.y;\n    vec3 _256 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_256, _245.w) * color;\n    float param_2 = 0.0;\n    vec4 _312 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_312);\n    fragment(param_3, param_4);\n    _312 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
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
            "inst_name": "_131",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_217",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
