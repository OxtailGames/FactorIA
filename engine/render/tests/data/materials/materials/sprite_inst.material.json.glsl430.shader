{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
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
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nuniform vec4 vs_params[8];\nlayout(location = 7) in vec4 fa_inst_d0;\nlayout(location = 8) in vec4 fa_inst_d1;\nlayout(location = 9) flat out vec4 fa_inst_v0;\nlayout(location = 10) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 11) flat out float fa_fx_v;\nfloat shift;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += shift;\n}\n\nvoid main()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n    vec3 _211 = position;\n    vec2 _212 = texcoord0;\n    vec4 _213 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param_3 = color0.xyz;\n        vec3 _119 = fa_srgb_to_linear(param_3);\n        vec4 _225 = _213;\n        _225.x = _119.x;\n        _225.y = _119.y;\n        _225.z = _119.z;\n        _213 = _225;\n    }\n    QuadVertex param_4 = QuadVertex(_211, _212, _213);\n    vertex(param_4);\n    _211 = param_4.world_pos;\n    _212 = param_4.uv;\n    _213 = param_4.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_4.world_pos, 1.0);\n    uv = param_4.uv;\n    color = param_4.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_4.world_pos.xy;\n    world_z = param_4.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _186 = mod(params0.x, 8.0);\n    bool _189 = _186 < 0.5;\n    bool _200;\n    if (!_189)\n    {\n        _200 = (_186 > 3.5) && (_186 < 6.5);\n    }\n    else\n    {\n        _200 = _189;\n    }\n    float _201;\n    if (_200)\n    {\n        _201 = shape_half0.y;\n    }\n    else\n    {\n        _201 = 0.0;\n    }\n    fa_fx_v = _201;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 11) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nfloat shift;\nvec4 tint;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1142 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1152 = _1142 + vec3(dot(_1142, _1142.yzx + vec3(33.3300018310546875)));\n    return fract((_1152.x + _1152.y) * _1152.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1237 = int(fa_fx_v + 0.5);\n    int t = _1237;\n    int param = _1237;\n    vec4 _1241 = fa_fx_texel(param);\n    vec4 h0 = _1241;\n    fa_fx_glyph = _1241.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1268 = t;\n        int _1269 = _1268 + int(h0.x - 0.5);\n        t = _1269;\n        int param_2 = _1269;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1277 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1282 = fa_fx_texel(param_4);\n    t += 3;\n    int _1289 = int(h0.x + 0.5);\n    fa_fx_mask = _1289;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1282.xy;\n    vec2 cell = gcell;\n    vec2 _1303;\n    if (fa_fx_glyph)\n    {\n        _1303 = gframe.xy;\n    }\n    else\n    {\n        _1303 = _1277.xy;\n    }\n    vec2 lo = _1303;\n    vec2 _1314;\n    if (fa_fx_glyph)\n    {\n        _1314 = gframe.zw;\n    }\n    else\n    {\n        _1314 = _1277.zw;\n    }\n    vec2 hi = _1314;\n    if (h0.y > 0.5)\n    {\n        vec2 _1330 = _1277.xy;\n        vec2 _1333 = _1277.zw;\n        vec2 _1337 = floor(((uv - _1330) / _1333) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1337;\n        vec2 _1344 = _1330 + (_1337 * _1333);\n        lo = _1344;\n        hi = _1344 + _1282.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1289 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1289 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1289 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1289 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1289 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1289 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1289 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1289 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1491 = (_1289 & 256) != 0;\n    if (_1491)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1289 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1515 = (_1289 & 1024) != 0;\n    if (_1515)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1527 = (_1289 & 2048) != 0;\n    if (_1527)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1539 = (_1289 & 4096) != 0;\n    if (_1539)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1289 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1289 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1289 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1289 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1618 = (_1289 & 131072) != 0;\n    if (_1618)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1289 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1647 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1527)\n        {\n            float _1661 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1666 = (lo + hi) * 0.5;\n            p = _1666 + ((p - _1666) * vec2(1.0 / _1661, _1661));\n        }\n        if (_1618)\n        {\n            float _1686;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1686 = 1.0 - _1647.y;\n            }\n            else\n            {\n                _1686 = _1647.y;\n            }\n            float _1696 = clamp(_1686, 0.0, 1.0);\n            vec2 _4606 = p;\n            _4606.x = _4606.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1696) * _1696) * fa_fx_upp.x);\n            p = _4606;\n        }\n        if (_1515)\n        {\n            vec2 _1730 = (p - lo) / fa_fx_upp;\n            float _1735 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1739 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1730.y * _1735) + _1739), fa_fx_wave.y * sin((_1730.x * _1735) + _1739)) * fa_fx_upp);\n        }\n        if (_1491)\n        {\n            float _1784 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1784, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1784 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4615 = p;\n                _4615.x = _4615.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4615;\n            }\n        }\n        if (_1539)\n        {\n            vec2 _1833 = (p - lo) / fa_fx_upp;\n            vec2 _1839 = (hi - lo) / fa_fx_upp;\n            vec2 _1858 = lo + ((floor((floor(_1833 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1861 = _1833.x;\n            bool _1862 = _1861 >= 0.0;\n            bool _1868;\n            if (_1862)\n            {\n                _1868 = _1833.y >= 0.0;\n            }\n            else\n            {\n                _1868 = _1862;\n            }\n            bool _1876;\n            if (_1868)\n            {\n                _1876 = _1861 <= _1839.x;\n            }\n            else\n            {\n                _1876 = _1868;\n            }\n            bool _1884;\n            if (_1876)\n            {\n                _1884 = _1833.y <= _1839.y;\n            }\n            else\n            {\n                _1884 = _1876;\n            }\n            vec2 _1886;\n            if (_1884)\n            {\n                vec2 _1892 = fa_fx_upp * 0.5;\n                _1886 = clamp(_1858, lo + _1892, hi - _1892);\n            }\n            else\n            {\n                _1886 = _1858;\n            }\n            p = _1886;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _699 = fa_linear_to_srgb(param);\n        c = _699;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _707 = fa_srgb_to_linear(param_1);\n            c = _707;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1908 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1908.x);\n    }\n    vec3 param = _1908.xyz;\n    float param_1 = xform.y;\n    vec3 _1922 = fa_tex_fix(param, param_1);\n    return vec4(_1922, _1908.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1934 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1940 = _1934.x;\n    bool _1942 = p.x >= (fa_fx_lo.x - _1940);\n    bool _1953;\n    if (_1942)\n    {\n        _1953 = p.y >= (fa_fx_lo.y - _1934.y);\n    }\n    else\n    {\n        _1953 = _1942;\n    }\n    bool _1964;\n    if (_1953)\n    {\n        _1964 = p.x <= (fa_fx_hi.x + _1940);\n    }\n    else\n    {\n        _1964 = _1953;\n    }\n    bool _1975;\n    if (_1964)\n    {\n        _1975 = p.y <= (fa_fx_hi.y + _1934.y);\n    }\n    else\n    {\n        _1975 = _1964;\n    }\n    return _1975;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _744 = fa_srgb_to_linear(param);\n        c = _744;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1989;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1995 = fa_linear_to_srgb(param);\n            _1989 = _1995;\n        }\n        else\n        {\n            _1989 = c;\n        }\n        vec3 res = c;\n        int _2008 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2008; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2032 = fa_fx_texel(param_2);\n            vec3 param_3 = _2032.xyz;\n            vec3 _2047 = scene_rgb(param_3);\n            res = mix(res, _2047, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1989, fa_fx_texel(param_1).xyz))) * _2032.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4631 = t;\n        _4631.w = 0.0;\n        t = _4631;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2117 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2121 = fa_fx_p - _2117;\n        vec2 param_2 = _2121;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2127 = fa_fx_p + _2117;\n        vec2 param_3 = _2127;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2121;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4633 = tr;\n            _4633.w = 0.0;\n            tr = _4633;\n        }\n        vec2 param_5 = _2127;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4635 = tb;\n            _4635.w = 0.0;\n            tb = _4635;\n        }\n        float _2156 = max(t.w, max(tr.w, tb.w));\n        vec3 _2177;\n        if (_2156 > 9.9999997473787516355514526367188e-06)\n        {\n            _2177 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2156);\n        }\n        else\n        {\n            _2177 = t.xyz;\n        }\n        t = vec4(_2177, _2156);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2200 = fa_fx_recolor(param_6);\n        vec4 _4646 = t;\n        _4646.x = _2200.x;\n        _4646.y = _2200.y;\n        _4646.z = _2200.z;\n        t = _4646;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _718 = texture(tex_smp, p);\n    vec3 param = _718.xyz;\n    float param_1 = xform.y;\n    vec3 _728 = fa_tex_fix(param, param_1);\n    return vec4(_728, _718.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2212;\n    if (fa_fx_v > 0.5)\n    {\n        _2212 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2212 = tex_color(param);\n    }\n    return _2212;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3036 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3043 = textureLod(fx_gi_tex_light_smp, _3036, 0.0);\n    float _3046 = _3036.x;\n    bool _3047 = _3046 >= 0.0;\n    bool _3053;\n    if (_3047)\n    {\n        _3053 = _3036.y >= 0.0;\n    }\n    else\n    {\n        _3053 = _3047;\n    }\n    bool _3059;\n    if (_3053)\n    {\n        _3059 = _3046 <= 1.0;\n    }\n    else\n    {\n        _3059 = _3053;\n    }\n    bool _3065;\n    if (_3059)\n    {\n        _3065 = _3036.y <= 1.0;\n    }\n    else\n    {\n        _3065 = _3059;\n    }\n    bool _3072;\n    if (_3065)\n    {\n        _3072 = _3043.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3072 = _3065;\n    }\n    vec3 _3073;\n    if (_3072)\n    {\n        _3073 = (_3043.xyz / vec3(_3043.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3073 = vec3(0.0);\n    }\n    return _3073;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _209 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_209.x * 255.0) + 0.5) * 256.0) + floor((_209.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _311 = floor(tt);\n    float _321 = _311 - (1024.0 * floor(_311 * 0.0009765625));\n    float _324 = _321 + 1.0;\n    float i1 = _324;\n    if (_324 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _321;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _311);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _361 = length(d);\n    float result = 1.0;\n    if (_361 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _372 = atan(d.y, d.x);\n        float a = _372;\n        float _375;\n        if (_372 < 0.0)\n        {\n            _375 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _375 = a;\n        }\n        a = _375;\n        float _385 = _375 * 162.9746551513671875;\n        float _394 = min((size * 10.0) / _361, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _420 = floor(_385 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _394));\n            float param = v;\n            float param_1 = _420 - (1024.0 * floor(_420 * 0.0009765625));\n            float _434 = shadow_texel(param, param_1) * radius;\n            if (_434 < _361)\n            {\n                sum += _434;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _466 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _361)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _484 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _490 = 1.0 - (0.800000011920928955078125 * abs(_484));\n                float param_2 = v;\n                float param_3 = _385 + (_484 * _466);\n                float param_4 = _361;\n                float param_5 = radius;\n                acc += (_490 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _490;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _233 = length(d);\n    if (_233 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _246 = atan(d.y, d.x);\n    float a = _246;\n    float _249;\n    if (_246 < 0.0)\n    {\n        _249 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _249 = a;\n    }\n    a = _249;\n    float _261 = _249 * 162.9746551513671875;\n    float _266 = min(floor(_261), 1023.0);\n    float _273 = _266 + 1.0;\n    float i1 = _273;\n    if (_273 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _266;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _233) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _233) + 0.5, 0.0, 1.0), _261 - _266);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _571 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _575 = _571.x + 0.5;\n    vec2 c = vec2(_575, 0.5 - _571.y);\n    bool _583 = _575 >= 0.0;\n    bool _589;\n    if (_583)\n    {\n        _589 = c.x <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y >= 0.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    bool _601;\n    if (_595)\n    {\n        _601 = c.y <= 1.0;\n    }\n    else\n    {\n        _601 = _595;\n    }\n    vec2 _603 = c;\n    vec2 _608 = clamp(_603, vec2(0.001953125), vec2(0.998046875));\n    c = _608;\n    return vec3(cell.x + (_608.x * cell.w), cell.y + (_608.y * cell.z), float(_601));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3010 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3010.xy, 0.0);\n    return cookie_value(param_3) * _3010.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3095 = quad_fs_params[0].y > 0.5;\n    if (_3095)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3131 = fa_tex_fix(param, param_1);\n        vec3 _3134 = (_3131 * 2.0) - vec3(1.0);\n        float _3141 = cos(params.y);\n        float _3143 = sin(params.y);\n        n = normalize(vec3((vec2(_3141, _3143) * _3134.x) + ((vec2(-_3143, _3141) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3134.y), max(_3134.z, 0.0500000007450580596923828125)));\n    }\n    bool _3176 = !_3095;\n    bool _3182;\n    if (_3176)\n    {\n        _3182 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3182 = _3176;\n    }\n    vec3 _3185;\n    if (_3182)\n    {\n        _3185 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3185 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3185;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3210;\n    if (_3182)\n    {\n        _3210 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3210 = _3182;\n    }\n    if (_3210)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3336;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3247;\n        if (!_3182)\n        {\n            _3247 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3247 = _3182;\n        }\n        if (_3247)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3273 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3273) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3292 = vec3(_3273, quad_fs_params[i * 1 + 5].z);\n            l = _3292 / vec3(max(length(_3292), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3273;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3273;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3095)\n        {\n            _3336 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3336 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3336));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3595 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3599 = uv * _3595;\n    float _3605 = _3595.x;\n    float _3607 = _3595.y;\n    float _3609 = clamp(shape_rs.x, 0.0, min(_3605, _3607));\n    vec2 _3620 = (abs(_3599) - _3595) + vec2(_3609);\n    float d = (length(max(_3620, vec2(0.0))) + min(max(_3620.x, _3620.y), 0.0)) - _3609;\n    float ax = params.y;\n    bool _3641 = params.y > 15.0;\n    if (_3641)\n    {\n        ax -= 20.0;\n    }\n    float _3652;\n    if (ax <= (-1.5))\n    {\n        _3652 = (-2.0) - ax;\n    }\n    else\n    {\n        _3652 = 0.0;\n    }\n    if (_3652 > 0.0)\n    {\n        float _3666 = _3652 * 0.5;\n        d = abs(d + _3666) - _3666;\n    }\n    float _3674 = fwidth(d);\n    float _3675 = max(_3674, 9.9999997473787516355514526367188e-05);\n    float _3685 = clamp(0.5 - (d / max(shape_rs.y, _3675)), 0.0, 1.0);\n    float _3690;\n    if (shape_rs.y > _3675)\n    {\n        _3690 = (_3685 * _3685) * (3.0 - (2.0 * _3685));\n    }\n    else\n    {\n        _3690 = _3685;\n    }\n    vec4 c = color;\n    bool _3710 = (_3652 <= 0.0) && (ax > (-0.5));\n    if (_3710)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3724 = cos(ax);\n            float _3726 = sin(ax);\n            g = ((dot(_3599, vec2(_3724, _3726)) / max((abs(_3724) * _3605) + (abs(_3726) * _3607), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3641)\n        {\n            vec4 _3769 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3769;\n            vec3 param = _3769.xyz;\n            float param_1 = xform.y;\n            vec3 _3776 = fa_tex_fix(param, param_1);\n            vec4 _4711 = c;\n            _4711.x = _3776.x;\n            _4711.y = _3776.y;\n            _4711.z = _3776.z;\n            c = _4711;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3788 = scene_rgb(param_2);\n            vec4 _3813 = mix(vec4(color.xyz * color.w, color.w), vec4(_3788 * color2.w, color2.w), vec4(g));\n            float _3815 = _3813.w;\n            vec3 _3817;\n            if (_3815 > 9.9999997473787516355514526367188e-06)\n            {\n                _3817 = _3813.xyz / vec3(_3815);\n            }\n            else\n            {\n                _3817 = color.xyz;\n            }\n            c = vec4(_3817, _3815);\n        }\n    }\n    vec4 _4720 = c;\n    _4720.w = _4720.w * _3690;\n    c = _4720;\n    if (_3710 || (shape_rs.y > 0.0))\n    {\n        float _3862 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3871 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3871 + vec3(_3862 * 0.0039215688593685626983642578125);\n            vec3 _3877 = fa_srgb_to_linear(param_4);\n            vec4 _4723 = c;\n            _4723.x = _3877.x;\n            _4723.y = _3877.y;\n            _4723.z = _3877.z;\n            c = _4723;\n        }\n        else\n        {\n            vec4 _3887 = c;\n            vec3 _3890 = _3887.xyz + vec3(_3862 * 0.0039215688593685626983642578125);\n            vec4 _4730 = _3887;\n            _4730.x = _3890.x;\n            _4730.y = _3890.y;\n            _4730.z = _3890.z;\n            c = _4730;\n        }\n        vec4 _4735 = c;\n        _4735.w = clamp(_4735.w + ((_3862 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4735.w)), 0.0, 1.0);\n        c = _4735;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3373 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3377 = textureGrad(tex_smp, fa_fx_p - _3373, fa_fx_ddx, fa_fx_ddy);\n    float _3378 = _3377.w;\n    vec4 _3390 = textureGrad(tex_smp, fa_fx_p + _3373, fa_fx_ddx, fa_fx_ddy);\n    float _3391 = _3390.w;\n    vec2 _3399 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3403 = textureGrad(tex_smp, fa_fx_p - _3399, fa_fx_ddx, fa_fx_ddy);\n    float _3404 = _3403.w;\n    vec4 _3416 = textureGrad(tex_smp, fa_fx_p + _3399, fa_fx_ddx, fa_fx_ddy);\n    float _3417 = _3416.w;\n    float _3432 = _3378 - _3391;\n    float _3435 = _3417 - _3404;\n    float _3445 = cos(params.y);\n    float _3447 = sin(params.y);\n    vec2 _3473 = ((vec2(_3445, _3447) * _3432) + ((vec2(-_3447, _3445) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3435)) / vec2(max(length(vec2(_3432, _3435)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3519 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3522 = length(_3519);\n            att = pow(clamp(1.0 - (_3522 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3519 / vec2(max(_3522, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3519;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3519;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3473, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3378, _3391), min(_3404, _3417))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _778 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _782 = _778.y;\n    return vec2(_778.x, mix(_782, 1.0 - _782, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _819 = base_mode < 0.5;\n    bool _830;\n    if (!_819)\n    {\n        _830 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _830 = _819;\n    }\n    float _831;\n    if (_830)\n    {\n        _831 = shape_half.x;\n    }\n    else\n    {\n        _831 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _831);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _750 = scene_rgb(param);\n    return _750;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _859 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _859.x;\n    s.color.y = _859.y;\n    s.color.z = _859.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _899 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _904;\n    if (fa_fx_glyph)\n    {\n        _904 = _899.x;\n    }\n    else\n    {\n        _904 = _899.w;\n    }\n    bool _917 = p.x >= lo.x;\n    bool _925;\n    if (_917)\n    {\n        _925 = p.y >= lo.y;\n    }\n    else\n    {\n        _925 = _917;\n    }\n    bool _933;\n    if (_925)\n    {\n        _933 = p.x <= hi.x;\n    }\n    else\n    {\n        _933 = _925;\n    }\n    bool _941;\n    if (_933)\n    {\n        _941 = p.y <= hi.y;\n    }\n    else\n    {\n        _941 = _933;\n    }\n    return _941 ? _904 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1166 = floor(p);\n    vec2 _1169 = fract(p);\n    vec2 _1178 = (_1169 * _1169) * (vec2(3.0) - (_1169 * 2.0));\n    vec2 param = _1166;\n    vec2 param_1 = _1166 + vec2(1.0, 0.0);\n    float _1189 = _1178.x;\n    vec2 param_2 = _1166 + vec2(0.0, 1.0);\n    vec2 param_3 = _1166 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1189), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1189), _1178.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _950 = float((i % 3) - 1);\n    vec2 d = vec2(_950, float((i / 3) - 1));\n    bool _958 = _950 != 0.0;\n    bool _964;\n    if (_958)\n    {\n        _964 = d.y != 0.0;\n    }\n    else\n    {\n        _964 = _958;\n    }\n    if (_964 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _994;\n    float _1046;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _994 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _994 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _994;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _994) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1044 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1046 = min(m, _1044);\n            }\n            else\n            {\n                _1046 = max(m, _1044);\n            }\n            m = _1046;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1067 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1083 = (radius * float(k)) / _1067;\n        float _1090 = 1.0 - (float(k - 1) / _1067);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1083) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1090 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1067 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2236 = fa_fx_p - fa_fx_lo;\n    vec2 _2241 = _2236 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2245 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2246 = fa_fx_lo - _2245;\n    vec2 _2251 = fa_fx_hi + _2245;\n    bool _2257 = fa_fx_p.x >= _2246.x;\n    bool _2265;\n    if (_2257)\n    {\n        _2265 = fa_fx_p.y >= _2246.y;\n    }\n    else\n    {\n        _2265 = _2257;\n    }\n    bool _2273;\n    if (_2265)\n    {\n        _2273 = fa_fx_p.x <= _2251.x;\n    }\n    else\n    {\n        _2273 = _2265;\n    }\n    bool _2281;\n    if (_2273)\n    {\n        _2281 = fa_fx_p.y <= _2251.y;\n    }\n    else\n    {\n        _2281 = _2273;\n    }\n    bool inside = _2281;\n    bool _2283 = !_2281;\n    bool _2289;\n    if (_2283)\n    {\n        _2289 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2289 = _2283;\n    }\n    if (_2289)\n    {\n        vec2 _2296 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2296;\n        bool _2301 = fa_fx_in(param);\n        bool _2310;\n        if (!_2301)\n        {\n            vec2 param_1 = fa_fx_p + _2296;\n            _2310 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2310 = _2301;\n        }\n        inside = _2310;\n    }\n    float _2313;\n    if (inside)\n    {\n        _2313 = c.w;\n    }\n    else\n    {\n        _2313 = 0.0;\n    }\n    float alpha = _2313;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2246;\n    vec2 param_4 = _2251;\n    float _2330 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2236) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2373 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2380 = smoothstep(_2373, _2373 + 0.0199999995529651641845703125, n);\n        float _2384 = _2373 + fa_fx_dis_b.x;\n        alpha *= _2380;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2404 = scene_rgb(param_6);\n        rgb = mix(rgb, _2404, vec3(((1.0 - smoothstep(_2384, _2384 + 0.0199999995529651641845703125, n)) * _2380) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2443 = ((dot(_2241 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2454 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2460 = smoothstep(_2454, _2454 + 0.0199999995529651641845703125, _2443);\n        float _2464 = _2454 + fa_fx_burn_c.x;\n        alpha *= _2460;\n        vec3 _2504 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2508 = scene_rgb(param_7);\n        vec3 _2511 = mix(_2504, _2508, vec3((((1.0 - smoothstep(_2464, _2464 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2443)) * _2460) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2511;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2516 = scene_rgb(param_8);\n        rgb = mix(_2511, _2516, vec3(((1.0 - smoothstep(_2464, _2464 + 0.0199999995529651641845703125, _2443)) * _2460) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2537 = cos(fa_fx_grad_b.w);\n            float _2540 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2241 - vec2(0.5), vec2(_2537, _2540)) / ((abs(_2537) + abs(_2540)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2568 = scene_rgb(param_9);\n            rgb = mix(rgb, _2568, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2603 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2619 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2619 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2603))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2603), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2246;\n            vec2 param_14 = _2251;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2678 = scene_rgb(param_19);\n            rgb = mix(rgb, _2678, vec3((_2330 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2697 = scene_rgb(param_20);\n            rgb = mix(rgb, _2697, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2730 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2735 = 0.5 * _2730;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2753 = scene_rgb(param_21);\n            rgb = mix(rgb, _2753, vec3((1.0 - smoothstep(0.0, _2735, abs(((dot(_2241 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2730, 1.0 + _2735, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2769 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2787 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2791 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2791;\n            vec2 param_23 = _2246;\n            vec2 param_24 = _2251;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2787; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2791 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2246;\n                vec2 param_29 = _2251;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2843 = ((s / (2.0 + float(_2787))) * fa_fx_shad_a.w) * _2769;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2847 = scene_rgb(param_30);\n            acc = vec4(_2847 * _2843, _2843);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2246;\n            vec2 param_33 = _2251;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2883 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2769;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2887 = scene_rgb(param_37);\n            acc = vec4(_2887 * _2883, _2883) + (acc * (1.0 - _2883));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2246;\n            vec2 param_40 = _2251;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2932 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2330)) * fa_fx_outl_a.w) * _2769;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2936 = scene_rgb(param_45);\n            acc = vec4(_2936 * _2932, _2932) + (acc * (1.0 - _2932));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2961 = acc;\n    vec4 _2965 = vec4(rgb * alpha, alpha) + (_2961 * (1.0 - alpha));\n    acc = _2965;\n    vec3 _2969;\n    if (_2965.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2969 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2969 = rgb;\n    }\n    return vec4(_2969, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3916 = fa_fx_v > 0.5;\n    if (_3916)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3928 = params.x > 31.5;\n    if (_3928)\n    {\n        mode -= 32.0;\n    }\n    float _3936 = mode;\n    bool _3938 = _3936 > 15.5;\n    if (_3938)\n    {\n        mode -= 16.0;\n    }\n    float _3946 = mode;\n    bool _3948 = _3946 > 7.5;\n    if (_3948)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3938)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3938)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4006 = fa_fx_color();\n                vec4 _4008 = _4006 * color;\n                vec4 param_4 = _4008;\n                float param_5 = mode;\n                float _4015 = _4008.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4015);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4015;\n                    float param_7 = mode;\n                    vec4 _4031 = frag_color;\n                    vec3 _4033 = _4031.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4033.x;\n                    frag_color.y = _4033.y;\n                    frag_color.z = _4033.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3916)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4055 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4059 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4059 * _4055.xyz, color.w * _4055.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4091 = length(uv);\n                    float _4094 = fwidth(_4091);\n                    float _4095 = max(_4094, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4091) / _4095) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4091) / _4095) + 0.5, 0.0, 1.0) * clamp(((_4091 - params.y) / _4095) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4135 = clamp(1.0 - _4091, 0.0, 1.0);\n                            cov = (_4135 * _4135) * (3.0 - (2.0 * _4135));\n                        }\n                    }\n                    vec3 _4144;\n                    if (_3938)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4144 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4144 = color.xyz;\n                    }\n                    frag_color = vec4(_4144, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4208 = fa_tex_fix(param_11, param_12);\n            e *= _4208;\n        }\n        vec4 _4212 = frag_color;\n        vec3 _4214 = _4212.xyz + e;\n        frag_color.x = _4214.x;\n        frag_color.y = _4214.y;\n        frag_color.z = _4214.z;\n    }\n    float param_13 = mode;\n    QuadInput _4224 = fa_quad_input(param_13);\n    vec2 _4225 = fa_fx_p;\n    vec4 _4549 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(_4225, _4224.color, _4224.world_pos, _4224.screen_uv, _4224.time, _4224.mode, _4224.custom, _4224.life);\n    QuadSurface param_15 = QuadSurface(_4549);\n    fragment(param_14, param_15);\n    _4549 = param_15.color;\n    frag_color = param_15.color;\n    if (_3916)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3928)\n    {\n        vec4 _4249 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4254 = scene_rgb(param_17);\n        vec3 _4258 = mix(_4249.xyz, _4254, vec3(color2.w));\n        frag_color.x = _4258.x;\n        frag_color.y = _4258.y;\n        frag_color.z = _4258.z;\n    }\n    if (_3948)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4281 = quad_fs_params[53].w > 0.0;\n    bool _4289;\n    if (!_4281)\n    {\n        _4289 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4289 = _4281;\n    }\n    if (_4289)\n    {\n        vec3 _4303 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4309 = dot(_4303, quad_fs_params[55].xyz);\n        bool _4313 = quad_fs_params[55].w > 0.5;\n        float _4314;\n        if (_4313)\n        {\n            _4314 = _4309;\n        }\n        else\n        {\n            _4314 = length(_4303);\n        }\n        float _4326 = _4314 - quad_fs_params[54].x;\n        if (_4326 > 0.0)\n        {\n            float _4335 = quad_fs_params[53].w * _4326;\n            float tau = _4335 * _4335;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4351;\n                if (_4313)\n                {\n                    _4351 = world_xy.y - (quad_fs_params[55].y * _4309);\n                }\n                else\n                {\n                    _4351 = quad_fs_params[56].y;\n                }\n                float _4372 = mix(_4351, world_xy.y, clamp(quad_fs_params[54].x / _4314, 0.0, 1.0));\n                float _4376 = world_xy.y - _4372;\n                float _4381 = _4372 - quad_fs_params[54].z;\n                float _4386 = world_xy.y - quad_fs_params[54].z;\n                bool _4389 = _4381 <= 0.0;\n                bool _4390 = !_4389;\n                bool _4396;\n                if (_4390)\n                {\n                    _4396 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4396 = _4389;\n                }\n                float _4397;\n                if (_4396)\n                {\n                    _4397 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4397 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4381, 80.0));\n                }\n                bool _4424;\n                if (_4390)\n                {\n                    _4424 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4424 = _4389;\n                }\n                float _4425;\n                if (_4424)\n                {\n                    _4425 = quad_fs_params[54].y * _4381;\n                }\n                else\n                {\n                    _4425 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4381, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4450 = _4386 <= 0.0;\n                bool _4457;\n                if (!_4450)\n                {\n                    _4457 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4457 = _4450;\n                }\n                float _4458;\n                if (_4457)\n                {\n                    _4458 = quad_fs_params[54].y * _4386;\n                }\n                else\n                {\n                    _4458 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4386, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4485;\n                if (abs(_4376) < 0.001000000047497451305389404296875)\n                {\n                    _4485 = _4397;\n                }\n                else\n                {\n                    _4485 = (_4458 - _4425) / _4376;\n                }\n                tau += (_4326 * max(_4485, 0.0));\n            }\n            vec4 _4508 = frag_color;\n            vec3 _4516 = mix(_4508.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4516.x;\n            frag_color.y = _4516.y;\n            frag_color.z = _4516.z;\n        }\n    }\n}\n\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_107",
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
            "inst_name": "_767",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 103,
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
            "inst_name": "_856",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 11) flat in float fa_fx_v;\nfloat shift;\nvec4 tint;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _176 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _181 = _176.y;\n    return vec2(_176.x, mix(_181, 1.0 - _181, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _223 = base_mode < 0.5;\n    bool _234;\n    if (!_223)\n    {\n        _234 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _234 = _223;\n    }\n    float _235;\n    if (_234)\n    {\n        _235 = shape_half.x;\n    }\n    else\n    {\n        _235 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _235);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _263 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _263.x;\n    s.color.y = _263.y;\n    s.color.z = _263.z;\n}\n\nvoid main()\n{\n    vec4 _290 = texture(tex_smp, uv);\n    vec3 param = _290.xyz;\n    float param_1 = xform.y;\n    vec3 _299 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_299, _290.w) * color;\n    float param_2 = 0.0;\n    vec4 _355 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_355);\n    fragment(param_3, param_4);\n    _355 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_107",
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
            "inst_name": "_164",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 103,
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
            "inst_name": "_260",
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
