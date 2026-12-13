{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "glsl430",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nuniform vec4 vs_params[6];\nlayout(binding = 0) uniform sampler2D fa_vs_mask_fa_vs_mask_smp;\n\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += (textureLod(fa_vs_mask_fa_vs_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125), 0.0).x * 40.0);\n}\n\nvoid main()\n{\n    vec3 _198 = position;\n    vec2 _199 = texcoord0;\n    vec4 _200 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _108 = fa_srgb_to_linear(param);\n        vec4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex(_198, _199, _200);\n    vertex(param_1);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_1.world_pos, 1.0);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _176 = mod(params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 4.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    fa_fx_v = _191;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D mask_mask_smp;\nlayout(binding = 8) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _672 = fa_linear_to_srgb(param);\n        c = _672;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _680 = fa_srgb_to_linear(param_1);\n            c = _680;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _691 = texture(tex_smp, p);\n    vec3 param = _691.xyz;\n    float param_1 = xform.y;\n    vec3 _701 = fa_tex_fix(param, param_1);\n    return vec4(_701, _691.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1964 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _1971 = textureLod(fx_gi_tex_light_smp, _1964, 0.0);\n    float _1974 = _1964.x;\n    bool _1975 = _1974 >= 0.0;\n    bool _1981;\n    if (_1975)\n    {\n        _1981 = _1964.y >= 0.0;\n    }\n    else\n    {\n        _1981 = _1975;\n    }\n    bool _1987;\n    if (_1981)\n    {\n        _1987 = _1974 <= 1.0;\n    }\n    else\n    {\n        _1987 = _1981;\n    }\n    bool _1993;\n    if (_1987)\n    {\n        _1993 = _1964.y <= 1.0;\n    }\n    else\n    {\n        _1993 = _1987;\n    }\n    bool _2000;\n    if (_1993)\n    {\n        _2000 = _1971.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2000 = _1993;\n    }\n    vec3 _2001;\n    if (_2000)\n    {\n        _2001 = (_1971.xyz / vec3(_1971.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2001 = vec3(0.0);\n    }\n    return _2001;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _182 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_182.x * 255.0) + 0.5) * 256.0) + floor((_182.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _284 = floor(tt);\n    float _294 = _284 - (1024.0 * floor(_284 * 0.0009765625));\n    float _297 = _294 + 1.0;\n    float i1 = _297;\n    if (_297 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _294;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _284);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _334 = length(d);\n    float result = 1.0;\n    if (_334 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _345 = atan(d.y, d.x);\n        float a = _345;\n        float _348;\n        if (_345 < 0.0)\n        {\n            _348 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _348 = a;\n        }\n        a = _348;\n        float _358 = _348 * 162.9746551513671875;\n        float _367 = min((size * 10.0) / _334, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _393 = floor(_358 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _367));\n            float param = v;\n            float param_1 = _393 - (1024.0 * floor(_393 * 0.0009765625));\n            float _407 = shadow_texel(param, param_1) * radius;\n            if (_407 < _334)\n            {\n                sum += _407;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _439 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _334)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _457 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _463 = 1.0 - (0.800000011920928955078125 * abs(_457));\n                float param_2 = v;\n                float param_3 = _358 + (_457 * _439);\n                float param_4 = _334;\n                float param_5 = radius;\n                acc += (_463 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _463;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _206 = length(d);\n    if (_206 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _219 = atan(d.y, d.x);\n    float a = _219;\n    float _222;\n    if (_219 < 0.0)\n    {\n        _222 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _222 = a;\n    }\n    a = _222;\n    float _234 = _222 * 162.9746551513671875;\n    float _239 = min(floor(_234), 1023.0);\n    float _246 = _239 + 1.0;\n    float i1 = _246;\n    if (_246 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _239;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _206) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _206) + 0.5, 0.0, 1.0), _234 - _239);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _544 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _548 = _544.x + 0.5;\n    vec2 c = vec2(_548, 0.5 - _544.y);\n    bool _556 = _548 >= 0.0;\n    bool _562;\n    if (_556)\n    {\n        _562 = c.x <= 1.0;\n    }\n    else\n    {\n        _562 = _556;\n    }\n    bool _568;\n    if (_562)\n    {\n        _568 = c.y >= 0.0;\n    }\n    else\n    {\n        _568 = _562;\n    }\n    bool _574;\n    if (_568)\n    {\n        _574 = c.y <= 1.0;\n    }\n    else\n    {\n        _574 = _568;\n    }\n    vec2 _576 = c;\n    vec2 _581 = clamp(_576, vec2(0.001953125), vec2(0.998046875));\n    c = _581;\n    return vec3(cell.x + (_581.x * cell.w), cell.y + (_581.y * cell.z), float(_574));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1938 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1938.xy, 0.0);\n    return cookie_value(param_3) * _1938.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2023 = quad_fs_params[0].y > 0.5;\n    if (_2023)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2047 = fa_tex_fix(param, param_1);\n        vec3 _2050 = (_2047 * 2.0) - vec3(1.0);\n        float _2057 = cos(params.y);\n        float _2059 = sin(params.y);\n        n = normalize(vec3((vec2(_2057, _2059) * _2050.x) + ((vec2(-_2059, _2057) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2050.y), max(_2050.z, 0.0500000007450580596923828125)));\n    }\n    bool _2092 = !_2023;\n    bool _2098;\n    if (_2092)\n    {\n        _2098 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2098 = _2092;\n    }\n    vec3 _2101;\n    if (_2098)\n    {\n        _2101 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2101 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2101;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2126;\n    if (_2098)\n    {\n        _2126 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2126 = _2098;\n    }\n    if (_2126)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2252;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2163;\n        if (!_2098)\n        {\n            _2163 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2163 = _2098;\n        }\n        if (_2163)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2189 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2189) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2208 = vec3(_2189, quad_fs_params[i * 1 + 5].z);\n            l = _2208 / vec3(max(length(_2208), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2189;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2189;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2023)\n        {\n            _2252 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2252 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2252));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _717 = fa_srgb_to_linear(param);\n        c = _717;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2502 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2506 = uv * _2502;\n    float _2512 = _2502.x;\n    float _2514 = _2502.y;\n    float _2516 = clamp(shape_rs.x, 0.0, min(_2512, _2514));\n    vec2 _2527 = (abs(_2506) - _2502) + vec2(_2516);\n    float d = (length(max(_2527, vec2(0.0))) + min(max(_2527.x, _2527.y), 0.0)) - _2516;\n    float ax = params.y;\n    bool _2548 = params.y > 15.0;\n    if (_2548)\n    {\n        ax -= 20.0;\n    }\n    float _2559;\n    if (ax <= (-1.5))\n    {\n        _2559 = (-2.0) - ax;\n    }\n    else\n    {\n        _2559 = 0.0;\n    }\n    if (_2559 > 0.0)\n    {\n        float _2573 = _2559 * 0.5;\n        d = abs(d + _2573) - _2573;\n    }\n    float _2581 = fwidth(d);\n    float _2582 = max(_2581, 9.9999997473787516355514526367188e-05);\n    float _2592 = clamp(0.5 - (d / max(shape_rs.y, _2582)), 0.0, 1.0);\n    float _2597;\n    if (shape_rs.y > _2582)\n    {\n        _2597 = (_2592 * _2592) * (3.0 - (2.0 * _2592));\n    }\n    else\n    {\n        _2597 = _2592;\n    }\n    vec4 c = color;\n    bool _2617 = (_2559 <= 0.0) && (ax > (-0.5));\n    if (_2617)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2632 = cos(ax);\n            float _2634 = sin(ax);\n            g = ((dot(_2506, vec2(_2632, _2634)) / max((abs(_2632) * _2512) + (abs(_2634) * _2514), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2548)\n        {\n            vec4 _2677 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2677;\n            vec3 param = _2677.xyz;\n            float param_1 = xform.y;\n            vec3 _2684 = fa_tex_fix(param, param_1);\n            vec4 _3526 = c;\n            _3526.x = _2684.x;\n            _3526.y = _2684.y;\n            _3526.z = _2684.z;\n            c = _3526;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2696 = scene_rgb(param_2);\n            vec4 _2721 = mix(vec4(color.xyz * color.w, color.w), vec4(_2696 * color2.w, color2.w), vec4(g));\n            float _2723 = _2721.w;\n            vec3 _2725;\n            if (_2723 > 9.9999997473787516355514526367188e-06)\n            {\n                _2725 = _2721.xyz / vec3(_2723);\n            }\n            else\n            {\n                _2725 = color.xyz;\n            }\n            c = vec4(_2725, _2723);\n        }\n    }\n    vec4 _3535 = c;\n    _3535.w = _3535.w * _2597;\n    c = _3535;\n    if (_2617 || (shape_rs.y > 0.0))\n    {\n        float _2766 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2775 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2775 + vec3(_2766 * 0.0039215688593685626983642578125);\n            vec3 _2781 = fa_srgb_to_linear(param_4);\n            vec4 _3538 = c;\n            _3538.x = _2781.x;\n            _3538.y = _2781.y;\n            _3538.z = _2781.z;\n            c = _3538;\n        }\n        else\n        {\n            vec4 _2791 = c;\n            vec3 _2794 = _2791.xyz + vec3(_2766 * 0.0039215688593685626983642578125);\n            vec4 _3545 = _2791;\n            _3545.x = _2794.x;\n            _3545.y = _2794.y;\n            _3545.z = _2794.z;\n            c = _3545;\n        }\n        vec4 _3550 = c;\n        _3550.w = clamp(_3550.w + ((_2766 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3550.w)), 0.0, 1.0);\n        c = _3550;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2289 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2291 = texture(tex_smp, uv - _2289);\n    float _2292 = _2291.w;\n    vec4 _2302 = texture(tex_smp, uv + _2289);\n    float _2303 = _2302.w;\n    vec2 _2311 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2313 = texture(tex_smp, uv - _2311);\n    float _2314 = _2313.w;\n    vec4 _2324 = texture(tex_smp, uv + _2311);\n    float _2325 = _2324.w;\n    float _2340 = _2292 - _2303;\n    float _2343 = _2325 - _2314;\n    float _2353 = cos(params.y);\n    float _2355 = sin(params.y);\n    vec2 _2381 = ((vec2(_2353, _2355) * _2340) + ((vec2(-_2355, _2353) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2343)) / vec2(max(length(vec2(_2340, _2343)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2427 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2430 = length(_2427);\n            att = pow(clamp(1.0 - (_2430 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2427 / vec2(max(_2430, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2427;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2427;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2381, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2292, _2303), min(_2314, _2325))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _741 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _745 = _741.y;\n    return vec2(_741.x, mix(_745, 1.0 - _745, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _783 = base_mode < 0.5;\n    bool _794;\n    if (!_783)\n    {\n        _794 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _794 = _783;\n    }\n    float _795;\n    if (_794)\n    {\n        _795 = shape_half.x;\n    }\n    else\n    {\n        _795 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _795);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _815 = texture(mask_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _815.x;\n    s.color.y = _815.y;\n    s.color.z = _815.z;\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _854 = p.x >= lo.x;\n    bool _862;\n    if (_854)\n    {\n        _862 = p.y >= lo.y;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    bool _870;\n    if (_862)\n    {\n        _870 = p.x <= hi.x;\n    }\n    else\n    {\n        _870 = _862;\n    }\n    bool _878;\n    if (_870)\n    {\n        _878 = p.y <= hi.y;\n    }\n    else\n    {\n        _878 = _870;\n    }\n    return _878 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1054 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1064 = _1054 + vec3(dot(_1054, _1054.yzx + vec3(33.3300018310546875)));\n    return fract((_1064.x + _1064.y) * _1064.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1078 = floor(p);\n    vec2 _1081 = fract(p);\n    vec2 _1089 = (_1081 * _1081) * (vec2(3.0) - (_1081 * 2.0));\n    vec2 param = _1078;\n    vec2 param_1 = _1078 + vec2(1.0, 0.0);\n    float _1100 = _1089.x;\n    vec2 param_2 = _1078 + vec2(0.0, 1.0);\n    vec2 param_3 = _1078 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1100), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1100), _1089.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _887 = float((i % 3) - 1);\n    vec2 d = vec2(_887, float((i / 3) - 1));\n    bool _895 = _887 != 0.0;\n    bool _901;\n    if (_895)\n    {\n        _901 = d.y != 0.0;\n    }\n    else\n    {\n        _901 = _895;\n    }\n    if (_901 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _964;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _930 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _930;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _930) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _962 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _964 = min(m, _962);\n            }\n            else\n            {\n                _964 = max(m, _962);\n            }\n            m = _964;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _997 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1003 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _997) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1003 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1148 = int(fa_fx_v + 0.5);\n    int t = _1148;\n    int param = _1148;\n    vec4 _1152 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1157 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1162 = fa_fx_texel(param_2);\n    t += 3;\n    int _1169 = int(_1152.x + 0.5);\n    vec2 _1172 = _1162.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1177 = _1157.xy;\n    vec2 lo = _1177;\n    vec2 _1180 = _1157.zw;\n    vec2 hi = _1180;\n    if (_1152.y > 0.5)\n    {\n        vec2 _1195 = floor(((uv - _1177) / _1180) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1195;\n        vec2 _1202 = _1177 + (_1195 * _1180);\n        lo = _1202;\n        hi = _1202 + _1162.zw;\n    }\n    vec2 _1217 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1222 = _1172 * 0.00999999977648258209228515625;\n    vec2 _1223 = lo - _1222;\n    vec2 _1228 = hi + _1222;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1249 = (_1169 & 1) != 0;\n    if (_1249)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1263 = (_1169 & 2) != 0;\n    if (_1263)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1277 = (_1169 & 4) != 0;\n    if (_1277)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1288 = (_1169 & 8) != 0;\n    if (_1288)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1302 = (_1169 & 16) != 0;\n    if (_1302)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1317 = (_1169 & 32) != 0;\n    if (_1317)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1332 = (_1169 & 64) != 0;\n    if (_1332)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1351 = (_1169 & 128) != 0;\n    if (_1351)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1368 = uv.x >= _1223.x;\n    bool _1376;\n    if (_1368)\n    {\n        _1376 = uv.y >= _1223.y;\n    }\n    else\n    {\n        _1376 = _1368;\n    }\n    bool _1384;\n    if (_1376)\n    {\n        _1384 = uv.x <= _1228.x;\n    }\n    else\n    {\n        _1384 = _1376;\n    }\n    bool _1392;\n    if (_1384)\n    {\n        _1392 = uv.y <= _1228.y;\n    }\n    else\n    {\n        _1392 = _1384;\n    }\n    float _1395;\n    if (_1392)\n    {\n        _1395 = c.w;\n    }\n    else\n    {\n        _1395 = 0.0;\n    }\n    float alpha = _1395;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1223;\n    vec2 param_21 = _1228;\n    float _1412 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1169 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1172) / vec2(max(_1152.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1317)\n    {\n        float _1454 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1461 = smoothstep(_1454, _1454 + 0.0199999995529651641845703125, n);\n        float _1465 = _1454 + dis_b.x;\n        alpha *= _1461;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1485 = scene_rgb(param_23);\n        rgb = mix(rgb, _1485, vec3(((1.0 - smoothstep(_1465, _1465 + 0.0199999995529651641845703125, n)) * _1461) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1332)\n    {\n        float _1524 = ((dot(_1217 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1535 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1541 = smoothstep(_1535, _1535 + 0.0199999995529651641845703125, _1524);\n        float _1545 = _1535 + burn_c.x;\n        alpha *= _1541;\n        vec3 _1584 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1588 = scene_rgb(param_24);\n        vec3 _1591 = mix(_1584, _1588, vec3((((1.0 - smoothstep(_1545, _1545 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1524)) * _1541) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1591;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1596 = scene_rgb(param_25);\n        rgb = mix(_1591, _1596, vec3(((1.0 - smoothstep(_1545, _1545 + 0.0199999995529651641845703125, _1524)) * _1541) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1263)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1223;\n        vec2 param_28 = _1228;\n        vec2 param_29 = _1172;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1629 = scene_rgb(param_32);\n        rgb = mix(rgb, _1629, vec3((_1412 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1277)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1648 = scene_rgb(param_33);\n        rgb = mix(rgb, _1648, vec3(flash_a.w));\n    }\n    if (_1288)\n    {\n        float _1681 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1687 = 0.5 * _1681;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1705 = scene_rgb(param_34);\n        rgb = mix(rgb, _1705, vec3((1.0 - smoothstep(0.0, _1687, abs(((dot(_1217 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1681, 1.0 + _1687, shine_b.x)))) * shine_a.w));\n    }\n    float _1716 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1351)\n    {\n        vec2 _1734 = uv - (shad_b.xy * _1172);\n        vec2 param_35 = _1734;\n        vec2 param_36 = _1223;\n        vec2 param_37 = _1228;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1734 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1172);\n            vec2 param_41 = _1223;\n            vec2 param_42 = _1228;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1784 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1716;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1788 = scene_rgb(param_43);\n        acc = vec4(_1788 * _1784, _1784);\n    }\n    if (_1302)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1223;\n        vec2 param_46 = _1228;\n        vec2 param_47 = _1172;\n        float param_48 = glow_b.x;\n        float _1819 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1716;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1823 = scene_rgb(param_49);\n        acc = vec4(_1823 * _1819, _1819) + (acc * (1.0 - _1819));\n    }\n    if (_1249)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1223;\n        vec2 param_52 = _1228;\n        vec2 param_53 = _1172;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1863 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1412)) * outl_a.w) * _1716;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1867 = scene_rgb(param_56);\n        acc = vec4(_1867 * _1863, _1863) + (acc * (1.0 - _1863));\n    }\n    vec4 _1888 = acc;\n    vec4 _1892 = vec4(rgb * alpha, alpha) + (_1888 * (1.0 - alpha));\n    acc = _1892;\n    vec3 _1897;\n    if (_1892.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1897 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1897 = rgb;\n    }\n    return vec4(_1897, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2821 = params.x > 31.5;\n    if (_2821)\n    {\n        mode -= 32.0;\n    }\n    float _2829 = mode;\n    bool _2831 = _2829 > 15.5;\n    if (_2831)\n    {\n        mode -= 16.0;\n    }\n    float _2839 = mode;\n    bool _2841 = _2839 > 7.5;\n    if (_2841)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2831)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2831)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2903 = tex_color(param_5);\n                vec4 _2905 = _2903 * color;\n                vec4 param_6 = _2905;\n                float param_7 = mode;\n                float _2912 = _2905.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2912);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2912;\n                    float param_9 = mode;\n                    vec4 _2928 = frag_color;\n                    vec3 _2930 = _2928.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2930.x;\n                    frag_color.y = _2930.y;\n                    frag_color.z = _2930.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2960 = length(uv);\n                    float _2963 = fwidth(_2960);\n                    float _2964 = max(_2963, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2960) / _2964) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2960) / _2964) + 0.5, 0.0, 1.0) * clamp(((_2960 - params.y) / _2964) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3004 = clamp(1.0 - _2960, 0.0, 1.0);\n                            cov = (_3004 * _3004) * (3.0 - (2.0 * _3004));\n                        }\n                    }\n                    vec3 _3013;\n                    if (_2831)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3013 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3013 = color.xyz;\n                    }\n                    frag_color = vec4(_3013, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3068 = fa_tex_fix(param_12, param_13);\n            e *= _3068;\n        }\n        vec4 _3072 = frag_color;\n        vec3 _3074 = _3072.xyz + e;\n        frag_color.x = _3074.x;\n        frag_color.y = _3074.y;\n        frag_color.z = _3074.z;\n    }\n    float param_14 = mode;\n    vec4 _3406 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3406);\n    fragment(param_15, param_16);\n    _3406 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2821)\n    {\n        vec4 _3107 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3112 = scene_rgb(param_18);\n        vec3 _3116 = mix(_3107.xyz, _3112, vec3(color2.w));\n        frag_color.x = _3116.x;\n        frag_color.y = _3116.y;\n        frag_color.z = _3116.z;\n    }\n    if (_2841)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3139 = quad_fs_params[53].w > 0.0;\n    bool _3146;\n    if (!_3139)\n    {\n        _3146 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3146 = _3139;\n    }\n    if (_3146)\n    {\n        vec3 _3160 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3166 = dot(_3160, quad_fs_params[55].xyz);\n        bool _3170 = quad_fs_params[55].w > 0.5;\n        float _3171;\n        if (_3170)\n        {\n            _3171 = _3166;\n        }\n        else\n        {\n            _3171 = length(_3160);\n        }\n        float _3183 = _3171 - quad_fs_params[54].x;\n        if (_3183 > 0.0)\n        {\n            float _3192 = quad_fs_params[53].w * _3183;\n            float tau = _3192 * _3192;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3208;\n                if (_3170)\n                {\n                    _3208 = world_xy.y - (quad_fs_params[55].y * _3166);\n                }\n                else\n                {\n                    _3208 = quad_fs_params[56].y;\n                }\n                float _3229 = mix(_3208, world_xy.y, clamp(quad_fs_params[54].x / _3171, 0.0, 1.0));\n                float _3233 = world_xy.y - _3229;\n                float _3238 = _3229 - quad_fs_params[54].z;\n                float _3243 = world_xy.y - quad_fs_params[54].z;\n                bool _3246 = _3238 <= 0.0;\n                bool _3247 = !_3246;\n                bool _3253;\n                if (_3247)\n                {\n                    _3253 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3253 = _3246;\n                }\n                float _3254;\n                if (_3253)\n                {\n                    _3254 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3254 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3238, 80.0));\n                }\n                bool _3281;\n                if (_3247)\n                {\n                    _3281 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3281 = _3246;\n                }\n                float _3282;\n                if (_3281)\n                {\n                    _3282 = quad_fs_params[54].y * _3238;\n                }\n                else\n                {\n                    _3282 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3238, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3307 = _3243 <= 0.0;\n                bool _3314;\n                if (!_3307)\n                {\n                    _3314 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3314 = _3307;\n                }\n                float _3315;\n                if (_3314)\n                {\n                    _3315 = quad_fs_params[54].y * _3243;\n                }\n                else\n                {\n                    _3315 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3243, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3342;\n                if (abs(_3233) < 0.001000000047497451305389404296875)\n                {\n                    _3342 = _3254;\n                }\n                else\n                {\n                    _3342 = (_3315 - _3282) / _3233;\n                }\n                tau += (_3183 * max(_3342, 0.0));\n            }\n            vec4 _3365 = frag_color;\n            vec3 _3373 = mix(_3365.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3373.x;\n            frag_color.y = _3373.y;\n            frag_color.z = _3373.z;\n        }\n    }\n}\n\n",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          },
          {
            "slot": 9,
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
