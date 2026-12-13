{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _691 = texture(tex_smp, p);\n    vec3 param = _691.xyz;\n    float param_1 = xform.y;\n    vec3 _701 = fa_tex_fix(param, param_1);\n    return vec4(_701, _691.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1969 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _1976 = textureLod(fx_gi_tex_light_smp, _1969, 0.0);\n    float _1979 = _1969.x;\n    bool _1980 = _1979 >= 0.0;\n    bool _1986;\n    if (_1980)\n    {\n        _1986 = _1969.y >= 0.0;\n    }\n    else\n    {\n        _1986 = _1980;\n    }\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1979 <= 1.0;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1998;\n    if (_1992)\n    {\n        _1998 = _1969.y <= 1.0;\n    }\n    else\n    {\n        _1998 = _1992;\n    }\n    bool _2005;\n    if (_1998)\n    {\n        _2005 = _1976.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    vec3 _2006;\n    if (_2005)\n    {\n        _2006 = (_1976.xyz / vec3(_1976.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2006 = vec3(0.0);\n    }\n    return _2006;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _182 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = atan(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = atan(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _544 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    vec2 c = vec2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    vec2 _576 = c;\n    vec2 _581 = clamp(_576, vec2(0.001953125), vec2(0.998046875));\n    c = _581;\n    return vec3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1943 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1943.xy, 0.0);\n    return cookie_value(param_3) * _1943.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2028 = quad_fs_params[0].y > 0.5;\n    if (_2028)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2052 = fa_tex_fix(param, param_1);\n        vec3 _2055 = (_2052 * 2.0) - vec3(1.0);\n        float _2062 = cos(params.y);\n        float _2064 = sin(params.y);\n        n = normalize(vec3((vec2(_2062, _2064) * _2055.x) + ((vec2(-_2064, _2062) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2055.y), max(_2055.z, 0.0500000007450580596923828125)));\n    }\n    bool _2097 = !_2028;\n    bool _2103;\n    if (_2097)\n    {\n        _2103 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2103 = _2097;\n    }\n    vec3 _2106;\n    if (_2103)\n    {\n        _2106 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2106 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2106;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2131;\n    if (_2103)\n    {\n        _2131 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2131 = _2103;\n    }\n    if (_2131)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2257;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2168;\n        if (!_2103)\n        {\n            _2168 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2168 = _2103;\n        }\n        if (_2168)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2194 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2194) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2213 = vec3(_2194, quad_fs_params[i * 1 + 5].z);\n            l = _2213 / vec3(max(length(_2213), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2194;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2194;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2028)\n        {\n            _2257 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2257 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2257));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2507 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2511 = uv * _2507;\n    float _2517 = _2507.x;\n    float _2519 = _2507.y;\n    float _2521 = clamp(shape_rs.x, 0.0, min(_2517, _2519));\n    vec2 _2532 = (abs(_2511) - _2507) + vec2(_2521);\n    float d = (length(max(_2532, vec2(0.0))) + min(max(_2532.x, _2532.y), 0.0)) - _2521;\n    float ax = params.y;\n    bool _2553 = params.y > 15.0;\n    if (_2553)\n    {\n        ax -= 20.0;\n    }\n    float _2564;\n    if (ax <= (-1.5))\n    {\n        _2564 = (-2.0) - ax;\n    }\n    else\n    {\n        _2564 = 0.0;\n    }\n    if (_2564 > 0.0)\n    {\n        float _2578 = _2564 * 0.5;\n        d = abs(d + _2578) - _2578;\n    }\n    float _2586 = fwidth(d);\n    float _2587 = max(_2586, 9.9999997473787516355514526367188e-05);\n    float _2597 = clamp(0.5 - (d / max(shape_rs.y, _2587)), 0.0, 1.0);\n    float _2602;\n    if (shape_rs.y > _2587)\n    {\n        _2602 = (_2597 * _2597) * (3.0 - (2.0 * _2597));\n    }\n    else\n    {\n        _2602 = _2597;\n    }\n    vec4 c = color;\n    bool _2622 = (_2564 <= 0.0) && (ax > (-0.5));\n    if (_2622)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2637 = cos(ax);\n            float _2639 = sin(ax);\n            g = ((dot(_2511, vec2(_2637, _2639)) / max((abs(_2637) * _2517) + (abs(_2639) * _2519), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2553)\n        {\n            vec4 _2682 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2682;\n            vec3 param = _2682.xyz;\n            float param_1 = xform.y;\n            vec3 _2689 = fa_tex_fix(param, param_1);\n            vec4 _3531 = c;\n            _3531.x = _2689.x;\n            _3531.y = _2689.y;\n            _3531.z = _2689.z;\n            c = _3531;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2701 = scene_rgb(param_2);\n            vec4 _2726 = mix(vec4(color.xyz * color.w, color.w), vec4(_2701 * color2.w, color2.w), vec4(g));\n            float _2728 = _2726.w;\n            vec3 _2730;\n            if (_2728 > 9.9999997473787516355514526367188e-06)\n            {\n                _2730 = _2726.xyz / vec3(_2728);\n            }\n            else\n            {\n                _2730 = color.xyz;\n            }\n            c = vec4(_2730, _2728);\n        }\n    }\n    vec4 _3540 = c;\n    _3540.w = _3540.w * _2602;\n    c = _3540;\n    if (_2622 || (shape_rs.y > 0.0))\n    {\n        float _2771 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2780 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2780 + vec3(_2771 * 0.0039215688593685626983642578125);\n            vec3 _2786 = fa_srgb_to_linear(param_4);\n            vec4 _3543 = c;\n            _3543.x = _2786.x;\n            _3543.y = _2786.y;\n            _3543.z = _2786.z;\n            c = _3543;\n        }\n        else\n        {\n            vec4 _2796 = c;\n            vec3 _2799 = _2796.xyz + vec3(_2771 * 0.0039215688593685626983642578125);\n            vec4 _3550 = _2796;\n            _3550.x = _2799.x;\n            _3550.y = _2799.y;\n            _3550.z = _2799.z;\n            c = _3550;\n        }\n        vec4 _3555 = c;\n        _3555.w = clamp(_3555.w + ((_2771 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3555.w)), 0.0, 1.0);\n        c = _3555;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2294 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2296 = texture(tex_smp, uv - _2294);\n    float _2297 = _2296.w;\n    vec4 _2307 = texture(tex_smp, uv + _2294);\n    float _2308 = _2307.w;\n    vec2 _2316 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2318 = texture(tex_smp, uv - _2316);\n    float _2319 = _2318.w;\n    vec4 _2329 = texture(tex_smp, uv + _2316);\n    float _2330 = _2329.w;\n    float _2345 = _2297 - _2308;\n    float _2348 = _2330 - _2319;\n    float _2358 = cos(params.y);\n    float _2360 = sin(params.y);\n    vec2 _2386 = ((vec2(_2358, _2360) * _2345) + ((vec2(-_2360, _2358) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2348)) / vec2(max(length(vec2(_2345, _2348)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2432 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2435 = length(_2432);\n            att = pow(clamp(1.0 - (_2435 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2432 / vec2(max(_2435, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2432;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2432;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2386, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2297, _2308), min(_2319, _2330))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _741 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _745 = _741.y;\n    return vec2(_741.x, mix(_745, 1.0 - _745, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _795);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _814 = i.screen_uv.x < fa_material[0].x;\n    bool _823;\n    if (!_814)\n    {\n        _823 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _823 = _814;\n    }\n    if (_823)\n    {\n        discard;\n    }\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _858 = p.x >= lo.x;\n    bool _866;\n    if (_858)\n    {\n        _866 = p.y >= lo.y;\n    }\n    else\n    {\n        _866 = _858;\n    }\n    bool _874;\n    if (_866)\n    {\n        _874 = p.x <= hi.x;\n    }\n    else\n    {\n        _874 = _866;\n    }\n    bool _882;\n    if (_874)\n    {\n        _882 = p.y <= hi.y;\n    }\n    else\n    {\n        _882 = _874;\n    }\n    return _882 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1058 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1068 = _1058 + vec3(dot(_1058, _1058.yzx + vec3(33.3300018310546875)));\n    return fract((_1068.x + _1068.y) * _1068.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1082 = floor(p);\n    vec2 _1085 = fract(p);\n    vec2 _1093 = (_1085 * _1085) * (vec2(3.0) - (_1085 * 2.0));\n    vec2 param = _1082;\n    vec2 param_1 = _1082 + vec2(1.0, 0.0);\n    float _1104 = _1093.x;\n    vec2 param_2 = _1082 + vec2(0.0, 1.0);\n    vec2 param_3 = _1082 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1104), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1104), _1093.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _891 = float((i % 3) - 1);\n    vec2 d = vec2(_891, float((i / 3) - 1));\n    bool _899 = _891 != 0.0;\n    bool _905;\n    if (_899)\n    {\n        _905 = d.y != 0.0;\n    }\n    else\n    {\n        _905 = _899;\n    }\n    if (_905 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _968;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _934 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _934;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _934) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _966 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _968 = min(m, _966);\n            }\n            else\n            {\n                _968 = max(m, _966);\n            }\n            m = _968;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1001 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1007 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1001) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1007 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1152 = int(fa_fx_v + 0.5);\n    int t = _1152;\n    int param = _1152;\n    vec4 _1156 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1161 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1166 = fa_fx_texel(param_2);\n    t += 3;\n    int _1173 = int(_1156.x + 0.5);\n    vec2 _1176 = _1166.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1181 = _1161.xy;\n    vec2 lo = _1181;\n    vec2 _1184 = _1161.zw;\n    vec2 hi = _1184;\n    if (_1156.y > 0.5)\n    {\n        vec2 _1199 = floor(((uv - _1181) / _1184) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1199;\n        vec2 _1206 = _1181 + (_1199 * _1184);\n        lo = _1206;\n        hi = _1206 + _1166.zw;\n    }\n    vec2 _1221 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1226 = _1176 * 0.00999999977648258209228515625;\n    vec2 _1227 = lo - _1226;\n    vec2 _1232 = hi + _1226;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1253 = (_1173 & 1) != 0;\n    if (_1253)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1267 = (_1173 & 2) != 0;\n    if (_1267)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1281 = (_1173 & 4) != 0;\n    if (_1281)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1292 = (_1173 & 8) != 0;\n    if (_1292)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1306 = (_1173 & 16) != 0;\n    if (_1306)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1321 = (_1173 & 32) != 0;\n    if (_1321)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1336 = (_1173 & 64) != 0;\n    if (_1336)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1355 = (_1173 & 128) != 0;\n    if (_1355)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1372 = uv.x >= _1227.x;\n    bool _1380;\n    if (_1372)\n    {\n        _1380 = uv.y >= _1227.y;\n    }\n    else\n    {\n        _1380 = _1372;\n    }\n    bool _1388;\n    if (_1380)\n    {\n        _1388 = uv.x <= _1232.x;\n    }\n    else\n    {\n        _1388 = _1380;\n    }\n    bool _1396;\n    if (_1388)\n    {\n        _1396 = uv.y <= _1232.y;\n    }\n    else\n    {\n        _1396 = _1388;\n    }\n    float _1399;\n    if (_1396)\n    {\n        _1399 = c.w;\n    }\n    else\n    {\n        _1399 = 0.0;\n    }\n    float alpha = _1399;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1227;\n    vec2 param_21 = _1232;\n    float _1416 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1173 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1176) / vec2(max(_1156.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1321)\n    {\n        float _1458 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1465 = smoothstep(_1458, _1458 + 0.0199999995529651641845703125, n);\n        float _1469 = _1458 + dis_b.x;\n        alpha *= _1465;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1489 = scene_rgb(param_23);\n        rgb = mix(rgb, _1489, vec3(((1.0 - smoothstep(_1469, _1469 + 0.0199999995529651641845703125, n)) * _1465) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1336)\n    {\n        float _1528 = ((dot(_1221 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1539 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1545 = smoothstep(_1539, _1539 + 0.0199999995529651641845703125, _1528);\n        float _1549 = _1539 + burn_c.x;\n        alpha *= _1545;\n        vec3 _1589 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1593 = scene_rgb(param_24);\n        vec3 _1596 = mix(_1589, _1593, vec3((((1.0 - smoothstep(_1549, _1549 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1528)) * _1545) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1596;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1601 = scene_rgb(param_25);\n        rgb = mix(_1596, _1601, vec3(((1.0 - smoothstep(_1549, _1549 + 0.0199999995529651641845703125, _1528)) * _1545) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1267)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1227;\n        vec2 param_28 = _1232;\n        vec2 param_29 = _1176;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1634 = scene_rgb(param_32);\n        rgb = mix(rgb, _1634, vec3((_1416 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1281)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1653 = scene_rgb(param_33);\n        rgb = mix(rgb, _1653, vec3(flash_a.w));\n    }\n    if (_1292)\n    {\n        float _1686 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1692 = 0.5 * _1686;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1710 = scene_rgb(param_34);\n        rgb = mix(rgb, _1710, vec3((1.0 - smoothstep(0.0, _1692, abs(((dot(_1221 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1686, 1.0 + _1692, shine_b.x)))) * shine_a.w));\n    }\n    float _1721 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1355)\n    {\n        vec2 _1739 = uv - (shad_b.xy * _1176);\n        vec2 param_35 = _1739;\n        vec2 param_36 = _1227;\n        vec2 param_37 = _1232;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1739 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1176);\n            vec2 param_41 = _1227;\n            vec2 param_42 = _1232;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1789 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1721;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1793 = scene_rgb(param_43);\n        acc = vec4(_1793 * _1789, _1789);\n    }\n    if (_1306)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1227;\n        vec2 param_46 = _1232;\n        vec2 param_47 = _1176;\n        float param_48 = glow_b.x;\n        float _1824 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1721;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1828 = scene_rgb(param_49);\n        acc = vec4(_1828 * _1824, _1824) + (acc * (1.0 - _1824));\n    }\n    if (_1253)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1227;\n        vec2 param_52 = _1232;\n        vec2 param_53 = _1176;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1868 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1416)) * outl_a.w) * _1721;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1872 = scene_rgb(param_56);\n        acc = vec4(_1872 * _1868, _1868) + (acc * (1.0 - _1868));\n    }\n    vec4 _1893 = acc;\n    vec4 _1897 = vec4(rgb * alpha, alpha) + (_1893 * (1.0 - alpha));\n    acc = _1897;\n    vec3 _1902;\n    if (_1897.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1902 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1902 = rgb;\n    }\n    return vec4(_1902, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2826 = params.x > 31.5;\n    if (_2826)\n    {\n        mode -= 32.0;\n    }\n    float _2834 = mode;\n    bool _2836 = _2834 > 15.5;\n    if (_2836)\n    {\n        mode -= 16.0;\n    }\n    float _2844 = mode;\n    bool _2846 = _2844 > 7.5;\n    if (_2846)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2836)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2836)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2908 = tex_color(param_5);\n                vec4 _2910 = _2908 * color;\n                vec4 param_6 = _2910;\n                float param_7 = mode;\n                float _2917 = _2910.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2917);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2917;\n                    float param_9 = mode;\n                    vec4 _2933 = frag_color;\n                    vec3 _2935 = _2933.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2935.x;\n                    frag_color.y = _2935.y;\n                    frag_color.z = _2935.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2965 = length(uv);\n                    float _2968 = fwidth(_2965);\n                    float _2969 = max(_2968, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2965) / _2969) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2965) / _2969) + 0.5, 0.0, 1.0) * clamp(((_2965 - params.y) / _2969) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3009 = clamp(1.0 - _2965, 0.0, 1.0);\n                            cov = (_3009 * _3009) * (3.0 - (2.0 * _3009));\n                        }\n                    }\n                    vec3 _3018;\n                    if (_2836)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3018 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3018 = color.xyz;\n                    }\n                    frag_color = vec4(_3018, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3073 = fa_tex_fix(param_12, param_13);\n            e *= _3073;\n        }\n        vec4 _3077 = frag_color;\n        vec3 _3079 = _3077.xyz + e;\n        frag_color.x = _3079.x;\n        frag_color.y = _3079.y;\n        frag_color.z = _3079.z;\n    }\n    float param_14 = mode;\n    vec4 _3411 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3411);\n    fragment(param_15, param_16);\n    _3411 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2826)\n    {\n        vec4 _3112 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3117 = scene_rgb(param_18);\n        vec3 _3121 = mix(_3112.xyz, _3117, vec3(color2.w));\n        frag_color.x = _3121.x;\n        frag_color.y = _3121.y;\n        frag_color.z = _3121.z;\n    }\n    if (_2846)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3144 = quad_fs_params[53].w > 0.0;\n    bool _3151;\n    if (!_3144)\n    {\n        _3151 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3151 = _3144;\n    }\n    if (_3151)\n    {\n        vec3 _3165 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3171 = dot(_3165, quad_fs_params[55].xyz);\n        bool _3175 = quad_fs_params[55].w > 0.5;\n        float _3176;\n        if (_3175)\n        {\n            _3176 = _3171;\n        }\n        else\n        {\n            _3176 = length(_3165);\n        }\n        float _3188 = _3176 - quad_fs_params[54].x;\n        if (_3188 > 0.0)\n        {\n            float _3197 = quad_fs_params[53].w * _3188;\n            float tau = _3197 * _3197;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3213;\n                if (_3175)\n                {\n                    _3213 = world_xy.y - (quad_fs_params[55].y * _3171);\n                }\n                else\n                {\n                    _3213 = quad_fs_params[56].y;\n                }\n                float _3234 = mix(_3213, world_xy.y, clamp(quad_fs_params[54].x / _3176, 0.0, 1.0));\n                float _3238 = world_xy.y - _3234;\n                float _3243 = _3234 - quad_fs_params[54].z;\n                float _3248 = world_xy.y - quad_fs_params[54].z;\n                bool _3251 = _3243 <= 0.0;\n                bool _3252 = !_3251;\n                bool _3258;\n                if (_3252)\n                {\n                    _3258 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3258 = _3251;\n                }\n                float _3259;\n                if (_3258)\n                {\n                    _3259 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3259 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3243, 80.0));\n                }\n                bool _3286;\n                if (_3252)\n                {\n                    _3286 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3286 = _3251;\n                }\n                float _3287;\n                if (_3286)\n                {\n                    _3287 = quad_fs_params[54].y * _3243;\n                }\n                else\n                {\n                    _3287 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3243, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3312 = _3248 <= 0.0;\n                bool _3319;\n                if (!_3312)\n                {\n                    _3319 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3319 = _3312;\n                }\n                float _3320;\n                if (_3319)\n                {\n                    _3320 = quad_fs_params[54].y * _3248;\n                }\n                else\n                {\n                    _3320 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3248, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3347;\n                if (abs(_3238) < 0.001000000047497451305389404296875)\n                {\n                    _3347 = _3259;\n                }\n                else\n                {\n                    _3347 = (_3320 - _3287) / _3238;\n                }\n                tau += (_3188 * max(_3347, 0.0));\n            }\n            vec4 _3370 = frag_color;\n            vec3 _3378 = mix(_3370.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3378.x;\n            frag_color.y = _3378.y;\n            frag_color.z = _3378.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_735",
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
            "inst_name": "_811",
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
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0,
            "glsl_name": "normal_tex_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1,
            "glsl_name": "fx_gi_tex_light_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1,
            "glsl_name": "light_tex_light_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2,
            "glsl_name": "shadow_tex_shadow_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1,
            "glsl_name": "fx_cookie_tex_light_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0,
            "glsl_name": "fx_emissive_tex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_fx_tex_fa_fx_smp"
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
