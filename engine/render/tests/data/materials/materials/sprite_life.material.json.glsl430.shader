{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _171 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _171;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _691 = texture(tex_smp, p);\n    vec3 param = _691.xyz;\n    float param_1 = xform.y;\n    vec3 _701 = fa_tex_fix(param, param_1);\n    return vec4(_701, _691.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1958 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _1965 = textureLod(fx_gi_tex_light_smp, _1958, 0.0);\n    float _1968 = _1958.x;\n    bool _1969 = _1968 >= 0.0;\n    bool _1975;\n    if (_1969)\n    {\n        _1975 = _1958.y >= 0.0;\n    }\n    else\n    {\n        _1975 = _1969;\n    }\n    bool _1981;\n    if (_1975)\n    {\n        _1981 = _1968 <= 1.0;\n    }\n    else\n    {\n        _1981 = _1975;\n    }\n    bool _1987;\n    if (_1981)\n    {\n        _1987 = _1958.y <= 1.0;\n    }\n    else\n    {\n        _1987 = _1981;\n    }\n    bool _1994;\n    if (_1987)\n    {\n        _1994 = _1965.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _1994 = _1987;\n    }\n    vec3 _1995;\n    if (_1994)\n    {\n        _1995 = (_1965.xyz / vec3(_1965.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _1995 = vec3(0.0);\n    }\n    return _1995;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _182 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = atan(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = atan(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _544 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    vec2 c = vec2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    vec2 _576 = c;\n    vec2 _581 = clamp(_576, vec2(0.001953125), vec2(0.998046875));\n    c = _581;\n    return vec3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1932 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1932.xy, 0.0);\n    return cookie_value(param_3) * _1932.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2017 = quad_fs_params[0].y > 0.5;\n    if (_2017)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2041 = fa_tex_fix(param, param_1);\n        vec3 _2044 = (_2041 * 2.0) - vec3(1.0);\n        float _2051 = cos(params.y);\n        float _2053 = sin(params.y);\n        n = normalize(vec3((vec2(_2051, _2053) * _2044.x) + ((vec2(-_2053, _2051) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2044.y), max(_2044.z, 0.0500000007450580596923828125)));\n    }\n    bool _2086 = !_2017;\n    bool _2092;\n    if (_2086)\n    {\n        _2092 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2092 = _2086;\n    }\n    vec3 _2095;\n    if (_2092)\n    {\n        _2095 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2095 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2095;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2120;\n    if (_2092)\n    {\n        _2120 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2120 = _2092;\n    }\n    if (_2120)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2246;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2157;\n        if (!_2092)\n        {\n            _2157 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2157 = _2092;\n        }\n        if (_2157)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2183 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2183) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2202 = vec3(_2183, quad_fs_params[i * 1 + 5].z);\n            l = _2202 / vec3(max(length(_2202), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2183;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2183;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2017)\n        {\n            _2246 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2246 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2246));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2496 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2500 = uv * _2496;\n    float _2506 = _2496.x;\n    float _2508 = _2496.y;\n    float _2510 = clamp(shape_rs.x, 0.0, min(_2506, _2508));\n    vec2 _2521 = (abs(_2500) - _2496) + vec2(_2510);\n    float d = (length(max(_2521, vec2(0.0))) + min(max(_2521.x, _2521.y), 0.0)) - _2510;\n    float ax = params.y;\n    bool _2542 = params.y > 15.0;\n    if (_2542)\n    {\n        ax -= 20.0;\n    }\n    float _2553;\n    if (ax <= (-1.5))\n    {\n        _2553 = (-2.0) - ax;\n    }\n    else\n    {\n        _2553 = 0.0;\n    }\n    if (_2553 > 0.0)\n    {\n        float _2567 = _2553 * 0.5;\n        d = abs(d + _2567) - _2567;\n    }\n    float _2575 = fwidth(d);\n    float _2576 = max(_2575, 9.9999997473787516355514526367188e-05);\n    float _2586 = clamp(0.5 - (d / max(shape_rs.y, _2576)), 0.0, 1.0);\n    float _2591;\n    if (shape_rs.y > _2576)\n    {\n        _2591 = (_2586 * _2586) * (3.0 - (2.0 * _2586));\n    }\n    else\n    {\n        _2591 = _2586;\n    }\n    vec4 c = color;\n    bool _2611 = (_2553 <= 0.0) && (ax > (-0.5));\n    if (_2611)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2626 = cos(ax);\n            float _2628 = sin(ax);\n            g = ((dot(_2500, vec2(_2626, _2628)) / max((abs(_2626) * _2506) + (abs(_2628) * _2508), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2542)\n        {\n            vec4 _2671 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2671;\n            vec3 param = _2671.xyz;\n            float param_1 = xform.y;\n            vec3 _2678 = fa_tex_fix(param, param_1);\n            vec4 _3520 = c;\n            _3520.x = _2678.x;\n            _3520.y = _2678.y;\n            _3520.z = _2678.z;\n            c = _3520;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2690 = scene_rgb(param_2);\n            vec4 _2715 = mix(vec4(color.xyz * color.w, color.w), vec4(_2690 * color2.w, color2.w), vec4(g));\n            float _2717 = _2715.w;\n            vec3 _2719;\n            if (_2717 > 9.9999997473787516355514526367188e-06)\n            {\n                _2719 = _2715.xyz / vec3(_2717);\n            }\n            else\n            {\n                _2719 = color.xyz;\n            }\n            c = vec4(_2719, _2717);\n        }\n    }\n    vec4 _3529 = c;\n    _3529.w = _3529.w * _2591;\n    c = _3529;\n    if (_2611 || (shape_rs.y > 0.0))\n    {\n        float _2760 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2769 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2769 + vec3(_2760 * 0.0039215688593685626983642578125);\n            vec3 _2775 = fa_srgb_to_linear(param_4);\n            vec4 _3532 = c;\n            _3532.x = _2775.x;\n            _3532.y = _2775.y;\n            _3532.z = _2775.z;\n            c = _3532;\n        }\n        else\n        {\n            vec4 _2785 = c;\n            vec3 _2788 = _2785.xyz + vec3(_2760 * 0.0039215688593685626983642578125);\n            vec4 _3539 = _2785;\n            _3539.x = _2788.x;\n            _3539.y = _2788.y;\n            _3539.z = _2788.z;\n            c = _3539;\n        }\n        vec4 _3544 = c;\n        _3544.w = clamp(_3544.w + ((_2760 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3544.w)), 0.0, 1.0);\n        c = _3544;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2283 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2285 = texture(tex_smp, uv - _2283);\n    float _2286 = _2285.w;\n    vec4 _2296 = texture(tex_smp, uv + _2283);\n    float _2297 = _2296.w;\n    vec2 _2305 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2307 = texture(tex_smp, uv - _2305);\n    float _2308 = _2307.w;\n    vec4 _2318 = texture(tex_smp, uv + _2305);\n    float _2319 = _2318.w;\n    float _2334 = _2286 - _2297;\n    float _2337 = _2319 - _2308;\n    float _2347 = cos(params.y);\n    float _2349 = sin(params.y);\n    vec2 _2375 = ((vec2(_2347, _2349) * _2334) + ((vec2(-_2349, _2347) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2337)) / vec2(max(length(vec2(_2334, _2337)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2421 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2424 = length(_2421);\n            att = pow(clamp(1.0 - (_2424 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2421 / vec2(max(_2424, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2421;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2421;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2375, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2286, _2297), min(_2308, _2319))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _741 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _745 = _741.y;\n    return vec2(_741.x, mix(_745, 1.0 - _745, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _795);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _847 = p.x >= lo.x;\n    bool _855;\n    if (_847)\n    {\n        _855 = p.y >= lo.y;\n    }\n    else\n    {\n        _855 = _847;\n    }\n    bool _863;\n    if (_855)\n    {\n        _863 = p.x <= hi.x;\n    }\n    else\n    {\n        _863 = _855;\n    }\n    bool _871;\n    if (_863)\n    {\n        _871 = p.y <= hi.y;\n    }\n    else\n    {\n        _871 = _863;\n    }\n    return _871 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1047 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1057 = _1047 + vec3(dot(_1047, _1047.yzx + vec3(33.3300018310546875)));\n    return fract((_1057.x + _1057.y) * _1057.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1071 = floor(p);\n    vec2 _1074 = fract(p);\n    vec2 _1082 = (_1074 * _1074) * (vec2(3.0) - (_1074 * 2.0));\n    vec2 param = _1071;\n    vec2 param_1 = _1071 + vec2(1.0, 0.0);\n    float _1093 = _1082.x;\n    vec2 param_2 = _1071 + vec2(0.0, 1.0);\n    vec2 param_3 = _1071 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1093), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1093), _1082.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _880 = float((i % 3) - 1);\n    vec2 d = vec2(_880, float((i / 3) - 1));\n    bool _888 = _880 != 0.0;\n    bool _894;\n    if (_888)\n    {\n        _894 = d.y != 0.0;\n    }\n    else\n    {\n        _894 = _888;\n    }\n    if (_894 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _957;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _923 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _923;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _923) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _955 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _957 = min(m, _955);\n            }\n            else\n            {\n                _957 = max(m, _955);\n            }\n            m = _957;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _990 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _996 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _990) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_996 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1141 = int(fa_fx_v + 0.5);\n    int t = _1141;\n    int param = _1141;\n    vec4 _1145 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1150 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1155 = fa_fx_texel(param_2);\n    t += 3;\n    int _1162 = int(_1145.x + 0.5);\n    vec2 _1165 = _1155.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1170 = _1150.xy;\n    vec2 lo = _1170;\n    vec2 _1173 = _1150.zw;\n    vec2 hi = _1173;\n    if (_1145.y > 0.5)\n    {\n        vec2 _1188 = floor(((uv - _1170) / _1173) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1188;\n        vec2 _1195 = _1170 + (_1188 * _1173);\n        lo = _1195;\n        hi = _1195 + _1155.zw;\n    }\n    vec2 _1210 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1215 = _1165 * 0.00999999977648258209228515625;\n    vec2 _1216 = lo - _1215;\n    vec2 _1221 = hi + _1215;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1242 = (_1162 & 1) != 0;\n    if (_1242)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1256 = (_1162 & 2) != 0;\n    if (_1256)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1270 = (_1162 & 4) != 0;\n    if (_1270)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1281 = (_1162 & 8) != 0;\n    if (_1281)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1295 = (_1162 & 16) != 0;\n    if (_1295)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1310 = (_1162 & 32) != 0;\n    if (_1310)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1325 = (_1162 & 64) != 0;\n    if (_1325)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1344 = (_1162 & 128) != 0;\n    if (_1344)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1361 = uv.x >= _1216.x;\n    bool _1369;\n    if (_1361)\n    {\n        _1369 = uv.y >= _1216.y;\n    }\n    else\n    {\n        _1369 = _1361;\n    }\n    bool _1377;\n    if (_1369)\n    {\n        _1377 = uv.x <= _1221.x;\n    }\n    else\n    {\n        _1377 = _1369;\n    }\n    bool _1385;\n    if (_1377)\n    {\n        _1385 = uv.y <= _1221.y;\n    }\n    else\n    {\n        _1385 = _1377;\n    }\n    float _1388;\n    if (_1385)\n    {\n        _1388 = c.w;\n    }\n    else\n    {\n        _1388 = 0.0;\n    }\n    float alpha = _1388;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1216;\n    vec2 param_21 = _1221;\n    float _1405 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1162 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1165) / vec2(max(_1145.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1310)\n    {\n        float _1447 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1454 = smoothstep(_1447, _1447 + 0.0199999995529651641845703125, n);\n        float _1458 = _1447 + dis_b.x;\n        alpha *= _1454;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1478 = scene_rgb(param_23);\n        rgb = mix(rgb, _1478, vec3(((1.0 - smoothstep(_1458, _1458 + 0.0199999995529651641845703125, n)) * _1454) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1325)\n    {\n        float _1517 = ((dot(_1210 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1528 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1534 = smoothstep(_1528, _1528 + 0.0199999995529651641845703125, _1517);\n        float _1538 = _1528 + burn_c.x;\n        alpha *= _1534;\n        vec3 _1578 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1582 = scene_rgb(param_24);\n        vec3 _1585 = mix(_1578, _1582, vec3((((1.0 - smoothstep(_1538, _1538 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1517)) * _1534) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1585;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1590 = scene_rgb(param_25);\n        rgb = mix(_1585, _1590, vec3(((1.0 - smoothstep(_1538, _1538 + 0.0199999995529651641845703125, _1517)) * _1534) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1256)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1216;\n        vec2 param_28 = _1221;\n        vec2 param_29 = _1165;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1623 = scene_rgb(param_32);\n        rgb = mix(rgb, _1623, vec3((_1405 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1270)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1642 = scene_rgb(param_33);\n        rgb = mix(rgb, _1642, vec3(flash_a.w));\n    }\n    if (_1281)\n    {\n        float _1675 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1681 = 0.5 * _1675;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1699 = scene_rgb(param_34);\n        rgb = mix(rgb, _1699, vec3((1.0 - smoothstep(0.0, _1681, abs(((dot(_1210 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1675, 1.0 + _1681, shine_b.x)))) * shine_a.w));\n    }\n    float _1710 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1344)\n    {\n        vec2 _1728 = uv - (shad_b.xy * _1165);\n        vec2 param_35 = _1728;\n        vec2 param_36 = _1216;\n        vec2 param_37 = _1221;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1728 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1165);\n            vec2 param_41 = _1216;\n            vec2 param_42 = _1221;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1778 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1710;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1782 = scene_rgb(param_43);\n        acc = vec4(_1782 * _1778, _1778);\n    }\n    if (_1295)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1216;\n        vec2 param_46 = _1221;\n        vec2 param_47 = _1165;\n        float param_48 = glow_b.x;\n        float _1813 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1710;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1817 = scene_rgb(param_49);\n        acc = vec4(_1817 * _1813, _1813) + (acc * (1.0 - _1813));\n    }\n    if (_1242)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1216;\n        vec2 param_52 = _1221;\n        vec2 param_53 = _1165;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1857 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1405)) * outl_a.w) * _1710;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1861 = scene_rgb(param_56);\n        acc = vec4(_1861 * _1857, _1857) + (acc * (1.0 - _1857));\n    }\n    vec4 _1882 = acc;\n    vec4 _1886 = vec4(rgb * alpha, alpha) + (_1882 * (1.0 - alpha));\n    acc = _1886;\n    vec3 _1891;\n    if (_1886.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1891 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1891 = rgb;\n    }\n    return vec4(_1891, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2815 = params.x > 31.5;\n    if (_2815)\n    {\n        mode -= 32.0;\n    }\n    float _2823 = mode;\n    bool _2825 = _2823 > 15.5;\n    if (_2825)\n    {\n        mode -= 16.0;\n    }\n    float _2833 = mode;\n    bool _2835 = _2833 > 7.5;\n    if (_2835)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2825)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2825)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2897 = tex_color(param_5);\n                vec4 _2899 = _2897 * color;\n                vec4 param_6 = _2899;\n                float param_7 = mode;\n                float _2906 = _2899.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2906);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2906;\n                    float param_9 = mode;\n                    vec4 _2922 = frag_color;\n                    vec3 _2924 = _2922.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2924.x;\n                    frag_color.y = _2924.y;\n                    frag_color.z = _2924.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2954 = length(uv);\n                    float _2957 = fwidth(_2954);\n                    float _2958 = max(_2957, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2954) / _2958) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2954) / _2958) + 0.5, 0.0, 1.0) * clamp(((_2954 - params.y) / _2958) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _2998 = clamp(1.0 - _2954, 0.0, 1.0);\n                            cov = (_2998 * _2998) * (3.0 - (2.0 * _2998));\n                        }\n                    }\n                    vec3 _3007;\n                    if (_2825)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3007 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3007 = color.xyz;\n                    }\n                    frag_color = vec4(_3007, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3062 = fa_tex_fix(param_12, param_13);\n            e *= _3062;\n        }\n        vec4 _3066 = frag_color;\n        vec3 _3068 = _3066.xyz + e;\n        frag_color.x = _3068.x;\n        frag_color.y = _3068.y;\n        frag_color.z = _3068.z;\n    }\n    float param_14 = mode;\n    vec4 _3400 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3400);\n    fragment(param_15, param_16);\n    _3400 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2815)\n    {\n        vec4 _3101 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3106 = scene_rgb(param_18);\n        vec3 _3110 = mix(_3101.xyz, _3106, vec3(color2.w));\n        frag_color.x = _3110.x;\n        frag_color.y = _3110.y;\n        frag_color.z = _3110.z;\n    }\n    if (_2835)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3133 = quad_fs_params[53].w > 0.0;\n    bool _3140;\n    if (!_3133)\n    {\n        _3140 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3140 = _3133;\n    }\n    if (_3140)\n    {\n        vec3 _3154 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3160 = dot(_3154, quad_fs_params[55].xyz);\n        bool _3164 = quad_fs_params[55].w > 0.5;\n        float _3165;\n        if (_3164)\n        {\n            _3165 = _3160;\n        }\n        else\n        {\n            _3165 = length(_3154);\n        }\n        float _3177 = _3165 - quad_fs_params[54].x;\n        if (_3177 > 0.0)\n        {\n            float _3186 = quad_fs_params[53].w * _3177;\n            float tau = _3186 * _3186;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3202;\n                if (_3164)\n                {\n                    _3202 = world_xy.y - (quad_fs_params[55].y * _3160);\n                }\n                else\n                {\n                    _3202 = quad_fs_params[56].y;\n                }\n                float _3223 = mix(_3202, world_xy.y, clamp(quad_fs_params[54].x / _3165, 0.0, 1.0));\n                float _3227 = world_xy.y - _3223;\n                float _3232 = _3223 - quad_fs_params[54].z;\n                float _3237 = world_xy.y - quad_fs_params[54].z;\n                bool _3240 = _3232 <= 0.0;\n                bool _3241 = !_3240;\n                bool _3247;\n                if (_3241)\n                {\n                    _3247 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3247 = _3240;\n                }\n                float _3248;\n                if (_3247)\n                {\n                    _3248 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3248 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3232, 80.0));\n                }\n                bool _3275;\n                if (_3241)\n                {\n                    _3275 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3275 = _3240;\n                }\n                float _3276;\n                if (_3275)\n                {\n                    _3276 = quad_fs_params[54].y * _3232;\n                }\n                else\n                {\n                    _3276 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3232, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3301 = _3237 <= 0.0;\n                bool _3308;\n                if (!_3301)\n                {\n                    _3308 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3308 = _3301;\n                }\n                float _3309;\n                if (_3308)\n                {\n                    _3309 = quad_fs_params[54].y * _3237;\n                }\n                else\n                {\n                    _3309 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3237, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3336;\n                if (abs(_3227) < 0.001000000047497451305389404296875)\n                {\n                    _3336 = _3248;\n                }\n                else\n                {\n                    _3336 = (_3309 - _3276) / _3227;\n                }\n                tau += (_3177 * max(_3336, 0.0));\n            }\n            vec4 _3359 = frag_color;\n            vec3 _3367 = mix(_3359.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3367.x;\n            frag_color.y = _3367.y;\n            frag_color.z = _3367.z;\n        }\n    }\n}\n\n",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvoid main()\n{\n    vec4 _234 = texture(tex_smp, uv);\n    vec3 param = _234.xyz;\n    float param_1 = xform.y;\n    vec3 _245 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_245, _234.w) * color;\n    float param_2 = 0.0;\n    vec4 _301 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_301);\n    fragment(param_3, param_4);\n    _301 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
