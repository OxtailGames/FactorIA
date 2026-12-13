{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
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
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nuniform vec4 vs_params[6];\nlayout(location = 7) in vec4 fa_inst_d0;\nlayout(location = 8) in vec4 fa_inst_d1;\nlayout(location = 9) flat out vec4 fa_inst_v0;\nlayout(location = 10) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 11) flat out float fa_fx_v;\nfloat shift;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += shift;\n}\n\nvoid main()\n{\n    vec4 param = fa_inst_d0;\n    vec4 param_1 = fa_inst_d1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n    vec3 _211 = position;\n    vec2 _212 = texcoord0;\n    vec4 _213 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param_3 = color0.xyz;\n        vec3 _119 = fa_srgb_to_linear(param_3);\n        vec4 _225 = _213;\n        _225.x = _119.x;\n        _225.y = _119.y;\n        _225.z = _119.z;\n        _213 = _225;\n    }\n    QuadVertex param_4 = QuadVertex(_211, _212, _213);\n    vertex(param_4);\n    _211 = param_4.world_pos;\n    _212 = param_4.uv;\n    _213 = param_4.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_4.world_pos, 1.0);\n    uv = param_4.uv;\n    color = param_4.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_4.world_pos.xy;\n    world_z = param_4.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _186 = mod(params0.x, 8.0);\n    bool _189 = _186 < 0.5;\n    bool _200;\n    if (!_189)\n    {\n        _200 = (_186 > 4.5) && (_186 < 6.5);\n    }\n    else\n    {\n        _200 = _189;\n    }\n    float _201;\n    if (_200)\n    {\n        _201 = shape_half0.y;\n    }\n    else\n    {\n        _201 = 0.0;\n    }\n    fa_fx_v = _201;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 11) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nfloat shift;\nvec4 tint;\nint fa_fx_mask;\nfloat fa_fx_grain;\nfloat fa_fx_time;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1104 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1114 = _1104 + vec3(dot(_1104, _1104.yzx + vec3(33.3300018310546875)));\n    return fract((_1114.x + _1114.y) * _1114.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1199 = int(fa_fx_v + 0.5);\n    int t = _1199;\n    int param = _1199;\n    vec4 _1203 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1208 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1213 = fa_fx_texel(param_2);\n    t += 3;\n    int _1220 = int(_1203.x + 0.5);\n    fa_fx_mask = _1220;\n    fa_fx_grain = _1203.z;\n    fa_fx_time = _1203.w;\n    fa_fx_upp = _1213.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1238 = _1208.xy;\n    vec2 lo = _1238;\n    vec2 _1241 = _1208.zw;\n    vec2 hi = _1241;\n    if (_1203.y > 0.5)\n    {\n        vec2 _1256 = floor(((uv - _1238) / _1241) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1256;\n        vec2 _1263 = _1238 + (_1256 * _1241);\n        lo = _1263;\n        hi = _1263 + _1213.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1220 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1220 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1220 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1220 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1220 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1220 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1220 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1220 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1410 = (_1220 & 256) != 0;\n    if (_1410)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1220 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1434 = (_1220 & 1024) != 0;\n    if (_1434)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1446 = (_1220 & 2048) != 0;\n    if (_1446)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1458 = (_1220 & 4096) != 0;\n    if (_1458)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1220 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1220 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1220 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1220 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1537 = (_1220 & 131072) != 0;\n    if (_1537)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1220 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1566 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1446)\n        {\n            float _1584 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            vec2 _1589 = (lo + hi) * 0.5;\n            p = _1589 + ((p - _1589) * vec2(1.0 / _1584, _1584));\n        }\n        if (_1537)\n        {\n            float _1609;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1609 = 1.0 - _1566.y;\n            }\n            else\n            {\n                _1609 = _1566.y;\n            }\n            float _1619 = clamp(_1609, 0.0, 1.0);\n            vec2 _4457 = p;\n            _4457.x = _4457.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1619) * _1619) * fa_fx_upp.x);\n            p = _4457;\n        }\n        if (_1434)\n        {\n            vec2 _1660 = (p - lo) / fa_fx_upp;\n            float _1665 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1671 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (vec2(fa_fx_wave.x * sin((_1660.y * _1665) + _1671), fa_fx_wave.y * sin((_1660.x * _1665) + _1671)) * fa_fx_upp);\n        }\n        if (_1410)\n        {\n            float _1716 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1723 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            vec2 param_31 = vec2(_1716, _1723);\n            vec2 param_32 = vec2(_1716 + 37.0, _1723 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                vec2 _4466 = p;\n                _4466.x = _4466.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4466;\n            }\n        }\n        if (_1458)\n        {\n            vec2 _1769 = (p - lo) / fa_fx_upp;\n            vec2 _1775 = (hi - lo) / fa_fx_upp;\n            vec2 _1794 = lo + ((floor((floor(_1769 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1797 = _1769.x;\n            bool _1798 = _1797 >= 0.0;\n            bool _1804;\n            if (_1798)\n            {\n                _1804 = _1769.y >= 0.0;\n            }\n            else\n            {\n                _1804 = _1798;\n            }\n            bool _1812;\n            if (_1804)\n            {\n                _1812 = _1797 <= _1775.x;\n            }\n            else\n            {\n                _1812 = _1804;\n            }\n            bool _1820;\n            if (_1812)\n            {\n                _1820 = _1769.y <= _1775.y;\n            }\n            else\n            {\n                _1820 = _1812;\n            }\n            vec2 _1822;\n            if (_1820)\n            {\n                vec2 _1828 = fa_fx_upp * 0.5;\n                _1822 = clamp(_1794, lo + _1828, hi - _1828);\n            }\n            else\n            {\n                _1822 = _1794;\n            }\n            p = _1822;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _696 = fa_linear_to_srgb(param);\n        c = _696;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _704 = fa_srgb_to_linear(param_1);\n            c = _704;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1844 = textureLod(tex_smp, p, 0.0);\n    vec3 param = _1844.xyz;\n    float param_1 = xform.y;\n    vec3 _1851 = fa_tex_fix(param, param_1);\n    return vec4(_1851, _1844.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1863 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1869 = _1863.x;\n    bool _1871 = p.x >= (fa_fx_lo.x - _1869);\n    bool _1882;\n    if (_1871)\n    {\n        _1882 = p.y >= (fa_fx_lo.y - _1863.y);\n    }\n    else\n    {\n        _1882 = _1871;\n    }\n    bool _1893;\n    if (_1882)\n    {\n        _1893 = p.x <= (fa_fx_hi.x + _1869);\n    }\n    else\n    {\n        _1893 = _1882;\n    }\n    bool _1904;\n    if (_1893)\n    {\n        _1904 = p.y <= (fa_fx_hi.y + _1863.y);\n    }\n    else\n    {\n        _1904 = _1893;\n    }\n    return _1904;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _741 = fa_srgb_to_linear(param);\n        c = _741;\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4480 = t;\n        _4480.w = 0.0;\n        t = _4480;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _1931 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _1935 = fa_fx_p - _1931;\n        vec2 param_2 = _1935;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _1941 = fa_fx_p + _1931;\n        vec2 param_3 = _1941;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _1935;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4482 = tr;\n            _4482.w = 0.0;\n            tr = _4482;\n        }\n        vec2 param_5 = _1941;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4484 = tb;\n            _4484.w = 0.0;\n            tb = _4484;\n        }\n        float _1970 = max(t.w, max(tr.w, tb.w));\n        vec3 _1991;\n        if (_1970 > 9.9999997473787516355514526367188e-06)\n        {\n            _1991 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_1970);\n        }\n        else\n        {\n            _1991 = t.xyz;\n        }\n        t = vec4(_1991, _1970);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2016;\n        if (xform.x > 0.5)\n        {\n            vec3 param_6 = max(t.xyz, vec3(0.0));\n            vec3 _2023 = fa_linear_to_srgb(param_6);\n            _2016 = _2023;\n        }\n        else\n        {\n            _2016 = t.xyz;\n        }\n        vec3 res = t.xyz;\n        int _2038 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2038; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2062 = fa_fx_texel(param_8);\n            vec3 param_9 = _2062.xyz;\n            vec3 _2077 = scene_rgb(param_9);\n            res = mix(res, _2077, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2016, fa_fx_texel(param_7).xyz))) * _2062.w) * fa_fx_pal_h.x));\n        }\n        vec4 _4496 = t;\n        _4496.x = res.x;\n        _4496.y = res.y;\n        _4496.z = res.z;\n        t = _4496;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        vec4 _2104 = t;\n        vec3 _2127 = ((_2104.xyz * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), _2104.xyz) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), _2104.xyz) * (1.0 - fa_fx_hue.x)));\n        vec4 _4503 = _2104;\n        _4503.x = _2127.x;\n        _4503.y = _2127.y;\n        _4503.z = _2127.z;\n        t = _4503;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _715 = texture(tex_smp, p);\n    vec3 param = _715.xyz;\n    float param_1 = xform.y;\n    vec3 _725 = fa_tex_fix(param, param_1);\n    return vec4(_725, _715.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2139;\n    if (fa_fx_v > 0.5)\n    {\n        _2139 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2139 = tex_color(param);\n    }\n    return _2139;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2958 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2965 = textureLod(fx_gi_tex_light_smp, _2958, 0.0);\n    float _2968 = _2958.x;\n    bool _2969 = _2968 >= 0.0;\n    bool _2975;\n    if (_2969)\n    {\n        _2975 = _2958.y >= 0.0;\n    }\n    else\n    {\n        _2975 = _2969;\n    }\n    bool _2981;\n    if (_2975)\n    {\n        _2981 = _2968 <= 1.0;\n    }\n    else\n    {\n        _2981 = _2975;\n    }\n    bool _2987;\n    if (_2981)\n    {\n        _2987 = _2958.y <= 1.0;\n    }\n    else\n    {\n        _2987 = _2981;\n    }\n    bool _2994;\n    if (_2987)\n    {\n        _2994 = _2965.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2994 = _2987;\n    }\n    vec3 _2995;\n    if (_2994)\n    {\n        _2995 = (_2965.xyz / vec3(_2965.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2995 = vec3(0.0);\n    }\n    return _2995;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _206 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_206.x * 255.0) + 0.5) * 256.0) + floor((_206.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _308 = floor(tt);\n    float _318 = _308 - (1024.0 * floor(_308 * 0.0009765625));\n    float _321 = _318 + 1.0;\n    float i1 = _321;\n    if (_321 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _318;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _308);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _358 = length(d);\n    float result = 1.0;\n    if (_358 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _369 = atan(d.y, d.x);\n        float a = _369;\n        float _372;\n        if (_369 < 0.0)\n        {\n            _372 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _372 = a;\n        }\n        a = _372;\n        float _382 = _372 * 162.9746551513671875;\n        float _391 = min((size * 10.0) / _358, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _417 = floor(_382 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _391));\n            float param = v;\n            float param_1 = _417 - (1024.0 * floor(_417 * 0.0009765625));\n            float _431 = shadow_texel(param, param_1) * radius;\n            if (_431 < _358)\n            {\n                sum += _431;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _463 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _358)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _481 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _487 = 1.0 - (0.800000011920928955078125 * abs(_481));\n                float param_2 = v;\n                float param_3 = _382 + (_481 * _463);\n                float param_4 = _358;\n                float param_5 = radius;\n                acc += (_487 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _487;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _230 = length(d);\n    if (_230 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _243 = atan(d.y, d.x);\n    float a = _243;\n    float _246;\n    if (_243 < 0.0)\n    {\n        _246 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _246 = a;\n    }\n    a = _246;\n    float _258 = _246 * 162.9746551513671875;\n    float _263 = min(floor(_258), 1023.0);\n    float _270 = _263 + 1.0;\n    float i1 = _270;\n    if (_270 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _263;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _230) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _230) + 0.5, 0.0, 1.0), _258 - _263);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _568 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _572 = _568.x + 0.5;\n    vec2 c = vec2(_572, 0.5 - _568.y);\n    bool _580 = _572 >= 0.0;\n    bool _586;\n    if (_580)\n    {\n        _586 = c.x <= 1.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y >= 0.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    bool _598;\n    if (_592)\n    {\n        _598 = c.y <= 1.0;\n    }\n    else\n    {\n        _598 = _592;\n    }\n    vec2 _600 = c;\n    vec2 _605 = clamp(_600, vec2(0.001953125), vec2(0.998046875));\n    c = _605;\n    return vec3(cell.x + (_605.x * cell.w), cell.y + (_605.y * cell.z), float(_598));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2932 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2932.xy, 0.0);\n    return cookie_value(param_3) * _2932.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3017 = quad_fs_params[0].y > 0.5;\n    if (_3017)\n    {\n        vec3 param = texture(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _3041 = fa_tex_fix(param, param_1);\n        vec3 _3044 = (_3041 * 2.0) - vec3(1.0);\n        float _3051 = cos(params.y);\n        float _3053 = sin(params.y);\n        n = normalize(vec3((vec2(_3051, _3053) * _3044.x) + ((vec2(-_3053, _3051) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3044.y), max(_3044.z, 0.0500000007450580596923828125)));\n    }\n    bool _3086 = !_3017;\n    bool _3092;\n    if (_3086)\n    {\n        _3092 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3092 = _3086;\n    }\n    vec3 _3095;\n    if (_3092)\n    {\n        _3095 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3095 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3095;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3120;\n    if (_3092)\n    {\n        _3120 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3120 = _3092;\n    }\n    if (_3120)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3246;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3157;\n        if (!_3092)\n        {\n            _3157 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3157 = _3092;\n        }\n        if (_3157)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3183 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3183) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3202 = vec3(_3183, quad_fs_params[i * 1 + 5].z);\n            l = _3202 / vec3(max(length(_3202), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3183;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3183;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3017)\n        {\n            _3246 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3246 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3246));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3496 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3500 = uv * _3496;\n    float _3506 = _3496.x;\n    float _3508 = _3496.y;\n    float _3510 = clamp(shape_rs.x, 0.0, min(_3506, _3508));\n    vec2 _3521 = (abs(_3500) - _3496) + vec2(_3510);\n    float d = (length(max(_3521, vec2(0.0))) + min(max(_3521.x, _3521.y), 0.0)) - _3510;\n    float ax = params.y;\n    bool _3542 = params.y > 15.0;\n    if (_3542)\n    {\n        ax -= 20.0;\n    }\n    float _3553;\n    if (ax <= (-1.5))\n    {\n        _3553 = (-2.0) - ax;\n    }\n    else\n    {\n        _3553 = 0.0;\n    }\n    if (_3553 > 0.0)\n    {\n        float _3567 = _3553 * 0.5;\n        d = abs(d + _3567) - _3567;\n    }\n    float _3575 = fwidth(d);\n    float _3576 = max(_3575, 9.9999997473787516355514526367188e-05);\n    float _3586 = clamp(0.5 - (d / max(shape_rs.y, _3576)), 0.0, 1.0);\n    float _3591;\n    if (shape_rs.y > _3576)\n    {\n        _3591 = (_3586 * _3586) * (3.0 - (2.0 * _3586));\n    }\n    else\n    {\n        _3591 = _3586;\n    }\n    vec4 c = color;\n    bool _3611 = (_3553 <= 0.0) && (ax > (-0.5));\n    if (_3611)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3625 = cos(ax);\n            float _3627 = sin(ax);\n            g = ((dot(_3500, vec2(_3625, _3627)) / max((abs(_3625) * _3506) + (abs(_3627) * _3508), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3542)\n        {\n            vec4 _3670 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3670;\n            vec3 param = _3670.xyz;\n            float param_1 = xform.y;\n            vec3 _3677 = fa_tex_fix(param, param_1);\n            vec4 _4567 = c;\n            _4567.x = _3677.x;\n            _4567.y = _3677.y;\n            _4567.z = _3677.z;\n            c = _4567;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3689 = scene_rgb(param_2);\n            vec4 _3714 = mix(vec4(color.xyz * color.w, color.w), vec4(_3689 * color2.w, color2.w), vec4(g));\n            float _3716 = _3714.w;\n            vec3 _3718;\n            if (_3716 > 9.9999997473787516355514526367188e-06)\n            {\n                _3718 = _3714.xyz / vec3(_3716);\n            }\n            else\n            {\n                _3718 = color.xyz;\n            }\n            c = vec4(_3718, _3716);\n        }\n    }\n    vec4 _4576 = c;\n    _4576.w = _4576.w * _3591;\n    c = _4576;\n    if (_3611 || (shape_rs.y > 0.0))\n    {\n        float _3759 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3768 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3768 + vec3(_3759 * 0.0039215688593685626983642578125);\n            vec3 _3774 = fa_srgb_to_linear(param_4);\n            vec4 _4579 = c;\n            _4579.x = _3774.x;\n            _4579.y = _3774.y;\n            _4579.z = _3774.z;\n            c = _4579;\n        }\n        else\n        {\n            vec4 _3784 = c;\n            vec3 _3787 = _3784.xyz + vec3(_3759 * 0.0039215688593685626983642578125);\n            vec4 _4586 = _3784;\n            _4586.x = _3787.x;\n            _4586.y = _3787.y;\n            _4586.z = _3787.z;\n            c = _4586;\n        }\n        vec4 _4591 = c;\n        _4591.w = clamp(_4591.w + ((_3759 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4591.w)), 0.0, 1.0);\n        c = _4591;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3283 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3285 = texture(tex_smp, fa_fx_p - _3283);\n    float _3286 = _3285.w;\n    vec4 _3296 = texture(tex_smp, fa_fx_p + _3283);\n    float _3297 = _3296.w;\n    vec2 _3305 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3307 = texture(tex_smp, fa_fx_p - _3305);\n    float _3308 = _3307.w;\n    vec4 _3318 = texture(tex_smp, fa_fx_p + _3305);\n    float _3319 = _3318.w;\n    float _3334 = _3286 - _3297;\n    float _3337 = _3319 - _3308;\n    float _3347 = cos(params.y);\n    float _3349 = sin(params.y);\n    vec2 _3375 = ((vec2(_3347, _3349) * _3334) + ((vec2(-_3349, _3347) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3337)) / vec2(max(length(vec2(_3334, _3337)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3421 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3424 = length(_3421);\n            att = pow(clamp(1.0 - (_3424 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3421 / vec2(max(_3424, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3421;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3421;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3375, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3286, _3297), min(_3308, _3319))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _770 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _774 = _770.y;\n    return vec2(_770.x, mix(_774, 1.0 - _774, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _812 = base_mode < 0.5;\n    bool _823;\n    if (!_812)\n    {\n        _823 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _823 = _812;\n    }\n    float _824;\n    if (_823)\n    {\n        _824 = shape_half.x;\n    }\n    else\n    {\n        _824 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _824);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _747 = scene_rgb(param);\n    return _747;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _852 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _852.x;\n    s.color.y = _852.y;\n    s.color.z = _852.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _898 = p.x >= lo.x;\n    bool _906;\n    if (_898)\n    {\n        _906 = p.y >= lo.y;\n    }\n    else\n    {\n        _906 = _898;\n    }\n    bool _914;\n    if (_906)\n    {\n        _914 = p.x <= hi.x;\n    }\n    else\n    {\n        _914 = _906;\n    }\n    bool _922;\n    if (_914)\n    {\n        _922 = p.y <= hi.y;\n    }\n    else\n    {\n        _922 = _914;\n    }\n    return _922 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1128 = floor(p);\n    vec2 _1131 = fract(p);\n    vec2 _1140 = (_1131 * _1131) * (vec2(3.0) - (_1131 * 2.0));\n    vec2 param = _1128;\n    vec2 param_1 = _1128 + vec2(1.0, 0.0);\n    float _1151 = _1140.x;\n    vec2 param_2 = _1128 + vec2(0.0, 1.0);\n    vec2 param_3 = _1128 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1151), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1151), _1140.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _931 = float((i % 3) - 1);\n    vec2 d = vec2(_931, float((i / 3) - 1));\n    bool _939 = _931 != 0.0;\n    bool _945;\n    if (_939)\n    {\n        _945 = d.y != 0.0;\n    }\n    else\n    {\n        _945 = _939;\n    }\n    if (_945 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1008;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _976 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _976;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _976) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1006 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1008 = min(m, _1006);\n            }\n            else\n            {\n                _1008 = max(m, _1006);\n            }\n            m = _1008;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1029 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1045 = (radius * float(k)) / _1029;\n        float _1052 = 1.0 - (float(k - 1) / _1029);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1045) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1052 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1029 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2163 = fa_fx_p - fa_fx_lo;\n    vec2 _2168 = _2163 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2172 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2173 = fa_fx_lo - _2172;\n    vec2 _2178 = fa_fx_hi + _2172;\n    bool _2186 = fa_fx_p.x >= _2173.x;\n    bool _2194;\n    if (_2186)\n    {\n        _2194 = fa_fx_p.y >= _2173.y;\n    }\n    else\n    {\n        _2194 = _2186;\n    }\n    bool _2202;\n    if (_2194)\n    {\n        _2202 = fa_fx_p.x <= _2178.x;\n    }\n    else\n    {\n        _2202 = _2194;\n    }\n    bool _2210;\n    if (_2202)\n    {\n        _2210 = fa_fx_p.y <= _2178.y;\n    }\n    else\n    {\n        _2210 = _2202;\n    }\n    bool inside = _2210;\n    bool _2212 = !_2210;\n    bool _2218;\n    if (_2212)\n    {\n        _2218 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2218 = _2212;\n    }\n    if (_2218)\n    {\n        vec2 _2225 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2225;\n        bool _2230 = fa_fx_in(param);\n        bool _2239;\n        if (!_2230)\n        {\n            vec2 param_1 = fa_fx_p + _2225;\n            _2239 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2239 = _2230;\n        }\n        inside = _2239;\n    }\n    float _2242;\n    if (inside)\n    {\n        _2242 = c.w;\n    }\n    else\n    {\n        _2242 = 0.0;\n    }\n    float alpha = _2242;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2173;\n    vec2 param_4 = _2178;\n    float _2259 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2163) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2302 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2309 = smoothstep(_2302, _2302 + 0.0199999995529651641845703125, n);\n        float _2313 = _2302 + fa_fx_dis_b.x;\n        alpha *= _2309;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2333 = scene_rgb(param_6);\n        rgb = mix(rgb, _2333, vec3(((1.0 - smoothstep(_2313, _2313 + 0.0199999995529651641845703125, n)) * _2309) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2372 = ((dot(_2168 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2383 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2389 = smoothstep(_2383, _2383 + 0.0199999995529651641845703125, _2372);\n        float _2393 = _2383 + fa_fx_burn_c.x;\n        alpha *= _2389;\n        vec3 _2432 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2436 = scene_rgb(param_7);\n        vec3 _2439 = mix(_2432, _2436, vec3((((1.0 - smoothstep(_2393, _2393 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2372)) * _2389) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2439;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2444 = scene_rgb(param_8);\n        rgb = mix(_2439, _2444, vec3(((1.0 - smoothstep(_2393, _2393 + 0.0199999995529651641845703125, _2372)) * _2389) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2461 = cos(fa_fx_grad_b.w);\n        float _2464 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2168 - vec2(0.5), vec2(_2461, _2464)) / ((abs(_2461) + abs(_2464)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2492 = scene_rgb(param_9);\n        rgb = mix(rgb, _2492, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2529 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        vec2 param_10 = vec2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2548 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2548 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2529))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2529), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2173;\n        vec2 param_14 = _2178;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2607 = scene_rgb(param_19);\n        rgb = mix(rgb, _2607, vec3((_2259 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2626 = scene_rgb(param_20);\n        rgb = mix(rgb, _2626, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2659 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2665 = 0.5 * _2659;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2683 = scene_rgb(param_21);\n        rgb = mix(rgb, _2683, vec3((1.0 - smoothstep(0.0, _2665, abs(((dot(_2168 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2659, 1.0 + _2665, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2694 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2713 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2717 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2717;\n        vec2 param_23 = _2173;\n        vec2 param_24 = _2178;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2713; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2717 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2173;\n            vec2 param_29 = _2178;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2769 = ((s / (2.0 + float(_2713))) * fa_fx_shad_a.w) * _2694;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2773 = scene_rgb(param_30);\n        acc = vec4(_2773 * _2769, _2769);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2173;\n        vec2 param_33 = _2178;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2809 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2694;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2813 = scene_rgb(param_37);\n        acc = vec4(_2813 * _2809, _2809) + (acc * (1.0 - _2809));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2173;\n        vec2 param_40 = _2178;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2858 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2259)) * fa_fx_outl_a.w) * _2694;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2862 = scene_rgb(param_45);\n        acc = vec4(_2862 * _2858, _2858) + (acc * (1.0 - _2858));\n    }\n    vec4 _2883 = acc;\n    vec4 _2887 = vec4(rgb * alpha, alpha) + (_2883 * (1.0 - alpha));\n    acc = _2887;\n    vec3 _2891;\n    if (_2887.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2891 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2891 = rgb;\n    }\n    return vec4(_2891, acc.w);\n}\n\nvoid main()\n{\n    bool _3809 = fa_fx_v > 0.5;\n    if (_3809)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3821 = params.x > 31.5;\n    if (_3821)\n    {\n        mode -= 32.0;\n    }\n    float _3829 = mode;\n    bool _3831 = _3829 > 15.5;\n    if (_3831)\n    {\n        mode -= 16.0;\n    }\n    float _3839 = mode;\n    bool _3841 = _3839 > 7.5;\n    if (_3841)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3831)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3831)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3899 = fa_fx_color();\n                vec4 _3901 = _3899 * color;\n                vec4 param_4 = _3901;\n                float param_5 = mode;\n                float _3908 = _3901.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3908);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _3908;\n                    float param_7 = mode;\n                    vec4 _3924 = frag_color;\n                    vec3 _3926 = _3924.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3926.x;\n                    frag_color.y = _3926.y;\n                    frag_color.z = _3926.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3956 = length(uv);\n                    float _3959 = fwidth(_3956);\n                    float _3960 = max(_3959, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3956) / _3960) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3956) / _3960) + 0.5, 0.0, 1.0) * clamp(((_3956 - params.y) / _3960) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4000 = clamp(1.0 - _3956, 0.0, 1.0);\n                            cov = (_4000 * _4000) * (3.0 - (2.0 * _4000));\n                        }\n                    }\n                    vec3 _4009;\n                    if (_3831)\n                    {\n                        vec4 param_8 = color;\n                        float param_9 = 5.0;\n                        _4009 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _4009 = color.xyz;\n                    }\n                    frag_color = vec4(_4009, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_10 = texture(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_11 = quad_fs_params[59].w - 2.0;\n            vec3 _4064 = fa_tex_fix(param_10, param_11);\n            e *= _4064;\n        }\n        vec4 _4068 = frag_color;\n        vec3 _4070 = _4068.xyz + e;\n        frag_color.x = _4070.x;\n        frag_color.y = _4070.y;\n        frag_color.z = _4070.z;\n    }\n    float param_12 = mode;\n    QuadInput _4080 = fa_quad_input(param_12);\n    vec2 _4081 = fa_fx_p;\n    vec4 _4405 = frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput(_4081, _4080.color, _4080.world_pos, _4080.screen_uv, _4080.time, _4080.mode, _4080.custom, _4080.life);\n    QuadSurface param_14 = QuadSurface(_4405);\n    fragment(param_13, param_14);\n    _4405 = param_14.color;\n    frag_color = param_14.color;\n    if (_3809)\n    {\n        vec4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3821)\n    {\n        vec4 _4105 = frag_color;\n        vec3 param_16 = color2.xyz;\n        vec3 _4110 = scene_rgb(param_16);\n        vec3 _4114 = mix(_4105.xyz, _4110, vec3(color2.w));\n        frag_color.x = _4114.x;\n        frag_color.y = _4114.y;\n        frag_color.z = _4114.z;\n    }\n    if (_3841)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4137 = quad_fs_params[53].w > 0.0;\n    bool _4145;\n    if (!_4137)\n    {\n        _4145 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4145 = _4137;\n    }\n    if (_4145)\n    {\n        vec3 _4159 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4165 = dot(_4159, quad_fs_params[55].xyz);\n        bool _4169 = quad_fs_params[55].w > 0.5;\n        float _4170;\n        if (_4169)\n        {\n            _4170 = _4165;\n        }\n        else\n        {\n            _4170 = length(_4159);\n        }\n        float _4182 = _4170 - quad_fs_params[54].x;\n        if (_4182 > 0.0)\n        {\n            float _4191 = quad_fs_params[53].w * _4182;\n            float tau = _4191 * _4191;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4207;\n                if (_4169)\n                {\n                    _4207 = world_xy.y - (quad_fs_params[55].y * _4165);\n                }\n                else\n                {\n                    _4207 = quad_fs_params[56].y;\n                }\n                float _4228 = mix(_4207, world_xy.y, clamp(quad_fs_params[54].x / _4170, 0.0, 1.0));\n                float _4232 = world_xy.y - _4228;\n                float _4237 = _4228 - quad_fs_params[54].z;\n                float _4242 = world_xy.y - quad_fs_params[54].z;\n                bool _4245 = _4237 <= 0.0;\n                bool _4246 = !_4245;\n                bool _4252;\n                if (_4246)\n                {\n                    _4252 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4252 = _4245;\n                }\n                float _4253;\n                if (_4252)\n                {\n                    _4253 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4253 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4237, 80.0));\n                }\n                bool _4280;\n                if (_4246)\n                {\n                    _4280 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4280 = _4245;\n                }\n                float _4281;\n                if (_4280)\n                {\n                    _4281 = quad_fs_params[54].y * _4237;\n                }\n                else\n                {\n                    _4281 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4237, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4306 = _4242 <= 0.0;\n                bool _4313;\n                if (!_4306)\n                {\n                    _4313 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4313 = _4306;\n                }\n                float _4314;\n                if (_4313)\n                {\n                    _4314 = quad_fs_params[54].y * _4242;\n                }\n                else\n                {\n                    _4314 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4242, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4341;\n                if (abs(_4232) < 0.001000000047497451305389404296875)\n                {\n                    _4341 = _4253;\n                }\n                else\n                {\n                    _4341 = (_4314 - _4281) / _4232;\n                }\n                tau += (_4182 * max(_4341, 0.0));\n            }\n            vec4 _4364 = frag_color;\n            vec3 _4372 = mix(_4364.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4372.x;\n            frag_color.y = _4372.y;\n            frag_color.z = _4372.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_764",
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
            "inst_name": "_849",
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
