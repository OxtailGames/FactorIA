{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
  "slang": "glsl430",
  "params": [
    "reflection",
    "refraction",
    "size",
    "strength",
    "tint",
    "waveAmplitude",
    "waveLength",
    "waveSpeed"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_scene_tex_light_smp;\nlayout(binding = 8) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _694 = texture(tex_smp, p);\n    vec3 param = _694.xyz;\n    float param_1 = xform.y;\n    vec3 _704 = fa_tex_fix(param, param_1);\n    return vec4(_704, _694.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2048 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2055 = textureLod(fx_gi_tex_light_smp, _2048, 0.0);\n    float _2058 = _2048.x;\n    bool _2059 = _2058 >= 0.0;\n    bool _2065;\n    if (_2059)\n    {\n        _2065 = _2048.y >= 0.0;\n    }\n    else\n    {\n        _2065 = _2059;\n    }\n    bool _2071;\n    if (_2065)\n    {\n        _2071 = _2058 <= 1.0;\n    }\n    else\n    {\n        _2071 = _2065;\n    }\n    bool _2077;\n    if (_2071)\n    {\n        _2077 = _2048.y <= 1.0;\n    }\n    else\n    {\n        _2077 = _2071;\n    }\n    bool _2084;\n    if (_2077)\n    {\n        _2084 = _2055.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2084 = _2077;\n    }\n    vec3 _2085;\n    if (_2084)\n    {\n        _2085 = (_2055.xyz / vec3(_2055.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2085 = vec3(0.0);\n    }\n    return _2085;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _185 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_185.x * 255.0) + 0.5) * 256.0) + floor((_185.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _287 = floor(tt);\n    float _297 = _287 - (1024.0 * floor(_287 * 0.0009765625));\n    float _300 = _297 + 1.0;\n    float i1 = _300;\n    if (_300 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _297;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _287);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _337 = length(d);\n    float result = 1.0;\n    if (_337 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _348 = atan(d.y, d.x);\n        float a = _348;\n        float _351;\n        if (_348 < 0.0)\n        {\n            _351 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _351 = a;\n        }\n        a = _351;\n        float _361 = _351 * 162.9746551513671875;\n        float _370 = min((size * 10.0) / _337, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _396 = floor(_361 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _370));\n            float param = v;\n            float param_1 = _396 - (1024.0 * floor(_396 * 0.0009765625));\n            float _410 = shadow_texel(param, param_1) * radius;\n            if (_410 < _337)\n            {\n                sum += _410;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _442 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _337)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _460 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _466 = 1.0 - (0.800000011920928955078125 * abs(_460));\n                float param_2 = v;\n                float param_3 = _361 + (_460 * _442);\n                float param_4 = _337;\n                float param_5 = radius;\n                acc += (_466 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _466;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _209 = length(d);\n    if (_209 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _222 = atan(d.y, d.x);\n    float a = _222;\n    float _225;\n    if (_222 < 0.0)\n    {\n        _225 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _225 = a;\n    }\n    a = _225;\n    float _237 = _225 * 162.9746551513671875;\n    float _242 = min(floor(_237), 1023.0);\n    float _249 = _242 + 1.0;\n    float i1 = _249;\n    if (_249 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _242;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _209) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _209) + 0.5, 0.0, 1.0), _237 - _242);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _547 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _551 = _547.x + 0.5;\n    vec2 c = vec2(_551, 0.5 - _547.y);\n    bool _559 = _551 >= 0.0;\n    bool _565;\n    if (_559)\n    {\n        _565 = c.x <= 1.0;\n    }\n    else\n    {\n        _565 = _559;\n    }\n    bool _571;\n    if (_565)\n    {\n        _571 = c.y >= 0.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    vec2 _579 = c;\n    vec2 _584 = clamp(_579, vec2(0.001953125), vec2(0.998046875));\n    c = _584;\n    return vec3(cell.x + (_584.x * cell.w), cell.y + (_584.y * cell.z), float(_577));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2023 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2023.xy, 0.0);\n    return cookie_value(param_3) * _2023.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2107 = quad_fs_params[0].y > 0.5;\n    if (_2107)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2131 = fa_tex_fix(param, param_1);\n        vec3 _2134 = (_2131 * 2.0) - vec3(1.0);\n        float _2141 = cos(params.y);\n        float _2143 = sin(params.y);\n        n = normalize(vec3((vec2(_2141, _2143) * _2134.x) + ((vec2(-_2143, _2141) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2134.y), max(_2134.z, 0.0500000007450580596923828125)));\n    }\n    bool _2176 = !_2107;\n    bool _2182;\n    if (_2176)\n    {\n        _2182 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2182 = _2176;\n    }\n    vec3 _2185;\n    if (_2182)\n    {\n        _2185 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2185 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2185;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2210;\n    if (_2182)\n    {\n        _2210 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2210 = _2182;\n    }\n    if (_2210)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2336;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2247;\n        if (!_2182)\n        {\n            _2247 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2247 = _2182;\n        }\n        if (_2247)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2273 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2273) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2292 = vec3(_2273, quad_fs_params[i * 1 + 5].z);\n            l = _2292 / vec3(max(length(_2292), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2273;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2273;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2107)\n        {\n            _2336 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2336 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2336));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _720 = fa_srgb_to_linear(param);\n        c = _720;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2586 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2590 = uv * _2586;\n    float _2596 = _2586.x;\n    float _2598 = _2586.y;\n    float _2600 = clamp(shape_rs.x, 0.0, min(_2596, _2598));\n    vec2 _2611 = (abs(_2590) - _2586) + vec2(_2600);\n    float d = (length(max(_2611, vec2(0.0))) + min(max(_2611.x, _2611.y), 0.0)) - _2600;\n    float ax = params.y;\n    bool _2632 = params.y > 15.0;\n    if (_2632)\n    {\n        ax -= 20.0;\n    }\n    float _2643;\n    if (ax <= (-1.5))\n    {\n        _2643 = (-2.0) - ax;\n    }\n    else\n    {\n        _2643 = 0.0;\n    }\n    if (_2643 > 0.0)\n    {\n        float _2657 = _2643 * 0.5;\n        d = abs(d + _2657) - _2657;\n    }\n    float _2665 = fwidth(d);\n    float _2666 = max(_2665, 9.9999997473787516355514526367188e-05);\n    float _2676 = clamp(0.5 - (d / max(shape_rs.y, _2666)), 0.0, 1.0);\n    float _2681;\n    if (shape_rs.y > _2666)\n    {\n        _2681 = (_2676 * _2676) * (3.0 - (2.0 * _2676));\n    }\n    else\n    {\n        _2681 = _2676;\n    }\n    vec4 c = color;\n    bool _2701 = (_2643 <= 0.0) && (ax > (-0.5));\n    if (_2701)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2716 = cos(ax);\n            float _2718 = sin(ax);\n            g = ((dot(_2590, vec2(_2716, _2718)) / max((abs(_2716) * _2596) + (abs(_2718) * _2598), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2632)\n        {\n            vec4 _2761 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2761;\n            vec3 param = _2761.xyz;\n            float param_1 = xform.y;\n            vec3 _2768 = fa_tex_fix(param, param_1);\n            vec4 _3611 = c;\n            _3611.x = _2768.x;\n            _3611.y = _2768.y;\n            _3611.z = _2768.z;\n            c = _3611;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2780 = scene_rgb(param_2);\n            vec4 _2805 = mix(vec4(color.xyz * color.w, color.w), vec4(_2780 * color2.w, color2.w), vec4(g));\n            float _2807 = _2805.w;\n            vec3 _2809;\n            if (_2807 > 9.9999997473787516355514526367188e-06)\n            {\n                _2809 = _2805.xyz / vec3(_2807);\n            }\n            else\n            {\n                _2809 = color.xyz;\n            }\n            c = vec4(_2809, _2807);\n        }\n    }\n    vec4 _3620 = c;\n    _3620.w = _3620.w * _2681;\n    c = _3620;\n    if (_2701 || (shape_rs.y > 0.0))\n    {\n        float _2850 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2859 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2859 + vec3(_2850 * 0.0039215688593685626983642578125);\n            vec3 _2865 = fa_srgb_to_linear(param_4);\n            vec4 _3623 = c;\n            _3623.x = _2865.x;\n            _3623.y = _2865.y;\n            _3623.z = _2865.z;\n            c = _3623;\n        }\n        else\n        {\n            vec4 _2875 = c;\n            vec3 _2878 = _2875.xyz + vec3(_2850 * 0.0039215688593685626983642578125);\n            vec4 _3630 = _2875;\n            _3630.x = _2878.x;\n            _3630.y = _2878.y;\n            _3630.z = _2878.z;\n            c = _3630;\n        }\n        vec4 _3635 = c;\n        _3635.w = clamp(_3635.w + ((_2850 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3635.w)), 0.0, 1.0);\n        c = _3635;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2373 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2375 = texture(tex_smp, uv - _2373);\n    float _2376 = _2375.w;\n    vec4 _2386 = texture(tex_smp, uv + _2373);\n    float _2387 = _2386.w;\n    vec2 _2395 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2397 = texture(tex_smp, uv - _2395);\n    float _2398 = _2397.w;\n    vec4 _2408 = texture(tex_smp, uv + _2395);\n    float _2409 = _2408.w;\n    float _2424 = _2376 - _2387;\n    float _2427 = _2409 - _2398;\n    float _2437 = cos(params.y);\n    float _2439 = sin(params.y);\n    vec2 _2465 = ((vec2(_2437, _2439) * _2424) + ((vec2(-_2439, _2437) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2427)) / vec2(max(length(vec2(_2424, _2427)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2511 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2514 = length(_2511);\n            att = pow(clamp(1.0 - (_2514 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2511 / vec2(max(_2514, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2511;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2511;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2465, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2376, _2387), min(_2398, _2409))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _784 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _788 = _784.y;\n    return vec2(_784.x, mix(_788, 1.0 - _788, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _824 = base_mode < 0.5;\n    bool _835;\n    if (!_824)\n    {\n        _835 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _835 = _824;\n    }\n    float _836;\n    if (_835)\n    {\n        _836 = shape_half.x;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _836);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _753 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _755 = _753.y;\n    _753.y = mix(_755, 1.0 - _755, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_753, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[58].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _941 = p.x >= lo.x;\n    bool _949;\n    if (_941)\n    {\n        _949 = p.y >= lo.y;\n    }\n    else\n    {\n        _949 = _941;\n    }\n    bool _957;\n    if (_949)\n    {\n        _957 = p.x <= hi.x;\n    }\n    else\n    {\n        _957 = _949;\n    }\n    bool _965;\n    if (_957)\n    {\n        _965 = p.y <= hi.y;\n    }\n    else\n    {\n        _965 = _957;\n    }\n    return _965 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1141 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1151 = _1141 + vec3(dot(_1141, _1141.yzx + vec3(33.3300018310546875)));\n    return fract((_1151.x + _1151.y) * _1151.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1165 = floor(p);\n    vec2 _1168 = fract(p);\n    vec2 _1176 = (_1168 * _1168) * (vec2(3.0) - (_1168 * 2.0));\n    vec2 param = _1165;\n    vec2 param_1 = _1165 + vec2(1.0, 0.0);\n    float _1187 = _1176.x;\n    vec2 param_2 = _1165 + vec2(0.0, 1.0);\n    vec2 param_3 = _1165 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1187), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1187), _1176.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _974 = float((i % 3) - 1);\n    vec2 d = vec2(_974, float((i / 3) - 1));\n    bool _982 = _974 != 0.0;\n    bool _988;\n    if (_982)\n    {\n        _988 = d.y != 0.0;\n    }\n    else\n    {\n        _988 = _982;\n    }\n    if (_988 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _1051;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _1017 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _1017;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1017) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1049 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1051 = min(m, _1049);\n            }\n            else\n            {\n                _1051 = max(m, _1049);\n            }\n            m = _1051;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1084 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1090 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1084) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1090 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1234 = int(fa_fx_v + 0.5);\n    int t = _1234;\n    int param = _1234;\n    vec4 _1238 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1243 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1248 = fa_fx_texel(param_2);\n    t += 3;\n    int _1255 = int(_1238.x + 0.5);\n    vec2 _1258 = _1248.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1262 = _1243.xy;\n    vec2 lo = _1262;\n    vec2 _1265 = _1243.zw;\n    vec2 hi = _1265;\n    if (_1238.y > 0.5)\n    {\n        vec2 _1280 = floor(((uv - _1262) / _1265) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1280;\n        vec2 _1287 = _1262 + (_1280 * _1265);\n        lo = _1287;\n        hi = _1287 + _1248.zw;\n    }\n    vec2 _1302 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1307 = _1258 * 0.00999999977648258209228515625;\n    vec2 _1308 = lo - _1307;\n    vec2 _1313 = hi + _1307;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1334 = (_1255 & 1) != 0;\n    if (_1334)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1348 = (_1255 & 2) != 0;\n    if (_1348)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1362 = (_1255 & 4) != 0;\n    if (_1362)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1372 = (_1255 & 8) != 0;\n    if (_1372)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1386 = (_1255 & 16) != 0;\n    if (_1386)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1401 = (_1255 & 32) != 0;\n    if (_1401)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1416 = (_1255 & 64) != 0;\n    if (_1416)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1435 = (_1255 & 128) != 0;\n    if (_1435)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1452 = uv.x >= _1308.x;\n    bool _1460;\n    if (_1452)\n    {\n        _1460 = uv.y >= _1308.y;\n    }\n    else\n    {\n        _1460 = _1452;\n    }\n    bool _1468;\n    if (_1460)\n    {\n        _1468 = uv.x <= _1313.x;\n    }\n    else\n    {\n        _1468 = _1460;\n    }\n    bool _1476;\n    if (_1468)\n    {\n        _1476 = uv.y <= _1313.y;\n    }\n    else\n    {\n        _1476 = _1468;\n    }\n    float _1479;\n    if (_1476)\n    {\n        _1479 = c.w;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    float alpha = _1479;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1308;\n    vec2 param_21 = _1313;\n    float _1496 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1255 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1258) / vec2(max(_1238.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1401)\n    {\n        float _1538 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1545 = smoothstep(_1538, _1538 + 0.0199999995529651641845703125, n);\n        float _1549 = _1538 + dis_b.x;\n        alpha *= _1545;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1569 = scene_rgb(param_23);\n        rgb = mix(rgb, _1569, vec3(((1.0 - smoothstep(_1549, _1549 + 0.0199999995529651641845703125, n)) * _1545) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1416)\n    {\n        float _1608 = ((dot(_1302 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1619 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1625 = smoothstep(_1619, _1619 + 0.0199999995529651641845703125, _1608);\n        float _1629 = _1619 + burn_c.x;\n        alpha *= _1625;\n        vec3 _1669 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1673 = scene_rgb(param_24);\n        vec3 _1676 = mix(_1669, _1673, vec3((((1.0 - smoothstep(_1629, _1629 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1608)) * _1625) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1676;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1681 = scene_rgb(param_25);\n        rgb = mix(_1676, _1681, vec3(((1.0 - smoothstep(_1629, _1629 + 0.0199999995529651641845703125, _1608)) * _1625) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1348)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1308;\n        vec2 param_28 = _1313;\n        vec2 param_29 = _1258;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1714 = scene_rgb(param_32);\n        rgb = mix(rgb, _1714, vec3((_1496 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1362)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1733 = scene_rgb(param_33);\n        rgb = mix(rgb, _1733, vec3(flash_a.w));\n    }\n    if (_1372)\n    {\n        float _1766 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1772 = 0.5 * _1766;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1790 = scene_rgb(param_34);\n        rgb = mix(rgb, _1790, vec3((1.0 - smoothstep(0.0, _1772, abs(((dot(_1302 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1766, 1.0 + _1772, shine_b.x)))) * shine_a.w));\n    }\n    float _1801 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1435)\n    {\n        vec2 _1819 = uv - (shad_b.xy * _1258);\n        vec2 param_35 = _1819;\n        vec2 param_36 = _1308;\n        vec2 param_37 = _1313;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1819 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1258);\n            vec2 param_41 = _1308;\n            vec2 param_42 = _1313;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1869 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1801;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1873 = scene_rgb(param_43);\n        acc = vec4(_1873 * _1869, _1869);\n    }\n    if (_1386)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1308;\n        vec2 param_46 = _1313;\n        vec2 param_47 = _1258;\n        float param_48 = glow_b.x;\n        float _1904 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1801;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1908 = scene_rgb(param_49);\n        acc = vec4(_1908 * _1904, _1904) + (acc * (1.0 - _1904));\n    }\n    if (_1334)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1308;\n        vec2 param_52 = _1313;\n        vec2 param_53 = _1258;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1948 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1496)) * outl_a.w) * _1801;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1952 = scene_rgb(param_56);\n        acc = vec4(_1952 * _1948, _1948) + (acc * (1.0 - _1948));\n    }\n    vec4 _1973 = acc;\n    vec4 _1977 = vec4(rgb * alpha, alpha) + (_1973 * (1.0 - alpha));\n    acc = _1977;\n    vec3 _1982;\n    if (_1977.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1982 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1982 = rgb;\n    }\n    return vec4(_1982, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2905 = params.x > 31.5;\n    if (_2905)\n    {\n        mode -= 32.0;\n    }\n    float _2913 = mode;\n    bool _2915 = _2913 > 15.5;\n    if (_2915)\n    {\n        mode -= 16.0;\n    }\n    float _2923 = mode;\n    bool _2925 = _2923 > 7.5;\n    if (_2925)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2915)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2915)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2987 = tex_color(param_5);\n                vec4 _2989 = _2987 * color;\n                vec4 param_6 = _2989;\n                float param_7 = mode;\n                float _2996 = _2989.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2996);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2996;\n                    float param_9 = mode;\n                    vec4 _3012 = frag_color;\n                    vec3 _3014 = _3012.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _3014.x;\n                    frag_color.y = _3014.y;\n                    frag_color.z = _3014.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3044 = length(uv);\n                    float _3047 = fwidth(_3044);\n                    float _3048 = max(_3047, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3044) / _3048) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3044) / _3048) + 0.5, 0.0, 1.0) * clamp(((_3044 - params.y) / _3048) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3088 = clamp(1.0 - _3044, 0.0, 1.0);\n                            cov = (_3088 * _3088) * (3.0 - (2.0 * _3088));\n                        }\n                    }\n                    vec3 _3097;\n                    if (_2915)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3097 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3097 = color.xyz;\n                    }\n                    frag_color = vec4(_3097, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3151 = fa_tex_fix(param_12, param_13);\n            e *= _3151;\n        }\n        vec4 _3155 = frag_color;\n        vec3 _3157 = _3155.xyz + e;\n        frag_color.x = _3157.x;\n        frag_color.y = _3157.y;\n        frag_color.z = _3157.z;\n    }\n    float param_14 = mode;\n    vec4 _3487 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3487);\n    fragment(param_15, param_16);\n    _3487 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2905)\n    {\n        vec4 _3190 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3195 = scene_rgb(param_18);\n        vec3 _3199 = mix(_3190.xyz, _3195, vec3(color2.w));\n        frag_color.x = _3199.x;\n        frag_color.y = _3199.y;\n        frag_color.z = _3199.z;\n    }\n    if (_2925)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3222 = quad_fs_params[53].w > 0.0;\n    bool _3229;\n    if (!_3222)\n    {\n        _3229 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        vec3 _3242 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3248 = dot(_3242, quad_fs_params[55].xyz);\n        bool _3252 = quad_fs_params[55].w > 0.5;\n        float _3253;\n        if (_3252)\n        {\n            _3253 = _3248;\n        }\n        else\n        {\n            _3253 = length(_3242);\n        }\n        float _3265 = _3253 - quad_fs_params[54].x;\n        if (_3265 > 0.0)\n        {\n            float _3274 = quad_fs_params[53].w * _3265;\n            float tau = _3274 * _3274;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3290;\n                if (_3252)\n                {\n                    _3290 = world_xy.y - (quad_fs_params[55].y * _3248);\n                }\n                else\n                {\n                    _3290 = quad_fs_params[56].y;\n                }\n                float _3311 = mix(_3290, world_xy.y, clamp(quad_fs_params[54].x / _3253, 0.0, 1.0));\n                float _3315 = world_xy.y - _3311;\n                float _3320 = _3311 - quad_fs_params[54].z;\n                float _3325 = world_xy.y - quad_fs_params[54].z;\n                bool _3328 = _3320 <= 0.0;\n                bool _3329 = !_3328;\n                bool _3335;\n                if (_3329)\n                {\n                    _3335 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3335 = _3328;\n                }\n                float _3336;\n                if (_3335)\n                {\n                    _3336 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3336 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3320, 80.0));\n                }\n                bool _3363;\n                if (_3329)\n                {\n                    _3363 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3363 = _3328;\n                }\n                float _3364;\n                if (_3363)\n                {\n                    _3364 = quad_fs_params[54].y * _3320;\n                }\n                else\n                {\n                    _3364 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3320, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3389 = _3325 <= 0.0;\n                bool _3396;\n                if (!_3389)\n                {\n                    _3396 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3396 = _3389;\n                }\n                float _3397;\n                if (_3396)\n                {\n                    _3397 = quad_fs_params[54].y * _3325;\n                }\n                else\n                {\n                    _3397 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3325, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3424;\n                if (abs(_3315) < 0.001000000047497451305389404296875)\n                {\n                    _3424 = _3336;\n                }\n                else\n                {\n                    _3424 = (_3397 - _3364) / _3315;\n                }\n                tau += (_3265 * max(_3424, 0.0));\n            }\n            vec4 _3447 = frag_color;\n            vec3 _3455 = mix(_3447.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3455.x;\n            frag_color.y = _3455.y;\n            frag_color.z = _3455.z;\n        }\n    }\n}\n\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_851",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _191 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _195 = _191.y;\n    return vec2(_191.x, mix(_195, 1.0 - _195, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _247);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[58].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nvoid main()\n{\n    vec4 _330 = texture(tex_smp, uv);\n    vec3 param = _330.xyz;\n    float param_1 = xform.y;\n    vec3 _341 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_341, _330.w) * color;\n    float param_2 = 0.0;\n    vec4 _395 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_395);\n    fragment(param_3, param_4);\n    _395 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_263",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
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
