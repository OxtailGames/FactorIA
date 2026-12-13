{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "glsl430",
  "params": [
    "amount",
    "dx",
    "dy"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_scene_tex_light_smp;\nlayout(binding = 8) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _694 = texture(tex_smp, p);\n    vec3 param = _694.xyz;\n    float param_1 = xform.y;\n    vec3 _704 = fa_tex_fix(param, param_1);\n    return vec4(_704, _694.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2017 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2024 = textureLod(fx_gi_tex_light_smp, _2017, 0.0);\n    float _2027 = _2017.x;\n    bool _2028 = _2027 >= 0.0;\n    bool _2034;\n    if (_2028)\n    {\n        _2034 = _2017.y >= 0.0;\n    }\n    else\n    {\n        _2034 = _2028;\n    }\n    bool _2040;\n    if (_2034)\n    {\n        _2040 = _2027 <= 1.0;\n    }\n    else\n    {\n        _2040 = _2034;\n    }\n    bool _2046;\n    if (_2040)\n    {\n        _2046 = _2017.y <= 1.0;\n    }\n    else\n    {\n        _2046 = _2040;\n    }\n    bool _2053;\n    if (_2046)\n    {\n        _2053 = _2024.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2053 = _2046;\n    }\n    vec3 _2054;\n    if (_2053)\n    {\n        _2054 = (_2024.xyz / vec3(_2024.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2054 = vec3(0.0);\n    }\n    return _2054;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _185 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_185.x * 255.0) + 0.5) * 256.0) + floor((_185.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0 * floor(_287 * 0.0009765625));\n    float _300 = _297 + 1.0;\n    float i1 = _300;\n    if (_300 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _287);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _337 = length(d);\n    float result = 1.0;\n    if (_337 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _348 = atan(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0)\n        {\n            _351 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875;\n        float _370 = min((size * 10.0) / _337, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0 * floor(_396 * 0.0009765625));\n            float _410 = shadow_texel(param, param_1) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _442 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _337)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _466 = 1.0 - (0.800000011920928955078125 * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _222 = atan(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0)\n    {\n        _225 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875;\n    float _242 = min(floor(_237), 1023.0);\n    float _249 = _242 + 1.0;\n    float i1 = _249;\n    if (_249 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _209) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _209) + 0.5, 0.0, 1.0), _237 - _242);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _547 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5;\n    vec2 c = vec2(_551, 0.5 - _547.y);\n    bool _559 = _551 >= 0.0;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    vec2 _579 = c;\n    vec2 _584 = clamp(_579, vec2(0.001953125), vec2(0.998046875));\n    c = _584;\n    return vec3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1992 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1992.xy, 0.0);\n    return cookie_value(param_3) * _1992.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2076 = quad_fs_params[0].y > 0.5;\n    if (_2076)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2100 = fa_tex_fix(param, param_1);\n        vec3 _2103 = (_2100 * 2.0) - vec3(1.0);\n        float _2110 = cos(params.y);\n        float _2112 = sin(params.y);\n        n = normalize(vec3((vec2(_2110, _2112) * _2103.x) + ((vec2(-_2112, _2110) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2103.y), max(_2103.z, 0.0500000007450580596923828125)));\n    }\n    bool _2145 = !_2076;\n    bool _2151;\n    if (_2145)\n    {\n        _2151 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2151 = _2145;\n    }\n    vec3 _2154;\n    if (_2151)\n    {\n        _2154 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2154 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2154;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2179;\n    if (_2151)\n    {\n        _2179 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2179 = _2151;\n    }\n    if (_2179)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2305;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2216;\n        if (!_2151)\n        {\n            _2216 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2216 = _2151;\n        }\n        if (_2216)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2242 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2242) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2261 = vec3(_2242, quad_fs_params[i * 1 + 5].z);\n            l = _2261 / vec3(max(length(_2261), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2242;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2242;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2076)\n        {\n            _2305 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2305 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2305));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2555 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2559 = uv * _2555;\n    float _2565 = _2555.x;\n    float _2567 = _2555.y;\n    float _2569 = clamp(shape_rs.x, 0.0, min(_2565, _2567));\n    vec2 _2580 = (abs(_2559) - _2555) + vec2(_2569);\n    float d = (length(max(_2580, vec2(0.0))) + min(max(_2580.x, _2580.y), 0.0)) - _2569;\n    float ax = params.y;\n    bool _2601 = params.y > 15.0;\n    if (_2601)\n    {\n        ax -= 20.0;\n    }\n    float _2612;\n    if (ax <= (-1.5))\n    {\n        _2612 = (-2.0) - ax;\n    }\n    else\n    {\n        _2612 = 0.0;\n    }\n    if (_2612 > 0.0)\n    {\n        float _2626 = _2612 * 0.5;\n        d = abs(d + _2626) - _2626;\n    }\n    float _2634 = fwidth(d);\n    float _2635 = max(_2634, 9.9999997473787516355514526367188e-05);\n    float _2645 = clamp(0.5 - (d / max(shape_rs.y, _2635)), 0.0, 1.0);\n    float _2650;\n    if (shape_rs.y > _2635)\n    {\n        _2650 = (_2645 * _2645) * (3.0 - (2.0 * _2645));\n    }\n    else\n    {\n        _2650 = _2645;\n    }\n    vec4 c = color;\n    bool _2670 = (_2612 <= 0.0) && (ax > (-0.5));\n    if (_2670)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2685 = cos(ax);\n            float _2687 = sin(ax);\n            g = ((dot(_2559, vec2(_2685, _2687)) / max((abs(_2685) * _2565) + (abs(_2687) * _2567), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2601)\n        {\n            vec4 _2730 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2730;\n            vec3 param = _2730.xyz;\n            float param_1 = xform.y;\n            vec3 _2737 = fa_tex_fix(param, param_1);\n            vec4 _3582 = c;\n            _3582.x = _2737.x;\n            _3582.y = _2737.y;\n            _3582.z = _2737.z;\n            c = _3582;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2749 = scene_rgb(param_2);\n            vec4 _2774 = mix(vec4(color.xyz * color.w, color.w), vec4(_2749 * color2.w, color2.w), vec4(g));\n            float _2776 = _2774.w;\n            vec3 _2778;\n            if (_2776 > 9.9999997473787516355514526367188e-06)\n            {\n                _2778 = _2774.xyz / vec3(_2776);\n            }\n            else\n            {\n                _2778 = color.xyz;\n            }\n            c = vec4(_2778, _2776);\n        }\n    }\n    vec4 _3591 = c;\n    _3591.w = _3591.w * _2650;\n    c = _3591;\n    if (_2670 || (shape_rs.y > 0.0))\n    {\n        float _2819 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2828 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2828 + vec3(_2819 * 0.0039215688593685626983642578125);\n            vec3 _2834 = fa_srgb_to_linear(param_4);\n            vec4 _3594 = c;\n            _3594.x = _2834.x;\n            _3594.y = _2834.y;\n            _3594.z = _2834.z;\n            c = _3594;\n        }\n        else\n        {\n            vec4 _2844 = c;\n            vec3 _2847 = _2844.xyz + vec3(_2819 * 0.0039215688593685626983642578125);\n            vec4 _3601 = _2844;\n            _3601.x = _2847.x;\n            _3601.y = _2847.y;\n            _3601.z = _2847.z;\n            c = _3601;\n        }\n        vec4 _3606 = c;\n        _3606.w = clamp(_3606.w + ((_2819 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3606.w)), 0.0, 1.0);\n        c = _3606;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2342 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2344 = texture(tex_smp, uv - _2342);\n    float _2345 = _2344.w;\n    vec4 _2355 = texture(tex_smp, uv + _2342);\n    float _2356 = _2355.w;\n    vec2 _2364 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2366 = texture(tex_smp, uv - _2364);\n    float _2367 = _2366.w;\n    vec4 _2377 = texture(tex_smp, uv + _2364);\n    float _2378 = _2377.w;\n    float _2393 = _2345 - _2356;\n    float _2396 = _2378 - _2367;\n    float _2406 = cos(params.y);\n    float _2408 = sin(params.y);\n    vec2 _2434 = ((vec2(_2406, _2408) * _2393) + ((vec2(-_2408, _2406) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2396)) / vec2(max(length(vec2(_2393, _2396)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2480 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2483 = length(_2480);\n            att = pow(clamp(1.0 - (_2483 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2480 / vec2(max(_2483, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2480;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2480;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2434, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2345, _2356), min(_2367, _2378))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _784 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _788 = _784.y;\n    return vec2(_784.x, mix(_788, 1.0 - _788, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _824 = base_mode < 0.5;\n    bool _835;\n    if (!_824)\n    {\n        _835 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _835 = _824;\n    }\n    float _836;\n    if (_835)\n    {\n        _836 = shape_half.x;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _836);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _753 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _755 = _753.y;\n    _753.y = mix(_755, 1.0 - _755, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_753, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _910 = p.x >= lo.x;\n    bool _918;\n    if (_910)\n    {\n        _918 = p.y >= lo.y;\n    }\n    else\n    {\n        _918 = _910;\n    }\n    bool _926;\n    if (_918)\n    {\n        _926 = p.x <= hi.x;\n    }\n    else\n    {\n        _926 = _918;\n    }\n    bool _934;\n    if (_926)\n    {\n        _934 = p.y <= hi.y;\n    }\n    else\n    {\n        _934 = _926;\n    }\n    return _934 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1110 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1120 = _1110 + vec3(dot(_1110, _1110.yzx + vec3(33.3300018310546875)));\n    return fract((_1120.x + _1120.y) * _1120.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1134 = floor(p);\n    vec2 _1137 = fract(p);\n    vec2 _1145 = (_1137 * _1137) * (vec2(3.0) - (_1137 * 2.0));\n    vec2 param = _1134;\n    vec2 param_1 = _1134 + vec2(1.0, 0.0);\n    float _1156 = _1145.x;\n    vec2 param_2 = _1134 + vec2(0.0, 1.0);\n    vec2 param_3 = _1134 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1156), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1156), _1145.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _943 = float((i % 3) - 1);\n    vec2 d = vec2(_943, float((i / 3) - 1));\n    bool _951 = _943 != 0.0;\n    bool _957;\n    if (_951)\n    {\n        _957 = d.y != 0.0;\n    }\n    else\n    {\n        _957 = _951;\n    }\n    if (_957 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _1020;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _986 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _986;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _986) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1018 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1020 = min(m, _1018);\n            }\n            else\n            {\n                _1020 = max(m, _1018);\n            }\n            m = _1020;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1053 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1059 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1053) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1059 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1203 = int(fa_fx_v + 0.5);\n    int t = _1203;\n    int param = _1203;\n    vec4 _1207 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1212 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1217 = fa_fx_texel(param_2);\n    t += 3;\n    int _1224 = int(_1207.x + 0.5);\n    vec2 _1227 = _1217.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1231 = _1212.xy;\n    vec2 lo = _1231;\n    vec2 _1234 = _1212.zw;\n    vec2 hi = _1234;\n    if (_1207.y > 0.5)\n    {\n        vec2 _1249 = floor(((uv - _1231) / _1234) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1249;\n        vec2 _1256 = _1231 + (_1249 * _1234);\n        lo = _1256;\n        hi = _1256 + _1217.zw;\n    }\n    vec2 _1271 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1276 = _1227 * 0.00999999977648258209228515625;\n    vec2 _1277 = lo - _1276;\n    vec2 _1282 = hi + _1276;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1303 = (_1224 & 1) != 0;\n    if (_1303)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1317 = (_1224 & 2) != 0;\n    if (_1317)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1331 = (_1224 & 4) != 0;\n    if (_1331)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1341 = (_1224 & 8) != 0;\n    if (_1341)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1355 = (_1224 & 16) != 0;\n    if (_1355)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1370 = (_1224 & 32) != 0;\n    if (_1370)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1385 = (_1224 & 64) != 0;\n    if (_1385)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1404 = (_1224 & 128) != 0;\n    if (_1404)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1421 = uv.x >= _1277.x;\n    bool _1429;\n    if (_1421)\n    {\n        _1429 = uv.y >= _1277.y;\n    }\n    else\n    {\n        _1429 = _1421;\n    }\n    bool _1437;\n    if (_1429)\n    {\n        _1437 = uv.x <= _1282.x;\n    }\n    else\n    {\n        _1437 = _1429;\n    }\n    bool _1445;\n    if (_1437)\n    {\n        _1445 = uv.y <= _1282.y;\n    }\n    else\n    {\n        _1445 = _1437;\n    }\n    float _1448;\n    if (_1445)\n    {\n        _1448 = c.w;\n    }\n    else\n    {\n        _1448 = 0.0;\n    }\n    float alpha = _1448;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1277;\n    vec2 param_21 = _1282;\n    float _1465 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1224 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1227) / vec2(max(_1207.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1370)\n    {\n        float _1507 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1514 = smoothstep(_1507, _1507 + 0.0199999995529651641845703125, n);\n        float _1518 = _1507 + dis_b.x;\n        alpha *= _1514;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1538 = scene_rgb(param_23);\n        rgb = mix(rgb, _1538, vec3(((1.0 - smoothstep(_1518, _1518 + 0.0199999995529651641845703125, n)) * _1514) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1385)\n    {\n        float _1577 = ((dot(_1271 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1588 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1594 = smoothstep(_1588, _1588 + 0.0199999995529651641845703125, _1577);\n        float _1598 = _1588 + burn_c.x;\n        alpha *= _1594;\n        vec3 _1638 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1642 = scene_rgb(param_24);\n        vec3 _1645 = mix(_1638, _1642, vec3((((1.0 - smoothstep(_1598, _1598 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1577)) * _1594) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1645;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1650 = scene_rgb(param_25);\n        rgb = mix(_1645, _1650, vec3(((1.0 - smoothstep(_1598, _1598 + 0.0199999995529651641845703125, _1577)) * _1594) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1317)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1277;\n        vec2 param_28 = _1282;\n        vec2 param_29 = _1227;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1683 = scene_rgb(param_32);\n        rgb = mix(rgb, _1683, vec3((_1465 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1331)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1702 = scene_rgb(param_33);\n        rgb = mix(rgb, _1702, vec3(flash_a.w));\n    }\n    if (_1341)\n    {\n        float _1735 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1741 = 0.5 * _1735;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1759 = scene_rgb(param_34);\n        rgb = mix(rgb, _1759, vec3((1.0 - smoothstep(0.0, _1741, abs(((dot(_1271 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1735, 1.0 + _1741, shine_b.x)))) * shine_a.w));\n    }\n    float _1770 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1404)\n    {\n        vec2 _1788 = uv - (shad_b.xy * _1227);\n        vec2 param_35 = _1788;\n        vec2 param_36 = _1277;\n        vec2 param_37 = _1282;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1788 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1227);\n            vec2 param_41 = _1277;\n            vec2 param_42 = _1282;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1838 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1770;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1842 = scene_rgb(param_43);\n        acc = vec4(_1842 * _1838, _1838);\n    }\n    if (_1355)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1277;\n        vec2 param_46 = _1282;\n        vec2 param_47 = _1227;\n        float param_48 = glow_b.x;\n        float _1873 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1770;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1877 = scene_rgb(param_49);\n        acc = vec4(_1877 * _1873, _1873) + (acc * (1.0 - _1873));\n    }\n    if (_1303)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1277;\n        vec2 param_52 = _1282;\n        vec2 param_53 = _1227;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1917 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1465)) * outl_a.w) * _1770;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1921 = scene_rgb(param_56);\n        acc = vec4(_1921 * _1917, _1917) + (acc * (1.0 - _1917));\n    }\n    vec4 _1942 = acc;\n    vec4 _1946 = vec4(rgb * alpha, alpha) + (_1942 * (1.0 - alpha));\n    acc = _1946;\n    vec3 _1951;\n    if (_1946.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1951 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1951 = rgb;\n    }\n    return vec4(_1951, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2874 = params.x > 31.5;\n    if (_2874)\n    {\n        mode -= 32.0;\n    }\n    float _2882 = mode;\n    bool _2884 = _2882 > 15.5;\n    if (_2884)\n    {\n        mode -= 16.0;\n    }\n    float _2892 = mode;\n    bool _2894 = _2892 > 7.5;\n    if (_2894)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2884)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2884)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2956 = tex_color(param_5);\n                vec4 _2958 = _2956 * color;\n                vec4 param_6 = _2958;\n                float param_7 = mode;\n                float _2965 = _2958.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2965);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2965;\n                    float param_9 = mode;\n                    vec4 _2981 = frag_color;\n                    vec3 _2983 = _2981.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2983.x;\n                    frag_color.y = _2983.y;\n                    frag_color.z = _2983.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3013 = length(uv);\n                    float _3016 = fwidth(_3013);\n                    float _3017 = max(_3016, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3013) / _3017) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3013) / _3017) + 0.5, 0.0, 1.0) * clamp(((_3013 - params.y) / _3017) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3057 = clamp(1.0 - _3013, 0.0, 1.0);\n                            cov = (_3057 * _3057) * (3.0 - (2.0 * _3057));\n                        }\n                    }\n                    vec3 _3066;\n                    if (_2884)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3066 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3066 = color.xyz;\n                    }\n                    frag_color = vec4(_3066, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3121 = fa_tex_fix(param_12, param_13);\n            e *= _3121;\n        }\n        vec4 _3125 = frag_color;\n        vec3 _3127 = _3125.xyz + e;\n        frag_color.x = _3127.x;\n        frag_color.y = _3127.y;\n        frag_color.z = _3127.z;\n    }\n    float param_14 = mode;\n    vec4 _3458 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3458);\n    fragment(param_15, param_16);\n    _3458 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2874)\n    {\n        vec4 _3160 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3165 = scene_rgb(param_18);\n        vec3 _3169 = mix(_3160.xyz, _3165, vec3(color2.w));\n        frag_color.x = _3169.x;\n        frag_color.y = _3169.y;\n        frag_color.z = _3169.z;\n    }\n    if (_2894)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3192 = quad_fs_params[53].w > 0.0;\n    bool _3199;\n    if (!_3192)\n    {\n        _3199 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3199 = _3192;\n    }\n    if (_3199)\n    {\n        vec3 _3213 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3219 = dot(_3213, quad_fs_params[55].xyz);\n        bool _3223 = quad_fs_params[55].w > 0.5;\n        float _3224;\n        if (_3223)\n        {\n            _3224 = _3219;\n        }\n        else\n        {\n            _3224 = length(_3213);\n        }\n        float _3236 = _3224 - quad_fs_params[54].x;\n        if (_3236 > 0.0)\n        {\n            float _3245 = quad_fs_params[53].w * _3236;\n            float tau = _3245 * _3245;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3261;\n                if (_3223)\n                {\n                    _3261 = world_xy.y - (quad_fs_params[55].y * _3219);\n                }\n                else\n                {\n                    _3261 = quad_fs_params[56].y;\n                }\n                float _3282 = mix(_3261, world_xy.y, clamp(quad_fs_params[54].x / _3224, 0.0, 1.0));\n                float _3286 = world_xy.y - _3282;\n                float _3291 = _3282 - quad_fs_params[54].z;\n                float _3296 = world_xy.y - quad_fs_params[54].z;\n                bool _3299 = _3291 <= 0.0;\n                bool _3300 = !_3299;\n                bool _3306;\n                if (_3300)\n                {\n                    _3306 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3306 = _3299;\n                }\n                float _3307;\n                if (_3306)\n                {\n                    _3307 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3307 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3291, 80.0));\n                }\n                bool _3334;\n                if (_3300)\n                {\n                    _3334 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3334 = _3299;\n                }\n                float _3335;\n                if (_3334)\n                {\n                    _3335 = quad_fs_params[54].y * _3291;\n                }\n                else\n                {\n                    _3335 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3291, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3360 = _3296 <= 0.0;\n                bool _3367;\n                if (!_3360)\n                {\n                    _3367 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3367 = _3360;\n                }\n                float _3368;\n                if (_3367)\n                {\n                    _3368 = quad_fs_params[54].y * _3296;\n                }\n                else\n                {\n                    _3368 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3296, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3395;\n                if (abs(_3286) < 0.001000000047497451305389404296875)\n                {\n                    _3395 = _3307;\n                }\n                else\n                {\n                    _3395 = (_3368 - _3335) / _3286;\n                }\n                tau += (_3236 * max(_3395, 0.0));\n            }\n            vec4 _3418 = frag_color;\n            vec3 _3426 = mix(_3418.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3426.x;\n            frag_color.y = _3426.y;\n            frag_color.z = _3426.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_733",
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
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_853",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 3,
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
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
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
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering"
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
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1,
            "glsl_name": "fa_scene_tex_light_smp"
          },
          {
            "slot": 8,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _191 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _195 = _191.y;\n    return vec2(_191.x, mix(_195, 1.0 - _195, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _247);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nvoid main()\n{\n    vec4 _298 = texture(tex_smp, uv);\n    vec3 param = _298.xyz;\n    float param_1 = xform.y;\n    vec3 _309 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_309, _298.w) * color;\n    float param_2 = 0.0;\n    vec4 _363 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_363);\n    fragment(param_3, param_4);\n    _363 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_130",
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
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_265",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 3,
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
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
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
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1,
            "glsl_name": "fa_scene_tex_light_smp"
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
