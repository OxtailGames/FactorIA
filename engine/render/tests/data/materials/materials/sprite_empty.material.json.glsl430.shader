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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _691 = texture(tex_smp, p);\n    vec3 param = _691.xyz;\n    float param_1 = xform.y;\n    vec3 _701 = fa_tex_fix(param, param_1);\n    return vec4(_701, _691.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1949 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _1956 = textureLod(fx_gi_tex_light_smp, _1949, 0.0);\n    float _1959 = _1949.x;\n    bool _1960 = _1959 >= 0.0;\n    bool _1966;\n    if (_1960)\n    {\n        _1966 = _1949.y >= 0.0;\n    }\n    else\n    {\n        _1966 = _1960;\n    }\n    bool _1972;\n    if (_1966)\n    {\n        _1972 = _1959 <= 1.0;\n    }\n    else\n    {\n        _1972 = _1966;\n    }\n    bool _1978;\n    if (_1972)\n    {\n        _1978 = _1949.y <= 1.0;\n    }\n    else\n    {\n        _1978 = _1972;\n    }\n    bool _1985;\n    if (_1978)\n    {\n        _1985 = _1956.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _1985 = _1978;\n    }\n    vec3 _1986;\n    if (_1985)\n    {\n        _1986 = (_1956.xyz / vec3(_1956.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _1986 = vec3(0.0);\n    }\n    return _1986;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _182 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = atan(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = atan(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _544 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    vec2 c = vec2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    vec2 _576 = c;\n    vec2 _581 = clamp(_576, vec2(0.001953125), vec2(0.998046875));\n    c = _581;\n    return vec3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1923 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1923.xy, 0.0);\n    return cookie_value(param_3) * _1923.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2008 = quad_fs_params[0].y > 0.5;\n    if (_2008)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2032 = fa_tex_fix(param, param_1);\n        vec3 _2035 = (_2032 * 2.0) - vec3(1.0);\n        float _2042 = cos(params.y);\n        float _2044 = sin(params.y);\n        n = normalize(vec3((vec2(_2042, _2044) * _2035.x) + ((vec2(-_2044, _2042) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2035.y), max(_2035.z, 0.0500000007450580596923828125)));\n    }\n    bool _2077 = !_2008;\n    bool _2083;\n    if (_2077)\n    {\n        _2083 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2083 = _2077;\n    }\n    vec3 _2086;\n    if (_2083)\n    {\n        _2086 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2086 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2086;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2111;\n    if (_2083)\n    {\n        _2111 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2111 = _2083;\n    }\n    if (_2111)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2237;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2148;\n        if (!_2083)\n        {\n            _2148 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2148 = _2083;\n        }\n        if (_2148)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2174 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2174) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2193 = vec3(_2174, quad_fs_params[i * 1 + 5].z);\n            l = _2193 / vec3(max(length(_2193), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2174;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2174;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2008)\n        {\n            _2237 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2237 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2237));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2487 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2491 = uv * _2487;\n    float _2497 = _2487.x;\n    float _2499 = _2487.y;\n    float _2501 = clamp(shape_rs.x, 0.0, min(_2497, _2499));\n    vec2 _2512 = (abs(_2491) - _2487) + vec2(_2501);\n    float d = (length(max(_2512, vec2(0.0))) + min(max(_2512.x, _2512.y), 0.0)) - _2501;\n    float ax = params.y;\n    bool _2533 = params.y > 15.0;\n    if (_2533)\n    {\n        ax -= 20.0;\n    }\n    float _2544;\n    if (ax <= (-1.5))\n    {\n        _2544 = (-2.0) - ax;\n    }\n    else\n    {\n        _2544 = 0.0;\n    }\n    if (_2544 > 0.0)\n    {\n        float _2558 = _2544 * 0.5;\n        d = abs(d + _2558) - _2558;\n    }\n    float _2566 = fwidth(d);\n    float _2567 = max(_2566, 9.9999997473787516355514526367188e-05);\n    float _2577 = clamp(0.5 - (d / max(shape_rs.y, _2567)), 0.0, 1.0);\n    float _2582;\n    if (shape_rs.y > _2567)\n    {\n        _2582 = (_2577 * _2577) * (3.0 - (2.0 * _2577));\n    }\n    else\n    {\n        _2582 = _2577;\n    }\n    vec4 c = color;\n    bool _2602 = (_2544 <= 0.0) && (ax > (-0.5));\n    if (_2602)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2617 = cos(ax);\n            float _2619 = sin(ax);\n            g = ((dot(_2491, vec2(_2617, _2619)) / max((abs(_2617) * _2497) + (abs(_2619) * _2499), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2533)\n        {\n            vec4 _2662 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2662;\n            vec3 param = _2662.xyz;\n            float param_1 = xform.y;\n            vec3 _2669 = fa_tex_fix(param, param_1);\n            vec4 _3511 = c;\n            _3511.x = _2669.x;\n            _3511.y = _2669.y;\n            _3511.z = _2669.z;\n            c = _3511;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2681 = scene_rgb(param_2);\n            vec4 _2706 = mix(vec4(color.xyz * color.w, color.w), vec4(_2681 * color2.w, color2.w), vec4(g));\n            float _2708 = _2706.w;\n            vec3 _2710;\n            if (_2708 > 9.9999997473787516355514526367188e-06)\n            {\n                _2710 = _2706.xyz / vec3(_2708);\n            }\n            else\n            {\n                _2710 = color.xyz;\n            }\n            c = vec4(_2710, _2708);\n        }\n    }\n    vec4 _3520 = c;\n    _3520.w = _3520.w * _2582;\n    c = _3520;\n    if (_2602 || (shape_rs.y > 0.0))\n    {\n        float _2751 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2760 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2760 + vec3(_2751 * 0.0039215688593685626983642578125);\n            vec3 _2766 = fa_srgb_to_linear(param_4);\n            vec4 _3523 = c;\n            _3523.x = _2766.x;\n            _3523.y = _2766.y;\n            _3523.z = _2766.z;\n            c = _3523;\n        }\n        else\n        {\n            vec4 _2776 = c;\n            vec3 _2779 = _2776.xyz + vec3(_2751 * 0.0039215688593685626983642578125);\n            vec4 _3530 = _2776;\n            _3530.x = _2779.x;\n            _3530.y = _2779.y;\n            _3530.z = _2779.z;\n            c = _3530;\n        }\n        vec4 _3535 = c;\n        _3535.w = clamp(_3535.w + ((_2751 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3535.w)), 0.0, 1.0);\n        c = _3535;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2274 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2276 = texture(tex_smp, uv - _2274);\n    float _2277 = _2276.w;\n    vec4 _2287 = texture(tex_smp, uv + _2274);\n    float _2288 = _2287.w;\n    vec2 _2296 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2298 = texture(tex_smp, uv - _2296);\n    float _2299 = _2298.w;\n    vec4 _2309 = texture(tex_smp, uv + _2296);\n    float _2310 = _2309.w;\n    float _2325 = _2277 - _2288;\n    float _2328 = _2310 - _2299;\n    float _2338 = cos(params.y);\n    float _2340 = sin(params.y);\n    vec2 _2366 = ((vec2(_2338, _2340) * _2325) + ((vec2(-_2340, _2338) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2328)) / vec2(max(length(vec2(_2325, _2328)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2412 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2415 = length(_2412);\n            att = pow(clamp(1.0 - (_2415 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2412 / vec2(max(_2415, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2412;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2412;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2366, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2277, _2288), min(_2299, _2310))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _741 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _745 = _741.y;\n    return vec2(_741.x, mix(_745, 1.0 - _745, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _795);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _838 = p.x >= lo.x;\n    bool _846;\n    if (_838)\n    {\n        _846 = p.y >= lo.y;\n    }\n    else\n    {\n        _846 = _838;\n    }\n    bool _854;\n    if (_846)\n    {\n        _854 = p.x <= hi.x;\n    }\n    else\n    {\n        _854 = _846;\n    }\n    bool _862;\n    if (_854)\n    {\n        _862 = p.y <= hi.y;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    return _862 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1038 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1048 = _1038 + vec3(dot(_1038, _1038.yzx + vec3(33.3300018310546875)));\n    return fract((_1048.x + _1048.y) * _1048.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1062 = floor(p);\n    vec2 _1065 = fract(p);\n    vec2 _1073 = (_1065 * _1065) * (vec2(3.0) - (_1065 * 2.0));\n    vec2 param = _1062;\n    vec2 param_1 = _1062 + vec2(1.0, 0.0);\n    float _1084 = _1073.x;\n    vec2 param_2 = _1062 + vec2(0.0, 1.0);\n    vec2 param_3 = _1062 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1084), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1084), _1073.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _871 = float((i % 3) - 1);\n    vec2 d = vec2(_871, float((i / 3) - 1));\n    bool _879 = _871 != 0.0;\n    bool _885;\n    if (_879)\n    {\n        _885 = d.y != 0.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    if (_885 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _948;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _914 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _914;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _914) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _946 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _948 = min(m, _946);\n            }\n            else\n            {\n                _948 = max(m, _946);\n            }\n            m = _948;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _981 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _987 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _981) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_987 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1132 = int(fa_fx_v + 0.5);\n    int t = _1132;\n    int param = _1132;\n    vec4 _1136 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1141 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1146 = fa_fx_texel(param_2);\n    t += 3;\n    int _1153 = int(_1136.x + 0.5);\n    vec2 _1156 = _1146.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1161 = _1141.xy;\n    vec2 lo = _1161;\n    vec2 _1164 = _1141.zw;\n    vec2 hi = _1164;\n    if (_1136.y > 0.5)\n    {\n        vec2 _1179 = floor(((uv - _1161) / _1164) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1179;\n        vec2 _1186 = _1161 + (_1179 * _1164);\n        lo = _1186;\n        hi = _1186 + _1146.zw;\n    }\n    vec2 _1201 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1206 = _1156 * 0.00999999977648258209228515625;\n    vec2 _1207 = lo - _1206;\n    vec2 _1212 = hi + _1206;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1233 = (_1153 & 1) != 0;\n    if (_1233)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1247 = (_1153 & 2) != 0;\n    if (_1247)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1261 = (_1153 & 4) != 0;\n    if (_1261)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1272 = (_1153 & 8) != 0;\n    if (_1272)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1286 = (_1153 & 16) != 0;\n    if (_1286)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1301 = (_1153 & 32) != 0;\n    if (_1301)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1316 = (_1153 & 64) != 0;\n    if (_1316)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1335 = (_1153 & 128) != 0;\n    if (_1335)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1352 = uv.x >= _1207.x;\n    bool _1360;\n    if (_1352)\n    {\n        _1360 = uv.y >= _1207.y;\n    }\n    else\n    {\n        _1360 = _1352;\n    }\n    bool _1368;\n    if (_1360)\n    {\n        _1368 = uv.x <= _1212.x;\n    }\n    else\n    {\n        _1368 = _1360;\n    }\n    bool _1376;\n    if (_1368)\n    {\n        _1376 = uv.y <= _1212.y;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    float _1379;\n    if (_1376)\n    {\n        _1379 = c.w;\n    }\n    else\n    {\n        _1379 = 0.0;\n    }\n    float alpha = _1379;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1207;\n    vec2 param_21 = _1212;\n    float _1396 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1153 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1156) / vec2(max(_1136.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1301)\n    {\n        float _1438 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1445 = smoothstep(_1438, _1438 + 0.0199999995529651641845703125, n);\n        float _1449 = _1438 + dis_b.x;\n        alpha *= _1445;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1469 = scene_rgb(param_23);\n        rgb = mix(rgb, _1469, vec3(((1.0 - smoothstep(_1449, _1449 + 0.0199999995529651641845703125, n)) * _1445) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1316)\n    {\n        float _1508 = ((dot(_1201 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1519 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1525 = smoothstep(_1519, _1519 + 0.0199999995529651641845703125, _1508);\n        float _1529 = _1519 + burn_c.x;\n        alpha *= _1525;\n        vec3 _1569 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1573 = scene_rgb(param_24);\n        vec3 _1576 = mix(_1569, _1573, vec3((((1.0 - smoothstep(_1529, _1529 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1508)) * _1525) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1576;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1581 = scene_rgb(param_25);\n        rgb = mix(_1576, _1581, vec3(((1.0 - smoothstep(_1529, _1529 + 0.0199999995529651641845703125, _1508)) * _1525) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1247)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1207;\n        vec2 param_28 = _1212;\n        vec2 param_29 = _1156;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1614 = scene_rgb(param_32);\n        rgb = mix(rgb, _1614, vec3((_1396 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1261)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1633 = scene_rgb(param_33);\n        rgb = mix(rgb, _1633, vec3(flash_a.w));\n    }\n    if (_1272)\n    {\n        float _1666 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1672 = 0.5 * _1666;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1690 = scene_rgb(param_34);\n        rgb = mix(rgb, _1690, vec3((1.0 - smoothstep(0.0, _1672, abs(((dot(_1201 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1666, 1.0 + _1672, shine_b.x)))) * shine_a.w));\n    }\n    float _1701 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1335)\n    {\n        vec2 _1719 = uv - (shad_b.xy * _1156);\n        vec2 param_35 = _1719;\n        vec2 param_36 = _1207;\n        vec2 param_37 = _1212;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1719 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1156);\n            vec2 param_41 = _1207;\n            vec2 param_42 = _1212;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1769 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1701;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1773 = scene_rgb(param_43);\n        acc = vec4(_1773 * _1769, _1769);\n    }\n    if (_1286)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1207;\n        vec2 param_46 = _1212;\n        vec2 param_47 = _1156;\n        float param_48 = glow_b.x;\n        float _1804 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1701;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1808 = scene_rgb(param_49);\n        acc = vec4(_1808 * _1804, _1804) + (acc * (1.0 - _1804));\n    }\n    if (_1233)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1207;\n        vec2 param_52 = _1212;\n        vec2 param_53 = _1156;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1848 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1396)) * outl_a.w) * _1701;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1852 = scene_rgb(param_56);\n        acc = vec4(_1852 * _1848, _1848) + (acc * (1.0 - _1848));\n    }\n    vec4 _1873 = acc;\n    vec4 _1877 = vec4(rgb * alpha, alpha) + (_1873 * (1.0 - alpha));\n    acc = _1877;\n    vec3 _1882;\n    if (_1877.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1882 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1882 = rgb;\n    }\n    return vec4(_1882, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2806 = params.x > 31.5;\n    if (_2806)\n    {\n        mode -= 32.0;\n    }\n    float _2814 = mode;\n    bool _2816 = _2814 > 15.5;\n    if (_2816)\n    {\n        mode -= 16.0;\n    }\n    float _2824 = mode;\n    bool _2826 = _2824 > 7.5;\n    if (_2826)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2816)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2816)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2888 = tex_color(param_5);\n                vec4 _2890 = _2888 * color;\n                vec4 param_6 = _2890;\n                float param_7 = mode;\n                float _2897 = _2890.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2897);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2897;\n                    float param_9 = mode;\n                    vec4 _2913 = frag_color;\n                    vec3 _2915 = _2913.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2915.x;\n                    frag_color.y = _2915.y;\n                    frag_color.z = _2915.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2945 = length(uv);\n                    float _2948 = fwidth(_2945);\n                    float _2949 = max(_2948, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2945) / _2949) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2945) / _2949) + 0.5, 0.0, 1.0) * clamp(((_2945 - params.y) / _2949) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _2989 = clamp(1.0 - _2945, 0.0, 1.0);\n                            cov = (_2989 * _2989) * (3.0 - (2.0 * _2989));\n                        }\n                    }\n                    vec3 _2998;\n                    if (_2816)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _2998 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _2998 = color.xyz;\n                    }\n                    frag_color = vec4(_2998, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3053 = fa_tex_fix(param_12, param_13);\n            e *= _3053;\n        }\n        vec4 _3057 = frag_color;\n        vec3 _3059 = _3057.xyz + e;\n        frag_color.x = _3059.x;\n        frag_color.y = _3059.y;\n        frag_color.z = _3059.z;\n    }\n    float param_14 = mode;\n    vec4 _3391 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3391);\n    fragment(param_15, param_16);\n    _3391 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2806)\n    {\n        vec4 _3092 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3097 = scene_rgb(param_18);\n        vec3 _3101 = mix(_3092.xyz, _3097, vec3(color2.w));\n        frag_color.x = _3101.x;\n        frag_color.y = _3101.y;\n        frag_color.z = _3101.z;\n    }\n    if (_2826)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3124 = quad_fs_params[53].w > 0.0;\n    bool _3131;\n    if (!_3124)\n    {\n        _3131 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3131 = _3124;\n    }\n    if (_3131)\n    {\n        vec3 _3145 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3151 = dot(_3145, quad_fs_params[55].xyz);\n        bool _3155 = quad_fs_params[55].w > 0.5;\n        float _3156;\n        if (_3155)\n        {\n            _3156 = _3151;\n        }\n        else\n        {\n            _3156 = length(_3145);\n        }\n        float _3168 = _3156 - quad_fs_params[54].x;\n        if (_3168 > 0.0)\n        {\n            float _3177 = quad_fs_params[53].w * _3168;\n            float tau = _3177 * _3177;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3193;\n                if (_3155)\n                {\n                    _3193 = world_xy.y - (quad_fs_params[55].y * _3151);\n                }\n                else\n                {\n                    _3193 = quad_fs_params[56].y;\n                }\n                float _3214 = mix(_3193, world_xy.y, clamp(quad_fs_params[54].x / _3156, 0.0, 1.0));\n                float _3218 = world_xy.y - _3214;\n                float _3223 = _3214 - quad_fs_params[54].z;\n                float _3228 = world_xy.y - quad_fs_params[54].z;\n                bool _3231 = _3223 <= 0.0;\n                bool _3232 = !_3231;\n                bool _3238;\n                if (_3232)\n                {\n                    _3238 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3238 = _3231;\n                }\n                float _3239;\n                if (_3238)\n                {\n                    _3239 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3239 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3223, 80.0));\n                }\n                bool _3266;\n                if (_3232)\n                {\n                    _3266 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3266 = _3231;\n                }\n                float _3267;\n                if (_3266)\n                {\n                    _3267 = quad_fs_params[54].y * _3223;\n                }\n                else\n                {\n                    _3267 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3223, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3292 = _3228 <= 0.0;\n                bool _3299;\n                if (!_3292)\n                {\n                    _3299 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3299 = _3292;\n                }\n                float _3300;\n                if (_3299)\n                {\n                    _3300 = quad_fs_params[54].y * _3228;\n                }\n                else\n                {\n                    _3300 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3228, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3327;\n                if (abs(_3218) < 0.001000000047497451305389404296875)\n                {\n                    _3327 = _3239;\n                }\n                else\n                {\n                    _3327 = (_3300 - _3267) / _3218;\n                }\n                tau += (_3168 * max(_3327, 0.0));\n            }\n            vec4 _3350 = frag_color;\n            vec3 _3358 = mix(_3350.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3358.x;\n            frag_color.y = _3358.y;\n            frag_color.z = _3358.z;\n        }\n    }\n}\n\n",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nvoid main()\n{\n    vec4 _225 = texture(tex_smp, uv);\n    vec3 param = _225.xyz;\n    float param_1 = xform.y;\n    vec3 _236 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_236, _225.w) * color;\n    float param_2 = 0.0;\n    vec4 _292 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_292);\n    fragment(param_3, param_4);\n    _292 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
