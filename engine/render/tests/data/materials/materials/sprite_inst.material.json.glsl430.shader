{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 11) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nfloat shift;\nvec4 tint;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1432 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1442 = _1432 + vec3(dot(_1432, _1432.yzx + vec3(33.3300018310546875)));\n    return fract((_1442.x + _1442.y) * _1442.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1527 = int(fa_fx_v + 0.5);\n    int t = _1527;\n    int param = _1527;\n    vec4 _1531 = fa_fx_texel(param);\n    vec4 h0 = _1531;\n    fa_fx_glyph = _1531.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1557 = t;\n        int _1558 = _1557 + int(h0.x - 0.5);\n        t = _1558;\n        int param_2 = _1558;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1566 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1571 = fa_fx_texel(param_4);\n    t += 3;\n    int _1578 = int(h0.x + 0.5);\n    fa_fx_mask = _1578;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1571.xy;\n    vec2 cell = gcell;\n    vec2 _1592;\n    if (fa_fx_glyph)\n    {\n        _1592 = gframe.xy;\n    }\n    else\n    {\n        _1592 = _1566.xy;\n    }\n    vec2 lo = _1592;\n    vec2 _1603;\n    if (fa_fx_glyph)\n    {\n        _1603 = gframe.zw;\n    }\n    else\n    {\n        _1603 = _1566.zw;\n    }\n    vec2 hi = _1603;\n    if (h0.y > 0.5)\n    {\n        vec2 _1619 = _1566.xy;\n        vec2 _1622 = _1566.zw;\n        vec2 _1626 = floor(((uv - _1619) / _1622) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1626;\n        vec2 _1633 = _1619 + (_1626 * _1622);\n        lo = _1633;\n        hi = _1633 + _1571.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1578 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1578 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1578 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1578 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1578 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1578 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1578 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1578 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1780 = (_1578 & 256) != 0;\n    if (_1780)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1578 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1804 = (_1578 & 1024) != 0;\n    if (_1804)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1816 = (_1578 & 2048) != 0;\n    if (_1816)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1828 = (_1578 & 4096) != 0;\n    if (_1828)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1578 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1578 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1578 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1578 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1907 = (_1578 & 131072) != 0;\n    if (_1907)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1578 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1936 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1816)\n        {\n            float _1950 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1955 = (lo + hi) * 0.5;\n            p = _1955 + ((p - _1955) * vec2(1.0 / _1950, _1950));\n        }\n        if (_1907)\n        {\n            float _1975;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1975 = 1.0 - _1936.y;\n            }\n            else\n            {\n                _1975 = _1936.y;\n            }\n            float _1985 = clamp(_1975, 0.0, 1.0);\n            vec2 _4985 = p;\n            _4985.x = _4985.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1985) * _1985) * fa_fx_upp.x);\n            p = _4985;\n        }\n        if (_1804)\n        {\n            vec2 _2019 = (p - lo) / fa_fx_upp;\n            float _2024 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2028 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_2019.y * _2024) + _2028), fa_fx_wave.y * sin((_2019.x * _2024) + _2028)) * fa_fx_upp);\n        }\n        if (_1780)\n        {\n            float _2073 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2073, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2073 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4994 = p;\n                _4994.x = _4994.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4994;\n            }\n        }\n        if (_1828)\n        {\n            vec2 _2122 = (p - lo) / fa_fx_upp;\n            vec2 _2128 = (hi - lo) / fa_fx_upp;\n            vec2 _2147 = lo + ((floor((floor(_2122 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2150 = _2122.x;\n            bool _2151 = _2150 >= 0.0;\n            bool _2157;\n            if (_2151)\n            {\n                _2157 = _2122.y >= 0.0;\n            }\n            else\n            {\n                _2157 = _2151;\n            }\n            bool _2165;\n            if (_2157)\n            {\n                _2165 = _2150 <= _2128.x;\n            }\n            else\n            {\n                _2165 = _2157;\n            }\n            bool _2173;\n            if (_2165)\n            {\n                _2173 = _2122.y <= _2128.y;\n            }\n            else\n            {\n                _2173 = _2165;\n            }\n            vec2 _2175;\n            if (_2173)\n            {\n                vec2 _2181 = fa_fx_upp * 0.5;\n                _2175 = clamp(_2147, lo + _2181, hi - _2181);\n            }\n            else\n            {\n                _2175 = _2147;\n            }\n            p = _2175;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _991 = fa_linear_to_srgb(param);\n        c = _991;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _999 = fa_srgb_to_linear(param_1);\n            c = _999;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2197 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2197.x);\n    }\n    vec3 param = _2197.xyz;\n    float param_1 = xform.y;\n    vec3 _2211 = fa_tex_fix(param, param_1);\n    return vec4(_2211, _2197.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2223 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2229 = _2223.x;\n    bool _2231 = p.x >= (fa_fx_lo.x - _2229);\n    bool _2242;\n    if (_2231)\n    {\n        _2242 = p.y >= (fa_fx_lo.y - _2223.y);\n    }\n    else\n    {\n        _2242 = _2231;\n    }\n    bool _2253;\n    if (_2242)\n    {\n        _2253 = p.x <= (fa_fx_hi.x + _2229);\n    }\n    else\n    {\n        _2253 = _2242;\n    }\n    bool _2264;\n    if (_2253)\n    {\n        _2264 = p.y <= (fa_fx_hi.y + _2223.y);\n    }\n    else\n    {\n        _2264 = _2253;\n    }\n    return _2264;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1036 = fa_srgb_to_linear(param);\n        c = _1036;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2278;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2284 = fa_linear_to_srgb(param);\n            _2278 = _2284;\n        }\n        else\n        {\n            _2278 = c;\n        }\n        vec3 res = c;\n        int _2297 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2297; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2321 = fa_fx_texel(param_2);\n            vec3 param_3 = _2321.xyz;\n            vec3 _2336 = scene_rgb(param_3);\n            res = mix(res, _2336, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2278, fa_fx_texel(param_1).xyz))) * _2321.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _5010 = t;\n        _5010.w = 0.0;\n        t = _5010;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2406 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2410 = fa_fx_p - _2406;\n        vec2 param_2 = _2410;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2416 = fa_fx_p + _2406;\n        vec2 param_3 = _2416;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2410;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _5012 = tr;\n            _5012.w = 0.0;\n            tr = _5012;\n        }\n        vec2 param_5 = _2416;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _5014 = tb;\n            _5014.w = 0.0;\n            tb = _5014;\n        }\n        float _2445 = max(t.w, max(tr.w, tb.w));\n        vec3 _2466;\n        if (_2445 > 9.9999997473787516355514526367188e-06)\n        {\n            _2466 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2445);\n        }\n        else\n        {\n            _2466 = t.xyz;\n        }\n        t = vec4(_2466, _2445);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2489 = fa_fx_recolor(param_6);\n        vec4 _5025 = t;\n        _5025.x = _2489.x;\n        _5025.y = _2489.y;\n        _5025.z = _2489.z;\n        t = _5025;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1010 = texture(tex_smp, p);\n    vec3 param = _1010.xyz;\n    float param_1 = xform.y;\n    vec3 _1020 = fa_tex_fix(param, param_1);\n    return vec4(_1020, _1010.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2501;\n    if (fa_fx_v > 0.5)\n    {\n        _2501 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2501 = tex_color(param);\n    }\n    return _2501;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3325 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3332 = textureLod(fx_gi_tex_light_smp, _3325, 0.0);\n    float _3335 = _3325.x;\n    bool _3336 = _3335 >= 0.0;\n    bool _3342;\n    if (_3336)\n    {\n        _3342 = _3325.y >= 0.0;\n    }\n    else\n    {\n        _3342 = _3336;\n    }\n    bool _3348;\n    if (_3342)\n    {\n        _3348 = _3335 <= 1.0;\n    }\n    else\n    {\n        _3348 = _3342;\n    }\n    bool _3354;\n    if (_3348)\n    {\n        _3354 = _3325.y <= 1.0;\n    }\n    else\n    {\n        _3354 = _3348;\n    }\n    bool _3361;\n    if (_3354)\n    {\n        _3361 = _3332.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3361 = _3354;\n    }\n    vec3 _3362;\n    if (_3361)\n    {\n        _3362 = (_3332.xyz / vec3(_3332.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3362 = vec3(0.0);\n    }\n    return _3362;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _510 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_510.x * 255.0) + 0.5) * 256.0) + floor((_510.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _607 = floor(tt);\n    float _617 = _607 - (1024.0 * floor(_607 * 0.0009765625));\n    float _620 = _617 + 1.0;\n    float i1 = _620;\n    if (_620 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _617;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _607);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _657 = length(d);\n    float result = 1.0;\n    if (_657 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _668 = atan(d.y, d.x);\n        float a = _668;\n        float _671;\n        if (_668 < 0.0)\n        {\n            _671 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _671 = a;\n        }\n        a = _671;\n        float _681 = _671 * 162.9746551513671875;\n        float _690 = min((size * 10.0) / _657, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _715 = floor(_681 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _690));\n            float param = v;\n            float param_1 = _715 - (1024.0 * floor(_715 * 0.0009765625));\n            float _729 = shadow_texel(param, param_1) * radius;\n            if (_729 < _657)\n            {\n                sum += _729;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _760 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _657)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _778 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _784 = 1.0 - (0.800000011920928955078125 * abs(_778));\n                float param_2 = v;\n                float param_3 = _681 + (_778 * _760);\n                float param_4 = _657;\n                float param_5 = radius;\n                acc += (_784 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _784;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _531 = length(d);\n    if (_531 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _542 = atan(d.y, d.x);\n    float a = _542;\n    float _545;\n    if (_542 < 0.0)\n    {\n        _545 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _545 = a;\n    }\n    a = _545;\n    float _557 = _545 * 162.9746551513671875;\n    float _562 = min(floor(_557), 1023.0);\n    float _569 = _562 + 1.0;\n    float i1 = _569;\n    if (_569 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _562;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _531) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _531) + 0.5, 0.0, 1.0), _557 - _562);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _864 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _868 = _864.x + 0.5;\n    vec2 c = vec2(_868, 0.5 - _864.y);\n    bool _876 = _868 >= 0.0;\n    bool _882;\n    if (_876)\n    {\n        _882 = c.x <= 1.0;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y >= 0.0;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    bool _894;\n    if (_888)\n    {\n        _894 = c.y <= 1.0;\n    }\n    else\n    {\n        _894 = _888;\n    }\n    vec2 _896 = c;\n    vec2 _901 = clamp(_896, vec2(0.001953125), vec2(0.998046875));\n    c = _901;\n    return vec3(cell.x + (_901.x * cell.w), cell.y + (_901.y * cell.z), float(_894));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3299 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3299.xy, 0.0);\n    return cookie_value(param_3) * _3299.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3384 = quad_fs_params[0].y > 0.5;\n    if (_3384)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3420 = fa_tex_fix(param, param_1);\n        vec3 _3423 = (_3420 * 2.0) - vec3(1.0);\n        float _3430 = cos(params.y);\n        float _3432 = sin(params.y);\n        n = normalize(vec3((vec2(_3430, _3432) * _3423.x) + ((vec2(-_3432, _3430) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3423.y), max(_3423.z, 0.0500000007450580596923828125)));\n    }\n    bool _3465 = !_3384;\n    bool _3471;\n    if (_3465)\n    {\n        _3471 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3471 = _3465;\n    }\n    vec3 _3474;\n    if (_3471)\n    {\n        _3474 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3474 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3474;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3499;\n    if (_3471)\n    {\n        _3499 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3499 = _3471;\n    }\n    if (_3499)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3625;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3536;\n        if (!_3471)\n        {\n            _3536 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3536 = _3471;\n        }\n        if (_3536)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3562 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3562) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3581 = vec3(_3562, quad_fs_params[i * 1 + 5].z);\n            l = _3581 / vec3(max(length(_3581), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3562;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3562;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3384)\n        {\n            _3625 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3625 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3625));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3884 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3888 = uv * _3884;\n    float _3894 = _3884.x;\n    float _3896 = _3884.y;\n    float _3898 = clamp(shape_rs.x, 0.0, min(_3894, _3896));\n    vec2 _3909 = (abs(_3888) - _3884) + vec2(_3898);\n    float d = (length(max(_3909, vec2(0.0))) + min(max(_3909.x, _3909.y), 0.0)) - _3898;\n    float ax = params.y;\n    bool _3930 = params.y > 15.0;\n    if (_3930)\n    {\n        ax -= 20.0;\n    }\n    float _3941;\n    if (ax <= (-1.5))\n    {\n        _3941 = (-2.0) - ax;\n    }\n    else\n    {\n        _3941 = 0.0;\n    }\n    if (_3941 > 0.0)\n    {\n        float _3955 = _3941 * 0.5;\n        d = abs(d + _3955) - _3955;\n    }\n    float _3963 = fwidth(d);\n    float _3964 = max(_3963, 9.9999997473787516355514526367188e-05);\n    float _3974 = clamp(0.5 - (d / max(shape_rs.y, _3964)), 0.0, 1.0);\n    float _3979;\n    if (shape_rs.y > _3964)\n    {\n        _3979 = (_3974 * _3974) * (3.0 - (2.0 * _3974));\n    }\n    else\n    {\n        _3979 = _3974;\n    }\n    vec4 c = color;\n    bool _3999 = (_3941 <= 0.0) && (ax > (-0.5));\n    if (_3999)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _4013 = cos(ax);\n            float _4015 = sin(ax);\n            g = ((dot(_3888, vec2(_4013, _4015)) / max((abs(_4013) * _3894) + (abs(_4015) * _3896), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3930)\n        {\n            vec4 _4058 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4058;\n            vec3 param = _4058.xyz;\n            float param_1 = xform.y;\n            vec3 _4065 = fa_tex_fix(param, param_1);\n            vec4 _5090 = c;\n            _5090.x = _4065.x;\n            _5090.y = _4065.y;\n            _5090.z = _4065.z;\n            c = _5090;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4077 = scene_rgb(param_2);\n            vec4 _4102 = mix(vec4(color.xyz * color.w, color.w), vec4(_4077 * color2.w, color2.w), vec4(g));\n            float _4104 = _4102.w;\n            vec3 _4106;\n            if (_4104 > 9.9999997473787516355514526367188e-06)\n            {\n                _4106 = _4102.xyz / vec3(_4104);\n            }\n            else\n            {\n                _4106 = color.xyz;\n            }\n            c = vec4(_4106, _4104);\n        }\n    }\n    vec4 _5099 = c;\n    _5099.w = _5099.w * _3979;\n    c = _5099;\n    if (_3999 || (shape_rs.y > 0.0))\n    {\n        float _4151 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4160 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4160 + vec3(_4151 * 0.0039215688593685626983642578125);\n            vec3 _4166 = fa_srgb_to_linear(param_4);\n            vec4 _5102 = c;\n            _5102.x = _4166.x;\n            _5102.y = _4166.y;\n            _5102.z = _4166.z;\n            c = _5102;\n        }\n        else\n        {\n            vec4 _4176 = c;\n            vec3 _4179 = _4176.xyz + vec3(_4151 * 0.0039215688593685626983642578125);\n            vec4 _5109 = _4176;\n            _5109.x = _4179.x;\n            _5109.y = _4179.y;\n            _5109.z = _4179.z;\n            c = _5109;\n        }\n        vec4 _5114 = c;\n        _5114.w = clamp(_5114.w + ((_4151 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5114.w)), 0.0, 1.0);\n        c = _5114;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3662 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3666 = textureGrad(tex_smp, fa_fx_p - _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3667 = _3666.w;\n    vec4 _3679 = textureGrad(tex_smp, fa_fx_p + _3662, fa_fx_ddx, fa_fx_ddy);\n    float _3680 = _3679.w;\n    vec2 _3688 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3692 = textureGrad(tex_smp, fa_fx_p - _3688, fa_fx_ddx, fa_fx_ddy);\n    float _3693 = _3692.w;\n    vec4 _3705 = textureGrad(tex_smp, fa_fx_p + _3688, fa_fx_ddx, fa_fx_ddy);\n    float _3706 = _3705.w;\n    float _3721 = _3667 - _3680;\n    float _3724 = _3706 - _3693;\n    float _3734 = cos(params.y);\n    float _3736 = sin(params.y);\n    vec2 _3762 = ((vec2(_3734, _3736) * _3721) + ((vec2(-_3736, _3734) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3724)) / vec2(max(length(vec2(_3721, _3724)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3808 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3811 = length(_3808);\n            att = pow(clamp(1.0 - (_3811 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3808 / vec2(max(_3811, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3808;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3808;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3762, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3667, _3680), min(_3693, _3706))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1070 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1074 = _1070.y;\n    return vec2(_1070.x, mix(_1074, 1.0 - _1074, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1110 = base_mode < 0.5;\n    bool _1121;\n    if (!_1110)\n    {\n        _1121 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1121 = _1110;\n    }\n    float _1122;\n    if (_1121)\n    {\n        _1122 = shape_half.x;\n    }\n    else\n    {\n        _1122 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1122);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _1042 = scene_rgb(param);\n    return _1042;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _1150 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _1150.x;\n    s.color.y = _1150.y;\n    s.color.z = _1150.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1189 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1194;\n    if (fa_fx_glyph)\n    {\n        _1194 = _1189.x;\n    }\n    else\n    {\n        _1194 = _1189.w;\n    }\n    bool _1207 = p.x >= lo.x;\n    bool _1215;\n    if (_1207)\n    {\n        _1215 = p.y >= lo.y;\n    }\n    else\n    {\n        _1215 = _1207;\n    }\n    bool _1223;\n    if (_1215)\n    {\n        _1223 = p.x <= hi.x;\n    }\n    else\n    {\n        _1223 = _1215;\n    }\n    bool _1231;\n    if (_1223)\n    {\n        _1231 = p.y <= hi.y;\n    }\n    else\n    {\n        _1231 = _1223;\n    }\n    return _1231 ? _1194 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1456 = floor(p);\n    vec2 _1459 = fract(p);\n    vec2 _1468 = (_1459 * _1459) * (vec2(3.0) - (_1459 * 2.0));\n    vec2 param = _1456;\n    vec2 param_1 = _1456 + vec2(1.0, 0.0);\n    float _1479 = _1468.x;\n    vec2 param_2 = _1456 + vec2(0.0, 1.0);\n    vec2 param_3 = _1456 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1479), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1479), _1468.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1240 = float((i % 3) - 1);\n    vec2 d = vec2(_1240, float((i / 3) - 1));\n    bool _1248 = _1240 != 0.0;\n    bool _1254;\n    if (_1248)\n    {\n        _1254 = d.y != 0.0;\n    }\n    else\n    {\n        _1254 = _1248;\n    }\n    if (_1254 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1284;\n    float _1336;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1284 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1284 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1284;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1284) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1334 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1336 = min(m, _1334);\n            }\n            else\n            {\n                _1336 = max(m, _1334);\n            }\n            m = _1336;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1357 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1373 = (radius * float(k)) / _1357;\n        float _1380 = 1.0 - (float(k - 1) / _1357);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1373) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1380 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1357 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2525 = fa_fx_p - fa_fx_lo;\n    vec2 _2530 = _2525 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2534 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2535 = fa_fx_lo - _2534;\n    vec2 _2540 = fa_fx_hi + _2534;\n    bool _2546 = fa_fx_p.x >= _2535.x;\n    bool _2554;\n    if (_2546)\n    {\n        _2554 = fa_fx_p.y >= _2535.y;\n    }\n    else\n    {\n        _2554 = _2546;\n    }\n    bool _2562;\n    if (_2554)\n    {\n        _2562 = fa_fx_p.x <= _2540.x;\n    }\n    else\n    {\n        _2562 = _2554;\n    }\n    bool _2570;\n    if (_2562)\n    {\n        _2570 = fa_fx_p.y <= _2540.y;\n    }\n    else\n    {\n        _2570 = _2562;\n    }\n    bool inside = _2570;\n    bool _2572 = !_2570;\n    bool _2578;\n    if (_2572)\n    {\n        _2578 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2578 = _2572;\n    }\n    if (_2578)\n    {\n        vec2 _2585 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2585;\n        bool _2590 = fa_fx_in(param);\n        bool _2599;\n        if (!_2590)\n        {\n            vec2 param_1 = fa_fx_p + _2585;\n            _2599 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2599 = _2590;\n        }\n        inside = _2599;\n    }\n    float _2602;\n    if (inside)\n    {\n        _2602 = c.w;\n    }\n    else\n    {\n        _2602 = 0.0;\n    }\n    float alpha = _2602;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2535;\n    vec2 param_4 = _2540;\n    float _2619 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2525) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2662 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2669 = smoothstep(_2662, _2662 + 0.0199999995529651641845703125, n);\n        float _2673 = _2662 + fa_fx_dis_b.x;\n        alpha *= _2669;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2693 = scene_rgb(param_6);\n        rgb = mix(rgb, _2693, vec3(((1.0 - smoothstep(_2673, _2673 + 0.0199999995529651641845703125, n)) * _2669) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2732 = ((dot(_2530 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2743 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2749 = smoothstep(_2743, _2743 + 0.0199999995529651641845703125, _2732);\n        float _2753 = _2743 + fa_fx_burn_c.x;\n        alpha *= _2749;\n        vec3 _2793 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2797 = scene_rgb(param_7);\n        vec3 _2800 = mix(_2793, _2797, vec3((((1.0 - smoothstep(_2753, _2753 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2732)) * _2749) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2800;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2805 = scene_rgb(param_8);\n        rgb = mix(_2800, _2805, vec3(((1.0 - smoothstep(_2753, _2753 + 0.0199999995529651641845703125, _2732)) * _2749) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2826 = cos(fa_fx_grad_b.w);\n            float _2829 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2530 - vec2(0.5), vec2(_2826, _2829)) / ((abs(_2826) + abs(_2829)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2857 = scene_rgb(param_9);\n            rgb = mix(rgb, _2857, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2892 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2908 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2908 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2892))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2892), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2535;\n            vec2 param_14 = _2540;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2967 = scene_rgb(param_19);\n            rgb = mix(rgb, _2967, vec3((_2619 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2986 = scene_rgb(param_20);\n            rgb = mix(rgb, _2986, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3019 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _3024 = 0.5 * _3019;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3042 = scene_rgb(param_21);\n            rgb = mix(rgb, _3042, vec3((1.0 - smoothstep(0.0, _3024, abs(((dot(_2530 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _3019, 1.0 + _3024, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3058 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3076 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3080 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3080;\n            vec2 param_23 = _2535;\n            vec2 param_24 = _2540;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3076; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3080 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2535;\n                vec2 param_29 = _2540;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3132 = ((s / (2.0 + float(_3076))) * fa_fx_shad_a.w) * _3058;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3136 = scene_rgb(param_30);\n            acc = vec4(_3136 * _3132, _3132);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2535;\n            vec2 param_33 = _2540;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3172 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3058;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3176 = scene_rgb(param_37);\n            acc = vec4(_3176 * _3172, _3172) + (acc * (1.0 - _3172));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2535;\n            vec2 param_40 = _2540;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3221 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2619)) * fa_fx_outl_a.w) * _3058;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3225 = scene_rgb(param_45);\n            acc = vec4(_3225 * _3221, _3221) + (acc * (1.0 - _3221));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3250 = acc;\n    vec4 _3254 = vec4(rgb * alpha, alpha) + (_3250 * (1.0 - alpha));\n    acc = _3254;\n    vec3 _3258;\n    if (_3254.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3258 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3258 = rgb;\n    }\n    return vec4(_3258, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _209 = int(g0.w);\n    vec2 _225 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _230 = ivec2(_225);\n    ivec2 _241 = min((_230 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _246 = _225 - vec2(_230);\n    ivec2 _272 = ivec2((k - ((k / _209) * _209)) * int(g0.x), ((k / _209) * int(g0.y)) + int(g1.w));\n    vec4 _304 = vec4(_246.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _272 + _230, 0), texelFetch(fa_fg_tex_shadow_smp, _272 + ivec2(_241.x, _230.y), 0), _304), mix(texelFetch(fa_fg_tex_shadow_smp, _272 + ivec2(_230.x, _241.y), 0), texelFetch(fa_fg_tex_shadow_smp, _272 + _241, 0), _304), vec4(_246.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _350 = clamp(r, 0.0, g1.y);\n    float _355;\n    if (_350 < g1.x)\n    {\n        _355 = _350 / g1.x;\n    }\n    else\n    {\n        _355 = 1.0 + (((g0.z - 1.0) * log(_350 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _380 = g0.z - 1.0;\n    int _382 = int(clamp(floor(_355), 0.0, _380));\n    float _386;\n    if (_382 == 0)\n    {\n        _386 = 0.0;\n    }\n    else\n    {\n        _386 = g1.x * exp((g1.z * float(_382 - 1)) / _380);\n    }\n    float _424 = clamp((_350 - _386) / max((g1.x * exp((g1.z * float(_382)) / _380)) - _386, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_382 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _382 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _382;\n    vec2 param_7 = s;\n    vec4 _450 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _453 = _450.w;\n    float _457 = max(_453 - lo.w, 0.0);\n    float _461;\n    if (_457 > 9.9999997473787516355514526367188e-05)\n    {\n        float _465 = -_457;\n        _461 = (1.0 - exp(_465 * _424)) / (1.0 - exp(_465));\n    }\n    else\n    {\n        _461 = _424;\n    }\n    return vec4(mix(lo.xyz, _450.xyz, vec3(_461)), exp(-mix(lo.w, _453, _424)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4205 = fa_fx_v > 0.5;\n    if (_4205)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4217 = params.x > 31.5;\n    if (_4217)\n    {\n        mode -= 32.0;\n    }\n    float _4225 = mode;\n    bool _4227 = _4225 > 15.5;\n    if (_4227)\n    {\n        mode -= 16.0;\n    }\n    float _4235 = mode;\n    bool _4237 = _4235 > 7.5;\n    if (_4237)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4227)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4227)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4295 = fa_fx_color();\n                vec4 _4297 = _4295 * color;\n                vec4 param_4 = _4297;\n                float param_5 = mode;\n                float _4304 = _4297.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4304);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4304;\n                    float param_7 = mode;\n                    vec4 _4320 = frag_color;\n                    vec3 _4322 = _4320.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4322.x;\n                    frag_color.y = _4322.y;\n                    frag_color.z = _4322.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4205)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4344 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4348 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4348 * _4344.xyz, color.w * _4344.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4380 = length(uv);\n                    float _4383 = fwidth(_4380);\n                    float _4384 = max(_4383, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4380) / _4384) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4380) / _4384) + 0.5, 0.0, 1.0) * clamp(((_4380 - params.y) / _4384) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4424 = clamp(1.0 - _4380, 0.0, 1.0);\n                            cov = (_4424 * _4424) * (3.0 - (2.0 * _4424));\n                        }\n                    }\n                    vec3 _4433;\n                    if (_4227)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4433 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4433 = color.xyz;\n                    }\n                    frag_color = vec4(_4433, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4497 = fa_tex_fix(param_11, param_12);\n            e *= _4497;\n        }\n        vec4 _4501 = frag_color;\n        vec3 _4503 = _4501.xyz + e;\n        frag_color.x = _4503.x;\n        frag_color.y = _4503.y;\n        frag_color.z = _4503.z;\n    }\n    float param_13 = mode;\n    QuadInput _4513 = fa_quad_input(param_13);\n    vec2 _4514 = fa_fx_p;\n    vec4 _4915 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(_4514, _4513.color, _4513.world_pos, _4513.screen_uv, _4513.time, _4513.mode, _4513.custom, _4513.life);\n    QuadSurface param_15 = QuadSurface(_4915);\n    fragment(param_14, param_15);\n    _4915 = param_15.color;\n    frag_color = param_15.color;\n    if (_4205)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4217)\n    {\n        vec4 _4538 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4543 = scene_rgb(param_17);\n        vec3 _4547 = mix(_4538.xyz, _4543, vec3(color2.w));\n        frag_color.x = _4547.x;\n        frag_color.y = _4547.y;\n        frag_color.z = _4547.z;\n    }\n    if (_4237)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4570 = quad_fs_params[53].w > 0.0;\n    bool _4578;\n    if (!_4570)\n    {\n        _4578 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4578 = _4570;\n    }\n    if (_4578)\n    {\n        vec3 _4592 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4598 = dot(_4592, quad_fs_params[55].xyz);\n        bool _4602 = quad_fs_params[55].w > 0.5;\n        float _4603;\n        if (_4602)\n        {\n            _4603 = _4598;\n        }\n        else\n        {\n            _4603 = length(_4592);\n        }\n        float _4615 = _4603 - quad_fs_params[54].x;\n        if (_4615 > 0.0)\n        {\n            float _4624 = quad_fs_params[53].w * _4615;\n            float tau = _4624 * _4624;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4640;\n                if (_4602)\n                {\n                    _4640 = world_xy.y - (quad_fs_params[55].y * _4598);\n                }\n                else\n                {\n                    _4640 = quad_fs_params[56].y;\n                }\n                float _4661 = mix(_4640, world_xy.y, clamp(quad_fs_params[54].x / _4603, 0.0, 1.0));\n                float _4665 = world_xy.y - _4661;\n                float _4670 = _4661 - quad_fs_params[54].z;\n                float _4675 = world_xy.y - quad_fs_params[54].z;\n                bool _4678 = _4670 <= 0.0;\n                bool _4679 = !_4678;\n                bool _4685;\n                if (_4679)\n                {\n                    _4685 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4685 = _4678;\n                }\n                float _4686;\n                if (_4685)\n                {\n                    _4686 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4686 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4670, 80.0));\n                }\n                bool _4713;\n                if (_4679)\n                {\n                    _4713 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4713 = _4678;\n                }\n                float _4714;\n                if (_4713)\n                {\n                    _4714 = quad_fs_params[54].y * _4670;\n                }\n                else\n                {\n                    _4714 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4670, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4739 = _4675 <= 0.0;\n                bool _4746;\n                if (!_4739)\n                {\n                    _4746 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4746 = _4739;\n                }\n                float _4747;\n                if (_4746)\n                {\n                    _4747 = quad_fs_params[54].y * _4675;\n                }\n                else\n                {\n                    _4747 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4675, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4774;\n                if (abs(_4665) < 0.001000000047497451305389404296875)\n                {\n                    _4774 = _4686;\n                }\n                else\n                {\n                    _4774 = (_4747 - _4714) / _4665;\n                }\n                tau += (_4615 * max(_4774, 0.0));\n            }\n            vec4 _4797 = frag_color;\n            vec3 _4805 = mix(_4797.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4805.x;\n            frag_color.y = _4805.y;\n            frag_color.z = _4805.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4852 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4857;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4857 = _4852.xyz;\n        }\n        else\n        {\n            vec3 _4866;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4866 = vec3(0.0);\n            }\n            else\n            {\n                _4866 = vec3(1.0 - _4852.w);\n            }\n            _4857 = _4866;\n        }\n        vec4 _4876 = frag_color;\n        vec3 _4882 = (_4876.xyz * _4852.w) + _4857;\n        frag_color.x = _4882.x;\n        frag_color.y = _4882.y;\n        frag_color.z = _4882.z;\n    }\n}\n\n",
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
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1059",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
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
            "inst_name": "_1147",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 11) flat in float fa_fx_v;\nfloat shift;\nvec4 tint;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _114 = fa_linear_to_srgb(param);\n        c = _114;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _123 = fa_srgb_to_linear(param_1);\n            c = _123;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _176 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _181 = _176.y;\n    return vec2(_176.x, mix(_181, 1.0 - _181, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _223 = base_mode < 0.5;\n    bool _234;\n    if (!_223)\n    {\n        _234 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _234 = _223;\n    }\n    float _235;\n    if (_234)\n    {\n        _235 = shape_half.x;\n    }\n    else\n    {\n        _235 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _235);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _139 = fa_srgb_to_linear(param);\n        c = _139;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _145 = scene_rgb(param);\n    return _145;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _263 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _263.x;\n    s.color.y = _263.y;\n    s.color.z = _263.z;\n}\n\nvoid main()\n{\n    vec4 _290 = texture(tex_smp, uv);\n    vec3 param = _290.xyz;\n    float param_1 = xform.y;\n    vec3 _299 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_299, _290.w) * color;\n    float param_2 = 0.0;\n    vec4 _355 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_355);\n    fragment(param_3, param_4);\n    _355 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_164",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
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
