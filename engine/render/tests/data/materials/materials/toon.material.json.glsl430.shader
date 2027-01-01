{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7270;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7270 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7270 = uv;\n    }\n    return _7270;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2077 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2084;\n    if (!_2077)\n    {\n        _2084 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2084 = _2077;\n    }\n    bool _2092;\n    if (!_2084)\n    {\n        _2092 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2092 = _2084;\n    }\n    bool _2099;\n    if (!_2092)\n    {\n        _2099 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2099 = _2092;\n    }\n    bool _2106;\n    if (!_2099)\n    {\n        _2106 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2106 = _2099;\n    }\n    if (_2106)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2115 = vec4(world_pos, 1.0);\n    float _2121 = dot(fa_mesh_fs_params[16], _2115);\n    if (!(_2121 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2143 = vec2(dot(fa_mesh_fs_params[14], _2115), dot(fa_mesh_fs_params[15], _2115)) / vec2(_2121);\n    int _2147 = int(fa_mesh_fs_params[18].x);\n    int _2151 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2151) + clamp(int(floor(((_2143.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2151 - 1)) * _2147)) + clamp(int(floor(((_2143.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2147 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2227 = fa_cluster_texel(param);\n    return ivec2(int(_2227.x), int(_2227.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6561 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6564 = fwidth(_6561);\n    bool _6567 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6574;\n    if (!_6567)\n    {\n        _6574 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6574 = _6567;\n    }\n    if (_6574)\n    {\n        fa_rt_slope = min(1.5 * _6564, 0.100000001490116119384765625 * _6561);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6589 = fa_cluster_lookup(param);\n    fa_cl_slot = _6589.x;\n    fa_cl_local = _6589.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6848;\n    if (info.x < 0.0)\n    {\n        _6848 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6848 = info.x;\n    }\n    int _6859 = int(_6848);\n    int param = _6859 + (level >> 1);\n    vec4 _6866 = fa_vt_texel(param);\n    vec2 _6871;\n    if ((level & 1) == 0)\n    {\n        _6871 = _6866.xy;\n    }\n    else\n    {\n        _6871 = _6866.zw;\n    }\n    vec2 _6889 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6892 = fract(uv);\n    vec2 _6906 = min(floor((_6892 * _6889) * vec2(0.0078125)), ceil(_6889 * vec2(0.0078125)) - vec2(1.0));\n    int _6922 = (int(_6871.x) + (int(_6906.y) * int(_6871.y))) + int(_6906.x);\n    int param_1 = (_6859 + 8) + (_6922 >> 2);\n    vec4 _6930 = fa_vt_texel(param_1);\n    int _6933 = _6922 & 3;\n    float _6937;\n    if (_6933 == 0)\n    {\n        _6937 = _6930.x;\n    }\n    else\n    {\n        float _6945;\n        if (_6933 == 1)\n        {\n            _6945 = _6930.y;\n        }\n        else\n        {\n            float _6953;\n            if (_6933 == 2)\n            {\n                _6953 = _6930.z;\n            }\n            else\n            {\n                _6953 = _6930.w;\n            }\n            _6945 = _6953;\n        }\n        _6937 = _6945;\n    }\n    float _6967 = max(_6937 - 1.0, 0.0);\n    float _6971 = floor(_6967 * 0.000244140625);\n    float _6976 = _6967 - (_6971 * 4096.0);\n    float _6980 = floor(_6976 * 0.015625);\n    vec2 _6996 = max(floor(info.yz * exp2(-_6971)), vec2(1.0));\n    return vec4((((vec2(_6976 - (_6980 * 64.0), _6980) * 136.0) + vec2(4.0)) + clamp((_6892 * _6996) - (min(floor(_6906 * exp2(float(level) - _6971)), ceil(_6996 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6996 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7049 = dx * info.yz;\n    vec2 _7054 = dy * info.yz;\n    float _7058 = dot(_7049, _7049);\n    float _7062 = dot(_7054, _7054);\n    float _7083 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7092 = clamp((0.5 * log2(max(max(min(_7058, _7062), max(_7058, _7062) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7083);\n    float _7095 = floor(_7092);\n    weight = _7092 - _7095;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7095);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7095 + 1.0, _7083));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7122 = dx * tap.zw;\n    vec2 _7127 = dy * tap.zw;\n    float _7135 = max(length(_7122), length(_7127)) * side;\n    float _7139;\n    if (_7135 > 4.0)\n    {\n        _7139 = 4.0 / _7135;\n    }\n    else\n    {\n        _7139 = 1.0;\n    }\n    return vec4(_7122 * _7139, _7127 * _7139);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _7181 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _7187 = min(_7181, vec2(128.0) - _7181);\n    vec3 _7201 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _7209 = bvec3(min(_7187.x, _7187.y) < 2.0);\n    return vec4(vec3(_7209.x ? vec3(0.0).x : _7201.x, _7209.y ? vec3(0.0).y : _7201.y, _7209.z ? vec3(0.0).z : _7201.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7254 = fa_linear_to_srgb(param);\n        c = _7254;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7262 = fa_srgb_to_linear(param_1);\n            c = _7262;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _836;\n    if (i.front_facing)\n    {\n        _836 = i.world_normal;\n    }\n    else\n    {\n        _836 = -i.world_normal;\n    }\n    vec3 _859 = normalize(i.world_tangent.xyz - (_836 * dot(_836, i.world_tangent.xyz)));\n    vec3 _882 = normalize(((_859 * m.x) + ((cross(_836, _859) * i.world_tangent.w) * m.y)) + (_836 * m.z));\n    vec3 _885;\n    if (i.front_facing)\n    {\n        _885 = _882;\n    }\n    else\n    {\n        _885 = -_882;\n    }\n    return _885;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _7399 = dFdx(i.uv);\n    vec2 _7403 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _7399;\n        vec2 param_3 = _7403;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _7399;\n        vec2 param_9 = _7403;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7443 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _7399;\n        vec2 param_13 = _7403;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7454 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7443.xy, _7443.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7454.xy, _7454.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7513 = fa_tex_fix(param_21, param_22);\n    vec4 _12889 = base_t;\n    _12889.x = _7513.x;\n    _12889.y = _7513.y;\n    _12889.z = _7513.z;\n    base_t = _12889;\n    vec4 _7527 = (_12889 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12596 = i.world_normal;\n    vec2 _12619 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7547 = dFdx(i.uv);\n        vec2 _7551 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7547;\n            vec2 param_26 = _7551;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7547;\n            vec2 param_32 = _7551;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7590 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7547;\n            vec2 param_36 = _7551;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7601 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7590.xy, _7590.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7601.xy, _7601.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7660 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7660 * 2.0) - vec3(1.0);\n        bool _7667 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7674;\n        if (_7667)\n        {\n            _7674 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7674 = _7667;\n        }\n        if (_7674)\n        {\n            _12619 = m.xy;\n        }\n        else\n        {\n            vec3 _7683 = m;\n            vec2 _7685 = _7683.xy * fa_mesh_fs_params[6].x;\n            vec3 _12898 = _7683;\n            _12898.x = _7685.x;\n            _12898.y = _7685.y;\n            m = _12898;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12898;\n            _12596 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7699 = dFdx(i.uv);\n    vec2 _7703 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7699;\n        vec2 param_51 = _7703;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7699;\n        vec2 param_57 = _7703;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7742 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7699;\n        vec2 param_61 = _7703;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7753 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7742.xy, _7742.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7753.xy, _7753.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7811 = fa_tex_fix(param_69, param_70);\n    vec4 _12902 = mrt;\n    _12902.x = _7811.x;\n    _12902.y = _7811.y;\n    _12902.z = _7811.z;\n    mrt = _12902;\n    vec2 _7835 = dFdx(i.uv);\n    vec2 _7839 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7835;\n        vec2 param_74 = _7839;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7835;\n        vec2 param_80 = _7839;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7878 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7835;\n        vec2 param_84 = _7839;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7889 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7878.xy, _7878.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7889.xy, _7889.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7948 = fa_tex_fix(param_92, param_93);\n    vec2 _7960 = dFdx(i.uv);\n    vec2 _7964 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7960;\n        vec2 param_97 = _7964;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7960;\n        vec2 param_103 = _7964;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8003 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7960;\n        vec2 param_107 = _7964;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8014 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8003.xy, _8003.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8014.xy, _8014.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8084 = fa_tex_fix(param_115, param_116);\n    float _12601 = fa_mesh_fs_params[20].x;\n    float _12602 = fa_mesh_fs_params[20].y;\n    float _12605 = fa_mesh_fs_params[20].z;\n    float _12604 = fa_mesh_fs_params[21].w;\n    float _12607 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12601 *= _7948.y;\n            _12602 *= _7948.z;\n            _12604 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12605 *= mrt.x;\n            _12607 *= mrt.w;\n        }\n    }\n    return Surface(_7527.xyz, _7527.w, _12596, clamp(fa_mesh_fs_params[5].x * _7811.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7811.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7948.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8084), _12601, _12602, fa_mesh_fs_params[21].xyz, _12604, _12605, fa_mesh_fs_params[20].w, _12607, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12619);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10955 = fa_light_texel(param);\n    vec2 _10960;\n    if ((level & 1) == 0)\n    {\n        _10960 = _10955.xy;\n    }\n    else\n    {\n        _10960 = _10955.zw;\n    }\n    vec2 _10978 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10992 = min(floor((uv * _10978) * vec2(0.0078125)), ceil(_10978 * vec2(0.0078125)) - vec2(1.0));\n    int _11008 = (int(_10960.x) + (int(_10992.y) * int(_10960.y))) + int(_10992.x);\n    int param_1 = (base_levels + 8) + (_11008 >> 2);\n    vec4 _11016 = fa_light_texel(param_1);\n    int _11019 = _11008 & 3;\n    float _11023;\n    if (_11019 == 0)\n    {\n        _11023 = _11016.x;\n    }\n    else\n    {\n        float _11031;\n        if (_11019 == 1)\n        {\n            _11031 = _11016.y;\n        }\n        else\n        {\n            float _11039;\n            if (_11019 == 2)\n            {\n                _11039 = _11016.z;\n            }\n            else\n            {\n                _11039 = _11016.w;\n            }\n            _11031 = _11039;\n        }\n        _11023 = _11031;\n    }\n    float _11053 = max(_11023 - 1.0, 0.0);\n    float _11057 = floor(_11053 * 0.000244140625);\n    float _11062 = _11053 - (_11057 * 4096.0);\n    float _11066 = floor(_11062 * 0.015625);\n    vec2 _11082 = max(floor(g0.yz * exp2(-_11057)), vec2(1.0));\n    return vec4(((vec2(_11062 - (_11066 * 64.0), _11066) * 136.0) + vec2(4.0)) + clamp((uv * _11082) - (min(floor(_10992 * exp2(float(level) - _11057)), ceil(_11082 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _11082);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _11129 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _11129 - 1;\n    vec4 _11134 = fa_light_texel(param);\n    int param_1 = _11129;\n    vec4 _11139 = fa_light_texel(param_1);\n    int param_2 = _11129 + 1;\n    vec4 _11144 = fa_light_texel(param_2);\n    int param_3 = _11129 + 2;\n    vec4 _11149 = fa_light_texel(param_3);\n    int param_4 = _11129 + 3;\n    vec4 _11154 = fa_light_texel(param_4);\n    int param_5 = _11129 + 4;\n    vec4 _11159 = fa_light_texel(param_5);\n    vec4 _11165 = vec4(world, 1.0);\n    float _11172 = dot(_11139, _11165);\n    vec3 _11179 = dFdx(world);\n    vec3 _11182 = dFdy(world);\n    vec2 _11187 = _11154.xy;\n    vec2 _11190 = (vec3(dot(_11134, _11165), _11172, dot(_11144, _11165)).xz * _11187) + vec2(0.5);\n    bool _11194 = any(lessThan(_11190, vec2(0.0)));\n    bool _11201;\n    if (!_11194)\n    {\n        _11201 = any(greaterThan(_11190, vec2(1.0)));\n    }\n    else\n    {\n        _11201 = _11194;\n    }\n    if (_11201)\n    {\n        return;\n    }\n    vec3 _11207 = _11134.xyz;\n    vec3 _11211 = _11144.xyz;\n    vec2 _11219 = _11149.yz;\n    vec2 _11220 = (vec2(dot(_11207, _11179), dot(_11211, _11179)) * _11187) * _11219;\n    vec2 _11236 = (vec2(dot(_11207, _11182), dot(_11211, _11182)) * _11187) * _11219;\n    float _11240 = dot(_11220, _11220);\n    float _11244 = dot(_11236, _11236);\n    vec4 param_6 = _11149;\n    int param_7 = int(_11149.x + 0.5);\n    vec2 param_8 = _11190;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_11240, _11244), max(_11240, _11244) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11154.z - 1.0));\n    vec4 _11277 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _11282 = _11277.xy - vec2(0.5);\n    vec2 _11285 = floor(_11282);\n    ivec2 _11286 = ivec2(_11285);\n    vec2 _11297 = _11282 - _11285;\n    vec4 _11304 = texelFetch(fa_emissive_tex_fa_smp, _11286, 0);\n    vec4 _11312 = texelFetch(fa_emissive_tex_fa_smp, _11286 + ivec2(1, 0), 0);\n    vec4 _11320 = texelFetch(fa_emissive_tex_fa_smp, _11286 + ivec2(0, 1), 0);\n    vec4 _11328 = texelFetch(fa_emissive_tex_fa_smp, _11286 + ivec2(1), 0);\n    ivec2 _11335 = _11286 + ivec2(int(_11149.w + 0.5), 0);\n    vec4 _11337 = texelFetch(fa_emissive_tex_fa_smp, _11335, 0);\n    vec4 _11347 = texelFetch(fa_emissive_tex_fa_smp, _11335 + ivec2(1, 0), 0);\n    vec4 _11357 = texelFetch(fa_emissive_tex_fa_smp, _11335 + ivec2(0, 1), 0);\n    vec4 _11367 = texelFetch(fa_emissive_tex_fa_smp, _11335 + ivec2(1), 0);\n    float _11378 = ((_11304.w * 65280.0) + (_11337.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11387 = ((_11312.w * 65280.0) + (_11347.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11396 = ((_11320.w * 65280.0) + (_11357.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11405 = ((_11328.w * 65280.0) + (_11367.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11412 = _11297.x;\n    float _11420 = _11297.y;\n    float _11423 = _11159.y;\n    float _11438 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_11172 - (_11159.x + (mix(mix(_11378, _11387, _11412), mix(_11396, _11405, _11412), _11420) * _11423))) * _11159.z);\n    if (_11438 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11449 = vec4(_11412);\n    vec4 _11459 = vec4(_11420);\n    vec4 _11460 = mix(mix(_11304, _11312, _11449), mix(_11320, _11328, _11449), _11459);\n    vec4 _11477 = mix(mix(_11337, _11347, _11449), mix(_11357, _11367, _11449), _11459);\n    vec2 _11487 = vec2(1.0) / max(_11187 * _11277.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11525 = (_11477.xy * 2.0) - vec2(1.0);\n    vec3 _11545 = (normalize(vec3(-((mix(_11387 - _11378, _11405 - _11396, _11420) * _11423) / _11487.x), 1.0, -((mix(_11396 - _11378, _11405 - _11387, _11412) * _11423) / _11487.y))) * sqrt(max(1.0 - dot(_11525, _11525), 0.0))) + vec3(_11525.x, 0.0, _11525.y);\n    vec3 _11570;\n    if (_11154.w > 0.5)\n    {\n        vec3 param_10 = _11460.xyz;\n        float param_11 = 1.0;\n        vec3 _11577 = fa_tex_fix(param_10, param_11);\n        _11570 = _11577;\n    }\n    else\n    {\n        _11570 = _11460.xyz;\n    }\n    vec3 _11583 = vec3(_11438);\n    s.albedo = mix(s.albedo, _11570, _11583);\n    s.normal = normalize(mix(s.normal, normalize(((_11207 * _11545.x) + (_11139.xyz * _11545.y)) + (_11211 * _11545.z)), _11583));\n    s.roughness = mix(s.roughness, _11477.z, _11438);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2307 = rect.zw - rect.xy;\n    vec2 _2311 = _2307 * atlas;\n    vec2 _2315 = ddx * _2311;\n    vec2 _2319 = ddy * _2311;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2307), clamp(0.5 * log2(max(max(dot(_2315, _2315), dot(_2319, _2319)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2352 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2359;\n    if (!_2352)\n    {\n        _2359 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2359 = _2352;\n    }\n    if (_2359)\n    {\n        return;\n    }\n    vec3 _2365 = dFdx(world_pos);\n    vec3 _2368 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2372 = fa_cluster_texel(param);\n    int _2376 = int(_2372.w);\n    if (_2376 < 1)\n    {\n        return;\n    }\n    int _2386 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2386;\n    vec4 _2390 = fa_light_texel(param_1);\n    vec2 _2393 = _2390.yz;\n    int _2397 = int(_2390.w);\n    int param_2 = _2386 + 1;\n    vec4 _2402 = fa_light_texel(param_2);\n    float _2403 = _2402.x;\n    int _2409 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2413 = int(_2372.z);\n    vec3 _2678;\n    for (int k = 0; k < _2376; k++)\n    {\n        int _2426 = _2413 + k;\n        int param_3 = _2397 + (_2426 >> 2);\n        int _2443 = (_2386 + 2) + (int(fa_light_texel(param_3)[_2426 & 3]) * 7);\n        int param_4 = _2443 + 6;\n        vec4 _2448 = fa_light_texel(param_4);\n        if (((int(_2448.w + 0.5) >> _2409) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2443;\n        vec4 _2463 = fa_light_texel(param_5);\n        int param_6 = _2443 + 1;\n        vec4 _2468 = fa_light_texel(param_6);\n        int param_7 = _2443 + 2;\n        vec4 _2473 = fa_light_texel(param_7);\n        vec3 _2476 = _2463.xyz;\n        float _2481 = dot(_2476, world_pos) + _2463.w;\n        vec3 _2483 = _2468.xyz;\n        float _2488 = dot(_2483, world_pos) + _2468.w;\n        vec3 _2490 = _2473.xyz;\n        float _2495 = dot(_2490, world_pos) + _2473.w;\n        bool _2500 = abs(_2481) > 0.5;\n        bool _2508;\n        if (!_2500)\n        {\n            _2508 = abs(_2488) > 0.5;\n        }\n        else\n        {\n            _2508 = _2500;\n        }\n        bool _2516;\n        if (!_2508)\n        {\n            _2516 = abs(_2495) > 0.5;\n        }\n        else\n        {\n            _2516 = _2508;\n        }\n        if (_2516)\n        {\n            continue;\n        }\n        float _2531 = clamp(dot(geo_normal, normalize(_2490)) * _2448.z, 0.0, 1.0);\n        if (_2531 <= 0.0)\n        {\n            continue;\n        }\n        float _2551 = (clamp((0.5 - abs(_2495)) * 10.0, 0.0, 1.0) * _2531) * _2448.x;\n        vec2 _2559 = vec2(_2481 + 0.5, 0.5 - _2488);\n        vec2 _2569 = vec2(dot(_2476, _2365), dot(_2483, _2365));\n        vec2 _2579 = vec2(dot(_2476, _2368), dot(_2483, _2368));\n        int param_8 = _2443 + 5;\n        vec4 _2584 = fa_light_texel(param_8);\n        int param_9 = _2443 + 3;\n        vec4 _2589 = fa_light_texel(param_9);\n        int param_10 = _2443 + 4;\n        vec4 _2594 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2584.xyz;\n        bool _2604 = _2589.z > _2589.x;\n        if (_2604)\n        {\n            vec4 param_11 = _2589;\n            vec2 param_12 = _2559;\n            vec2 param_13 = _2393;\n            vec2 param_14 = _2569;\n            vec2 param_15 = _2579;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2403 > 0.5) && (_2403 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2630 = fa_dc_to_linear(param_16);\n                vec4 _12715 = tx;\n                _12715.x = _2630.x;\n                _12715.y = _2630.y;\n                _12715.z = _2630.z;\n                tx = _12715;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2551 * tex_a) * _2584.w, 0.0, 1.0)));\n        if (_2594.z > _2594.x)\n        {\n            vec4 param_17 = _2594;\n            vec2 param_18 = _2559;\n            vec2 param_19 = _2393;\n            vec2 param_20 = _2569;\n            vec2 param_21 = _2579;\n            vec4 _2674 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2403 > 1.5)\n            {\n                vec3 param_22 = _2674.xyz;\n                vec3 _2684 = fa_dc_to_srgb(param_22);\n                _2678 = _2684;\n            }\n            else\n            {\n                _2678 = _2674.xyz;\n            }\n            vec3 _2693 = (_2678 * 2.0) - vec3(1.0);\n            vec2 _2698 = _2693.xy * _2448.y;\n            vec3 _2720 = (normalize(_2476) * _2698.x) + (normalize(_2483) * _2698.y);\n            vec3 _2723 = normalize(normal);\n            normal = normalize(mix(_2723, normalize((_2723 * max(_2693.z, 0.0500000007450580596923828125)) + (_2720 - (_2723 * dot(_2723, _2720)))), vec3(clamp(_2551 * (_2604 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8419 = ix < org.x;\n    bool _8428;\n    if (!_8419)\n    {\n        _8428 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8428 = _8419;\n    }\n    bool _8436;\n    if (!_8428)\n    {\n        _8436 = iz < org.y;\n    }\n    else\n    {\n        _8436 = _8428;\n    }\n    bool _8445;\n    if (!_8436)\n    {\n        _8445 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8445 = _8436;\n    }\n    if (_8445)\n    {\n        return 0.0;\n    }\n    int _8455 = ((ix & 31) * 32) + (iz & 31);\n    int _8460 = base + (_8455 >> 2);\n    vec4 _8471 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8460 & 1023, _8460 >> 10), 0);\n    int _8474 = _8455 & 3;\n    float _8478;\n    if (_8474 == 0)\n    {\n        _8478 = _8471.x;\n    }\n    else\n    {\n        float _8486;\n        if (_8474 == 1)\n        {\n            _8486 = _8471.y;\n        }\n        else\n        {\n            float _8494;\n            if (_8474 == 2)\n            {\n                _8494 = _8471.z;\n            }\n            else\n            {\n                _8494 = _8471.w;\n            }\n            _8486 = _8494;\n        }\n        _8478 = _8486;\n    }\n    return float(y < (_8478 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8524 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8529 = _8524.xz - vec2(0.5);\n    vec2 _8532 = floor(_8529);\n    vec2 _8536 = _8529 - _8532;\n    int _8540 = int(_8532.x);\n    int _8544 = int(_8532.y);\n    int _8548 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8556 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8540;\n    int param_1 = _8544;\n    float _8564 = _8524.y;\n    float param_2 = _8564;\n    int param_3 = _8548;\n    ivec2 param_4 = _8556;\n    int _8572 = _8540 + 1;\n    int param_5 = _8572;\n    int param_6 = _8544;\n    float param_7 = _8564;\n    int param_8 = _8548;\n    ivec2 param_9 = _8556;\n    int _8586 = _8544 + 1;\n    int param_10 = _8540;\n    int param_11 = _8586;\n    float param_12 = _8564;\n    int param_13 = _8548;\n    ivec2 param_14 = _8556;\n    int param_15 = _8572;\n    int param_16 = _8586;\n    float param_17 = _8564;\n    int param_18 = _8548;\n    ivec2 param_19 = _8556;\n    float _8616 = _8536.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8616), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8616), _8536.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8206 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8216 = _8206 + vec3(dot(_8206, _8206.yzx + vec3(33.3300018310546875)));\n    return fract((_8216.x + _8216.y) * _8216.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8230 = floor(p);\n    vec2 _8233 = fract(p);\n    vec2 _8241 = (_8233 * _8233) * (vec2(3.0) - (_8233 * 2.0));\n    vec2 _8246 = mod(_8230, vec2(period));\n    vec2 _8253 = mod(_8230 + vec2(1.0), vec2(period));\n    vec2 param = _8246;\n    vec2 param_1 = vec2(_8253.x, _8246.y);\n    float _8265 = _8241.x;\n    vec2 param_2 = vec2(_8246.x, _8253.y);\n    vec2 param_3 = _8253;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8265), mix(fa_hash21(param_2), fa_hash21(param_3), _8265), _8241.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8308 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8308 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8316 = xz * 3.0;\n    vec2 _8322 = mod(floor(_8316), vec2(3840.0));\n    vec2 param = _8322 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8340 = fract(_8316) - vec2(0.5);\n    vec2 param_1 = _8322 + vec2(3.0);\n    vec2 param_2 = _8322 + vec2(29.0);\n    vec2 _8358 = _8340 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8322 + vec2(17.0);\n    float _8370 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8373 = length(_8358);\n    float _8378 = _8373 - (_8370 * 0.3499999940395355224609375);\n    return (_8358 / vec2(max(_8373, 9.9999997473787516355514526367188e-05))) * ((sin(_8378 * 70.0) * (((1.0 - _8370) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8378)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8340.x), abs(_8340.y))))) * _8308);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8632 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8632;\n    float _8636 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8636;\n    float _8640 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8640;\n    if (((_8632 <= 0.0) && (_8636 <= 0.0)) && (_8640 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8658 = 1.0 - fa_shelter(param);\n    float _8660 = wet;\n    float _8661 = _8660 * _8658;\n    wet = _8661;\n    float _8663 = snow;\n    float _8664 = _8663 * _8658;\n    snow = _8664;\n    float _8666 = pud;\n    float _8667 = _8666 * _8658;\n    pud = _8667;\n    if (((_8661 <= 0.0) && (_8664 <= 0.0)) && (_8667 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8682 = s.normal;\n    float _8686 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8682).y);\n    float _8689 = s.metallic;\n    float _8691 = 1.0 - clamp(_8689, 0.0, 1.0);\n    float _8695 = 1.0 - _8686;\n    float _8696 = wet * _8695;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8696) * _8691));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8696);\n    float _8719 = (0.300000011920928955078125 * _8696) * _8691;\n    if (_8719 > s.clearcoat)\n    {\n        s.clearcoat = _8719;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8732;\n    if (pud > 0.0)\n    {\n        _8732 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8732 = 0.0;\n    }\n    if (_8732 > 0.0)\n    {\n        vec2 _8750 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8750 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8750 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8783 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8732) * _8695;\n        if (_8783 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8783));\n            float _8798 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8798 > 0.0)\n            {\n                vec2 param_5 = _8750;\n                float param_6 = _8798;\n                float param_7 = fa_footprint;\n                vec2 _8810 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8810.x, 0.0, _8810.y) * _8783);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8783));\n            s.metallic *= (1.0 - _8783);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8783);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8783);\n            s.clearcoat = max(s.clearcoat, _8783);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8686 * 0.949999988079071044921875));\n    s.metallic *= _8695;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8686);\n    s.clearcoat *= _8695;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9518 = float(3 << rootLevel);\n    float span = _9518;\n    vec3 _9524 = floor(rel / vec3(_9518));\n    bool _9527 = any(lessThan(_9524, vec3(0.0)));\n    bool _9535;\n    if (!_9527)\n    {\n        _9535 = any(greaterThanEqual(_9524, dims));\n    }\n    else\n    {\n        _9535 = _9527;\n    }\n    if (_9535)\n    {\n        return 0;\n    }\n    int _9555 = int((_9524.x + (dims.x * (_9524.y + (dims.y * _9524.z)))) + 0.5);\n    int param = base + (_9555 / 4);\n    int code = int(fa_light_texel(param)[_9555 & 3]);\n    vec3 org = _9524 * span;\n    int _9573 = rootLevel + 2;\n    for (int k = 0; (k < _9573) && (code > 0); k++)\n    {\n        float _9586 = span;\n        float _9587 = _9586 * 0.5;\n        span = _9587;\n        vec3 _9589 = org;\n        vec3 _9594 = step(_9589 + vec3(_9587), rel);\n        org = _9589 + (_9594 * _9587);\n        int _9612 = int(((_9594.x + (2.0 * _9594.y)) + (4.0 * _9594.z)) + 0.5);\n        int param_1 = (base + code) + (_9612 / 4);\n        code = int(fa_light_texel(param_1)[_9612 & 3]);\n    }\n    int _9629;\n    if (code < 0)\n    {\n        _9629 = -code;\n    }\n    else\n    {\n        _9629 = 0;\n    }\n    return _9629;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5981 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5984 = _5981.x;\n    float _5986 = _5981.z;\n    vec2 e = vec2(_5984, _5986);\n    if (_5981.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5986)) * ((_5984 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5984)) * ((_5986 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9644 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9652 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9660 = fa_light_texel(param_2);\n    float _9664 = max(_9644.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9672 = (fa_world_pos - _9644.xyz) / vec3(_9664);\n    int _9679 = region + int(_9660.x + 0.5);\n    int param_3 = _9679;\n    vec3 param_4 = _9672;\n    vec3 param_5 = _9652.xyz;\n    int param_6 = int(_9652.w + 0.5);\n    int _9693 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9693 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9707 = _9672 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9711 = _9679 + _9693;\n    int param_7 = _9711;\n    vec4 _9713 = fa_light_texel(param_7);\n    bool _9717 = _9713.x < 0.0;\n    int _9720;\n    if (_9717)\n    {\n        _9720 = min(int(_9713.y + 0.5), 8);\n    }\n    else\n    {\n        _9720 = 1;\n    }\n    float _9734 = 0.3257350027561187744140625 * n.y;\n    float _9738 = 0.3257350027561187744140625 * n.z;\n    float _9742 = 0.3257350027561187744140625 * n.x;\n    float _9749 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9756 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9765 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9772 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9785 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9795 = 8 + int(_9660.w);\n    int _9807;\n    float _9963;\n    float _9976;\n    float _9990;\n    for (int i = 0; i < _9720; i++)\n    {\n        if (_9717)\n        {\n            int param_8 = (_9711 + 1) + (i / 4);\n            _9807 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9807 = _9693;\n        }\n        vec4 brick = _9713;\n        if (_9717)\n        {\n            int param_9 = _9679 + _9807;\n            brick = fa_light_texel(param_9);\n        }\n        int _9840 = int(brick.x + 0.5);\n        int _9843 = _9840 & 15;\n        float _9847 = float(1 << _9843);\n        bool _9850 = !_9717;\n        bool _9856;\n        if (_9850)\n        {\n            _9856 = (_9840 & 16) != 0;\n        }\n        else\n        {\n            _9856 = _9850;\n        }\n        bool _9860 = (_9840 & 32) != 0;\n        vec3 spot = _9672;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9717)\n        {\n            vec3 _9869 = spot;\n            vec3 _9878 = clamp(_9869, brick.yzw, brick.yzw + vec3(3.0 * _9847));\n            float _9885 = 1.0 - (length(_9869 - _9878) / _9847);\n            within = _9885;\n            spot = _9878;\n            if (!(_9885 > 0.0))\n            {\n                continue;\n            }\n            float _9895 = 1.0 - within;\n            pull = within / max(_9895 * _9895, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9664 * _9847;\n            info.x = float(_9843);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9922 = (spot - brick.yzw) / vec3(_9847);\n        vec3 _9925 = floor(_9922);\n        vec3 _9926 = clamp(_9925, vec3(0.0), vec3(2.0));\n        vec3 _9931 = clamp(_9922 - _9926, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9795; k++)\n        {\n            float _9949 = float(k & 1);\n            float _9953 = float((k >> 1) & 1);\n            float _9957 = float((k >> 2) & 1);\n            if (_9949 > 0.5)\n            {\n                _9963 = _9931.x;\n            }\n            else\n            {\n                _9963 = 1.0 - _9931.x;\n            }\n            if (_9953 > 0.5)\n            {\n                _9976 = _9931.y;\n            }\n            else\n            {\n                _9976 = 1.0 - _9931.y;\n            }\n            if (_9957 > 0.5)\n            {\n                _9990 = _9931.z;\n            }\n            else\n            {\n                _9990 = 1.0 - _9931.z;\n            }\n            float w = (_9963 * _9976) * _9990;\n            vec3 _10004 = _9926 + vec3(_9949, _9953, _9957);\n            int _10017 = int(((_10004.x + (4.0 * _10004.y)) + (16.0 * _10004.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9679 + _9807) + 1) + (_10017 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10037 = int(blocks[_10017 & 3]);\n            if (_10037 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10037 < 0))\n            {\n                continue;\n            }\n            vec2 _10064 = vec2(float(_10037 % 102) * 10.0, 1024.0 + (float(_10037 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9860)\n            {\n                vec2 param_11 = _10064 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10087 = ((_9707 - (brick.yzw + (_10004 * _9847))) * _9664) - moved;\n            float _10090 = length(_10087);\n            if (_10090 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10099 = _10087 / vec3(_10090);\n                float _10106 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10099, n)) * 0.5);\n                w *= (_10106 * _10106);\n                if (!_9856)\n                {\n                    vec3 param_12 = _10099;\n                    vec2 param_13 = (_10064 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10127 = fa_gi_fetch(param_13);\n                    float _10134 = min(_10090 / _9660.y, 1.0);\n                    float _10137 = _10127.x;\n                    if (_10134 > _10137)\n                    {\n                        float _10150 = max(_10127.y - (_10137 * _10137), 0.0);\n                        float _10155 = _10134 - _10137;\n                        float _10164 = _10150 / max(_10150 + (_10155 * _10155), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10164 * _10164) * _10164);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10064 + vec2(0.5, 10.5);\n            vec4 _10184 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10064 + vec2(1.5, 10.5);\n            vec4 _10189 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10064 + vec2(2.5, 10.5);\n            vec4 _10194 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10064 + vec2(3.5, 10.5);\n            vec4 _10199 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10064 + vec2(4.5, 10.5);\n            vec4 _10204 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10064 + vec2(5.5, 10.5);\n            vec4 _10209 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10064 + vec2(6.5, 10.5);\n            here += ((((((((((_10184.xyz * 0.2820948064327239990234375) + (vec3(_10184.w, _10189.xy) * _9734)) + (vec3(_10189.zw, _10194.x) * _9738)) + (_10194.yzw * _9742)) + (_10199.xyz * _9749)) + (vec3(_10199.w, _10204.xy) * _9756)) + (vec3(_10204.zw, _10209.x) * _9765)) + (_10209.yzw * _9772)) + (fa_gi_fetch(param_20).xyz * _9785)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10300 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10300 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10300 / total));\n        weights += _10300;\n        if (_9850 || (_10300 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9925, vec3(1.0)), 2.0);\n        }\n        if (_9717 && (_10300 > strongest))\n        {\n            strongest = _10300;\n            spacing = _9664 * _9847;\n            info.x = float(_9843);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9660.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10374 = !moving;\n    bool _10381;\n    if (_10374)\n    {\n        _10381 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10381 = _10374;\n    }\n    if (_10381)\n    {\n        return;\n    }\n    vec4 _10386 = slot;\n    float _10388 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10386;\n    spacing = _10388;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10397 = left * layer.w;\n    bool _10400 = !(left > 0.001000000047497451305389404296875);\n    bool _10407;\n    if (!_10400)\n    {\n        _10407 = !(_10397 > 0.0);\n    }\n    else\n    {\n        _10407 = _10400;\n    }\n    if (_10407)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10397);\n    left -= _10397;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10425 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10430 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10430) && (i < 8); i++)\n    {\n        int param = _10425;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10473 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10473;\n        if (!(_10473.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10430 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5961 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5961;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6077 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6082 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6077 > 0.0005000000237487256526947021484375)\n    {\n        if (_6082)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6077;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6077;\n        }\n    }\n    bool _6133 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6133)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6164 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6164)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6082 || _6133) || _6164)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8899 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8904 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8909 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8914 = fa_light_texel(param_3);\n    bool _8917 = _8914.z < 0.5;\n    bool _8925;\n    if (!_8917)\n    {\n        _8925 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8925 = _8917;\n    }\n    if (_8925)\n    {\n        return vec3(0.0);\n    }\n    float _8932 = max(_8899.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8935 = _8904.xyz;\n    vec3 _8939 = _8899.xyz;\n    vec3 _8943 = (fa_world_pos - _8939) / vec3(_8932);\n    vec3 _8952 = min(_8943 + vec3(0.5), (_8935 - vec3(0.5)) - _8943);\n    float _8961 = min(_8952.x, min(_8952.y, _8952.z));\n    if (!(_8961 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8976 = _8935 - vec3(1.0);\n    vec3 _8977 = clamp(_8943, vec3(0.0), _8976);\n    vec3 _8985 = min(floor(_8977), max(_8935 - vec3(2.0), vec3(0.0)));\n    vec3 _8989 = _8977 - _8985;\n    vec3 _9001 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8932));\n    int _9006 = int(_8909.y + 0.5);\n    float _9011 = 0.3257350027561187744140625 * n.y;\n    float _9015 = 0.3257350027561187744140625 * n.z;\n    float _9019 = 0.3257350027561187744140625 * n.x;\n    float _9026 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9033 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9042 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9049 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9062 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9069 = 8 + int(_8914.w);\n    float _9096;\n    float _9109;\n    float _9123;\n    for (int k = 0; k < _9069; k++)\n    {\n        float _9082 = float(k & 1);\n        float _9086 = float((k >> 1) & 1);\n        float _9090 = float((k >> 2) & 1);\n        if (_9082 > 0.5)\n        {\n            _9096 = _8989.x;\n        }\n        else\n        {\n            _9096 = 1.0 - _8989.x;\n        }\n        if (_9086 > 0.5)\n        {\n            _9109 = _8989.y;\n        }\n        else\n        {\n            _9109 = 1.0 - _8989.y;\n        }\n        if (_9090 > 0.5)\n        {\n            _9123 = _8989.z;\n        }\n        else\n        {\n            _9123 = 1.0 - _8989.z;\n        }\n        float _9133 = (_9096 * _9109) * _9123;\n        if (!(_9133 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9146 = min(_8985 + vec3(_9082, _9086, _9090), _8976);\n        int _9166 = int(((_8909.x + _9146.x) + (_8904.x * (_9146.y + (_8904.y * _9146.z)))) + 0.5);\n        vec2 _9180 = vec2(float(_9166 % _9006) * 10.0, 1024.0 + (float(_9166 / _9006) * 11.0));\n        vec2 param_4 = _9180 + vec2(9.5, 10.5);\n        vec4 _9188 = fa_gi_fetch(param_4);\n        bool _9191 = _9188.y < 0.5;\n        bool _9200;\n        if (!_9191)\n        {\n            _9200 = _9188.x > _8914.y;\n        }\n        else\n        {\n            _9200 = _9191;\n        }\n        if (_9200)\n        {\n            continue;\n        }\n        vec3 _9212 = _9001 - (_8939 + (_9146 * _8932));\n        float _9215 = length(_9212);\n        vec3 _9221 = _9212 / vec3(max(_9215, 9.9999997473787516355514526367188e-05));\n        float _9231 = max(9.9999997473787516355514526367188e-05, (dot(-_9221, n) + 1.0) * 0.5);\n        float w = _9133 * (_9231 * _9231);\n        vec3 param_5 = _9221;\n        vec2 param_6 = (_9180 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9251 = fa_gi_fetch(param_6);\n        float _9258 = _9215 / max(_8909.z, 9.9999997473787516355514526367188e-05);\n        float _9261 = _9251.x;\n        if (_9258 > _9261)\n        {\n            float _9274 = max(_9251.y - (_9261 * _9261), 0.0);\n            float _9279 = _9258 - _9261;\n            float _9288 = _9274 / max(_9274 + (_9279 * _9279), 9.9999999600419720025001879548654e-13);\n            w *= ((_9288 * _9288) * _9288);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9180 + vec2(0.5, 10.5);\n        vec2 param_8 = _9180 + vec2(1.5, 10.5);\n        vec2 param_9 = _9180 + vec2(2.5, 10.5);\n        vec2 param_10 = _9180 + vec2(3.5, 10.5);\n        vec2 param_11 = _9180 + vec2(4.5, 10.5);\n        vec2 param_12 = _9180 + vec2(5.5, 10.5);\n        vec2 param_13 = _9180 + vec2(6.5, 10.5);\n        vec2 param_14 = _9180 + vec2(7.5, 10.5);\n        vec2 param_15 = _9180 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9011)) + (fa_gi_fetch(param_9).xyz * _9015)) + (fa_gi_fetch(param_10).xyz * _9019)) + (fa_gi_fetch(param_11).xyz * _9026)) + (fa_gi_fetch(param_12).xyz * _9033)) + (fa_gi_fetch(param_13).xyz * _9042)) + (fa_gi_fetch(param_14).xyz * _9049)) + (fa_gi_fetch(param_15).xyz * _9062)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8961 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9415;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9415 = _8914.x;\n    }\n    else\n    {\n        _9415 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8909.w * _9415);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9435 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9443;\n    if (_9435)\n    {\n        _9443 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9443 = _9435;\n    }\n    vec4 _9444;\n    if (_9443)\n    {\n        _9444 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9444 = fa_mesh_fs_params[0];\n    }\n    vec3 _9456 = normalize(_9444.xyz - fa_world_pos);\n    int _9461 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9466 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9466) && (k < 8); k++)\n    {\n        int param = _9461 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9456;\n        vec3 _9491 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9496 = param_3 * left;\n        acc += (_9491 * _9496);\n        left -= _9496;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10774 = 1.0 - fa_pv_cover;\n    float left = _10774;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10774 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10789 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10789;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10830 = vec4(fa_world_pos, 1.0);\n        vec2 _10849 = vec2(dot(fa_mesh_fs_params[26], _10830), dot(fa_mesh_fs_params[27], _10830)) / vec2(max(dot(fa_mesh_fs_params[28], _10830), 9.9999997473787516355514526367188e-05));\n        float _10858;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10858 = (_10849.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10858 = 0.5 - (_10849.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10849.x * 0.5) + 0.5, _10858) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6491;\n    if (fa_lm.z > 0.5)\n    {\n        _6491 = 0.0;\n    }\n    else\n    {\n        _6491 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6507 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6491 >= 1.0) && (!_6507))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6522 = fa_light_texel(param_1);\n    bool _6537;\n    if (_6507)\n    {\n        _6537 = (int(_6522.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6537 = _6507;\n    }\n    if (_6537)\n    {\n        return 0.0;\n    }\n    bool _6542 = _6491 < 1.0;\n    bool _6548;\n    if (_6542)\n    {\n        _6548 = _6522.w > 0.5;\n    }\n    else\n    {\n        _6548 = _6542;\n    }\n    return _6548 ? _6491 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1271 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1284 = (c - (ru * hx)) - p;\n        vec3 _1290 = ru * (2.0 * hx);\n        float _1296 = max(dot(_1290, _1290), 9.9999999392252902907785028219223e-09);\n        float _1300 = dot(_1284, _1290);\n        float t = clamp((-_1300) / _1296, 0.0, 1.0);\n        if (_1271)\n        {\n            float _1315 = dot(r, _1290);\n            float _1321 = _1296 - (_1315 * _1315);\n            if (abs(_1321) > (9.9999997473787516355514526367188e-06 * _1296))\n            {\n                t = clamp(((dot(r, _1284) * _1315) - _1300) / _1321, 0.0, 1.0);\n            }\n        }\n        return (p + _1284) + (_1290 * t);\n    }\n    vec3 q = p;\n    float _1353 = dot(r, axis);\n    bool _1360;\n    if (_1271)\n    {\n        _1360 = abs(_1353) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1360 = _1271;\n    }\n    if (_1360)\n    {\n        float _1370 = dot(c - p, axis) / _1353;\n        if (_1370 > 0.0)\n        {\n            q = p + (r * _1370);\n        }\n    }\n    vec3 _1383 = q - c;\n    vec2 xy = vec2(dot(_1383, ru), dot(_1383, uu));\n    if (shape > 0.5)\n    {\n        float _1398 = length(xy);\n        if (_1398 > hx)\n        {\n            xy *= (hx / _1398);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1191 = dot(d, right);\n    float _1195 = dot(d, up);\n    float _1206;\n    if (((_1191 * _1191) + (_1195 * _1195)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1206 = atan(_1195, _1191) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1206 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1206 - floor(_1206)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _897 = abs(d);\n    float _899 = _897.x;\n    float _901 = _897.y;\n    bool _902 = _899 >= _901;\n    bool _910;\n    if (_902)\n    {\n        _910 = _899 >= _897.z;\n    }\n    else\n    {\n        _910 = _902;\n    }\n    int _911;\n    if (_910)\n    {\n        _911 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _924;\n        if (_901 >= _897.z)\n        {\n            _924 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _924 = (d.z > 0.0) ? 4 : 5;\n        }\n        _911 = _924;\n    }\n    return _911;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1117 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1130 = abs(_1117 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1136 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1136 * 4096.0), _1136);\n    vec2 param_1 = fract(_1117);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1130.x, _1130.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1436 = fa_light_base(param);\n    bool _1440 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1436;\n    vec4 _1444 = fa_light_texel(param_1);\n    int param_2 = _1436 + 1;\n    vec4 _1449 = fa_light_texel(param_2);\n    float _1452 = _1449.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1462 = _1440 && (_1452 > 2.5);\n    fa_light_is_area = _1462;\n    bool _1464 = _1452 < 0.5;\n    vec3 l;\n    if (_1464)\n    {\n        l = normalize(_1444.xyz);\n        if (_1440)\n        {\n            int param_3 = _1436 + 6;\n            vec4 _1478 = fa_light_texel(param_3);\n            float _1480 = _1478.z;\n            if (_1480 > 0.5)\n            {\n                int param_4 = _1436 + 4;\n                vec4 _1488 = fa_light_texel(param_4);\n                int param_5 = _1436 + 5;\n                vec4 _1493 = fa_light_texel(param_5);\n                bool _1514 = _1480 < 1.5;\n                bool _1521;\n                if (!_1514)\n                {\n                    _1521 = _1480 > 2.5;\n                }\n                else\n                {\n                    _1521 = _1514;\n                }\n                if (_1521)\n                {\n                    vec2 param_6 = _1478.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1488.xyz) * _1488.w, (-dot(world_pos, _1493.xyz)) * _1493.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1480 > 1.5)\n                {\n                    int param_8 = _1436 + 7;\n                    int param_9 = _1436 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1478.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1561 = _1444.xyz;\n        vec3 _1563 = _1561 - world_pos;\n        vec3 to_light = _1563;\n        float _1566 = length(_1563);\n        float reach = _1566;\n        bool front = true;\n        if (_1462)\n        {\n            int param_14 = _1436 + 7;\n            reach = max(_1566 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1436 + 4;\n            vec4 _1589 = fa_light_texel(param_15);\n            int param_16 = _1436 + 5;\n            vec4 _1594 = fa_light_texel(param_16);\n            int param_17 = _1436 + 6;\n            vec4 _1599 = fa_light_texel(param_17);\n            float _1600 = _1599.w;\n            int param_18 = _1436 + 2;\n            vec3 _1607 = normalize(fa_light_texel(param_18).xyz);\n            bool _1609 = _1600 > 1.5;\n            bool _1617;\n            if (!_1609)\n            {\n                _1617 = dot(_1607, to_light) < 0.0;\n            }\n            else\n            {\n                _1617 = _1609;\n            }\n            front = _1617;\n            vec3 r = vec3(0.0);\n            bool _1623 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1634;\n            if (_1623)\n            {\n                _1634 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1634 = _1623;\n            }\n            vec4 _1635;\n            if (_1634)\n            {\n                _1635 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1635 = fa_mesh_fs_params[0];\n            }\n            vec3 _1648 = _1635.xyz - world_pos;\n            bool _1652 = dot(n, n) > 0.5;\n            bool _1660;\n            if (_1652)\n            {\n                _1660 = dot(_1648, _1648) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1660 = _1652;\n            }\n            if (_1660)\n            {\n                r = reflect(-normalize(_1648), normalize(n));\n            }\n            vec3 param_19 = _1561;\n            vec3 param_20 = _1607;\n            vec3 param_21 = _1589.xyz;\n            vec3 param_22 = _1594.xyz;\n            float param_23 = _1589.w;\n            float param_24 = _1594.w;\n            float param_25 = _1600;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1696 = length(to_light);\n        dist = _1696;\n        l = to_light / vec3(max(_1696, 9.9999997473787516355514526367188e-05));\n        float _1710 = reach / max(_1444.w, 0.001000000047497451305389404296875);\n        float _1716 = clamp(1.0 - (_1710 * _1710), 0.0, 1.0);\n        float _1718;\n        if (front)\n        {\n            _1718 = _1716 * _1716;\n        }\n        else\n        {\n            _1718 = 0.0;\n        }\n        atten = _1718;\n        bool _1729 = _1452 < 2.5;\n        if ((_1452 > 1.5) && _1729)\n        {\n            int param_28 = _1436 + 2;\n            vec4 _1737 = fa_light_texel(param_28);\n            float _1747 = _1737.w;\n            int param_29 = _1436 + 3;\n            vec4 _1752 = fa_light_texel(param_29);\n            float _1753 = _1752.x;\n            float cos_inner = _1753;\n            if (_1753 > 1.5)\n            {\n                cos_inner = mix(_1747, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1747, cos_inner, dot(-l, normalize(_1737.xyz)));\n        }\n        if (_1440 && (_1452 < 1.5))\n        {\n            int param_30 = _1436 + 6;\n            vec4 _1777 = fa_light_texel(param_30);\n            if (_1777.z > 0.5)\n            {\n                vec3 _1785 = -to_light;\n                int param_31 = _1436 + 4;\n                int param_32 = _1436 + 5;\n                vec3 _1799 = fa_light_texel(param_31).xyz;\n                vec3 _1803 = fa_light_texel(param_32).xyz;\n                vec3 _1812 = vec3(dot(_1785, _1799), dot(_1785, _1803), dot(_1785, cross(_1799, _1803)));\n                vec3 param_33 = _1812;\n                int _1816 = fa_cube_face(param_33);\n                int param_34 = _1816;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _1843 = vec2(dot(_1812, cross(param_35, param_36)), dot(_1812, param_36)) / vec2(max(dot(_1812, param_35), 9.9999997473787516355514526367188e-05));\n                int _1847 = _1816 / 3;\n                vec2 param_37 = _1777.xy + (vec2(float(_1816 - (_1847 * 3)), float(_1847)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _1843.x), 0.5 - (0.5 * _1843.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1436 + 7;\n            vec4 _1877 = fa_light_texel(param_39);\n            if (_1877.z > 0.5)\n            {\n                int param_40 = _1436 + 2;\n                int param_41 = _1436 + 4;\n                int param_42 = _1436 + 5;\n                vec2 param_43 = _1877.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1440 && _1729)\n            {\n                int param_48 = _1436 + 6;\n                vec4 _1924 = fa_light_texel(param_48);\n                int param_49 = _1436 + 7;\n                vec4 _1929 = fa_light_texel(param_49);\n                bool _1932 = _1924.z > 0.5;\n                bool _1939;\n                if (!_1932)\n                {\n                    _1939 = _1929.z > 0.5;\n                }\n                else\n                {\n                    _1939 = _1932;\n                }\n                if (_1939)\n                {\n                    int param_50 = _1436 + 2;\n                    vec4 _1946 = fa_light_texel(param_50);\n                    vec3 _1950 = normalize(_1946.xyz);\n                    int param_51 = _1436 + 4;\n                    vec4 _1955 = fa_light_texel(param_51);\n                    int param_52 = _1436 + 5;\n                    vec4 _1960 = fa_light_texel(param_52);\n                    if (_1932)\n                    {\n                        vec3 _1968 = -to_light;\n                        float _1975 = _1946.w;\n                        float _1991 = 0.5 / max(dot(_1968, _1950) * (sqrt(max(1.0 - (_1975 * _1975), 0.0)) / max(_1975, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _1924.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_1968, _1955.xyz) * _1991), 0.5 - (dot(_1968, _1960.xyz) * _1991));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1929.z > 0.5)\n                    {\n                        vec2 param_55 = _1929.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _1950;\n                        vec3 param_58 = _1955.xyz;\n                        vec3 param_59 = _1960.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12550 = _1449.xyz * atten;\n    if (_1440)\n    {\n        _12550 *= fa_light_tint;\n    }\n    int _2059;\n    if (_1464)\n    {\n        _2059 = 0;\n    }\n    else\n    {\n        _2059 = ((_1452 > 1.5) && (_1452 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12550, atten, 1.0, dist, _2059);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5451 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5458 = texelFetch(fa_screen_tex_fa_shadow_smp, _5451, 0);\n    bool _5461 = _5458.w > 0.5;\n    bool _5471;\n    if (_5461)\n    {\n        _5471 = abs(d - _5458.x) <= tol;\n    }\n    else\n    {\n        _5471 = _5461;\n    }\n    if (_5471)\n    {\n        best = min(best, mod(floor(_5458.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5451;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3648 = int(face.y + 0.5);\n    int _3659 = 32 >> _3648;\n    int _3662 = 32 >> ((want < _3648) ? _3648 : want);\n    int n = _3662;\n    vec2 _3674 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3686 = ivec2(clamp(floor(_3674 * float(_3662)), vec2(0.0), vec2(float(_3662 - 1))));\n    ivec2 page = _3686;\n    int _3704 = (((((_3659 * _3659) - (_3662 * _3662)) * 4) / 3) + (_3686.y * _3662)) + _3686.x;\n    int param = int(face.x + 0.5) + (_3704 >> 2);\n    vec4 _3714 = fa_light_texel(param);\n    int _3717 = _3704 & 3;\n    float _3721;\n    if (_3717 == 0)\n    {\n        _3721 = _3714.x;\n    }\n    else\n    {\n        float _3729;\n        if (_3717 == 1)\n        {\n            _3729 = _3714.y;\n        }\n        else\n        {\n            float _3737;\n            if (_3717 == 2)\n            {\n                _3737 = _3714.z;\n            }\n            else\n            {\n                _3737 = _3714.w;\n            }\n            _3729 = _3737;\n        }\n        _3721 = _3729;\n    }\n    if (_3721 < 0.5)\n    {\n        return -1;\n    }\n    int _3756 = int(_3721 + 0.5);\n    int _3760 = (_3756 >> 14) & 15;\n    int _3762 = 32 >> _3760;\n    n = _3762;\n    float _3765 = float(_3762);\n    page = ivec2(clamp(floor(_3674 * _3765), vec2(0.0), vec2(float(_3762 - 1))));\n    int _3777 = (_3756 & 16383) - 1;\n    int _3782 = int(fa_shadows[44].w + 0.5);\n    float _3793 = ((2.0 * face.z) * q.z) / (_3765 * 128.0);\n    float _3798;\n    if (biases.y > 0.0)\n    {\n        _3798 = biases.y;\n    }\n    else\n    {\n        _3798 = 1.5 * _3793;\n    }\n    vec3 _3812 = q + (dq * _3798);\n    float _3820 = _3812.z;\n    int _3840 = _3777 / _3782;\n    vec2 _3850 = vec2(float(_3777 - (_3840 * _3782)), float(_3840)) * 136.0;\n    uv = ((_3850 + vec2(4.0)) + clamp(((((_3812.xy / vec2((2.0 * face.z) * max(_3820, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3850 + vec2(0.5)) / fa_shadows[46].xy, (_3850 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3880;\n    if (biases.x > 0.0)\n    {\n        _3880 = biases.x;\n    }\n    else\n    {\n        _3880 = 1.5 * _3793;\n    }\n    z = vec4(_3820 - (_3880 * (1.0 + (0.5 * biases.z))), _3793, (_3793 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3756 >> 18);\n    return _3760;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2861 = fa_shadow_depth(param, param_1);\n    float _2865;\n    if (conv.x < 0.5)\n    {\n        _2865 = _2861;\n    }\n    else\n    {\n        _2865 = (conv.y * conv.z) / (conv.z - (_2861 * (conv.z - conv.y)));\n    }\n    return _2865;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2763;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2763 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2763 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2763, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2911 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2917 = vec2(cos(_2911), sin(_2911));\n    vec2 dir = _2917;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2926;\n        if (k < 0.0)\n        {\n            _2926 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2926 = k;\n        }\n        float _2949 = clamp((_2926 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2967 = sqrt((float(i) + 0.5) * 0.0625) * _2949;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2967));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2981 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2981 < (zr - (_2967 * plane)))\n            {\n                sum += _2981;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3009 = sum / cnt;\n        float _3019;\n        if (k < 0.0)\n        {\n            _3019 = (-k) / max(_3009, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3019 = k;\n        }\n        fa_shadow_want = ((max(zr - _3009, 0.0) * unit) * _3019) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2917;\n    }\n    float lit = 0.0;\n    int _3053 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3053; i_1++)\n    {\n        float _3072 = sqrt((float(i_1) + 0.5) / float(_3053)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3072));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3072 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3053);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3914 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3921;\n    if (!_3914)\n    {\n        _3921 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3921 = _3914;\n    }\n    if (_3921)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3934 = fa_light_texel(param);\n    float _3935 = _3934.x;\n    if (_3935 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3944 = int(_3935 + 0.5);\n    int param_1 = _3944;\n    vec4 _3948 = fa_light_texel(param_1);\n    int param_2 = _3944 + 1;\n    vec4 _3953 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3956 = _3948.y;\n    if (_3956 > 0.0)\n    {\n        float _3973 = 1.0 - smoothstep(0.75 * _3956, _3956, length(world - fa_shadows[27].xyz));\n        fade = _3973;\n        if (_3973 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3981 = _3948.x;\n    bool _3982 = _3981 > 2.5;\n    int face = 0;\n    bool _3986 = _3981 > 3.5;\n    bool _3998;\n    if (!_3986)\n    {\n        bool _3991 = !_3982;\n        bool _3997;\n        if (_3991)\n        {\n            _3997 = _3981 > 1.5;\n        }\n        else\n        {\n            _3997 = _3991;\n        }\n        _3998 = _3997;\n    }\n    else\n    {\n        _3998 = _3986;\n    }\n    if (_3998)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4012 = clamp(dot(n, l), 0.0, 1.0);\n    float _4018 = sqrt(1.0 - (_4012 * _4012));\n    int _4023 = int(_3948.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3982)\n    {\n        int param_4 = _3944 + 2;\n        vec4 _4042 = fa_light_texel(param_4);\n        int param_5 = (_3944 + 3) + face;\n        vec4 _4049 = fa_light_texel(param_5);\n        if (_4049.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4060 = world - lpos;\n        vec3 axis;\n        if (_3986)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4060;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4018;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3944 + 4;\n            vec3 _4090 = fa_light_texel(param_12).xyz;\n            int param_13 = _3944 + 5;\n            vec3 _4096 = fa_light_texel(param_13).xyz;\n            int param_14 = _3944 + 6;\n            vec3 _4102 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4060, _4090), dot(_4060, _4096), dot(_4060, _4102));\n            vec3 _4122 = vec3(dot(n, _4090), dot(n, _4096), dot(n, _4102));\n            axis = _4122;\n            dq = _4122 * _4018;\n        }\n        planes = _4042.xy;\n        bool _4132 = q.z < _4042.x;\n        bool _4141;\n        if (!_4132)\n        {\n            _4141 = q.z > planes.y;\n        }\n        else\n        {\n            _4141 = _4132;\n        }\n        bool _4154;\n        if (!_4141)\n        {\n            _4154 = abs(q.x) > (_4042.w * q.z);\n        }\n        else\n        {\n            _4154 = _4141;\n        }\n        bool _4167;\n        if (!_4154)\n        {\n            _4167 = abs(q.y) > (_4042.w * q.z);\n        }\n        else\n        {\n            _4167 = _4154;\n        }\n        if (_4167)\n        {\n            return 1.0;\n        }\n        float _4174 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3953.xy, min(sqrt(1.0 - (_4174 * _4174)) / max(abs(dot(n, _4060)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4049.xy, _4042.w, 0.0);\n        int _4247 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4042.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3953.z)), int(_4049.z + 0.5), 5);\n        own = _4247;\n        bool _4252 = (_4023 == 2) && (_4247 < 5);\n        wide = _4252;\n        tries = _4252 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4261 = (_3944 + 2) + (face * 6);\n        int param_15 = _4261;\n        int param_16 = _4261 + 1;\n        int param_17 = _4261 + 3;\n        vec4 _4275 = fa_light_texel(param_17);\n        int param_18 = _4261 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4261 + 5;\n        vec4 _4284 = fa_light_texel(param_19);\n        float _4296 = _4284.x * max(dot(_4275, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4313 = clamp(dot(n, _4275.xyz), -1.0, 1.0);\n        float _4332 = min(sqrt(1.0 - (_4313 * _4313)) / max(abs(dot(n, world - lpos)) / max(dot(_4275, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4335 = _3953.y;\n        float _4337;\n        if (_4335 > 0.0)\n        {\n            _4337 = _4335;\n        }\n        else\n        {\n            _4337 = 1.5 * _4296;\n        }\n        vec4 _4357 = vec4(world + (n * (_4337 * _4018)), 1.0);\n        float _4361 = dot(_4275, _4357);\n        if (_4361 < _4284.y)\n        {\n            return 1.0;\n        }\n        vec2 _4378 = vec2(dot(fa_light_texel(param_15), _4357), dot(fa_light_texel(param_16), _4357)) / vec2(_4361);\n        uv = _4378;\n        bool _4383 = _4378.x < rect.x;\n        bool _4392;\n        if (!_4383)\n        {\n            _4392 = uv.x > rect.z;\n        }\n        else\n        {\n            _4392 = _4383;\n        }\n        bool _4401;\n        if (!_4392)\n        {\n            _4401 = uv.y < rect.y;\n        }\n        else\n        {\n            _4401 = _4392;\n        }\n        bool _4410;\n        if (!_4401)\n        {\n            _4410 = uv.y > rect.w;\n        }\n        else\n        {\n            _4410 = _4401;\n        }\n        if (_4410)\n        {\n            return 1.0;\n        }\n        float _4416 = _3953.x;\n        float _4418;\n        if (_4416 > 0.0)\n        {\n            _4418 = _4416;\n        }\n        else\n        {\n            _4418 = 1.5 * _4296;\n        }\n        z = vec4(_4361 - (_4418 * (1.0 + (0.5 * _4332))), _4296, (_4296 * min(_4332, 3.0)) * 0.5, 0.0);\n        planes = _4284.yz;\n    }\n    float s = -1.0;\n    int _4458;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4490;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3982)\n        {\n            if (wide)\n            {\n                _4458 = min((own + 2), 5);\n            }\n            else\n            {\n                _4458 = own;\n            }\n            int param_20 = _4458;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4479 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4479;\n            if (_4479 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4490 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4490 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4023;\n        float param_37 = _3948.w;\n        float param_38 = _4490;\n        float _4533 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4533 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4533;\n        if (_3982)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4553;\n    if (s < 0.0)\n    {\n        _4553 = 1.0;\n    }\n    else\n    {\n        _4553 = mix(1.0, s, fade);\n    }\n    return _4553;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5491 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5497;\n    if (_5491)\n    {\n        _5497 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5497 = _5491;\n    }\n    bool _5503;\n    if (_5497)\n    {\n        _5503 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5503 = _5497;\n    }\n    if (_5503)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5515 = fa_light_texel(param);\n        float _5516 = _5515.z;\n        if (_5516 > 0.5)\n        {\n            traced = true;\n            float _5529 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5534 = fa_rt_slope;\n            float _5535 = ((0.00200000009499490261077880859375 * _5529) + 0.00999999977648258209228515625) + _5534;\n            vec4 _5541 = vec4(world, 1.0);\n            float _5546 = dot(fa_mesh_fs_params[28], _5541);\n            if (_5546 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5563 = vec2(dot(fa_mesh_fs_params[26], _5541), dot(fa_mesh_fs_params[27], _5541)) / vec2(_5546);\n                float _5568 = (_5563.x * 0.5) + 0.5;\n                float _5572;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5572 = (_5563.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5572 = 0.5 - (_5563.y * 0.5);\n                }\n                bool _5588 = _5568 >= 0.0;\n                bool _5594;\n                if (_5588)\n                {\n                    _5594 = _5568 < 1.0;\n                }\n                else\n                {\n                    _5594 = _5588;\n                }\n                bool _5600;\n                if (_5594)\n                {\n                    _5600 = _5572 >= 0.0;\n                }\n                else\n                {\n                    _5600 = _5594;\n                }\n                bool _5606;\n                if (_5600)\n                {\n                    _5606 = _5572 < 1.0;\n                }\n                else\n                {\n                    _5606 = _5600;\n                }\n                if (_5606)\n                {\n                    ivec2 _5613 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5624 = clamp(ivec2(vec2(_5568, _5572) * fa_mesh_fs_params[24].zw), ivec2(0), _5613 - ivec2(1));\n                    bool _5627 = _5516 < 1.5;\n                    float _5628;\n                    if (_5627)\n                    {\n                        _5628 = 1.0;\n                    }\n                    else\n                    {\n                        _5628 = (_5516 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5642 = texelFetch(fa_screen_tex_fa_shadow_smp, _5624, 0);\n                    bool _5645 = _5642.w > 0.5;\n                    bool _5655;\n                    if (_5645)\n                    {\n                        _5655 = abs(_5529 - _5642.x) <= _5535;\n                    }\n                    else\n                    {\n                        _5655 = _5645;\n                    }\n                    if (_5655)\n                    {\n                        best = mod(floor(_5642.z / _5628), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5624;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5624 + ivec2(-1);\n                        ivec2 param_2 = _5613;\n                        float param_3 = _5529;\n                        float param_4 = _5535;\n                        float param_5 = _5628;\n                        float param_6 = best;\n                        float _5680 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5680;\n                        ivec2 param_7 = _5624 + ivec2(0, -1);\n                        ivec2 param_8 = _5613;\n                        float param_9 = _5529;\n                        float param_10 = _5535;\n                        float param_11 = _5628;\n                        float param_12 = _5680;\n                        float _5695 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5695;\n                        ivec2 param_13 = _5624 + ivec2(1, -1);\n                        ivec2 param_14 = _5613;\n                        float param_15 = _5529;\n                        float param_16 = _5535;\n                        float param_17 = _5628;\n                        float param_18 = _5695;\n                        float _5710 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5710;\n                        ivec2 param_19 = _5624 + ivec2(-1, 0);\n                        ivec2 param_20 = _5613;\n                        float param_21 = _5529;\n                        float param_22 = _5535;\n                        float param_23 = _5628;\n                        float param_24 = _5710;\n                        float _5725 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5725;\n                        ivec2 param_25 = _5624 + ivec2(1, 0);\n                        ivec2 param_26 = _5613;\n                        float param_27 = _5529;\n                        float param_28 = _5535;\n                        float param_29 = _5628;\n                        float param_30 = _5725;\n                        float _5740 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5740;\n                        ivec2 param_31 = _5624 + ivec2(-1, 1);\n                        ivec2 param_32 = _5613;\n                        float param_33 = _5529;\n                        float param_34 = _5535;\n                        float param_35 = _5628;\n                        float param_36 = _5740;\n                        float _5755 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5755;\n                        ivec2 param_37 = _5624 + ivec2(0, 1);\n                        ivec2 param_38 = _5613;\n                        float param_39 = _5529;\n                        float param_40 = _5535;\n                        float param_41 = _5628;\n                        float param_42 = _5755;\n                        float _5770 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5770;\n                        ivec2 param_43 = _5624 + ivec2(1);\n                        ivec2 param_44 = _5613;\n                        float param_45 = _5529;\n                        float param_46 = _5535;\n                        float param_47 = _5628;\n                        float param_48 = _5770;\n                        float _5785 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5785;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5804 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5613.x, 0), 0);\n                        float _5808;\n                        if (_5627)\n                        {\n                            _5808 = _5804.y;\n                        }\n                        else\n                        {\n                            float _5816;\n                            if (_5516 < 2.5)\n                            {\n                                _5816 = _5804.z;\n                            }\n                            else\n                            {\n                                _5816 = _5804.w;\n                            }\n                            _5808 = _5816;\n                        }\n                        if (_5808 < 16777214.0)\n                        {\n                            float param_49 = _5808;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5835 = !traced;\n    bool _5842;\n    if (!_5835)\n    {\n        _5842 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5842 = _5835;\n    }\n    if (_5842)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5855 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5855;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2802;\n    if (i == 0)\n    {\n        _2802 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2820;\n        if (i == 1)\n        {\n            _2820 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2828;\n            if (i == 2)\n            {\n                _2828 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2828 = fa_shadows[24].w;\n            }\n            _2820 = _2828;\n        }\n        _2802 = _2820;\n    }\n    return _2802;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3118 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3123 = clamp(dot(n, l), 0.0, 1.0);\n    float _3129 = sqrt(1.0 - (_3123 * _3123));\n    float _3137 = min(_3129 / max(_3123, 0.20000000298023223876953125), 4.0);\n    float _3142;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3142 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3142 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3167 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3142 * _3129)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3167.xy;\n    z = vec4(0.0);\n    float _3175 = _3167.x;\n    bool _3178 = _3175 < rect.x;\n    bool _3187;\n    if (!_3178)\n    {\n        _3187 = _3175 > rect.z;\n    }\n    else\n    {\n        _3187 = _3178;\n    }\n    bool _3196;\n    if (!_3187)\n    {\n        _3196 = _3167.y < rect.y;\n    }\n    else\n    {\n        _3196 = _3187;\n    }\n    bool _3205;\n    if (!_3196)\n    {\n        _3205 = _3167.y > rect.w;\n    }\n    else\n    {\n        _3205 = _3196;\n    }\n    bool _3212;\n    if (!_3205)\n    {\n        _3212 = _3167.z > 1.0;\n    }\n    else\n    {\n        _3212 = _3205;\n    }\n    if (_3212)\n    {\n        return false;\n    }\n    float _3221;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3221 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3221 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3167.z - ((_3221 * (1.0 + (0.5 * _3137))) / _3118), fa_shadows[ci * 1 + 20].x, _3118, ((fa_shadows[ci * 1 + 20].x * min(_3137, 3.0)) * 0.5) / _3118);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3271 = fa_vsm_texel(param);\n    int _3274 = entry & 3;\n    float _3277;\n    if (_3274 == 0)\n    {\n        _3277 = _3271.x;\n    }\n    else\n    {\n        float _3285;\n        if (_3274 == 1)\n        {\n            _3285 = _3271.y;\n        }\n        else\n        {\n            float _3293;\n            if (_3274 == 2)\n            {\n                _3293 = _3271.z;\n            }\n            else\n            {\n                _3293 = _3271.w;\n            }\n            _3285 = _3293;\n        }\n        _3277 = _3285;\n    }\n    return _3277;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3320 = 0.125 * exp2(float(level));\n    float _3326 = exp2(float(got - level));\n    float _3349 = _3320 * _3326;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3320)) + vec2(0.5))) / vec2(_3326)) * _3349), _3349, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3368 = 0.125 * exp2(float(level));\n    vec2 _3377 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3368));\n    float _3379 = _3377.x;\n    bool _3380 = _3379 < 0.0;\n    bool _3387;\n    if (!_3380)\n    {\n        _3387 = _3377.y < 0.0;\n    }\n    else\n    {\n        _3387 = _3380;\n    }\n    bool _3394;\n    if (!_3387)\n    {\n        _3394 = _3379 >= 64.0;\n    }\n    else\n    {\n        _3394 = _3387;\n    }\n    bool _3401;\n    if (!_3394)\n    {\n        _3401 = _3377.y >= 64.0;\n    }\n    else\n    {\n        _3401 = _3394;\n    }\n    if (_3401)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3417 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3377)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3417.y * 64) + _3417.x;\n    float _3429 = fa_vsm_entry(param, param_1);\n    if (_3429 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3441 = (int(_3429 + 0.5) >> 14) & 15;\n    if (_3441 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3441;\n        vec2 param_4 = _3377;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3429);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3377 * _3368), _3368, _3429);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3478 = int(found.w + 0.5);\n    int _3486 = (_3478 & 16383) - 1;\n    int _3492 = int(fa_shadows[44].w + 0.5);\n    float _3496 = found.z * 0.0078125;\n    float _3501;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3501 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3501 = found.z * 0.01171875;\n    }\n    float _3514 = _3501 * b.z;\n    int _3540 = _3486 / _3492;\n    vec2 _3551 = vec2(float(_3486 - (_3540 * _3492)), float(_3540)) * 136.0;\n    uv = ((_3551 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3514)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3551 + vec2(0.5)) / fa_shadows[46].xy, (_3551 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3585 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3590;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3590 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3590 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3514)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3590 * (1.0 + (0.5 * b.w))) / _3585), _3496, _3585, ((_3496 * min(b.w, 3.0)) * 0.5) / _3585);\n    fa_vsm_fresh = float(_3478 >> 18);\n    return (_3478 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4573 = int(fa_shadows[25].x + 0.5);\n    if (_4573 < 1)\n    {\n        return 1.0;\n    }\n    bool _4582 = fa_shadows[29].y > 0.5;\n    float _4592 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4595;\n    if (_4582)\n    {\n        _4595 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4573 - 1;\n        _4595 = fa_shadow_split_at(param);\n    }\n    if (_4592 > _4595)\n    {\n        return 1.0;\n    }\n    int _4617 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4582)\n    {\n        int _4634 = int(fa_shadows[45].w + 0.5);\n        float _4649 = log2(max(((fa_shadows[45].x * _4592) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4654 = clamp(int(floor(_4649)), 0, _4634);\n        own = _4654;\n        if (((fa_shadows[25].y > 0.0) && (_4649 > 0.0)) && (_4654 < _4634))\n        {\n            t = clamp((fract(_4649) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4679 = (_4617 == 2) && (own < _4634);\n        wide = _4679;\n        int _4681;\n        if (_4679)\n        {\n            _4681 = min((own + 2), _4634);\n        }\n        else\n        {\n            _4681 = own;\n        }\n        m = _4681;\n        end = _4634 + 1;\n        tries = _4634 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4697 = _4573 > 1;\n        bool _4704;\n        if (_4697)\n        {\n            _4704 = _4592 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4704 = _4697;\n        }\n        if (_4704)\n        {\n            m = 1;\n        }\n        bool _4708 = _4573 > 2;\n        bool _4715;\n        if (_4708)\n        {\n            _4715 = _4592 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4715 = _4708;\n        }\n        if (_4715)\n        {\n            m = 2;\n        }\n        bool _4719 = _4573 > 3;\n        bool _4726;\n        if (_4719)\n        {\n            _4726 = _4592 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4726 = _4719;\n        }\n        if (_4726)\n        {\n            m = 3;\n        }\n        int _4730 = min(_4573, 4);\n        end = _4730;\n        tries = _4730;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4582)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4766 = clamp(dot(n, l), 0.0, 1.0);\n        float _4772 = sqrt(1.0 - (_4766 * _4766));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4772, min(_4772 / max(_4766, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4865;\n    int _4936;\n    float _4964;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4582)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4819 = fa_vsm_page_at(param_1, param_2);\n            float _4821 = _4819.w;\n            bool _4822 = _4821 >= 0.0;\n            has = _4822;\n            none = (_4821 > (-1.5)) && (!_4822);\n            if (_4822)\n            {\n                vec4 param_3 = _4819;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4842 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4842;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4858 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4858;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4865 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4865 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4617;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4865;\n            float _4907 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4907;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4936 = end;\n            }\n            else\n            {\n                _4936 = m + 1;\n            }\n            m = _4936;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4582)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4964 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4964 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4983 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4964, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4592 - (fa_shadow_split_at(param_29) - _4983)) / _4983, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4582)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4582)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5032 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4592 - (fa_shadows[24].x - _5032)) / _5032, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5053;\n        if ((found + 1) < _4573)\n        {\n            _5053 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5053 = 1.0;\n        }\n        s = mix(s, _5053, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5243 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5249;\n    if (_5243)\n    {\n        _5249 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5249 = _5243;\n    }\n    if (_5249)\n    {\n        float _5263 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5271 = vec4(fa_world_pos, 1.0);\n        float _5277 = dot(fa_mesh_fs_params[28], _5271);\n        if (_5277 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5296 = vec2(dot(fa_mesh_fs_params[26], _5271), dot(fa_mesh_fs_params[27], _5271)) / vec2(_5277);\n            float _5301 = (_5296.x * 0.5) + 0.5;\n            float _5305;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5305 = (_5296.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5305 = 0.5 - (_5296.y * 0.5);\n            }\n            bool _5321 = _5301 >= 0.0;\n            bool _5327;\n            if (_5321)\n            {\n                _5327 = _5301 < 1.0;\n            }\n            else\n            {\n                _5327 = _5321;\n            }\n            bool _5333;\n            if (_5327)\n            {\n                _5333 = _5305 >= 0.0;\n            }\n            else\n            {\n                _5333 = _5327;\n            }\n            bool _5339;\n            if (_5333)\n            {\n                _5339 = _5305 < 1.0;\n            }\n            else\n            {\n                _5339 = _5333;\n            }\n            if (_5339)\n            {\n                ivec2 _5355 = clamp(ivec2(vec2(_5301, _5305) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5362 = texelFetch(fa_screen_tex_fa_shadow_smp, _5355, 0);\n                bool _5365 = _5362.w > 0.5;\n                bool _5381;\n                if (_5365)\n                {\n                    _5381 = abs(_5263 - _5362.x) <= (((0.00200000009499490261077880859375 * _5263) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5381 = _5365;\n                }\n                if (_5381)\n                {\n                    rt_hit = true;\n                    rt_vis = _5362.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5401 = texelFetch(fa_screen_tex_fa_shadow_smp, _5355 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5402 = _5401.x;\n                        if (_5402 < 16777214.0)\n                        {\n                            float param = _5402;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5415 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5415)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5428 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5428;\n    }\n    if (rt_hit)\n    {\n        float _5433;\n        if (_5415)\n        {\n            _5433 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5433 = rt_vis;\n        }\n        return _5433;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6217 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6224;\n    if (!_6217)\n    {\n        _6224 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6224 = _6217;\n    }\n    if (_6224)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6237 = fa_light_texel(param);\n    float _6238 = _6237.y;\n    float len = _6238;\n    if (_6238 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6248 = fa_mesh_fs_params[71].x > 0.0;\n    bool _6256;\n    if (_6248)\n    {\n        _6256 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _6256 = _6248;\n    }\n    vec4 _6257;\n    if (_6256)\n    {\n        _6257 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _6257 = fa_mesh_fs_params[0];\n    }\n    float _6268 = length(world - _6257.xyz);\n    float _6277 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6268);\n    if (_6277 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6283 = len;\n    float _6286 = min(_6283, 0.89999997615814208984375 * dist);\n    len = _6286;\n    float _6292 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6268);\n    float _6297 = _6292 + (0.5 * _6286);\n    vec3 _6303 = world + (gn * _6292);\n    float _6305 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6366;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6320 = (float(k) + _6305) * 0.083333335816860198974609375;\n        vec3 _6328 = _6303 + (l * (_6320 * len));\n        vec4 _6334 = vec4(_6328, 1.0);\n        float _6339 = dot(fa_mesh_fs_params[28], _6334);\n        if (_6339 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6357 = vec2(dot(fa_mesh_fs_params[26], _6334), dot(fa_mesh_fs_params[27], _6334)) / vec2(_6339);\n        float _6361 = _6357.x * 0.5;\n        float _6362 = _6361 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6366 = (_6357.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6366 = 0.5 - (_6357.y * 0.5);\n        }\n        bool _6382 = _6362 < 0.0;\n        bool _6389;\n        if (!_6382)\n        {\n            _6389 = _6362 >= 1.0;\n        }\n        else\n        {\n            _6389 = _6382;\n        }\n        bool _6396;\n        if (!_6389)\n        {\n            _6396 = _6366 < 0.0;\n        }\n        else\n        {\n            _6396 = _6389;\n        }\n        bool _6403;\n        if (!_6396)\n        {\n            _6403 = _6366 >= 1.0;\n        }\n        else\n        {\n            _6403 = _6396;\n        }\n        if (_6403)\n        {\n            break;\n        }\n        vec4 _6427 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6362, _6366) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6427.w < 0.5)\n        {\n            continue;\n        }\n        float _6445 = (dot(fa_mesh_fs_params[29].xyz, _6328) + fa_mesh_fs_params[29].w) - _6427.x;\n        if ((_6445 > _6292) && (_6445 < _6297))\n        {\n            occ = max(occ, (1.0 - (_6320 * _6320)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6362, 0.5 - _6361), min(_6366, 1.0 - _6366))));\n        }\n    }\n    return 1.0 - (occ * _6277);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6615 = fa_baked_keep(param);\n    if (_6615 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6641 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12576 = _6641.color;\n    float _12577 = _6641.attenuation;\n    float _12578 = _6641.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6645 = shadow_always || fa_light_is_area;\n    bool _6652;\n    if (!_6645)\n    {\n        _6652 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6652 = _6645;\n    }\n    bool _6661;\n    if (!_6652)\n    {\n        _6661 = dot(seen, _6641.direction) > 0.0;\n    }\n    else\n    {\n        _6661 = _6652;\n    }\n    bool _6670;\n    if (!_6661)\n    {\n        _6670 = dot(coat, _6641.direction) > 0.0;\n    }\n    else\n    {\n        _6670 = _6661;\n    }\n    bool _6677;\n    if (_6670)\n    {\n        _6677 = _6641.type == 0;\n    }\n    else\n    {\n        _6677 = _6670;\n    }\n    if (_6677 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6641.direction;\n        float _6688 = fa_shadow_factor(param_5, param_6);\n        _12578 = _6688;\n        _12576 = (_12576 * _6688) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6705;\n        if (_6670)\n        {\n            _6705 = _6641.type != 0;\n        }\n        else\n        {\n            _6705 = _6670;\n        }\n        bool _6711;\n        if (_6705)\n        {\n            _6711 = _12577 > 0.0;\n        }\n        else\n        {\n            _6711 = _6705;\n        }\n        if (_6711)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6641.direction;\n            float _6730 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12578 = _6730;\n            _12576 = (_12576 * _6730) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6749;\n    if (_6670)\n    {\n        _6749 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6749 = _6670;\n    }\n    bool _6755;\n    if (_6749)\n    {\n        _6755 = _12577 > 0.0;\n    }\n    else\n    {\n        _6755 = _6749;\n    }\n    if (_6755)\n    {\n        float _6762;\n        if (_6641.type == 0)\n        {\n            _6762 = 1000000000.0;\n        }\n        else\n        {\n            _6762 = _6641._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6641.direction;\n        float param_18 = _6762;\n        float _6780 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12578 *= _6780;\n        _12576 *= _6780;\n    }\n    float _6793 = _12577;\n    float _6794 = _6793 * _6615;\n    _12577 = _6794;\n    vec3 _6798 = _12576;\n    vec3 _6799 = _6798 * _6615;\n    _12576 = _6799;\n    return LightSample(_6641.direction, _6799, _6794, _12578, _6641._distance, _6641.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6813;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6813 = 1.0;\n    }\n    else\n    {\n        _6813 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _6813;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5097 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5100;\n            if (_5097 == 0)\n            {\n                _5100 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5108;\n                if (_5097 == 1)\n                {\n                    _5108 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5116;\n                    if (_5097 == 2)\n                    {\n                        _5116 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5124;\n                        if (_5097 == 3)\n                        {\n                            _5124 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5134 = bvec3(_5097 == 4);\n                            _5124 = vec3(_5134.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5134.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5134.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5116 = _5124;\n                    }\n                    _5108 = _5116;\n                }\n                _5100 = _5108;\n            }\n            paint = mix(_5100, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5156 = int(fa_shadows[25].x + 0.5);\n    float _5166 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5169 = _5156 > 0;\n    bool _5178;\n    if (_5169)\n    {\n        int param = _5156 - 1;\n        _5178 = _5166 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5178 = _5169;\n    }\n    if (_5178)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5182 = _5156 > 1;\n        bool _5189;\n        if (_5182)\n        {\n            _5189 = _5166 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5189 = _5182;\n        }\n        if (_5189)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5193 = _5156 > 2;\n        bool _5200;\n        if (_5193)\n        {\n            _5200 = _5166 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5200 = _5193;\n        }\n        if (_5200)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5204 = _5156 > 3;\n        bool _5211;\n        if (_5204)\n        {\n            _5211 = _5166 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5211 = _5204;\n        }\n        if (_5211)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10722 = int(fa_pv_info.x + 0.5);\n    vec3 _10726;\n    if (_10722 == 0)\n    {\n        _10726 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10733;\n        if (_10722 == 1)\n        {\n            _10733 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10743 = bvec3(_10722 == 2);\n            _10733 = vec3(_10743.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10743.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10743.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10726 = _10733;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10726 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _547 = int(g0.w);\n    vec2 _561 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _564 = ivec2(_561);\n    ivec2 _575 = min((_564 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _580 = _561 - vec2(_564);\n    ivec2 _606 = ivec2((k - ((k / _547) * _547)) * int(g0.x), ((k / _547) * int(g0.y)) + int(g1.w));\n    vec4 _637 = vec4(_580.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _606 + _564, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _606 + ivec2(_575.x, _564.y), 0), _637), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _606 + ivec2(_564.x, _575.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _606 + _575, 0), _637), vec4(_580.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _683 = clamp(r, 0.0, g1.y);\n    float _688;\n    if (_683 < g1.x)\n    {\n        _688 = _683 / g1.x;\n    }\n    else\n    {\n        _688 = 1.0 + (((g0.z - 1.0) * log(_683 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _713 = g0.z - 1.0;\n    int _715 = int(clamp(floor(_688), 0.0, _713));\n    float _719;\n    if (_715 == 0)\n    {\n        _719 = 0.0;\n    }\n    else\n    {\n        _719 = g1.x * exp((g1.z * float(_715 - 1)) / _713);\n    }\n    float _757 = clamp((_683 - _719) / max((g1.x * exp((g1.z * float(_715)) / _713)) - _719, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_715 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _715 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _715;\n    vec2 param_7 = s;\n    vec4 _783 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _786 = _783.w;\n    float _790 = max(_786 - lo.w, 0.0);\n    float _794;\n    if (_790 > 9.9999997473787516355514526367188e-05)\n    {\n        float _798 = -_790;\n        _794 = (1.0 - exp(_798 * _757)) / (1.0 - exp(_798));\n    }\n    else\n    {\n        _794 = _757;\n    }\n    return vec4(mix(lo.xyz, _783.xyz, vec3(_794)), exp(-mix(lo.w, _786, _757)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7286 = ivec2(frag) & ivec2(3);\n    int _7289 = _7286.x;\n    int _7292 = _7286.y;\n    int _7293 = _7292 & 1;\n    int _7306 = _7292 >> 1;\n    return (float((4 * ((2 * ((_7289 & 1) ^ _7293)) + _7293)) + ((2 * ((_7289 >> 1) ^ _7306)) + _7306)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7329 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7329)\n    {\n        vec3 param = c;\n        vec3 _7334 = fa_linear_to_srgb(param);\n        c = _7334;\n    }\n    float _7339 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7344;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7354;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _7354 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _7354 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7354, 0.0);\n        _7344 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7344 = 0.5;\n    }\n    c = floor((c * _7339) + vec3(_7344)) / vec3(_7339);\n    if (_7329)\n    {\n        vec3 param_2 = c;\n        vec3 _7384 = fa_srgb_to_linear(param_2);\n        c = _7384;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12261 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12261 = -_12261;\n    }\n    vec2 param = fa_uv;\n    vec2 _11630 = fa_retro_uv(param);\n    bool _11637 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11645;\n    if (_11637)\n    {\n        _11645 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11645 = _11637;\n    }\n    vec4 _11646;\n    if (_11645)\n    {\n        _11646 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11646 = fa_mesh_fs_params[0];\n    }\n    vec3 _11658 = normalize(_11646.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12261, fa_world_tangent, _11630, fa_vertex_color, _11658, gl_FrontFacing);\n    Surface _11666 = fa_standard_surface(param_2);\n    vec3 _12292 = _11666.albedo;\n    float _12293 = _11666.alpha;\n    vec3 _12294 = _11666.normal;\n    float _12295 = _11666.metallic;\n    float _12296 = _11666.roughness;\n    float _12297 = _11666.occlusion;\n    vec3 _12298 = _11666.emission;\n    float _12299 = _11666.clearcoat;\n    float _12300 = _11666.clearcoat_roughness;\n    vec3 _12301 = _11666.sheen_color;\n    float _12302 = _11666.sheen_roughness;\n    float _12303 = _11666.anisotropy;\n    float _12304 = _11666.anisotropy_rotation;\n    float _12305 = _11666.specular;\n    float _12306 = _11666.ior;\n    vec3 _12307 = _11666.specular_color;\n    float _12308 = _11666.transmission;\n    float _12309 = _11666.thickness;\n    vec3 _12310 = _11666.attenuation_color;\n    float _12311 = _11666.attenuation_distance;\n    float _12312 = _11666.hair;\n    float _12313 = _11666.hair_shift;\n    float _12314 = _11666.hair_secondary_shift;\n    vec3 _12315 = _11666.hair_secondary_color;\n    float _12316 = _11666.hair_wrap;\n    vec2 _12317 = _11666.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12261, fa_world_tangent, _11630, fa_vertex_color, _11658, gl_FrontFacing);\n    Surface param_4 = _11666;\n    surface(param_3, param_4);\n    _12292 = param_4.albedo;\n    _12293 = param_4.alpha;\n    _12294 = param_4.normal;\n    _12295 = param_4.metallic;\n    _12296 = param_4.roughness;\n    _12297 = param_4.occlusion;\n    _12298 = param_4.emission;\n    _12299 = param_4.clearcoat;\n    _12300 = param_4.clearcoat_roughness;\n    _12301 = param_4.sheen_color;\n    _12302 = param_4.sheen_roughness;\n    _12303 = param_4.anisotropy;\n    _12304 = param_4.anisotropy_rotation;\n    _12305 = param_4.specular;\n    _12306 = param_4.ior;\n    _12307 = param_4.specular_color;\n    _12308 = param_4.transmission;\n    _12309 = param_4.thickness;\n    _12310 = param_4.attenuation_color;\n    _12311 = param_4.attenuation_distance;\n    _12312 = param_4.hair;\n    _12313 = param_4.hair_shift;\n    _12314 = param_4.hair_secondary_shift;\n    _12315 = param_4.hair_secondary_color;\n    _12316 = param_4.hair_wrap;\n    _12317 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310, _12311, _12312, _12313, _12314, _12315, _12316, _12317);\n        fa_ground_blend(param_5, param_6);\n        _12292 = param_6.albedo;\n        _12293 = param_6.alpha;\n        _12294 = param_6.normal;\n        _12295 = param_6.metallic;\n        _12296 = param_6.roughness;\n        _12297 = param_6.occlusion;\n        _12298 = param_6.emission;\n        _12299 = param_6.clearcoat;\n        _12300 = param_6.clearcoat_roughness;\n        _12301 = param_6.sheen_color;\n        _12302 = param_6.sheen_roughness;\n        _12303 = param_6.anisotropy;\n        _12304 = param_6.anisotropy_rotation;\n        _12305 = param_6.specular;\n        _12306 = param_6.ior;\n        _12307 = param_6.specular_color;\n        _12308 = param_6.transmission;\n        _12309 = param_6.thickness;\n        _12310 = param_6.attenuation_color;\n        _12311 = param_6.attenuation_distance;\n        _12312 = param_6.hair;\n        _12313 = param_6.hair_shift;\n        _12314 = param_6.hair_secondary_shift;\n        _12315 = param_6.hair_secondary_color;\n        _12316 = param_6.hair_wrap;\n        _12317 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _12261;\n    vec3 param_9 = _12292;\n    vec3 param_10 = _12294;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12292 = param_9;\n    _12294 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310, _12311, _12312, _12313, _12314, _12315, _12316, _12317);\n        vec3 param_12 = _12261;\n        fa_apply_weather(param_11, param_12);\n        _12292 = param_11.albedo;\n        _12293 = param_11.alpha;\n        _12294 = param_11.normal;\n        _12295 = param_11.metallic;\n        _12296 = param_11.roughness;\n        _12297 = param_11.occlusion;\n        _12298 = param_11.emission;\n        _12299 = param_11.clearcoat;\n        _12300 = param_11.clearcoat_roughness;\n        _12301 = param_11.sheen_color;\n        _12302 = param_11.sheen_roughness;\n        _12303 = param_11.anisotropy;\n        _12304 = param_11.anisotropy_rotation;\n        _12305 = param_11.specular;\n        _12306 = param_11.ior;\n        _12307 = param_11.specular_color;\n        _12308 = param_11.transmission;\n        _12309 = param_11.thickness;\n        _12310 = param_11.attenuation_color;\n        _12311 = param_11.attenuation_distance;\n        _12312 = param_11.hair;\n        _12313 = param_11.hair_shift;\n        _12314 = param_11.hair_secondary_shift;\n        _12315 = param_11.hair_secondary_color;\n        _12316 = param_11.hair_wrap;\n        _12317 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12292;\n    }\n    else\n    {\n        vec3 _11729 = _12294;\n        vec3 _11730 = normalize(_11729);\n        bool _11736 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11742;\n        if (_11736)\n        {\n            _11742 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11742 = _11736;\n        }\n        if (_11742)\n        {\n            vec3 param_13 = _11730;\n            vec3 param_14 = _11658;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12294 = _11730;\n        vec3 param_15 = _11730;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _12292) * _12297;\n        int _11765 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11765; ln++)\n        {\n            int param_16 = ln;\n            int _11778 = fa_cl_light(param_16);\n            int param_17 = _11778;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _11778;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _12261;\n            vec3 param_21 = _12261;\n            vec3 param_22 = _12261;\n            bool param_23 = true;\n            LightSample _11799 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23);\n            SurfaceInput param_24 = SurfaceInput(fa_world_pos, _12261, fa_world_tangent, _11630, fa_vertex_color, _11658, gl_FrontFacing);\n            Surface param_25 = Surface(_12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310, _12311, _12312, _12313, _12314, _12315, _12316, _12317);\n            LightSample param_26 = _11799;\n            lit += light(param_24, param_25, param_26);\n        }\n        result = lit;\n    }\n    vec3 _11814 = result;\n    vec3 _11815 = _11814 + _12298;\n    result = _11815;\n    vec3 param_27 = _11815;\n    vec3 param_28 = fa_world_pos;\n    vec3 _11821 = fa_shadow_debug(param_27, param_28);\n    result = _11821;\n    vec3 param_29 = _11821;\n    result = fa_pv_debug(param_29);\n    bool _11827 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11834;\n    if (!_11827)\n    {\n        _11834 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11834 = _11827;\n    }\n    if (_11834)\n    {\n        bool _11850;\n        if (_11637)\n        {\n            _11850 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11850 = _11637;\n        }\n        vec4 _11851;\n        if (_11850)\n        {\n            _11851 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11851 = fa_mesh_fs_params[0];\n        }\n        vec3 _11861 = fa_world_pos - _11851.xyz;\n        float _11867 = dot(_11861, fa_mesh_fs_params[9].xyz);\n        bool _11871 = fa_mesh_fs_params[9].w > 0.5;\n        float _11872;\n        if (_11871)\n        {\n            _11872 = _11867;\n        }\n        else\n        {\n            _11872 = length(_11861);\n        }\n        float _11884 = _11872 - fa_mesh_fs_params[8].x;\n        if (_11884 > 0.0)\n        {\n            float _11893 = fa_mesh_fs_params[7].w * _11884;\n            float tau = _11893 * _11893;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11909;\n                if (_11871)\n                {\n                    _11909 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11867);\n                }\n                else\n                {\n                    bool _11929;\n                    if (_11637)\n                    {\n                        _11929 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11929 = _11637;\n                    }\n                    vec4 _11930;\n                    if (_11929)\n                    {\n                        _11930 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11930 = fa_mesh_fs_params[0];\n                    }\n                    _11909 = _11930.y;\n                }\n                float _11949 = mix(_11909, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11872, 0.0, 1.0));\n                float _11953 = fa_world_pos.y - _11949;\n                float _11958 = _11949 - fa_mesh_fs_params[8].z;\n                float _11963 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11966 = _11958 <= 0.0;\n                bool _11967 = !_11966;\n                bool _11973;\n                if (_11967)\n                {\n                    _11973 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11973 = _11966;\n                }\n                float _11974;\n                if (_11973)\n                {\n                    _11974 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11974 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11958, 80.0));\n                }\n                bool _12001;\n                if (_11967)\n                {\n                    _12001 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12001 = _11966;\n                }\n                float _12002;\n                if (_12001)\n                {\n                    _12002 = fa_mesh_fs_params[8].y * _11958;\n                }\n                else\n                {\n                    _12002 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11958, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12027 = _11963 <= 0.0;\n                bool _12034;\n                if (!_12027)\n                {\n                    _12034 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12034 = _12027;\n                }\n                float _12035;\n                if (_12034)\n                {\n                    _12035 = fa_mesh_fs_params[8].y * _11963;\n                }\n                else\n                {\n                    _12035 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11963, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12062;\n                if (abs(_11953) < 0.001000000047497451305389404296875)\n                {\n                    _12062 = _11974;\n                }\n                else\n                {\n                    _12062 = (_12035 - _12002) / _11953;\n                }\n                tau += (_11884 * max(_12062, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11872 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _12156;\n        if (_11637)\n        {\n            _12156 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12156 = _11637;\n        }\n        vec4 _12157;\n        if (_12156)\n        {\n            _12157 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12157 = fa_mesh_fs_params[0];\n        }\n        vec4 param_30 = fa_mesh_fs_params[72];\n        vec4 param_31 = fa_mesh_fs_params[73];\n        vec2 param_32 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_33 = length(fa_world_pos - _12157.xyz);\n        vec4 _12177 = fa_fog_read(param_30, param_31, param_32, param_33);\n        result = (((result - fa_fog_behind) * _12177.w) + (_12177.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_34 = result;\n        vec3 _12200 = fa_retro_depth(param_34);\n        result = _12200;\n    }\n    fa_frag_color = vec4(result, _12293);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_2814",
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
            "inst_name": "_6819",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _346;\n    if (h <= (-3))\n    {\n        _346 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _346 = h;\n    }\n    return _346;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _369 = fa_morph_header();\n    if (_369 < 0)\n    {\n        return;\n    }\n    int param = _369;\n    vec4 _378 = fa_pal_texel(param);\n    int _384 = min(int(_378.x), 64);\n    int _388 = int(_378.y);\n    int _393 = max(int(_378.z), 1);\n    int _397 = int(_378.w);\n    int _400 = _397 & 1;\n    int _401 = 1 + _400;\n    int _405 = _401 + ((_397 >> 1) & 1);\n    if (gl_VertexID >= _388)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _445;\n    for (int i = 0; i < _384; i++)\n    {\n        int param_1 = (_369 + 1) + (i >> 1);\n        vec4 _440 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _445 = _440.xy;\n        }\n        else\n        {\n            _445 = _440.zw;\n        }\n        int _463 = ((int(_445.x) * _388) + gl_VertexID) * _405;\n        int param_2 = _463;\n        int param_3 = _393;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _445.y);\n        if (shading)\n        {\n            if (_400 != 0)\n            {\n                int param_4 = _463 + 1;\n                int param_5 = _393;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _445.y);\n            }\n            if ((_397 & 2) != 0)\n            {\n                int param_6 = _463 + _401;\n                int param_7 = _393;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _445.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _522 = tangent;\n    vec3 _524 = _522.xyz + dt;\n    tangent.x = _524.x;\n    tangent.y = _524.y;\n    tangent.z = _524.z;\n    bool _538;\n    if (shading)\n    {\n        _538 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _538 = shading;\n    }\n    if (_538)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_397 & 2) != 0)\n        {\n            vec4 _554 = tangent;\n            vec4 _556 = tangent;\n            vec4 _561 = tangent;\n            vec3 _563 = _561.xyz * inversesqrt(max(dot(_554.xyz, _556.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _563.x;\n            tangent.y = _563.y;\n            tangent.z = _563.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _757 = _595.world_pos;\n    fa_world_pos = _757;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 _622 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_757, 1.0);\n    vec4 clip = _622;\n    vec4 param_6 = _622;\n    vec4 _625 = fa_retro_snap(param_6);\n    clip = _625;\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _625;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_93",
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
            "inst_name": "_360",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_2814",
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
            "inst_name": "_6819",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_2814",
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
            "inst_name": "_6819",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _608;\n    if (h <= (-3))\n    {\n        _608 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _608 = h;\n    }\n    return _608;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _628 = fa_morph_header();\n    if (_628 < 0)\n    {\n        return;\n    }\n    int param = _628;\n    vec4 _637 = fa_pal_texel(param);\n    int _643 = min(int(_637.x), 64);\n    int _647 = int(_637.y);\n    int _652 = max(int(_637.z), 1);\n    int _656 = int(_637.w);\n    int _659 = _656 & 1;\n    int _660 = 1 + _659;\n    int _664 = _660 + ((_656 >> 1) & 1);\n    if (gl_VertexID >= _647)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _704;\n    for (int i = 0; i < _643; i++)\n    {\n        int param_1 = (_628 + 1) + (i >> 1);\n        vec4 _699 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _704 = _699.xy;\n        }\n        else\n        {\n            _704 = _699.zw;\n        }\n        int _722 = ((int(_704.x) * _647) + gl_VertexID) * _664;\n        int param_2 = _722;\n        int param_3 = _652;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _704.y);\n        if (shading)\n        {\n            if (_659 != 0)\n            {\n                int param_4 = _722 + 1;\n                int param_5 = _652;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _704.y);\n            }\n            if ((_656 & 2) != 0)\n            {\n                int param_6 = _722 + _660;\n                int param_7 = _652;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _704.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _781 = tangent;\n    vec3 _783 = _781.xyz + dt;\n    tangent.x = _783.x;\n    tangent.y = _783.y;\n    tangent.z = _783.z;\n    bool _797;\n    if (shading)\n    {\n        _797 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _797 = shading;\n    }\n    if (_797)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_656 & 2) != 0)\n        {\n            vec4 _813 = tangent;\n            vec4 _815 = tangent;\n            vec4 _820 = tangent;\n            vec3 _822 = _820.xyz * inversesqrt(max(dot(_813.xyz, _815.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _822.x;\n            tangent.y = _822.y;\n            tangent.z = _822.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _389 = int(fa_skin[1].x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = uintBitsToFloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            vec4 _522 = vec4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _238 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _238) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_238 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1029 = _854.world_pos;\n    fa_world_pos = _1029;\n    fa_world_normal = _854.world_normal;\n    fa_world_tangent = _854.world_tangent;\n    fa_vertex_color = _854.color;\n    vec4 _881 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1029, 1.0);\n    vec4 clip = _881;\n    vec4 param_6 = _881;\n    vec4 _884 = fa_retro_snap(param_6);\n    clip = _884;\n    vec2 param_7 = _854.uv;\n    vec4 param_8 = _884;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _909 = int(fa_inst_m0.w);\n    fa_anim_header = _909;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _909;\n    mat4 _989 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _989;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_109",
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
            "inst_name": "_376",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_2814",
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
            "inst_name": "_6819",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _661;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level >> 1);\n    vec4 _221 = fa_vt_texel(param);\n    vec2 _226;\n    if ((level & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    vec2 _245 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _248 = fract(uv);\n    vec2 _263 = min(floor((_248 * _245) * vec2(0.0078125)), ceil(_245 * vec2(0.0078125)) - vec2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    vec4 _288 = fa_vt_texel(param_1);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    vec2 _357 = max(floor(info.yz * exp2(-_331)), vec2(1.0));\n    return vec4((((vec2(_336 - (_341 * 64.0), _341) * 136.0) + vec2(4.0)) + clamp((_248 * _357) - (min(floor(_263 * exp2(float(level) - _331)), ceil(_357 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _357 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _414 = dx * info.yz;\n    vec2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = clamp((0.5 * log2(max(max(min(_423, _427), max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _490 = dx * tap.zw;\n    vec2 _495 = dy * tap.zw;\n    float _503 = max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return vec4(_490 * _507, _495 * _507);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _549 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _555 = min(_549, vec2(128.0) - _549);\n    vec3 _570 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _580 = bvec3(min(_555.x, _555.y) < 2.0);\n    return vec4(vec3(_580.x ? vec3(0.0).x : _570.x, _580.y ? vec3(0.0).y : _570.y, _580.z ? vec3(0.0).z : _570.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    vec3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    vec3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    vec3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _688 = dFdx(i.uv);\n    vec2 _692 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _688;\n        vec2 param_3 = _692;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _688;\n        vec2 param_9 = _692;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _688;\n        vec2 param_13 = _692;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _734.xy, _734.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _745.xy, _745.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _804 = fa_tex_fix(param_21, param_22);\n    vec4 _1964 = base_t;\n    _1964.x = _804.x;\n    _1964.y = _804.y;\n    _1964.z = _804.z;\n    base_t = _1964;\n    vec4 _819 = (_1964 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1896 = i.world_normal;\n    vec2 _1919 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _841 = dFdx(i.uv);\n        vec2 _845 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _841;\n            vec2 param_26 = _845;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _841;\n            vec2 param_32 = _845;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _841;\n            vec2 param_36 = _845;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _884.xy, _884.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _895.xy, _895.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _954 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_954 * 2.0) - vec3(1.0);\n        bool _961 = fa_mesh_fs_params[58].w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1919 = m.xy;\n        }\n        else\n        {\n            vec3 _977 = m;\n            vec2 _979 = _977.xy * fa_mesh_fs_params[6].x;\n            vec3 _1973 = _977;\n            _1973.x = _979.x;\n            _1973.y = _979.y;\n            m = _1973;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1973;\n            _1896 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _993 = dFdx(i.uv);\n    vec2 _997 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _993;\n        vec2 param_51 = _997;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _993;\n        vec2 param_57 = _997;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _993;\n        vec2 param_61 = _997;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1036.xy, _1036.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1047.xy, _1047.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1105 = fa_tex_fix(param_69, param_70);\n    vec4 _1977 = mrt;\n    _1977.x = _1105.x;\n    _1977.y = _1105.y;\n    _1977.z = _1105.z;\n    mrt = _1977;\n    vec2 _1131 = dFdx(i.uv);\n    vec2 _1135 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1131;\n        vec2 param_74 = _1135;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1131;\n        vec2 param_80 = _1135;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1131;\n        vec2 param_84 = _1135;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1174.xy, _1174.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1185.xy, _1185.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1245 = fa_tex_fix(param_92, param_93);\n    vec2 _1257 = dFdx(i.uv);\n    vec2 _1261 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1257;\n        vec2 param_97 = _1261;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1257;\n        vec2 param_103 = _1261;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1257;\n        vec2 param_107 = _1261;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1300.xy, _1300.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1311.xy, _1311.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1901 = fa_mesh_fs_params[20].x;\n    float _1902 = fa_mesh_fs_params[20].y;\n    float _1905 = fa_mesh_fs_params[20].z;\n    float _1904 = fa_mesh_fs_params[21].w;\n    float _1907 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1901 *= _1245.y;\n            _1902 *= _1245.z;\n            _1904 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1905 *= mrt.x;\n            _1907 *= mrt.w;\n        }\n    }\n    return Surface(_819.xyz, _819.w, _1896, clamp(fa_mesh_fs_params[5].x * _1105.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1245.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1381), _1901, _1902, fa_mesh_fs_params[21].xyz, _1904, _1905, fa_mesh_fs_params[20].w, _1907, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1919);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1767 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1767 = -_1767;\n    }\n    vec2 param = fa_uv;\n    vec2 _1549 = fa_retro_uv(param);\n    bool _1557 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    vec4 _1566;\n    if (_1565)\n    {\n        _1566 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1566 = fa_mesh_fs_params[0];\n    }\n    vec3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1767, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1767, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1594 = normalize(param_3.normal);\n    vec3 _1609 = normalize(vec3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    vec2 e = _1609.xy / vec2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _372;\n    if (h <= (-3))\n    {\n        _372 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _372 = h;\n    }\n    return _372;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    int _712;\n    if (_709 == (-2))\n    {\n        _712 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _712 = fa_morph_at(param);\n    }\n    hp = _712;\n    if (_712 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1118 = _843.world_pos;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(_1118, 1.0);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_6 = _873;\n    vec4 _879 = fa_retro_snap(param_6);\n    clip = _879;\n    vec2 param_7 = _843.uv;\n    vec4 param_8 = _879;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_828)\n    {\n        vec4 _942 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1118 + (fa_prev_model() * _942).xyz) - (model * _942).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_116",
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
            "inst_name": "_386",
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
            "inst_name": "_824",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _858;\n    if (h <= (-3))\n    {\n        _858 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _858 = h;\n    }\n    return _858;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _376 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _376) & 65535u);\n    return float((weights[i >> 1] >> _376) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _422 = int(fa_skin[1].x);\n    if (_422 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _439 = uintBitsToFloat(weights[i]);\n            int _452 = base + ((int(joints[i]) + ((_439 < 0.0) ? 256 : 0)) * 3);\n            float _455 = abs(_439);\n            int param = _452;\n            r0 += (fa_pal_texel(param) * _455);\n            int param_1 = _452 + 1;\n            r1 += (fa_pal_texel(param_1) * _455);\n            int param_2 = _452 + 2;\n            r2 += (fa_pal_texel(param_2) * _455);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _422)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _506 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_506 == 0.0)\n            {\n                break;\n            }\n            int _517 = base + (param_6 * 3);\n            total += _506;\n            int param_7 = _517;\n            r0 += (fa_pal_texel(param_7) * _506);\n            int param_8 = _517 + 1;\n            r1 += (fa_pal_texel(param_8) * _506);\n            int param_9 = _517 + 2;\n            r2 += (fa_pal_texel(param_9) * _506);\n        }\n        if ((_422 < 8) && (total > 0.0))\n        {\n            vec4 _555 = vec4(total);\n            r0 /= _555;\n            r1 /= _555;\n            r2 /= _555;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _146 = fa_mesh_vs_params[11].x > 0.0;\n    bool _153;\n    if (_146)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _146;\n    }\n    if (_153)\n    {\n        vec2 _167 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _168 = p;\n        float _171 = p.w;\n        float _182 = p.w;\n        vec2 _183 = (floor(((_168.xy / vec2(_171)) * _167) + vec2(0.5)) / _167) * _182;\n        p.x = _183.x;\n        p.y = _183.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _195;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _195 = uv * p.w;\n    }\n    else\n    {\n        _195 = uv;\n    }\n    return _195;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _640 = int(fa_skin[1].x);\n    if (_640 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _657 = uintBitsToFloat(weights[i]);\n            int _669 = base + ((int(joints[i]) + ((_657 < 0.0) ? 256 : 0)) * 3);\n            float _672 = abs(_657);\n            int param = _669;\n            r0 += (fa_prev_pal_texel(param) * _672);\n            int param_1 = _669 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _672);\n            int param_2 = _669 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _672);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _640)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _723 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_723 == 0.0)\n            {\n                break;\n            }\n            int _734 = base + (param_6 * 3);\n            total += _723;\n            int param_7 = _734;\n            r0 += (fa_prev_pal_texel(param_7) * _723);\n            int param_8 = _734 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _723);\n            int param_9 = _734 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _723);\n        }\n        if ((_640 < 8) && (total > 0.0))\n        {\n            vec4 _772 = vec4(total);\n            r0 /= _772;\n            r1 /= _772;\n            r2 /= _772;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    int _1195;\n    if (_1192 == (-2))\n    {\n        _1195 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1195 = fa_morph_at(param);\n    }\n    hp = _1195;\n    if (_1195 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1491 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1491) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1620 = _1321.world_pos;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(_1620, 1.0);\n    fa_world_pos = _1620;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_6 = _1351;\n    vec4 _1357 = fa_retro_snap(param_6);\n    clip = _1357;\n    vec2 param_7 = _1321.uv;\n    vec4 param_8 = _1357;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1306)\n    {\n        vec4 _1420 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1620 + (fa_prev_model() * _1420).xyz) - (model * _1420).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1500 = int(fa_inst_m0.w);\n    fa_anim_header = _1500;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1500;\n    mat4 _1576 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1576;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_140",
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
            "inst_name": "_410",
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
            "inst_name": "_1302",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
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
    }
  }
}
