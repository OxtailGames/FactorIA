{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "glsl430",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _694 = texture(tex_smp, p);\n    vec3 param = _694.xyz;\n    float param_1 = xform.y;\n    vec3 _704 = fa_tex_fix(param, param_1);\n    return vec4(_704, _694.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1975 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _1982 = textureLod(fx_gi_tex_light_smp, _1975, 0.0);\n    float _1985 = _1975.x;\n    bool _1986 = _1985 >= 0.0;\n    bool _1992;\n    if (_1986)\n    {\n        _1992 = _1975.y >= 0.0;\n    }\n    else\n    {\n        _1992 = _1986;\n    }\n    bool _1998;\n    if (_1992)\n    {\n        _1998 = _1985 <= 1.0;\n    }\n    else\n    {\n        _1998 = _1992;\n    }\n    bool _2004;\n    if (_1998)\n    {\n        _2004 = _1975.y <= 1.0;\n    }\n    else\n    {\n        _2004 = _1998;\n    }\n    bool _2011;\n    if (_2004)\n    {\n        _2011 = _1982.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2011 = _2004;\n    }\n    vec3 _2012;\n    if (_2011)\n    {\n        _2012 = (_1982.xyz / vec3(_1982.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2012 = vec3(0.0);\n    }\n    return _2012;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _185 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_185.x * 255.0) + 0.5) * 256.0) + floor((_185.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0 * floor(_287 * 0.0009765625));\n    float _300 = _297 + 1.0;\n    float i1 = _300;\n    if (_300 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _287);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _337 = length(d);\n    float result = 1.0;\n    if (_337 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _348 = atan(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0)\n        {\n            _351 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875;\n        float _370 = min((size * 10.0) / _337, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0 * floor(_396 * 0.0009765625));\n            float _410 = shadow_texel(param, param_1) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _442 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _337)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _466 = 1.0 - (0.800000011920928955078125 * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _222 = atan(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0)\n    {\n        _225 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875;\n    float _242 = min(floor(_237), 1023.0);\n    float _249 = _242 + 1.0;\n    float i1 = _249;\n    if (_249 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _209) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _209) + 0.5, 0.0, 1.0), _237 - _242);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _547 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5;\n    vec2 c = vec2(_551, 0.5 - _547.y);\n    bool _559 = _551 >= 0.0;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    vec2 _579 = c;\n    vec2 _584 = clamp(_579, vec2(0.001953125), vec2(0.998046875));\n    c = _584;\n    return vec3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1949 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1949.xy, 0.0);\n    return cookie_value(param_3) * _1949.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2034 = quad_fs_params[0].y > 0.5;\n    if (_2034)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2058 = fa_tex_fix(param, param_1);\n        vec3 _2061 = (_2058 * 2.0) - vec3(1.0);\n        float _2068 = cos(params.y);\n        float _2070 = sin(params.y);\n        n = normalize(vec3((vec2(_2068, _2070) * _2061.x) + ((vec2(-_2070, _2068) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2061.y), max(_2061.z, 0.0500000007450580596923828125)));\n    }\n    bool _2103 = !_2034;\n    bool _2109;\n    if (_2103)\n    {\n        _2109 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2109 = _2103;\n    }\n    vec3 _2112;\n    if (_2109)\n    {\n        _2112 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2112 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2112;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2137;\n    if (_2109)\n    {\n        _2137 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2137 = _2109;\n    }\n    if (_2137)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2263;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2174;\n        if (!_2109)\n        {\n            _2174 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2174 = _2109;\n        }\n        if (_2174)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2200 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2200) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2219 = vec3(_2200, quad_fs_params[i * 1 + 5].z);\n            l = _2219 / vec3(max(length(_2219), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2200;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2200;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2034)\n        {\n            _2263 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2263 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2263));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2513 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2517 = uv * _2513;\n    float _2523 = _2513.x;\n    float _2525 = _2513.y;\n    float _2527 = clamp(shape_rs.x, 0.0, min(_2523, _2525));\n    vec2 _2538 = (abs(_2517) - _2513) + vec2(_2527);\n    float d = (length(max(_2538, vec2(0.0))) + min(max(_2538.x, _2538.y), 0.0)) - _2527;\n    float ax = params.y;\n    bool _2559 = params.y > 15.0;\n    if (_2559)\n    {\n        ax -= 20.0;\n    }\n    float _2570;\n    if (ax <= (-1.5))\n    {\n        _2570 = (-2.0) - ax;\n    }\n    else\n    {\n        _2570 = 0.0;\n    }\n    if (_2570 > 0.0)\n    {\n        float _2584 = _2570 * 0.5;\n        d = abs(d + _2584) - _2584;\n    }\n    float _2592 = fwidth(d);\n    float _2593 = max(_2592, 9.9999997473787516355514526367188e-05);\n    float _2603 = clamp(0.5 - (d / max(shape_rs.y, _2593)), 0.0, 1.0);\n    float _2608;\n    if (shape_rs.y > _2593)\n    {\n        _2608 = (_2603 * _2603) * (3.0 - (2.0 * _2603));\n    }\n    else\n    {\n        _2608 = _2603;\n    }\n    vec4 c = color;\n    bool _2628 = (_2570 <= 0.0) && (ax > (-0.5));\n    if (_2628)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2643 = cos(ax);\n            float _2645 = sin(ax);\n            g = ((dot(_2517, vec2(_2643, _2645)) / max((abs(_2643) * _2523) + (abs(_2645) * _2525), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2559)\n        {\n            vec4 _2688 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2688;\n            vec3 param = _2688.xyz;\n            float param_1 = xform.y;\n            vec3 _2695 = fa_tex_fix(param, param_1);\n            vec4 _3537 = c;\n            _3537.x = _2695.x;\n            _3537.y = _2695.y;\n            _3537.z = _2695.z;\n            c = _3537;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2707 = scene_rgb(param_2);\n            vec4 _2732 = mix(vec4(color.xyz * color.w, color.w), vec4(_2707 * color2.w, color2.w), vec4(g));\n            float _2734 = _2732.w;\n            vec3 _2736;\n            if (_2734 > 9.9999997473787516355514526367188e-06)\n            {\n                _2736 = _2732.xyz / vec3(_2734);\n            }\n            else\n            {\n                _2736 = color.xyz;\n            }\n            c = vec4(_2736, _2734);\n        }\n    }\n    vec4 _3546 = c;\n    _3546.w = _3546.w * _2608;\n    c = _3546;\n    if (_2628 || (shape_rs.y > 0.0))\n    {\n        float _2777 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2786 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2786 + vec3(_2777 * 0.0039215688593685626983642578125);\n            vec3 _2792 = fa_srgb_to_linear(param_4);\n            vec4 _3549 = c;\n            _3549.x = _2792.x;\n            _3549.y = _2792.y;\n            _3549.z = _2792.z;\n            c = _3549;\n        }\n        else\n        {\n            vec4 _2802 = c;\n            vec3 _2805 = _2802.xyz + vec3(_2777 * 0.0039215688593685626983642578125);\n            vec4 _3556 = _2802;\n            _3556.x = _2805.x;\n            _3556.y = _2805.y;\n            _3556.z = _2805.z;\n            c = _3556;\n        }\n        vec4 _3561 = c;\n        _3561.w = clamp(_3561.w + ((_2777 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3561.w)), 0.0, 1.0);\n        c = _3561;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2300 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2302 = texture(tex_smp, uv - _2300);\n    float _2303 = _2302.w;\n    vec4 _2313 = texture(tex_smp, uv + _2300);\n    float _2314 = _2313.w;\n    vec2 _2322 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2324 = texture(tex_smp, uv - _2322);\n    float _2325 = _2324.w;\n    vec4 _2335 = texture(tex_smp, uv + _2322);\n    float _2336 = _2335.w;\n    float _2351 = _2303 - _2314;\n    float _2354 = _2336 - _2325;\n    float _2364 = cos(params.y);\n    float _2366 = sin(params.y);\n    vec2 _2392 = ((vec2(_2364, _2366) * _2351) + ((vec2(-_2366, _2364) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2354)) / vec2(max(length(vec2(_2351, _2354)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2438 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2441 = length(_2438);\n            att = pow(clamp(1.0 - (_2441 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2438 / vec2(max(_2441, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2438;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2438;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2392, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2303, _2314), min(_2325, _2336))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _749 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _753 = _749.y;\n    return vec2(_749.x, mix(_753, 1.0 - _753, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _791 = base_mode < 0.5;\n    bool _802;\n    if (!_791)\n    {\n        _802 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _802 = _791;\n    }\n    float _803;\n    if (_802)\n    {\n        _803 = shape_half.x;\n    }\n    else\n    {\n        _803 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _803);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _726 = scene_rgb(param);\n    return _726;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _824 = s.color;\n    vec3 _826 = _824.xyz * fa_scene_rgb(param);\n    s.color.x = _826.x;\n    s.color.y = _826.y;\n    s.color.z = _826.z;\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _864 = p.x >= lo.x;\n    bool _872;\n    if (_864)\n    {\n        _872 = p.y >= lo.y;\n    }\n    else\n    {\n        _872 = _864;\n    }\n    bool _880;\n    if (_872)\n    {\n        _880 = p.x <= hi.x;\n    }\n    else\n    {\n        _880 = _872;\n    }\n    bool _888;\n    if (_880)\n    {\n        _888 = p.y <= hi.y;\n    }\n    else\n    {\n        _888 = _880;\n    }\n    return _888 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1064 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1074 = _1064 + vec3(dot(_1064, _1064.yzx + vec3(33.3300018310546875)));\n    return fract((_1074.x + _1074.y) * _1074.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1088 = floor(p);\n    vec2 _1091 = fract(p);\n    vec2 _1099 = (_1091 * _1091) * (vec2(3.0) - (_1091 * 2.0));\n    vec2 param = _1088;\n    vec2 param_1 = _1088 + vec2(1.0, 0.0);\n    float _1110 = _1099.x;\n    vec2 param_2 = _1088 + vec2(0.0, 1.0);\n    vec2 param_3 = _1088 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1110), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1110), _1099.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _897 = float((i % 3) - 1);\n    vec2 d = vec2(_897, float((i / 3) - 1));\n    bool _905 = _897 != 0.0;\n    bool _911;\n    if (_905)\n    {\n        _911 = d.y != 0.0;\n    }\n    else\n    {\n        _911 = _905;\n    }\n    if (_911 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _974;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _940 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _940;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _940) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _972 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _974 = min(m, _972);\n            }\n            else\n            {\n                _974 = max(m, _972);\n            }\n            m = _974;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1007 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1013 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1007) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1013 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1158 = int(fa_fx_v + 0.5);\n    int t = _1158;\n    int param = _1158;\n    vec4 _1162 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1167 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1172 = fa_fx_texel(param_2);\n    t += 3;\n    int _1179 = int(_1162.x + 0.5);\n    vec2 _1182 = _1172.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1187 = _1167.xy;\n    vec2 lo = _1187;\n    vec2 _1190 = _1167.zw;\n    vec2 hi = _1190;\n    if (_1162.y > 0.5)\n    {\n        vec2 _1205 = floor(((uv - _1187) / _1190) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1205;\n        vec2 _1212 = _1187 + (_1205 * _1190);\n        lo = _1212;\n        hi = _1212 + _1172.zw;\n    }\n    vec2 _1227 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1232 = _1182 * 0.00999999977648258209228515625;\n    vec2 _1233 = lo - _1232;\n    vec2 _1238 = hi + _1232;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1259 = (_1179 & 1) != 0;\n    if (_1259)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1273 = (_1179 & 2) != 0;\n    if (_1273)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1287 = (_1179 & 4) != 0;\n    if (_1287)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1298 = (_1179 & 8) != 0;\n    if (_1298)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1312 = (_1179 & 16) != 0;\n    if (_1312)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1327 = (_1179 & 32) != 0;\n    if (_1327)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1342 = (_1179 & 64) != 0;\n    if (_1342)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1361 = (_1179 & 128) != 0;\n    if (_1361)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1378 = uv.x >= _1233.x;\n    bool _1386;\n    if (_1378)\n    {\n        _1386 = uv.y >= _1233.y;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1394;\n    if (_1386)\n    {\n        _1394 = uv.x <= _1238.x;\n    }\n    else\n    {\n        _1394 = _1386;\n    }\n    bool _1402;\n    if (_1394)\n    {\n        _1402 = uv.y <= _1238.y;\n    }\n    else\n    {\n        _1402 = _1394;\n    }\n    float _1405;\n    if (_1402)\n    {\n        _1405 = c.w;\n    }\n    else\n    {\n        _1405 = 0.0;\n    }\n    float alpha = _1405;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1233;\n    vec2 param_21 = _1238;\n    float _1422 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1179 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1182) / vec2(max(_1162.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1327)\n    {\n        float _1464 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1471 = smoothstep(_1464, _1464 + 0.0199999995529651641845703125, n);\n        float _1475 = _1464 + dis_b.x;\n        alpha *= _1471;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1495 = scene_rgb(param_23);\n        rgb = mix(rgb, _1495, vec3(((1.0 - smoothstep(_1475, _1475 + 0.0199999995529651641845703125, n)) * _1471) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1342)\n    {\n        float _1534 = ((dot(_1227 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1545 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1551 = smoothstep(_1545, _1545 + 0.0199999995529651641845703125, _1534);\n        float _1555 = _1545 + burn_c.x;\n        alpha *= _1551;\n        vec3 _1595 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1599 = scene_rgb(param_24);\n        vec3 _1602 = mix(_1595, _1599, vec3((((1.0 - smoothstep(_1555, _1555 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1534)) * _1551) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1602;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1607 = scene_rgb(param_25);\n        rgb = mix(_1602, _1607, vec3(((1.0 - smoothstep(_1555, _1555 + 0.0199999995529651641845703125, _1534)) * _1551) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1273)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1233;\n        vec2 param_28 = _1238;\n        vec2 param_29 = _1182;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1640 = scene_rgb(param_32);\n        rgb = mix(rgb, _1640, vec3((_1422 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1287)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1659 = scene_rgb(param_33);\n        rgb = mix(rgb, _1659, vec3(flash_a.w));\n    }\n    if (_1298)\n    {\n        float _1692 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1698 = 0.5 * _1692;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1716 = scene_rgb(param_34);\n        rgb = mix(rgb, _1716, vec3((1.0 - smoothstep(0.0, _1698, abs(((dot(_1227 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1692, 1.0 + _1698, shine_b.x)))) * shine_a.w));\n    }\n    float _1727 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1361)\n    {\n        vec2 _1745 = uv - (shad_b.xy * _1182);\n        vec2 param_35 = _1745;\n        vec2 param_36 = _1233;\n        vec2 param_37 = _1238;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1745 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1182);\n            vec2 param_41 = _1233;\n            vec2 param_42 = _1238;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1795 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1727;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1799 = scene_rgb(param_43);\n        acc = vec4(_1799 * _1795, _1795);\n    }\n    if (_1312)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1233;\n        vec2 param_46 = _1238;\n        vec2 param_47 = _1182;\n        float param_48 = glow_b.x;\n        float _1830 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1727;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1834 = scene_rgb(param_49);\n        acc = vec4(_1834 * _1830, _1830) + (acc * (1.0 - _1830));\n    }\n    if (_1259)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1233;\n        vec2 param_52 = _1238;\n        vec2 param_53 = _1182;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1874 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1422)) * outl_a.w) * _1727;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1878 = scene_rgb(param_56);\n        acc = vec4(_1878 * _1874, _1874) + (acc * (1.0 - _1874));\n    }\n    vec4 _1899 = acc;\n    vec4 _1903 = vec4(rgb * alpha, alpha) + (_1899 * (1.0 - alpha));\n    acc = _1903;\n    vec3 _1908;\n    if (_1903.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1908 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1908 = rgb;\n    }\n    return vec4(_1908, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2832 = params.x > 31.5;\n    if (_2832)\n    {\n        mode -= 32.0;\n    }\n    float _2840 = mode;\n    bool _2842 = _2840 > 15.5;\n    if (_2842)\n    {\n        mode -= 16.0;\n    }\n    float _2850 = mode;\n    bool _2852 = _2850 > 7.5;\n    if (_2852)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2842)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2842)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2914 = tex_color(param_5);\n                vec4 _2916 = _2914 * color;\n                vec4 param_6 = _2916;\n                float param_7 = mode;\n                float _2923 = _2916.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2923);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2923;\n                    float param_9 = mode;\n                    vec4 _2939 = frag_color;\n                    vec3 _2941 = _2939.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2941.x;\n                    frag_color.y = _2941.y;\n                    frag_color.z = _2941.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2971 = length(uv);\n                    float _2974 = fwidth(_2971);\n                    float _2975 = max(_2974, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2971) / _2975) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2971) / _2975) + 0.5, 0.0, 1.0) * clamp(((_2971 - params.y) / _2975) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3015 = clamp(1.0 - _2971, 0.0, 1.0);\n                            cov = (_3015 * _3015) * (3.0 - (2.0 * _3015));\n                        }\n                    }\n                    vec3 _3024;\n                    if (_2842)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3024 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3024 = color.xyz;\n                    }\n                    frag_color = vec4(_3024, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3079 = fa_tex_fix(param_12, param_13);\n            e *= _3079;\n        }\n        vec4 _3083 = frag_color;\n        vec3 _3085 = _3083.xyz + e;\n        frag_color.x = _3085.x;\n        frag_color.y = _3085.y;\n        frag_color.z = _3085.z;\n    }\n    float param_14 = mode;\n    vec4 _3417 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3417);\n    fragment(param_15, param_16);\n    _3417 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2832)\n    {\n        vec4 _3118 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3123 = scene_rgb(param_18);\n        vec3 _3127 = mix(_3118.xyz, _3123, vec3(color2.w));\n        frag_color.x = _3127.x;\n        frag_color.y = _3127.y;\n        frag_color.z = _3127.z;\n    }\n    if (_2852)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3150 = quad_fs_params[53].w > 0.0;\n    bool _3157;\n    if (!_3150)\n    {\n        _3157 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3157 = _3150;\n    }\n    if (_3157)\n    {\n        vec3 _3171 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3177 = dot(_3171, quad_fs_params[55].xyz);\n        bool _3181 = quad_fs_params[55].w > 0.5;\n        float _3182;\n        if (_3181)\n        {\n            _3182 = _3177;\n        }\n        else\n        {\n            _3182 = length(_3171);\n        }\n        float _3194 = _3182 - quad_fs_params[54].x;\n        if (_3194 > 0.0)\n        {\n            float _3203 = quad_fs_params[53].w * _3194;\n            float tau = _3203 * _3203;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3219;\n                if (_3181)\n                {\n                    _3219 = world_xy.y - (quad_fs_params[55].y * _3177);\n                }\n                else\n                {\n                    _3219 = quad_fs_params[56].y;\n                }\n                float _3240 = mix(_3219, world_xy.y, clamp(quad_fs_params[54].x / _3182, 0.0, 1.0));\n                float _3244 = world_xy.y - _3240;\n                float _3249 = _3240 - quad_fs_params[54].z;\n                float _3254 = world_xy.y - quad_fs_params[54].z;\n                bool _3257 = _3249 <= 0.0;\n                bool _3258 = !_3257;\n                bool _3264;\n                if (_3258)\n                {\n                    _3264 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3264 = _3257;\n                }\n                float _3265;\n                if (_3264)\n                {\n                    _3265 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3265 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3249, 80.0));\n                }\n                bool _3292;\n                if (_3258)\n                {\n                    _3292 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3292 = _3257;\n                }\n                float _3293;\n                if (_3292)\n                {\n                    _3293 = quad_fs_params[54].y * _3249;\n                }\n                else\n                {\n                    _3293 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3249, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3318 = _3254 <= 0.0;\n                bool _3325;\n                if (!_3318)\n                {\n                    _3325 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3325 = _3318;\n                }\n                float _3326;\n                if (_3325)\n                {\n                    _3326 = quad_fs_params[54].y * _3254;\n                }\n                else\n                {\n                    _3326 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3254, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3353;\n                if (abs(_3244) < 0.001000000047497451305389404296875)\n                {\n                    _3353 = _3265;\n                }\n                else\n                {\n                    _3353 = (_3326 - _3293) / _3244;\n                }\n                tau += (_3194 * max(_3353, 0.0));\n            }\n            vec4 _3376 = frag_color;\n            vec3 _3384 = mix(_3376.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3384.x;\n            frag_color.y = _3384.y;\n            frag_color.z = _3384.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_743",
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
            "inst_name": "_817",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _164 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _169 = _164.y;\n    return vec2(_164.x, mix(_169, 1.0 - _169, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _213 = base_mode < 0.5;\n    bool _224;\n    if (!_213)\n    {\n        _224 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _224 = _213;\n    }\n    float _225;\n    if (_224)\n    {\n        _225 = shape_half.x;\n    }\n    else\n    {\n        _225 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _225);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _246 = s.color;\n    vec3 _248 = _246.xyz * fa_scene_rgb(param);\n    s.color.x = _248.x;\n    s.color.y = _248.y;\n    s.color.z = _248.z;\n}\n\nvoid main()\n{\n    vec4 _267 = texture(tex_smp, uv);\n    vec3 param = _267.xyz;\n    float param_1 = xform.y;\n    vec3 _276 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_276, _267.w) * color;\n    float param_2 = 0.0;\n    vec4 _332 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_332);\n    fragment(param_3, param_4);\n    _332 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_157",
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
            "inst_name": "_239",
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
