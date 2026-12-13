{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "01f09b975810a8f0bc56efb1dc37ecf4e04fb9e88c225db8e7d888c450f39fcc",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D normal_tex_smp;\nlayout(binding = 2) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 3) uniform sampler2D light_tex_light_smp;\nlayout(binding = 4) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 5) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 6) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 7) uniform sampler2D fa_fx_tex_fa_fx_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in vec4 fa_inst_v0;\nlayout(location = 10) flat in vec4 fa_inst_v1;\nlayout(location = 11) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nfloat shift;\nvec4 tint;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _681 = fa_linear_to_srgb(param);\n        c = _681;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _689 = fa_srgb_to_linear(param_1);\n            c = _689;\n        }\n    }\n    return c;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _700 = texture(tex_smp, p);\n    vec3 param = _700.xyz;\n    float param_1 = xform.y;\n    vec3 _710 = fa_tex_fix(param, param_1);\n    return vec4(_710, _700.w);\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _1994 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2001 = textureLod(fx_gi_tex_light_smp, _1994, 0.0);\n    float _2004 = _1994.x;\n    bool _2005 = _2004 >= 0.0;\n    bool _2011;\n    if (_2005)\n    {\n        _2011 = _1994.y >= 0.0;\n    }\n    else\n    {\n        _2011 = _2005;\n    }\n    bool _2017;\n    if (_2011)\n    {\n        _2017 = _2004 <= 1.0;\n    }\n    else\n    {\n        _2017 = _2011;\n    }\n    bool _2023;\n    if (_2017)\n    {\n        _2023 = _1994.y <= 1.0;\n    }\n    else\n    {\n        _2023 = _2017;\n    }\n    bool _2030;\n    if (_2023)\n    {\n        _2030 = _2001.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2030 = _2023;\n    }\n    vec3 _2031;\n    if (_2030)\n    {\n        _2031 = (_2001.xyz / vec3(_2001.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2031 = vec3(0.0);\n    }\n    return _2031;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _191 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_191.x * 255.0) + 0.5) * 256.0) + floor((_191.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _293 = floor(tt);\n    float _303 = _293 - (1024.0 * floor(_293 * 0.0009765625));\n    float _306 = _303 + 1.0;\n    float i1 = _306;\n    if (_306 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _303;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _293);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _343 = length(d);\n    float result = 1.0;\n    if (_343 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _354 = atan(d.y, d.x);\n        float a = _354;\n        float _357;\n        if (_354 < 0.0)\n        {\n            _357 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _357 = a;\n        }\n        a = _357;\n        float _367 = _357 * 162.9746551513671875;\n        float _376 = min((size * 10.0) / _343, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _402 = floor(_367 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _376));\n            float param = v;\n            float param_1 = _402 - (1024.0 * floor(_402 * 0.0009765625));\n            float _416 = shadow_texel(param, param_1) * radius;\n            if (_416 < _343)\n            {\n                sum += _416;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _448 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _343)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _466 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _472 = 1.0 - (0.800000011920928955078125 * abs(_466));\n                float param_2 = v;\n                float param_3 = _367 + (_466 * _448);\n                float param_4 = _343;\n                float param_5 = radius;\n                acc += (_472 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _472;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _215 = length(d);\n    if (_215 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _228 = atan(d.y, d.x);\n    float a = _228;\n    float _231;\n    if (_228 < 0.0)\n    {\n        _231 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _231 = a;\n    }\n    a = _231;\n    float _243 = _231 * 162.9746551513671875;\n    float _248 = min(floor(_243), 1023.0);\n    float _255 = _248 + 1.0;\n    float i1 = _255;\n    if (_255 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _248;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _215) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _215) + 0.5, 0.0, 1.0), _243 - _248);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _553 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _557 = _553.x + 0.5;\n    vec2 c = vec2(_557, 0.5 - _553.y);\n    bool _565 = _557 >= 0.0;\n    bool _571;\n    if (_565)\n    {\n        _571 = c.x <= 1.0;\n    }\n    else\n    {\n        _571 = _565;\n    }\n    bool _577;\n    if (_571)\n    {\n        _577 = c.y >= 0.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    vec2 _585 = c;\n    vec2 _590 = clamp(_585, vec2(0.001953125), vec2(0.998046875));\n    c = _590;\n    return vec3(cell.x + (_590.x * cell.w), cell.y + (_590.y * cell.z), float(_583));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _1968 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _1968.xy, 0.0);\n    return cookie_value(param_3) * _1968.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2053 = quad_fs_params[0].y > 0.5;\n    if (_2053)\n    {\n        vec3 param = texture(normal_tex_smp, (uv * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _2077 = fa_tex_fix(param, param_1);\n        vec3 _2080 = (_2077 * 2.0) - vec3(1.0);\n        float _2087 = cos(params.y);\n        float _2089 = sin(params.y);\n        n = normalize(vec3((vec2(_2087, _2089) * _2080.x) + ((vec2(-_2089, _2087) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2080.y), max(_2080.z, 0.0500000007450580596923828125)));\n    }\n    bool _2122 = !_2053;\n    bool _2128;\n    if (_2122)\n    {\n        _2128 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _2128 = _2122;\n    }\n    vec3 _2131;\n    if (_2128)\n    {\n        _2131 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _2131 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _2131;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _2156;\n    if (_2128)\n    {\n        _2156 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _2156 = _2128;\n    }\n    if (_2156)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _2282;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _2193;\n        if (!_2128)\n        {\n            _2193 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _2193 = _2128;\n        }\n        if (_2193)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _2219 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_2219) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _2238 = vec3(_2219, quad_fs_params[i * 1 + 5].z);\n            l = _2238 / vec3(max(length(_2238), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_2219;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_2219;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2053)\n        {\n            _2282 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _2282 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _2282));\n    }\n    return base.xyz * total;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _726 = fa_srgb_to_linear(param);\n        c = _726;\n    }\n    return c;\n}\n\nvec4 shape_color()\n{\n    vec2 _2532 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _2536 = uv * _2532;\n    float _2542 = _2532.x;\n    float _2544 = _2532.y;\n    float _2546 = clamp(shape_rs.x, 0.0, min(_2542, _2544));\n    vec2 _2557 = (abs(_2536) - _2532) + vec2(_2546);\n    float d = (length(max(_2557, vec2(0.0))) + min(max(_2557.x, _2557.y), 0.0)) - _2546;\n    float ax = params.y;\n    bool _2578 = params.y > 15.0;\n    if (_2578)\n    {\n        ax -= 20.0;\n    }\n    float _2589;\n    if (ax <= (-1.5))\n    {\n        _2589 = (-2.0) - ax;\n    }\n    else\n    {\n        _2589 = 0.0;\n    }\n    if (_2589 > 0.0)\n    {\n        float _2603 = _2589 * 0.5;\n        d = abs(d + _2603) - _2603;\n    }\n    float _2611 = fwidth(d);\n    float _2612 = max(_2611, 9.9999997473787516355514526367188e-05);\n    float _2622 = clamp(0.5 - (d / max(shape_rs.y, _2612)), 0.0, 1.0);\n    float _2627;\n    if (shape_rs.y > _2612)\n    {\n        _2627 = (_2622 * _2622) * (3.0 - (2.0 * _2622));\n    }\n    else\n    {\n        _2627 = _2622;\n    }\n    vec4 c = color;\n    bool _2647 = (_2589 <= 0.0) && (ax > (-0.5));\n    if (_2647)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _2662 = cos(ax);\n            float _2664 = sin(ax);\n            g = ((dot(_2536, vec2(_2662, _2664)) / max((abs(_2662) * _2542) + (abs(_2664) * _2544), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_2578)\n        {\n            vec4 _2707 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _2707;\n            vec3 param = _2707.xyz;\n            float param_1 = xform.y;\n            vec3 _2714 = fa_tex_fix(param, param_1);\n            vec4 _3556 = c;\n            _3556.x = _2714.x;\n            _3556.y = _2714.y;\n            _3556.z = _2714.z;\n            c = _3556;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _2726 = scene_rgb(param_2);\n            vec4 _2751 = mix(vec4(color.xyz * color.w, color.w), vec4(_2726 * color2.w, color2.w), vec4(g));\n            float _2753 = _2751.w;\n            vec3 _2755;\n            if (_2753 > 9.9999997473787516355514526367188e-06)\n            {\n                _2755 = _2751.xyz / vec3(_2753);\n            }\n            else\n            {\n                _2755 = color.xyz;\n            }\n            c = vec4(_2755, _2753);\n        }\n    }\n    vec4 _3565 = c;\n    _3565.w = _3565.w * _2627;\n    c = _3565;\n    if (_2647 || (shape_rs.y > 0.0))\n    {\n        float _2796 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _2805 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _2805 + vec3(_2796 * 0.0039215688593685626983642578125);\n            vec3 _2811 = fa_srgb_to_linear(param_4);\n            vec4 _3568 = c;\n            _3568.x = _2811.x;\n            _3568.y = _2811.y;\n            _3568.z = _2811.z;\n            c = _3568;\n        }\n        else\n        {\n            vec4 _2821 = c;\n            vec3 _2824 = _2821.xyz + vec3(_2796 * 0.0039215688593685626983642578125);\n            vec4 _3575 = _2821;\n            _3575.x = _2824.x;\n            _3575.y = _2824.y;\n            _3575.z = _2824.z;\n            c = _3575;\n        }\n        vec4 _3580 = c;\n        _3580.w = clamp(_3580.w + ((_2796 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _3580.w)), 0.0, 1.0);\n        c = _3580;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _2319 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _2321 = texture(tex_smp, uv - _2319);\n    float _2322 = _2321.w;\n    vec4 _2332 = texture(tex_smp, uv + _2319);\n    float _2333 = _2332.w;\n    vec2 _2341 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _2343 = texture(tex_smp, uv - _2341);\n    float _2344 = _2343.w;\n    vec4 _2354 = texture(tex_smp, uv + _2341);\n    float _2355 = _2354.w;\n    float _2370 = _2322 - _2333;\n    float _2373 = _2355 - _2344;\n    float _2383 = cos(params.y);\n    float _2385 = sin(params.y);\n    vec2 _2411 = ((vec2(_2383, _2385) * _2370) + ((vec2(-_2385, _2383) * ((mode > 5.5) ? (-1.0) : 1.0)) * _2373)) / vec2(max(length(vec2(_2370, _2373)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _2457 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _2460 = length(_2457);\n            att = pow(clamp(1.0 - (_2460 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _2457 / vec2(max(_2460, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_2457;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_2457;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_2411, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_2322, _2333), min(_2344, _2355))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _755 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _759 = _755.y;\n    return vec2(_755.x, mix(_759, 1.0 - _759, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _797 = base_mode < 0.5;\n    bool _808;\n    if (!_797)\n    {\n        _808 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _808 = _797;\n    }\n    float _809;\n    if (_808)\n    {\n        _809 = shape_half.x;\n    }\n    else\n    {\n        _809 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _809);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    shift = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _732 = scene_rgb(param);\n    return _732;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = tint.xyz;\n    vec3 _837 = fa_scene_rgb(param) * fa_material[0].x;\n    s.color.x = _837.x;\n    s.color.y = _837.y;\n    s.color.z = _837.z;\n}\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _883 = p.x >= lo.x;\n    bool _891;\n    if (_883)\n    {\n        _891 = p.y >= lo.y;\n    }\n    else\n    {\n        _891 = _883;\n    }\n    bool _899;\n    if (_891)\n    {\n        _899 = p.x <= hi.x;\n    }\n    else\n    {\n        _899 = _891;\n    }\n    bool _907;\n    if (_899)\n    {\n        _907 = p.y <= hi.y;\n    }\n    else\n    {\n        _907 = _899;\n    }\n    return _907 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1083 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1093 = _1083 + vec3(dot(_1083, _1083.yzx + vec3(33.3300018310546875)));\n    return fract((_1093.x + _1093.y) * _1093.z);\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1107 = floor(p);\n    vec2 _1110 = fract(p);\n    vec2 _1118 = (_1110 * _1110) * (vec2(3.0) - (_1110 * 2.0));\n    vec2 param = _1107;\n    vec2 param_1 = _1107 + vec2(1.0, 0.0);\n    float _1129 = _1118.x;\n    vec2 param_2 = _1107 + vec2(0.0, 1.0);\n    vec2 param_3 = _1107 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1129), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1129), _1118.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _916 = float((i % 3) - 1);\n    vec2 d = vec2(_916, float((i / 3) - 1));\n    bool _924 = _916 != 0.0;\n    bool _930;\n    if (_924)\n    {\n        _930 = d.y != 0.0;\n    }\n    else\n    {\n        _930 = _924;\n    }\n    if (_930 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest)\n{\n    float m = float(lowest);\n    float _993;\n    for (int k = 1; k <= 3; k++)\n    {\n        float _959 = (w * float(k)) * 0.3333333432674407958984375;\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = _959;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _959) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _991 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _993 = min(m, _991);\n            }\n            else\n            {\n                _993 = max(m, _991);\n            }\n            m = _993;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius)\n{\n    float s = 0.0;\n    for (int k = 1; k <= 6; k++)\n    {\n        float _1026 = (radius * float(k)) * 0.16666667163372039794921875;\n        float _1032 = 1.0 - (float(k - 1) * 0.16666667163372039794921875);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param = i;\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1026) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1032 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return s * 0.071428574621677398681640625;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    int _1177 = int(fa_fx_v + 0.5);\n    int t = _1177;\n    int param = _1177;\n    vec4 _1181 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1186 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1191 = fa_fx_texel(param_2);\n    t += 3;\n    int _1198 = int(_1181.x + 0.5);\n    vec2 _1201 = _1191.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1206 = _1186.xy;\n    vec2 lo = _1206;\n    vec2 _1209 = _1186.zw;\n    vec2 hi = _1209;\n    if (_1181.y > 0.5)\n    {\n        vec2 _1224 = floor(((uv - _1206) / _1209) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1224;\n        vec2 _1231 = _1206 + (_1224 * _1209);\n        lo = _1231;\n        hi = _1231 + _1191.zw;\n    }\n    vec2 _1246 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _1251 = _1201 * 0.00999999977648258209228515625;\n    vec2 _1252 = lo - _1251;\n    vec2 _1257 = hi + _1251;\n    vec4 outl_a = vec4(0.0);\n    vec4 outl_b = vec4(0.0);\n    vec4 inner_a = vec4(0.0);\n    vec4 inner_b = vec4(0.0);\n    vec4 flash_a = vec4(0.0);\n    vec4 shine_a = vec4(0.0);\n    vec4 shine_b = vec4(0.0);\n    vec4 glow_a = vec4(0.0);\n    vec4 glow_b = vec4(0.0);\n    vec4 dis_a = vec4(0.0);\n    vec4 dis_b = vec4(0.0);\n    vec4 burn_a = vec4(0.0);\n    vec4 burn_b = vec4(0.0);\n    vec4 burn_c = vec4(0.0);\n    vec4 shad_a = vec4(0.0);\n    vec4 shad_b = vec4(0.0);\n    bool _1278 = (_1198 & 1) != 0;\n    if (_1278)\n    {\n        int param_3 = t;\n        outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    bool _1292 = (_1198 & 2) != 0;\n    if (_1292)\n    {\n        int param_5 = t;\n        inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    bool _1306 = (_1198 & 4) != 0;\n    if (_1306)\n    {\n        int param_7 = t;\n        flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    bool _1317 = (_1198 & 8) != 0;\n    if (_1317)\n    {\n        int param_8 = t;\n        shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    bool _1331 = (_1198 & 16) != 0;\n    if (_1331)\n    {\n        int param_10 = t;\n        glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    bool _1346 = (_1198 & 32) != 0;\n    if (_1346)\n    {\n        int param_12 = t;\n        dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    bool _1361 = (_1198 & 64) != 0;\n    if (_1361)\n    {\n        int param_14 = t;\n        burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    bool _1380 = (_1198 & 128) != 0;\n    if (_1380)\n    {\n        int param_17 = t;\n        shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1397 = uv.x >= _1252.x;\n    bool _1405;\n    if (_1397)\n    {\n        _1405 = uv.y >= _1252.y;\n    }\n    else\n    {\n        _1405 = _1397;\n    }\n    bool _1413;\n    if (_1405)\n    {\n        _1413 = uv.x <= _1257.x;\n    }\n    else\n    {\n        _1413 = _1405;\n    }\n    bool _1421;\n    if (_1413)\n    {\n        _1421 = uv.y <= _1257.y;\n    }\n    else\n    {\n        _1421 = _1413;\n    }\n    float _1424;\n    if (_1421)\n    {\n        _1424 = c.w;\n    }\n    else\n    {\n        _1424 = 0.0;\n    }\n    float alpha = _1424;\n    vec3 rgb = c.xyz;\n    vec2 param_19 = uv;\n    vec2 param_20 = _1252;\n    vec2 param_21 = _1257;\n    float _1441 = fa_fx_a(param_19, param_20, param_21);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((_1198 & 96) != 0)\n    {\n        vec2 param_22 = (floor(abs(uv - lo) / _1201) / vec2(max(_1181.z, 0.5))) + (cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_22);\n    }\n    if (_1346)\n    {\n        float _1483 = mix(-dis_b.x, 1.0, dis_a.w);\n        float _1490 = smoothstep(_1483, _1483 + 0.0199999995529651641845703125, n);\n        float _1494 = _1483 + dis_b.x;\n        alpha *= _1490;\n        vec3 param_23 = dis_a.xyz;\n        vec3 _1514 = scene_rgb(param_23);\n        rgb = mix(rgb, _1514, vec3(((1.0 - smoothstep(_1494, _1494 + 0.0199999995529651641845703125, n)) * _1490) * dis_b.y));\n        fade *= (1.0 - dis_a.w);\n    }\n    if (_1361)\n    {\n        float _1553 = ((dot(_1246 - vec2(0.5), burn_c.yz) / ((abs(burn_c.y) + abs(burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _1564 = mix((-0.1500000059604644775390625) - burn_c.x, 1.14999997615814208984375, burn_a.w);\n        float _1570 = smoothstep(_1564, _1564 + 0.0199999995529651641845703125, _1553);\n        float _1574 = _1564 + burn_c.x;\n        alpha *= _1570;\n        vec3 _1614 = rgb;\n        vec3 param_24 = burn_b.xyz;\n        vec3 _1618 = scene_rgb(param_24);\n        vec3 _1621 = mix(_1614, _1618, vec3((((1.0 - smoothstep(_1574, _1574 + max(2.0 * burn_c.x, 0.00999999977648258209228515625), _1553)) * _1570) * burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, burn_a.w)));\n        rgb = _1621;\n        vec3 param_25 = burn_a.xyz;\n        vec3 _1626 = scene_rgb(param_25);\n        rgb = mix(_1621, _1626, vec3(((1.0 - smoothstep(_1574, _1574 + 0.0199999995529651641845703125, _1553)) * _1570) * burn_c.w));\n        fade *= (1.0 - burn_a.w);\n    }\n    if (_1292)\n    {\n        vec2 param_26 = uv;\n        vec2 param_27 = _1252;\n        vec2 param_28 = _1257;\n        vec2 param_29 = _1201;\n        float param_30 = inner_b.x;\n        bool param_31 = true;\n        vec3 param_32 = inner_a.xyz;\n        vec3 _1659 = scene_rgb(param_32);\n        rgb = mix(rgb, _1659, vec3((_1441 * (1.0 - fa_fx_ring(param_26, param_27, param_28, param_29, param_30, param_31))) * inner_a.w));\n    }\n    if (_1306)\n    {\n        vec3 param_33 = flash_a.xyz;\n        vec3 _1678 = scene_rgb(param_33);\n        rgb = mix(rgb, _1678, vec3(flash_a.w));\n    }\n    if (_1317)\n    {\n        float _1711 = max(shine_b.y, 0.001000000047497451305389404296875);\n        float _1717 = 0.5 * _1711;\n        vec3 param_34 = shine_a.xyz;\n        vec3 _1735 = scene_rgb(param_34);\n        rgb = mix(rgb, _1735, vec3((1.0 - smoothstep(0.0, _1717, abs(((dot(_1246 - vec2(0.5), shine_b.zw) / ((abs(shine_b.z) + abs(shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _1711, 1.0 + _1717, shine_b.x)))) * shine_a.w));\n    }\n    float _1746 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if (_1380)\n    {\n        vec2 _1764 = uv - (shad_b.xy * _1201);\n        vec2 param_35 = _1764;\n        vec2 param_36 = _1252;\n        vec2 param_37 = _1257;\n        float s = 2.0 * fa_fx_a(param_35, param_36, param_37);\n        for (int i = 0; i < 9; i++)\n        {\n            if (i == 4)\n            {\n                continue;\n            }\n            int param_38 = i;\n            float param_39 = 99.0;\n            vec2 param_40 = _1764 + ((fa_fx_dir(param_38, param_39) * shad_b.z) * _1201);\n            vec2 param_41 = _1252;\n            vec2 param_42 = _1257;\n            s += fa_fx_a(param_40, param_41, param_42);\n        }\n        float _1814 = ((s * 0.100000001490116119384765625) * shad_a.w) * _1746;\n        vec3 param_43 = shad_a.xyz;\n        vec3 _1818 = scene_rgb(param_43);\n        acc = vec4(_1818 * _1814, _1814);\n    }\n    if (_1331)\n    {\n        vec2 param_44 = uv;\n        vec2 param_45 = _1252;\n        vec2 param_46 = _1257;\n        vec2 param_47 = _1201;\n        float param_48 = glow_b.x;\n        float _1849 = clamp(fa_fx_glow(param_44, param_45, param_46, param_47, param_48) * glow_a.w, 0.0, 1.0) * _1746;\n        vec3 param_49 = glow_a.xyz;\n        vec3 _1853 = scene_rgb(param_49);\n        acc = vec4(_1853 * _1849, _1849) + (acc * (1.0 - _1849));\n    }\n    if (_1278)\n    {\n        vec2 param_50 = uv;\n        vec2 param_51 = _1252;\n        vec2 param_52 = _1257;\n        vec2 param_53 = _1201;\n        float param_54 = outl_b.x;\n        bool param_55 = false;\n        float _1893 = ((fa_fx_ring(param_50, param_51, param_52, param_53, param_54, param_55) * (1.0 - _1441)) * outl_a.w) * _1746;\n        vec3 param_56 = outl_a.xyz;\n        vec3 _1897 = scene_rgb(param_56);\n        acc = vec4(_1897 * _1893, _1893) + (acc * (1.0 - _1893));\n    }\n    vec4 _1918 = acc;\n    vec4 _1922 = vec4(rgb * alpha, alpha) + (_1918 * (1.0 - alpha));\n    acc = _1922;\n    vec3 _1927;\n    if (_1922.w > 9.9999997473787516355514526367188e-06)\n    {\n        _1927 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _1927 = rgb;\n    }\n    return vec4(_1927, acc.w);\n}\n\nvoid main()\n{\n    float mode = params.x;\n    bool _2851 = params.x > 31.5;\n    if (_2851)\n    {\n        mode -= 32.0;\n    }\n    float _2859 = mode;\n    bool _2861 = _2859 > 15.5;\n    if (_2861)\n    {\n        mode -= 16.0;\n    }\n    float _2869 = mode;\n    bool _2871 = _2869 > 7.5;\n    if (_2871)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        vec2 param = uv;\n        frag_color = tex_color(param) * color;\n        if (_2861)\n        {\n            vec4 param_1 = frag_color;\n            float param_2 = 5.0;\n            frag_color = vec4(lit_color(param_1, param_2), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_2861)\n            {\n                vec4 param_3 = frag_color;\n                float param_4 = 5.0;\n                frag_color = vec4(lit_color(param_3, param_4), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec2 param_5 = uv;\n                vec4 _2933 = tex_color(param_5);\n                vec4 _2935 = _2933 * color;\n                vec4 param_6 = _2935;\n                float param_7 = mode;\n                float _2942 = _2935.w;\n                frag_color = vec4(lit_color(param_6, param_7), _2942);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_8 = _2942;\n                    float param_9 = mode;\n                    vec4 _2958 = frag_color;\n                    vec3 _2960 = _2958.xyz + rim_color(param_8, param_9);\n                    frag_color.x = _2960.x;\n                    frag_color.y = _2960.y;\n                    frag_color.z = _2960.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _2990 = length(uv);\n                    float _2993 = fwidth(_2990);\n                    float _2994 = max(_2993, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _2990) / _2994) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _2990) / _2994) + 0.5, 0.0, 1.0) * clamp(((_2990 - params.y) / _2994) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3034 = clamp(1.0 - _2990, 0.0, 1.0);\n                            cov = (_3034 * _3034) * (3.0 - (2.0 * _3034));\n                        }\n                    }\n                    vec3 _3043;\n                    if (_2861)\n                    {\n                        vec4 param_10 = color;\n                        float param_11 = 5.0;\n                        _3043 = lit_color(param_10, param_11);\n                    }\n                    else\n                    {\n                        _3043 = color.xyz;\n                    }\n                    frag_color = vec4(_3043, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_12 = texture(fx_emissive_tex_smp, (uv * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_13 = quad_fs_params[59].w - 2.0;\n            vec3 _3098 = fa_tex_fix(param_12, param_13);\n            e *= _3098;\n        }\n        vec4 _3102 = frag_color;\n        vec3 _3104 = _3102.xyz + e;\n        frag_color.x = _3104.x;\n        frag_color.y = _3104.y;\n        frag_color.z = _3104.z;\n    }\n    float param_14 = mode;\n    vec4 _3436 = frag_color;\n    fa_inst_load();\n    QuadInput param_15 = fa_quad_input(param_14);\n    QuadSurface param_16 = QuadSurface(_3436);\n    fragment(param_15, param_16);\n    _3436 = param_16.color;\n    frag_color = param_16.color;\n    if (fa_fx_v > 0.5)\n    {\n        vec4 param_17 = frag_color;\n        frag_color = fa_fx_apply(param_17);\n    }\n    if (_2851)\n    {\n        vec4 _3137 = frag_color;\n        vec3 param_18 = color2.xyz;\n        vec3 _3142 = scene_rgb(param_18);\n        vec3 _3146 = mix(_3137.xyz, _3142, vec3(color2.w));\n        frag_color.x = _3146.x;\n        frag_color.y = _3146.y;\n        frag_color.z = _3146.z;\n    }\n    if (_2871)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _3169 = quad_fs_params[53].w > 0.0;\n    bool _3176;\n    if (!_3169)\n    {\n        _3176 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        vec3 _3190 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _3196 = dot(_3190, quad_fs_params[55].xyz);\n        bool _3200 = quad_fs_params[55].w > 0.5;\n        float _3201;\n        if (_3200)\n        {\n            _3201 = _3196;\n        }\n        else\n        {\n            _3201 = length(_3190);\n        }\n        float _3213 = _3201 - quad_fs_params[54].x;\n        if (_3213 > 0.0)\n        {\n            float _3222 = quad_fs_params[53].w * _3213;\n            float tau = _3222 * _3222;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _3238;\n                if (_3200)\n                {\n                    _3238 = world_xy.y - (quad_fs_params[55].y * _3196);\n                }\n                else\n                {\n                    _3238 = quad_fs_params[56].y;\n                }\n                float _3259 = mix(_3238, world_xy.y, clamp(quad_fs_params[54].x / _3201, 0.0, 1.0));\n                float _3263 = world_xy.y - _3259;\n                float _3268 = _3259 - quad_fs_params[54].z;\n                float _3273 = world_xy.y - quad_fs_params[54].z;\n                bool _3276 = _3268 <= 0.0;\n                bool _3277 = !_3276;\n                bool _3283;\n                if (_3277)\n                {\n                    _3283 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3283 = _3276;\n                }\n                float _3284;\n                if (_3283)\n                {\n                    _3284 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _3284 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _3268, 80.0));\n                }\n                bool _3311;\n                if (_3277)\n                {\n                    _3311 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3311 = _3276;\n                }\n                float _3312;\n                if (_3311)\n                {\n                    _3312 = quad_fs_params[54].y * _3268;\n                }\n                else\n                {\n                    _3312 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3268, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _3337 = _3273 <= 0.0;\n                bool _3344;\n                if (!_3337)\n                {\n                    _3344 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3344 = _3337;\n                }\n                float _3345;\n                if (_3344)\n                {\n                    _3345 = quad_fs_params[54].y * _3273;\n                }\n                else\n                {\n                    _3345 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _3273, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _3372;\n                if (abs(_3263) < 0.001000000047497451305389404296875)\n                {\n                    _3372 = _3284;\n                }\n                else\n                {\n                    _3372 = (_3345 - _3312) / _3263;\n                }\n                tau += (_3213 * max(_3372, 0.0));\n            }\n            vec4 _3395 = frag_color;\n            vec3 _3403 = mix(_3395.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _3403.x;\n            frag_color.y = _3403.y;\n            frag_color.z = _3403.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_749",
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
            "inst_name": "_834",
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
