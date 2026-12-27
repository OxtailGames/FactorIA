{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6604[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10264;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _10264 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10264 = uv;\n    }\n    return _10264;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1893 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1900;\n    if (!_1893)\n    {\n        _1900 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1900 = _1893;\n    }\n    bool _1908;\n    if (!_1900)\n    {\n        _1908 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1908 = _1900;\n    }\n    bool _1915;\n    if (!_1908)\n    {\n        _1915 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1915 = _1908;\n    }\n    bool _1922;\n    if (!_1915)\n    {\n        _1922 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1922 = _1915;\n    }\n    if (_1922)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1932 = vec4(world_pos, 1.0);\n    float _1938 = dot(fa_mesh_fs_params[16], _1932);\n    if (!(_1938 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1960 = vec2(dot(fa_mesh_fs_params[14], _1932), dot(fa_mesh_fs_params[15], _1932)) / vec2(_1938);\n    int _1964 = int(fa_mesh_fs_params[18].x);\n    int _1968 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1968) + clamp(int(floor(((_1960.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1968 - 1)) * _1964)) + clamp(int(floor(((_1960.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1964 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2044 = fa_cluster_texel(param);\n    return ivec2(int(_2044.x), int(_2044.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8584 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8587 = fwidth(_8584);\n    bool _8590 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8597;\n    if (!_8590)\n    {\n        _8597 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8597 = _8590;\n    }\n    if (_8597)\n    {\n        fa_rt_slope = min(1.5 * _8587, 0.100000001490116119384765625 * _8584);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8612 = fa_cluster_lookup(param);\n    fa_cl_slot = _8612.x;\n    fa_cl_local = _8612.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _9829;\n    if (info.x < 0.0)\n    {\n        _9829 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9829 = info.x;\n    }\n    int _9840 = int(_9829);\n    int param = _9840 + (level >> 1);\n    vec4 _9847 = fa_vt_texel(param);\n    vec2 _9852;\n    if ((level & 1) == 0)\n    {\n        _9852 = _9847.xy;\n    }\n    else\n    {\n        _9852 = _9847.zw;\n    }\n    vec2 _9870 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _9873 = fract(uv);\n    vec2 _9887 = min(floor((_9873 * _9870) * vec2(0.0078125)), ceil(_9870 * vec2(0.0078125)) - vec2(1.0));\n    int _9903 = (int(_9852.x) + (int(_9887.y) * int(_9852.y))) + int(_9887.x);\n    int param_1 = (_9840 + 8) + (_9903 >> 2);\n    vec4 _9911 = fa_vt_texel(param_1);\n    int _9914 = _9903 & 3;\n    float _9918;\n    if (_9914 == 0)\n    {\n        _9918 = _9911.x;\n    }\n    else\n    {\n        float _9926;\n        if (_9914 == 1)\n        {\n            _9926 = _9911.y;\n        }\n        else\n        {\n            float _9934;\n            if (_9914 == 2)\n            {\n                _9934 = _9911.z;\n            }\n            else\n            {\n                _9934 = _9911.w;\n            }\n            _9926 = _9934;\n        }\n        _9918 = _9926;\n    }\n    float _9948 = max(_9918 - 1.0, 0.0);\n    float _9953 = floor(_9948 * 0.000244140625);\n    float _9958 = _9948 - (_9953 * 4096.0);\n    float _9962 = floor(_9958 * 0.015625);\n    vec2 _9978 = max(floor(info.yz * exp2(-_9953)), vec2(1.0));\n    return vec4((((vec2(_9958 - (_9962 * 64.0), _9962) * 136.0) + vec2(4.0)) + clamp((_9873 * _9978) - (min(floor(_9887 * exp2(float(level) - _9953)), ceil(_9978 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _9978 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10031 = dx * info.yz;\n    vec2 _10036 = dy * info.yz;\n    float _10040 = dot(_10031, _10031);\n    float _10044 = dot(_10036, _10036);\n    float _10065 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10074 = clamp((0.5 * log2(max(max(min(_10040, _10044), max(_10040, _10044) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10065);\n    float _10077 = floor(_10074);\n    weight = _10074 - _10077;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10077);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10077 + 1.0, _10065));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10104 = dx * tap.zw;\n    vec2 _10109 = dy * tap.zw;\n    float _10117 = max(length(_10104), length(_10109)) * side;\n    float _10121;\n    if (_10117 > 4.0)\n    {\n        _10121 = 4.0 / _10117;\n    }\n    else\n    {\n        _10121 = 1.0;\n    }\n    return vec4(_10104 * _10121, _10109 * _10121);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10163 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10169 = min(_10163, vec2(128.0) - _10163);\n    vec3 _10182 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10190 = bvec3(min(_10169.x, _10169.y) < 2.0);\n    return vec4(vec3(_10190.x ? vec3(0.0).x : _10182.x, _10190.y ? vec3(0.0).y : _10182.y, _10190.z ? vec3(0.0).z : _10182.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10248 = fa_linear_to_srgb(param);\n        c = _10248;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10256 = fa_srgb_to_linear(param_1);\n            c = _10256;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _693;\n    if (i.front_facing)\n    {\n        _693 = i.world_normal;\n    }\n    else\n    {\n        _693 = -i.world_normal;\n    }\n    vec3 _717 = normalize(i.world_tangent.xyz - (_693 * dot(_693, i.world_tangent.xyz)));\n    vec3 _744 = normalize(((_717 * m.x) + ((cross(_693, _717) * i.world_tangent.w) * m.y)) + (_693 * m.z));\n    vec3 _747;\n    if (i.front_facing)\n    {\n        _747 = _744;\n    }\n    else\n    {\n        _747 = -_744;\n    }\n    return _747;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10393 = dFdx(i.uv);\n    vec2 _10397 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10393;\n        vec2 param_3 = _10397;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10393;\n        vec2 param_9 = _10397;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _10437 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10393;\n        vec2 param_13 = _10397;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _10448 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10437.xy, _10437.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10448.xy, _10448.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10507 = fa_tex_fix(param_21, param_22);\n    vec4 _14415 = base_t;\n    _14415.x = _10507.x;\n    _14415.y = _10507.y;\n    _14415.z = _10507.z;\n    base_t = _14415;\n    vec4 _10521 = (_14415 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14075 = i.world_normal;\n    vec2 _14098 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10541 = dFdx(i.uv);\n        vec2 _10545 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10541;\n            vec2 param_26 = _10545;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10541;\n            vec2 param_32 = _10545;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _10584 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10541;\n            vec2 param_36 = _10545;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _10595 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _10584.xy, _10584.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _10595.xy, _10595.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _10654 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_10654 * 2.0) - vec3(1.0);\n        bool _10661 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10668;\n        if (_10661)\n        {\n            _10668 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10668 = _10661;\n        }\n        if (_10668)\n        {\n            _14098 = m.xy;\n        }\n        else\n        {\n            vec3 _10677 = m;\n            vec2 _10679 = _10677.xy * fa_mesh_fs_params[6].x;\n            vec3 _14424 = _10677;\n            _14424.x = _10679.x;\n            _14424.y = _10679.y;\n            m = _14424;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _14424;\n            _14075 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _10693 = dFdx(i.uv);\n    vec2 _10697 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _10693;\n        vec2 param_51 = _10697;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _10693;\n        vec2 param_57 = _10697;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _10736 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _10693;\n        vec2 param_61 = _10697;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _10747 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _10736.xy, _10736.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _10747.xy, _10747.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _10805 = fa_tex_fix(param_69, param_70);\n    vec4 _14428 = mrt;\n    _14428.x = _10805.x;\n    _14428.y = _10805.y;\n    _14428.z = _10805.z;\n    mrt = _14428;\n    vec2 _10829 = dFdx(i.uv);\n    vec2 _10833 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _10829;\n        vec2 param_74 = _10833;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _10829;\n        vec2 param_80 = _10833;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _10872 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _10829;\n        vec2 param_84 = _10833;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _10883 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _10872.xy, _10872.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _10883.xy, _10883.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _10942 = fa_tex_fix(param_92, param_93);\n    vec2 _10954 = dFdx(i.uv);\n    vec2 _10958 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _10954;\n        vec2 param_97 = _10958;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _10954;\n        vec2 param_103 = _10958;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _10997 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _10954;\n        vec2 param_107 = _10958;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _11008 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _10997.xy, _10997.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11008.xy, _11008.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11072 = fa_tex_fix(param_115, param_116);\n    float _14080 = fa_mesh_fs_params[20].x;\n    float _14081 = fa_mesh_fs_params[20].y;\n    float _14084 = fa_mesh_fs_params[20].z;\n    float _14083 = fa_mesh_fs_params[21].w;\n    float _14086 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14080 *= _10942.y;\n            _14081 *= _10942.z;\n            _14083 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14084 *= mrt.x;\n            _14086 *= mrt.w;\n        }\n    }\n    return Surface(_10521.xyz, _10521.w, _14075, clamp(fa_mesh_fs_params[5].x * _10805.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10805.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10942.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11072), _14080, _14081, fa_mesh_fs_params[21].xyz, _14083, _14084, fa_mesh_fs_params[20].w, _14086, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14098);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2124 = rect.zw - rect.xy;\n    vec2 _2128 = _2124 * atlas;\n    vec2 _2132 = ddx * _2128;\n    vec2 _2136 = ddy * _2128;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2124), clamp(0.5 * log2(max(max(dot(_2132, _2132), dot(_2136, _2136)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2169 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2176;\n    if (!_2169)\n    {\n        _2176 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2176 = _2169;\n    }\n    if (_2176)\n    {\n        return;\n    }\n    vec3 _2182 = dFdx(world_pos);\n    vec3 _2185 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2189 = fa_cluster_texel(param);\n    int _2193 = int(_2189.w);\n    if (_2193 < 1)\n    {\n        return;\n    }\n    int _2203 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2203;\n    vec4 _2207 = fa_light_texel(param_1);\n    vec2 _2210 = _2207.yz;\n    int _2214 = int(_2207.w);\n    int param_2 = _2203 + 1;\n    vec4 _2219 = fa_light_texel(param_2);\n    float _2220 = _2219.x;\n    int _2226 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2230 = int(_2189.z);\n    vec3 _2495;\n    for (int k = 0; k < _2193; k++)\n    {\n        int _2243 = _2230 + k;\n        int param_3 = _2214 + (_2243 >> 2);\n        int _2260 = (_2203 + 2) + (int(fa_light_texel(param_3)[_2243 & 3]) * 7);\n        int param_4 = _2260 + 6;\n        vec4 _2265 = fa_light_texel(param_4);\n        if (((int(_2265.w + 0.5) >> _2226) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2260;\n        vec4 _2280 = fa_light_texel(param_5);\n        int param_6 = _2260 + 1;\n        vec4 _2285 = fa_light_texel(param_6);\n        int param_7 = _2260 + 2;\n        vec4 _2290 = fa_light_texel(param_7);\n        vec3 _2293 = _2280.xyz;\n        float _2298 = dot(_2293, world_pos) + _2280.w;\n        vec3 _2300 = _2285.xyz;\n        float _2305 = dot(_2300, world_pos) + _2285.w;\n        vec3 _2307 = _2290.xyz;\n        float _2312 = dot(_2307, world_pos) + _2290.w;\n        bool _2317 = abs(_2298) > 0.5;\n        bool _2325;\n        if (!_2317)\n        {\n            _2325 = abs(_2305) > 0.5;\n        }\n        else\n        {\n            _2325 = _2317;\n        }\n        bool _2333;\n        if (!_2325)\n        {\n            _2333 = abs(_2312) > 0.5;\n        }\n        else\n        {\n            _2333 = _2325;\n        }\n        if (_2333)\n        {\n            continue;\n        }\n        float _2348 = clamp(dot(geo_normal, normalize(_2307)) * _2265.z, 0.0, 1.0);\n        if (_2348 <= 0.0)\n        {\n            continue;\n        }\n        float _2368 = (clamp((0.5 - abs(_2312)) * 10.0, 0.0, 1.0) * _2348) * _2265.x;\n        vec2 _2376 = vec2(_2298 + 0.5, 0.5 - _2305);\n        vec2 _2386 = vec2(dot(_2293, _2182), dot(_2300, _2182));\n        vec2 _2396 = vec2(dot(_2293, _2185), dot(_2300, _2185));\n        int param_8 = _2260 + 5;\n        vec4 _2401 = fa_light_texel(param_8);\n        int param_9 = _2260 + 3;\n        vec4 _2406 = fa_light_texel(param_9);\n        int param_10 = _2260 + 4;\n        vec4 _2411 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2401.xyz;\n        bool _2421 = _2406.z > _2406.x;\n        if (_2421)\n        {\n            vec4 param_11 = _2406;\n            vec2 param_12 = _2376;\n            vec2 param_13 = _2210;\n            vec2 param_14 = _2386;\n            vec2 param_15 = _2396;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2220 > 0.5) && (_2220 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2447 = fa_dc_to_linear(param_16);\n                vec4 _14176 = tx;\n                _14176.x = _2447.x;\n                _14176.y = _2447.y;\n                _14176.z = _2447.z;\n                tx = _14176;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2368 * tex_a) * _2401.w, 0.0, 1.0)));\n        if (_2411.z > _2411.x)\n        {\n            vec4 param_17 = _2411;\n            vec2 param_18 = _2376;\n            vec2 param_19 = _2210;\n            vec2 param_20 = _2386;\n            vec2 param_21 = _2396;\n            vec4 _2491 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2220 > 1.5)\n            {\n                vec3 param_22 = _2491.xyz;\n                vec3 _2501 = fa_dc_to_srgb(param_22);\n                _2495 = _2501;\n            }\n            else\n            {\n                _2495 = _2491.xyz;\n            }\n            vec3 _2510 = (_2495 * 2.0) - vec3(1.0);\n            vec2 _2515 = _2510.xy * _2265.y;\n            vec3 _2537 = (normalize(_2293) * _2515.x) + (normalize(_2300) * _2515.y);\n            vec3 _2540 = normalize(normal);\n            normal = normalize(mix(_2540, normalize((_2540 * max(_2510.z, 0.0500000007450580596923828125)) + (_2537 - (_2540 * dot(_2540, _2537)))), vec3(clamp(_2368 * (_2421 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11401 = ix < org.x;\n    bool _11410;\n    if (!_11401)\n    {\n        _11410 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11410 = _11401;\n    }\n    bool _11418;\n    if (!_11410)\n    {\n        _11418 = iz < org.y;\n    }\n    else\n    {\n        _11418 = _11410;\n    }\n    bool _11427;\n    if (!_11418)\n    {\n        _11427 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11427 = _11418;\n    }\n    if (_11427)\n    {\n        return 0.0;\n    }\n    int _11437 = ((ix & 31) * 32) + (iz & 31);\n    int _11442 = base + (_11437 >> 2);\n    vec4 _11453 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11442 & 1023, _11442 >> 10), 0);\n    int _11456 = _11437 & 3;\n    float _11460;\n    if (_11456 == 0)\n    {\n        _11460 = _11453.x;\n    }\n    else\n    {\n        float _11468;\n        if (_11456 == 1)\n        {\n            _11468 = _11453.y;\n        }\n        else\n        {\n            float _11476;\n            if (_11456 == 2)\n            {\n                _11476 = _11453.z;\n            }\n            else\n            {\n                _11476 = _11453.w;\n            }\n            _11468 = _11476;\n        }\n        _11460 = _11468;\n    }\n    return float(y < (_11460 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11506 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11511 = _11506.xz - vec2(0.5);\n    vec2 _11514 = floor(_11511);\n    vec2 _11518 = _11511 - _11514;\n    int _11522 = int(_11514.x);\n    int _11526 = int(_11514.y);\n    int _11530 = int(fa_mesh_fs_params[67].x);\n    ivec2 _11538 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _11522;\n    int param_1 = _11526;\n    float _11546 = _11506.y;\n    float param_2 = _11546;\n    int param_3 = _11530;\n    ivec2 param_4 = _11538;\n    int _11554 = _11522 + 1;\n    int param_5 = _11554;\n    int param_6 = _11526;\n    float param_7 = _11546;\n    int param_8 = _11530;\n    ivec2 param_9 = _11538;\n    int _11568 = _11526 + 1;\n    int param_10 = _11522;\n    int param_11 = _11568;\n    float param_12 = _11546;\n    int param_13 = _11530;\n    ivec2 param_14 = _11538;\n    int param_15 = _11554;\n    int param_16 = _11568;\n    float param_17 = _11546;\n    int param_18 = _11530;\n    ivec2 param_19 = _11538;\n    float _11598 = _11518.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11598), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11598), _11518.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11188 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11198 = _11188 + vec3(dot(_11188, _11188.yzx + vec3(33.3300018310546875)));\n    return fract((_11198.x + _11198.y) * _11198.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11212 = floor(p);\n    vec2 _11215 = fract(p);\n    vec2 _11223 = (_11215 * _11215) * (vec2(3.0) - (_11215 * 2.0));\n    vec2 _11228 = mod(_11212, vec2(period));\n    vec2 _11235 = mod(_11212 + vec2(1.0), vec2(period));\n    vec2 param = _11228;\n    vec2 param_1 = vec2(_11235.x, _11228.y);\n    float _11247 = _11223.x;\n    vec2 param_2 = vec2(_11228.x, _11235.y);\n    vec2 param_3 = _11235;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11247), mix(fa_hash21(param_2), fa_hash21(param_3), _11247), _11223.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11290 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11290 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11298 = xz * 3.0;\n    vec2 _11304 = mod(floor(_11298), vec2(3840.0));\n    vec2 param = _11304 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11322 = fract(_11298) - vec2(0.5);\n    vec2 param_1 = _11304 + vec2(3.0);\n    vec2 param_2 = _11304 + vec2(29.0);\n    vec2 _11340 = _11322 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11304 + vec2(17.0);\n    float _11352 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11355 = length(_11340);\n    float _11360 = _11355 - (_11352 * 0.3499999940395355224609375);\n    return (_11340 / vec2(max(_11355, 9.9999997473787516355514526367188e-05))) * ((sin(_11360 * 70.0) * (((1.0 - _11352) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11360)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11322.x), abs(_11322.y))))) * _11290);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11614 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _11614;\n    float _11618 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _11618;\n    float _11622 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _11622;\n    if (((_11614 <= 0.0) && (_11618 <= 0.0)) && (_11622 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11640 = 1.0 - fa_shelter(param);\n    float _11642 = wet;\n    float _11643 = _11642 * _11640;\n    wet = _11643;\n    float _11645 = snow;\n    float _11646 = _11645 * _11640;\n    snow = _11646;\n    float _11648 = pud;\n    float _11649 = _11648 * _11640;\n    pud = _11649;\n    if (((_11643 <= 0.0) && (_11646 <= 0.0)) && (_11649 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11664 = s.normal;\n    float _11668 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11664).y);\n    float _11671 = s.metallic;\n    float _11673 = 1.0 - clamp(_11671, 0.0, 1.0);\n    float _11677 = 1.0 - _11668;\n    float _11678 = wet * _11677;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11678) * _11673));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11678);\n    float _11701 = (0.300000011920928955078125 * _11678) * _11673;\n    if (_11701 > s.clearcoat)\n    {\n        s.clearcoat = _11701;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11714;\n    if (pud > 0.0)\n    {\n        _11714 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11714 = 0.0;\n    }\n    if (_11714 > 0.0)\n    {\n        vec2 _11732 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11732 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11732 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11765 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11714) * _11677;\n        if (_11765 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11765));\n            float _11780 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_11780 > 0.0)\n            {\n                vec2 param_5 = _11732;\n                float param_6 = _11780;\n                float param_7 = fa_footprint;\n                vec2 _11792 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11792.x, 0.0, _11792.y) * _11765);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11765));\n            s.metallic *= (1.0 - _11765);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11765);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11765);\n            s.clearcoat = max(s.clearcoat, _11765);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11668 * 0.949999988079071044921875));\n    s.metallic *= _11677;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11668);\n    s.clearcoat *= _11677;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _777;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _777 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _777 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_777, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _805 = fa_dither_noise();\n        bool _808;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _808 = _805 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _808 = _805 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_808)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6529 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6537 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6540 = int(_6529);\n    int _6543 = int(_6537);\n    float _6553 = _6537 - float(_6543);\n    int _6608 = (_6540 * 9) + _6543;\n    int _6628 = ((_6540 + 1) * 9) + _6543;\n    return mix(mix(_6604[_6608], _6604[_6608 + 1], _6553), mix(_6604[_6628], _6604[_6628 + 1], _6553), _6529 - float(_6540));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13984 = false;\n    float _13985 = 1.0;\n    float _13986 = 1.0;\n    float _13987 = 1.0;\n    float _13988 = 0.0;\n    float _13989 = 0.0;\n    float _13990 = 0.0;\n    float _13991 = 0.0;\n    float _13993 = 1.0;\n    bool _13994 = false;\n    vec3 _13995 = vec3(0.0);\n    float _13996 = 1.0;\n    float _13997 = 1.0;\n    float _13998 = 1.0;\n    float _13999 = 0.0;\n    float _14000 = 0.0;\n    vec3 _14001 = vec3(1.0, 0.0, 0.0);\n    vec3 _14002 = vec3(0.0, 0.0, 1.0);\n    float _14003 = 1.0;\n    float _14004 = 1.0;\n    bool _14005 = false;\n    float _14006 = 0.0;\n    vec3 _14007 = vec3(1.0, 0.0, 0.0);\n    float _14008 = 0.0;\n    float _14009 = 0.0;\n    vec3 _14010 = vec3(1.0);\n    float _14011 = 0.0;\n    float _6687 = clamp(s.specular, 0.0, 1.0);\n    float _6691 = clamp(s.ior, 1.0, 3.0);\n    bool _6696 = (_6687 != 1.0) || (_6691 != 1.5);\n    bool _6704;\n    if (!_6696)\n    {\n        _6704 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6704 = _6696;\n    }\n    if (_6704)\n    {\n        float _6712 = (_6691 - 1.0) / (_6691 + 1.0);\n        f0 = mix(min(vec3(_6712 * _6712) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6687, s.albedo, vec3(metallic));\n        _13985 = mix(_6687, 1.0, metallic);\n        _13984 = true;\n    }\n    float _6739 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6739 > 0.0)\n    {\n        float _6747 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13988 = _6739;\n        _13989 = _6747;\n        float _6754 = _6747 * _6747;\n        _13990 = _6754;\n        _13991 = _6754 * _6754;\n        float _6766 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13993 = _6766;\n        _13986 = 1.0 - (_6739 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6766, 0.0, 1.0), 5.0))));\n        _13984 = true;\n    }\n    vec3 _6785 = max(s.sheen_color, vec3(0.0));\n    float _6794 = max(_6785.x, max(_6785.y, _6785.z));\n    if (_6794 > 0.0)\n    {\n        float _6802 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13994 = true;\n        _13995 = _6785;\n        _13996 = _6802;\n        _13997 = _6802 * _6802;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6802;\n        float _6819 = fa_sheen_albedo(param, param_1);\n        _13999 = _6819;\n        _13998 = 1.0 - min(_6794 * _6819, 1.0);\n        _13984 = true;\n    }\n    _13987 = _13986 * _13998;\n    float _6838 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6838 != 0.0)\n    {\n        vec3 _6853 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6853;\n        if (dot(_6853, _6853) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6865 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6865.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6865.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6865.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6869 = t;\n        vec3 _6870 = normalize(_6869);\n        t = _6870;\n        vec3 _6895 = normalize((_6870 * cos(s.anisotropy_rotation)) + ((cross(n, _6870) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14001 = _6895;\n        _14002 = cross(n, _6895);\n        float _6905 = roughness * roughness;\n        float _6911 = mix(_6905, 1.0, _6838 * _6838);\n        bool _6913 = _6838 > 0.0;\n        _14003 = _6913 ? _6911 : _6905;\n        _14004 = _6913 ? _6905 : _6911;\n        _14000 = _6838;\n        _13984 = true;\n    }\n    float _6930 = clamp(s.hair, 0.0, 1.0);\n    if (_6930 > 0.0)\n    {\n        vec3 _6945 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6945;\n        if (dot(_6945, _6945) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6956 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6956.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6956.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6956.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6960 = t_1;\n        vec3 _6961 = normalize(_6960);\n        t_1 = _6961;\n        vec3 _6970 = cross(n, _6961) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14007 = normalize((t_1 * s.hair_flow.x) + (_6970 * s.hair_flow.y));\n        }\n        else\n        {\n            _14007 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6970 * sin(s.anisotropy_rotation)));\n        }\n        _14005 = true;\n        _14006 = _6930;\n        _14008 = clamp(s.hair_shift, -1.0, 1.0);\n        _14009 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14010 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14011 = clamp(s.hair_wrap, 0.0, 1.0) * _6930;\n        _13984 = true;\n    }\n    return FaLayers(_13984, _13985, _13986, _13987, _13988, _13989, _13990, _13991, i.world_normal, _13993, _13994, _13995, _13996, _13997, _13998, _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5689 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5689;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6341 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6346 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6341 > 0.0005000000237487256526947021484375)\n    {\n        if (_6346)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6341;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6341;\n        }\n    }\n    bool _6396 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6396)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6427 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6427)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6346 || _6396) || _6427)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5709 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5712 = _5709.x;\n    float _5714 = _5709.z;\n    vec2 e = vec2(_5712, _5714);\n    if (_5709.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5714)) * ((_5712 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5712)) * ((_5714 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11880 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11885 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11890 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11895 = fa_light_texel(param_3);\n    bool _11898 = _11895.z < 0.5;\n    bool _11906;\n    if (!_11898)\n    {\n        _11906 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11906 = _11898;\n    }\n    if (_11906)\n    {\n        return vec3(0.0);\n    }\n    float _11913 = max(_11880.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11916 = _11885.xyz;\n    vec3 _11920 = _11880.xyz;\n    vec3 _11924 = (fa_world_pos - _11920) / vec3(_11913);\n    vec3 _11933 = min(_11924 + vec3(0.5), (_11916 - vec3(0.5)) - _11924);\n    float _11942 = min(_11933.x, min(_11933.y, _11933.z));\n    if (!(_11942 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11957 = _11916 - vec3(1.0);\n    vec3 _11958 = clamp(_11924, vec3(0.0), _11957);\n    vec3 _11966 = min(floor(_11958), max(_11916 - vec3(2.0), vec3(0.0)));\n    vec3 _11970 = _11958 - _11966;\n    vec3 _11981 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11913));\n    int _11986 = int(_11890.y + 0.5);\n    float _11991 = 0.3257350027561187744140625 * n.y;\n    float _11995 = 0.3257350027561187744140625 * n.z;\n    float _11999 = 0.3257350027561187744140625 * n.x;\n    float _12006 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12013 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12022 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12029 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12042 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12049 = 8 + int(_11895.w);\n    float _12076;\n    float _12089;\n    float _12103;\n    for (int k = 0; k < _12049; k++)\n    {\n        float _12062 = float(k & 1);\n        float _12066 = float((k >> 1) & 1);\n        float _12070 = float((k >> 2) & 1);\n        if (_12062 > 0.5)\n        {\n            _12076 = _11970.x;\n        }\n        else\n        {\n            _12076 = 1.0 - _11970.x;\n        }\n        if (_12066 > 0.5)\n        {\n            _12089 = _11970.y;\n        }\n        else\n        {\n            _12089 = 1.0 - _11970.y;\n        }\n        if (_12070 > 0.5)\n        {\n            _12103 = _11970.z;\n        }\n        else\n        {\n            _12103 = 1.0 - _11970.z;\n        }\n        float _12113 = (_12076 * _12089) * _12103;\n        if (!(_12113 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12126 = min(_11966 + vec3(_12062, _12066, _12070), _11957);\n        int _12146 = int(((_11890.x + _12126.x) + (_11885.x * (_12126.y + (_11885.y * _12126.z)))) + 0.5);\n        vec2 _12160 = vec2(float(_12146 % _11986) * 10.0, 1024.0 + (float(_12146 / _11986) * 11.0));\n        vec2 param_4 = _12160 + vec2(9.5, 10.5);\n        vec4 _12168 = fa_gi_fetch(param_4);\n        bool _12171 = _12168.y < 0.5;\n        bool _12180;\n        if (!_12171)\n        {\n            _12180 = _12168.x > _11895.y;\n        }\n        else\n        {\n            _12180 = _12171;\n        }\n        if (_12180)\n        {\n            continue;\n        }\n        vec3 _12192 = _11981 - (_11920 + (_12126 * _11913));\n        float _12195 = length(_12192);\n        vec3 _12201 = _12192 / vec3(max(_12195, 9.9999997473787516355514526367188e-05));\n        float _12211 = max(9.9999997473787516355514526367188e-05, (dot(-_12201, n) + 1.0) * 0.5);\n        float w = _12113 * (_12211 * _12211);\n        vec3 param_5 = _12201;\n        vec2 param_6 = (_12160 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12230 = fa_gi_fetch(param_6);\n        float _12237 = _12195 / max(_11890.z, 9.9999997473787516355514526367188e-05);\n        float _12240 = _12230.x;\n        if (_12237 > _12240)\n        {\n            float _12253 = max(_12230.y - (_12240 * _12240), 0.0);\n            float _12258 = _12237 - _12240;\n            float _12267 = _12253 / max(_12253 + (_12258 * _12258), 9.9999999600419720025001879548654e-13);\n            w *= ((_12267 * _12267) * _12267);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12160 + vec2(0.5, 10.5);\n        vec2 param_8 = _12160 + vec2(1.5, 10.5);\n        vec2 param_9 = _12160 + vec2(2.5, 10.5);\n        vec2 param_10 = _12160 + vec2(3.5, 10.5);\n        vec2 param_11 = _12160 + vec2(4.5, 10.5);\n        vec2 param_12 = _12160 + vec2(5.5, 10.5);\n        vec2 param_13 = _12160 + vec2(6.5, 10.5);\n        vec2 param_14 = _12160 + vec2(7.5, 10.5);\n        vec2 param_15 = _12160 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11991)) + (fa_gi_fetch(param_9).xyz * _11995)) + (fa_gi_fetch(param_10).xyz * _11999)) + (fa_gi_fetch(param_11).xyz * _12006)) + (fa_gi_fetch(param_12).xyz * _12013)) + (fa_gi_fetch(param_13).xyz * _12022)) + (fa_gi_fetch(param_14).xyz * _12029)) + (fa_gi_fetch(param_15).xyz * _12042)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11942 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12390;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12390 = _11895.x;\n    }\n    else\n    {\n        _12390 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11890.w * _12390);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _12411 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12419;\n    if (_12411)\n    {\n        _12419 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12419 = _12411;\n    }\n    vec4 _12420;\n    if (_12419)\n    {\n        _12420 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12420 = fa_mesh_fs_params[0];\n    }\n    vec3 _12432 = normalize(_12420.xyz - fa_world_pos);\n    int _12437 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12442 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12442) && (k < 8); k++)\n    {\n        int param = _12437 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12432;\n        vec3 _12467 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12472 = param_3 * left;\n        acc += (_12467 * _12472);\n        left -= _12472;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _12501 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12501;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12542 = vec4(fa_world_pos, 1.0);\n        vec2 _12561 = vec2(dot(fa_mesh_fs_params[26], _12542), dot(fa_mesh_fs_params[27], _12542)) / vec2(max(dot(fa_mesh_fs_params[28], _12542), 9.9999997473787516355514526367188e-05));\n        float _12570;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12570 = (_12561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12570 = 0.5 - (_12561.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12561.x * 0.5) + 0.5, _12570) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8517;\n    if (fa_lm.z > 0.5)\n    {\n        _8517 = 0.0;\n    }\n    else\n    {\n        _8517 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8530 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8517 >= 1.0) && (!_8530))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8545 = fa_light_texel(param_1);\n    bool _8560;\n    if (_8530)\n    {\n        _8560 = (int(_8545.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8560 = _8530;\n    }\n    if (_8560)\n    {\n        return 0.0;\n    }\n    bool _8565 = _8517 < 1.0;\n    bool _8571;\n    if (_8565)\n    {\n        _8571 = _8545.w > 0.5;\n    }\n    else\n    {\n        _8571 = _8565;\n    }\n    return _8571 ? _8517 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8826 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8832;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8832 = normalize(_8826);\n    }\n    else\n    {\n        _8832 = normalize(_8826 - world_pos);\n    }\n    vec3 _8847;\n    if (dot(gn, _8832) < 0.0)\n    {\n        _8847 = -gn;\n    }\n    else\n    {\n        _8847 = gn;\n    }\n    return _8847;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1123 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1136 = (c - (ru * hx)) - p;\n        vec3 _1142 = ru * (2.0 * hx);\n        float _1148 = max(dot(_1142, _1142), 9.9999999392252902907785028219223e-09);\n        float _1152 = dot(_1136, _1142);\n        float t = clamp((-_1152) / _1148, 0.0, 1.0);\n        if (_1123)\n        {\n            float _1167 = dot(r, _1142);\n            float _1173 = _1148 - (_1167 * _1167);\n            if (abs(_1173) > (9.9999997473787516355514526367188e-06 * _1148))\n            {\n                t = clamp(((dot(r, _1136) * _1167) - _1152) / _1173, 0.0, 1.0);\n            }\n        }\n        return (p + _1136) + (_1142 * t);\n    }\n    vec3 q = p;\n    float _1205 = dot(r, axis);\n    bool _1213;\n    if (_1123)\n    {\n        _1213 = abs(_1205) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1213 = _1123;\n    }\n    if (_1213)\n    {\n        float _1223 = dot(c - p, axis) / _1205;\n        if (_1223 > 0.0)\n        {\n            q = p + (r * _1223);\n        }\n    }\n    vec3 _1236 = q - c;\n    vec2 xy = vec2(dot(_1236, ru), dot(_1236, uu));\n    if (shape > 0.5)\n    {\n        float _1251 = length(xy);\n        if (_1251 > hx)\n        {\n            xy *= (hx / _1251);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _825 = abs(d);\n    float _827 = _825.x;\n    float _829 = _825.y;\n    bool _830 = _827 >= _829;\n    bool _838;\n    if (_830)\n    {\n        _838 = _827 >= _825.z;\n    }\n    else\n    {\n        _838 = _830;\n    }\n    int _839;\n    if (_838)\n    {\n        _839 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _853;\n        if (_829 >= _825.z)\n        {\n            _853 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _853 = (d.z > 0.0) ? 4 : 5;\n        }\n        _839 = _853;\n    }\n    return _839;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1042 = dot(d, right);\n    float _1046 = dot(d, up);\n    float _1057;\n    if (((_1042 * _1042) + (_1046 * _1046)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1057 = atan(_1046, _1042) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1057 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1057 - floor(_1057)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1289 = fa_light_base(param);\n    bool _1293 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1289;\n    vec4 _1297 = fa_light_texel(param_1);\n    int param_2 = _1289 + 1;\n    vec4 _1302 = fa_light_texel(param_2);\n    float _1305 = _1302.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1317 = _1293 && (_1305 > 2.5);\n    fa_light_is_area = _1317;\n    bool _1319 = _1305 < 0.5;\n    vec3 l;\n    if (_1319)\n    {\n        l = normalize(_1297.xyz);\n        if (_1293)\n        {\n            int param_3 = _1289 + 6;\n            vec4 _1333 = fa_light_texel(param_3);\n            if (_1333.z > 0.5)\n            {\n                int param_4 = _1289 + 4;\n                vec4 _1343 = fa_light_texel(param_4);\n                int param_5 = _1289 + 5;\n                vec4 _1348 = fa_light_texel(param_5);\n                vec2 param_6 = _1333.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1343.xyz) * _1343.w, (-dot(world_pos, _1348.xyz)) * _1348.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1378 = _1297.xyz;\n        vec3 _1380 = _1378 - world_pos;\n        vec3 to_light = _1380;\n        float _1383 = length(_1380);\n        float reach = _1383;\n        bool front = true;\n        if (_1317)\n        {\n            int param_8 = _1289 + 7;\n            reach = max(_1383 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1289 + 4;\n            vec4 _1407 = fa_light_texel(param_9);\n            int param_10 = _1289 + 5;\n            vec4 _1412 = fa_light_texel(param_10);\n            int param_11 = _1289 + 6;\n            vec4 _1417 = fa_light_texel(param_11);\n            float _1418 = _1417.w;\n            int param_12 = _1289 + 2;\n            vec3 _1425 = normalize(fa_light_texel(param_12).xyz);\n            bool _1427 = _1418 > 1.5;\n            bool _1435;\n            if (!_1427)\n            {\n                _1435 = dot(_1425, to_light) < 0.0;\n            }\n            else\n            {\n                _1435 = _1427;\n            }\n            front = _1435;\n            vec3 r = vec3(0.0);\n            bool _1441 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1449;\n            if (_1441)\n            {\n                _1449 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1449 = _1441;\n            }\n            vec4 _1450;\n            if (_1449)\n            {\n                _1450 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1450 = fa_mesh_fs_params[0];\n            }\n            vec3 _1463 = _1450.xyz - world_pos;\n            bool _1467 = dot(n, n) > 0.5;\n            bool _1475;\n            if (_1467)\n            {\n                _1475 = dot(_1463, _1463) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1475 = _1467;\n            }\n            if (_1475)\n            {\n                r = reflect(-normalize(_1463), normalize(n));\n            }\n            vec3 param_13 = _1378;\n            vec3 param_14 = _1425;\n            vec3 param_15 = _1407.xyz;\n            vec3 param_16 = _1412.xyz;\n            float param_17 = _1407.w;\n            float param_18 = _1412.w;\n            float param_19 = _1418;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1511 = length(to_light);\n        dist = _1511;\n        l = to_light / vec3(max(_1511, 9.9999997473787516355514526367188e-05));\n        float _1525 = reach / max(_1297.w, 0.001000000047497451305389404296875);\n        float _1531 = clamp(1.0 - (_1525 * _1525), 0.0, 1.0);\n        float _1533;\n        if (front)\n        {\n            _1533 = _1531 * _1531;\n        }\n        else\n        {\n            _1533 = 0.0;\n        }\n        atten = _1533;\n        bool _1544 = _1305 < 2.5;\n        if ((_1305 > 1.5) && _1544)\n        {\n            int param_22 = _1289 + 2;\n            vec4 _1552 = fa_light_texel(param_22);\n            float _1562 = _1552.w;\n            int param_23 = _1289 + 3;\n            vec4 _1567 = fa_light_texel(param_23);\n            float _1568 = _1567.x;\n            float cos_inner = _1568;\n            if (_1568 > 1.5)\n            {\n                cos_inner = mix(_1562, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1562, cos_inner, dot(-l, normalize(_1552.xyz)));\n        }\n        if (_1293 && (_1305 < 1.5))\n        {\n            int param_24 = _1289 + 6;\n            vec4 _1592 = fa_light_texel(param_24);\n            if (_1592.z > 0.5)\n            {\n                vec3 _1600 = -to_light;\n                int param_25 = _1289 + 4;\n                int param_26 = _1289 + 5;\n                vec3 _1614 = fa_light_texel(param_25).xyz;\n                vec3 _1618 = fa_light_texel(param_26).xyz;\n                vec3 _1627 = vec3(dot(_1600, _1614), dot(_1600, _1618), dot(_1600, cross(_1614, _1618)));\n                vec3 param_27 = _1627;\n                int _1631 = fa_cube_face(param_27);\n                int param_28 = _1631;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1658 = vec2(dot(_1627, cross(param_29, param_30)), dot(_1627, param_30)) / vec2(max(dot(_1627, param_29), 9.9999997473787516355514526367188e-05));\n                int _1662 = _1631 / 3;\n                vec2 param_31 = _1592.xy + (vec2(float(_1631 - (_1662 * 3)), float(_1662)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1658.x), 0.5 - (0.5 * _1658.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1289 + 7;\n            vec4 _1692 = fa_light_texel(param_33);\n            if (_1692.z > 0.5)\n            {\n                int param_34 = _1289 + 2;\n                int param_35 = _1289 + 4;\n                int param_36 = _1289 + 5;\n                vec2 param_37 = _1692.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1293 && _1544)\n            {\n                int param_42 = _1289 + 6;\n                vec4 _1739 = fa_light_texel(param_42);\n                int param_43 = _1289 + 7;\n                vec4 _1744 = fa_light_texel(param_43);\n                bool _1747 = _1739.z > 0.5;\n                bool _1754;\n                if (!_1747)\n                {\n                    _1754 = _1744.z > 0.5;\n                }\n                else\n                {\n                    _1754 = _1747;\n                }\n                if (_1754)\n                {\n                    int param_44 = _1289 + 2;\n                    vec4 _1761 = fa_light_texel(param_44);\n                    vec3 _1765 = normalize(_1761.xyz);\n                    int param_45 = _1289 + 4;\n                    vec4 _1770 = fa_light_texel(param_45);\n                    int param_46 = _1289 + 5;\n                    vec4 _1775 = fa_light_texel(param_46);\n                    if (_1747)\n                    {\n                        vec3 _1783 = -to_light;\n                        float _1790 = _1761.w;\n                        float _1806 = 0.5 / max(dot(_1783, _1765) * (sqrt(max(1.0 - (_1790 * _1790), 0.0)) / max(_1790, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1739.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1783, _1770.xyz) * _1806), 0.5 - (dot(_1783, _1775.xyz) * _1806));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1744.z > 0.5)\n                    {\n                        vec2 param_49 = _1744.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1765;\n                        vec3 param_52 = _1770.xyz;\n                        vec3 param_53 = _1775.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13972 = _1302.xyz * atten;\n    if (_1293)\n    {\n        _13972 *= fa_light_tint;\n    }\n    int _1875;\n    if (_1319)\n    {\n        _1875 = 0;\n    }\n    else\n    {\n        _1875 = ((_1305 > 1.5) && (_1305 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13972, atten, 1.0, dist, _1875);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2615;\n    if (i == 0)\n    {\n        _2615 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2633;\n        if (i == 1)\n        {\n            _2633 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2641;\n            if (i == 2)\n            {\n                _2641 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2641 = fa_shadows[24].w;\n            }\n            _2633 = _2641;\n        }\n        _2615 = _2633;\n    }\n    return _2615;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3084 = fa_vsm_texel(param);\n    int _3087 = entry & 3;\n    float _3090;\n    if (_3087 == 0)\n    {\n        _3090 = _3084.x;\n    }\n    else\n    {\n        float _3098;\n        if (_3087 == 1)\n        {\n            _3098 = _3084.y;\n        }\n        else\n        {\n            float _3106;\n            if (_3087 == 2)\n            {\n                _3106 = _3084.z;\n            }\n            else\n            {\n                _3106 = _3084.w;\n            }\n            _3098 = _3106;\n        }\n        _3090 = _3098;\n    }\n    return _3090;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3133 = 0.125 * exp2(float(level));\n    float _3139 = exp2(float(got - level));\n    float _3162 = _3133 * _3139;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3133)) + vec2(0.5))) / vec2(_3139)) * _3162), _3162, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3181 = 0.125 * exp2(float(level));\n    vec2 _3190 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3181));\n    float _3192 = _3190.x;\n    bool _3193 = _3192 < 0.0;\n    bool _3200;\n    if (!_3193)\n    {\n        _3200 = _3190.y < 0.0;\n    }\n    else\n    {\n        _3200 = _3193;\n    }\n    bool _3207;\n    if (!_3200)\n    {\n        _3207 = _3192 >= 64.0;\n    }\n    else\n    {\n        _3207 = _3200;\n    }\n    bool _3214;\n    if (!_3207)\n    {\n        _3214 = _3190.y >= 64.0;\n    }\n    else\n    {\n        _3214 = _3207;\n    }\n    if (_3214)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3230 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3190)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3230.y * 64) + _3230.x;\n    float _3242 = fa_vsm_entry(param, param_1);\n    if (_3242 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3254 = (int(_3242 + 0.5) >> 14) & 15;\n    if (_3254 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3254;\n        vec2 param_4 = _3190;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3242);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3190 * _3181), _3181, _3242);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3291 = int(found.w + 0.5);\n    int _3299 = (_3291 & 16383) - 1;\n    int _3305 = int(fa_shadows[44].w + 0.5);\n    float _3309 = found.z * 0.0078125;\n    float _3314;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3314 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3314 = found.z * 0.01171875;\n    }\n    float _3327 = _3314 * b.z;\n    int _3353 = _3299 / _3305;\n    vec2 _3364 = vec2(float(_3299 - (_3353 * _3305)), float(_3353)) * 136.0;\n    uv = ((_3364 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3327)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3364 + vec2(0.5)) / fa_shadows[46].xy, (_3364 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3398 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3403;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3403 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3403 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3327)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3403 * (1.0 + (0.5 * b.w))) / _3398), _3309, _3398, ((_3309 * min(b.w, 3.0)) * 0.5) / _3398);\n    fa_vsm_fresh = float(_3291 >> 18);\n    return (_3291 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2931 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2936 = clamp(dot(n, l), 0.0, 1.0);\n    float _2942 = sqrt(1.0 - (_2936 * _2936));\n    float _2950 = min(_2942 / max(_2936, 0.20000000298023223876953125), 4.0);\n    float _2955;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2955 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2955 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2980 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2955 * _2942)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2980.xy;\n    z = vec4(0.0);\n    float _2988 = _2980.x;\n    bool _2991 = _2988 < rect.x;\n    bool _3000;\n    if (!_2991)\n    {\n        _3000 = _2988 > rect.z;\n    }\n    else\n    {\n        _3000 = _2991;\n    }\n    bool _3009;\n    if (!_3000)\n    {\n        _3009 = _2980.y < rect.y;\n    }\n    else\n    {\n        _3009 = _3000;\n    }\n    bool _3018;\n    if (!_3009)\n    {\n        _3018 = _2980.y > rect.w;\n    }\n    else\n    {\n        _3018 = _3009;\n    }\n    bool _3025;\n    if (!_3018)\n    {\n        _3025 = _2980.z > 1.0;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    if (_3025)\n    {\n        return false;\n    }\n    float _3034;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3034 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3034 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2980.z - ((_3034 * (1.0 + (0.5 * _2950))) / _2931), fa_shadows[ci * 1 + 20].x, _2931, ((fa_shadows[ci * 1 + 20].x * min(_2950, 3.0)) * 0.5) / _2931);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2674 = fa_shadow_depth(param, param_1);\n    float _2678;\n    if (conv.x < 0.5)\n    {\n        _2678 = _2674;\n    }\n    else\n    {\n        _2678 = (conv.y * conv.z) / (conv.z - (_2674 * (conv.z - conv.y)));\n    }\n    return _2678;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2579;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2579 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2579 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2579, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2724 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2730 = vec2(cos(_2724), sin(_2724));\n    vec2 dir = _2730;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2739;\n        if (k < 0.0)\n        {\n            _2739 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2739 = k;\n        }\n        float _2762 = clamp((_2739 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2780 = sqrt((float(i) + 0.5) * 0.0625) * _2762;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2780));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2794 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2794 < (zr - (_2780 * plane)))\n            {\n                sum += _2794;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2822 = sum / cnt;\n        float _2832;\n        if (k < 0.0)\n        {\n            _2832 = (-k) / max(_2822, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2832 = k;\n        }\n        fa_shadow_want = ((max(zr - _2822, 0.0) * unit) * _2832) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2730;\n    }\n    float lit = 0.0;\n    int _2866 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2866; i_1++)\n    {\n        float _2885 = sqrt((float(i_1) + 0.5) / float(_2866)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2885));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2885 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2866);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4387 = int(fa_shadows[25].x + 0.5);\n    if (_4387 < 1)\n    {\n        return 1.0;\n    }\n    bool _4396 = fa_shadows[29].y > 0.5;\n    float _4406 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4409;\n    if (_4396)\n    {\n        _4409 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4387 - 1;\n        _4409 = fa_shadow_split_at(param);\n    }\n    if (_4406 > _4409)\n    {\n        return 1.0;\n    }\n    int _4431 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4396)\n    {\n        int _4448 = int(fa_shadows[45].w + 0.5);\n        float _4463 = log2(max(((fa_shadows[45].x * _4406) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4468 = clamp(int(floor(_4463)), 0, _4448);\n        own = _4468;\n        if (((fa_shadows[25].y > 0.0) && (_4463 > 0.0)) && (_4468 < _4448))\n        {\n            t = clamp((fract(_4463) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4493 = (_4431 == 2) && (own < _4448);\n        wide = _4493;\n        int _4495;\n        if (_4493)\n        {\n            _4495 = min((own + 2), _4448);\n        }\n        else\n        {\n            _4495 = own;\n        }\n        m = _4495;\n        end = _4448 + 1;\n        tries = _4448 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4511 = _4387 > 1;\n        bool _4518;\n        if (_4511)\n        {\n            _4518 = _4406 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4518 = _4511;\n        }\n        if (_4518)\n        {\n            m = 1;\n        }\n        bool _4522 = _4387 > 2;\n        bool _4529;\n        if (_4522)\n        {\n            _4529 = _4406 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4529 = _4522;\n        }\n        if (_4529)\n        {\n            m = 2;\n        }\n        bool _4533 = _4387 > 3;\n        bool _4540;\n        if (_4533)\n        {\n            _4540 = _4406 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4540 = _4533;\n        }\n        if (_4540)\n        {\n            m = 3;\n        }\n        int _4544 = min(_4387, 4);\n        end = _4544;\n        tries = _4544;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4396)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4580 = clamp(dot(n, l), 0.0, 1.0);\n        float _4586 = sqrt(1.0 - (_4580 * _4580));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4586, min(_4586 / max(_4580, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4679;\n    int _4750;\n    float _4778;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4396)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4633 = fa_vsm_page_at(param_1, param_2);\n            float _4635 = _4633.w;\n            bool _4636 = _4635 >= 0.0;\n            has = _4636;\n            none = (_4635 > (-1.5)) && (!_4636);\n            if (_4636)\n            {\n                vec4 param_3 = _4633;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4656 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4656;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4672 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4672;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4679 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4679 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4431;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4679;\n            float _4721 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4721;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4750 = end;\n            }\n            else\n            {\n                _4750 = m + 1;\n            }\n            m = _4750;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4396)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4778 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4778 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4797 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4778, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4406 - (fa_shadow_split_at(param_29) - _4797)) / _4797, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4396)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4396)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4846 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4406 - (fa_shadows[24].x - _4846)) / _4846, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4867;\n        if ((found + 1) < _4387)\n        {\n            _4867 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4867 = 1.0;\n        }\n        s = mix(s, _4867, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5039 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5045;\n    if (_5039)\n    {\n        _5045 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5045 = _5039;\n    }\n    if (_5045)\n    {\n        float _5059 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5067 = vec4(fa_world_pos, 1.0);\n        float _5073 = dot(fa_mesh_fs_params[28], _5067);\n        if (_5073 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5092 = vec2(dot(fa_mesh_fs_params[26], _5067), dot(fa_mesh_fs_params[27], _5067)) / vec2(_5073);\n            float _5097 = (_5092.x * 0.5) + 0.5;\n            float _5101;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5101 = (_5092.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5101 = 0.5 - (_5092.y * 0.5);\n            }\n            bool _5117 = _5097 >= 0.0;\n            bool _5123;\n            if (_5117)\n            {\n                _5123 = _5097 < 1.0;\n            }\n            else\n            {\n                _5123 = _5117;\n            }\n            bool _5129;\n            if (_5123)\n            {\n                _5129 = _5101 >= 0.0;\n            }\n            else\n            {\n                _5129 = _5123;\n            }\n            bool _5135;\n            if (_5129)\n            {\n                _5135 = _5101 < 1.0;\n            }\n            else\n            {\n                _5135 = _5129;\n            }\n            if (_5135)\n            {\n                vec4 _5160 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5097, _5101) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5163 = _5160.w > 0.5;\n                bool _5179;\n                if (_5163)\n                {\n                    _5179 = abs(_5059 - _5160.x) <= (((0.00200000009499490261077880859375 * _5059) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5179 = _5163;\n                }\n                if (_5179)\n                {\n                    rt_hit = true;\n                    rt_vis = _5160.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5186 = !rt_hit;\n    bool _5193;\n    if (!_5186)\n    {\n        _5193 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5193 = _5186;\n    }\n    if (_5193)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5202 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5202;\n    }\n    if (rt_hit)\n    {\n        float _5209;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5209 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5209 = rt_vis;\n        }\n        return _5209;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5232 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5235 = _5232.w > 0.5;\n    bool _5245;\n    if (_5235)\n    {\n        _5245 = abs(d - _5232.x) <= tol;\n    }\n    else\n    {\n        _5245 = _5235;\n    }\n    if (_5245)\n    {\n        best = min(best, mod(floor(_5232.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3462 = int(face.y + 0.5);\n    int _3473 = 32 >> _3462;\n    int _3476 = 32 >> ((want < _3462) ? _3462 : want);\n    int n = _3476;\n    vec2 _3488 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3500 = ivec2(clamp(floor(_3488 * float(_3476)), vec2(0.0), vec2(float(_3476 - 1))));\n    ivec2 page = _3500;\n    int _3518 = (((((_3473 * _3473) - (_3476 * _3476)) * 4) / 3) + (_3500.y * _3476)) + _3500.x;\n    int param = int(face.x + 0.5) + (_3518 >> 2);\n    vec4 _3528 = fa_light_texel(param);\n    int _3531 = _3518 & 3;\n    float _3535;\n    if (_3531 == 0)\n    {\n        _3535 = _3528.x;\n    }\n    else\n    {\n        float _3543;\n        if (_3531 == 1)\n        {\n            _3543 = _3528.y;\n        }\n        else\n        {\n            float _3551;\n            if (_3531 == 2)\n            {\n                _3551 = _3528.z;\n            }\n            else\n            {\n                _3551 = _3528.w;\n            }\n            _3543 = _3551;\n        }\n        _3535 = _3543;\n    }\n    if (_3535 < 0.5)\n    {\n        return -1;\n    }\n    int _3570 = int(_3535 + 0.5);\n    int _3574 = (_3570 >> 14) & 15;\n    int _3576 = 32 >> _3574;\n    n = _3576;\n    float _3579 = float(_3576);\n    page = ivec2(clamp(floor(_3488 * _3579), vec2(0.0), vec2(float(_3576 - 1))));\n    int _3591 = (_3570 & 16383) - 1;\n    int _3596 = int(fa_shadows[44].w + 0.5);\n    float _3607 = ((2.0 * face.z) * q.z) / (_3579 * 128.0);\n    float _3612;\n    if (biases.y > 0.0)\n    {\n        _3612 = biases.y;\n    }\n    else\n    {\n        _3612 = 1.5 * _3607;\n    }\n    vec3 _3626 = q + (dq * _3612);\n    float _3634 = _3626.z;\n    int _3654 = _3591 / _3596;\n    vec2 _3664 = vec2(float(_3591 - (_3654 * _3596)), float(_3654)) * 136.0;\n    uv = ((_3664 + vec2(4.0)) + clamp(((((_3626.xy / vec2((2.0 * face.z) * max(_3634, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3664 + vec2(0.5)) / fa_shadows[46].xy, (_3664 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3694;\n    if (biases.x > 0.0)\n    {\n        _3694 = biases.x;\n    }\n    else\n    {\n        _3694 = 1.5 * _3607;\n    }\n    z = vec4(_3634 - (_3694 * (1.0 + (0.5 * biases.z))), _3607, (_3607 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3570 >> 18);\n    return _3574;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3728 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3735;\n    if (!_3728)\n    {\n        _3735 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3735 = _3728;\n    }\n    if (_3735)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3748 = fa_light_texel(param);\n    float _3749 = _3748.x;\n    if (_3749 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3758 = int(_3749 + 0.5);\n    int param_1 = _3758;\n    vec4 _3762 = fa_light_texel(param_1);\n    int param_2 = _3758 + 1;\n    vec4 _3767 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3770 = _3762.y;\n    if (_3770 > 0.0)\n    {\n        float _3787 = 1.0 - smoothstep(0.75 * _3770, _3770, length(world - fa_shadows[27].xyz));\n        fade = _3787;\n        if (_3787 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3795 = _3762.x;\n    bool _3796 = _3795 > 2.5;\n    int face = 0;\n    bool _3800 = _3795 > 3.5;\n    bool _3812;\n    if (!_3800)\n    {\n        bool _3805 = !_3796;\n        bool _3811;\n        if (_3805)\n        {\n            _3811 = _3795 > 1.5;\n        }\n        else\n        {\n            _3811 = _3805;\n        }\n        _3812 = _3811;\n    }\n    else\n    {\n        _3812 = _3800;\n    }\n    if (_3812)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3826 = clamp(dot(n, l), 0.0, 1.0);\n    float _3832 = sqrt(1.0 - (_3826 * _3826));\n    int _3837 = int(_3762.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3796)\n    {\n        int param_4 = _3758 + 2;\n        vec4 _3856 = fa_light_texel(param_4);\n        int param_5 = (_3758 + 3) + face;\n        vec4 _3863 = fa_light_texel(param_5);\n        if (_3863.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3874 = world - lpos;\n        vec3 axis;\n        if (_3800)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3874;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3832;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3758 + 4;\n            vec3 _3904 = fa_light_texel(param_12).xyz;\n            int param_13 = _3758 + 5;\n            vec3 _3910 = fa_light_texel(param_13).xyz;\n            int param_14 = _3758 + 6;\n            vec3 _3916 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3874, _3904), dot(_3874, _3910), dot(_3874, _3916));\n            vec3 _3936 = vec3(dot(n, _3904), dot(n, _3910), dot(n, _3916));\n            axis = _3936;\n            dq = _3936 * _3832;\n        }\n        planes = _3856.xy;\n        bool _3946 = q.z < _3856.x;\n        bool _3955;\n        if (!_3946)\n        {\n            _3955 = q.z > planes.y;\n        }\n        else\n        {\n            _3955 = _3946;\n        }\n        bool _3968;\n        if (!_3955)\n        {\n            _3968 = abs(q.x) > (_3856.w * q.z);\n        }\n        else\n        {\n            _3968 = _3955;\n        }\n        bool _3981;\n        if (!_3968)\n        {\n            _3981 = abs(q.y) > (_3856.w * q.z);\n        }\n        else\n        {\n            _3981 = _3968;\n        }\n        if (_3981)\n        {\n            return 1.0;\n        }\n        float _3988 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3767.xy, min(sqrt(1.0 - (_3988 * _3988)) / max(abs(dot(n, _3874)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3863.xy, _3856.w, 0.0);\n        int _4061 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3856.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3767.z)), int(_3863.z + 0.5), 5);\n        own = _4061;\n        bool _4066 = (_3837 == 2) && (_4061 < 5);\n        wide = _4066;\n        tries = _4066 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4075 = (_3758 + 2) + (face * 6);\n        int param_15 = _4075;\n        int param_16 = _4075 + 1;\n        int param_17 = _4075 + 3;\n        vec4 _4089 = fa_light_texel(param_17);\n        int param_18 = _4075 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4075 + 5;\n        vec4 _4098 = fa_light_texel(param_19);\n        float _4110 = _4098.x * max(dot(_4089, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4127 = clamp(dot(n, _4089.xyz), -1.0, 1.0);\n        float _4146 = min(sqrt(1.0 - (_4127 * _4127)) / max(abs(dot(n, world - lpos)) / max(dot(_4089, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4149 = _3767.y;\n        float _4151;\n        if (_4149 > 0.0)\n        {\n            _4151 = _4149;\n        }\n        else\n        {\n            _4151 = 1.5 * _4110;\n        }\n        vec4 _4171 = vec4(world + (n * (_4151 * _3832)), 1.0);\n        float _4175 = dot(_4089, _4171);\n        if (_4175 < _4098.y)\n        {\n            return 1.0;\n        }\n        vec2 _4192 = vec2(dot(fa_light_texel(param_15), _4171), dot(fa_light_texel(param_16), _4171)) / vec2(_4175);\n        uv = _4192;\n        bool _4197 = _4192.x < rect.x;\n        bool _4206;\n        if (!_4197)\n        {\n            _4206 = uv.x > rect.z;\n        }\n        else\n        {\n            _4206 = _4197;\n        }\n        bool _4215;\n        if (!_4206)\n        {\n            _4215 = uv.y < rect.y;\n        }\n        else\n        {\n            _4215 = _4206;\n        }\n        bool _4224;\n        if (!_4215)\n        {\n            _4224 = uv.y > rect.w;\n        }\n        else\n        {\n            _4224 = _4215;\n        }\n        if (_4224)\n        {\n            return 1.0;\n        }\n        float _4230 = _3767.x;\n        float _4232;\n        if (_4230 > 0.0)\n        {\n            _4232 = _4230;\n        }\n        else\n        {\n            _4232 = 1.5 * _4110;\n        }\n        z = vec4(_4175 - (_4232 * (1.0 + (0.5 * _4146))), _4110, (_4110 * min(_4146, 3.0)) * 0.5, 0.0);\n        planes = _4098.yz;\n    }\n    float s = -1.0;\n    int _4272;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4304;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3796)\n        {\n            if (wide)\n            {\n                _4272 = min((own + 2), 5);\n            }\n            else\n            {\n                _4272 = own;\n            }\n            int param_20 = _4272;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4293 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4293;\n            if (_4293 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4304 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4304 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3837;\n        float param_37 = _3762.w;\n        float param_38 = _4304;\n        float _4347 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4347 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4347;\n        if (_3796)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4367;\n    if (s < 0.0)\n    {\n        _4367 = 1.0;\n    }\n    else\n    {\n        _4367 = mix(1.0, s, fade);\n    }\n    return _4367;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5265 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5271;\n    if (_5265)\n    {\n        _5271 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5271 = _5265;\n    }\n    bool _5277;\n    if (_5271)\n    {\n        _5277 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5277 = _5271;\n    }\n    if (_5277)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5289 = fa_light_texel(param);\n        float _5290 = _5289.z;\n        if (_5290 > 0.5)\n        {\n            traced = true;\n            float _5303 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5309 = ((0.00200000009499490261077880859375 * _5303) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5315 = vec4(world, 1.0);\n            float _5320 = dot(fa_mesh_fs_params[28], _5315);\n            if (_5320 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5337 = vec2(dot(fa_mesh_fs_params[26], _5315), dot(fa_mesh_fs_params[27], _5315)) / vec2(_5320);\n                float _5342 = (_5337.x * 0.5) + 0.5;\n                float _5346;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5346 = (_5337.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5346 = 0.5 - (_5337.y * 0.5);\n                }\n                bool _5362 = _5342 >= 0.0;\n                bool _5368;\n                if (_5362)\n                {\n                    _5368 = _5342 < 1.0;\n                }\n                else\n                {\n                    _5368 = _5362;\n                }\n                bool _5374;\n                if (_5368)\n                {\n                    _5374 = _5346 >= 0.0;\n                }\n                else\n                {\n                    _5374 = _5368;\n                }\n                bool _5380;\n                if (_5374)\n                {\n                    _5380 = _5346 < 1.0;\n                }\n                else\n                {\n                    _5380 = _5374;\n                }\n                if (_5380)\n                {\n                    ivec2 _5387 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5398 = clamp(ivec2(vec2(_5342, _5346) * fa_mesh_fs_params[24].zw), ivec2(0), _5387 - ivec2(1));\n                    float _5402;\n                    if (_5290 < 1.5)\n                    {\n                        _5402 = 1.0;\n                    }\n                    else\n                    {\n                        _5402 = (_5290 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5417 = texelFetch(fa_screen_tex_fa_shadow_smp, _5398, 0);\n                    bool _5420 = _5417.w > 0.5;\n                    bool _5430;\n                    if (_5420)\n                    {\n                        _5430 = abs(_5303 - _5417.x) <= _5309;\n                    }\n                    else\n                    {\n                        _5430 = _5420;\n                    }\n                    if (_5430)\n                    {\n                        best = mod(floor(_5417.z / _5402), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5398 + ivec2(-1);\n                        ivec2 param_2 = _5387;\n                        float param_3 = _5303;\n                        float param_4 = _5309;\n                        float param_5 = _5402;\n                        float param_6 = best;\n                        float _5455 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5455;\n                        ivec2 param_7 = _5398 + ivec2(0, -1);\n                        ivec2 param_8 = _5387;\n                        float param_9 = _5303;\n                        float param_10 = _5309;\n                        float param_11 = _5402;\n                        float param_12 = _5455;\n                        float _5470 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5470;\n                        ivec2 param_13 = _5398 + ivec2(1, -1);\n                        ivec2 param_14 = _5387;\n                        float param_15 = _5303;\n                        float param_16 = _5309;\n                        float param_17 = _5402;\n                        float param_18 = _5470;\n                        float _5485 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5485;\n                        ivec2 param_19 = _5398 + ivec2(-1, 0);\n                        ivec2 param_20 = _5387;\n                        float param_21 = _5303;\n                        float param_22 = _5309;\n                        float param_23 = _5402;\n                        float param_24 = _5485;\n                        float _5500 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5500;\n                        ivec2 param_25 = _5398 + ivec2(1, 0);\n                        ivec2 param_26 = _5387;\n                        float param_27 = _5303;\n                        float param_28 = _5309;\n                        float param_29 = _5402;\n                        float param_30 = _5500;\n                        float _5515 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5515;\n                        ivec2 param_31 = _5398 + ivec2(-1, 1);\n                        ivec2 param_32 = _5387;\n                        float param_33 = _5303;\n                        float param_34 = _5309;\n                        float param_35 = _5402;\n                        float param_36 = _5515;\n                        float _5530 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5530;\n                        ivec2 param_37 = _5398 + ivec2(0, 1);\n                        ivec2 param_38 = _5387;\n                        float param_39 = _5303;\n                        float param_40 = _5309;\n                        float param_41 = _5402;\n                        float param_42 = _5530;\n                        float _5545 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5545;\n                        ivec2 param_43 = _5398 + ivec2(1);\n                        ivec2 param_44 = _5387;\n                        float param_45 = _5303;\n                        float param_46 = _5309;\n                        float param_47 = _5402;\n                        float param_48 = _5545;\n                        float _5560 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5560;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5563 = !traced;\n    bool _5570;\n    if (!_5563)\n    {\n        _5570 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5570 = _5563;\n    }\n    if (_5570)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5583 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5583;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7715 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7722;\n    if (!_7715)\n    {\n        _7722 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7722 = _7715;\n    }\n    if (_7722)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7735 = fa_light_texel(param);\n    float _7736 = _7735.y;\n    float len = _7736;\n    if (_7736 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7746 = fa_mesh_fs_params[70].x > 0.0;\n    bool _7754;\n    if (_7746)\n    {\n        _7754 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _7754 = _7746;\n    }\n    vec4 _7755;\n    if (_7754)\n    {\n        _7755 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _7755 = fa_mesh_fs_params[0];\n    }\n    float _7766 = length(world - _7755.xyz);\n    float _7775 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7766);\n    if (_7775 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7781 = len;\n    float _7784 = min(_7781, 0.89999997615814208984375 * dist);\n    len = _7784;\n    float _7789 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7766);\n    float _7794 = _7789 + (0.5 * _7784);\n    vec3 _7800 = world + (gn * _7789);\n    float _7802 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7863;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7817 = (float(k) + _7802) * 0.083333335816860198974609375;\n        vec3 _7825 = _7800 + (l * (_7817 * len));\n        vec4 _7831 = vec4(_7825, 1.0);\n        float _7836 = dot(fa_mesh_fs_params[28], _7831);\n        if (_7836 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7854 = vec2(dot(fa_mesh_fs_params[26], _7831), dot(fa_mesh_fs_params[27], _7831)) / vec2(_7836);\n        float _7858 = _7854.x * 0.5;\n        float _7859 = _7858 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7863 = (_7854.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7863 = 0.5 - (_7854.y * 0.5);\n        }\n        bool _7879 = _7859 < 0.0;\n        bool _7886;\n        if (!_7879)\n        {\n            _7886 = _7859 >= 1.0;\n        }\n        else\n        {\n            _7886 = _7879;\n        }\n        bool _7893;\n        if (!_7886)\n        {\n            _7893 = _7863 < 0.0;\n        }\n        else\n        {\n            _7893 = _7886;\n        }\n        bool _7900;\n        if (!_7893)\n        {\n            _7900 = _7863 >= 1.0;\n        }\n        else\n        {\n            _7900 = _7893;\n        }\n        if (_7900)\n        {\n            break;\n        }\n        vec4 _7924 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7859, _7863) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7924.w < 0.5)\n        {\n            continue;\n        }\n        float _7942 = (dot(fa_mesh_fs_params[29].xyz, _7825) + fa_mesh_fs_params[29].w) - _7924.x;\n        if ((_7942 > _7789) && (_7942 < _7794))\n        {\n            occ = max(occ, (1.0 - (_7817 * _7817)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7859, 0.5 - _7858), min(_7863, 1.0 - _7863))));\n        }\n    }\n    return 1.0 - (occ * _7775);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8638 = fa_baked_keep(param);\n    if (_8638 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8664 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14055 = _8664.color;\n    float _14056 = _8664.attenuation;\n    float _14057 = _8664.shadow;\n    bool _8668 = shadow_always || fa_light_is_area;\n    bool _8675;\n    if (!_8668)\n    {\n        _8675 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8675 = _8668;\n    }\n    bool _8684;\n    if (!_8675)\n    {\n        _8684 = dot(seen, _8664.direction) > 0.0;\n    }\n    else\n    {\n        _8684 = _8675;\n    }\n    bool _8693;\n    if (!_8684)\n    {\n        _8693 = dot(coat, _8664.direction) > 0.0;\n    }\n    else\n    {\n        _8693 = _8684;\n    }\n    bool _8700;\n    if (_8693)\n    {\n        _8700 = _8664.type == 0;\n    }\n    else\n    {\n        _8700 = _8693;\n    }\n    if (_8700 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8664.direction;\n        float _8711 = fa_shadow_factor(param_5, param_6);\n        _14057 = _8711;\n        _14055 *= _8711;\n    }\n    else\n    {\n        bool _8726;\n        if (_8693)\n        {\n            _8726 = _8664.type != 0;\n        }\n        else\n        {\n            _8726 = _8693;\n        }\n        bool _8732;\n        if (_8726)\n        {\n            _8732 = _14056 > 0.0;\n        }\n        else\n        {\n            _8732 = _8726;\n        }\n        if (_8732)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8664.direction;\n            float _8751 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14057 = _8751;\n            _14055 *= _8751;\n        }\n    }\n    bool _8765;\n    if (_8693)\n    {\n        _8765 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8765 = _8693;\n    }\n    bool _8771;\n    if (_8765)\n    {\n        _8771 = _14056 > 0.0;\n    }\n    else\n    {\n        _8771 = _8765;\n    }\n    if (_8771)\n    {\n        float _8778;\n        if (_8664.type == 0)\n        {\n            _8778 = 1000000000.0;\n        }\n        else\n        {\n            _8778 = _8664._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8664.direction;\n        float param_18 = _8778;\n        float _8796 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14057 *= _8796;\n        _14055 *= _8796;\n    }\n    float _8809 = _14056;\n    float _8810 = _8809 * _8638;\n    _14056 = _8810;\n    vec3 _8814 = _14055;\n    vec3 _8815 = _8814 * _8638;\n    _14055 = _8815;\n    return LightSample(_8664.direction, _8815, _8810, _14057, _8664._distance, _8664.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8886 = v - (n * dot(v, n));\n    vec3 t = _8886;\n    float _8890 = dot(_8886, _8886);\n    float l2 = _8890;\n    if (_8890 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8900;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8900 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8900 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8900;\n        l2 = dot(_8900, _8900);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9287;\n    if ((j == 0) || (j == 7))\n    {\n        _9287 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9297;\n        if ((j == 3) || (j == 4))\n        {\n            _9297 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9297 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9287 = _9297;\n    }\n    float _9318;\n    if ((j == 1) || (j == 2))\n    {\n        _9318 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9327;\n        if ((j == 5) || (j == 6))\n        {\n            _9327 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9327 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9318 = _9327;\n    }\n    return (pc + (ex * _9287)) + (ey * _9318);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8935 = dot(a, a);\n    float _8939 = dot(b, b);\n    if ((_8935 < 1.0000000195414813782625560981111e-24) || (_8939 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8953 = a * inversesqrt(_8935);\n    vec3 _8958 = b * inversesqrt(_8939);\n    float _8962 = dot(_8953, _8958);\n    float _8965 = abs(_8962);\n    float g = (((((((((((0.0416471660137176513671875 * _8965) - 0.1924748718738555908203125) * _8965) + 0.4179156124591827392578125) * _8965) - 0.616057217121124267578125) * _8965) + 0.777722418308258056640625) * _8965) - 0.999542415142059326171875) * _8965) + 1.570791721343994140625;\n    if (_8962 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8962 * _8962), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8953, _8958) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9022 = a.z > 0.0;\n    bool _9026 = b.z > 0.0;\n    if (_9022 && _9026)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9022 != _9026)\n        {\n            vec3 _9061 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9061.z = 0.0;\n            if (_9022)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9061;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9061;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9061;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9061;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9110 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9136 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9162 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9188 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9110;\n    vec3 param_1 = _9136;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9136;\n    vec3 param_7 = _9162;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9162;\n    vec3 param_13 = _9188;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9188;\n    vec3 param_19 = _9110;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9356 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9374;\n    for (int k = 0; k < (2 * _9356); k++)\n    {\n        bool _9371 = k >= _9356;\n        if (_9371)\n        {\n            _9374 = k - _9356;\n        }\n        else\n        {\n            _9374 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9356 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9420 = 2 * _9374;\n            int param_4 = _9420 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9420 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9420 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9457 = bvec4(_9371);\n        vec4 param_16 = vec4(_9457.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9457.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9457.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9457.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9468 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9371)\n        {\n            vec2 _14381 = sum;\n            _14381.y = _14381.y + _9468;\n            sum = _14381;\n        }\n        else\n        {\n            vec2 _14384 = sum;\n            _14384.x = _14384.x + _9468;\n            sum = _14384;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9492 = fa_light_base(param);\n    int param_1 = _9492;\n    int param_2 = _9492 + 1;\n    int param_3 = _9492 + 2;\n    int param_4 = _9492 + 4;\n    vec4 _9514 = fa_light_texel(param_4);\n    int param_5 = _9492 + 5;\n    vec4 _9519 = fa_light_texel(param_5);\n    int param_6 = _9492 + 6;\n    vec4 _9524 = fa_light_texel(param_6);\n    float _9525 = _9524.w;\n    vec3 _9530 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9532 = _9525 < 1.5;\n    bool _9539;\n    if (_9532)\n    {\n        _9539 = dot(normalize(fa_light_texel(param_3).xyz), _9530) >= 0.0;\n    }\n    else\n    {\n        _9539 = _9532;\n    }\n    if (_9539)\n    {\n        return vec3(0.0);\n    }\n    bool _9548 = (_9525 > 0.5) && _9532;\n    float _9552 = _9548 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9555 = _9514.xyz;\n    float _9557 = _9514.w;\n    vec3 _9563 = _9519.xyz;\n    float _9565 = _9519.w;\n    vec3 up = _9563 * (_9565 * _9552);\n    float _9571;\n    if (_9548)\n    {\n        _9571 = (3.1415927410125732421875 * _9557) * _9557;\n    }\n    else\n    {\n        _9571 = (4.0 * _9557) * _9565;\n    }\n    if (_9525 > 1.5)\n    {\n        vec3 _9597 = cross(_9555, -_9530);\n        vec3 perp = _9597;\n        float _9601 = dot(_9597, _9597);\n        vec3 _9604;\n        if (_9601 > 1.0000000133514319600180897396058e-10)\n        {\n            _9604 = perp * inversesqrt(_9601);\n        }\n        else\n        {\n            _9604 = _9563;\n        }\n        perp = _9604;\n        up = _9604 * _9565;\n    }\n    float _9625 = max(_9571, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9635 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9635;\n    vec3 param_10 = n;\n    vec3 param_11 = _9530;\n    vec3 param_12 = _9635;\n    vec3 param_13 = n;\n    vec3 param_14 = _9555 * (_9557 * _9552);\n    vec3 param_15 = _9635;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9666 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9666;\n    vec2 param_21 = _9666 + vec2(64.0, 0.0);\n    vec4 _9676 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9525;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9688 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9688.x) + (((f0 * _9676.x) + ((vec3(f90) - f0) * _9676.y)) * _9688.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9530, _9530)) + _9625) / _9625) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7326 = 1.0 / alpha;\n    return ((2.0 + _7326) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7326)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7361 = max(dot(L.nc, l), 0.0);\n    float _7367 = max(dot(L.nc, h), 0.0);\n    float _7376 = ((_7367 * _7367) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7376) * _7376)) * (0.5 / max(mix((2.0 * _7361) * L.coat_ndv, _7361 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7361)) * _7361;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9725;\n    if (L.sheen_on)\n    {\n        _9725 = L.sheen_scale;\n    }\n    else\n    {\n        _9725 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9725);\n    vec3 _9738 = normalize(l + v);\n    int param = li;\n    vec3 _9749 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9758 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9738), 0.0);\n        float param_3 = _9758;\n        float param_4 = ndv;\n        result += ((L.sheen * _9749) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9758)) * _9758) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9738;\n        float param_8 = max(dot(v, _9738), 0.0);\n        result += (_9749 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7229 = tdh / at;\n    float _7233 = bdh / ab;\n    float _7245 = ((_7229 * _7229) + (_7233 * _7233)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7245) * _7245);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7429 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7433 = max(_7429 * 0.25, 1.0);\n    float _7455 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7459 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7455) * pow(sqrt(max(1.0 - (_7455 * _7455), 0.0)), _7429)) * (_7429 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7459) * pow(sqrt(max(1.0 - (_7459 * _7459), 0.0)), _7433)) * (_7433 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7506 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7519 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7585 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7585) * _7585);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7519 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7506);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7519;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7519 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7506, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7506));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6493 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6496 = _6493.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6496 * _6496, exp2((-9.27999973297119140625) * ndv)) * _6496) + _6493.y)) + _6493.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5928 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5935 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5942 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5948 = dot(bx.xyz, d);\n    float _5952 = dot(by.xyz, d);\n    float _5956 = dot(bz.xyz, d);\n    float _5962;\n    if (_5948 > 9.9999999747524270787835121154785e-07)\n    {\n        _5962 = (1.0 - _5928) / _5948;\n    }\n    else\n    {\n        float _5976;\n        if (_5948 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5976 = ((-1.0) - _5928) / _5948;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0;\n        }\n        _5962 = _5976;\n    }\n    float tx = _5962;\n    float _5993;\n    if (_5952 > 9.9999999747524270787835121154785e-07)\n    {\n        _5993 = (1.0 - _5935) / _5952;\n    }\n    else\n    {\n        float _6006;\n        if (_5952 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6006 = ((-1.0) - _5935) / _5952;\n        }\n        else\n        {\n            _6006 = 1000000015047466219876688855040.0;\n        }\n        _5993 = _6006;\n    }\n    float ty = _5993;\n    float _6022;\n    if (_5956 > 9.9999999747524270787835121154785e-07)\n    {\n        _6022 = (1.0 - _5942) / _5956;\n    }\n    else\n    {\n        float _6035;\n        if (_5956 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6035 = ((-1.0) - _5942) / _5956;\n        }\n        else\n        {\n            _6035 = 1000000015047466219876688855040.0;\n        }\n        _6022 = _6035;\n    }\n    float _6047 = tx;\n    float _6050 = (_6047 > 0.0) ? _6047 : 1000000015047466219876688855040.0;\n    tx = _6050;\n    float _6051 = ty;\n    float _6054 = (_6051 > 0.0) ? _6051 : 1000000015047466219876688855040.0;\n    ty = _6054;\n    float _6064 = min(_6050, min(_6054, (_6022 > 0.0) ? _6022 : 1000000015047466219876688855040.0));\n    if (_6064 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6080 = (fa_world_pos + (d * _6064)) - posw.xyz;\n    vec3 _6085;\n    if (dot(_6080, _6080) > 1.0000000133514319600180897396058e-10)\n    {\n        _6085 = normalize(_6080);\n    }\n    else\n    {\n        _6085 = d;\n    }\n    return _6085;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5761;\n    if (lv == 0)\n    {\n        _5761 = 0.0;\n    }\n    else\n    {\n        _5761 = res + 2.0;\n    }\n    float _5771;\n    if (lv == 0)\n    {\n        _5771 = 0.0;\n    }\n    else\n    {\n        _5771 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5761, _5771)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5817;\n    if (res > 64.5)\n    {\n        _5817 = 5.0;\n    }\n    else\n    {\n        _5817 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5832 = clamp(rough, 0.0, 1.0) * (_5817 - 1.0);\n    int _5839 = int(min(floor(_5832), _5817 - 2.0));\n    float _5844 = _5832 - float(_5839);\n    vec3 param = d;\n    vec2 _5848 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5839;\n    vec2 param_4 = _5848;\n    vec3 _5858 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5844 < 0.00200000009499490261077880859375)\n    {\n        return _5858;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5839 + 1;\n    vec2 param_8 = _5848;\n    return mix(_5858, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5844));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6111 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6115 = _6111 > 0.0005000000237487256526947021484375;\n    bool _6121;\n    if (_6115)\n    {\n        _6121 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6121 = _6115;\n    }\n    if (_6121)\n    {\n        float _6127 = rough * rough;\n        float _6156 = 0.60000002384185791015625 * _6127;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6127)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6156, 0.0500000007450580596923828125 + _6156, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6127 * 0.60000002384185791015625)) * _6111;\n    }\n    vec4 _6220;\n    vec4 _6241;\n    vec4 _6255;\n    vec4 _6269;\n    vec4 _6283;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6111;\n        bool _6210;\n        if (_6115)\n        {\n            _6210 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6210 = _6115;\n        }\n        bool run = _6210;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6220 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6220 = fa_mesh_fs_params[47];\n            }\n            origin = _6220.xy;\n            res = _6220.z;\n            wgt = _6220.w;\n            run = _6220.w > 0.0;\n            if (t == 1)\n            {\n                _6241 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6241 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6255 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6255 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6269 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6269 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6283 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6283 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6241;\n                vec4 param_2 = _6255;\n                vec4 param_3 = _6269;\n                vec4 param_4 = _6283;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7049 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7049, _7049) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7049), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7077;\n            if (L.aniso >= 0.0)\n            {\n                _7077 = L.b;\n            }\n            else\n            {\n                _7077 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7077, v), _7077), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7108 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7108.x) + (vec3(L.f90) * _7108.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7178 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7178.x) + _7178.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8045 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8049 = fa_xm_origin(param_1);\n    vec2 _8055 = (uv * _8045) - vec2(0.5);\n    vec2 _8058 = fract(_8055);\n    vec2 _8061 = floor(_8055);\n    vec2 param_2 = _8045;\n    vec2 param_3 = _8049;\n    vec2 param_4 = _8061;\n    vec2 param_5 = _8045;\n    vec2 param_6 = _8049;\n    vec2 param_7 = _8061 + vec2(1.0, 0.0);\n    vec2 param_8 = _8045;\n    vec2 param_9 = _8049;\n    vec2 param_10 = _8061 + vec2(0.0, 1.0);\n    vec2 param_11 = _8045;\n    vec2 param_12 = _8049;\n    vec2 param_13 = _8061 + vec2(1.0);\n    vec3 _8103 = vec3(_8058.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8103), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8103), vec3(_8058.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8122 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8126 = clamp(lod, 0.0, _8122);\n    int _8130 = int(floor(_8126));\n    int param = _8130;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8140 = float(_8130);\n    float _8141 = _8126 - _8140;\n    bool _8143 = _8141 > 0.001000000047497451305389404296875;\n    bool _8150;\n    if (_8143)\n    {\n        _8150 = _8140 < _8122;\n    }\n    else\n    {\n        _8150 = _8143;\n    }\n    if (_8150)\n    {\n        int param_2 = _8130 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8141));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8176 = fa_env_brdf(param, param_1);\n    vec3 _8200 = ((vec3(1.0) - clamp((f0 * _8176.x) + (vec3(f90) * _8176.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8200;\n    float _8206 = max(s.thickness, 0.0);\n    bool _8211 = _8206 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8211)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8206);\n    }\n    bool _8236 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8242;\n    if (_8236)\n    {\n        _8242 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8242 = _8236;\n    }\n    bool _8249;\n    if (!_8242)\n    {\n        _8249 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8249 = _8242;\n    }\n    if (_8249)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8264 = vec4(fa_world_pos, 1.0);\n    float _8269 = dot(fa_mesh_fs_params[28], _8264);\n    vec2 uv0 = vec2(0.5);\n    if (_8269 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8287 = vec2(dot(fa_mesh_fs_params[26], _8264), dot(fa_mesh_fs_params[27], _8264)) / vec2(_8269);\n        float _8295;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8295 = (_8287.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8295 = 0.5 - (_8287.y * 0.5);\n        }\n        uv0 = vec2((_8287.x * 0.5) + 0.5, _8295);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8316 = fa_xm_size(param_2);\n        vec2 _8324 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8316);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8324), 0).w > 0.5)\n        {\n            int _8344 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8367 = abs(dx) > _8344;\n                    bool _8375;\n                    if (!_8367)\n                    {\n                        _8375 = abs(dy) > _8344;\n                    }\n                    else\n                    {\n                        _8375 = _8367;\n                    }\n                    if (_8375)\n                    {\n                        continue;\n                    }\n                    vec4 _8396 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8324 + vec2(float(dx), float(dy)), vec2(0.0), _8316 - vec2(1.0))), 0);\n                    if (_8396.w > 0.5)\n                    {\n                        acc += _8396.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8200 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8211)\n    {\n        vec4 _8444 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8206), 1.0);\n        float _8449 = dot(fa_mesh_fs_params[28], _8444);\n        uv = vec2(0.5);\n        if (_8449 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8466 = vec2(dot(fa_mesh_fs_params[26], _8444), dot(fa_mesh_fs_params[27], _8444)) / vec2(_8449);\n            float _8474;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8474 = (_8466.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8474 = 0.5 - (_8466.y * 0.5);\n            }\n            uv = vec2((_8466.x * 0.5) + 0.5, _8474);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4911 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4914;\n            if (_4911 == 0)\n            {\n                _4914 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4922;\n                if (_4911 == 1)\n                {\n                    _4922 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4930;\n                    if (_4911 == 2)\n                    {\n                        _4930 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4938;\n                        if (_4911 == 3)\n                        {\n                            _4938 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4948 = bvec3(_4911 == 4);\n                            _4938 = vec3(_4948.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4948.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4948.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4930 = _4938;\n                    }\n                    _4922 = _4930;\n                }\n                _4914 = _4922;\n            }\n            paint = mix(_4914, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4970 = int(fa_shadows[25].x + 0.5);\n    float _4980 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4983 = _4970 > 0;\n    bool _4992;\n    if (_4983)\n    {\n        int param = _4970 - 1;\n        _4992 = _4980 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4992 = _4983;\n    }\n    if (_4992)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4996 = _4970 > 1;\n        bool _5003;\n        if (_4996)\n        {\n            _5003 = _4980 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5003 = _4996;\n        }\n        if (_5003)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5007 = _4970 > 2;\n        bool _5014;\n        if (_5007)\n        {\n            _5014 = _4980 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5014 = _5007;\n        }\n        if (_5014)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5018 = _4970 > 3;\n        bool _5025;\n        if (_5018)\n        {\n            _5025 = _4980 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5025 = _5018;\n        }\n        if (_5025)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10280 = ivec2(frag) & ivec2(3);\n    int _10283 = _10280.x;\n    int _10286 = _10280.y;\n    int _10287 = _10286 & 1;\n    int _10300 = _10286 >> 1;\n    return (float((4 * ((2 * ((_10283 & 1) ^ _10287)) + _10287)) + ((2 * ((_10283 >> 1) ^ _10300)) + _10300)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10323 = fa_mesh_fs_params[54].z > 0.5;\n    if (_10323)\n    {\n        vec3 param = c;\n        vec3 _10328 = fa_linear_to_srgb(param);\n        c = _10328;\n    }\n    float _10333 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _10338;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _10348;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _10348 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _10348 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10348, 0.0);\n        _10338 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10338 = 0.5;\n    }\n    c = floor((c * _10333) + vec3(_10338)) / vec3(_10333);\n    if (_10323)\n    {\n        vec3 param_2 = c;\n        vec3 _10378 = fa_srgb_to_linear(param_2);\n        c = _10378;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13576 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13576 = -_13576;\n    }\n    vec2 param = fa_uv;\n    vec2 _12676 = fa_retro_uv(param);\n    bool _12683 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12691;\n    if (_12683)\n    {\n        _12691 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12691 = _12683;\n    }\n    vec4 _12692;\n    if (_12691)\n    {\n        _12692 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12692 = fa_mesh_fs_params[0];\n    }\n    vec3 _12704 = normalize(_12692.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13576, fa_world_tangent, _12676, fa_vertex_color, _12704, gl_FrontFacing);\n    Surface _12712 = fa_standard_surface(param_2);\n    vec3 _13607 = _12712.albedo;\n    float _13608 = _12712.alpha;\n    vec3 _13609 = _12712.normal;\n    float _13610 = _12712.metallic;\n    float _13611 = _12712.roughness;\n    float _13612 = _12712.occlusion;\n    vec3 _13613 = _12712.emission;\n    float _13614 = _12712.clearcoat;\n    float _13615 = _12712.clearcoat_roughness;\n    vec3 _13616 = _12712.sheen_color;\n    float _13617 = _12712.sheen_roughness;\n    float _13618 = _12712.anisotropy;\n    float _13619 = _12712.anisotropy_rotation;\n    float _13620 = _12712.specular;\n    float _13621 = _12712.ior;\n    vec3 _13622 = _12712.specular_color;\n    float _13623 = _12712.transmission;\n    float _13624 = _12712.thickness;\n    vec3 _13625 = _12712.attenuation_color;\n    float _13626 = _12712.attenuation_distance;\n    float _13627 = _12712.hair;\n    float _13628 = _12712.hair_shift;\n    float _13629 = _12712.hair_secondary_shift;\n    vec3 _13630 = _12712.hair_secondary_color;\n    float _13631 = _12712.hair_wrap;\n    vec2 _13632 = _12712.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13576, fa_world_tangent, _12676, fa_vertex_color, _12704, gl_FrontFacing);\n    Surface param_4 = _12712;\n    surface(param_3, param_4);\n    _13607 = param_4.albedo;\n    _13608 = param_4.alpha;\n    _13609 = param_4.normal;\n    _13610 = param_4.metallic;\n    _13611 = param_4.roughness;\n    _13612 = param_4.occlusion;\n    _13613 = param_4.emission;\n    _13614 = param_4.clearcoat;\n    _13615 = param_4.clearcoat_roughness;\n    _13616 = param_4.sheen_color;\n    _13617 = param_4.sheen_roughness;\n    _13618 = param_4.anisotropy;\n    _13619 = param_4.anisotropy_rotation;\n    _13620 = param_4.specular;\n    _13621 = param_4.ior;\n    _13622 = param_4.specular_color;\n    _13623 = param_4.transmission;\n    _13624 = param_4.thickness;\n    _13625 = param_4.attenuation_color;\n    _13626 = param_4.attenuation_distance;\n    _13627 = param_4.hair;\n    _13628 = param_4.hair_shift;\n    _13629 = param_4.hair_secondary_shift;\n    _13630 = param_4.hair_secondary_color;\n    _13631 = param_4.hair_wrap;\n    _13632 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13576;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13607 = param_7;\n    _13609 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13607, _13608, _13609, _13610, _13611, _13612, _13613, _13614, _13615, _13616, _13617, _13618, _13619, _13620, _13621, _13622, _13623, _13624, _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632);\n        vec3 param_10 = _13576;\n        fa_apply_weather(param_9, param_10);\n        _13607 = param_9.albedo;\n        _13608 = param_9.alpha;\n        _13609 = param_9.normal;\n        _13610 = param_9.metallic;\n        _13611 = param_9.roughness;\n        _13612 = param_9.occlusion;\n        _13613 = param_9.emission;\n        _13614 = param_9.clearcoat;\n        _13615 = param_9.clearcoat_roughness;\n        _13616 = param_9.sheen_color;\n        _13617 = param_9.sheen_roughness;\n        _13618 = param_9.anisotropy;\n        _13619 = param_9.anisotropy_rotation;\n        _13620 = param_9.specular;\n        _13621 = param_9.ior;\n        _13622 = param_9.specular_color;\n        _13623 = param_9.transmission;\n        _13624 = param_9.thickness;\n        _13625 = param_9.attenuation_color;\n        _13626 = param_9.attenuation_distance;\n        _13627 = param_9.hair;\n        _13628 = param_9.hair_shift;\n        _13629 = param_9.hair_secondary_shift;\n        _13630 = param_9.hair_secondary_color;\n        _13631 = param_9.hair_wrap;\n        _13632 = param_9.hair_flow;\n    }\n    float param_11 = _13608;\n    float _12751 = fa_alpha_clip(param_11);\n    _13608 = _12751;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13607;\n    }\n    else\n    {\n        vec3 _12770 = normalize(_13609);\n        float _12777 = clamp(_13610, 0.0, 1.0);\n        float _12781 = clamp(_13611, 0.0500000007450580596923828125, 1.0);\n        float _12785 = _12781 * _12781;\n        float _12789 = _12785 * _12785;\n        float _12794 = max(dot(_12770, _12704), 9.9999997473787516355514526367188e-05);\n        float _12800 = 1.0 - _12777;\n        float _12801 = clamp(_13623, 0.0, 1.0) * _12800;\n        vec3 _12810 = (_13607 * _12800) * (1.0 - _12801);\n        vec3 _12817 = mix(vec3(0.039999999105930328369140625), _13607, vec3(_12777));\n        vec3 f0 = _12817;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _13576, fa_world_tangent, _12676, fa_vertex_color, _12704, gl_FrontFacing);\n        Surface param_13 = Surface(_13607, _13608, _13609, _13610, _13611, _13612, _13613, _13614, _13615, _13616, _13617, _13618, _13619, _13620, _13621, _13622, _13623, _13624, _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632);\n        vec3 param_14 = _12770;\n        vec3 param_15 = _12704;\n        float param_16 = _12777;\n        float param_17 = _12781;\n        vec3 param_18 = _12817;\n        FaLayers _12833 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        vec3 param_19 = _12770;\n        vec3 lit = (fa_indirect_diffuse(param_19) * _12810) * _13612;\n        if (_12833.on)\n        {\n            lit *= _12833.base_scale;\n        }\n        int _12855 = fa_cl_ndir + fa_cl_local;\n        vec3 _12908;\n        float _12979;\n        for (int ln = 0; ln < _12855; ln++)\n        {\n            int param_20 = ln;\n            int _12868 = fa_cl_light(param_20);\n            int param_21 = _12868;\n            if (fa_baked_keep(param_21) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13576;\n            bool _12881 = fa_mesh_fs_params[58].x > 0.0;\n            bool _12888;\n            if (_12881)\n            {\n                int param_22 = _12868;\n                _12888 = fa_light_type(param_22) < 2.5;\n            }\n            else\n            {\n                _12888 = _12881;\n            }\n            if (_12888)\n            {\n                int param_23 = _12868;\n                vec3 param_24 = fa_world_pos;\n                vec3 param_25 = _13576;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            bool _12907;\n            if (_12833.on)\n            {\n                _12907 = _12833.coat > 0.0;\n            }\n            else\n            {\n                _12907 = _12833.on;\n            }\n            if (_12907)\n            {\n                _12908 = _12833.nc;\n            }\n            else\n            {\n                _12908 = _12770;\n            }\n            bool _12928;\n            if (!_12881)\n            {\n                _12928 = _12833.on && _12833.hair_on;\n            }\n            else\n            {\n                _12928 = _12881;\n            }\n            int param_26 = _12868;\n            vec3 param_27 = fa_world_pos;\n            vec3 param_28 = sgn;\n            vec3 param_29 = _12770;\n            vec3 param_30 = _12908;\n            bool param_31 = _12928;\n            LightSample _12943 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31);\n            float _12950 = dot(_12770, _12943.direction);\n            float _12951 = max(_12950, 0.0);\n            float _12957 = _12943.attenuation * _12943.shadow;\n            vec3 _12962 = normalize(_12943.direction + _12704);\n            float _12967 = max(dot(_12770, _12962), 0.0);\n            float _12972 = max(dot(_12704, _12962), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12833.on)\n                {\n                    _12979 = _12833.f90;\n                }\n                else\n                {\n                    _12979 = 1.0;\n                }\n                int param_32 = _12868;\n                vec3 param_33 = fa_world_pos;\n                vec3 param_34 = _12770;\n                vec3 param_35 = _12704;\n                vec3 param_36 = _12810;\n                vec3 param_37 = f0;\n                float param_38 = _12979;\n                float param_39 = _12781;\n                float param_40 = _12794;\n                float param_41 = _12957;\n                vec3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                if (_12833.on)\n                {\n                    FaLayers param_42 = _12833;\n                    vec3 param_43 = area;\n                    int param_44 = _12868;\n                    vec3 param_45 = _12770;\n                    vec3 param_46 = _12704;\n                    vec3 param_47 = _12943.direction;\n                    float param_48 = _12794;\n                    float param_49 = _12957;\n                    area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12833.on)\n                {\n                    FaLayers param_50 = _12833;\n                    vec3 param_51 = _12810;\n                    vec3 param_52 = f0;\n                    vec3 param_53 = _12770;\n                    vec3 param_54 = _12704;\n                    vec3 param_55 = _12943.direction;\n                    vec3 param_56 = _12962;\n                    float param_57 = _12951;\n                    float param_58 = _12794;\n                    float param_59 = _12967;\n                    float param_60 = _12972;\n                    float param_61 = _12785;\n                    float param_62 = _12789;\n                    int param_63 = _12868;\n                    lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63) * fa_light_tint) * _12957));\n                }\n                else\n                {\n                    float _13081 = ((_12967 * _12967) * (_12789 - 1.0)) + 1.0;\n                    int param_64 = _12868;\n                    lit += (((_12810 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12972, 5.0))) * (((_12789 / ((3.1415927410125732421875 * _13081) * _13081)) * (0.5 / max(mix((2.0 * _12951) * _12794, _12951 + _12794, _12785), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12951))) * (fa_light_rgb(param_64) * fa_light_tint)) * (_12951 * _12957));\n                }\n            }\n            if (_12881 && (!fa_light_is_area))\n            {\n                float _13149 = clamp(-_12950, 0.0, 1.0);\n                if (_13149 > 0.0)\n                {\n                    int param_65 = _12868;\n                    lit += (((_12810 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_65) * fa_light_tint)) * (((_12957 * _13149) * pow(clamp(dot(_12704, -_12943.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_66 = _12833;\n        vec3 param_67 = _12770;\n        vec3 param_68 = _12704;\n        vec3 param_69 = f0;\n        float param_70 = _12781;\n        float param_71 = _13612;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n        if (_12801 > 0.0)\n        {\n            float _13210;\n            if (_12833.on)\n            {\n                _13210 = _12833.f90;\n            }\n            else\n            {\n                _13210 = 1.0;\n            }\n            float _13218;\n            if (_12833.on)\n            {\n                _13218 = _12833.base_scale;\n            }\n            else\n            {\n                _13218 = 1.0;\n            }\n            Surface param_72 = Surface(_13607, _13608, _13609, _13610, _13611, _13612, _13613, _13614, _13615, _13616, _13617, _13618, _13619, _13620, _13621, _13622, _13623, _13624, _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632);\n            vec3 param_73 = _12770;\n            vec3 param_74 = _12704;\n            float param_75 = _12781;\n            vec3 param_76 = f0;\n            float param_77 = _13210;\n            float param_78 = _13218;\n            float param_79 = _12801;\n            float param_80 = fa_tr_blend;\n            vec3 _13242 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n            fa_tr_blend = param_80;\n            lit += _13242;\n        }\n        result = lit;\n    }\n    vec3 _13249 = result;\n    vec3 _13250 = _13249 + _13613;\n    result = _13250;\n    vec3 param_81 = _13250;\n    vec3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _13259 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13266;\n    if (!_13259)\n    {\n        _13266 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13266 = _13259;\n    }\n    if (_13266)\n    {\n        bool _13282;\n        if (_12683)\n        {\n            _13282 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _13282 = _12683;\n        }\n        vec4 _13283;\n        if (_13282)\n        {\n            _13283 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _13283 = fa_mesh_fs_params[0];\n        }\n        vec3 _13293 = fa_world_pos - _13283.xyz;\n        float _13299 = dot(_13293, fa_mesh_fs_params[9].xyz);\n        bool _13303 = fa_mesh_fs_params[9].w > 0.5;\n        float _13304;\n        if (_13303)\n        {\n            _13304 = _13299;\n        }\n        else\n        {\n            _13304 = length(_13293);\n        }\n        float _13316 = _13304 - fa_mesh_fs_params[8].x;\n        if (_13316 > 0.0)\n        {\n            float _13325 = fa_mesh_fs_params[7].w * _13316;\n            float tau = _13325 * _13325;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13341;\n                if (_13303)\n                {\n                    _13341 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13299);\n                }\n                else\n                {\n                    bool _13361;\n                    if (_12683)\n                    {\n                        _13361 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _13361 = _12683;\n                    }\n                    vec4 _13362;\n                    if (_13361)\n                    {\n                        _13362 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _13362 = fa_mesh_fs_params[0];\n                    }\n                    _13341 = _13362.y;\n                }\n                float _13381 = mix(_13341, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13304, 0.0, 1.0));\n                float _13385 = fa_world_pos.y - _13381;\n                float _13390 = _13381 - fa_mesh_fs_params[8].z;\n                float _13395 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13398 = _13390 <= 0.0;\n                bool _13399 = !_13398;\n                bool _13405;\n                if (_13399)\n                {\n                    _13405 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13405 = _13398;\n                }\n                float _13406;\n                if (_13405)\n                {\n                    _13406 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13406 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13390, 80.0));\n                }\n                bool _13433;\n                if (_13399)\n                {\n                    _13433 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13433 = _13398;\n                }\n                float _13434;\n                if (_13433)\n                {\n                    _13434 = fa_mesh_fs_params[8].y * _13390;\n                }\n                else\n                {\n                    _13434 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13390, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13459 = _13395 <= 0.0;\n                bool _13466;\n                if (!_13459)\n                {\n                    _13466 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13466 = _13459;\n                }\n                float _13467;\n                if (_13466)\n                {\n                    _13467 = fa_mesh_fs_params[8].y * _13395;\n                }\n                else\n                {\n                    _13467 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13395, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13494;\n                if (abs(_13385) < 0.001000000047497451305389404296875)\n                {\n                    _13494 = _13406;\n                }\n                else\n                {\n                    _13494 = (_13467 - _13434) / _13385;\n                }\n                tau += (_13316 * max(_13494, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13304 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13547 = 1.0 - fa_tr_blend;\n        result /= vec3(_13547);\n        _13608 *= _13547;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_83 = result;\n        vec3 _13564 = fa_retro_depth(param_83);\n        result = _13564;\n    }\n    fa_frag_color = vec4(result, _13608);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _574.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_335",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_723, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_346",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1005 = _833.world_pos;\n    fa_world_pos = _1005;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1005, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_372",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
                "offset": 0,
                "glsl_name": "fa_shadows"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_shadow_tex_fa_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _735;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _735 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _735 = uv;\n    }\n    return _735;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _270;\n    if (info.x < 0.0)\n    {\n        _270 = (-1.0) - info.x;\n    }\n    else\n    {\n        _270 = info.x;\n    }\n    int _282 = int(_270);\n    int param = _282 + (level >> 1);\n    vec4 _289 = fa_vt_texel(param);\n    vec2 _294;\n    if ((level & 1) == 0)\n    {\n        _294 = _289.xy;\n    }\n    else\n    {\n        _294 = _289.zw;\n    }\n    vec2 _313 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _316 = fract(uv);\n    vec2 _331 = min(floor((_316 * _313) * vec2(0.0078125)), ceil(_313 * vec2(0.0078125)) - vec2(1.0));\n    int _347 = (int(_294.x) + (int(_331.y) * int(_294.y))) + int(_331.x);\n    int param_1 = (_282 + 8) + (_347 >> 2);\n    vec4 _356 = fa_vt_texel(param_1);\n    int _360 = _347 & 3;\n    float _364;\n    if (_360 == 0)\n    {\n        _364 = _356.x;\n    }\n    else\n    {\n        float _372;\n        if (_360 == 1)\n        {\n            _372 = _356.y;\n        }\n        else\n        {\n            float _380;\n            if (_360 == 2)\n            {\n                _380 = _356.z;\n            }\n            else\n            {\n                _380 = _356.w;\n            }\n            _372 = _380;\n        }\n        _364 = _372;\n    }\n    float _394 = max(_364 - 1.0, 0.0);\n    float _399 = floor(_394 * 0.000244140625);\n    float _404 = _394 - (_399 * 4096.0);\n    float _409 = floor(_404 * 0.015625);\n    vec2 _425 = max(floor(info.yz * exp2(-_399)), vec2(1.0));\n    return vec4((((vec2(_404 - (_409 * 64.0), _409) * 136.0) + vec2(4.0)) + clamp((_316 * _425) - (min(floor(_331 * exp2(float(level) - _399)), ceil(_425 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _425 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _482 = dx * info.yz;\n    vec2 _487 = dy * info.yz;\n    float _491 = dot(_482, _482);\n    float _495 = dot(_487, _487);\n    float _517 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _528 = clamp((0.5 * log2(max(max(min(_491, _495), max(_491, _495) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _517);\n    float _531 = floor(_528);\n    weight = _528 - _531;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_531);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_531 + 1.0, _517));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _558 = dx * tap.zw;\n    vec2 _563 = dy * tap.zw;\n    float _571 = max(length(_558), length(_563)) * side;\n    float _575;\n    if (_571 > 4.0)\n    {\n        _575 = 4.0 / _571;\n    }\n    else\n    {\n        _575 = 1.0;\n    }\n    return vec4(_558 * _575, _563 * _575);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _617 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _623 = min(_617, vec2(128.0) - _617);\n    vec3 _638 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _649 = bvec3(min(_623.x, _623.y) < 2.0);\n    return vec4(vec3(_649.x ? vec3(0.0).x : _638.x, _649.y ? vec3(0.0).y : _638.y, _649.z ? vec3(0.0).z : _638.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _719 = fa_linear_to_srgb(param);\n        c = _719;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _727 = fa_srgb_to_linear(param_1);\n            c = _727;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _111;\n    if (i.front_facing)\n    {\n        _111 = i.world_normal;\n    }\n    else\n    {\n        _111 = -i.world_normal;\n    }\n    vec3 _135 = normalize(i.world_tangent.xyz - (_111 * dot(_111, i.world_tangent.xyz)));\n    vec3 _163 = normalize(((_135 * m.x) + ((cross(_111, _135) * i.world_tangent.w) * m.y)) + (_111 * m.z));\n    vec3 _166;\n    if (i.front_facing)\n    {\n        _166 = _163;\n    }\n    else\n    {\n        _166 = -_163;\n    }\n    return _166;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _759 = dFdx(i.uv);\n    vec2 _763 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _759;\n        vec2 param_3 = _763;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _759;\n        vec2 param_9 = _763;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _805 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _759;\n        vec2 param_13 = _763;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _816 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _805.xy, _805.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _816.xy, _816.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _875 = fa_tex_fix(param_21, param_22);\n    vec4 _1982 = base_t;\n    _1982.x = _875.x;\n    _1982.y = _875.y;\n    _1982.z = _875.z;\n    base_t = _1982;\n    vec4 _890 = (_1982 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1914 = i.world_normal;\n    vec2 _1937 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _912 = dFdx(i.uv);\n        vec2 _916 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _912;\n            vec2 param_26 = _916;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _912;\n            vec2 param_32 = _916;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _955 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _912;\n            vec2 param_36 = _916;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _966 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _955.xy, _955.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _966.xy, _966.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1025 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1025 * 2.0) - vec3(1.0);\n        bool _1032 = fa_mesh_fs_params[57].w > 0.5;\n        bool _1039;\n        if (_1032)\n        {\n            _1039 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _1039 = _1032;\n        }\n        if (_1039)\n        {\n            _1937 = m.xy;\n        }\n        else\n        {\n            vec3 _1048 = m;\n            vec2 _1050 = _1048.xy * fa_mesh_fs_params[6].x;\n            vec3 _1991 = _1048;\n            _1991.x = _1050.x;\n            _1991.y = _1050.y;\n            m = _1991;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1991;\n            _1914 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1064 = dFdx(i.uv);\n    vec2 _1068 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1064;\n        vec2 param_51 = _1068;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1064;\n        vec2 param_57 = _1068;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1107 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1064;\n        vec2 param_61 = _1068;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1118 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1107.xy, _1107.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1118.xy, _1118.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1176 = fa_tex_fix(param_69, param_70);\n    vec4 _1995 = mrt;\n    _1995.x = _1176.x;\n    _1995.y = _1176.y;\n    _1995.z = _1176.z;\n    mrt = _1995;\n    vec2 _1202 = dFdx(i.uv);\n    vec2 _1206 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1202;\n        vec2 param_74 = _1206;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1202;\n        vec2 param_80 = _1206;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1245 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1202;\n        vec2 param_84 = _1206;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1256 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1245.xy, _1245.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1256.xy, _1256.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1316 = fa_tex_fix(param_92, param_93);\n    vec2 _1328 = dFdx(i.uv);\n    vec2 _1332 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1328;\n        vec2 param_97 = _1332;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1328;\n        vec2 param_103 = _1332;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1371 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1328;\n        vec2 param_107 = _1332;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1382 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1371.xy, _1371.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1382.xy, _1382.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1446 = fa_tex_fix(param_115, param_116);\n    float _1919 = fa_mesh_fs_params[20].x;\n    float _1920 = fa_mesh_fs_params[20].y;\n    float _1923 = fa_mesh_fs_params[20].z;\n    float _1922 = fa_mesh_fs_params[21].w;\n    float _1925 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1919 *= _1316.y;\n            _1920 *= _1316.z;\n            _1922 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1923 *= mrt.x;\n            _1925 *= mrt.w;\n        }\n    }\n    return Surface(_890.xyz, _890.w, _1914, clamp(fa_mesh_fs_params[5].x * _1176.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1176.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1316.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1446), _1919, _1920, fa_mesh_fs_params[21].xyz, _1922, _1923, fa_mesh_fs_params[20].w, _1925, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1937);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _197;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _197 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _197 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_197, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _225 = fa_dither_noise();\n        bool _228;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _228 = _225 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _228 = _225 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_228)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1785 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1785 = -_1785;\n    }\n    vec2 param = fa_uv;\n    vec2 _1614 = fa_retro_uv(param);\n    bool _1621 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1629;\n    if (_1621)\n    {\n        _1629 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    vec4 _1630;\n    if (_1629)\n    {\n        _1630 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1630 = fa_mesh_fs_params[0];\n    }\n    vec3 _1643 = normalize(_1630.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1785, fa_world_tangent, _1614, fa_vertex_color, _1643, gl_FrontFacing);\n    Surface _1648 = fa_standard_surface(param_1);\n    vec3 _1809 = _1648.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1785, fa_world_tangent, _1614, fa_vertex_color, _1643, gl_FrontFacing);\n    Surface param_3 = _1648;\n    surface(param_2, param_3);\n    _1809 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1658 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _1664 = normalize(_1809);\n    vec3 _1679 = normalize(vec3(dot(fa_pre_r0, _1664), dot(fa_pre_r1, _1664), dot(fa_pre_r2, _1664)));\n    float _1691 = _1679.z;\n    vec2 e = _1679.xy / vec2((abs(_1679.x) + abs(_1679.y)) + abs(_1691));\n    if (_1691 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1734 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1741;\n    if (_1734)\n    {\n        _1741 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1741 = _1734;\n    }\n    if (_1741)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_75",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_343",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1091 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1091, 1.0);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1091 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_112",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_361",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_797",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1153 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1153 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_375",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_855",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1590 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1590, 1.0);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1590 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r2"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_136",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_406",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1275",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 9,
                "offset": 0,
                "glsl_name": "fa_vel_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _307 = _264.world_pos;\n    fa_world_pos = _307;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_307, 1.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _188;\n    if (info.x < 0.0)\n    {\n        _188 = (-1.0) - info.x;\n    }\n    else\n    {\n        _188 = info.x;\n    }\n    int _200 = int(_188);\n    int param = _200 + (level >> 1);\n    vec4 _207 = fa_vt_texel(param);\n    vec2 _212;\n    if ((level & 1) == 0)\n    {\n        _212 = _207.xy;\n    }\n    else\n    {\n        _212 = _207.zw;\n    }\n    vec2 _231 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _234 = fract(uv);\n    vec2 _249 = min(floor((_234 * _231) * vec2(0.0078125)), ceil(_231 * vec2(0.0078125)) - vec2(1.0));\n    int _265 = (int(_212.x) + (int(_249.y) * int(_212.y))) + int(_249.x);\n    int param_1 = (_200 + 8) + (_265 >> 2);\n    vec4 _274 = fa_vt_texel(param_1);\n    int _278 = _265 & 3;\n    float _282;\n    if (_278 == 0)\n    {\n        _282 = _274.x;\n    }\n    else\n    {\n        float _290;\n        if (_278 == 1)\n        {\n            _290 = _274.y;\n        }\n        else\n        {\n            float _298;\n            if (_278 == 2)\n            {\n                _298 = _274.z;\n            }\n            else\n            {\n                _298 = _274.w;\n            }\n            _290 = _298;\n        }\n        _282 = _290;\n    }\n    float _312 = max(_282 - 1.0, 0.0);\n    float _317 = floor(_312 * 0.000244140625);\n    float _322 = _312 - (_317 * 4096.0);\n    float _327 = floor(_322 * 0.015625);\n    vec2 _343 = max(floor(info.yz * exp2(-_317)), vec2(1.0));\n    return vec4((((vec2(_322 - (_327 * 64.0), _327) * 136.0) + vec2(4.0)) + clamp((_234 * _343) - (min(floor(_249 * exp2(float(level) - _317)), ceil(_343 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _343 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _400 = dx * info.yz;\n    vec2 _405 = dy * info.yz;\n    float _409 = dot(_400, _400);\n    float _413 = dot(_405, _405);\n    float _435 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _446 = clamp((0.5 * log2(max(max(min(_409, _413), max(_409, _413) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _435);\n    float _449 = floor(_446);\n    weight = _446 - _449;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_449);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_449 + 1.0, _435));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _476 = dx * tap.zw;\n    vec2 _481 = dy * tap.zw;\n    float _489 = max(length(_476), length(_481)) * side;\n    float _493;\n    if (_489 > 4.0)\n    {\n        _493 = 4.0 / _489;\n    }\n    else\n    {\n        _493 = 1.0;\n    }\n    return vec4(_476 * _493, _481 * _493);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _535 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _541 = min(_535, vec2(128.0) - _535);\n    vec3 _556 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _567 = bvec3(min(_541.x, _541.y) < 2.0);\n    return vec4(vec3(_567.x ? vec3(0.0).x : _556.x, _567.y ? vec3(0.0).y : _556.y, _567.z ? vec3(0.0).z : _556.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _624 = fa_linear_to_srgb(param);\n        c = _624;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _632 = fa_srgb_to_linear(param_1);\n            c = _632;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _96;\n    if (i.front_facing)\n    {\n        _96 = i.world_normal;\n    }\n    else\n    {\n        _96 = -i.world_normal;\n    }\n    vec3 _120 = normalize(i.world_tangent.xyz - (_96 * dot(_96, i.world_tangent.xyz)));\n    vec3 _148 = normalize(((_120 * m.x) + ((cross(_96, _120) * i.world_tangent.w) * m.y)) + (_96 * m.z));\n    vec3 _151;\n    if (i.front_facing)\n    {\n        _151 = _148;\n    }\n    else\n    {\n        _151 = -_148;\n    }\n    return _151;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _648 = dFdx(i.uv);\n    vec2 _652 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _648;\n        vec2 param_3 = _652;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _648;\n        vec2 param_9 = _652;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _702 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _648;\n        vec2 param_13 = _652;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _713 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _702.xy, _702.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _713.xy, _713.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _772 = fa_tex_fix(param_21, param_22);\n    vec4 _1758 = base_t;\n    _1758.x = _772.x;\n    _1758.y = _772.y;\n    _1758.z = _772.z;\n    base_t = _1758;\n    vec4 _787 = (_1758 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1696 = i.world_normal;\n    vec2 _1719 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _809 = dFdx(i.uv);\n        vec2 _813 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _809;\n            vec2 param_26 = _813;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _809;\n            vec2 param_32 = _813;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _852 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _809;\n            vec2 param_36 = _813;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _863 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _852.xy, _852.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _863.xy, _863.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _922 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_922 * 2.0) - vec3(1.0);\n        bool _929 = fa_mesh_fs_params[57].w > 0.5;\n        bool _936;\n        if (_929)\n        {\n            _936 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _936 = _929;\n        }\n        if (_936)\n        {\n            _1719 = m.xy;\n        }\n        else\n        {\n            vec3 _945 = m;\n            vec2 _947 = _945.xy * fa_mesh_fs_params[6].x;\n            vec3 _1767 = _945;\n            _1767.x = _947.x;\n            _1767.y = _947.y;\n            m = _1767;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1767;\n            _1696 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _961 = dFdx(i.uv);\n    vec2 _965 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _961;\n        vec2 param_51 = _965;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _961;\n        vec2 param_57 = _965;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1004 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _961;\n        vec2 param_61 = _965;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1015 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1004.xy, _1004.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1015.xy, _1015.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1073 = fa_tex_fix(param_69, param_70);\n    vec4 _1771 = mrt;\n    _1771.x = _1073.x;\n    _1771.y = _1073.y;\n    _1771.z = _1073.z;\n    mrt = _1771;\n    vec2 _1099 = dFdx(i.uv);\n    vec2 _1103 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1099;\n        vec2 param_74 = _1103;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1099;\n        vec2 param_80 = _1103;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1142 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1099;\n        vec2 param_84 = _1103;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1153 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1142.xy, _1142.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1153.xy, _1153.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1213 = fa_tex_fix(param_92, param_93);\n    vec2 _1225 = dFdx(i.uv);\n    vec2 _1229 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1225;\n        vec2 param_97 = _1229;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1225;\n        vec2 param_103 = _1229;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1268 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1225;\n        vec2 param_107 = _1229;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1279 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1268.xy, _1268.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1279.xy, _1279.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1343 = fa_tex_fix(param_115, param_116);\n    float _1701 = fa_mesh_fs_params[20].x;\n    float _1702 = fa_mesh_fs_params[20].y;\n    float _1705 = fa_mesh_fs_params[20].z;\n    float _1704 = fa_mesh_fs_params[21].w;\n    float _1707 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1701 *= _1213.y;\n            _1702 *= _1213.z;\n            _1704 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1705 *= mrt.x;\n            _1707 *= mrt.w;\n        }\n    }\n    return Surface(_787.xyz, _787.w, _1696, clamp(fa_mesh_fs_params[5].x * _1073.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1073.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1213.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1343), _1701, _1702, fa_mesh_fs_params[21].xyz, _1704, _1705, fa_mesh_fs_params[20].w, _1707, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1719);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _1567 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1567 = -_1567;\n    }\n    bool _1508 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1518;\n    if (_1508)\n    {\n        _1518 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1518 = _1508;\n    }\n    vec4 _1519;\n    if (_1518)\n    {\n        _1519 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1519 = fa_mesh_fs_params[0];\n    }\n    vec3 _1532 = normalize(_1519.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _1567, fa_world_tangent, fa_uv, fa_vertex_color, _1532, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1567, fa_world_tangent, fa_uv, fa_vertex_color, _1532, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(fa_skin[0].y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    vec4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexID >= _290)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        vec4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexID) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _424 = tangent;\n    vec3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            vec4 _456 = tangent;\n            vec4 _458 = tangent;\n            vec4 _463 = tangent;\n            vec3 _465 = _463.xyz * inversesqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _623 = _580.world_pos;\n    fa_world_pos = _623;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_623, 1.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_192",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _282 = int(fa_skin[1].x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = uintBitsToFloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            vec4 _415 = vec4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _543;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _609 = _566.world_pos;\n    fa_world_pos = _609;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_609, 1.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_181",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_268",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _308 = int(fa_skin[1].x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = uintBitsToFloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            vec4 _441 = vec4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(fa_skin[0].y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    vec4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexID >= _549)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        vec4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexID) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _683 = tangent;\n    vec3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            vec4 _715 = tangent;\n            vec4 _717 = tangent;\n            vec4 _722 = tangent;\n            vec3 _724 = _722.xyz * inversesqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _810 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _810;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _892 = _849.world_pos;\n    fa_world_pos = _892;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_892, 1.0);\n}\n\n",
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
            "glsl_name": "fa_position"
          },
          {
            "slot": 1,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m1"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m2"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_inst_m3"
          },
          {
            "slot": 5,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "glsl_name": "fa_normal"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_texcoord0"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_tangent"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_color"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_207",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_294",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_pal_tex_fa_pal_smp",
            "view_name": "fa_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_pal_tex_fa_pal_smp"
          },
          {
            "slot": 1,
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11,
            "glsl_name": "fa_morph_tex_fa_pal_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
