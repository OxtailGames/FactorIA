{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "glsl430",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nuniform vec4 vs_params[6];\nlayout(binding = 0) uniform sampler2D fa_vs_mask_fa_vs_mask_smp;\n\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += (textureLod(fa_vs_mask_fa_vs_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125), 0.0).x * 40.0);\n}\n\nvoid main()\n{\n    vec3 _198 = position;\n    vec2 _199 = texcoord0;\n    vec4 _200 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _108 = fa_srgb_to_linear(param);\n        vec4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex(_198, _199, _200);\n    vertex(param_1);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_1.world_pos, 1.0);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _176 = mod(params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 4.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    fa_fx_v = _191;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D mask_mask_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nint fa_fx_mask;\nfloat fa_fx_grain;\nfloat fa_fx_time;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1075 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1085 = _1075 + vec3(dot(_1075, _1075.yzx + vec3(33.3300018310546875)));\n    return fract((_1085.x + _1085.y) * _1085.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1170 = int(fa_fx_v + 0.5);\n    int t = _1170;\n    int param = _1170;\n    vec4 _1174 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1179 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1184 = fa_fx_texel(param_2);\n    t += 3;\n    int _1191 = int(_1174.x + 0.5);\n    fa_fx_mask = _1191;\n    fa_fx_grain = _1174.z;\n    fa_fx_time = _1174.w;\n    fa_fx_upp = _1184.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1210 = _1179.xy;\n    vec2 lo = _1210;\n    vec2 _1213 = _1179.zw;\n    vec2 hi = _1213;\n    if (_1174.y > 0.5)\n    {\n        vec2 _1228 = floor(((uv - _1210) / _1213) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1228;\n        vec2 _1235 = _1210 + (_1228 * _1213);\n        lo = _1235;\n        hi = _1235 + _1184.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1191 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1191 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1191 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1191 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1191 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1191 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1191 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1191 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1383 = (_1191 & 256) != 0;\n    if (_1383)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1191 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1407 = (_1191 & 1024) != 0;\n    if (_1407)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1419 = (_1191 & 2048) != 0;\n    if (_1419)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1431 = (_1191 & 4096) != 0;\n    if (_1431)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1191 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1191 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1191 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1191 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1510 = (_1191 & 131072) != 0;\n    if (_1510)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1191 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1539 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1419)\n        {\n            float _1557 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            vec2 _1562 = (lo + hi) * 0.5;\n            p = _1562 + ((p - _1562) * vec2(1.0 / _1557, _1557));\n        }\n        if (_1510)\n        {\n            float _1582;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1582 = 1.0 - _1539.y;\n            }\n            else\n            {\n                _1582 = _1539.y;\n            }\n            float _1592 = clamp(_1582, 0.0, 1.0);\n            vec2 _4428 = p;\n            _4428.x = _4428.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1592) * _1592) * fa_fx_upp.x);\n            p = _4428;\n        }\n        if (_1407)\n        {\n            vec2 _1632 = (p - lo) / fa_fx_upp;\n            float _1637 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1643 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (vec2(fa_fx_wave.x * sin((_1632.y * _1637) + _1643), fa_fx_wave.y * sin((_1632.x * _1637) + _1643)) * fa_fx_upp);\n        }\n        if (_1383)\n        {\n            float _1688 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1695 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            vec2 param_31 = vec2(_1688, _1695);\n            vec2 param_32 = vec2(_1688 + 37.0, _1695 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                vec2 _4437 = p;\n                _4437.x = _4437.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4437;\n            }\n        }\n        if (_1431)\n        {\n            vec2 _1741 = (p - lo) / fa_fx_upp;\n            vec2 _1747 = (hi - lo) / fa_fx_upp;\n            vec2 _1766 = lo + ((floor((floor(_1741 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1769 = _1741.x;\n            bool _1770 = _1769 >= 0.0;\n            bool _1776;\n            if (_1770)\n            {\n                _1776 = _1741.y >= 0.0;\n            }\n            else\n            {\n                _1776 = _1770;\n            }\n            bool _1784;\n            if (_1776)\n            {\n                _1784 = _1769 <= _1747.x;\n            }\n            else\n            {\n                _1784 = _1776;\n            }\n            bool _1792;\n            if (_1784)\n            {\n                _1792 = _1741.y <= _1747.y;\n            }\n            else\n            {\n                _1792 = _1784;\n            }\n            vec2 _1794;\n            if (_1792)\n            {\n                vec2 _1800 = fa_fx_upp * 0.5;\n                _1794 = clamp(_1766, lo + _1800, hi - _1800);\n            }\n            else\n            {\n                _1794 = _1766;\n            }\n            p = _1794;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1816 = textureLod(tex_smp, p, 0.0);\n    vec3 param = _1816.xyz;\n    float param_1 = xform.y;\n    vec3 _1823 = fa_tex_fix(param, param_1);\n    return vec4(_1823, _1816.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1835 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1841 = _1835.x;\n    bool _1843 = p.x >= (fa_fx_lo.x - _1841);\n    bool _1854;\n    if (_1843)\n    {\n        _1854 = p.y >= (fa_fx_lo.y - _1835.y);\n    }\n    else\n    {\n        _1854 = _1843;\n    }\n    bool _1865;\n    if (_1854)\n    {\n        _1865 = p.x <= (fa_fx_hi.x + _1841);\n    }\n    else\n    {\n        _1865 = _1854;\n    }\n    bool _1876;\n    if (_1865)\n    {\n        _1876 = p.y <= (fa_fx_hi.y + _1835.y);\n    }\n    else\n    {\n        _1876 = _1865;\n    }\n    return _1876;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4451 = t;\n        _4451.w = 0.0;\n        t = _4451;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _1903 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _1907 = fa_fx_p - _1903;\n        vec2 param_2 = _1907;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _1913 = fa_fx_p + _1903;\n        vec2 param_3 = _1913;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _1907;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4453 = tr;\n            _4453.w = 0.0;\n            tr = _4453;\n        }\n        vec2 param_5 = _1913;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4455 = tb;\n            _4455.w = 0.0;\n            tb = _4455;\n        }\n        float _1942 = max(t.w, max(tr.w, tb.w));\n        vec3 _1963;\n        if (_1942 > 9.9999997473787516355514526367188e-06)\n        {\n            _1963 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_1942);\n        }\n        else\n        {\n            _1963 = t.xyz;\n        }\n        t = vec4(_1963, _1942);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1988;\n        if (xform.x > 0.5)\n        {\n            vec3 param_6 = max(t.xyz, vec3(0.0));\n            vec3 _1995 = fa_linear_to_srgb(param_6);\n            _1988 = _1995;\n        }\n        else\n        {\n            _1988 = t.xyz;\n        }\n        vec3 res = t.xyz;\n        int _2010 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2010; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2034 = fa_fx_texel(param_8);\n            vec3 param_9 = _2034.xyz;\n            vec3 _2049 = scene_rgb(param_9);\n            res = mix(res, _2049, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1988, fa_fx_texel(param_7).xyz))) * _2034.w) * fa_fx_pal_h.x));\n        }\n        vec4 _4467 = t;\n        _4467.x = res.x;\n        _4467.y = res.y;\n        _4467.z = res.z;\n        t = _4467;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        vec4 _2076 = t;\n        vec3 _2099 = ((_2076.xyz * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), _2076.xyz) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), _2076.xyz) * (1.0 - fa_fx_hue.x)));\n        vec4 _4474 = _2076;\n        _4474.x = _2099.x;\n        _4474.y = _2099.y;\n        _4474.z = _2099.z;\n        t = _4474;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _706 = texture(tex_smp, p);\n    vec3 param = _706.xyz;\n    float param_1 = xform.y;\n    vec3 _716 = fa_tex_fix(param, param_1);\n    return vec4(_716, _706.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2111;\n    if (fa_fx_v > 0.5)\n    {\n        _2111 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2111 = tex_color(param);\n    }\n    return _2111;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2929 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2936 = textureLod(fx_gi_tex_light_smp, _2929, 0.0);\n    float _2939 = _2929.x;\n    bool _2940 = _2939 >= 0.0;\n    bool _2946;\n    if (_2940)\n    {\n        _2946 = _2929.y >= 0.0;\n    }\n    else\n    {\n        _2946 = _2940;\n    }\n    bool _2952;\n    if (_2946)\n    {\n        _2952 = _2939 <= 1.0;\n    }\n    else\n    {\n        _2952 = _2946;\n    }\n    bool _2958;\n    if (_2952)\n    {\n        _2958 = _2929.y <= 1.0;\n    }\n    else\n    {\n        _2958 = _2952;\n    }\n    bool _2965;\n    if (_2958)\n    {\n        _2965 = _2936.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    vec3 _2966;\n    if (_2965)\n    {\n        _2966 = (_2936.xyz / vec3(_2936.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2966 = vec3(0.0);\n    }\n    return _2966;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _197 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_197.x * 255.0) + 0.5) * 256.0) + floor((_197.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0 * floor(_299 * 0.0009765625));\n    float _312 = _309 + 1.0;\n    float i1 = _312;\n    if (_312 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _299);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _349 = length(d);\n    float result = 1.0;\n    if (_349 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _360 = atan(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0)\n        {\n            _363 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875;\n        float _382 = min((size * 10.0) / _349, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0 * floor(_408 * 0.0009765625));\n            float _422 = shadow_texel(param, param_1) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _454 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _349)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _478 = 1.0 - (0.800000011920928955078125 * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _234 = atan(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0)\n    {\n        _237 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875;\n    float _254 = min(floor(_249), 1023.0);\n    float _261 = _254 + 1.0;\n    float i1 = _261;\n    if (_261 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _221) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _221) + 0.5, 0.0, 1.0), _249 - _254);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _559 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5;\n    vec2 c = vec2(_563, 0.5 - _559.y);\n    bool _571 = _563 >= 0.0;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    vec2 _591 = c;\n    vec2 _596 = clamp(_591, vec2(0.001953125), vec2(0.998046875));\n    c = _596;\n    return vec3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2903 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2903.xy, 0.0);\n    return cookie_value(param_3) * _2903.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2988 = quad_fs_params[0].y > 0.5;\n    if (_2988)\n    {\n        vec3 param = texture(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _3012 = fa_tex_fix(param, param_1);\n        vec3 _3015 = (_3012 * 2.0) - vec3(1.0);\n        float _3022 = cos(params.y);\n        float _3024 = sin(params.y);\n        n = normalize(vec3((vec2(_3022, _3024) * _3015.x) + ((vec2(-_3024, _3022) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3015.y), max(_3015.z, 0.0500000007450580596923828125)));\n    }\n    bool _3057 = !_2988;\n    bool _3063;\n    if (_3057)\n    {\n        _3063 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3063 = _3057;\n    }\n    vec3 _3066;\n    if (_3063)\n    {\n        _3066 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3066 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3066;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3091;\n    if (_3063)\n    {\n        _3091 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3091 = _3063;\n    }\n    if (_3091)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3217;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3128;\n        if (!_3063)\n        {\n            _3128 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3128 = _3063;\n        }\n        if (_3128)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3154 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3154) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3173 = vec3(_3154, quad_fs_params[i * 1 + 5].z);\n            l = _3173 / vec3(max(length(_3173), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3154;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3154;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2988)\n        {\n            _3217 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3217 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3217));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3467 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3471 = uv * _3467;\n    float _3477 = _3467.x;\n    float _3479 = _3467.y;\n    float _3481 = clamp(shape_rs.x, 0.0, min(_3477, _3479));\n    vec2 _3492 = (abs(_3471) - _3467) + vec2(_3481);\n    float d = (length(max(_3492, vec2(0.0))) + min(max(_3492.x, _3492.y), 0.0)) - _3481;\n    float ax = params.y;\n    bool _3513 = params.y > 15.0;\n    if (_3513)\n    {\n        ax -= 20.0;\n    }\n    float _3524;\n    if (ax <= (-1.5))\n    {\n        _3524 = (-2.0) - ax;\n    }\n    else\n    {\n        _3524 = 0.0;\n    }\n    if (_3524 > 0.0)\n    {\n        float _3538 = _3524 * 0.5;\n        d = abs(d + _3538) - _3538;\n    }\n    float _3546 = fwidth(d);\n    float _3547 = max(_3546, 9.9999997473787516355514526367188e-05);\n    float _3557 = clamp(0.5 - (d / max(shape_rs.y, _3547)), 0.0, 1.0);\n    float _3562;\n    if (shape_rs.y > _3547)\n    {\n        _3562 = (_3557 * _3557) * (3.0 - (2.0 * _3557));\n    }\n    else\n    {\n        _3562 = _3557;\n    }\n    vec4 c = color;\n    bool _3582 = (_3524 <= 0.0) && (ax > (-0.5));\n    if (_3582)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3596 = cos(ax);\n            float _3598 = sin(ax);\n            g = ((dot(_3471, vec2(_3596, _3598)) / max((abs(_3596) * _3477) + (abs(_3598) * _3479), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3513)\n        {\n            vec4 _3641 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3641;\n            vec3 param = _3641.xyz;\n            float param_1 = xform.y;\n            vec3 _3648 = fa_tex_fix(param, param_1);\n            vec4 _4538 = c;\n            _4538.x = _3648.x;\n            _4538.y = _3648.y;\n            _4538.z = _3648.z;\n            c = _4538;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3660 = scene_rgb(param_2);\n            vec4 _3685 = mix(vec4(color.xyz * color.w, color.w), vec4(_3660 * color2.w, color2.w), vec4(g));\n            float _3687 = _3685.w;\n            vec3 _3689;\n            if (_3687 > 9.9999997473787516355514526367188e-06)\n            {\n                _3689 = _3685.xyz / vec3(_3687);\n            }\n            else\n            {\n                _3689 = color.xyz;\n            }\n            c = vec4(_3689, _3687);\n        }\n    }\n    vec4 _4547 = c;\n    _4547.w = _4547.w * _3562;\n    c = _4547;\n    if (_3582 || (shape_rs.y > 0.0))\n    {\n        float _3730 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3739 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3739 + vec3(_3730 * 0.0039215688593685626983642578125);\n            vec3 _3745 = fa_srgb_to_linear(param_4);\n            vec4 _4550 = c;\n            _4550.x = _3745.x;\n            _4550.y = _3745.y;\n            _4550.z = _3745.z;\n            c = _4550;\n        }\n        else\n        {\n            vec4 _3755 = c;\n            vec3 _3758 = _3755.xyz + vec3(_3730 * 0.0039215688593685626983642578125);\n            vec4 _4557 = _3755;\n            _4557.x = _3758.x;\n            _4557.y = _3758.y;\n            _4557.z = _3758.z;\n            c = _4557;\n        }\n        vec4 _4562 = c;\n        _4562.w = clamp(_4562.w + ((_3730 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4562.w)), 0.0, 1.0);\n        c = _4562;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3254 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3256 = texture(tex_smp, fa_fx_p - _3254);\n    float _3257 = _3256.w;\n    vec4 _3267 = texture(tex_smp, fa_fx_p + _3254);\n    float _3268 = _3267.w;\n    vec2 _3276 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3278 = texture(tex_smp, fa_fx_p - _3276);\n    float _3279 = _3278.w;\n    vec4 _3289 = texture(tex_smp, fa_fx_p + _3276);\n    float _3290 = _3289.w;\n    float _3305 = _3257 - _3268;\n    float _3308 = _3290 - _3279;\n    float _3318 = cos(params.y);\n    float _3320 = sin(params.y);\n    vec2 _3346 = ((vec2(_3318, _3320) * _3305) + ((vec2(-_3320, _3318) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3308)) / vec2(max(length(vec2(_3305, _3308)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3392 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3395 = length(_3392);\n            att = pow(clamp(1.0 - (_3395 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3392 / vec2(max(_3395, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3392;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3392;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3346, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3257, _3268), min(_3279, _3290))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _756 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _760 = _756.y;\n    return vec2(_756.x, mix(_760, 1.0 - _760, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _798 = base_mode < 0.5;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _810);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _830 = texture(mask_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _830.x;\n    s.color.y = _830.y;\n    s.color.z = _830.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _869 = p.x >= lo.x;\n    bool _877;\n    if (_869)\n    {\n        _877 = p.y >= lo.y;\n    }\n    else\n    {\n        _877 = _869;\n    }\n    bool _885;\n    if (_877)\n    {\n        _885 = p.x <= hi.x;\n    }\n    else\n    {\n        _885 = _877;\n    }\n    bool _893;\n    if (_885)\n    {\n        _893 = p.y <= hi.y;\n    }\n    else\n    {\n        _893 = _885;\n    }\n    return _893 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1099 = floor(p);\n    vec2 _1102 = fract(p);\n    vec2 _1111 = (_1102 * _1102) * (vec2(3.0) - (_1102 * 2.0));\n    vec2 param = _1099;\n    vec2 param_1 = _1099 + vec2(1.0, 0.0);\n    float _1122 = _1111.x;\n    vec2 param_2 = _1099 + vec2(0.0, 1.0);\n    vec2 param_3 = _1099 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1122), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1122), _1111.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _902 = float((i % 3) - 1);\n    vec2 d = vec2(_902, float((i / 3) - 1));\n    bool _910 = _902 != 0.0;\n    bool _916;\n    if (_910)\n    {\n        _916 = d.y != 0.0;\n    }\n    else\n    {\n        _916 = _910;\n    }\n    if (_916 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _979;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _947 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _947;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _947) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _977 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _979 = min(m, _977);\n            }\n            else\n            {\n                _979 = max(m, _977);\n            }\n            m = _979;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1000 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1016 = (radius * float(k)) / _1000;\n        float _1023 = 1.0 - (float(k - 1) / _1000);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1016) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1023 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1000 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2135 = fa_fx_p - fa_fx_lo;\n    vec2 _2140 = _2135 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2144 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2145 = fa_fx_lo - _2144;\n    vec2 _2150 = fa_fx_hi + _2144;\n    bool _2158 = fa_fx_p.x >= _2145.x;\n    bool _2166;\n    if (_2158)\n    {\n        _2166 = fa_fx_p.y >= _2145.y;\n    }\n    else\n    {\n        _2166 = _2158;\n    }\n    bool _2174;\n    if (_2166)\n    {\n        _2174 = fa_fx_p.x <= _2150.x;\n    }\n    else\n    {\n        _2174 = _2166;\n    }\n    bool _2182;\n    if (_2174)\n    {\n        _2182 = fa_fx_p.y <= _2150.y;\n    }\n    else\n    {\n        _2182 = _2174;\n    }\n    bool inside = _2182;\n    bool _2184 = !_2182;\n    bool _2190;\n    if (_2184)\n    {\n        _2190 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2190 = _2184;\n    }\n    if (_2190)\n    {\n        vec2 _2197 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2197;\n        bool _2202 = fa_fx_in(param);\n        bool _2211;\n        if (!_2202)\n        {\n            vec2 param_1 = fa_fx_p + _2197;\n            _2211 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2211 = _2202;\n        }\n        inside = _2211;\n    }\n    float _2214;\n    if (inside)\n    {\n        _2214 = c.w;\n    }\n    else\n    {\n        _2214 = 0.0;\n    }\n    float alpha = _2214;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2145;\n    vec2 param_4 = _2150;\n    float _2231 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2135) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2274 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2281 = smoothstep(_2274, _2274 + 0.0199999995529651641845703125, n);\n        float _2285 = _2274 + fa_fx_dis_b.x;\n        alpha *= _2281;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2305 = scene_rgb(param_6);\n        rgb = mix(rgb, _2305, vec3(((1.0 - smoothstep(_2285, _2285 + 0.0199999995529651641845703125, n)) * _2281) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2344 = ((dot(_2140 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2355 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2361 = smoothstep(_2355, _2355 + 0.0199999995529651641845703125, _2344);\n        float _2365 = _2355 + fa_fx_burn_c.x;\n        alpha *= _2361;\n        vec3 _2404 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2408 = scene_rgb(param_7);\n        vec3 _2411 = mix(_2404, _2408, vec3((((1.0 - smoothstep(_2365, _2365 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2344)) * _2361) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2411;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2416 = scene_rgb(param_8);\n        rgb = mix(_2411, _2416, vec3(((1.0 - smoothstep(_2365, _2365 + 0.0199999995529651641845703125, _2344)) * _2361) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2433 = cos(fa_fx_grad_b.w);\n        float _2436 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2140 - vec2(0.5), vec2(_2433, _2436)) / ((abs(_2433) + abs(_2436)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2464 = scene_rgb(param_9);\n        rgb = mix(rgb, _2464, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2501 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        vec2 param_10 = vec2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2520 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2520 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2501))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2501), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2145;\n        vec2 param_14 = _2150;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2578 = scene_rgb(param_19);\n        rgb = mix(rgb, _2578, vec3((_2231 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2597 = scene_rgb(param_20);\n        rgb = mix(rgb, _2597, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2630 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2636 = 0.5 * _2630;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2654 = scene_rgb(param_21);\n        rgb = mix(rgb, _2654, vec3((1.0 - smoothstep(0.0, _2636, abs(((dot(_2140 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2630, 1.0 + _2636, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2665 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2684 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2688 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2688;\n        vec2 param_23 = _2145;\n        vec2 param_24 = _2150;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2684; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2688 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2145;\n            vec2 param_29 = _2150;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2740 = ((s / (2.0 + float(_2684))) * fa_fx_shad_a.w) * _2665;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2744 = scene_rgb(param_30);\n        acc = vec4(_2744 * _2740, _2740);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2145;\n        vec2 param_33 = _2150;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2780 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2665;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2784 = scene_rgb(param_37);\n        acc = vec4(_2784 * _2780, _2780) + (acc * (1.0 - _2780));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2145;\n        vec2 param_40 = _2150;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2829 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2231)) * fa_fx_outl_a.w) * _2665;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2833 = scene_rgb(param_45);\n        acc = vec4(_2833 * _2829, _2829) + (acc * (1.0 - _2829));\n    }\n    vec4 _2854 = acc;\n    vec4 _2858 = vec4(rgb * alpha, alpha) + (_2854 * (1.0 - alpha));\n    acc = _2858;\n    vec3 _2862;\n    if (_2858.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2862 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2862 = rgb;\n    }\n    return vec4(_2862, acc.w);\n}\n\nvoid main()\n{\n    bool _3780 = fa_fx_v > 0.5;\n    if (_3780)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3792 = params.x > 31.5;\n    if (_3792)\n    {\n        mode -= 32.0;\n    }\n    float _3800 = mode;\n    bool _3802 = _3800 > 15.5;\n    if (_3802)\n    {\n        mode -= 16.0;\n    }\n    float _3810 = mode;\n    bool _3812 = _3810 > 7.5;\n    if (_3812)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3802)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3802)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3870 = fa_fx_color();\n                vec4 _3872 = _3870 * color;\n                vec4 param_4 = _3872;\n                float param_5 = mode;\n                float _3879 = _3872.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3879);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _3879;\n                    float param_7 = mode;\n                    vec4 _3895 = frag_color;\n                    vec3 _3897 = _3895.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3897.x;\n                    frag_color.y = _3897.y;\n                    frag_color.z = _3897.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3927 = length(uv);\n                    float _3930 = fwidth(_3927);\n                    float _3931 = max(_3930, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3927) / _3931) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3927) / _3931) + 0.5, 0.0, 1.0) * clamp(((_3927 - params.y) / _3931) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3971 = clamp(1.0 - _3927, 0.0, 1.0);\n                            cov = (_3971 * _3971) * (3.0 - (2.0 * _3971));\n                        }\n                    }\n                    vec3 _3980;\n                    if (_3802)\n                    {\n                        vec4 param_8 = color;\n                        float param_9 = 5.0;\n                        _3980 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3980 = color.xyz;\n                    }\n                    frag_color = vec4(_3980, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_10 = texture(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_11 = quad_fs_params[59].w - 2.0;\n            vec3 _4035 = fa_tex_fix(param_10, param_11);\n            e *= _4035;\n        }\n        vec4 _4039 = frag_color;\n        vec3 _4041 = _4039.xyz + e;\n        frag_color.x = _4041.x;\n        frag_color.y = _4041.y;\n        frag_color.z = _4041.z;\n    }\n    float param_12 = mode;\n    QuadInput _4051 = fa_quad_input(param_12);\n    vec4 _4376 = frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput(fa_fx_p, _4051.color, _4051.world_pos, _4051.screen_uv, _4051.time, _4051.mode, _4051.custom, _4051.life);\n    QuadSurface param_14 = QuadSurface(_4376);\n    fragment(param_13, param_14);\n    _4376 = param_14.color;\n    frag_color = param_14.color;\n    if (_3780)\n    {\n        vec4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3792)\n    {\n        vec4 _4076 = frag_color;\n        vec3 param_16 = color2.xyz;\n        vec3 _4081 = scene_rgb(param_16);\n        vec3 _4085 = mix(_4076.xyz, _4081, vec3(color2.w));\n        frag_color.x = _4085.x;\n        frag_color.y = _4085.y;\n        frag_color.z = _4085.z;\n    }\n    if (_3812)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4108 = quad_fs_params[53].w > 0.0;\n    bool _4116;\n    if (!_4108)\n    {\n        _4116 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4116 = _4108;\n    }\n    if (_4116)\n    {\n        vec3 _4130 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4136 = dot(_4130, quad_fs_params[55].xyz);\n        bool _4140 = quad_fs_params[55].w > 0.5;\n        float _4141;\n        if (_4140)\n        {\n            _4141 = _4136;\n        }\n        else\n        {\n            _4141 = length(_4130);\n        }\n        float _4153 = _4141 - quad_fs_params[54].x;\n        if (_4153 > 0.0)\n        {\n            float _4162 = quad_fs_params[53].w * _4153;\n            float tau = _4162 * _4162;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4178;\n                if (_4140)\n                {\n                    _4178 = world_xy.y - (quad_fs_params[55].y * _4136);\n                }\n                else\n                {\n                    _4178 = quad_fs_params[56].y;\n                }\n                float _4199 = mix(_4178, world_xy.y, clamp(quad_fs_params[54].x / _4141, 0.0, 1.0));\n                float _4203 = world_xy.y - _4199;\n                float _4208 = _4199 - quad_fs_params[54].z;\n                float _4213 = world_xy.y - quad_fs_params[54].z;\n                bool _4216 = _4208 <= 0.0;\n                bool _4217 = !_4216;\n                bool _4223;\n                if (_4217)\n                {\n                    _4223 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4223 = _4216;\n                }\n                float _4224;\n                if (_4223)\n                {\n                    _4224 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4224 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4208, 80.0));\n                }\n                bool _4251;\n                if (_4217)\n                {\n                    _4251 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4251 = _4216;\n                }\n                float _4252;\n                if (_4251)\n                {\n                    _4252 = quad_fs_params[54].y * _4208;\n                }\n                else\n                {\n                    _4252 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4208, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4277 = _4213 <= 0.0;\n                bool _4284;\n                if (!_4277)\n                {\n                    _4284 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4284 = _4277;\n                }\n                float _4285;\n                if (_4284)\n                {\n                    _4285 = quad_fs_params[54].y * _4213;\n                }\n                else\n                {\n                    _4285 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4213, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4312;\n                if (abs(_4203) < 0.001000000047497451305389404296875)\n                {\n                    _4312 = _4224;\n                }\n                else\n                {\n                    _4312 = (_4285 - _4252) / _4203;\n                }\n                tau += (_4153 * max(_4312, 0.0));\n            }\n            vec4 _4335 = frag_color;\n            vec3 _4343 = mix(_4335.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4343.x;\n            frag_color.y = _4343.y;\n            frag_color.z = _4343.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_96",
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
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
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering"
          },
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
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7,
            "glsl_name": "fa_vs_mask_fa_vs_mask_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_fx_tex_fa_fx_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0,
            "glsl_name": "normal_tex_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1,
            "glsl_name": "fx_gi_tex_light_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1,
            "glsl_name": "light_tex_light_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2,
            "glsl_name": "shadow_tex_shadow_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1,
            "glsl_name": "fx_cookie_tex_light_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0,
            "glsl_name": "fx_emissive_tex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _226 = texture(mask_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _226.x;\n    s.color.y = _226.y;\n    s.color.z = _226.z;\n}\n\nvoid main()\n{\n    vec4 _241 = texture(tex_smp, uv);\n    vec3 param = _241.xyz;\n    float param_1 = xform.y;\n    vec3 _252 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_252, _241.w) * color;\n    float param_2 = 0.0;\n    vec4 _308 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_308);\n    fragment(param_3, param_4);\n    _308 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_96",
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7,
            "glsl_name": "fa_vs_mask_fa_vs_mask_smp"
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
