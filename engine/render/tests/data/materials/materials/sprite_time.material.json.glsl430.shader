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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _691 = texture(tex_smp, p);\n    vec3 param = _691.xyz;\n    float param_1 = xform.y;\n    vec3 _701 = fa_tex_fix(param, param_1);\n    return vec4(_701, _691.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1961 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _1968 = textureLod(fx_gi_tex_light_smp, _1961, 0.0);\n    float _1971 = _1961.x;\n    bool _1972 = _1971 >= 0.0;\n    bool _1978;\n    if (_1972)\n    {\n        _1978 = _1961.y >= 0.0;\n    }\n    else\n    {\n        _1978 = _1972;\n    }\n    bool _1984;\n    if (_1978)\n    {\n        _1984 = _1971 <= 1.0;\n    }\n    else\n    {\n        _1984 = _1978;\n    }\n    bool _1990;\n    if (_1984)\n    {\n        _1990 = _1961.y <= 1.0;\n    }\n    else\n    {\n        _1990 = _1984;\n    }\n    bool _1997;\n    if (_1990)\n    {\n        _1997 = _1968.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _1997 = _1990;\n    }\n    vec3 _1998;\n    if (_1997)\n    {\n        _1998 = (_1968.xyz / vec3(_1968.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _1998 = vec3(0.0);\n    }\n    return _1998;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _182 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = atan(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = atan(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _544 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    vec2 c = vec2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    vec2 _576 = c;\n    vec2 _581 = clamp(_576, vec2(0.001953125), vec2(0.998046875));\n    c = _581;\n    return vec3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1935 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1935.xy, 0.0);\n    return cookie_value(param_3) * _1935.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2020 = quad_fs_params[0].y > 0.5;\n    if (_2020)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2044 = fa_tex_fix(param, param_1);\n        vec3 _2047 = (_2044 * 2.0) - vec3(1.0);\n        float _2054 = cos(params.y);\n        float _2056 = sin(params.y);\n        n = normalize(vec3((vec2(_2054, _2056) * _2047.x) + ((vec2(-_2056, _2054) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2047.y), max(_2047.z, 0.0500000007450580596923828125)));\n    }\n    bool _2089 = !_2020;\n    bool _2095;\n    if (_2089)\n    {\n        _2095 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2095 = _2089;\n    }\n    vec3 _2098;\n    if (_2095)\n    {\n        _2098 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2098 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2098;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2123;\n    if (_2095)\n    {\n        _2123 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2123 = _2095;\n    }\n    if (_2123)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2249;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2160;\n        if (!_2095)\n        {\n            _2160 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2160 = _2095;\n        }\n        if (_2160)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2186 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2186) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2205 = vec3(_2186, quad_fs_params[i * 1 + 5].z);\n            l = _2205 / vec3(max(length(_2205), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2186;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2186;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2020)\n        {\n            _2249 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2249 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2249));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2499 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2503 = uv * _2499;\n    float _2509 = _2499.x;\n    float _2511 = _2499.y;\n    float _2513 = clamp(shape_rs.x, 0.0, min(_2509, _2511));\n    vec2 _2524 = (abs(_2503) - _2499) + vec2(_2513);\n    float d = (length(max(_2524, vec2(0.0))) + min(max(_2524.x, _2524.y), 0.0)) - _2513;\n    float ax = params.y;\n    bool _2545 = params.y > 15.0;\n    if (_2545)\n    {\n        ax -= 20.0;\n    }\n    float _2556;\n    if (ax <= (-1.5))\n    {\n        _2556 = (-2.0) - ax;\n    }\n    else\n    {\n        _2556 = 0.0;\n    }\n    if (_2556 > 0.0)\n    {\n        float _2570 = _2556 * 0.5;\n        d = abs(d + _2570) - _2570;\n    }\n    float _2578 = fwidth(d);\n    float _2579 = max(_2578, 9.9999997473787516355514526367188e-05);\n    float _2589 = clamp(0.5 - (d / max(shape_rs.y, _2579)), 0.0, 1.0);\n    float _2594;\n    if (shape_rs.y > _2579)\n    {\n        _2594 = (_2589 * _2589) * (3.0 - (2.0 * _2589));\n    }\n    else\n    {\n        _2594 = _2589;\n    }\n    vec4 c = color;\n    bool _2614 = (_2556 <= 0.0) && (ax > (-0.5));\n    if (_2614)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2629 = cos(ax);\n            float _2631 = sin(ax);\n            g = ((dot(_2503, vec2(_2629, _2631)) / max((abs(_2629) * _2509) + (abs(_2631) * _2511), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2545)\n        {\n            vec4 _2674 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2674;\n            vec3 param = _2674.xyz;\n            float param_1 = xform.y;\n            vec3 _2681 = fa_tex_fix(param, param_1);\n            vec4 _3523 = c;\n            _3523.x = _2681.x;\n            _3523.y = _2681.y;\n            _3523.z = _2681.z;\n            c = _3523;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2693 = scene_rgb(param_2);\n            vec4 _2718 = mix(vec4(color.xyz * color.w, color.w), vec4(_2693 * color2.w, color2.w), vec4(g));\n            float _2720 = _2718.w;\n            vec3 _2722;\n            if (_2720 > 9.9999997473787516355514526367188e-06)\n            {\n                _2722 = _2718.xyz / vec3(_2720);\n            }\n            else\n            {\n                _2722 = color.xyz;\n            }\n            c = vec4(_2722, _2720);\n        }\n    }\n    vec4 _3532 = c;\n    _3532.w = _3532.w * _2594;\n    c = _3532;\n    if (_2614 || (shape_rs.y > 0.0))\n    {\n        float _2763 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2772 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2772 + vec3(_2763 * 0.0039215688593685626983642578125);\n            vec3 _2778 = fa_srgb_to_linear(param_4);\n            vec4 _3535 = c;\n            _3535.x = _2778.x;\n            _3535.y = _2778.y;\n            _3535.z = _2778.z;\n            c = _3535;\n        }\n        else\n        {\n            vec4 _2788 = c;\n            vec3 _2791 = _2788.xyz + vec3(_2763 * 0.0039215688593685626983642578125);\n            vec4 _3542 = _2788;\n            _3542.x = _2791.x;\n            _3542.y = _2791.y;\n            _3542.z = _2791.z;\n            c = _3542;\n        }\n        vec4 _3547 = c;\n        _3547.w = clamp(_3547.w + ((_2763 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3547.w)), 0.0, 1.0);\n        c = _3547;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2286 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2288 = texture(tex_smp, uv - _2286);\n    float _2289 = _2288.w;\n    vec4 _2299 = texture(tex_smp, uv + _2286);\n    float _2300 = _2299.w;\n    vec2 _2308 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2310 = texture(tex_smp, uv - _2308);\n    float _2311 = _2310.w;\n    vec4 _2321 = texture(tex_smp, uv + _2308);\n    float _2322 = _2321.w;\n    float _2337 = _2289 - _2300;\n    float _2340 = _2322 - _2311;\n    float _2350 = cos(params.y);\n    float _2352 = sin(params.y);\n    vec2 _2378 = ((vec2(_2350, _2352) * _2337) + ((vec2(-_2352, _2350) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2340)) / vec2(max(length(vec2(_2337, _2340)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2424 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2427 = length(_2424);\n            att = pow(clamp(1.0 - (_2427 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2424 / vec2(max(_2427, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2424;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2424;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2378, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2289, _2300), min(_2311, _2322))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _741 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _745 = _741.y;\n    return vec2(_741.x, mix(_745, 1.0 - _745, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _795);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25, 0.0, 1.0);\n    s.color.y = 0.0;\n    s.color.z = 0.0;\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _850 = p.x >= lo.x;\n    bool _858;\n    if (_850)\n    {\n        _858 = p.y >= lo.y;\n    }\n    else\n    {\n        _858 = _850;\n    }\n    bool _866;\n    if (_858)\n    {\n        _866 = p.x <= hi.x;\n    }\n    else\n    {\n        _866 = _858;\n    }\n    bool _874;\n    if (_866)\n    {\n        _874 = p.y <= hi.y;\n    }\n    else\n    {\n        _874 = _866;\n    }\n    return _874 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1050 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1060 = _1050 + vec3(dot(_1050, _1050.yzx + vec3(33.3300018310546875)));\n    return fract((_1060.x + _1060.y) * _1060.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1074 = floor(p);\n    vec2 _1077 = fract(p);\n    vec2 _1085 = (_1077 * _1077) * (vec2(3.0) - (_1077 * 2.0));\n    vec2 param = _1074;\n    vec2 param_1 = _1074 + vec2(1.0, 0.0);\n    float _1096 = _1085.x;\n    vec2 param_2 = _1074 + vec2(0.0, 1.0);\n    vec2 param_3 = _1074 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1096), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1096), _1085.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _883 = float((i % 3) - 1);\n    vec2 d = vec2(_883, float((i / 3) - 1));\n    bool _891 = _883 != 0.0;\n    bool _897;\n    if (_891)\n    {\n        _897 = d.y != 0.0;\n    }\n    else\n    {\n        _897 = _891;\n    }\n    if (_897 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _960;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _926 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _926;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _926) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _958 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _960 = min(m, _958);\n            }\n            else\n            {\n                _960 = max(m, _958);\n            }\n            m = _960;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _993 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _999 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _993) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_999 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1144 = int(fa_fx_v + 0.5);\n    int t = _1144;\n    int param = _1144;\n    vec4 _1148 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1153 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1158 = fa_fx_texel(param_2);\n    t += 3;\n    int _1165 = int(_1148.x + 0.5);\n    vec2 _1168 = _1158.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1173 = _1153.xy;\n    vec2 lo = _1173;\n    vec2 _1176 = _1153.zw;\n    vec2 hi = _1176;\n    if (_1148.y > 0.5)\n    {\n        vec2 _1191 = floor(((uv - _1173) / _1176) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1191;\n        vec2 _1198 = _1173 + (_1191 * _1176);\n        lo = _1198;\n        hi = _1198 + _1158.zw;\n    }\n    vec2 _1213 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1218 = _1168 * 0.00999999977648258209228515625;\n    vec2 _1219 = lo - _1218;\n    vec2 _1224 = hi + _1218;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1245 = (_1165 & 1) != 0;\n    if (_1245)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1259 = (_1165 & 2) != 0;\n    if (_1259)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1273 = (_1165 & 4) != 0;\n    if (_1273)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1284 = (_1165 & 8) != 0;\n    if (_1284)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1298 = (_1165 & 16) != 0;\n    if (_1298)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1313 = (_1165 & 32) != 0;\n    if (_1313)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1328 = (_1165 & 64) != 0;\n    if (_1328)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1347 = (_1165 & 128) != 0;\n    if (_1347)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1364 = uv.x >= _1219.x;\n    bool _1372;\n    if (_1364)\n    {\n        _1372 = uv.y >= _1219.y;\n    }\n    else\n    {\n        _1372 = _1364;\n    }\n    bool _1380;\n    if (_1372)\n    {\n        _1380 = uv.x <= _1224.x;\n    }\n    else\n    {\n        _1380 = _1372;\n    }\n    bool _1388;\n    if (_1380)\n    {\n        _1388 = uv.y <= _1224.y;\n    }\n    else\n    {\n        _1388 = _1380;\n    }\n    float _1391;\n    if (_1388)\n    {\n        _1391 = c.w;\n    }\n    else\n    {\n        _1391 = 0.0;\n    }\n    float alpha = _1391;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1219;\n    vec2 param_21 = _1224;\n    float _1408 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1165 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1168) / vec2(max(_1148.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1313)\n    {\n        float _1450 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1457 = smoothstep(_1450, _1450 + 0.0199999995529651641845703125, n);\n        float _1461 = _1450 + dis_b.x;\n        alpha *= _1457;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1481 = scene_rgb(param_23);\n        rgb = mix(rgb, _1481, vec3(((1.0 - smoothstep(_1461, _1461 + 0.0199999995529651641845703125, n)) * _1457) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1328)\n    {\n        float _1520 = ((dot(_1213 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1531 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1537 = smoothstep(_1531, _1531 + 0.0199999995529651641845703125, _1520);\n        float _1541 = _1531 + burn_c.x;\n        alpha *= _1537;\n        vec3 _1581 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1585 = scene_rgb(param_24);\n        vec3 _1588 = mix(_1581, _1585, vec3((((1.0 - smoothstep(_1541, _1541 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1520)) * _1537) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1588;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1593 = scene_rgb(param_25);\n        rgb = mix(_1588, _1593, vec3(((1.0 - smoothstep(_1541, _1541 + 0.0199999995529651641845703125, _1520)) * _1537) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1259)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1219;\n        vec2 param_28 = _1224;\n        vec2 param_29 = _1168;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1626 = scene_rgb(param_32);\n        rgb = mix(rgb, _1626, vec3((_1408 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1273)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1645 = scene_rgb(param_33);\n        rgb = mix(rgb, _1645, vec3(flash_a.w));\n    }\n    if (_1284)\n    {\n        float _1678 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1684 = 0.5 * _1678;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1702 = scene_rgb(param_34);\n        rgb = mix(rgb, _1702, vec3((1.0 - smoothstep(0.0, _1684, abs(((dot(_1213 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1678, 1.0 + _1684, shine_b.x)))) * shine_a.w));\n    }\n    float _1713 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1347)\n    {\n        vec2 _1731 = uv - (shad_b.xy * _1168);\n        vec2 param_35 = _1731;\n        vec2 param_36 = _1219;\n        vec2 param_37 = _1224;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1731 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1168);\n            vec2 param_41 = _1219;\n            vec2 param_42 = _1224;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1781 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1713;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1785 = scene_rgb(param_43);\n        acc = vec4(_1785 * _1781, _1781);\n    }\n    if (_1298)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1219;\n        vec2 param_46 = _1224;\n        vec2 param_47 = _1168;\n        float param_48 = glow_b.x;\n        float _1816 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1713;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1820 = scene_rgb(param_49);\n        acc = vec4(_1820 * _1816, _1816) + (acc * (1.0 - _1816));\n    }\n    if (_1245)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1219;\n        vec2 param_52 = _1224;\n        vec2 param_53 = _1168;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1860 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1408)) * outl_a.w) * _1713;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1864 = scene_rgb(param_56);\n        acc = vec4(_1864 * _1860, _1860) + (acc * (1.0 - _1860));\n    }\n    vec4 _1885 = acc;\n    vec4 _1889 = vec4(rgb * alpha, alpha) + (_1885 * (1.0 - alpha));\n    acc = _1889;\n    vec3 _1894;\n    if (_1889.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1894 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1894 = rgb;\n    }\n    return vec4(_1894, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2818 = params.x > 31.5;\n    if (_2818)\n    {\n        mode -= 32.0;\n    }\n    float _2826 = mode;\n    bool _2828 = _2826 > 15.5;\n    if (_2828)\n    {\n        mode -= 16.0;\n    }\n    float _2836 = mode;\n    bool _2838 = _2836 > 7.5;\n    if (_2838)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2828)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2828)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2900 = tex_color(param_5);\n                vec4 _2902 = _2900 * color;\n                vec4 param_6 = _2902;\n                float param_7 = mode;\n                float _2909 = _2902.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2909);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2909;\n                    float param_9 = mode;\n                    vec4 _2925 = frag_color;\n                    vec3 _2927 = _2925.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2927.x;\n                    frag_color.y = _2927.y;\n                    frag_color.z = _2927.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2957 = length(uv);\n                    float _2960 = fwidth(_2957);\n                    float _2961 = max(_2960, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2957) / _2961) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2957) / _2961) + 0.5, 0.0, 1.0) * clamp(((_2957 - params.y) / _2961) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3001 = clamp(1.0 - _2957, 0.0, 1.0);\n                            cov = (_3001 * _3001) * (3.0 - (2.0 * _3001));\n                        }\n                    }\n                    vec3 _3010;\n                    if (_2828)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3010 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3010 = color.xyz;\n                    }\n                    frag_color = vec4(_3010, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3065 = fa_tex_fix(param_12, param_13);\n            e *= _3065;\n        }\n        vec4 _3069 = frag_color;\n        vec3 _3071 = _3069.xyz + e;\n        frag_color.x = _3071.x;\n        frag_color.y = _3071.y;\n        frag_color.z = _3071.z;\n    }\n    float param_14 = mode;\n    vec4 _3403 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3403);\n    fragment(param_15, param_16);\n    _3403 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2818)\n    {\n        vec4 _3104 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3109 = scene_rgb(param_18);\n        vec3 _3113 = mix(_3104.xyz, _3109, vec3(color2.w));\n        frag_color.x = _3113.x;\n        frag_color.y = _3113.y;\n        frag_color.z = _3113.z;\n    }\n    if (_2838)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3136 = quad_fs_params[53].w > 0.0;\n    bool _3143;\n    if (!_3136)\n    {\n        _3143 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3143 = _3136;\n    }\n    if (_3143)\n    {\n        vec3 _3157 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3163 = dot(_3157, quad_fs_params[55].xyz);\n        bool _3167 = quad_fs_params[55].w > 0.5;\n        float _3168;\n        if (_3167)\n        {\n            _3168 = _3163;\n        }\n        else\n        {\n            _3168 = length(_3157);\n        }\n        float _3180 = _3168 - quad_fs_params[54].x;\n        if (_3180 > 0.0)\n        {\n            float _3189 = quad_fs_params[53].w * _3180;\n            float tau = _3189 * _3189;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3205;\n                if (_3167)\n                {\n                    _3205 = world_xy.y - (quad_fs_params[55].y * _3163);\n                }\n                else\n                {\n                    _3205 = quad_fs_params[56].y;\n                }\n                float _3226 = mix(_3205, world_xy.y, clamp(quad_fs_params[54].x / _3168, 0.0, 1.0));\n                float _3230 = world_xy.y - _3226;\n                float _3235 = _3226 - quad_fs_params[54].z;\n                float _3240 = world_xy.y - quad_fs_params[54].z;\n                bool _3243 = _3235 <= 0.0;\n                bool _3244 = !_3243;\n                bool _3250;\n                if (_3244)\n                {\n                    _3250 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3250 = _3243;\n                }\n                float _3251;\n                if (_3250)\n                {\n                    _3251 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3251 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3235, 80.0));\n                }\n                bool _3278;\n                if (_3244)\n                {\n                    _3278 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3278 = _3243;\n                }\n                float _3279;\n                if (_3278)\n                {\n                    _3279 = quad_fs_params[54].y * _3235;\n                }\n                else\n                {\n                    _3279 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3235, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3304 = _3240 <= 0.0;\n                bool _3311;\n                if (!_3304)\n                {\n                    _3311 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3311 = _3304;\n                }\n                float _3312;\n                if (_3311)\n                {\n                    _3312 = quad_fs_params[54].y * _3240;\n                }\n                else\n                {\n                    _3312 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3240, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3339;\n                if (abs(_3230) < 0.001000000047497451305389404296875)\n                {\n                    _3339 = _3251;\n                }\n                else\n                {\n                    _3339 = (_3312 - _3279) / _3230;\n                }\n                tau += (_3180 * max(_3339, 0.0));\n            }\n            vec4 _3362 = frag_color;\n            vec3 _3370 = mix(_3362.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3370.x;\n            frag_color.y = _3370.y;\n            frag_color.z = _3370.z;\n        }\n    }\n}\n\n",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25, 0.0, 1.0);\n    s.color.y = 0.0;\n    s.color.z = 0.0;\n}\n\nvoid main()\n{\n    vec4 _237 = texture(tex_smp, uv);\n    vec3 param = _237.xyz;\n    float param_1 = xform.y;\n    vec3 _248 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_248, _237.w) * color;\n    float param_2 = 0.0;\n    vec4 _304 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_304);\n    fragment(param_3, param_4);\n    _304 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
